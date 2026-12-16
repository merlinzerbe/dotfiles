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

vim.cmd("syntax manual") -- no automatic regex syntax highlighting, only highlight where we have treesitter
-- except dirvish: it hides the directory part of each path with a syntax rule
vim.api.nvim_command("autocmd FileType dirvish setlocal syntax=dirvish")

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
vim.cmd("autocmd FileType php                                   setlocal ts=4 et")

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
      callback = function(ev)
        if pcall(vim.treesitter.start) then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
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


    -- go: add `//nolint:<linters> // ` above the current line, for the golangci-lint
    -- linters reported on it. via <leader>ln or a code action, then type the reason
    local function golangci_linters_on_line(bufnr, lnum)
      local linters, seen = {}, {}
      for _, d in ipairs(vim.diagnostic.get(bufnr, { lnum = lnum })) do
        local ns = vim.diagnostic.get_namespace(d.namespace)
        local name = d.source -- golangci-lint-langserver puts the linter name here
        if ns and ns.name and ns.name:lower():find("golangci", 1, true)
            and type(name) == "string" and name ~= "" and not seen[name] then
          seen[name] = true
          table.insert(linters, name)
        end
      end
      return linters
    end

    -- inserts the comment above `row` (1-based), then insert mode to type the reason
    local function insert_nolint(bufnr, row, linters)
      local lnum = row - 1
      local line = vim.api.nvim_buf_get_lines(bufnr, lnum, lnum + 1, false)[1] or ""
      local comment = line:match("^%s*") .. "//nolint:" .. table.concat(linters, ",") .. " // "

      vim.api.nvim_buf_set_lines(bufnr, lnum, lnum, false, { comment })
      -- the new comment now occupies `row`; the original line moved down
      vim.api.nvim_win_set_cursor(0, { row, #comment })
      vim.cmd("startinsert!")
    end

    local function nolint_above()
      local bufnr = vim.api.nvim_get_current_buf()
      local row = vim.api.nvim_win_get_cursor(0)[1]
      local linters = golangci_linters_on_line(bufnr, row - 1)
      if #linters == 0 then
        return vim.notify("No golangci-lint diagnostics on this line", vim.log.levels.INFO)
      end
      insert_nolint(bufnr, row, linters)
    end

    local golangci_nolint = {
      name = "golangci_nolint",
      method = null_ls.methods.CODE_ACTION,
      filetypes = { "go" },
      generator = {
        fn = function(params)
          local linters = golangci_linters_on_line(params.bufnr, params.row - 1)
          if #linters == 0 then
            return
          end
          return {
            {
              title = "Ignore " .. table.concat(linters, ", ") .. " for this line",
              action = function()
                insert_nolint(params.bufnr, params.row, linters)
              end,
            },
          }
        end,
      },
    }

    null_ls.setup({
      sources = {

        golangci_fmt,
        golangci_nolint,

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

      },
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("Nolint", { clear = true }),
      pattern = "go",
      callback = function(ev)
        vim.keymap.set("n", "<leader>ln", nolint_above, {
          buffer = ev.buf,
          desc = "golangci-lint: nolint above line",
        })
      end,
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

-- ruff: apply its lint fixes (e.g. splitting `import os, sys`) before it formats on save
vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.py",
  group = vim.api.nvim_create_augroup("RuffFixOnSave", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_clients({ name = "ruff", bufnr = ev.buf })[1]
    if not client then
      return
    end

    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    params.context = { only = { "source.fixAll.ruff" }, diagnostics = {} }
    local result = client:request_sync("textDocument/codeAction", params, 1000, ev.buf)

    for _, action in ipairs(result and result.result or {}) do
      if not action.edit and client:supports_method("codeAction/resolve") then
        local resolved = client:request_sync("codeAction/resolve", action, 1000, ev.buf)
        action = resolved and resolved.result or action
      end
      if action.edit then
        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
      end
    end
  end,
})

-- autofixing for oxlint requires us to call the oxc.fixAll command manually. it only
-- applies safe fixes (fixKind only controls which fixes are offered as code actions).
-- no file pattern: it runs wherever oxlint is attached (also tsx, jsx, mjs, svelte, astro)
vim.api.nvim_create_autocmd("BufWritePre", {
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

    local allowed_format_client_names = { "null-ls", "lua_ls", "oxfmt", "tinymist", "ruff", "clangd" }

    -- check formatting support on save, not on attach: some servers (e.g. ruff,
    -- tinymist) only register it dynamically after attaching
    if vim.tbl_contains(allowed_format_client_names, client.name) then
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = ev.buf,
        callback = function()
          if client:supports_method("textDocument/formatting", ev.buf) then
            vim.lsp.buf.format({
              filter = function(format_client)
                return format_client.name == client.name
              end
            })
          end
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

-- fill a go struct literal (gopls "Fill Foo") or a ts/js object literal (vtsls) with
-- all its properties set to zero values: <leader>cf, <C-f> in insert mode, or :FillStruct
do
  local M = {}

  M.opts = {
    keymaps = { n = "<leader>cf", i = "<C-f>" }, -- set a mode to false to skip it
    -- TS: also fill optional (`foo?:`) properties. When false, the TS
    -- "Add missing properties" quickfix is tried first (required props only).
    include_optional = false,
    -- print how long each LSP round-trip takes
    debug = false,
  }

  local ms = vim.lsp.protocol.Methods
  local Kind = vim.lsp.protocol.CompletionItemKind
  local WARN = vim.log.levels.WARN

  local function notify(msg, level)
    vim.notify("fill: " .. msg, level or vim.log.levels.INFO)
  end

  local t0 = 0
  local function trace(msg)
    if M.opts.debug then
      print(string.format("fill: %6.1f ms  %s", (vim.uv.hrtime() - t0) / 1e6, msg))
    end
  end

  local function get_client(bufnr, names)
    for _, name in ipairs(names) do
      local c = vim.lsp.get_clients({ bufnr = bufnr, name = name })[1]
      if c then return c end
    end
  end

  -- Apply a code action, resolving it first if the server deferred the edit.
  local function apply_action(client, action, bufnr)
    local function run(a)
      if a.edit then
        vim.lsp.util.apply_workspace_edit(a.edit, client.offset_encoding)
      end
      if a.command then
        -- CodeAction.command is a Command; a bare Command has command = "<string>"
        local cmd = type(a.command) == "table" and a.command or a
        client:exec_cmd(cmd, { bufnr = bufnr })
      end
      trace("applied")
    end
    if not action.edit and client:supports_method(ms.codeAction_resolve) then
      trace("resolving " .. action.title)
      client:request(ms.codeAction_resolve, action, function(err, resolved)
        trace("resolved")
        if err then return notify(err.message, vim.log.levels.ERROR) end
        run(resolved or action)
      end, bufnr)
    else
      run(action)
    end
  end

  ---------------------------------------------------------------------------
  -- Go: delegate to gopls' fillstruct code action
  ---------------------------------------------------------------------------

  local function fill_go(bufnr)
    local client = get_client(bufnr, { "gopls" })
    if not client then return notify("gopls not attached", WARN) end

    local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
    params.context = {
      only = { "refactor.rewrite.fillStruct", "refactor.rewrite" },
      diagnostics = {},
      triggerKind = 1, -- Invoked
    }

    client:request(ms.textDocument_codeAction, params, function(err, actions)
      trace("gopls codeAction response")
      if err then return notify(err.message, vim.log.levels.ERROR) end
      actions = actions or {}
      local pick
      for _, a in ipairs(actions) do -- newer gopls: precise kind
        if a.kind == "refactor.rewrite.fillStruct" then
          pick = a; break
        end
      end
      if not pick then -- older gopls: match on title, skip "Fill switch"
        for _, a in ipairs(actions) do
          if a.title:match("^Fill ") and not a.title:match("^Fill switch") then
            pick = a; break
          end
        end
      end
      if not pick then return notify("no struct literal to fill here", WARN) end
      apply_action(client, pick, bufnr)
    end, bufnr)
  end

  ---------------------------------------------------------------------------
  -- TypeScript: zero values from type strings
  ---------------------------------------------------------------------------

  -- split on `sep` at nesting depth 0 (ignores `=>`)
  local function split_top(s, sep)
    local parts, depth, start = {}, 0, 1
    for i = 1, #s do
      local c = s:sub(i, i)
      if c == "(" or c == "[" or c == "{" or c == "<" then
        depth = depth + 1
      elseif c == ")" or c == "]" or c == "}" or (c == ">" and s:sub(i - 1, i - 1) ~= "=") then
        depth = depth - 1
      elseif c == sep and depth == 0 then
        table.insert(parts, vim.trim(s:sub(start, i - 1)))
        start = i + 1
      end
    end
    table.insert(parts, vim.trim(s:sub(start)))
    return vim.tbl_filter(function(p) return p ~= "" end, parts)
  end

  local SIMPLE = {
    string = '""',
    number = "0",
    bigint = "0n",
    boolean = "false",
    any = "undefined",
    unknown = "undefined",
    undefined = "undefined",
    void = "undefined",
    null = "null",
    object = "{}",
    symbol = "Symbol()",
    Date = "new Date()",
    RegExp = "/(?:)/",
  }

  local function zero(t)
    if not t then return "undefined" end
    t = vim.trim(t)

    local parts = split_top(t, "|")
    if #parts > 1 then
      if vim.tbl_contains(parts, "undefined") then return "undefined" end
      if vim.tbl_contains(parts, "null") then return "null" end
      return zero(parts[1]) -- e.g. "a" | "b" -> "a"
    end
    t = parts[1] or t

    if SIMPLE[t] then return SIMPLE[t] end
    -- literal types
    if t:match('^".*"$') or t:match("^'.*'$") or t:match("^%-?[%d.]+n?$") or t == "true" or t == "false" then
      return t
    end
    if t:match("^`") then return '""' end
    if t:match("^readonly%s") then return zero((t:gsub("^readonly%s+", ""))) end
    if t:match("%[%]$") or t:match("^Array<") or t:match("^ReadonlyArray<") then return "[]" end

    local tuple = t:match("^%[(.*)%]$")
    if tuple then
      local vals = {}
      for _, el in ipairs(split_top(tuple, ",")) do
        if el:match("^%.%.%.") or el:match("%?$") or el:match("^[%w_$]+%?:") then break end -- rest/optional
        el = el:gsub("^[%w_$]+%??:%s*", "")                                                 -- named tuple member
        table.insert(vals, zero(el))
      end
      return "[" .. table.concat(vals, ", ") .. "]"
    end

    if (t:match("^%(") or t:match("^<")) and t:find("=>", 1, true) then return "() => {}" end
    local inner = t:match("^%((.*)%)$")
    if inner then return zero(inner) end

    for _, ctor in ipairs({ "Map", "Set", "WeakMap", "WeakSet" }) do
      if t == ctor or t:match("^" .. ctor .. "<") then return "new " .. ctor .. "()" end
    end
    local p = t:match("^Promise<(.*)>$")
    if p then return "Promise.resolve(" .. zero(p) .. ")" end

    return "{}" -- object types, Record<>, interfaces, unknown aliases
  end

  ---------------------------------------------------------------------------
  -- TypeScript: locating the object literal
  ---------------------------------------------------------------------------

  local STOP = { program = true, statement_block = true, class_body = true }

  local function statement_of(node)
    while node:parent() and not STOP[node:parent():type()] do node = node:parent() end
    return node
  end

  local function find_object(bufnr)
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    row = row - 1
    local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
    -- insert mode puts the cursor past the last char; look at the last char instead
    if col >= #line then col = math.max(#line - 1, 0) end

    local ok, node = pcall(vim.treesitter.get_node, {
      bufnr = bufnr, pos = { row, col }, ignore_injections = false,
    })
    if not ok or not node then return end
    local n = node
    while n do
      if n:type() == "object" then return n end
      n = n:parent()
    end
    -- cursor not inside braces (e.g. on `const x: Foo = {}`): take the first object in the statement
    local function dfs(x)
      if x:type() == "object" then return x end
      for c in x:iter_children() do
        local r = dfs(c)
        if r then return r end
      end
    end
    local stmt = statement_of(node)
    if not stmt:parent() then return end -- reached the root: don't grab an unrelated object
    return dfs(stmt)
  end

  ---------------------------------------------------------------------------
  -- TypeScript strategy 1: "Add missing properties" quickfix
  ---------------------------------------------------------------------------

  local function before_or_eq(r1, c1, r2, c2)
    return r1 < r2 or (r1 == r2 and c1 <= c2)
  end

  -- The TS error for `const x: Foo = {}` sits on `x`, not on the braces, so a
  -- plain code_action() with the cursor inside `{}` never sees it. We collect the
  -- diagnostics that belong to this object and pass them explicitly.
  local function try_quickfix(client, bufnr, obj, cb)
    local osr, osc = obj:range()
    local parent = obj:parent() or obj
    local psr, psc, per, pec = parent:range()

    local namespaces = {
      [vim.lsp.diagnostic.get_namespace(client.id, false)] = true,
      [vim.lsp.diagnostic.get_namespace(client.id, true)] = true,
    }

    local diags = {}
    for _, d in ipairs(vim.diagnostic.get(bufnr)) do
      local lsp = d.user_data and d.user_data.lsp
      if lsp and namespaces[d.namespace]
          and before_or_eq(psr, psc, d.lnum, d.col) -- inside the parent node
          and before_or_eq(d.end_lnum or d.lnum, d.end_col or d.col, per, pec)
          and before_or_eq(d.lnum, d.col, osr, osc) -- but not from a nested object
      then
        table.insert(diags, lsp)
      end
    end
    trace(#diags .. " diagnostic(s) for this object")
    if #diags == 0 then return cb(false) end

    local params = {
      textDocument = vim.lsp.util.make_text_document_params(bufnr),
      range = diags[1].range,
      context = { only = { "quickfix" }, diagnostics = diags, triggerKind = 1 },
    }
    client:request(ms.textDocument_codeAction, params, function(err, actions)
      trace("quickfix response")
      if err then return cb(false) end
      for _, a in ipairs(actions or {}) do
        if a.title:match("^Add missing propert") or a.title:match("^Add missing attribute") then
          apply_action(client, a, bufnr)
          return cb(true)
        end
      end
      cb(false)
    end, bufnr)
  end

  ---------------------------------------------------------------------------
  -- TypeScript strategy 2: ask for completions inside `{` and fill from them
  ---------------------------------------------------------------------------

  local function indent_unit()
    return vim.bo.expandtab and string.rep(" ", vim.fn.shiftwidth()) or "\t"
  end

  local function insert_entries(bufnr, obj, entries)
    local sr, sc, er, ec = obj:range()
    local base = vim.api.nvim_buf_get_lines(bufnr, sr, sr + 1, false)[1]:match("^%s*")
    local inner = base .. indent_unit()

    local members = {}
    for child in obj:iter_children() do
      if child:named() and child:type() ~= "comment" then table.insert(members, child) end
    end

    -- `{}` -> expanded multi-line object
    if #members == 0 then
      local lines = { "{" }
      for _, e in ipairs(entries) do table.insert(lines, inner .. e .. ",") end
      table.insert(lines, base .. "}")
      vim.api.nvim_buf_set_text(bufnr, sr, sc, er, ec, lines)
      return
    end

    local last = members[#members]
    local _, _, at_r, at_c = last:range()
    local nxt = last:next_sibling()
    local has_comma = nxt and nxt:type() == ","
    if has_comma then _, _, at_r, at_c = nxt:range() end

    -- `{ a: 1 }` -> `{ a: 1, b: 0 }`
    if sr == er then
      local text = (has_comma and " " or ", ") .. table.concat(entries, ", ")
      vim.api.nvim_buf_set_text(bufnr, at_r, at_c, at_r, at_c, { text })
      return
    end

    -- multi-line: new lines after the last member
    local lines = { has_comma and "" or "," }
    for _, e in ipairs(entries) do table.insert(lines, inner .. e .. ",") end
    local rest = vim.api.nvim_buf_get_lines(bufnr, at_r, at_r + 1, false)[1]:sub(at_c + 1)
    local ws = rest:match("^(%s*)}")
    if ws then -- closing brace shares the line with the last member: give it its own line
      table.insert(lines, base)
      vim.api.nvim_buf_set_text(bufnr, at_r, at_c, at_r, at_c + #ws, lines)
    else
      vim.api.nvim_buf_set_text(bufnr, at_r, at_c, at_r, at_c, lines)
    end
  end

  -- "(property) Foo.bar?: string" -> "string";  "(method) ..." -> "__method"
  local function item_type(item)
    local d = item.detail
    if not d then return nil end
    local kind, rest = d:match("^%(([%w ]+)%)%s*(.*)$")
    if not kind then return nil end
    if kind == "method" then return "__method" end
    local _, colon_end = rest:find("%??:%s*")
    return colon_end and rest:sub(colon_end + 1) or nil
  end

  local function is_optional(item)
    return item.label:match("%?$") ~= nil or (item.detail or ""):match("^%([%w ]+%)%s*[^:(]-%?:") ~= nil
  end

  local function prop_name(item)
    local name = item.label:gsub("%?$", "")
    if not name:match("^[%a_$][%w_$]*$") and not name:match('^".*"$') and not name:match("^'.*'$") then
      name = string.format("%q", name)
    end
    return name
  end

  local function fill_via_completion(client, bufnr, obj)
    local row, col = obj:start() -- the `{`
    local tick = vim.api.nvim_buf_get_changedtick(bufnr)
    local params = {
      textDocument = vim.lsp.util.make_text_document_params(bufnr),
      position = {
        line = row,
        character = vim.lsp.util.character_offset(bufnr, row, col + 1, client.offset_encoding),
      },
      context = { triggerKind = 1 },
    }

    client:request(ms.textDocument_completion, params, function(err, result)
      trace("completion response")
      if err then return notify(err.message, vim.log.levels.ERROR) end
      local items = result and (result.items or result) or {}

      local wanted, seen = {}, {}
      for _, it in ipairs(items) do
        if (it.kind == Kind.Property or it.kind == Kind.Field or it.kind == Kind.Method)
            and not seen[it.label] then
          seen[it.label] = true
          table.insert(wanted, it)
        end
      end
      if #wanted == 0 then return notify("no missing properties found", WARN) end

      local resolved, pending = {}, #wanted
      local function finish()
        trace(#wanted .. " item(s) resolved")
        if vim.api.nvim_buf_get_changedtick(bufnr) ~= tick then
          return notify("buffer changed, aborting", WARN)
        end
        local entries = {}
        for _, it in ipairs(resolved) do
          if M.opts.include_optional or not is_optional(it) then
            local ty = item_type(it)
            local val = ty == "__method" and "() => {}" or zero(ty)
            table.insert(entries, prop_name(it) .. ": " .. val)
          end
        end
        if #entries == 0 then return notify("nothing to fill (only optional props left)") end
        insert_entries(bufnr, obj, entries)
      end

      local can_resolve = client:supports_method(ms.completionItem_resolve)
      for i, it in ipairs(wanted) do
        local function done(r)
          resolved[i] = r or it
          pending = pending - 1
          if pending == 0 then finish() end
        end
        if it.detail or not can_resolve then
          done(it)
        else
          client:request(ms.completionItem_resolve, it, function(e, r) done(not e and r or nil) end, bufnr)
        end
      end
    end, bufnr)
  end

  local function fill_ts(bufnr)
    local client = get_client(bufnr, { "vtsls", "ts_ls", "tsserver", "vue_ls", "volar" })
    if not client then return notify("vtsls not attached", WARN) end
    local obj = find_object(bufnr)
    if not obj then return notify("no object literal under cursor", WARN) end

    if M.opts.include_optional then return fill_via_completion(client, bufnr, obj) end
    try_quickfix(client, bufnr, obj, function(applied)
      if not applied then fill_via_completion(client, bufnr, obj) end
    end)
  end

  ---------------------------------------------------------------------------

  local TS_FT = { typescript = true, typescriptreact = true, javascript = true, javascriptreact = true, vue = true }

  function M.fill()
    t0 = vim.uv.hrtime()
    local bufnr = vim.api.nvim_get_current_buf()
    local ft = vim.bo[bufnr].filetype
    if ft == "go" then return fill_go(bufnr) end
    if TS_FT[ft] then return fill_ts(bufnr) end
    notify("unsupported filetype: " .. ft, WARN)
  end

  function M.setup(opts)
    M.opts = vim.tbl_deep_extend("force", M.opts, opts or {})
    vim.api.nvim_create_user_command("FillStruct", M.fill, { desc = "Fill struct / object literal" })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("FillStruct", { clear = true }),
      pattern = { "go", "typescript", "typescriptreact", "javascript", "javascriptreact", "vue" },
      callback = function(ev)
        for mode, lhs in pairs(M.opts.keymaps) do
          if lhs then
            vim.keymap.set(mode, lhs, M.fill, { buffer = ev.buf, nowait = true, desc = "Fill struct / object literal" })
          end
        end
      end,
    })
  end

  M.setup({ include_optional = true })
end

local local_file = vim.fn.stdpath("config") .. "/local.lua"
if vim.fn.filereadable(local_file) == 1 then
  dofile(local_file)
end
