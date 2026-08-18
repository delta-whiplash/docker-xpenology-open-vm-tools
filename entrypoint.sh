#!/usr/bin/env sh
set -eu

# Configurable locations (useful for testing or custom mounts).
SSH_DIR="${SSH_DIR:-/root/.ssh}"
KEY_FILE="${KEY_FILE:-/root/.ssh/open-vm-tools}"
AUTHORIZED_KEYS="${AUTHORIZED_KEYS:-/root/.ssh/authorized_keys}"

# Bootstrap a dedicated SSH key pair on first launch. It is used by the
# override of /sbin/shutdown to signal a power event back to the DSM.
if [ ! -e "${KEY_FILE}" ]; then
  install -d -m 700 "$(dirname "${KEY_FILE}")"
  ssh-keygen -t ed25519 -f "${KEY_FILE}" -q -N ""
fi

# Make sure the host key file exists before appending to it.
if [ ! -e "${AUTHORIZED_KEYS}" ]; then
  install -d -m 700 "$(dirname "${AUTHORIZED_KEYS}")"
  : > "${AUTHORIZED_KEYS}"
  chmod 600 "${AUTHORIZED_KEYS}"
fi

# Register the public key, idempotently (no duplicates across restarts).
PUBLIC_KEY="$(cat "${KEY_FILE}.pub")"
grep -qF -- "${PUBLIC_KEY}" "${AUTHORIZED_KEYS}" \
  || printf '%s\n' "${PUBLIC_KEY}" >> "${AUTHORIZED_KEYS}"

# Run the requested command (defaults to /usr/bin/vmtoolsd from the CMD).
exec "$@"
