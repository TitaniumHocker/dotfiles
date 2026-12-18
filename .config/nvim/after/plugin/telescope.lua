local builtin = require("telescope.builtin")
local actions = require("telescope.actions")
local state = require("telescope.actions.state")
local nmap = require("ded.keymaps").nmap

require("telescope").setup({})
vim.api.nvim_set_hl(0, "TelescopeSelection", { link = "Visual" })

nmap("<leader>ff", builtin.find_files, "Find files")
nmap("<leader>fg", builtin.live_grep, "Live grep")
nmap("<leader>fb", builtin.buffers, "Find buffer")
nmap("<leader>fh", builtin.help_tags, "Find help tag")
nmap("<A-p>", builtin.buffers, "Pick buffer")
nmap("<A-P>", function()
    builtin.buffers({
        prompt_title = "Close buffer",
        attach_mappings = function(prompt)
            actions.select_default:replace(function()
                local entry = state.get_selected_entry()
                actions.close(prompt)
                if entry then require("mini.bufremove").delete(entry.bufnr) end
            end)
            return true
        end,
    })
end, "Pick buffer to close")
