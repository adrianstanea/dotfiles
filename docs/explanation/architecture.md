# How the dotfiles fit together

This repository uses three tools for different jobs:

| Tool | Owns |
| --- | --- |
| [chezmoi](https://www.chezmoi.io) | User configuration, rendered files, and apply-time scripts |
| [mise](https://mise.jdx.dev) | User-level development tools and repository tasks |
| [Ansible](https://docs.ansible.com) | System packages, login shell, system-wide Git, devices, and services |

The boundary is intentional: chezmoi remains the entry point, while Ansible
handles the machine state that needs root. Ansible does not call chezmoi, and
it does not manage ordinary files in the home directory.

## Apply flow

1. `install` bootstraps the checksum-verified chezmoi release and runs
   `chezmoi init --apply --promptDefaults`.
2. The first chezmoi scripts repair home-directory ownership where needed and
   install mise.
3. `run_onchange_before_30-provision.sh.tmpl` calls `scripts/provision`.
   Chezmoi renders `features`, detected `facts`, and pinned tool data into JSON;
   Ansible uses those values to select roles and versions.
4. Ansible installs system state. Each role checks current state before
   changing it; tasks use `become` only where root is required.
5. Later chezmoi scripts and templates configure user tools, shells, and agent
   settings.

The Ansible trigger hashes the rendered variables and every file under
`ansible/`, so changing a role or collection requirement causes provisioning
to run again. The VS Code approval-policy script likewise hashes its Python
helper. The Claude settings modifier embeds its tested Python helper into the
rendered modifier.

## Responsibility and failure boundaries

- User-level binaries are declared in the chezmoi-deployed mise files. A
  failed required tool install fails `chezmoi apply`, so a later apply can
  retry it.
- System state lives in `ansible/roles/`; `mise run provision` is the manual
  entry point for previewing or selecting roles.
- The home-ownership repair remains a small shell script because it must run
  before mise and Ansible can write under `~/.local`.
- User-facing configuration stays with chezmoi. Python helpers make the
  settings merge logic independently testable without creating a second
  configuration source of truth.
- CFS and TeX Live are opt-in because they involve large downloads. The
  container profile leaves them disabled.

## Preview and run provisioning

Review what the system roles would change before applying them:

```bash
mise run provision --check --diff
```

Run a single role, for example:

```bash
mise run provision --tags gh
```

Ansible and its collections are version-pinned. Downloads that support it are
checked against pinned checksums; see the [security model](security-model.md)
and the [role reference](../reference/chezmoi-scripts.md#system-provisioning-ansible).
