#!/bin/sh
set -eu

if [ -z "${OMCPA_MASTER_KEY:-}" ]; then
    data_dir=${OMCPA_DATA_DIR:-/data}
    key_file="$data_dir/.master-key"

    if [ ! -f "$key_file" ]; then
        if [ -e "$data_dir/oh-my-cpa.db" ]; then
            printf '%s\n' 'Set OMCPA_MASTER_KEY to the original key for the existing Oh My CPA database.' >&2
            exit 1
        fi

        (
            umask 077
            mkdir -p "$data_dir"
            temp_key=$(mktemp "$key_file.XXXXXX")
            trap 'rm -f "$temp_key"' EXIT
            od -An -v -N32 -tx1 /dev/urandom | tr -d '[:space:]' > "$temp_key"
            if [ "$(wc -c < "$temp_key")" -ne 64 ]; then
                printf '%s\n' 'Could not generate a 32-byte Oh My CPA encryption key.' >&2
                exit 1
            fi
            ln "$temp_key" "$key_file" || [ -f "$key_file" ]
        )
    fi

    OMCPA_MASTER_KEY=$(cat "$key_file")
    export OMCPA_MASTER_KEY
fi

exec "$@"
