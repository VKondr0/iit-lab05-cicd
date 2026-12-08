#!/usr/bin/env bash
set -euo pipefail

image=ghcr.io/vkondr0/iit-lab05-cicd:lab05-live
name=lab05-web
old=lab05-web-previous
legacy=lab04-web
docker pull "$image"
wanted=$(docker image inspect --format '{{.Id}}' "$image")
current=$(docker container inspect --format '{{.Image}} {{.State.Running}}' "$name" 2>/dev/null || true)
[[ "$current" != "$wanted true" ]] || exit 0

if docker container inspect "$old" >/dev/null 2>&1; then
  docker rm "$old" >/dev/null
fi
restore=
if docker container inspect "$name" >/dev/null 2>&1; then
  docker stop "$name" >/dev/null
  docker rename "$name" "$old"
  restore=$old
elif [[ $(docker container inspect --format '{{.State.Running}}' "$legacy" 2>/dev/null || true) == true ]]; then
  docker stop "$legacy" >/dev/null
  restore=$legacy
fi

if ! (docker run -d --restart unless-stopped --name "$name" -p 80:80 "$wanted" >/dev/null &&
      curl -fsS --retry 5 --retry-connrefused --retry-delay 1 --max-time 3 http://127.0.0.1/ >/dev/null); then
  docker rm -f "$name" >/dev/null 2>&1 || true
  if [[ "$restore" == "$old" ]]; then
    docker rename "$old" "$name"
    docker start "$name" >/dev/null
  elif [[ -n "$restore" ]]; then
    docker start "$restore" >/dev/null
  fi
  exit 1
fi

if [[ "$restore" == "$old" ]]; then
  docker rm "$old" >/dev/null
fi
docker inspect --format 'Image {{.Image}} commit {{index .Config.Labels "org.opencontainers.image.revision"}}' "$name"
