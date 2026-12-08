# DoraHacks submission pack — KumpulPay (Aevum Builder Challenge #1)

Prepared 8 Dec 2026 (nyelem run 15:14 WIB). Deadline: **11 Dec 2026, 08:00 UTC (15:00 WIB)**.
Submit at: https://dorahacks.io/hackathon/qday — needs user's DoraHacks login + GitHub push first (blockers in STATUS.md).

## Project name
KumpulPay

## One-liner
Trustless group money pot in tUSD8 on Aevum testnet: pledge toward a goal, the beneficiary claims if the goal is met, everyone refunds in full if it is missed.

## Description (paste-ready)
Splitting a group payment — a class gift, a team lunch, a community fund — is messy: one person collects, everyone else chases receipts, and if the target isn't reached the money is awkward to return. KumpulPay makes it a single on-chain flow with an automatic, trustless outcome.

1. Create a pot — the organizer sets a beneficiary, a goal (tUSD8) and a deadline (max 30 days). No fee, no admin key.
2. Pledge — anyone sends tUSD8 into the pot (ERC-20 approve + pledge). The contract escrows everything; the Pledged event is the receipt.
3. After the deadline exactly one outcome is available: goal reached → the beneficiary claims the whole pot; goal missed → every pledger refunds their own pledge in full. Funds can never get stuck.

Safety: reentrancy guard, checks-effects-interactions, immutable token address, minimum goal 1 tUSD8, deadline bounds, no owner/backdoor. Written from scratch in Solidity (Shanghai EVM, zero dependencies); 5/5 Foundry tests pass (happy-path claim, refund path, pledge-after-deadline revert, claim guards, bad params).

## Aevum integration evidence
- Network: Aevum testnet, chain 44005, RPC https://rpc-test.qday.info
- tUSD8 (official test stablecoin): 0x456569838f1d43009A91ebA4263147Afd7233483
- KumpulPay contract: 0x6136FE616F95999f7f686256CDB1D1F267C8F84F
- Deploy tx: 0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd (block 4274247)
- Explorer: https://explorer-test.qday.info/address/0x6136FE616F95999f7f686256CDB1D1F267C8F84F
- On-chain demo verified 27 Nov 2026: pot #0 funded→claimed, pot #1 missed→refunded, contract balance 0 afterwards (no funds stuck); independent re-verification: code 4,012 bytes, potCount 2, all 7 tx receipts status=1.

## Demo
- Web UI: `web/index.html` (static, ethers v6): connect wallet, add Aevum chain, create pot, pledge/claim/refund, activity log. Serve via GitHub Pages after push.
- Scripted walkthrough: `node scripts/testnet-demo.mjs demo` reproduces both flows on testnet and prints every tx hash.
- Local smoke: `scripts/local-smoke.sh` (anvil, full end-to-end PASS, output in local-smoke-output.txt).

## 3–5 minute live walkthrough script (Demo Day 15 Dec, if top 5)
1. Problem in one sentence (30s): group payments are messy and refunds are awkward.
2. Open the web UI, connect wallet on Aevum testnet (30s).
3. Create a pot live (goal 3 tUSD8, 2-minute deadline), pledge 3 tUSD8 (60s).
4. Deadline passes → beneficiary claims; show the tx on the explorer (60s).
5. Second pot: pledge below goal → refund returns the full pledge (60s).
6. Safety + tests: reentrancy guard, no admin key, 5/5 tests (30s).

## Remaining blockers (user-side)
1. GitHub: create public repo under stokacc989-lang, push this directory, enable GitHub Pages (demo link).
2. DoraHacks: log in, register, submit this pack before 11 Dec 15:00 WIB.
3. Top-5 live demo 15 Dec 06:00 UTC (13:00 WIB): a team member must present live — user's call.
