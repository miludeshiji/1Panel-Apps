#!/bin/bash
set -euo pipefail

usage() {
    printf 'Usage: bash %s [--with-web]\n' "${0##*/}"
}

case "$*" in
    ''|--with-web) ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

host_platform=$(docker version --format '{{.Server.Os}}/{{.Server.Arch}}')
case "$host_platform" in
    linux/amd64|linux/arm64) ;;
    *) printf 'RokBot for 1Panel requires a Linux amd64 or arm64 Docker daemon. Found %s.\n' "$host_platform" >&2; exit 1 ;;
esac

release=v2026.12.06
upstream_commit=5a69c2c12a10e83a8dabdd917600a30a7934e954
upstream_repo=https://github.com/hongfaqiu/rokbot.git

build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT
source_dir="$build_dir/rokbot"

git -c advice.detachedHead=false clone --depth 1 --branch "$release" "$upstream_repo" "$source_dir"
if [[ $(git -C "$source_dir" rev-parse HEAD) != "$upstream_commit" ]]; then
    printf 'The RokBot release tag %s does not match this package.\n' "$release" >&2
    exit 1
fi

export DOCKER_DEFAULT_PLATFORM="$host_platform"
python3 "$source_dir/host/deploy.py" doctor
build_args=(--image "rokbot-host:${release#v}")
if [[ "${1:-}" == --with-web ]]; then
    node "$source_dir/web/patchers/patch.mjs" --output "$build_dir/web"
    shopt -s nullglob
    web_bundles=("$build_dir"/web/RokBotLocal-web-*.zip)
    if (( ${#web_bundles[@]} != 1 )); then
        printf 'The RokBot Web builder did not produce exactly one ZIP bundle.\n' >&2
        exit 1
    fi
    build_args+=(--web-bundle "${web_bundles[0]}")
fi

python3 "$source_dir/host/release/build-docker.py" "${build_args[@]}"
