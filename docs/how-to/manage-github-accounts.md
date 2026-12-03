# Add a GitHub account or directory tree

The rules for which GitHub account a directory uses live in `home/.chezmoidata/github.yaml`. The design is explained in [GitHub accounts per directory](../explanation/github-accounts.md).

## Send a new directory tree to an existing account

1. Add the tree to that account's `dirs`, with a trailing `/`:

   ```yaml
   - user: adrianstanea
     dirs:
       - ~/git-repos/adrianstanea/
       - ~/side-projects/          # new
   ```

2. Apply and check:

   ```bash
   chezmoi apply
   cd ~/side-projects && gh-whoami
   ```

Git (`includeIf gitdir:`), the credential helper, gh (`GH_TOKEN`) and jj (`--when.repositories`) all pick up the new tree.

## Add a new account

1. Add an entry to `home/.chezmoidata/github.yaml`:

   ```yaml
   - user: new-login            # GitHub login
     name: Display Name         # commit author name
     email: you@example.com     # commit author email
     dirs:
       - ~/git-repos/new-login/
     owners:
       - new-login              # repositories owned by these users or orgs
   ```

2. Create the identity stub `home/dot_config/git/accounts/new-login.gitconfig.tmpl`:

   ```text
   {{ template "git-account.tmpl" (dict "ctx" . "user" "new-login") }}
   ```

3. Apply and log in:

   ```bash
   chezmoi apply
   gh-accounts-login          # logs in only the accounts gh doesn't know yet
   ```

   In the browser, choose the new account. Answer **No** to "Authenticate Git with your GitHub credentials?".

## Use a different account for one clone

Put the login in the URL; it beats every other rule:

```bash
git clone https://adrianstanea@github.com/owner/repo.git
```

## Check what was picked and why

```bash
gh-whoami                                   # current directory
git credential-gh-account whoami ~/some/dir # any directory
```
