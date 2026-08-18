#!/usr/bin/env bash
# =============================================================================
# Smoke tests for the docker-xpenology-open-vm-tools container.
#
# These tests validate everything that can be validated on a plain Docker
# host. CI runners are NOT VMware guests: the ESXi "backdoor" that vmtoolsd
# talks to does not exist there, so vmtoolsd exits immediately. We therefore
# run the container with a harmless long-lived command override to exercise
# the entrypoint logic, and validate vmtoolsd itself (presence/version).
# Covered:
#   - SSH key bootstrap + permissions
#   - authorized_keys registration (idempotent across restarts)
#   - vmtoolsd presence / version
#   - /sbin/shutdown behaviour (mocked ssh)
#   - graceful container stop
#
# Usage: ./tests/smoke.sh <image>
# =============================================================================
set -euo pipefail

IMAGE="${1:?usage: $0 <image>}"
CONTAINER="xpenology-ovt-test-$$"
SSH_DIR="$(mktemp -d)"

cleanup() {
  docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
  rm -rf "${SSH_DIR}"
}
trap cleanup EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }
ok()   { echo "PASS: $*"; }

# ---- 1. Container starts and bootstraps the SSH key -----------------------
# Override CMD with a long-lived process: vmtoolsd only runs on real VMware
# guests, but the entrypoint logic must work everywhere.
docker run -d --name "${CONTAINER}" \
  --cap-add SYS_ADMIN --cap-add NET_ADMIN \
  -v "${SSH_DIR}:/root/.ssh" \
  "${IMAGE}" sleep infinity >/dev/null

for _ in $(seq 1 30); do
  docker exec "${CONTAINER}" test -f /root/.ssh/open-vm-tools.pub && break
  sleep 1
done

docker exec "${CONTAINER}" test -f /root/.ssh/open-vm-tools \
  || fail "private key was not generated"
docker exec "${CONTAINER}" test -f /root/.ssh/open-vm-tools.pub \
  || fail "public key was not generated"
ok "SSH key pair generated on first launch"

# ---- 2. Private key permissions -------------------------------------------
perms="$(docker exec "${CONTAINER}" stat -c '%a' /root/.ssh/open-vm-tools)"
[ "${perms}" = "600" ] || fail "private key permissions are ${perms}, expected 600"
ok "private key permissions are 600"

# ---- 3. Public key registered in authorized_keys --------------------------
pub="$(cat "${SSH_DIR}/open-vm-tools.pub")"
docker exec "${CONTAINER}" grep -qF -- "${pub}" /root/.ssh/authorized_keys \
  || fail "public key missing from authorized_keys"
ok "public key present in authorized_keys"

# ---- 4. Idempotency across restarts (no duplicate keys) -------------------
docker restart "${CONTAINER}" >/dev/null
sleep 3
count="$(docker exec "${CONTAINER}" grep -cF -- "${pub}" /root/.ssh/authorized_keys || true)"
[ "${count:-0}" -eq 1 ] \
  || fail "authorized_keys has ${count:-0} entries, expected exactly 1"
ok "no duplicate key after restart (idempotent entrypoint)"

# ---- 5. vmtoolsd present and responsive ------------------------------------
docker exec "${CONTAINER}" test -x /usr/bin/vmtoolsd \
  || fail "/usr/bin/vmtoolsd is missing"
# --version exits non-zero off VMware (no backdoor), so report the installed
# package version instead — deterministic on every host.
pkgver="$(docker exec "${CONTAINER}" dpkg-query -W -f='${Version}' open-vm-tools 2>/dev/null || true)"
[ -n "${pkgver}" ] || fail "cannot determine open-vm-tools package version"
ok "vmtoolsd present (open-vm-tools ${pkgver})"

# ---- 6. shutdown forwards its arguments to ssh (mocked) --------------------
mock_dir="$(mktemp -d)"
cat > "${mock_dir}/ssh" <<'SH'
#!/usr/bin/env bash
# Mock ssh: prints every argument so we can assert the invocation.
for a in "$@"; do printf '[%s]' "$a"; done
printf '\n'
SH
chmod +x "${mock_dir}/ssh"

out="$(PATH="${mock_dir}:${PATH}" \
  KEY_FILE="${SSH_DIR}/open-vm-tools" \
  ./shutdown.sh -h now 2>&1 || true)"

echo "${out}" | grep -qF -- '[-o][StrictHostKeyChecking=no]' \
  || fail "shutdown did not pass StrictHostKeyChecking=no (got: ${out})"
echo "${out}" | grep -qF -- '[root@localhost]' \
  || fail "shutdown did not target root@localhost (got: ${out})"
echo "${out}" | grep -qF -- '[shutdown][-h][now]' \
  || fail "shutdown did not forward args 'shutdown -h now' (got: ${out})"
ok "shutdown invokes ssh correctly (mock verified)"

rm -rf "${mock_dir}"

# ---- 7. Graceful stop ------------------------------------------------------
docker stop -t 10 "${CONTAINER}" >/dev/null \
  || fail "container did not stop cleanly"
ok "container stops cleanly"

echo
echo "All smoke tests passed."
