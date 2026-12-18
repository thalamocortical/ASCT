#!/usr/bin/env bash

set -euo pipefail

MODE="${1:-preflight}"
CONFIG="${2:-}"

case "$MODE" in
    preflight|run) ;;
    *)
        echo "Usage: $0 [preflight|run] [campaign_config]" >&2
        exit 2
        ;;
esac

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"

export ASCT_REPO="$REPO"
export ASCT_PORTABLE_MODE="$MODE"

export ASCT_PORTABLE_CONFIG="$CONFIG"

if [ "$#" -gt 2 ]; then
    echo "Too many arguments." >&2
    exit 2
fi

if [ -n "$CONFIG" ]; then

    if [[ ! "$CONFIG" =~ ^[A-Za-z][A-Za-z0-9_]*$ ]]; then
        echo "Invalid campaign configuration name." >&2
        exit 2
    fi

    CONFIG_FILE="configs/campaigns/$CONFIG.m"

    if [ ! -f "$REPO/$CONFIG_FILE" ]; then
        echo "Campaign not found: $CONFIG_FILE" >&2
        exit 2
    fi

    if [ "$MODE" = "run" ]; then
        git -C "$REPO" ls-files \
            --error-unmatch "$CONFIG_FILE" >/dev/null
    fi

fi


MATLAB_BIN="${ASCT_MATLAB_BIN:-matlab}"

REQUIRED=(
    ASCT_ORIGINAL_SIGNALS
    ASCT_TEMPLATE_DATASET
    ASCT_ANATOMY_ROOT
    ASCT_FIELDTRIP_ROOT
    ASCT_ICA_MODEL
    ASCT_ICA_SHA256
    ASCT_OUTPUT_ROOT
)

for KEY in "${REQUIRED[@]}"
do
    if [ -z "${!KEY:-}" ]; then
        echo "Missing environment variable: $KEY" >&2
        exit 2
    fi
done

if ! command -v "$MATLAB_BIN" >/dev/null 2>&1; then
    echo "MATLAB executable not found: $MATLAB_BIN" >&2
    exit 2
fi

if [ "$MODE" = "run" ]; then

    if [ -n "$(git -C "$REPO" status --porcelain)" ]; then

        echo "Portable execution requires clean Git." >&2

        exit 2

    fi

fi

echo "ASCT repository: $REPO"
echo "Git revision: $(git -C "$REPO" rev-parse HEAD)"
echo "Mode: $MODE"
echo "Output root: $ASCT_OUTPUT_ROOT"

if [ -n "$CONFIG" ]; then

    echo "Campaign configuration: $CONFIG"

    exec "$MATLAB_BIN" -batch \
        "addpath(fullfile(getenv('ASCT_REPO'),'configs','runs')); run_portable_campaign(getenv('ASCT_PORTABLE_MODE'),getenv('ASCT_PORTABLE_CONFIG'));"

fi

exec "$MATLAB_BIN" -batch \
    "addpath(fullfile(getenv('ASCT_REPO'),'configs','runs')); run_portable_s201(getenv('ASCT_PORTABLE_MODE'));"
