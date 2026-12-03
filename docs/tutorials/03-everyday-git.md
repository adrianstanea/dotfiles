# Tutorial 3: Everyday Git

In this tutorial you make changes in a throwaway repository and see how the Git tooling helps: readable diffs with delta, structural diffs with difftastic, the lazygit interface, per-directory GitHub identities, and finally the same work in jj.

## 1. Make a playground

```bash
mkdir -p /tmp/git-playground && cd /tmp/git-playground
git init -q
printf 'def greet(name):\n    return "hi " + name\n' > app.py
git add app.py && git commit -qm "feat: Add greet"
```

## 2. See a diff with delta

Change the function, then compare:

```bash
printf 'def greet(name, punctuation="!"):\n    return f"hi {name}{punctuation}"\n' > app.py
git diff
```

delta shows the diff with syntax highlighting, line numbers and word-level changes. Use **n** and **N** to jump between files when a diff is long, and **q** to quit. `git log -p` and `git show` look the same.

## 3. Compare structure with difftastic

```bash
git dft
```

difftastic compares the **syntax tree**, not lines. Reformatting, re-indentation or rewrapping shows up as no change, so only real edits stand out. For history, use `git dlog`.

## 4. Stage hunks interactively

```bash
git add -p
```

The hunks are shown through delta (`interactive.diffFilter`). Answer `y` or `n` for each one.

## 5. Do it all in lazygit

```bash
lazygit
```

The panels on the left are Status, Files, Branches, Commits and Stash. Try:

| Key | Action |
| --- | --- |
| Arrows / `h j k l` | Move between panels and items |
| Space | Stage or unstage the selected file |
| Enter | Open the file to stage single lines |
| `c` | Commit (type the message, Enter) |
| `P` / `p` | Push / pull |
| `?` | Show every key for the current panel |
| `q` | Quit |

Stage `app.py`, commit it with the message `feat: Add punctuation`, and quit. Every commit must follow the [commit policy](../how-to/write-commit-messages.md); lazygit shows the hook's error if it doesn't. Run `git log --oneline` to see both commits.

## 6. See which GitHub account applies

Identity follows the directory. Compare:

```bash
cd ~/git-repos/adrianstanea/dotfiles && gh-whoami
cd ~/git-repos/adi-innersource 2>/dev/null && gh-whoami
```

Each tree has its own account for pushes, `gh` commands and the commit author. The rules live in `home/.chezmoidata/github.yaml`; see [GitHub accounts per directory](../explanation/github-accounts.md).

## 7. A first look at jj

[Jujutsu (jj)](https://jj-vcs.github.io/jj/latest/) works on top of the same Git repository. Your working copy is always a commit, and there is no staging area.

```bash
cd /tmp/git-playground
jj git init --colocate      # use jj and git side by side in this repo
jj                          # same as `jj log`: the commit graph
echo '# playground' > README.md
jj st                       # the working-copy commit already contains README.md
jj describe -m "docs: Add README"   # name the current change
jj new                      # start a new, empty change on top
jj log
```

Everything you did is still visible to Git (`git log --oneline --all`). To undo any jj operation, run `jj undo`. The how-to [Use jj in an existing Git repository](../how-to/use-jj.md) covers pushing and day-to-day use.

## 8. Clean up

```bash
rm -rf /tmp/git-playground
```

## Recap

- `git diff`, `git log -p` and `git add -p` go through **delta** automatically.
- `git dft` and `git dlog` show **structural** diffs.
- `lazygit` does staging, committing, branching and rebasing from one screen.
- The **directory** decides the GitHub account and commit identity.
- `jj` is available whenever you want a staging-free workflow in a repository.

**Next:** [Change your dotfiles safely](04-change-your-dotfiles.md).
