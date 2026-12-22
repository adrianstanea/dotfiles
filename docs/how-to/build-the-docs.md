# Build and preview the docs

The site is built by [Zensical](https://zensical.org), the successor of Material for MkDocs, from `docs/` and `zensical.toml`. It is published at <https://adrianstanea.github.io/dotfiles/>.

## Preview locally

```bash
mise run docs          # serves http://localhost:8000 and reloads on every save
mise run docs:build    # builds the static site into site/ (git-ignored)
```

Both run Zensical through `uvx` at the version pinned in `mise.toml`, so nothing needs installing beyond uv. Without mise:

```bash
uvx zensical==0.1.5 serve
```

## Add a page

1. Write the Markdown file in the right Diátaxis folder: `tutorials/`, `how-to/`, `reference/` or `explanation/`.
2. Add it to `nav` in `zensical.toml`; pages not listed there are built but don't show up in the navigation.
3. Link it from `docs/README.md` (the home page).
4. Link between pages with relative `.md` paths (`../reference/git.md#aliases`). They work on GitHub and in the built site.

Admonitions (`!!! note`), content tabs, Mermaid diagrams and keyboard keys (`++ctrl+r++`) are enabled. See Zensical's [authoring guide](https://zensical.org/docs/authoring/markdown/).

## Publishing

`.github/workflows/docs.yml` builds on every pull request that touches the docs, and deploys to GitHub Pages on pushes to `main`. Pages must be set to **GitHub Actions** as its source (Settings → Pages), which is a one-time setting.

## Upgrade Zensical

Change the version in both `mise.toml` and `.github/workflows/docs.yml`, run `mise run docs:build`, and check the result.
