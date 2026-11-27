#!/usr/bin/env bash
# Local end-to-end smoke test on anvil (Shanghai, like Aevum).
# Proves: deploy -> createPot -> approve -> pledge -> warp -> claim, plus refund path.
set -e
export PATH="$HOME/.foundry/bin:$PATH"
cd ~/workspace/aevum-challenge
KEY=$(grep -A 5 'Private Keys' /tmp/kumpulpay-anvil.log | grep '(0)' | awk '{print $2}')
ACCT=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
RPC=http://127.0.0.1:9545

anvil --port 9545 --hardfork shanghai --chain-id 31337 > /tmp/kumpulpay-anvil.log 2>&1 &
ANVIL_PID=$!
trap "kill $ANVIL_PID 2>/dev/null || true" EXIT
for i in $(seq 1 20); do grep -q "Private Keys" /tmp/kumpulpay-anvil.log && break; sleep 0.5; done

echo "== deploy MockUSD8 =="
MOCK=$(forge create test/KumpulPay.t.sol:MockUSD8 --rpc-url $RPC --private-key $KEY --broadcast --json 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin)['deployedTo'])")
echo "MockUSD8: $MOCK"
echo "== mint 100 tUSD8 to acct =="
cast send $MOCK "mint(address,uint256)" $ACCT 100000000 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('mint tx:', json.load(sys.stdin)['transactionHash'])"
echo "== deploy KumpulPay (cast --create) =="
BYTECODE=$(python3 -c "import json; print(json.load(open('out/KumpulPay.sol/KumpulPay.json'))['bytecode']['object'])")
ARGS=$(cast abi-encode "constructor(address)" $MOCK 2>/dev/null)
PAYTX=$(cast send --rpc-url $RPC --private-key $KEY --create "${BYTECODE}${ARGS:2}" --json 2>/dev/null)
PAY=$(echo "$PAYTX" | python3 -c "import json,sys; print(json.load(sys.stdin)['contractAddress'])")
echo "KumpulPay: $PAY"
echo "== approve + createPot(goal 3, deadline +600s) =="
cast send $MOCK "approve(address,uint256)" $PAY 4000000 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('approve tx:', json.load(sys.stdin)['transactionHash'])"
NOW=$(cast block --rpc-url $RPC --json 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); b=d.get('data',d); t=b['timestamp']; print(int(t,16) if isinstance(t,str) and t.startswith('0x') else t)")
DL=$((NOW + 600))
cast send $PAY "createPot(address,uint256,uint64,string)" $ACCT 3000000 $DL "smoke pot" --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('createPot tx:', json.load(sys.stdin)['transactionHash'])"
echo "== pledge 3 tUSD8 =="
cast send $PAY "pledge(uint256,uint256)" 0 3000000 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('pledge tx:', json.load(sys.stdin)['transactionHash'])"
cast call $PAY "statusOf(uint256)(uint8)" 0 --rpc-url $RPC
echo "== warp +601s, claim =="
cast rpc anvil_increaseTime 601 --rpc-url $RPC >/dev/null
cast rpc anvil_mine --rpc-url $RPC >/dev/null
cast call $PAY "statusOf(uint256)(uint8)" 0 --rpc-url $RPC
cast send $PAY "claim(uint256)" 0 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('claim tx:', json.load(sys.stdin)['transactionHash'])"
echo -n "beneficiary tUSD8: "
cast call $MOCK "balanceOf(address)(uint256)" $ACCT --rpc-url $RPC
echo "== refund path: pot 1 goal 5, pledge 1, warp, refund =="
NOW=$(cast block --rpc-url $RPC --json 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); b=d.get('data',d); t=b['timestamp']; print(int(t,16) if isinstance(t,str) and t.startswith('0x') else t)")
DL=$((NOW + 300))
cast send $PAY "createPot(address,uint256,uint64,string)" $ACCT 5000000 $DL "smoke pot 2" --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('createPot tx:', json.load(sys.stdin)['transactionHash'])"
cast send $PAY "pledge(uint256,uint256)" 1 1000000 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('pledge tx:', json.load(sys.stdin)['transactionHash'])"
cast rpc anvil_increaseTime 301 --rpc-url $RPC >/dev/null
cast rpc anvil_mine --rpc-url $RPC >/dev/null
cast call $PAY "statusOf(uint256)(uint8)" 1 --rpc-url $RPC
cast send $PAY "refund(uint256)" 1 --rpc-url $RPC --private-key $KEY --json 2>/dev/null | python3 -c "import json,sys; print('refund tx:', json.load(sys.stdin)['transactionHash'])"
echo -n "final tUSD8 (expect 100000000 = 100): "
cast call $MOCK "balanceOf(address)(uint256)" $ACCT --rpc-url $RPC
echo "SMOKE TEST DONE"
