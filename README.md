# husky-flutter-scripts

Ready-to-use [husky](https://pub.dev/packages/husky) Git hooks for Flutter projects: commit message linting, protected branches, auto-formatting, and pre-push checks.

## Quick install

Run this from your Flutter project root (it must be a git repo):

```sh
curl -fsSL https://raw.githubusercontent.com/sawongam/husky-flutter-scripts/main/install.sh | sh
```

The installer:

1. Adds `husky` to your `dev_dependencies` (if it isn't there yet)
2. Runs `dart run husky install` to enable the hooks
3. Downloads the hooks into `.husky/` (any existing hooks are backed up as `*.bak`)

To install from a specific branch or tag, add `HFS_REF=<ref>` after the pipe: `... | HFS_REF=v1.0.0 sh`.

## Hooks

| Hook | What it does |
| --- | --- |
| `commit-msg` | Checks commit messages follow [Conventional Commits](https://www.conventionalcommits.org): `<type>(<scope>)?: <message>`. Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Merge and revert messages are allowed. |
| `pre-commit` | Blocks direct commits to `main`, `master`, `dev` and `prod`, then runs `dart format` on staged `.dart` files and re-stages them. |
| `pre-push` | Blocks the push if code isn't formatted, `dart analyze --fatal-infos` finds any issue, or `flutter test` fails (tests run only if a `test/` folder exists). |

### Options

| Variable | Example | Effect |
| --- | --- | --- |
| `PROTECTED_BRANCHES` | `PROTECTED_BRANCHES="main staging" git commit ...` | Overrides the list of protected branches |
| `SKIP_TESTS` | `SKIP_TESTS=1 git push` | Skips `flutter test` in `pre-push` |

To skip all hooks in an emergency, use `git commit --no-verify` or `git push --no-verify`.

> **Note:** `pre-commit` re-stages the whole file after formatting, so if a file was only partially staged, the rest of its changes get staged too.

## Manual install

1. Add husky: `dart pub add --dev husky`
2. Enable hooks: `dart run husky install`
3. Copy the hooks into your project:

```sh
cp /path/to/husky-flutter-scripts/.husky/{commit-msg,pre-commit,pre-push} .husky/
chmod +x .husky/commit-msg .husky/pre-commit .husky/pre-push
```