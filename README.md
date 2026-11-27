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
| KumpulPay | `0x6136FE616F95999f7f686256CDB1D1F267C8F84F` ([explorer](https://explorer-test.qday.info/address/0x6136FE616F95999f7f686256CDB1D1F267C8F84F)) — deployed 27 Nov 2026, deploy tx [`0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd`](https://explorer-test.qday.info/tx/0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd) (block 4274247) |
| RPC | `https://rpc-test.qday.info` · Explorer: `https://explorer-test.qday.info` |

## Testnet demo (27 Nov 2026, verified on-chain — `node scripts/testnet-demo.mjs demo`)

Deployer `0x9F1f08FC4c5007a8CE579af20f27475dD98854Fc` (funded by Discord /faucet:
1 tQDAY + 5 tUSD8). Both demo flows ran end-to-end on the deployed contract;
final state re-verified with an independent on-chain read (potCount 2, pot #0
`claimed=true` status 3, pot #1 `status=2` refundable with pledges zeroed,
contract tUSD8 balance 0, deployer back to 5.0 tUSD8, ~0.99822 tQDAY left):

| Step | Tx hash |
| --- | --- |
| Deploy KumpulPay | [`0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd`](https://explorer-test.qday.info/tx/0x9e98a6af77a52322c1ed84f1c253b87f3c6a38f967393b940df67df7dc31b9cd) |
| Pot #0 create (goal 3 tUSD8, "kumpul dana kelas renang") | [`0x0c0e547a8f2cb862cc62747331c9db35b6ff5778c336ae79b8e7203cf10104f7`](https://explorer-test.qday.info/tx/0x0c0e547a8f2cb862cc62747331c9db35b6ff5778c336ae79b8e7203cf10104f7) |
| Approve 4 tUSD8 | [`0xc75f584e32728a5a9e69e32c87939ba0f73b44d7aaf674162edef7d4e10f8c7f`](https://explorer-test.qday.info/tx/0xc75f584e32728a5a9e69e32c87939ba0f73b44d7aaf674162edef7d4e10f8c7f) |
| Pot #0 pledge 3 tUSD8 (raised 3.0 = goal) | [`0xfa4502dc6a59f81838e2d64ad9884fb549a34d409fc9c56bea73a5517eed9ac2`](https://explorer-test.qday.info/tx/0xfa4502dc6a59f81838e2d64ad9884fb549a34d409fc9c56bea73a5517eed9ac2) |
| Pot #0 claim (beneficiary back to 5.0 tUSD8) | [`0x56a6ec64f75390ab6a87dc38bfc9c530040e0938352c3c6b7866438d5e088692`](https://explorer-test.qday.info/tx/0x56a6ec64f75390ab6a87dc38bfc9c530040e0938352c3c6b7866438d5e088692) |
| Pot #1 create (goal 5 tUSD8, "kado guru") | [`0x32b5f4347f03677da883da174006ecec4d4766e51f598bc6c83394b8439b94fd`](https://explorer-test.qday.info/tx/0x32b5f4347f03677da883da174006ecec4d4766e51f598bc6c83394b8439b94fd) |
| Pot #1 pledge 1 tUSD8 (raised 1.0 < goal) | [`0x45a16921ba1ccf0ce4f4dd0b9362e2204587672db74b5dc2126442731c2b653d`](https://explorer-test.qday.info/tx/0x45a16921ba1ccf0ce4f4dd0b9362e2204587672db74b5dc2126442731c2b653d) |
| Pot #1 refund (1.0 tUSD8 back) | [`0x0144792bf91b6bedafe057129fd6fe106d783d65c5df21ca8ce6f15c503c915a`](https://explorer-test.qday.info/tx/0x0144792bf91b6bedafe057129fd6fe106d783d65c5df21ca8ce6f15c503c915a) |

Faucet funding txs: tQDAY [`0x1afca321ac086330fea9df2d92397c1ad2647743c9dac37e2cd3f1c37ad80cfe`](https://explorer-test.qday.info/tx/0x1afca321ac086330fea9df2d92397c1ad2647743c9dac37e2cd3f1c37ad80cfe), tUSD8 [`0x1b490979e20b334bbad2e3891ca8c31c1d158bce53f3a5b9dbea2c4691fd608a`](https://explorer-test.qday.info/tx/0x1b490979e20b334bbad2e3891ca8c31c1d158bce53f3a5b9dbea2c4691fd608a).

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
- [x] Contract deployed on Aevum testnet + explorer links + tx hashes (27 Nov 2026 — see "Testnet demo" above)
- [ ] Live demo link (GitHub Pages from this repo)
- [x] Documentation (this README)
- [ ] Demo walkthrough (scripted flow + screenshots; top 5 present live 3–5 min on 15 Dec)
- [ ] Submit on dorahacks.io/hackathon/qday before 11 Dec 08:00 UTC
