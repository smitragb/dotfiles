return {
   "mason-org/mason-lspconfig.nvim",
   opts = {
      ensure_installed = {
         "lua_ls",
         "clangd",
         "rust_analyzer",
         "jedi_language_server",
      },
   },
   dependencies = {
      {
         "mason-org/mason.nvim",
         opts = {
            ui = {
               icons = {
                  package_installed = "✓",
                  package_pending = "➜",
                  package_uninstalled = "✗"
               }
            }
         }
      },
      "neovim/nvim-lspconfig",
   },
   config = function(_, opts)
      require("mason-lspconfig").setup(opts)

      -- Get blink.cmp capabilities
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      -- Setup LspAttach autocmd for keybindings
      vim.api.nvim_create_autocmd("LspAttach", {
         group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
         callback = function(event)
            local map = function(mode, lhs, rhs, desc)
               vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = "LSP: " .. desc })
            end

            local telescope = require("telescope.builtin")
            -- Navigation
            map('n', 'gd', vim.lsp.buf.definition, 'Go to definition')
            map('n', 'gi', telescope.lsp_implementations, 'Go to implementation')
            map('n', 'gr', vim.lsp.buf.references, 'Go to references')
            map('n', 'gt', vim.lsp.buf.type_definition, 'Go to type definition')
            map('n', '<leader>D', telescope.lsp_type_definitions, 'Type [D]efinitions')
            map('n', '<leader>ds', telescope.lsp_document_symbols, '[D]ocument [S]ymbols')

            -- Information
            map('n', 'K', function ()
               vim.lsp.buf.hover({
                  border = 'rounded',
                  max_height = 50,
                  max_width = 100,
                  close_events = { "CursorMoved", "BufLeave", "WinLeave", "LSPDetach" },
                  pad = { 3, 3, 3, 3 },
               })
            end, 'Hover documentation')
            map('n', '<C-k>', vim.lsp.buf.signature_help, 'Signature help')
            map('i', '<C-k>', vim.lsp.buf.signature_help, 'Signature help')

            -- Actions
            map('n', '<leader>ca', vim.lsp.buf.code_action, 'Code action')
            map('v', '<leader>ca', vim.lsp.buf.code_action, 'Code action')
            map('n', '<leader>rn', vim.lsp.buf.rename, 'Rename symbol')
            map('n', '<leader>f', function() vim.lsp.buf.format({ async = true }) end, 'Format buffer')

            -- Diagnostics
            map('n', '[d', function ()
               vim.diagnostic.jump({ count=1, float=true })
            end, 'Previous diagnostic')

            map('n', ']d', function ()
               vim.diagnostic.jump({ count=1, float=true })
            end, 'Next diagnostic')
            map('n', '<leader>d', vim.diagnostic.open_float, 'Show diagnostic')
            map('n', '<leader>q', vim.diagnostic.setloclist, 'Diagnostic list')
         end,
      })

      -- Default config for all servers
      vim.lsp.config('*', {
         capabilities = capabilities,
      })

      -- Configure diagnostic display
      vim.diagnostic.config({
         virtual_text = {
            prefix = '●',
            spacing = 4,
         },
         signs = true,
         underline = true,
         update_in_insert = false,
         severity_sort = true,
         float = {
            border = 'rounded',
            header = '',
            prefix = '',
         },
      })

      -- Customize diagnostic signs
      local signs = { Error = "󰅚 ", Warn = "󰀪 ", Hint = "󰌶 ", Info = " " }
      for type, icon in pairs(signs) do
         local hl = "DiagnosticSign" .. type
         vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
      end

      vim.lsp.config('lua_ls', {
         settings = {
            Lua = {
               runtime = { version = 'LuaJIT', },
               diagnostics = { globals = { 'vim' }, },
               workspace = {
                  library = vim.api.nvim_get_runtime_file("", true),
                  checkThirdParty = false,
               },
               telemetry = { enable = false, },
            },
         },
      })
   end,
}
