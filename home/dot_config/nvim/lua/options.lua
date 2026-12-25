require "nvchad.options"

vim.o.cursorlineopt = "both"
vim.o.scrolloff = 6

-- Compose files get their own filetype so the Docker language server attaches.
vim.g.tex_flavor = "latex"

vim.filetype.add {
  extension = {
    j2 = "jinja",
    -- chezmoi templates only; other .tmpl files keep Neovim's detection.
    tmpl = function(path)
      if vim.fs.root(path, { ".chezmoiroot", ".chezmoi.toml.tmpl" }) then
        return "gotmpl"
      end
      return "template"
    end,
  },
  filename = {
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
  },
  pattern = {
    -- Ansible: role directories and anything under an ansible/ tree.
    [".*/roles/[^/]+/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/[^/]+/handlers/.*%.ya?ml"] = "yaml.ansible",
    [".*/ansible/.*%.ya?ml"] = "yaml.ansible",
    [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
    [".*/compose%..*%.ya?ml"] = "yaml.docker-compose",
    [".*/docker%-compose%..*%.ya?ml"] = "yaml.docker-compose",
  },
}
vim.treesitter.language.register("yaml", { "yaml.docker-compose", "yaml.ansible" })
