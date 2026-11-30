#!/usr/bin/env bash
# Container start: if the runner is already registered (a .runner file exists in
# this container's filesystem), start it. Otherwise wait idle until someone runs
#   docker exec -it gh-runner register-runner --url ... --token ... --name ... --labels ...
# This script never registers or removes the registration itself.
set -euo pipefail
cd /home/runner/actions-runner

stopping=false
trap 'stopping=true' TERM INT

if [[ ! -f .runner ]]; then
  echo "Runner is not registered yet. Waiting for: docker exec -it <container> register-runner ..."
  while [[ ! -f .runner ]]; do
    $stopping && exit 0
    sleep 3 & wait $! || true
  done
  echo "Registration found."
fi

echo "Starting runner..."
./run.sh &
pid=$!
# On docker stop, let the runner shut down cleanly. The registration stays in
# GitHub, so the next container start brings the same runner back online.
trap 'kill -TERM "$pid" 2>/dev/null || true' TERM INT
set +e
wait "$pid"; code=$?
# wait returns early when the trap fires; wait again for the runner to exit
kill -0 "$pid" 2>/dev/null && { wait "$pid"; code=$?; }
exit "$code"
