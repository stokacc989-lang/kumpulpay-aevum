// KumpulPay testnet demo — runs the full end-to-end flow on Aevum testnet
// (chain 44005) and prints every transaction hash for the submission.
// Usage:
//   node scripts/testnet-demo.mjs check    # balances only
//   node scripts/testnet-demo.mjs deploy   # deploy KumpulPay only
//   node scripts/testnet-demo.mjs demo     # full flow: deploy + pot + pledge + claim + refund pot
// Env: DEPLOYER_KEY_JSON=./deployer-key.json (cast wallet --json format)
//      RPC_URL (default https://rpc-test.qday.info)
// Needs: 1 tQDAY (gas) + 5 tUSD8 from the Discord /faucet (see README).
// Demo uses 4 tUSD8 total: pot #1 goal 3 (pledge 3, claim 3), pot #2 goal 5 (pledge 1, refund 1).
import { ethers } from "ethers";
import fs from "node:fs";

const RPC = process.env.RPC_URL || "https://rpc-test.qday.info";
const TUSD8 = "0x456569838f1d43009A91ebA4263147Afd7233483";
const EXPLORER = "https://explorer-test.qday.info";

const ERC20_ABI = [
  "function name() view returns (string)",
  "function symbol() view returns (string)",
  "function decimals() view returns (uint8)",
  "function balanceOf(address) view returns (uint256)",
  "function approve(address spender, uint256 amount) returns (bool)",
  "function allowance(address owner, address spender) view returns (uint256)",
];
const PAY_ABI = JSON.parse(fs.readFileSync(new URL("../out/KumpulPay.sol/KumpulPay.json", import.meta.url), "utf8")).abi;

function loadKey() {
  const raw = JSON.parse(fs.readFileSync(process.env.DEPLOYER_KEY_JSON || "./deployer-key.json", "utf8"));
  const pk = raw?.data?.[0]?.private_key || raw?.private_key;
  if (!pk) throw new Error("private key not found in key file");
  return pk;
}

async function main() {
  const mode = process.argv[2] || "check";
  const provider = new ethers.JsonRpcProvider(RPC);
  const wallet = new ethers.Wallet(loadKey(), provider);
  const tusd8 = new ethers.Contract(TUSD8, ERC20_ABI, provider);
  console.log("network chainId:", (await provider.getNetwork()).chainId.toString());
  console.log("deployer:", wallet.address);
  console.log("tQDAY:", ethers.formatEther(await provider.getBalance(wallet.address)));
  console.log("tUSD8:", ethers.formatUnits(await tusd8.balanceOf(wallet.address), 6));
  if (mode === "check") return;

  if ((await provider.getBalance(wallet.address)) === 0n) {
    throw new Error("No tQDAY — claim from Discord /faucet first (see README).");
  }

  const artifact = JSON.parse(fs.readFileSync(new URL("../out/KumpulPay.sol/KumpulPay.json", import.meta.url), "utf8"));
  const factory = new ethers.ContractFactory(artifact.abi, artifact.bytecode, wallet);
  console.log("deploying KumpulPay...");
  const pay = await factory.deploy(TUSD8, { gasLimit: 1_500_000 });
  await pay.waitForDeployment();
  const payAddr = await pay.getAddress();
  console.log("KumpulPay deployed:", payAddr, `${EXPLORER}/address/${payAddr}`);
  fs.writeFileSync("./deployed.json", JSON.stringify({ chainId: 44005, kumpulPay: payAddr, tusd8: TUSD8, deployer: wallet.address, at: new Date().toISOString() }, null, 2));
  if (mode === "deploy") return;

  const tusd8w = tusd8.connect(wallet);
  const now = Math.floor(Date.now() / 1000);
  const fmt = (n) => ethers.formatUnits(n, 6);

  // Pot #1 — funded, then claimed. Goal 3 tUSD8, deadline +10 min.
  console.log("\n--- Pot #1 (funded -> claim) ---");
  let tx = await pay.createPot(wallet.address, 3_000000n, now + 600, "Demo pot 1: kumpul dana kelas renang");
  let rc = await tx.wait();
  console.log("createPot #0 tx:", rc.hash);
  tx = await tusd8w.approve(payAddr, 4_000000n);
  await tx.wait();
  console.log("approve 4 tUSD8 tx:", tx.hash);
  tx = await pay.pledge(0, 3_000000n);
  rc = await tx.wait();
  console.log("pledge 3 tUSD8 tx:", rc.hash, "| raised:", fmt(await pay.pots(0).then((p) => p.raised)));
  console.log("waiting for deadline (+10 min)...");
  await new Promise((r) => setTimeout(r, 601_000));
  tx = await pay.claim(0);
  rc = await tx.wait();
  console.log("claim tx:", rc.hash, "| beneficiary tUSD8 now:", fmt(await tusd8.balanceOf(wallet.address)));

  // Pot #2 — missed goal, then refunded. Goal 5 tUSD8, deadline +5 min, pledge 1.
  console.log("\n--- Pot #2 (missed -> refund) ---");
  const now2 = Math.floor(Date.now() / 1000);
  tx = await pay.createPot(wallet.address, 5_000000n, now2 + 300, "Demo pot 2: kado guru (gagal, refund)");
  rc = await tx.wait();
  console.log("createPot #1 tx:", rc.hash);
  tx = await pay.pledge(1, 1_000000n);
  rc = await tx.wait();
  console.log("pledge 1 tUSD8 tx:", rc.hash);
  console.log("waiting for deadline (+5 min)...");
  await new Promise((r) => setTimeout(r, 301_000));
  const balBefore = await tusd8.balanceOf(wallet.address);
  tx = await pay.refund(1);
  rc = await tx.wait();
  console.log("refund tx:", rc.hash, "| refunded:", fmt((await tusd8.balanceOf(wallet.address)) - balBefore));
  console.log("\nDONE. KumpulPay:", payAddr);
}

main().catch((e) => {
  console.error("ERROR:", e?.shortMessage || e?.message || e);
  process.exit(1);
});
