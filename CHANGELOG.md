# Changelog

All notable changes to this project are documented here. The format is based
on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-08-18

### Changed
- Rebuilt the project around a modern, maintainable layout:
  - Pinned the base image to `ubuntu:24.04` for reproducible builds.
  - Introduced OCI labels, a `HEALTHCHECK` and a `STOPSIGNAL` in the Dockerfile.
  - Renamed the entrypoint `run-debian.sh` -> `entrypoint.sh`.
  - Replaced the manual `build&push.sh` script with a `Makefile`.
- Hardened the shell scripts (`set -euo pipefail`, quoting, `exec`, signal-safe
  entrypoint) and switched the bootstrap SSH key to **ed25519**.

### Added
- Continuous integration with GitHub Actions:
  - `ci.yml` — lint (ShellCheck, Hadolint, Actionlint) + build + container
    smoke tests (`tests/smoke.sh`).
  - `security.yml` — Trivy (fs + image + SBOM), Gitleaks, CodeQL (workflows),
    OpenSSF Scorecard.
  - `publish.yml` — multi-arch (amd64 + arm64) release publishing to GHCR with
    SBOM/provenance attestations.
- Dependabot configuration for the Docker base image and GitHub Actions.
- `LICENSE` (MIT), `SECURITY.md`, `CONTRIBUTING.md`, issue/PR templates,
  `.gitignore`, `.editorconfig`, `.gitattributes`.
- Container images now published under
  `ghcr.io/delta-whiplash/docker-xpenology-open-vm-tools`.
