return {
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" }, -- disable yamlls's own downloader, use schemastore.nvim instead
      schemas = require("schemastore").yaml.schemas(),
    },
  },
}
