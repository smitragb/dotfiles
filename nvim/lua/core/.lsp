local M = {}

function M.on_attach(client, bufnr) 
   local map = function(mode, lhs, rhs, desc, opts)
      opts = opts or {}
      opts.buffer = bufnr
      opts.silent = true
      opts.desc = desc
      vim.keymap.set(mode, lhs, rhs, desc)
   end

   local telescope = require("telescope.builtin")

   -- To go back from any of the options, press <C-t>
   map('n', 'gd', telescope.lsp_definitions, "[G]oto [D]efinitions")
   map('n', 'gr', telescope.lsp_references, "[G]oto [R]eferences")
   map('n', 'gi', telescope.lsp_implementations, "[G]oto [I]mplementations")
   map('n', '<leader>D', telescope.lsp_type_definitions, "Type [D]efinitions")
   map('n', '<leader>ws', telescope.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")

   -- Actions
   map('n', '<leader>rn', vim.lsp.buf.rename, "[R]e[n]ame")
   map({'n', 'x'}, '<leader>ca', vim.lsp.buf.code_action, "[C]ode [A]ction")

   -- Misc LSP stuff
   map('n', 'gD', vim.lsp.buf.declaration, "[G]oto [D]eclaration")
   map('n', 'K', vim.lsp.buf.hover, "Hover")

   -- Formatting
   map('n', "<leader>fm", function()
      vim.lsp.buf.format({async = true})
   end, "Format (Aysnc)")

   map('n', "<leader>fM", function()
      vim.lsp.buf.format({async = false})
   end, "Format (sync)")
   
   if client and client:supports_method("textDocument/documentHighlight") then
      local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight-' .. bufnr, { clear = false })

      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
         buffer = bufnr,
         group = highlight_augroup,
         callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
         buffer = bufnr,
         group = highlight_augroup,
         callback = vim.lsp.buf.clear_references,
      })
   end

   -- The following code creates a keymap to toggle inlay hints in your
   -- code, if the language server you are using supports them
   if client and client:supports_method("textDocument/inlayHint") then
      map('<leader>th', function()
         vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = bufnr })
      end, '[T]oggle Inlay [H]ints')
   end
end

function M.capabilities()
   local caps = vim.lsp.protocol.make_client_capabilities()
   local ok, blink = pcall(require, "blink.cmp")
   if ok then
      return blink.get_lsp_capabilities(caps)
   end
   return caps
end

return M
