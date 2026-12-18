# Contributing

🐛 Every change starts with a [GitHub issue](https://github.com/Nimblesite/osprey-flutter/issues). A compiler or runtime bug belongs on [osprey](https://github.com/Nimblesite/osprey/issues).

🏆 The most welcome contributions clear a line of scripts/known-failures.txt, or port the next piece of Flutter with its upstream test.

A pull request merges only when the required `CI` check is green: lint and every check against the known-failures ledger. Run `make _ci` first. Agents follow [AGENTS.md](AGENTS.md) and [.agents/rules](.agents/rules/).
