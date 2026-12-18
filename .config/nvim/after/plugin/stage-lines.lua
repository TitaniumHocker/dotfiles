local stage_lines = require("ded.stage-lines")

vim.api.nvim_create_user_command("StageLines", function(range)
    local ok, err = pcall(stage_lines.stage, range.line1, range.line2)
    if ok then
        vim.notify("Selected changes staged")
    else
        vim.notify(err, vim.log.levels.WARN)
    end
end, { range = true, desc = "Stage selected lines" })

vim.keymap.set("x", "<leader>i", ":StageLines<CR>", { silent = true, desc = "Stage selected lines" })
