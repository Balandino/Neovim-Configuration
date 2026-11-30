-- require("dap-python").setup("C:\\Python312\\python.exe")
-- return vim.fn.has("win32") == 1

-- https://github.com/mfussenegger/nvim-dap-python/issues/115
-- Replace
-- local is_windows = function()
--     return vim.loop.os_uname().sysname:find("Windows", 1, true) and true
-- end
--
-- With
-- local is_windows = function()
--   return vim.fn.has("win32") == 1
-- end

local function resolve_linux_python()
   local venv = vim.env.VIRTUAL_ENV
   if venv and vim.fn.executable(venv .. "/bin/python") == 1 then
      return venv .. "/bin/python"
   end

   local cwd = vim.fn.getcwd()
   for _, dir in ipairs({ ".venv", "venv" }) do
      local candidate = cwd .. "/" .. dir .. "/bin/python"
      if vim.fn.executable(candidate) == 1 then
         return candidate
      end
   end

   return vim.fn.exepath("python3") ~= "" and vim.fn.exepath("python3") or "python3"
end

local debugpy_python = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
require("dap-python").setup(vim.fn.executable(debugpy_python) == 1 and debugpy_python or resolve_linux_python())
table.insert(require("dap").configurations.python, {
   type = "python",
   request = "launch",
   program = "${file}",
   console = "integratedTerminal",
   name = "Launch file with autoReload",
   justMyCode = false,
   autoReload = {
      enable = true,
   },
})

require("dap-python").resolve_python = resolve_linux_python

require("dap-go").setup()

require("dap").adapters.cppdbg = {
   id = "cppdbg",
   type = "executable",
   -- https://harrisoncramer.me/debugging-in-neovim/
   command = vim.fn.stdpath("data") .. "/mason/bin/OpenDebugAD7",
   options = {
      detached = false,
   },
}

require("dap").adapters.chrome = {
   type = "executable",
   command = "node",
   args = { vim.fn.stdpath("data") .. "/mason/packages/chrome-debug-adapter/out/src/chromeDebug.js" },
}

require("dap").configurations.javascript = {
   {
      type = "chrome",
      request = "attach",
      program = "${file}",
      cwd = vim.fn.getcwd(),
      sourceMaps = true,
      protocol = "inspector",
      port = 9222,
      webRoot = "${workspaceFolder}",
   },
}
-- chrome has to be started with a remote debugging port google-chrome-stable --remote-debugging-port=9222

-- Remember to compile the program with debugging
-- $ cc -g factorial.c
-- $ gdb a.out
require("dap").configurations.c = {
   {
      name = "Launch file",
      type = "cppdbg",
      request = "launch",
      program = function()
         return vim.fn.input({ prompt = "Path to executable: ", default = vim.fn.getcwd() .. "/" })
      end,
      cwd = "${workspaceFolder}",
      stopAtEntry = true,
      miDebuggerPath = vim.fn.exepath("gdb") ~= "" and vim.fn.exepath("gdb") or "/usr/bin/gdb",
      setupCommands = {
         {
            text = "-enable-pretty-printing",
            description = "enable pretty printing",
            ignoreFailures = false,
         },
      },
   },
}
