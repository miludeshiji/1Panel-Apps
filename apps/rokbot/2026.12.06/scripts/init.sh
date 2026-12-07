#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."
host_platform=$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')
case "$host_platform" in
    linux/amd64|linux/arm64) ;;
    *) printf 'RokBot for 1Panel requires a Linux amd64 or arm64 Docker daemon. Found %s.\n' "$host_platform" >&2; exit 1 ;;
esac

box_image=$(docker compose config --images box)
images=$(docker compose config --images)
while IFS= read -r image; do
    expected_platform=$host_platform
    if [[ "$image" == "$box_image" ]]; then
        expected_platform=linux/amd64
    fi
    if [[ $(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$image") != "$expected_platform" ]]; then
        printf 'RokBot needs the local %s image %s. Run the package scripts/prepare-images.sh on this 1Panel node and check the configured app image prefix.\n' "$expected_platform" "$image" >&2
        exit 1
    fi
done <<< "$images"

if [[ "$host_platform" == linux/arm64 ]] && ! docker run --rm --pull=never \
    --platform linux/amd64 --network none --read-only \
    --entrypoint /bin/sh "$box_image" -c ':'; then
    printf 'RokBot could not run the amd64 execution desktop image. Enable x86-64 QEMU/binfmt on this Docker host and retry.\n' >&2
    exit 1
fi
