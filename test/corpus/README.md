# Compiler-output corpus

Each `NAME.txt` is compiler output; `NAME.expected.json` is the diagnostics both implementations
must extract: `{ file, line, column, severity, code?, message }`, in output order.

**All current fixtures are SYNTHETIC**: hand-written to the documented solc format, not captured
from a real run (no forge/solc/hardhat was installed when they were written). Replace each with a
real capture and record the tool and version in `PROVENANCE.md` when one is available.

The same corpus must pass the TypeScript parser in `solidity-orca` (`src/diagnostics.ts`) and
Neovim's errorformat (`test/run.lua`); that is how drift between the two is caught.
