# docker-xpenology-open-vm-tools

> Run **open-vm-tools** inside a container on a **XPEnology DSM** running on
> **VMware ESXi** — giving you graceful shutdown/restart and networking info
> on your ESXi host.

[![CI](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/ci.yml/badge.svg)](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/ci.yml)
[![Security](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/security.yml/badge.svg)](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/security.yml)
[![Publish](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/publish.yml/badge.svg)](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/actions/workflows/publish.yml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/delta-whiplash/docker-xpenology-open-vm-tools/badge)](https://securityscorecards.dev/viewer/?uri=github.com/delta-whiplash/docker-xpenology-open-vm-tools)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Container](https://img.shields.io/badge/image-GHCR-2496ed)](https://github.com/delta-whiplash/docker-xpenology-open-vm-tools/pkgs/container/docker-xpenology-open-vm-tools)

## ✨ Features

- **Shutdown / restart support** — the ESXi host can power off or reboot the
  XPEnology guest cleanly, instead of pulling the virtual plug.
- **Networking info** — DSM networking information is reported back to the
  VMware ESXi host through `vmtoolsd`.
- **Zero manual SSH setup** — the container bootstraps its own SSH key pair on
  first launch (ed25519).

## 📦 How it works

```
ESXi host  ──(VMware backdoor)──►  vmtoolsd (in container, --net=host)
                                     │
                                     ▼
                        /sbin/shutdown ──ssh──► DSM (root@localhost)
```

`vmtoolsd` communicates with the ESXi host through the VMware "backdoor". When
the host asks for a power event, the container forwards it to the DSM over SSH
(the DSM **must have SSH enabled**, hence the generated key pair).

## 🚀 Usage

### Prerequisites

- Docker installed via the **DSM Package Manager** (Container Manager).
- **SSH enabled** on your DSM (Control Panel → Terminal & SNMP).

### Run

SSH into your DSM and run:

```sh
sudo mkdir -p /root/.ssh
sudo docker run -d --restart=always --net=host \
  -v /root/.ssh/:/root/.ssh/ \
  --name open-vm-tools \
  ghcr.io/delta-whiplash/docker-xpenology-open-vm-tools:latest
```

> **`--net=host` is mandatory** — `vmtoolsd` and the shutdown-over-SSH
> forwarding both rely on the host network namespace.

### First launch

The container generates a dedicated SSH key pair in `/root/.ssh/`:

- `open-vm-tools` — private key (mode `600`)
- `open-vm-tools.pub` — public key

The public key is **automatically registered** in
`/root/.ssh/authorized_keys`, giving the container password-less access to
shut down the DSM. Restarts are idempotent — the key is never duplicated.

## 🔧 Configuration

| Variable | Default | Purpose |
| --- | --- | --- |
| `SSH_DIR` | `/root/.ssh` | Directory holding the SSH key material |
| `KEY_FILE` | `/root/.ssh/open-vm-tools` | Private key used for shutdown-over-SSH |
| `AUTHORIZED_KEYS` | `/root/.ssh/authorized_keys` | Host key file where the public key is registered |

Set them with `-e KEY_FILE=/custom/path` when relevant.

## 🛠 Development

```sh
make lint      # ShellCheck + Hadolint + Actionlint
make test      # build the image + run the container smoke tests
make scan      # Trivy CVE scan (HIGH/CRITICAL)
make push      # push the local image tag to GHCR
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the contribution workflow and
[tests/smoke.sh](tests/smoke.sh) for the CI smoke suite.

## 🧪 Automated quality & security

As a public open-source project, this repo takes full advantage of free
tooling:

| Tool | What it does |
| --- | --- |
| **GitHub Actions** | CI on every push/PR: lint + build + smoke tests |
| **Trivy** | CVE scanning of the codebase and the image (fails on HIGH/CRITICAL) + SPDX SBOM |
| **Gitleaks** | Secret leakage detection |
| **CodeQL** | Static analysis of the GitHub Actions workflows |
| **OpenSSF Scorecard** | Automated supply-chain security score |
| **Dependabot** | Automated PRs for base-image and Actions updates |

## 🏷 Releases

Images are published multi-arch (**amd64** + **arm64**) to
`ghcr.io/delta-whiplash/docker-xpenology-open-vm-tools` whenever a version tag
(`v1.2.3`) is pushed, with SBOM and build provenance attestations.

## 🩺 Troubleshooting

- **`vmtoolsd` does not report to the host** — verify the container runs with
  `--net=host` and is still running (`docker ps`).
- **Shutdown/restart does not work** — make sure SSH is enabled on the DSM and
  that `/root/.ssh` is mounted read/write so the key can be registered.
- **`shutdown: command not found` on the DSM** — the DSM must allow `shutdown`
  over SSH; run the container as a user with appropriate privileges.

## 🙏 Acknowledgements

Fork of [yale-wp/docker-xpenology-open-vm-tools](https://github.com/yale-wp/docker-xpenology-open-vm-tools)
(2017) — modernized, hardened and fully automated with CI in 2026.

## 📄 License

[MIT](LICENSE)
