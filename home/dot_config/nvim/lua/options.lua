require "nvchad.options"

vim.o.cursorlineopt = "both"
vim.o.scrolloff = 6

-- Compose files get their own filetype so the Docker language server attaches.
vim.filetype.add {
  filename = {
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
  },
  pattern = {
    [".*/compose%..*%.ya?ml"] = "yaml.docker-compose",
    [".*/docker%-compose%..*%.ya?ml"] = "yaml.docker-compose",
  },
}
vim.treesitter.language.register("yaml", "yaml.docker-compose")
