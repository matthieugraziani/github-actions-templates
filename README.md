# GitHub Actions Templates

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A reusable, security-conscious GitHub Actions starter kit for professional Python repositories.

The repository itself is a **template collection**, not a distributable Python package. Workflows therefore validate the templates without assuming that this repository contains `pyproject.toml`, `requirements.txt`, `src/`, or `tests/`. When copied into a Python project, the Python-specific jobs activate automatically when the relevant files exist.

## Included workflows

| Workflow | Triggers | Purpose |
|---|---|---|
| [ci.yml](.github/workflows/ci.yml) | Push, PR, manual | actionlint, yamllint, ShellCheck, Ruff, MyPy, pytest and coverage when applicable |
| [security.yml](.github/workflows/security.yml) | Push, PR, weekly schedule, manual | Gitleaks, pip-audit, Bandit, CodeQL and dependency license report |
| [release.yml](.github/workflows/release.yml) | Version tag, manual | Build, validate and publish to TestPyPI/PyPI with OIDC |
| [docker.yml](.github/workflows/docker.yml) | Push, PR, tag, manual | Build Docker images; publish only for version tags or explicit manual opt-in |
| [docs.yml](.github/workflows/docs.yml) | Docs changes, PR, manual | MkDocs validation and GitHub Pages deployment |
| [deps-update.yml](.github/workflows/deps-update.yml) | Weekly schedule, manual | Dependency audit/report; Dependabot owns update PRs |
| [automation.yml](.github/workflows/automation.yml) | Issues, PRs, reviews, weekly schedule | Labels, size labels, welcome messages, stale management and guarded Dependabot auto-merge |
| [performance.yml](.github/workflows/performance.yml) | Push, PR, manual | Optional benchmarks, package-size and coverage reports |
| [notifications.yml](.github/workflows/notifications.yml) | Workflow completion, weekly schedule, manual | Workflow summaries, optional Slack alerts and weekly report |
| [_reusable-setup.yml](.github/workflows/_reusable-setup.yml) | `workflow_call` | Reusable Python setup, Ruff and test job |
| [_check-actions-enabled.yml](.github/workflows/_check-actions-enabled.yml) | `workflow_call` | Reusable reporting guard; callers must still gate their own jobs |

## Quick start

### 1. Copy the templates

Copy `.github/`, `scripts/setup-repo.sh` and `cliff.toml` into the target repository. Adapt Python versions, test paths, package metadata and documentation settings to that project.

### 2. Enable workflows explicitly

All workflow jobs are **disabled by default**. In the target repository, open:

**Settings → Secrets and variables → Actions → Variables → New repository variable**

Create this repository variable:

| Name | Value | Effect |
|---|---|---|
| `ENABLE_GITHUB_ACTIONS` | `true` | Enables the jobs in this template |
| `ENABLE_GITHUB_ACTIONS` | `false` or unset | Keeps jobs disabled |

This is a GitHub **variable**, not a secret. The default is intentionally fail-closed: an unset variable does not enable automation.

### 3. Configure optional integrations

| Secret / setting | Used by | Required |
|---|---|---|
| `SLACK_WEBHOOK_URL` | Slack failure notifications | No |
| Codecov integration | Coverage upload | No |
| TestPyPI trusted publisher | TestPyPI release | Only if publishing there |
| PyPI trusted publisher | PyPI release | Only if publishing there |
| GitHub Pages source = GitHub Actions | Docs deployment | Only if deploying docs |

For PyPI, configure Trusted Publishing on PyPI using the repository, workflow file `.github/workflows/release.yml`, and environment `pypi` (and `testpypi` for TestPyPI). No long-lived PyPI API token is needed.

### 4. Docker publishing behavior

- Pull requests and ordinary branch pushes build without publishing.
- Version tags matching `v*.*.*` publish to GHCR.
- Manual runs publish only when the `push` input is explicitly checked.
- Trivy and the smoke test run only after an image has been published.

### 5. Dependency updates

Dependabot is the single source of automated dependency update PRs. Configure its ecosystems in [dependabot.yml](.github/dependabot.yml). The `deps-update.yml` workflow provides an audit/report and does not create a second competing update PR stream.

### 6. Repository setup helper

Run with GitHub CLI authenticated and repository administration permissions:

```bash
bash scripts/setup-repo.sh owner/repository
```

The script is fail-fast: API or permission errors are reported rather than silently treated as success. Review the required status-check name before enabling branch protection on an existing repository.

## What is validated in this template repository

This repository intentionally contains workflow templates rather than a Python package or a Docker application. A green workflow run therefore does not mean every optional job executed:

- The template-validation job runs actionlint, yamllint, ShellCheck and Python syntax checks.
- Ruff, MyPy, pytest and coverage are skipped here because this repository has no `pyproject.toml` or `tests/` package to validate.
- Benchmarks and package-size checks are skipped when their Python project inputs are absent.
- Docker build, image publication, Trivy and image-pull checks require a `Dockerfile` and the relevant publish trigger.
- Release publication requires a real Python package (`pyproject.toml`), a matching version tag or an explicit manual run, and the corresponding Trusted Publisher configuration.
- MkDocs build and deployment require a `mkdocs.yml` configuration; Markdown link checks can run independently on pull requests.

A successful run with skipped optional steps confirms the template workflow itself completed; it does not certify the skipped application-specific functionality. Validate those paths in a representative Python project before relying on them in production.

## Design and security principles

- Jobs are gated by `vars.ENABLE_GITHUB_ACTIONS == 'true'`; there is no implicit `true` fallback.
- Workflow permissions are read-only by default and elevated only for jobs that need them.
- Publishing is opt-in and separated from build/validation.
- Python package jobs are conditional on project files being present.
- Dependabot owns dependency update PRs; the maintenance workflow does not duplicate them.
- User-controlled inputs are validated before being interpolated into shell commands.
- Reusable workflows use `workflow_call` and should be invoked with explicit inputs.

## Customization checklist

- [ ] Set `ENABLE_GITHUB_ACTIONS=true` only after reviewing the copied workflows.
- [ ] Confirm Python versions and test/source directories.
- [ ] Add a `pyproject.toml` with a `dev` extra if using the default install command.
- [ ] Configure PyPI/TestPyPI trusted publishers and GitHub environments.
- [ ] Configure GitHub Pages if documentation deployment is needed.
- [ ] Review permissions and third-party actions before production use.
- [ ] Configure branch protection and required checks for the target repository.
- [ ] Test a pull request before enabling automated publishing or auto-merge.

## Conventional commits and changelog

The release workflow uses [git-cliff](https://git-cliff.org/) and `cliff.toml`. Recommended prefixes include `feat:`, `fix:`, `perf:`, `docs:`, `refactor:` and `chore:`.

## License

This project is licensed under the [MIT License](LICENSE). See the `LICENSE` file for the full text.

## References

- [GitHub Actions documentation](https://docs.github.com/en/actions)
- [GitHub Actions security hardening](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
- [PyPI Trusted Publishers](https://docs.pypi.org/trusted-publishers/)
- [Dependabot configuration](https://docs.github.com/en/code-security/dependabot/dependabot-version-updates/configuration-options-for-the-dependabot.yml-file)
