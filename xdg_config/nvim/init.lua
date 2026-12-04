-- ====== OPTIONS ======
vim.loader.enable()
vim.g.mapleader = " "
vim.opt.title = true
vim.opt.termguicolors = true -- ターミナルの色を24ビットカラーに設定
vim.opt.completeopt = { "menuone", "noselect" } -- 補完メニューを表示し、自動で選択しない
vim.opt.ignorecase = true -- 検索時に大文字小文字を区別しない
vim.opt.pumheight = 10 -- ポップアップメニューの高さを10行に設定
vim.opt.showtabline = 2 -- タブラインを常に表示
vim.opt.smartcase = true -- 検索パターンに大文字が含まれている場合は大文字小文字を区別
vim.opt.smartindent = true -- 自動インデントを有効に
vim.opt.swapfile = false -- スワップファイルを作成しないように
vim.opt.undofile = true -- アンドゥ情報をファイルに保存
vim.opt.writebackup = false -- 書き込み時のバックアップファイルを作成しないように
vim.opt.expandtab = true -- タブをスペースに展開
vim.opt.cursorline = true -- カーソル行をハイライト
vim.opt.number = true -- 行番号を表示
vim.opt.wrap = false -- 折り返しを無効に
vim.opt.scrolloff = 8 -- スクロール時に画面の端から8行分余裕を持たせる
vim.opt.sidescrolloff = 8 -- スクロール時に画面の端から8列分余裕を持たせる
vim.opt.laststatus = 3 -- ステータスラインを常に表示し、現在のウィンドウだけでなく全てのウィンドウに適用
vim.opt.list = true -- 制御文字を表示

-- ====== CLIPBOARD ======
vim.opt.clipboard = "unnamedplus"
local osc52 = require("vim.ui.clipboard.osc52")
local function paste(_)
  return vim.split(vim.fn.getreg('"'), "\n")
end
vim.g.clipboard = {
  copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
  paste = { ["+"] = paste, ["*"] = paste },
}

-- ====== KEYMAP ======
vim.keymap.set("i", "jk", "<ESC>")
vim.keymap.set("t", "fd", [[<C-\><C-n>]]) -- Terminal Mode 時fdでノーマルモードに戻る
vim.keymap.set("x", "<M-k>", ":move '<-2<CR>gv=gv") -- 選択範囲を上に移動
vim.keymap.set("x", "<M-j>", ":move '>+1<CR>gv=gv") -- 選択範囲を下に移動

-- Media preview function
vim.api.nvim_create_user_command("MediaPreview", function()
  local file = vim.fn.expand("%:p")
  local script = vim.fn.expand("~/.dotfiles/scripts/media_preview.sh")
  vim.cmd("TermExec cmd='" .. script .. " " .. file .. "'")
end, {})
vim.keymap.set("n", "<leader>mp", "<cmd>MediaPreview<cr>", { desc = "Preview media file" })

-- ====== COLORS ======
vim.api.nvim_set_hl(0, "Function", { fg = "NvimLightBlue" })
vim.api.nvim_set_hl(0, "Identifier", { fg = "NvimLightBlue" })
vim.api.nvim_set_hl(0, "Constant", { fg = "NvimLightCyan" })
vim.api.nvim_set_hl(0, "Statement", { fg = "NvimLightBlue", bold = true })
vim.api.nvim_set_hl(0, "Special", { link = "Constant" })
vim.api.nvim_set_hl(0, "@string.documentation", { fg = "NvimLightGreen", bold = true })
vim.api.nvim_set_hl(0, "@variable.parameter", { fg = "NvimLightCyan", italic = true })
vim.api.nvim_set_hl(0, "IblScope", { fg = "NvimLightBlue" })

-- ====== PLUGIN ======
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
local lazyrepo = "https://github.com/folke/lazy.nvim.git"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
end
local function find_project_root()
  -- lspconfigが使うのと同じロジックでルートマーカーを探す
  return require("lspconfig.util").root_pattern(
    "pyproject.toml",
    "setup.py",
    "setup.cfg",
    "requirements.txt",
    "Pipfile",
    "pyrightconfig.json",
    ".git"
  )(vim.fn.expand("%:p"))
end
vim.opt.rtp:prepend(lazypath)

-- Ubuntu 20.04 以前 (glibc < 2.34) では neovim 0.10.4 に固定している (xdg_config/mise/config.legacy.toml).
-- 一部のプラグインは最新版が neovim 0.11 以上を前提にしているため, 0.10 以下では 0.10 に対応する最後のリリースに固定する
local legacy_nvim = vim.fn.has("nvim-0.11") == 0

require("lazy").setup({
  {
    "akinsho/bufferline.nvim",
    event = "BufRead",
    opts = {
      options = {
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(_, _, diag)
          local ret = (diag.error and " " .. diag.error .. " " or "") .. (diag.warning and " " .. diag.warning or "")
        return vim.trim(ret)
      end,
      },
    }
  },
  {
    "folke/flash.nvim",
    keys = {
      { "s", mode = { "n", "x", "o" }, "<cmd>lua require('flash').jump()<cr>" },
      { "S", mode = { "n", "x", "o" }, "<cmd>lua require('flash').treesitter()<cr>" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    tag = legacy_nvim and "v2.1.0" or nil, -- v2.1.0 より後は neovim 0.11 以上が必要 (vim.validate の新しい書式)
    dependencies = { "petertriho/nvim-scrollbar" },
    event = "BufReadPre",
    keys = {
      { "<leader>hd", mode = "n", "<cmd>Gitsigns diffthis<cr>" },
      { "<leader>hp", mode = "n", "<cmd>Gitsigns preview_hunk<cr>" },
    },
    config = function()
      require("gitsigns").setup()
      require("scrollbar").setup()
      require("scrollbar.handlers.gitsigns").setup()
    end,
  },
  { "nvim-lualine/lualine.nvim", dependencies = { "nvim-tree/nvim-web-devicons" }, opts = {} },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", -- 既定ブランチの main は書き直し版で nvim-treesitter.configs が無い (この設定は master 前提)
    event = "BufRead",
    build = ":TSUpdate",
    main = "nvim-treesitter.configs",
    opts = {
      ensure_installed = { "python", "lua", "vim"}, -- インストールする言語を指定
      highlight = { enable = true }, --
      indent = { enable = true },
    },
  },
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp", -- LSPの補完ソース
      "hrsh7th/cmp-buffer",   -- 開いているバッファ内の単語を補完
      "hrsh7th/cmp-path",     -- ファイルパスを補完
      "L3MON4D3/LuaSnip",     -- スニペットエンジン
      "saadparwaiz1/cmp_luasnip", -- nvim-cmpでLuaSnipを使えるようにする
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
        mapping = cmp.mapping.preset.insert({
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Enterで補完を確定
        }),
      })
    end,
  },
  {
    "williamboman/mason.nvim",
    version = legacy_nvim and "^1.0.0" or nil, -- mason-lspconfig v1 は mason v2 と組み合わせられない
    event = "BufRead",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "neovim/nvim-lspconfig",
      "nvimtools/none-ls.nvim", -- null-lsの代わりにnone-lsを使用
      "nvim-lua/plenary.nvim", -- none-ls が必要とする
      "jay-babu/mason-null-ls.nvim", -- none-lsのツールをmasonで管理するために使用
    },
    config = function()
      -- 共通のLSP設定を定義
      local on_attach = function(client, bufnr)
        -- ここにLSPが起動したときのキーマップなどを設定
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = bufnr, desc = 'LSP Hover' })
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = bufnr, desc = 'Go to Definition' })
        vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { buffer = bufnr, desc = 'Code Action' })
      end

      -- nvim-cmpを使っている場合、補完能力(capabilities)を設定
      -- もしnvim-cmpをまだ使っていなければ、将来のためにこのままにしておくことをお勧めします
      local capabilities = require('cmp_nvim_lsp').default_capabilities()

      -- masonをセットアップ
      require("mason").setup()

      -- mason-lspconfigをセットアップ
      require("mason-lspconfig").setup({
        -- インストールしたいLSPサーバーをここに列挙
        ensure_installed = {"pyright"},
        -- 各LSPサーバーに共通設定を適用
        handlers = {
          function(server_name)
            require("lspconfig")[server_name].setup({
              on_attach = on_attach,    -- 上で定義した共通設定を渡す
              capabilities = capabilities, -- 補完能力を渡す
            })
          end,

          -- 特定のサーバーにだけ追加設定をしたい場合
        },
      })

      -- none-ls (フォーマッタ、リンター) の設定
      local null_ls = require("null-ls")
      null_ls.setup({
        sources = {
          -- ここに使いたいフォーマッタやリンターを追加
          -- 例: null_ls.builtins.formatting.prettier,
          --     null_ls.builtins.diagnostics.eslint,
        },
      })

      -- mason-null-ls (現在はnone-lsにも対応) でツールの自動インストールを管理
    end,
  },
  -- v2 は neovim 0.11 の vim.lsp.enable / vim.lsp.config が前提
  { "williamboman/mason-lspconfig.nvim", version = legacy_nvim and "^1.0.0" or nil },
  { "neovim/nvim-lspconfig", version = legacy_nvim and "^1.0.0" or nil },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    event = "BufRead",
    build = ":TSUpdate",
    main = "nvim-treesitter.configs",
    opts = { highlight = { enable = true }, indent = { enable = true } },
  },
  {
    "folke/snacks.nvim",
    lazy = false,
    keys = {
      { "<leader>ff", "<cmd>lua require('snacks').picker.files()<cr>", desc = "Find Files" },
      { "<leader>fg", "<cmd>lua require('snacks').picker.grep()<cr>", desc = "Live Grep" },
      { "<leader>n", "<cmd>lua require('snacks').explorer()<cr>", desc = "Explorer" },
    },
    opts = {
      dashboard = { enabled = true },
      indent = { enabled = true, animate = { enabled = false } },
    },
  },
  {
    "akinsho/toggleterm.nvim",
    keys = {
      { "<leader>tt", "<cmd>ToggleTerm direction=float<cr>", desc = "Toggle Terminal(Float)" },
      { "<leader>tj", "<cmd>ToggleTerm direction=horizontal<cr>", desc = "Toggle Terminal(Horizontal)" },
    },
    opts = {},
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>e", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
      { "gd", "<cmd>Trouble lsp toggle focus=false<cr>", desc = "LSP References" },
    },
    opts = {},
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    keys = { { "<leader>?", "<cmd>WhichKey<cr>", desc = "Show Keymaps" } },
    opts = { preset = "helix", },
  },
  {
    "3rd/image.nvim",
    -- luarocks (magick rock) を使わず ImageMagick の CLI で処理する (https://github.com/3rd/image.nvim#installation).
    -- rock を使うと lazy.nvim が hererocks で Lua 5.1 をビルドしようとし, 環境によって失敗する
    build = false,
    event = "VeryLazy",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      backend = "kitty",
      processor = "magick_cli",
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = false,
          download_remote_images = true,
          only_render_image_at_cursor = false,
        },
      },
      max_width = 100,
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
      window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
    },
  },
  defaults = { lazy = true },
})


vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("ChangeToProjectRoot", { clear = true }),
  pattern = "*", -- すべてのファイルタイプで実行
  callback = function()
    local root = find_project_root()
    if root then
      vim.cmd.lcd(root) -- バッファローカルなディレクトリ変更
    end
  end,
})

