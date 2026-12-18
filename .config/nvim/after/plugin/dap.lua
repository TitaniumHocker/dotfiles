local dap = require("dap")
local nmap = require("ded.keymaps").nmap

-- The adapter is installed system-wide; the program uses its project's Python.
dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
dap.configurations.python = {
    {
        name = "Run current Python file",
        type = "python",
        request = "launch",
        program = "${file}",
        python = function()
            local python = (vim.env.VIRTUAL_ENV or (vim.fn.getcwd() .. "/.venv")) .. "/bin/python"
            return vim.fn.executable(python) == 1 and python or vim.fn.exepath("python3")
        end,
    },
}

-- GDB 14+ speaks DAP directly; no separate adapter needed.
dap.adapters.gdb = { type = "executable", command = "gdb", args = { "--quiet", "--interpreter=dap" } }
dap.configurations.c = {
    {
        name = "Run C executable",
        type = "gdb",
        request = "launch",
        cwd = "${workspaceFolder}",
        program = function()
            local path = vim.fn.input("Executable: ", "", "file")
            return path ~= "" and vim.fn.fnamemodify(path, ":p") or dap.ABORT
        end,
    },
}

local dapui = require("dapui")
dapui.setup()
dap.listeners.after.event_initialized.dapui = function() dapui.open() end
dap.listeners.before.event_terminated.dapui = function() dapui.close() end
dap.listeners.before.event_exited.dapui = function() dapui.close() end

nmap("<leader>du", dapui.toggle, "Toggle debug panels")
nmap("<leader>db", dap.toggle_breakpoint, "Toggle breakpoint")
nmap("<leader>dc", dap.continue, "Start / continue")
nmap("<leader>ds", dap.step_over, "Step over")
nmap("<leader>di", dap.step_into, "Step into")
nmap("<leader>do", dap.step_out, "Step out")
nmap("<leader>dh", require("dap.ui.widgets").hover, "Inspect value")
nmap("<leader>dr", dap.repl.toggle, "Toggle debug console")
nmap("<leader>dq", dap.terminate, "End debug session")
