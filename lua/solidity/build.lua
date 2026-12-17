-- Runs a compiler/test command and turns its output into quickfix entries. Parsing is Neovim's own
-- errorformat; there is deliberately no Lua parser (see docs/DESIGN.md).
local M = {}

-- solc / forge / hardhat print:
--   Error (7576): Undeclared identifier.
--    --> src/Counter.sol:10:9:
-- ParserError-style headers without a code are matched by the second group of patterns.
M.errorformat = table.concat({
  '%E%\\s%#Error (%n): %m',
  '%W%\\s%#Warning (%n): %m',
  '%I%\\s%#Info (%n): %m',
  '%E%\\s%#%\\w%#Error: %m',
  '%E%\\s%#Error: %m',
  '%W%\\s%#Warning: %m',
  '%C%\\s%#--> %f:%l:%c:%.%#',
  '%-G%.%#',
}, ',')

local ANSI = '\27%[[%d;]*m'

---@param output string
---@return table[] quickfix items
function M.parse(output)
  local clean = output:gsub(ANSI, '')
  local lines = vim.split(clean, '\r?\n', { trimempty = false })
  return vim.fn.getqflist({ lines = lines, efm = M.errorformat }).items
end

---Only entries that carry a file location are useful in a quickfix list.
local function located(items)
  return vim.tbl_filter(function(i) return i.valid == 1 and i.bufnr ~= 0 end, items)
end

---@param command { cmd: string[], cwd: string }
---@param opts? { title?: string, on_done?: fun(items: table[], code: integer) }
function M.run(command, opts)
  opts = opts or {}
  local chunks = {}
  local collect = function(_, data) if data then vim.list_extend(chunks, data) end end
  local ok, job = pcall(vim.fn.jobstart, command.cmd, {
    cwd = command.cwd,
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = collect,
    on_stderr = collect,
    on_exit = function(_, code)
      local items = located(M.parse(table.concat(chunks, '\n')))
      vim.fn.setqflist({}, ' ', { title = opts.title or table.concat(command.cmd, ' '), items = items })
      if #items > 0 then vim.cmd('copen') else vim.cmd('cclose') end
      vim.notify(
        ('%s: %d diagnostic(s), exit %d'):format(command.cmd[1], #items, code),
        code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
      )
      if opts.on_done then opts.on_done(items, code) end
    end,
  })
  if not ok or job <= 0 then
    vim.notify(('Could not run `%s`. Is it installed and on PATH?'):format(command.cmd[1]), vim.log.levels.ERROR)
  end
end

return M
