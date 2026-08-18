#!/usr/bin/env sh
set -eu

KEY_FILE="${KEY_FILE:-/root/.ssh/open-vm-tools}"

# Ask the DSM (reachable on localhost because of --net=host) to shut down or
# restart, using the SSH key bootstrapped by the entrypoint.
exec ssh -i "${KEY_FILE}" \
  -o StrictHostKeyChecking=no \
  -o UserKnownHostsFile=/dev/null \
  -o ConnectTimeout=5 \
  -o LogLevel=ERROR \
  root@localhost shutdown "$@"
