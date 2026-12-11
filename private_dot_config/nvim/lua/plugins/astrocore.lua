---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    treesitter = { ensure_installed = { "qmljs" } },
    mason = {
      -- bash pack auto-installs this but it's not needed without bash debugging
      ["bash-debug-adapter"] = false,
    },
    options = {
      opt = {
        relativenumber = true,
        number = true,
        wrap = false,
        signcolumn = "yes",
        scrolloff = 8,       -- keep 8 lines visible around cursor
        sidescrolloff = 8,   -- same for horizontal scroll
        splitright = true,   -- new vertical splits open to the right
        splitbelow = true,   -- new horizontal splits open below
        undofile = true,     -- persist undo history across sessions
        undolevels = 10000,  -- large undo history (VS Code-like)
        -- AstroNvim list_extends vim.opt.diffopt:get(), a dict on nvim 0.13 -> mixed table, setup fails.
        -- Plain string replaces it (nvim 0.13 defaults + AstroNvim's histogram/linematch:60)
        diffopt = "internal,filler,closeoff,indent-heuristic,inline:char,algorithm:histogram,linematch:60",
        -- terminal title: cwd only (default %t leaks toggleterm buffer names like "30892:lazygit ;#toggleterm#101")
        titlestring = "nvim: %{fnamemodify(getcwd(), ':t')}",
      },
    },
    mappings = {
      n = {
        ["<Leader>qR"] = { ":restart<CR>", desc = "Restart Neovim" },
      },
    },
  },
}
