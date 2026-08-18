# syntax=docker/dockerfile:1
# =============================================================================
# docker-xpenology-open-vm-tools
# Run open-vm-tools inside a container on a XPEnology DSM running under
# VMware ESXi. See README.md for usage and configuration.
# =============================================================================

# Pinned LTS base image for reproducibility. Dependabot keeps it up to date.
FROM ubuntu:24.04

LABEL org.opencontainers.image.title="docker-xpenology-open-vm-tools" \
      org.opencontainers.image.description="Run open-vm-tools on a XPEnology DSM running on VMware ESXi" \
      org.opencontainers.image.url="https://github.com/delta-whiplash/docker-xpenology-open-vm-tools" \
      org.opencontainers.image.source="https://github.com/delta-whiplash/docker-xpenology-open-vm-tools" \
      org.opencontainers.image.vendor="delta-whiplash" \
      org.opencontainers.image.licenses="MIT"

# Install the runtime dependencies only, then drop the apt lists to keep the
# image small and reproducible. The base image itself is pinned (ubuntu:24.04)
# and Dependabot keeps it current, so we deliberately take the latest matching
# package versions for security fixes.
# hadolint ignore=DL3008
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    openssh-client \
    open-vm-tools \
  && rm -rf /var/lib/apt/lists/*

# The entrypoint bootstraps the SSH key used to signal shutdown/restart to the
# DSM. /sbin/shutdown is overridden so the ESXi host can halt the guest over
# SSH. Run the container with --net=host so vmtoolsd can reach the host.
COPY entrypoint.sh /entrypoint.sh
COPY shutdown.sh /sbin/shutdown
RUN chmod +x /entrypoint.sh /sbin/shutdown

STOPSIGNAL SIGINT
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD ["sh", "-c", "pgrep -x vmtoolsd >/dev/null || exit 1"]

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/bin/vmtoolsd"]
