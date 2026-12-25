return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    commit = "fa42eb5e26819ef58884257d5ae95dd0552b9a66",
    priority = 10000,
    lazy = false,
    config = function()
      require("plugins.config.colorscheme")
    end,
  },
}
