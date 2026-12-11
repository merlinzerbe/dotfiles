-- options
vim.opt.clipboard = "unnamedplus"                                         -- use the system clipboard
vim.opt.showcmd = false                                                   -- do not show partial commands
vim.opt.showmode = false                                                  -- do not show the current mode
vim.opt.number = true                                                     -- show line numbers
vim.opt.linebreak = true                                                  -- do not split words when wrapping
vim.opt.lazyredraw = true                                                 -- do not update screen while executing macros
vim.opt.shiftround = true                                                 -- round indent to multiple of shiftwidth
vim.opt.ignorecase = true                                                 -- ignore case when searching...
vim.opt.smartcase = true                                                  -- ... except when capital letters are used
vim.opt.swapfile = false                                                  -- do not create swapfiles
vim.opt.undofile = true                                                   -- create undo files
vim.opt.pumheight = 20                                                    -- use 20 lines in the popupmenu at maximum
vim.opt.expandtab = true                                                  -- insert spaces when pressing tab
vim.opt.tabstop = 2                                                       -- use 2 spaces for a tab
vim.opt.shiftwidth = 0                                                    -- use whatever tabstop is
vim.opt.softtabstop = -1                                                  -- use whatever shiftwidth is
vim.opt.splitright = true                                                 -- more intuitive split positions
vim.opt.splitbelow = true                                                 -- more intuitive split positions
vim.opt.mouse = ""                                                        -- allow select and copy from vim via mouse
vim.opt.shortmess:append("cI")                                            -- do not show intro on startup
vim.opt.laststatus = 1                                                    -- only show statusline if there are multiple windows
vim.opt.scrolloff = 5                                                     -- keep lines above and below the cursor while scrolling
vim.opt.updatetime = 100                                                  -- check if the file has been changed externally more often
vim.opt.signcolumn = "number"                                             -- show signs in number column
vim.opt.termguicolors = false                                             -- use cterm attributes instead of gui attributes for color scheme
vim.opt.modeline = false                                                  -- do no parse vim options from comments in files
vim.opt.guicursor:remove({ "t:block-blinkon500-blinkoff500-TermCursor" }) -- disable cursor blinking in embedded terminal
vim.opt.shada:remove("r/tmp/")                                            -- include files in /tmp in oldfiles

vim.cmd("set spelllang=de")
vim.cmd("syntax off") -- disable regex based syntax highlighting, only highlight were we have treesitter

vim.cmd.colorscheme("16term")

-- keybindings
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local nore = { noremap = true }
local k = vim.keymap.set

-- general
k({ "n", "v" }, "<space>", "<nop>", { silent = true })
k("n", "<leader>ve", ":edit $MYVIMRC<cr>", nore)
k("n", "<leader>w", ":write<cr>", nore)
k("n", "<leader>q", ":quit<cr>", nore)
k("n", "<leader>x", ":write | quit<cr>", nore)
k("n", "<leader><leader>", "<c-^>", nore) -- switch to previous buffer
k("n", "<leader>i", ":Inspect<cr>", nore)
k("n", "<leader>l", ":Telescope highlights<cr>", nore)
k("n", "s", ":luafile %<cr>", nore)

-- lsp
k("n", "ge", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, nore)
k("n", "gE", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, nore)
k("n", "<leader>d", vim.diagnostic.setloclist, nore)
k("n", "<leader>j", ":nohlsearch<cr>", nore) -- remove current search highlighting

-- move on visual lines
k({ "n", "x" }, "k", "gk", { silent = true })
k({ "n", "x" }, "j", "gj", { silent = true })

-- easier movement between windows
k("n", "<c-j>", "<c-w>j", nore)
k("n", "<c-k>", "<c-w>k", nore)
k("n", "<c-l>", "<c-w>l", nore)
k("n", "<c-h>", "<c-w>h", nore)

-- go to first non-whitespace character when pressing 0
k("n", "0", "^", nore)
k("n", "^", "0", nore)

-- ignore f8 in insert mode (for stt)
k("i", "<f8>", "<nop>", nore)

-- quit dirvish with <esc> or <leader>q
vim.api.nvim_command("autocmd FileType dirvish nmap <buffer> <esc> gq")
vim.api.nvim_command("autocmd FileType dirvish nmap <buffer> <leader>q gq")

-- do not yank when pasting over visual selection
vim.cmd("xnoremap <expr> p '\"_d\"'.v:register.'P'")

-- open terminal with <leader>t
vim.cmd("nnoremap <leader>t :let $VIM_DIR=expand('%:p:h')<cr>:split \\| terminal<cr>cd $VIM_DIR<cr>c<cr>")
vim.cmd("autocmd TermOpen * startinsert") -- automatically start insert mode when opening term
vim.cmd("autocmd TermOpen * setlocal listchars= nonumber norelativenumber signcolumn=no laststatus=0 nospell")

-- automatically start in insert mode for git commit messages
vim.cmd("autocmd VimEnter COMMIT_EDITMSG exec 'norm gg' | startinsert!")

-- autoread files when they change outside the editor
vim.cmd(
  "autocmd FocusGained,BufEnter,CursorHold,CursorHoldI * if mode() == 'n' && getcmdwintype() == '' | checktime | endif"
)

-- create qr code from selection
vim.cmd("xnoremap <leader>sq :w !qrencode -o - <bar> feh - &<bslash>!<c-b>silent<space><cr>:redraw!<cr>")

-- whitespace settings
vim.cmd("autocmd FileType cs,tex,plaintex,rust,java,nginx,cmake setlocal ts=4 et tw=80")
vim.cmd("autocmd FileType zsh                                   setlocal ts=4 noet")
vim.cmd("autocmd FileType gdscript                              setlocal ts=2 noet")
vim.cmd("autocmd FileType go                                    setlocal ts=4 noet tw=80")
vim.cmd("autocmd FileType python                                setlocal ts=4 et")

-- abbreviations
vim.cmd("iabbrev newvue <script setup lang='ts'><cr><cr></script><cr><cr><template><cr><cr></template>")

-- return to the last edited line when reopening a file
vim.api.nvim_create_autocmd("BufRead", {
  callback = function(opts)
    vim.api.nvim_create_autocmd("BufWinEnter", {
      once = true,
      buffer = opts.buf,
      callback = function()
        local ft = vim.bo[opts.buf].filetype
        local last_known_line = vim.api.nvim_buf_get_mark(opts.buf, '"')[1]
        if
            last_known_line > 1
            and last_known_line <= vim.api.nvim_buf_line_count(opts.buf)
        then
          vim.api.nvim_feedkeys([[g`"]], "nx", false)
        end
      end,
    })
  end,
})

-- still show line number when highlighting diagnostics
vim.diagnostic.config({
  float = {
    source = true, -- Or "if_many"
  },
  signs = {
    text = {
      [vim.diagnostic.severity.HINT] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.ERROR] = "",
    },
    numhl = {
      [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
      [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
      [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
      [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
    },
  }
})

vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
  pattern = "*.alloy",
  callback = function()
    vim.bo.filetype = "alloy"
  end,
})

-- use hcl for alloy files since the syntax is almost identical and alloy is
-- not in the official treesitter repo
vim.treesitter.language.register("hcl", "alloy")


-- drop default keybindings for lsp that start with gr because i use gr for find references
-- if the bindings are not removed, nvim waits 1s before executing gr
for _, lhs in ipairs({ 'grr', 'gra', 'grn', 'gri', 'grt', 'grx' }) do
  pcall(vim.keymap.del, 'n', lhs)
end
pcall(vim.keymap.del, 'x', 'gra') -- code action also exists in visual mode

-- plugins
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

local mason_spec = {
  "mason-org/mason.nvim",
  config = function()
    local mason = require("mason")
    local registry = require("mason-registry")
    mason.setup()
    local tools = {
      "delve",
      "djlint",
      "golangci-lint",
      "golangci-lint-langserver",
      "gopls",
      "json-lsp",
      "lua-language-server",
      "oxfmt",
      "oxlint",
      "phpantom_lsp",
      "yaml-language-server",
      "ruff",
      "shfmt",
      "tinymist",
      "ty",
      "vtsls",
      "vue-language-server",
    }

    for _, tool in ipairs(tools) do
      local pkg = registry.get_package(tool)
      if not pkg:is_installed() then
        vim.cmd("MasonInstall " .. tool)
      end
    end
  end,
}

local cmp_spec = {
  "hrsh7th/nvim-cmp",
  dependencies = {
    -- snippet engine and corresponding nvim-cmp source
    "L3MON4D3/LuaSnip",
    "saadparwaiz1/cmp_luasnip",

    -- add completions from lsp
    "hrsh7th/cmp-nvim-lsp",

    -- add buffer words completions
    "hrsh7th/cmp-buffer",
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
      ---@diagnostic disable-next-line: missing-fields
      completion = {
        completeopt = "menu,menuone,noinsert",
      },
      mapping = cmp.mapping.preset.insert({
        ["<c-space>"] = cmp.mapping.complete(),
        ["<cr>"] = cmp.mapping.confirm({
          behavior = cmp.ConfirmBehavior.Replace,
          select = true,
        }),
      }),
      sources = {
        { name = "nvim_lsp" },
        { name = "luasnip" },
        { name = "buffer" },
      },
    })
  end,
}

local treesitter_spec = {
  -- highlight, edit, and navigate code
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  dependencies = {
    {
      "nvim-treesitter/nvim-treesitter-textobjects",
      branch = "main",
    },
  },
  config = function()
    local treesitter = require("nvim-treesitter")

    treesitter.install({
      "bash",
      "cpp",
      "c_sharp",
      "css",
      "diff",
      "dockerfile",
      "gdscript",
      "gitcommit",
      "git_config",
      "gitignore",
      "git_rebase",
      "go",
      "gomod",
      "gosum",
      "hcl",
      "html",
      "ini",
      "java",
      "javascript",
      "jsdoc",
      "json",
      "lua",
      "luadoc",
      "make",
      "markdown",
      "markdown_inline",
      "php",
      "python",
      "rasi",
      "regex",
      "rust",
      "sql",
      "ssh_config",
      "svelte",
      "templ",
      "terraform",
      "toml",
      "tsx",
      "twig",
      "typescript",
      "typst",
      "vue",
      "xml",
      "yaml",
      "zsh",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        pcall(vim.treesitter.start)
      end
    })

    local ts_select = require("nvim-treesitter-textobjects.select")

    vim.keymap.set({ "x", "o" }, "af", function()
      ts_select.select_textobject("@function.outer", "textobjects")
    end)

    vim.keymap.set({ "x", "o" }, "if", function()
      ts_select.select_textobject("@function.inner", "textobjects")
    end)
  end,
}

local lspconfig_spec = {
  "neovim/nvim-lspconfig",
  dependencies = {
    "nvimtools/none-ls.nvim",
    "nvimtools/none-ls-extras.nvim",
    "nvim-telescope/telescope.nvim",
    {
      "ray-x/lsp_signature.nvim",
    },
  },
  config = function()
    local vue_language_server_path = vim.fn.stdpath("data")
        .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

    local vue_plugin = {
      name = "@vue/typescript-plugin",
      location = vue_language_server_path,
      languages = { "vue" },
      configNamespace = "typescript",
      enableForWorkspaceTypeScriptVersions = true,
    }

    local function allows_ts_extensions(root_dir)
      local f = io.open(root_dir .. "/tsconfig.json", "r")
      if not f then
        return false
      end
      local text = f:read("*a")
      f:close()
      return text:find('"allowImportingTsExtensions"%s*:%s*true') ~= nil
    end

    local vtsls_config = {
      settings = {
        vtsls = {
          autoUseWorkspaceTsdk = true, -- use ts from node_modules instead of bundled ts
          tsserver = {
            globalPlugins = {
              vue_plugin,
            },
          },
        },
      },
      filetypes = {
        "typescript",
        "javascript",
        "javascriptreact",
        "typescriptreact",
        "vue",
      },
      before_init = function(_, config)
        if config.root_dir and allows_ts_extensions(config.root_dir) then
          config.settings.typescript = vim.tbl_deep_extend("force", config.settings.typescript or {}, {
            preferences = { importModuleSpecifierEnding = "js" },
          })
        end
      end,
    }

    vim.lsp.config("gopls", {
      commands = {
        ["gopls.modify_tags"] = function(command, ctx)
          local client = assert(vim.lsp.get_client_by_id(ctx.client_id))
          local arguments = vim.deepcopy(command.arguments or {})
          local tagArgs = arguments[1]

          -- Only touch "add" requests that didn't specify a transform,
          -- so "Remove struct tags" and explicit transforms pass through unchanged.
          if tagArgs and tagArgs.Add and tagArgs.Add ~= ""
              and (tagArgs.Transform == nil or tagArgs.Transform == "") then
            tagArgs.Transform = "camelcase"
          end

          -- Send straight to the server; client:exec_cmd would loop back into this handler.
          client:request("workspace/executeCommand", {
            command = command.command,
            arguments = arguments,
          }, function(err)
            if err then
              vim.notify("gopls.modify_tags: " .. err.message, vim.log.levels.ERROR)
            end
          end, ctx.bufnr)
        end,
      },
    })



    vim.lsp.config("vtsls", vtsls_config)
    vim.lsp.config("vue_ls", {})

    vim.lsp.config("golangci_lint_ls", {
      init_options = {
        command = {
          "golangci-lint", "run",
          -- "--fast-only",
          "--output.json.path=stdout",
          "--show-stats=false",
        },
      },
    })

    local oxlint_config = {
      root_markers = {
        '.oxlintrc.json',
        '.oxlintrc.jsonc', -- this is not included in the default config
        'oxlint.config.ts',
        'package.json',
        '.git'
      },
      settings = {
        fixKind = "all",
      },
    }


    vim.lsp.config("oxlint", oxlint_config)

    local null_ls = require("null-ls")

    local alloy_source = {
      method = null_ls.methods.FORMATTING,
      filetypes = { "alloy" },
      generator = null_ls.formatter({
        command = "alloy",
        args = { "fmt", "-" },
        to_stdin = true,
      })
    }

    local h = require("null-ls.helpers")


    -- php: fix and format with the project's own mago (vendor/bin/mago via composer),
    -- so the editor uses exactly the same version and mago.toml as ci.
    -- diagnostics come from phpantom, which runs mago lint/analyze itself
    local function mago_root(params)
      return vim.fs.root(params.bufname, { "mago.toml", "composer.json" })
    end

    -- only the project's own mago, never a global one: without vendor/bin/mago
    -- the project does not use mago, so nothing is fixed or formatted
    local function mago_command(params, done)
      local root = mago_root(params)
      local project_mago = root and root .. "/vendor/bin/mago"
      done(project_mago and vim.uv.fs_access(project_mago, "X") and project_mago or nil)
    end


    -- apply safe lint fixes. runs on a temp copy because `mago lint --fix`
    -- writes to disk, even with --stdin-input
    local mago_fix = h.make_builtin({
      name = "mago_fix",
      method = null_ls.methods.FORMATTING,
      filetypes = { "php" },
      generator_opts = {
        command = "mago",
        dynamic_command = mago_command, -- per call, a plain command function is only evaluated once
        args = { "lint", "--fix", "$FILENAME" },
        cwd = mago_root,
        to_temp_file = true,
        from_temp_file = true,
        ignore_stderr = true,       -- mago logs INFO/WARN lines to stderr
        check_exit_code = { 0, 1 }, -- 1 = unfixable issues remain, still fine here
      },
      factory = h.formatter_factory,
    })

    local mago_fmt = h.make_builtin({
      name = "mago_fmt",
      method = null_ls.methods.FORMATTING,
      filetypes = { "php" },
      generator_opts = {
        command = "mago",
        dynamic_command = mago_command,
        args = { "fmt", "--stdin-input", "--stdin-filepath", "$FILENAME" },
        cwd = mago_root,
        to_stdin = true,
        ignore_stderr = true,
      },
      factory = h.formatter_factory,
    })

    local golangci_fmt = {
      name = "golangci_lint_fmt",
      method = null_ls.methods.FORMATTING,
      filetypes = { "go" },
      generator = {
        async = true,
        fn = function(params, done)
          local dir = vim.fs.dirname(params.bufname)

          -- "_" prefix: go tooling (gopls, go build) ignores the file. golangci-lint fmt
          -- formats it, but silently skips files starting with "." (like none-ls' temp files)
          local tmp = string.format("%s/_nvimfmt_%d_%s", dir, math.random(100000, 999999),
            vim.fs.basename(params.bufname))

          vim.fn.writefile(params.content, tmp)

          vim.system({ "golangci-lint", "fmt", tmp }, { cwd = dir }, function(res)
            local file = io.open(tmp, "r")
            local text = file and file:read("a")
            if file then
              file:close()
            end
            os.remove(tmp)

            if res.code ~= 0 or not text then
              return done()
            end
            done({ { text = text } })
          end)
        end,
      },
    }


    null_ls.setup({
      sources = {
        -- formatting for python (linting is handled by ruff lsp itself)
        require("none-ls.formatting.ruff"),

        golangci_fmt,

        -- php: fix first, then format (order matters)
        mago_fix,
        mago_fmt,

        alloy_source,

        null_ls.builtins.formatting.opentofu_fmt,

        -- format and lint twig templates
        null_ls.builtins.formatting.djlint.with({
          filetypes = { "twig" },
        }),
        null_ls.builtins.diagnostics.djlint.with({
          filetypes = { "twig" },
        }),

        -- packer files
        null_ls.builtins.formatting.packer,

        -- bash scripts
        null_ls.builtins.formatting.shfmt,

        -- c files
        null_ls.builtins.formatting.clang_format,
      },
    })

    local typst_font_paths_env = os.getenv("TYPST_FONT_PATHS")
    local typst_font_paths = nil
    if typst_font_paths_env ~= nil then
      typst_font_paths = { typst_font_paths_env }
    end

    vim.lsp.config("tinymist", {
      settings = {
        formatterMode = "typstyle",
        exportPdf = "onType",
        semanticTokens = "disable",
        fontPaths = typst_font_paths,
      },
    })

    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          -- make the language server recognize the "vim" global
          diagnostics = {
            globals = {
              "vim",
            },
          },
          workspace = {
            -- make the languages server aware of runtime files
            library = {
              [vim.fn.expand("$VIMRUNTIME/lua")] = true,
              [vim.fn.stdpath("config") .. "/lua"] = true,
            },
          },
        },
      },
    })


    -- phpantom runs mago lint/analyze itself and shows the results as diagnostics.
    -- its built-in formatter is turned off: it embeds its own mago-formatter version,
    -- formatting goes through none-ls with the project's mago instead (same as ci)
    vim.lsp.config("phpantom_lsp", {
      handlers = (function()
        local function tidy(diagnostics, uri, client_id)
          local bufnr = vim.uri.to_buf(uri)
          local encoding = vim.lsp.get_client_by_id(client_id).offset_encoding
          for _, diagnostic in ipairs(diagnostics or {}) do
            -- mago's message continues with an annotation, notes and help text.
            -- keep the first line, the full explanation is in `vendor/bin/mago lint/analyze`
            if (diagnostic.source or ""):find("^mago") then
              diagnostic.message = diagnostic.message:match("^[^\n]*")
            end

            -- mago marks some issues on a whole function or class (e.g. missing-return-type),
            -- neovim would show them on every line of the body. keep only their first line
            local start = diagnostic.range.start
            if diagnostic.range["end"].line > start.line then
              local line = vim.api.nvim_buf_is_loaded(bufnr)
                  and vim.api.nvim_buf_get_lines(bufnr, start.line, start.line + 1, false)[1]
              diagnostic.range["end"] = {
                line = start.line,
                character = line and vim.str_utfindex(line, encoding) or start.character,
              }
            end
          end
        end

        return {
          -- phpantom uses pull diagnostics (neovim asks for them)
          ["textDocument/diagnostic"] = function(err, result, ctx)
            if result and result.items then
              tidy(result.items, ctx.params.textDocument.uri, ctx.client_id)
            end
            return vim.lsp.diagnostic.on_diagnostic(err, result, ctx)
          end,
          ["textDocument/publishDiagnostics"] = function(err, result, ctx)
            tidy(result.diagnostics, result.uri, ctx.client_id)
            return vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
          end,
        }
      end)(),
      on_attach = function(client)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end,
    })


    vim.lsp.config("yamlls", {
      settings = {
        redhat = {
          telemetry = {
            enabled = false,
          },
        },
      },
    })

    vim.lsp.enable({
      "ty",
      "yamlls",
      "vtsls",
      "gopls",
      "golangci_lint_ls",
      "ruff",
      "phpantom_lsp",
      "tinymist",
      "lua_ls",
      "jsonls",
      "oxfmt",
      "oxlint",
      "gdscript",
      "clangd",
      "vue_ls",
    })

    local lsp_signature = require("lsp_signature")
    lsp_signature.setup({
      bind = true,
      hint_enable = false, -- disable virtual text hint
      doc_lines = 0,       -- no doc lines, less noise
      handler_opts = {
        border = "none",   -- disable border so it matches the style of hover info
      },
    })
  end,
}

local telescope_spec = {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    "nvim-tree/nvim-web-devicons",
  },
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")
    telescope.setup({
      defaults = {
        sorting_strategy = "ascending",
        layout_config = {
          prompt_position = "top",
        },
        mappings = {
          i = {
            ["<esc>"] = actions.close,
          },
        },
      },
    })

    telescope.load_extension("fzf")

    vim.keymap.set("n", "<leader>h", require("telescope.builtin").oldfiles)
    vim.keymap.set("n", "<leader>b", require("telescope.builtin").buffers)
    vim.keymap.set("n", "<leader>f", require("telescope.builtin").find_files)
    vim.keymap.set("n", "<leader>g", require("telescope.builtin").live_grep)
    vim.keymap.set("n", "<leader>p", require("telescope.builtin").commands)
    vim.keymap.set("n", "<leader>sd", require("telescope.builtin").diagnostics)
    vim.keymap.set("n", "<leader>sr", require("telescope.builtin").resume)
  end,
}

local render_markdown_spec = {
  "MeanderingProgrammer/render-markdown.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  ft = { "markdown" },
  opts = {
    sign = {
      enabled = false,
    }
  }
}

require("lazy").setup({
  cmp_spec,
  treesitter_spec,
  render_markdown_spec,
  telescope_spec,
  mason_spec,
  "justinmk/vim-dirvish",
  lspconfig_spec,
}, {
  change_detection = {
    notify = false,
  },
})

-- autofixing for oxlint requires us to call the oxc.fixAll command manually
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = { "*.js", "*.ts", "*.vue" },
  group = vim.api.nvim_create_augroup("OxlintFixOnSave", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_clients({ name = "oxlint", bufnr = ev.buf })[1]
    if not client then
      return
    end

    local result = client:request_sync("workspace/executeCommand", {
      command = "oxc.fixAll",
      arguments = { { uri = vim.uri.from_buf(ev.buf) } },
    }, 1000, ev.buf)

    if result and result.err then
      vim.notify(result.err.message, vim.log.levels.ERROR)
    end
  end,
})

-- vim.lsp.log.set_level 'trace'
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    local allowed_format_client_names = { "null-ls", "lua_ls", "oxfmt", "tinymist", "typelang" }

    -- tinymist uses dynamic registration which doesnt work with neovim
    -- https://github.com/Myriad-Dreamin/tinymist/issues/2039
    if (client:supports_method("textDocument/formatting", ev.buf) or client.name == "tinymist") and vim.tbl_contains(allowed_format_client_names, client.name) then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({
            filter = function(format_client)
              return format_client.name == client.name
            end
          })
        end,
      })
    end

    local nmap = function(keys, func)
      vim.keymap.set("n", keys, func, { buffer = ev.buf, noremap = true })
    end

    local vmap = function(keys, func)
      vim.keymap.set("v", keys, func, { buffer = ev.buf, noremap = true })
    end

    nmap("<leader>r", vim.lsp.buf.rename)

    nmap("<leader>a", function()
      vim.lsp.buf.code_action({
        filter = function(action)
          return not action.disabled
        end,
      })
    end)

    nmap("<leader>e", vim.lsp.buf.hover)
    nmap("gD", vim.lsp.buf.declaration)
    nmap("gd", require("telescope.builtin").lsp_definitions)
    nmap("gr", require("telescope.builtin").lsp_references)
    nmap("gi", require("telescope.builtin").lsp_implementations)
    nmap("gy", require("telescope.builtin").lsp_type_definitions)
    vmap("<leader>a", vim.lsp.buf.code_action)
  end,
})

local local_file = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_file) == 1 then
  dofile(local_file)
end
