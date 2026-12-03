-- nvim-treesitter's `main` branch (requires Neovim 0.12) only installs parsers and
-- ships queries. Highlighting and indentation are no longer plugin options, so
-- they are enabled per buffer from a FileType autocmd below. See `:help nvim-treesitter`.
local ensure_installed = {
  'bash',
  'c',
  'diff',
  'html',
  'java',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'query',
  'roc',
  'vim',
  'vimdoc',
}

-- Ruby relies on vim's regex syntax for indent rules, so it keeps regex
-- highlighting alongside treesitter and uses vim's own indentexpr.
local regex_languages = { ruby = true }

local function attach(buf, language)
  -- The buffer may have been wiped while an async parser install was running.
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  if not vim.treesitter.language.add(language) then
    return
  end

  vim.treesitter.start(buf, language)

  if regex_languages[language] then
    vim.bo[buf].syntax = 'on'
  elseif vim.treesitter.query.get(language, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false, -- main does not support lazy-loading
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'
    ts.install(ensure_installed)

    local available = ts.get_available()
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-attach', { clear = true }),
      callback = function(args)
        local language = vim.treesitter.language.get_lang(args.match)
        if not language then
          return
        end

        if vim.tbl_contains(ts.get_installed 'parsers', language) then
          attach(args.buf, language)
        elseif vim.tbl_contains(available, language) then
          -- Replaces master's `auto_install = true`.
          ts.install(language):await(function()
            attach(args.buf, language)
          end)
        else
          -- A parser may exist outside nvim-treesitter (e.g. bundled with Neovim).
          attach(args.buf, language)
        end
      end,
    })
  end,
  -- There are additional nvim-treesitter modules that you can use to interact
  -- with nvim-treesitter. You should go explore a few and see what interests you:
  --
  --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
  --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects (use its `main` branch)
}
