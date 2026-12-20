#!/bin/sh

if [ "$#" -ne 2 ]; then
  echo "Usage: builder <github-repo> <docker-image>"
  exit 1
fi

set -e

GITHUB_REPO="$1"
DOCKER_IMAGE="$2"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

git clone "https://github.com/$GITHUB_REPO.git" "$WORKDIR/repo"
docker build -t "$DOCKER_IMAGE" "$WORKDIR/repo"

# Log in using credentials passed with -e DOCKER_USER / -e DOCKER_PWD
echo "$DOCKER_PWD" | docker login -u "$DOCKER_USER" --password-stdin
docker push "$DOCKER_IMAGE"