# KilnSwitch — On-Chain Feature Flag & Circuit-Breaker Registry for Gno.land

**KilnSwitch** is a composable feature-flag, gradual rollout, and emergency circuit-breaker primitive built for [Gno.land](https://gno.land). It enables smart contract teams to safely roll out new features by address percentage and empower designated **Guardians** to pause vulnerable functions in seconds—without deploying proxy upgrades or giving Guardians full admin control.

---

## Live Mainnet Deployments (`gnoland-1`)

* **2-Minute Video Walkthrough:** https://youtu.be/VXmS29YFYGQ

* **Control Plane Realm (`r/kilnswitch`):** https://gno.land/r/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/kilnswitch_v1
* **Sample Protected Consumer (`r/demo_vault`):** https://gno.land/r/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/demo_vault_v1
* **Pure Library Package (`p/kilnswitch`):** `gno.land/p/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/kilnswitch_v1`

---

## Key Features

1. **Two-Tier Security (Admin vs. Guardian):**
   * **Admins** own the project namespace, manage Guardians, configure flags, and adjust rollout percentages (`0%–100%`).
   * **Guardians** hold *trip-only* emergency permissions (`TripBreaker`). They can immediately pause a flag during an incident, but **cannot** unpause it or alter rollout parameters.
2. **Deterministic Percentage Rollouts (`SHA-256`):**
   * `IsEnabledForAddress` hashes `flagKey + ":" + userAddress` so a user consistently lands inside or outside a gradual rollout cohort (e.g., 25% beta release).
3. **Immutable On-Chain Toggle Audit Log:**
   * Every `SetFlag` and `TripBreaker` call records the block height, actor address, action (`SET` / `TRIP`), resulting percentage, and human-readable audit reason directly in the `gnoweb` UI.
4. **Zero-Friction Integration:**
   * Integrate via cross-realm call in **3 lines of Gno**, or import `p/kilnswitch` directly for local storage inside your own realm.

---

## Quick Integration Guide

### Option A: Cross-Realm Guard (`r/kilnswitch`)
```go
import "gno.land/r/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/kilnswitch_v1"

func Withdraw(cur realm, amount int64) {
	// Automatically panics (reverts) with the audit reason if paused or tripped
	kilnswitch.RequireActive("my_vault", "withdrawals")

	// ... protected withdrawal logic ...
}
```

### Option B: Embedded Pure Package (`p/kilnswitch`)
```go
import ks "gno.land/p/g1sj0rglavvfqfrg5nd4h4lhdle5vtqqp44xap5e/kilnswitch_v1"

var flags = ks.NewFlagSet()

func BetaFeature(user address) bool {
	return flags.IsEnabledForAddress("beta_swap", user)
}
```

---

## Repository Structure

```text
kilnswitch/
├── p/kilnswitch/          # Pure stateless FlagSet library & deterministic rollout hashing
│   ├── flagset.gno
│   └── flagset_test.gno
├── r/kilnswitch/          # Stateful registry realm, Admin/Guardian RBAC, audit log & gnoweb UI
│   ├── registry.gno
│   ├── render.gno
│   └── registry_test.gno
└── r/demo_vault/          # Sample consumer vault demonstrating live cross-realm circuit breaking
    └── vault.gno
```

---

## Running Tests Locally

```bash
cd p/kilnswitch && gno test -v .
cd ../../r/kilnswitch && gno test -v .
```
