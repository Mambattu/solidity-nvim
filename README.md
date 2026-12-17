# solidity.nvim

A thin Neovim layer for Solidity: Foundry/Hardhat project detection and `:SolCompile` / `:SolTest`
that fill the quickfix list from solc/forge/hardhat output. Sibling of
[solidity-orca](https://github.com/Mambattu/solidity-orca), which targets the Orca IDE.

> **Status: M0/M2-lite scaffold.** It deliberately does **not** reimplement language features.
> Use the existing ecosystem for those; see "Recommended setup" and `docs/neovim-research.md` in
> solidity-orca for the sourced survey.

## What works (tested headlessly on Neovim 0.9.5)

- `require('solidity.project').detect(path)`: nearest `foundry.toml` / `hardhat.config.*`; Foundry
  wins in hybrid repos.
- `:SolCompile`, `:SolTest`: run `forge build|test`, `npx hardhat compile|test`, or `solc` on the
  current file; parse output with Neovim's own `errorformat` (no Lua parser); open quickfix.
- 9 tests: project detection plus a shared compiler-output corpus (`test/corpus/`), which also
  passes through solidity-orca's TypeScript parser, so the two cannot drift silently.

```sh
make test   # nvim --headless -u NONE -l test/run.lua
```

## Not done / not verified

- **Corpus fixtures are synthetic** (hand-written; no forge/solc/hardhat installed when written).
  Real captures are needed, especially Hardhat's format and multi-error layouts.
- `:SolCompile` / `:SolTest` job execution is untested (no compiler available); only the parsing and
  detection are.
- LSP server selection (Nomic server vs `forge lsp` vs `solc --lsp`), `:checkhealth solidity`,
  remappings, and pragma-based `SOLC_VERSION` are roadmap items M1/M3/M4 (see the research report).
  LSP wiring needs Neovim 0.11 (`vim.lsp.config`), which isn't installed here.

## Recommended setup today (from the research; unverified end to end)

Filetype `solidity` is built in. Use nvim-treesitter's `solidity` parser, nvim-lspconfig's
`solidity_ls_nomicfoundation` (mason: Nomic server, needs Node >= 22.15), and conform's `forge_fmt`.

## Licence

MIT.
