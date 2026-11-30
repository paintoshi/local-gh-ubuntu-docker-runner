#!/usr/bin/env bash
# One-time setup, run inside the running container:
#   docker exec -it gh-runner register-runner \
#     --url https://github.com/<owner>/<repo> --token <token> \
#     --name <name> --labels <label1,label2>
# Registers the runner. The container's entrypoint then starts it within a few
# seconds, and starts it again on every container restart.
set -euo pipefail
cd /home/runner/actions-runner

usage() {
  echo "Usage: register-runner --url <repo or org URL> --token <registration token> --name <name> [--labels <a,b>]"
  exit 2
}

url="" token="" name="" labels=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --url)    url="${2:-}"; shift 2 ;;
    --token)  token="${2:-}"; shift 2 ;;
    --name)   name="${2:-}"; shift 2 ;;
    --labels) labels="${2:-}"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown option: $1"; usage ;;
  esac
done
[[ -n "$url" && -n "$token" && -n "$name" ]] || usage

if [[ -f .runner ]]; then
  echo "This container is already registered. To register again, remove the container and start a new one."
  exit 1
fi

args=(--unattended --replace --url "$url" --token "$token" --name "$name" --work _work)
[[ -n "$labels" ]] && args+=(--labels "$labels")
./config.sh "${args[@]}"

echo
echo "Registered as '$name'. The runner starts within a few seconds."
echo "Check with: docker logs -f <container>   (look for \"Listening for Jobs\")"
