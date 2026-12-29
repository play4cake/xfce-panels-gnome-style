# Contributing

Bug reports and small pull requests are welcome.

## Before you open a pull request

Run the same checks as CI, from the root of the repository:

```bash
shellcheck -S warning apply.sh install-deps.sh config/gpanel/*.sh tests/run.sh tests/stubs/* tools/*.sh
bash tests/run.sh     # apply / restore in a temporary HOME with stub tools
bash tools/audit.sh   # no tokens, addresses or personal places
```

`tests/run.sh` does not touch your real panel or your settings.

## Rules of the repository

- Keep the weather place neutral (Berlin) and use example data in pictures.
- `apply.sh` runs as the desktop user and downloads nothing. Please keep it that way.
- Everything `apply.sh apply` changes must come back with `apply.sh restore`.
- The README has an English and a Russian part: change both, or say in the pull request that you need help with one.
- Security problems: see [SECURITY.md](SECURITY.md), not a public issue.
