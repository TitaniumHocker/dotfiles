local M = {}

local function git(root, args, stdin)
    local cmd = vim.list_extend({ "git", "--literal-pathspecs" }, args)
    local result = vim.system(cmd, { cwd = root, stdin = stdin, env = { LC_ALL = "C" } }):wait()
    if result.code ~= 0 then error(vim.trim(result.stderr), 0) end
    return result.stdout
end

local function parse_hunk(chunk)
    local old_start, new_start, body = chunk:match("^%-(%d+),?%d* %+(%d+),?%d* @@[^\n]*\n(.*)$")
    assert(body, "Unexpected Git hunk header")
    local hunk = { old_start = tonumber(old_start), new_start = tonumber(new_start), removed = {}, added = {} }
    local sides = { ["-"] = hunk.removed, ["+"] = hunk.added }
    local side
    for line in (body:gsub("\n$", "") .. "\n"):gmatch("[^\n]*\n") do
        local prefix = line:sub(1, 1)
        if prefix == "\\" then -- A missing-newline marker belongs to the preceding line.
            side[#side] = side[#side] .. line
        else
            side = assert(sides[prefix], "Expected a zero-context Git diff")
            table.insert(side, line)
        end
    end
    return hunk
end

local function check_added_line(patch_line, line_number)
    local text = patch_line:match("^%+([^\n]*)\n")
    if vim.bo.fileformat == "dos" then text = text:gsub("\r$", "") end
    if line_number == 1 and vim.bo.bomb then text = text:gsub("^\239\187\191", "") end
    local buffer_line = vim.fn.getline(line_number)
    if text == buffer_line then return end
    local encoding = vim.bo.fileencoding
    if encoding ~= "" and vim.iconv(text, encoding, "utf-8") == buffer_line then return end
    error("Buffer and Git diff disagree; inspect git diff before staging", 0)
end

-- Append only the selected lines. Return the line shift for subsequent patch hunks.
local function append_selection(patch, hunk, first_line, last_line, offset)
    local first = math.max(1, first_line - hunk.new_start + 1)
    local last = math.min(#hunk.added, last_line - hunk.new_start + 1)
    if first > last then return offset end

    local removed_first, removed_last = 1, #hunk.removed
    if #hunk.removed == #hunk.added then
        removed_first, removed_last = first, last
    elseif #hunk.removed > 0 and (first ~= 1 or last ~= #hunk.added) then
        error("Select the entire unequal-length replacement or use git add -p", 0)
    end

    local removed_count = removed_last - removed_first + 1
    local added_count = last - first + 1
    local old_start = hunk.old_start + removed_first - 1
    -- An insertion's old coordinate points to the line before the insertion.
    local new_start = old_start + offset + (removed_count == 0 and 1 or 0)
    table.insert(patch, ("@@ -%d,%d +%d,%d @@\n"):format(old_start, removed_count, new_start, added_count))
    for i = removed_first, removed_last do table.insert(patch, hunk.removed[i]) end
    for i = first, last do
        check_added_line(hunk.added[i], hunk.new_start + i - 1)
        table.insert(patch, hunk.added[i])
    end
    return offset + added_count - removed_count
end

function M.stage(first_line, last_line)
    if vim.bo.buftype ~= "" or vim.bo.modified then error("Save the file first (:w)", 0) end
    local path = vim.api.nvim_buf_get_name(0)
    local stat = vim.uv.fs_lstat(path)
    if not stat or stat.type ~= "file" then error("Expected a regular file", 0) end
    local root = git(vim.fs.dirname(path), { "rev-parse", "--show-toplevel" }):gsub("\n$", "")

    -- Compare with the index, not HEAD: existing staged changes must survive.
    local diff = git(root, { "diff", "--no-color", "--no-relative", "--no-ext-diff", "--no-textconv",
        "--src-prefix=a/", "--dst-prefix=b/", "--diff-filter=M", "-U0", "--inter-hunk-context=0",
        "--", path })
    local chunks = vim.split(diff, "\n@@ ", { plain = true })
    local file_header = table.remove(chunks, 1):match("\n(--- [^\n]+\n%+%+%+ [^\n]+)$")
    if not file_header then error("No unstaged text changes in a tracked file", 0) end
    local patch, offset = { file_header .. "\n" }, 0
    for _, chunk in ipairs(chunks) do
        offset = append_selection(patch, parse_hunk(chunk), first_line, last_line, offset)
    end
    if #patch == 1 then error("Selection contains no added or modified lines", 0) end
    git(root, { "apply", "--cached", "--unidiff-zero", "--whitespace=nowarn", "-p1", "-" }, table.concat(patch))
end

return M
