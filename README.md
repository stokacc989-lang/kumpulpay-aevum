# KumpulPay — group money pot in tUSD8 on Aevum testnet

> Built for **Aevum Builder Challenge #1** (QDay × DoraHacks, 16 Nov – 11 Dec 2026).
> Prize pool $1,500 USDT (1st $800 / 2nd $500 / 3rd $200). Submission deadline **11 Dec 2026, 08:00 UTC (15:00 WIB)**. Solo builder: xunervel.

## The problem

Splitting a group payment — a class gift, a team lunch, a community fund — is
messy: one person collects, everyone else chases receipts, and if the target
isn't reached the money is awkward to return. KumpulPay makes it a single
on-chain flow with an automatic, trustless outcome.

## How it works

1. **Create a pot** — organizer sets a beneficiary, a goal (tUSD8) and a
   deadline (max 30 days). No fee, no admin key.
2. **Pledge** — anyone sends tUSD8 into the pot (ERC-20 `approve` + `pledge`).
   The contract escrows everything; the `Pledged` event is the receipt.
3. **Deadline passes, exactly one outcome:**
   - **Goal reached** → the beneficiary `claim()`s the whole pot.
   - **Goal missed** → every pledger `refund()`s their own pledge, in full.
4. Funds can never get stuck: after the deadline, claim *or* refund is always
   available, and the contract holds no privileged role.

Safety: reentrancy guard, checks-effects-interactions, immutable token
address, minimum goal 1 tUSD8, deadline bounds, no owner/backdoor.

## Contracts (Aevum testnet, chain 44005)

| Item | Address |
| --- | --- |
| tUSD8 (official test stablecoin, 6 decimals) | `0x456569838f1d43009A91ebA4263147Afd7233483` |
| KumpulPay | _TBD — deploy after faucet funding, then fill in + update `web/index.html`_ |
| RPC | `https://rpc-test.qday.info` · Explorer: `https://explorer-test.qday.info` |

Demo transactions (after testnet deploy — see `scripts/testnet-demo.mjs`):
_TBD — createPot / pledge / claim / refund tx hashes will be listed here._

## Repo layout

```
contracts/KumpulPay.sol   — the pot contract (no dependencies, Shanghai EVM)
test/KumpulPay.t.sol      — 5 forge tests (happy path, refund path, reverts)
script/Deploy.s.sol       — forge deploy script (TOKEN env, default = real tUSD8)
scripts/testnet-demo.mjs  — end-to-end demo on Aevum testnet (deploy + pot + claim + refund)
scripts/local-smoke.sh    — full flow on local anvil (MockUSD8), proof it works
web/index.html            — static frontend (ethers v6 via CDN, no build step)
```

## Run it

```bash
# tests (5/5 pass)
forge test

# local end-to-end smoke test (anvil, Shanghai)
bash scripts/local-smoke.sh

# testnet: fund the deployer first (Discord /faucet: 1 tQDAY + 5 tUSD8),
# then check balances, deploy, and run the full demo flow
node scripts/testnet-demo.mjs check
node scripts/testnet-demo.mjs demo   # prints every tx hash
```

Frontend: open `web/index.html` (or serve it statically), connect a wallet,
add Aevum testnet (chain 44005) when prompted. Set the contract address with
`?contract=0x…` or edit the `CONTRACT` constant.

## Tech

Solidity 0.8.20 (Shanghai EVM — no Cancun opcodes), Foundry (forge/cast/anvil),
ethers v6, plain static HTML/JS. No backend, no database, no API keys.

## Credits / licenses

- MIT licensed. Original code written 27 Nov 2026, inside the build window.
- `lib/forge-std` is the Foundry standard library (MIT).
- The Aevum starter kit docs informed the network/faucet details (MIT kit);
  no starter-kit code is copied — KumpulPay is written from scratch.

## Submission checklist (DoraHacks)

- [x] Public GitHub repo (to be created + pushed — see STATUS.md)
- [ ] Contract deployed on Aevum testnet + explorer links + tx hashes
- [ ] Live demo link (GitHub Pages from this repo)
- [x] Documentation (this README)
- [ ] Demo walkthrough (scripted flow + screenshots; top 5 present live 3–5 min on 15 Dec)
- [ ] Submit on dorahacks.io/hackathon/qday before 11 Dec 08:00 UTC
