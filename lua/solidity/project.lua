-- Project/root detection. Same rules as solidity-orca's src/project.ts: nearest ancestor with a
-- Foundry or Hardhat config wins, and Foundry beats Hardhat in a hybrid directory.
local M = {}

local HARDHAT = { 'hardhat.config.ts', 'hardhat.config.js', 'hardhat.config.cjs', 'hardhat.config.mjs' }

---@param dir string directory to inspect
---@param exists? fun(path: string): boolean injectable for tests
---@return 'foundry'|'hardhat'|nil
local function framework_at(dir, exists)
  exists = exists or function(p) return vim.uv.fs_stat(p) ~= nil end
  if exists(dir .. '/foundry.toml') then return 'foundry' end
  for _, name in ipairs(HARDHAT) do
    if exists(dir .. '/' .. name) then return 'hardhat' end
  end
  return nil
end

---@param start string file or directory to start from
---@param exists? fun(path: string): boolean
---@return { framework: 'foundry'|'hardhat'|'solc', root: string }
function M.detect(start, exists)
  local dir = start
  while true do
    local fw = framework_at(dir, exists)
    if fw then return { framework = fw, root = dir } end
    local parent = vim.fs.dirname(dir)
    if parent == dir or parent == nil then break end
    dir = parent
  end
  return { framework = 'solc', root = start }
end

---@return { cmd: string[], cwd: string }|nil
function M.compile_command(project, files)
  if project.framework == 'foundry' then
    return { cmd = { 'forge', 'build', '--root', project.root }, cwd = project.root }
  elseif project.framework == 'hardhat' then
    return { cmd = { 'npx', 'hardhat', 'compile' }, cwd = project.root }
  end
  if not files or #files == 0 then return nil end
  local cmd = { 'solc', '--no-color', '--base-path', project.root }
  vim.list_extend(cmd, files)
  return { cmd = cmd, cwd = project.root }
end

function M.test_command(project)
  if project.framework == 'foundry' then
    return { cmd = { 'forge', 'test', '--root', project.root }, cwd = project.root }
  elseif project.framework == 'hardhat' then
    return { cmd = { 'npx', 'hardhat', 'test' }, cwd = project.root }
  end
  return nil
end

return M
