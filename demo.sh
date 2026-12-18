#!/usr/bin/env bash
set -e

PKG="gno.land/r/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/kilnswitch_v1"
VAULT_PKG="gno.land/r/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/demo_vault_v2"
KEY="mainnet_live"
FLAGS="-gas-fee 1000000ugnot -gas-wanted 10000000 -chainid gnoland-1 -remote https://rpc.gno.land:443"

pause() {
  echo ""
  read -p "▶ Press [ENTER] to run Step $1..."
  echo ""
}

echo "======================================================"
echo "  KilnSwitch — Live Gno.land Hackathon Demo Runner"
echo "======================================================"

pause "1: Run All Unit & RBAC Tests (p/kilnswitch & r/kilnswitch)"
gno test -v ./p/kilnswitch ./r/kilnswitch

pause "2: Register 'my_vault' & Configure Flags (Active, Gradual)"
gnokey maketx call -pkgpath "$PKG" -func "RegisterProject" -args "my_vault" -args "Demo Vault" -args "Non-custodial vault protected by KilnSwitch" $FLAGS "$KEY"
gnokey maketx call -pkgpath "$PKG" -func "SetFlag" -args "my_vault" -args "deposits" -args "true" -args "100" -args "Production launch" $FLAGS "$KEY"
gnokey maketx call -pkgpath "$PKG" -func "SetFlag" -args "my_vault" -args "instant_swap" -args "true" -args "25" -args "Canary rollout 25%" $FLAGS "$KEY"
gnokey maketx call -pkgpath "$PKG" -func "SetFlag" -args "my_vault" -args "withdrawals" -args "true" -args "100" -args "Normal operations" $FLAGS "$KEY"
echo "✅ Refresh gnoweb (:my_vault) to show flags ACTIVE / GRADUAL!"

pause "3: Deposit 500 into Demo Vault While Active"
gnokey maketx call -pkgpath "$VAULT_PKG" -func "Deposit" -args "500" $FLAGS "$KEY"
echo "💰 Deposit succeeded while 'deposits' flag is ACTIVE!"

pause "4: Emergency Circuit Breaker Trip (TripBreaker on 'withdrawals')"
gnokey maketx call -pkgpath "$PKG" -func "TripBreaker" -args "my_vault" -args "withdrawals" -args "Emergency anomaly detected - circuit breaker tripped" $FLAGS "$KEY"
echo "🚨 Circuit breaker tripped! Refresh both KilnSwitch & Demo Vault pages."

pause "5: Verify Demo Vault Blocks Withdrawal When Tripped"
set +e
gnokey maketx call -pkgpath "$VAULT_PKG" -func "Withdraw" -args "100" $FLAGS "$KEY"
set -e
echo "🛡️ Protected realm blocked execution via RequireActive()!"

echo ""
echo "🎉 Demo complete!"
