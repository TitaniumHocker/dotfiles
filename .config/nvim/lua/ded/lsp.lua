local key = require("ded.keymaps")

key.nmap("<leader>e", "<cmd>lua vim.diagnostic.open_float()<CR>")
key.nmap("[d", "<cmd>lua vim.diagnostic.goto_prev()<CR>")
key.nmap("]d", "<cmd>lua vim.diagnostic.goto_next()<CR>")
key.nmap("<leader>q", "<cmd>lua vim.diagnostic.setloclist()<CR>")

vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    callback = function(ev)
        key.bnmap(ev.buf, "<A-c>", "<Cmd>setlocal bufhidden=unload<CR><Cmd>close!<CR>")
    end,
})

local on_attach = function(client, bufnr)
    -- See `:help vim.lsp.*` for documentation on any of the below functions
    key.bnmap(bufnr, "gD", "<cmd>lua vim.lsp.buf.declaration()<CR>")
    key.bnmap(bufnr, "gd", "<cmd>lua vim.lsp.buf.definition()<CR>")
    key.bnmap(bufnr, "gr", "<cmd>lua vim.lsp.buf.references()<CR>")
    key.bnmap(bufnr, "gi", "<cmd>lua vim.lsp.buf.implementation()<CR>")
    key.bnmap(bufnr, "K", "<cmd>lua vim.lsp.buf.hover()<CR>")
    key.bnmap(bufnr, "<C-k>", "<cmd>lua vim.lsp.buf.signature_help()<CR>")
    key.bnmap(bufnr, "<leader>D", "<cmd>lua vim.lsp.buf.type_definition()<CR>")
    key.bnmap(bufnr, "<leader>rn", "<cmd>lua vim.lsp.buf.rename()<CR>")
    key.bnmap(bufnr, "<leader>ca", "<cmd>lua vim.lsp.buf.code_action()<CR>")
    key.bnmap(bufnr, "<leader>b", "<cmd>lua vim.lsp.buf.format()<CR>")
end

local setup = function(name, settings)
    vim.lsp.config(name, {
        on_attach = on_attach,
        settings = settings,
        autostart = true,
    })
    vim.lsp.enable(name)
end

return { setup = setup }
