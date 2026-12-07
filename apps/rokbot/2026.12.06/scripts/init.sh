#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."
images=$(docker compose config --images)
while IFS= read -r image; do
    if [[ $(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image") != linux/amd64 ]]; then
        printf 'RokBot needs the local linux/amd64 image %s. Run the package scripts/prepare-images.sh on this 1Panel node and check the configured app image prefix.\n' "$image" >&2
        exit 1
    fi
done <<< "$images"
