# Local GitHub Actions runner (Ubuntu, Docker)

A self-hosted Linux runner in a Docker container. Register it once and it
comes back online by itself after restarts and reboots.

<img width="553" height="150" alt="image" src="https://github.com/user-attachments/assets/69edd409-9c9c-4d7f-aa5b-6056639dcca0" />

## Setup

1. Build the image:

   ```bash
   docker build -t gh-runner-ubuntu .
   ```

2. Start the container:

   ```bash
   docker run -d --name gh-runner --restart unless-stopped --stop-timeout 30 gh-runner-ubuntu
   ```

3. Get a token in GitHub: **Repo > Settings > Actions > Runners > New self-hosted runner**
   (copy the value after `--token`). Then register (can add more labels as you see fit):

   ```bash
   docker exec -it gh-runner register-runner --url https://github.com/<owner>/<repo> --token <token> --name <runner-name> --labels docker,ubuntu
   ```

4. Check that it's running. Look for `Listening for Jobs`:

   ```bash
   docker logs -f gh-runner
   ```

## Use it in a workflow

```yaml
runs-on: [self-hosted, linux, docker]
```

## Or if you want to trigger on a repo variable

```yaml
runs-on: ${{ vars.DEPLOY_RUNNER && fromJSON(vars.DEPLOY_RUNNER) || 'ubuntu-latest' }}
```

Then add the repo variable `DEPLOY_RUNNER` with value (or any custom labels) `["self-hosted","linux","docker"]`

## Everyday commands

| Task | Command |
|---|---|
| View logs | `docker logs -f gh-runner` |
| Restart | `docker restart gh-runner` |
| Stop | `docker stop gh-runner` |
| Start | `docker start gh-runner` |
| Remove | `docker rm -f gh-runner`, then delete the runner in GitHub |

To re-register, remove the container and repeat steps 2 to 4.

## Notes

- The token is valid for 1 hour and is only needed for step 3.
- The registration lives inside the container. Removing or rebuilding it means registering again.
- To start with the computer, enable **Docker Desktop > Settings > General > Start Docker Desktop when you sign in**.
- A container you stop yourself stays stopped after a reboot until you `docker start` it.
- Use self-hosted runners only with private repos.
