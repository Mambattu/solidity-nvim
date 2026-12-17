if vim.g.loaded_solidity_nvim then return end
vim.g.loaded_solidity_nvim = true

local function project_for_current_buffer()
  local name = vim.api.nvim_buf_get_name(0)
  local start = name ~= '' and vim.fs.dirname(name) or vim.uv.cwd()
  return require('solidity.project').detect(start), name
end

vim.api.nvim_create_user_command('SolCompile', function()
  local project, name = project_for_current_buffer()
  local files = (name:match('%.sol$')) and { name } or {}
  local command = require('solidity.project').compile_command(project, files)
  if not command then
    return vim.notify('No Foundry/Hardhat project found; open a .sol file to compile it with solc.', vim.log.levels.WARN)
  end
  require('solidity.build').run(command, { title = 'SolCompile' })
end, { desc = 'Compile the Solidity project and fill the quickfix list' })

vim.api.nvim_create_user_command('SolTest', function()
  local project = project_for_current_buffer()
  local command = require('solidity.project').test_command(project)
  if not command then return vim.notify('No Foundry or Hardhat project found.', vim.log.levels.WARN) end
  require('solidity.build').run(command, { title = 'SolTest' })
end, { desc = 'Run Solidity tests and fill the quickfix list' })
