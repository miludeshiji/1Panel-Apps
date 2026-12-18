#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."

# Plugin databases and signing material must outlive the CPA container.
mkdir -p -m 700 -- data/cpa/data

key_env=data/omc-master-key.env
if [[ -f "$key_env" && -s "$key_env" ]]; then
    exit 0
fi

# Let Compose resolve the volume name and check the form value without printing the key.
compose_info=$(
    docker compose -f docker-compose.yml -f - config --no-env-resolution --format json <<'COMPOSE' |
x-omc-key-configured: "${OMCPA_MASTER_KEY:+yes}"
COMPOSE
    awk -F '"' '
        /^    "oh-my-cpa-data": \{/ { in_data_volume = 1; next }
        /^    \}/ { in_data_volume = 0 }
        in_data_volume && /^      "name": / { volume_name = $4 }
        /^  "x-omc-key-configured": / { configured = $4 }
        END {
            if (volume_name == "") exit 1
            print volume_name, (configured == "yes" ? "yes" : "no")
        }
    '
)
read -r volume_name key_configured <<< "$compose_info"

if [[ "$key_configured" == yes ]]; then
    key_assignment='OMCPA_MASTER_KEY=${OMCPA_MASTER_KEY:?set the original Oh My CPA encryption key}'
else
    existing_volume=$(
        docker volume ls --quiet --filter "name=$volume_name" |
            awk -v volume="$volume_name" '$0 == volume'
    )
    legacy_key=
    if [[ -n "$existing_volume" ]]; then
        data_dir=$(docker volume inspect --format '{{.Mountpoint}}' "$existing_volume")
        if [[ ! -d "$data_dir" || ! -r "$data_dir" || ! -x "$data_dir" ]]; then
            printf '%s\n' 'Cannot read the existing Oh My CPA data volume.' >&2
            exit 1
        fi
        if [[ -f "$data_dir/.master-key" ]]; then
            legacy_key="$data_dir/.master-key"
        elif [[ -e "$data_dir/oh-my-cpa.db" ]]; then
            printf '%s\n' 'Set OMCPA_MASTER_KEY to the original key for the existing Oh My CPA database.' >&2
            exit 1
        fi
    fi
    if [[ -n "$legacy_key" ]]; then
        key=$(< "$legacy_key")
    else
        key=$(od -An -v -N32 -tx1 /dev/urandom | tr -d '[:space:]')
    fi
    if [[ ! "$key" =~ ^[0-9a-fA-F]{64}$ ]]; then
        printf '%s\n' 'Expected a 64-character hex Oh My CPA encryption key.' >&2
        exit 1
    fi
    key_assignment="OMCPA_MASTER_KEY=$key"
fi

umask 077
mkdir -p -- data
temp_key=$(mktemp "$key_env.XXXXXX")
trap 'rm -f -- "$temp_key"' EXIT
printf '%s\n' "$key_assignment" > "$temp_key"
ln -T -- "$temp_key" "$key_env" || [[ -f "$key_env" && -s "$key_env" ]]
