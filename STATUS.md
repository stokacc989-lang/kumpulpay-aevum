# Aevum Builder Challenge #1 — KumpulPay — STATUS

Updated: 27 Nov 2026 ~23:45 WIB (subagent run)

## Verified facts (2 official sources)

- Challenge: **Aevum Builder Challenge #1** — build a payment app with tUSD8 on Aevum testnet.
- Prizes: **$1,500 USDT** — 1st $800 / 2nd $500 / 3rd $200. Free, online, solo OK.
- Deadline: **11 Dec 2026, 08:00 UTC = 15:00 WIB** (verified: starter-kit docs + qday.io).
- Judging 12–14 Dec; Demo Day 15 Dec 06:00 UTC (top 5 present LIVE 3–5 min — pre-recorded NOT accepted).
- Submit at: https://dorahacks.io/hackathon/qday
- Deliverables: public GitHub repo + Aevum integration evidence (contracts on testnet) + live deployment/demo + docs. No X needed anywhere. Testnet only, no gas, no deposit.
- Network: Aevum testnet chain **44005**, RPC https://rpc-test.qday.info (live, block ~4.272.888), explorer https://explorer-test.qday.info.
- tUSD8 verified on-chain: `0x456569838f1d43009A91ebA4263147Afd7233483`, name "tUSD8", 6 decimals.
- Judging weights: UX 15, demo 10, docs 10, innovation 20, technical 15, utility 15, safety 15.

## Built (this session, ~/workspace/aevum-challenge/)

- **contracts/KumpulPay.sol** — group money pot: createPot / pledge / claim (goal reached) / refund (goal missed). Reentrancy guard, no admin key, no fees. Shanghai EVM, zero dependencies.
- **test/KumpulPay.t.sol — forge test 5/5 PASS** (happy-path claim, refund path, pledge-after-deadline revert, claim guards, bad params).
- **scripts/local-smoke.sh — FULL end-to-end PASS on anvil** (saved: local-smoke-output.txt). MockUSD8 0x5FbDB2315678afecb367f032d93F642f64180aa3, KumpulPay 0x9fe46736679d2d9a65f0992f2272de9f3c7fa6e0; pot #0 funded→claimed, pot #1 missed→refunded, final balance exactly 100 tUSD8.
- **web/index.html** — static frontend (ethers v6 CDN): connect wallet, add Aevum chain, create pot, list pots, pledge/claim/refund, activity log. Contract address = `?contract=` param (placeholder until testnet deploy).
- **scripts/testnet-demo.mjs** — deploys + runs both flows on real testnet, prints every tx hash. `check` mode verified live: chain 44005, deployer 0 tQDAY / 0 tUSD8.
- **script/Deploy.s.sol** — forge deploy script (TOKEN env, default real tUSD8).
- **README.md** — full docs + submission checklist. Repo committed locally (git init, all files staged+committed — check `git log`).

## Testnet wallet (fresh, testnet-only)

- Deployer/beneficiary: **`0x9F1f08FC4c5007a8CE579af20f27475dD98854Fc`**
- Key: `deployer-key.json` (0600, git-ignored, NEVER share — testnet only, no real funds).

## ✅ TESTNET DEMO DONE — 28 Nov 2026 ~00:03 WIB (subagent run)

- **Faucet (Discord /faucet, browser task d7702803): VERIFIED on-chain 23:45 WIB** — wallet holds 1 tQDAY + 5 tUSD8. Faucet txs: tQDAY `0x1afca321ac086330fea9df2d92397c1ad2647743c9dac37e2cd3f1c37ad80cfe`, tUSD8 `0x1b490979e20b334bbad2e3891ca8c31c1d158bce53f3a5b9dbea2c4691fd608a` (both status 1).
- **Demo `node scripts/testnet-demo.mjs demo` — FULL PASS, ~16 min, exit 0.** Deployer `0x9F1f08FC4c5007a8CE579af20f27475dD98854Fc`.
  - KumpulPay deployed: **`0x6136FE616F95999f7f686256CDB1D1F267C8F84F`** — deploy tx `0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd` (block 4274247, status 1, gas 922.418). `deployed.json` written.
  - Pot #0 (goal 3): create `0x0c0e547a…04f7`, approve 4 `0xc75f584e…8c7f`, pledge 3 `0xfa4502dc…9ac2` (raised 3.0), claim `0x56a6ec64…8692` → beneficiary back to 5.0 tUSD8.
  - Pot #1 (goal 5): create `0x32b5f434…9bfd`, pledge 1 `0x45a16921…653d` (raised 1.0 < goal), refund `0x0144792b…915a` → 1.0 tUSD8 back.
  - **Independent on-chain re-verification (fresh ethers read):** code 4.012 bytes, `token()` = real tUSD8, potCount 2, pot #0 claimed=true statusOf=3, pot #1 statusOf=2 with pledged=0, contract tUSD8 balance 0.0 (no funds stuck), deployer 5.0 tUSD8 + 0.998220025 tQDAY, all 7 tx receipts status=1.
- **README.md + web/index.html updated** with contract address + all tx hashes (explorer links). Checklist: contract-deployed box ticked.
- Committed locally (see git log).

## ⛔ BLOCKER: faucet — needs Discord (parent/browser task)

- **Web faucet (faucet.qday.info) BLOCKED**: requires the recipient to hold ~0.0001 ETH or 1 USDT/USDC on Ethereum mainnet. Verified on-chain: agentic wallet holds only **0.00001 ETH** (10x short), 0 USDT, 0 USDC; TaskOn + Orbinum wallets 0/0. No known user wallet qualifies.
- **Discord /faucet is the working path** (docs: "recommended, no mainnet balance needed", 1 tQDAY + 5 tUSD8, once per Discord account + once per address).
- Needed (browser task, Discord login nakuya8110 exists in vault): join QDay Discord → #verify react ✅ → `/faucet 0x9F1f08FC4c5007a8CE579af20f27475dD98854Fc` in #faucet.
- Demo needs only 4 tUSD8 of the 5 granted (pot #1 goal 3 → claim; pot #2 goal 5, pledge 1 → refund) + <0.01 tQDAY deploy gas.

## Blockers for parent (not doable from here)

1. ~~**Discord /faucet funding** — RESOLVED 27 Nov 23:43 WIB (browser task d7702803, 1 tQDAY + 5 tUSD8, verified on-chain).~~
2. **GitHub repo**: `gh` is NOT logged in on this VM — create public repo (e.g. `kumpulpay-aevum`) under stokacc989-lang + push this directory + enable GitHub Pages on `web/` for the live demo link.
3. **DoraHacks registration + submission**: needs login to dorahacks.io (user's DoraHacks account) — register + submit project (repo link, demo link, description) before 11 Dec 15:00 WIB. Submit early, portal slows at the end.
4. **Top-5 live demo 15 Dec 06:00 UTC**: at least one team member must attend live — user's call if we place top 5.

## Next steps (demo done — remaining)

1. ~~`node scripts/testnet-demo.mjs demo` (~16 min: two deadline waits) → collect tx hashes.~~ DONE 28 Nov ~00:03 WIB.
2. ~~Fill KumpulPay address + tx hashes into README.md + web/index.html `CONTRACT`.~~ DONE.
3. Push to GitHub, enable Pages, verify demo link works logged-out.
4. Submit on DoraHacks + record submission.
5. Optional polish before 11 Dec: screenshots of the UI flow, short demo video (screen recording of the web UI + tx links).
