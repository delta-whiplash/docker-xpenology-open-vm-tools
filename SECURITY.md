# Security Policy

We take the security of this project seriously. If you believe you have found
a security vulnerability, please follow the disclosure process below.

## Reporting a Vulnerability

**Do not open a public issue for security problems.** Instead, report them
privately so they can be triaged and fixed before disclosure:

- Open a [private advisory](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/security/advisories/new)
  on GitHub, **or**
- Email the maintainers (see the `CODEOWNERS` / commit history for addresses).

Please include as much of the following as possible:

- A description of the vulnerability and its impact.
- Steps to reproduce (Docker command, DSM / ESXi versions, image tag).
- Any proof-of-concept or logs.

## Supported versions

Only the latest published image tag (`ghcr.io/delta-whiplash/docker-xpenology-open-vm-tools:latest`)
and actively maintained release tags receive security updates.

## Automated scanning

This repository continuously scans for vulnerabilities for free thanks to its
public, open-source status:

- **Trivy** — CVE scanning of the codebase and the built Docker image (fails
  on HIGH/CRITICAL), plus SPDX SBOM generation.
- **Gitleaks** — secret leakage detection.
- **OpenSSF Scorecard** — automated supply-chain security score.
- **CodeQL** — static analysis of the GitHub Actions workflows.
- **Dependabot** — automated dependency / base-image update PRs.

Security reports from these tools are surfaced in the **Security** tab and via
SARIF uploads in the CI runs.
