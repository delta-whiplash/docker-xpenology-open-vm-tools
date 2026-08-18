# Contributing

Thanks for taking the time to contribute! This is a small open-source project,
but it is used by real XPEnology users on VMware — every improvement counts.

## Getting started

1. Fork the repository and clone it.
2. Run `make lint` and `make test` (requires `docker`, `shellcheck`,
   `hadolint`, `actionlint`).
3. Open a pull request against `master`.

## Development workflow

- Keep changes focused and atomic.
- Follow the existing conventions (POSIX `sh` scripts, `set -euo pipefail`).
- Run `make lint` before pushing.
- Every container behavior change must ship with a corresponding assertion in
  `tests/smoke.sh` — the CI build is gated on these tests.
- Regenerate/extend `README.md` documentation and `CHANGELOG.md` when behaviour
  changes.

## Testing

```sh
make lint     # ShellCheck + Hadolint + Actionlint
make test     # build image + run container smoke tests
make scan     # Trivy CVE scan of the built image
```

## Pull request checklist

- [ ] `make lint` passes locally.
- [ ] `make test` passes locally (Docker available).
- [ ] CI is green (build, lint, smoke tests, security scans).
- [ ] `CHANGELOG.md` / `README.md` updated if behaviour changed.

## Code of conduct

Be respectful and constructive. Harassment or abusive behaviour has no place
here.
