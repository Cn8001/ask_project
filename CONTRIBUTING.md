# Contributing to ask

Thanks for your interest in the project. This guide explains how to help.

## Reporting issues

If you find a bug or have a feature idea, open an issue on the repository. Include what you expected to happen, what actually happened, and the steps to reproduce the problem. Your operating system and the versions of `bash`, `curl`, and `jq` are also useful.

## Sending changes

1. Make your change in small, focused commits. Each commit message should explain what the change does and why.
2. Run the script locally and test at least the three main cases: arguments only, piped input only, and arguments plus piped input.
3. Open a pull request that describes the change and links any related issue.

## Code style

The project is a single Bash script, so please keep it simple.

- Only curl and jq are allowed.

## Documentation

If your change affects usage, update `README.md` so that the examples and known limitations stay correct.

## License

By contributing, you agree that your contributions will be licensed under the same MIT License that covers the project.
