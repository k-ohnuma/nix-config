return {
  {
    "windwp/nvim-ts-autotag",
    event = "InsertEnter",
    config = function()
      require("plugins.config.autotag")
    end,
  },
  {
    "yioneko/nvim-yati",
    lazy = false,
    init = function()
      package.preload["nvim-yati"] = function()
        return { init = function() end }
      end
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    dependencies = { "yioneko/nvim-yati" },
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("plugins.config.treesitter")
    end,
  },
  {
    "FotiadisM/tabset.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("plugins.config.tabset")
    end,
  },
}
