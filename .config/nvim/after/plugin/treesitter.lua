local loaded, treesitter = pcall(require, "nvim-treesitter")
if not loaded then return end

treesitter.install({
    "vim",
    "python",
    "c",
    "javascript",
    "typescript",
    "java",
    "cpp",
    "go",
    "perl",
    "json",
    "toml",
    "yaml",
    "vue",
    "svelte",
    "lua",
    "bash",
    "fish",
    "css",
    "html",
    "jinja",
})

local no_ts_indent = { python = true, yaml = true }
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ded_treesitter", { clear = true }),
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then return end
        -- Starting Tree-sitter without highlight queries disables Vim syntax for nothing.
        local ok, highlights = pcall(vim.treesitter.query.get, lang, "highlights")
        if not ok or not highlights or not pcall(vim.treesitter.start, args.buf, lang) then
            return
        end
        vim.wo[0][0].foldmethod = "expr"
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        if not no_ts_indent[args.match] then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})
