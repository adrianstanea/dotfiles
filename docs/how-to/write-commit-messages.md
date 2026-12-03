# Write commits that pass the commit policy

Every commit in every repository goes through `~/.local/bin/git-commit-policy` (`features.commitPolicy`, default on). It is wired up as two config-based Git hooks in `~/.gitconfig`, which run alongside each repository's own hooks. The rules match the datax-rt-framework-ai-config policy.

## The rules

**Always, in every repository:**

- No `Co-authored-by:` trailers, from humans or AI.
- No AI attribution lines such as `🤖 Generated with Claude Code`.

**Unless the repository opts out** (see below):

```text
type(scope): Summary in the imperative, max 72 chars
                                                        ← one blank line
Why the change was made, wrapped at 72 columns. The diff already
shows what changed.
                                                        ← one blank line
Signed-off-by: Your Name <you@example.com>              ← added for you
```

| Part | Rule |
| --- | --- |
| `type` | Lowercase: `feat`, `fix`, `docs`, `refactor`, `chore`, `ci`, `test`, `perf`, `build`, … |
| `(scope)` | Optional. Names the area changed (`zsh`, `git`, `docs`); never a placeholder like `commit1` |
| Summary | Capitalized, imperative (`Add`, not `Added` / `Adds`), no trailing `.` `!` `?` `;` `,` `:` |
| Subject length | 72 characters at most (aim for 50) |
| Layout | One blank line between subject, body and trailers; never two in a row |
| Body lines | 72 characters at most, no trailing whitespace |
| Sign-off | `Signed-off-by: Name <email>` in the final trailer block |

The sign-off is **added automatically** by the `prepare-commit-msg` hook, from the identity Git uses for that directory (see [GitHub accounts](../explanation/github-accounts.md)). You never need `-s`.

Merges, reverts and `fixup!` / `squash!` / `amend!` commits that Git generates skip the format checks, but not the co-author ban.

## Examples

```bash
git commit -m "fix(zsh): Load local.zsh before the greeting"
git commit -m "docs: Explain the commit policy" -m "New contributors kept tripping over the format."
```

## When a commit is rejected

```text
commit-policy: commit rejected:
  - subject summary must use the imperative mood (Add, Fix, Update, ...)
```

Your message is kept. Reopen it in the editor, fix it, and save:

```bash
git commit -e -F .git/COMMIT_EDITMSG
```

To check a message without committing:

```bash
printf 'feat: Add thing\n\nSigned-off-by: Me <me@x.y>\n' | git-commit-policy check-text
```

## Repositories with their own convention

Upstream projects (the Linux kernel's `subsystem: summary`, for example) can turn off the format rules for one repository:

```bash
git config commitPolicy.format false
```

This also turns off the automatic sign-off. The co-author ban still applies.

## Bypass once

```bash
git commit --no-verify
```

This skips every hook, including the secret scan, so only use it on purpose.

## Requirements

Config-based hooks need **Git 2.54 or newer**. Older Git, for example a distro Git in a container, silently ignores the hooks, so nothing is enforced there. Check which hooks are active with:

```bash
git hook list commit-msg --show-scope
```
