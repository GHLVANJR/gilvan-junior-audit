# Smart-contract vulnerability pattern catalog

Public study notes for **defensive** review of Solidity contracts.

This is **not** a complete audit and does not replace one. The write-ups describe how to recognize a known class of bug and how to harden against it. They do not include attack walkthroughs.

Author: **Gilvan Junior** — a beginner builder learning crypto security. Contact: [X @Gilvan_jr_](https://x.com/Gilvan_jr_)

## What is in this repository

Seven one-page notes, each in the same order:

1. A plain-language description of the failure.
2. How to recognize it in code (signals and searches).
3. A publicly cited vulnerable snippet, with a link and credit.
4. A protective Solidity patch.
5. Public sources you can check.

| # | Pattern | File |
| --- | --- | --- |
| 1 | Reentrancy | [catalogo/01-reentrancia.md](catalogo/01-reentrancia.md) |
| 2 | Proxy and upgrade | [catalogo/02-proxy-upgrade.md](catalogo/02-proxy-upgrade.md) |
| 3 | Admin backdoor | [catalogo/03-backdoor-admin.md](catalogo/03-backdoor-admin.md) |
| 4 | Oracle manipulation | [catalogo/04-manipulacao-oraculo.md](catalogo/04-manipulacao-oraculo.md) |
| 5 | Timestamp and block number | [catalogo/05-timestamp-bloco.md](catalogo/05-timestamp-bloco.md) |
| 6 | Access control | [catalogo/06-controle-de-acesso.md](catalogo/06-controle-de-acesso.md) |
| 7 | Overflow and underflow | [catalogo/07-overflow-underflow.md](catalogo/07-overflow-underflow.md) |

Two further notes (Wormhole genuine-account checks, and ERC-4337 bundlers) are listed in the original outline as not yet written.

The catalog text is currently in Portuguese; the protective examples and Foundry tests are in Solidity.

A related practice repo, with self-written vulnerable contracts and fix reports, is [smart-contract-audits](https://github.com/GHLVANJR/smart-contract-audits).

## Foundry tests

Protective patches for modules 2–7 have automated tests under [foundry/](foundry/). See that folder’s [README](foundry/README.md) for install and run steps.

The repo documents **12 tests** (two per module: a fragile example and a safer patch). This draft does not claim a live test run.

### How to run

You need [Foundry](https://book.getfoundry.sh/getting-started/installation) (the in-repo notes mention Forge 1.10.1 or compatible), Git, and the locked library versions (OpenZeppelin 5.7.0 and forge-std, plus a small Chainlink `AggregatorV3Interface` copy). Solidity **0.8.24** is set in `foundry/foundry.toml`.

From the repository root:

```bash
git submodule update --init --recursive
cd foundry
forge build
forge test
```

If `lib/` is empty, run `forge install` inside `foundry/` first (versions are pinned in `foundry.lock`).

## Tech

- Solidity 0.8.24
- Foundry (Forge) for unit tests
- OpenZeppelin contracts (including upgradeable) via git submodules
- Catalog notes in Markdown

## License

- Prose (descriptions and explanations): [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) — share and adapt with credit to Gilvan Junior, no commercial use.
- Protective Solidity examples written for this catalog: **MIT** (see [LICENSE](LICENSE)).
- Third-party snippets (for example samples from the [SWC Registry](https://github.com/SmartContractSecurity/SWC-registry)) keep their original license. Credit and links are in each note.

## Warnings

- This is study material for an internal review habit. It does not promise to find every issue and is provided as-is, without warranty.
- Use it only on code you own, that is public, or that you are authorized to review.
- Never ask for, accept, or commit a seed phrase or private key.
