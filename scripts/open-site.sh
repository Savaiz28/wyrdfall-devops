#!/usr/bin/env bash
# Shows the deployed page on port 9090. Restart it after each deployment.
exec kubectl port-forward service/wyrdfall-web 9090:80
