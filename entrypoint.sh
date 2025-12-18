#!/usr/bin/env bash
set -euo pipefail

cd /actions-runner

if [[ -z "${RUNNER_URL:-}" || -z "${RUNNER_TOKEN:-}" ]]; then
  echo "ERROR: RUNNER_URL and RUNNER_TOKEN must be set" >&2
  exit 1
fi

if [[ ! -f .runner ]]; then
  name="${RUNNER_NAME:-${HOSTNAME}}"
  workdir="${RUNNER_WORKDIR:-_work}"

  ./config.sh --unattended --replace \
    --url "${RUNNER_URL}" \
    --token "${RUNNER_TOKEN}" \
    --name "${name}" \
    --work "${workdir}" \
    ${RUNNER_LABELS:+--labels "${RUNNER_LABELS}"}
fi

exec ./run.sh
