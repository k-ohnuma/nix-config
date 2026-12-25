local ts = require("nvim-treesitter")
local yati_options = { default_lazy = true, default_fallback = "cindent", suppress_indent_err = false }
package.preload["nvim-treesitter.configs"] = function()
  return {
    get_module = function(name)
      if name == "yati" then
        return yati_options
      end
    end,
  }
end
ts.setup({})
ts.install({
  "rust", "toml", "lua", "vim", "vimdoc", "query", "nix", "fish", "bash",
  "markdown", "markdown_inline", "latex", "json", "yaml", "python", "go",
  "javascript", "typescript", "tsx", "html", "css", "dockerfile", "terraform",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    local lang = vim.treesitter.language.get_lang(event.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    if vim.treesitter.query.get(lang, "highlights") then
      vim.treesitter.start(event.buf, lang)
    end
    if lang == "rust" then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-yati.indent'.indentexpr()"
    elseif vim.treesitter.query.get(lang, "indents") then
      vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
