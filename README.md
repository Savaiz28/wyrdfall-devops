# Wyrdfall DevOps

Flow: push -> Jenkins -> Trivy repo scan -> Docker build -> Trivy image scan -> Kubernetes -> live page.
The game is packaged manually on Windows. Docker and Kubernetes host its download page, not the game.

## Setup
1. Replace `YOUR_USERNAME` in `site/version.json`. Push this folder to a GitHub repo named `wyrdfall-devops`.
2. Upload the packaged game zip (under 2 GB per file) as Release `v1.0.0`.
3. Open the repo in a 4-core Codespace and run `./scripts/start.sh`.
4. Open port 8080 and enter the printed password. Choose "Select plugins to install", then "None", because the plugins are already included. Create an admin user.
5. New Item -> `wyrdfall` -> Pipeline -> Pipeline script from SCM -> Git. Enter the repo URL, branch `*/main`, script path `Jenkinsfile`.
   For a private repo, add a read-only GitHub token as a credential in Jenkins.
6. Press Build Now once. This also turns on the two-minute GitHub check.
7. Run `./scripts/open-site.sh` and open port 9090.

## Demo an update
1. Change the version text in the game menu, package it, and upload the zip as Release `v1.1.0`.
2. Set `version` to `1.1.0` in `site/version.json`, commit and push.
3. Within about two minutes Jenkins starts by itself. Restart `open-site.sh` and refresh the page.

## Roll back
`kubectl rollout undo deployment/wyrdfall-web`, or revert the version commit and push.

Keep ports 8080 and 9090 private. Stop the Codespace after use.

`game-repo/` holds the `.gitignore` and `.gitattributes` for the separate, private `wyrdfall-game` repo.
