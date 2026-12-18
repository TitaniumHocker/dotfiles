-- Load before tree.lua and lspconfigs.lua: both use integrations configured here.
local nmap = require("ded.keymaps").nmap

require("mini.icons").setup()
MiniIcons.mock_nvim_web_devicons()
require("mini.statusline").setup()
require("mini.tabline").setup({
    format = function(buf, label)
        local count = vim.diagnostic.count(buf)
        local suffix = ""
        for _, name in ipairs({ "ERROR", "WARN" }) do
            local n = count[vim.diagnostic.severity[name]] or 0
            if n > 0 then suffix = suffix .. name:sub(1, 1) .. n .. " " end
        end
        return MiniTabline.default_format(buf, label) .. suffix
    end,
})

require("mini.clue").setup({
    triggers = { { mode = "n", keys = "<Leader>" }, { mode = "x", keys = "<Leader>" } },
    clues = { { mode = "n", keys = "<Leader>f", desc = "+Find" } },
})

local bufremove = require("mini.bufremove")
bufremove.setup()
nmap("<A-.>", "<Cmd>bnext<CR>", "Next buffer")
nmap("<A-,>", "<Cmd>bprevious<CR>", "Previous buffer")
for i = 1, 9 do
    nmap("<A-" .. i .. ">", function()
        local buf = vim.fn.getbufinfo({ buflisted = 1 })[i]
        if buf then vim.api.nvim_set_current_buf(buf.bufnr) end
    end, "Go to buffer at position " .. i)
end
nmap("<A-c>", function() bufremove.delete() end, "Close buffer")

require("mini.pairs").setup()
require("mini.completion").setup()
vim.lsp.config("*", { capabilities = MiniCompletion.get_lsp_capabilities() })
vim.api.nvim_create_autocmd("FileType", {
    pattern = { "vim", "TelescopePrompt" },
    callback = function(ev) vim.b[ev.buf].minipairs_disable = true end,
})
vim.api.nvim_create_autocmd("FileType", {
    pattern = "lua",
    callback = function(ev)
        vim.b[ev.buf].minicompletion_config = { fallback_action = "<C-x><C-o>" }
    end,
})

local multistep = require("mini.keymap").map_multistep
multistep("i", "<C-j>", { "pmenu_next" })
multistep("i", "<C-k>", { "pmenu_prev" })
multistep({ "i", "s" }, "<Tab>", { "pmenu_next", "vimsnippet_next" })
multistep({ "i", "s" }, "<S-Tab>", { "pmenu_prev", "vimsnippet_prev" })
multistep("i", "<CR>", {
    "pmenu_accept",
    -- With 'noselect', Enter should still accept the first visible candidate.
    { condition = function() return vim.fn.pumvisible() == 1 end, action = function() return "<C-n><C-y>" end },
    "minipairs_cr",
})
