-- Run: nvim --headless -u NONE -l test/run.lua   (from the repo root)
vim.opt.rtp:prepend(vim.fn.getcwd())
local build = require('solidity.build')
local project = require('solidity.project')

local failures, total = 0, 0
local function check(name, ok, detail)
  total = total + 1
  if not ok then
    failures = failures + 1
    print(('FAIL %s: %s'):format(name, detail or ''))
  else
    print('ok   ' .. name)
  end
end

local SEVERITY = { E = 'error', W = 'warning', I = 'info' }

-- corpus ------------------------------------------------------------------------------------
for _, txt in ipairs(vim.fn.glob('test/corpus/*.txt', false, true)) do
  local name = vim.fn.fnamemodify(txt, ':t:r')
  local expected = vim.json.decode(table.concat(vim.fn.readfile(txt:gsub('%.txt$', '.expected.json')), '\n'))
  local items = vim.tbl_filter(function(i) return i.valid == 1 and i.bufnr ~= 0 end, build.parse(table.concat(vim.fn.readfile(txt), '\n')))
  local got = {}
  for _, i in ipairs(items) do
    local d = {
      file = vim.fn.bufname(i.bufnr), line = i.lnum, column = i.col,
      severity = SEVERITY[i.type] or 'error', message = vim.trim(i.text),
    }
    if i.nr and i.nr > 0 then d.code = tostring(i.nr) end
    got[#got + 1] = d
  end
  check('corpus/' .. name, vim.deep_equal(got, expected), vim.inspect({ got = got, expected = expected }))
end

-- project detection ---------------------------------------------------------------------------
local function fs(...)
  local set = {}
  for _, p in ipairs({ ... }) do set[p] = true end
  return function(p) return set[p] == true end
end
check('foundry above file', vim.deep_equal(project.detect('/w/proj/src', fs('/w/proj/foundry.toml')), { framework = 'foundry', root = '/w/proj' }))
check('hardhat variant', project.detect('/w/c', fs('/w/hardhat.config.cjs')).framework == 'hardhat')
check('foundry wins in hybrid', project.detect('/w/src', fs('/w/foundry.toml', '/w/hardhat.config.ts')).framework == 'foundry')
check('plain solc fallback', vim.deep_equal(project.detect('/w/src', fs()), { framework = 'solc', root = '/w/src' }))
check('solc needs files', project.compile_command({ framework = 'solc', root = '/w' }, {}) == nil)
check('forge build command', vim.deep_equal(project.compile_command({ framework = 'foundry', root = '/r' }).cmd, { 'forge', 'build', '--root', '/r' }))

print(('%d/%d passed'):format(total - failures, total))
vim.cmd(failures == 0 and 'qa!' or 'cq')
