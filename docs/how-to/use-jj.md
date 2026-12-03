# Use jj in an existing Git repository

[Jujutsu (jj)](https://jj-vcs.github.io/jj/latest/) can share a repository with Git ("colocated"). Git tools, lazygit and your teammates keep seeing a normal Git repository, so you can try jj on real work and stop at any time.

## Start using jj in a clone

```bash
cd ~/git-repos/adrianstanea/dotfiles
jj git init --colocate
```

This creates `.jj/` next to `.git/`. Your commit identity comes from `~/.config/jj/config.toml`, which is generated from the same per-directory accounts as Git.

## Daily loop

| Task | Command |
| --- | --- |
| Show the graph | `jj` (same as `jj log`) |
| What changed | `jj st`, `jj diff` (through delta) |
| Name the current change | `jj describe -m "Message"` |
| Finish it and start the next | `jj new` |
| Split the current change | `jj split` |
| Fold into the parent | `jj squash` |
| Edit an older change | `jj edit <change-id>`, then `jj new` to get back on top |
| Undo anything | `jj undo` (see `jj op log`) |

There is no staging area: the working copy **is** the current change (`@`) and is snapshotted on every command.

## Push

```bash
jj git fetch
jj rebase -d main@origin                 # move your work onto the latest main
jj git push --change @-                  # creates a bookmark (branch) named after the change and pushes it
```

To push to an existing branch, move its bookmark first: `jj bookmark set my-branch -r @-`, then `jj git push -b my-branch`. Then open the PR as usual with `gh pr create --head <bookmark>`.

## Stop using jj

```bash
rm -rf .jj
```

The Git repository is unaffected.

## Learn more

- [Tutorial and introduction](https://jj-vcs.github.io/jj/latest/tutorial/)
- [jj for Git users](https://jj-vcs.github.io/jj/latest/git-comparison/)
- [Steve Klabnik's Jujutsu tutorial](https://steveklabnik.github.io/jujutsu-tutorial/)
