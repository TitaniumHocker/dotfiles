local loaded, toggleterm = pcall(require, "toggleterm")
if not loaded then return end
local key = require("ded.keymaps")

toggleterm.setup {
    direction = "float",
    size = function(term)
        if term.direction == "horizontal" then
            return 15
        elseif term.direction == "vertical" then
            return vim.o.columns * .4
        end
    end,
    env = {FISH_NO_TMUX = "1"},
}

key.nmap("<C-t>", ":ToggleTerm<CR>")
key.tmap("<C-t>", "<C-\\><C-N>:ToggleTerm<CR>")
