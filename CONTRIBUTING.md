# Contributing

`main` must always build and run. All changes reach it through a pull request approved by the maintainer ([@MoonVN571](https://github.com/MoonVN571)).

## Setup (once per clone)

```powershell
git config core.hooksPath .githooks
```

This turns on a check that rejects commit messages that break the rules below.

## Commit messages

Write them in English:

```
type(scope): short description
```

| Type | Use it for |
|---|---|
| `feat` | A new feature |
| `fix` | A bug fix |
| `refactor` | Code change with no change in behaviour |
| `style` | Formatting only |
| `test` | Adding or fixing tests |
| `docs` | Documentation |
| `chore` | Dependencies, config, tooling |

Scopes: `auth`, `catalog`, `borrowing`, `offline`, `ui`, `firebase`. The scope is optional.

- Start with a lowercase verb in the imperative: `add`, not `added` or `adds`.
- Keep the first line within 72 characters, with no full stop.
- One commit, one purpose.

| Good | Bad |
|---|---|
| `feat(borrowing): add hold cancellation` | `update code` |
| `fix(offline): keep notes after loan sync` | `Fix bug.` |
| `chore: upgrade firebase packages` | `feat: sửa giao diện` |

## Branches

Branch from the latest `main` and name it `type/short-name`, for example `feat/reserve-book` or `fix/overdue-color`.

## Pull requests

1. Update your branch with the latest `main` and fix any conflicts.
2. Run `flutter analyze` and `flutter test`. Both must pass.
3. Open a pull request to `main`. The title follows the commit message format.
4. Fill in the template. Add screenshots for any UI change.
5. Push fixes to the same branch when changes are requested.
6. CI runs the same checks on GitHub. The pull request is ready for review when CI is green.
7. The maintainer approves and merges with **Squash and merge**, then the branch is deleted.

Keep each pull request to one feature. Stay within your own area; if you need to change someone else's files, ask them first. Before changing `lib/models/`, `database.rules.json` or the SQLite tables, tell the team: other work depends on them.

Never commit service account keys (`*-adminsdk-*.json`), signing keys or access tokens.
