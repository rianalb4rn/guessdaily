# GuessDaily — setup notes (1 Dec 2026)

## Toolchain (installed 1 Dec 2026)

- Installer: official one-line installer, `curl -fsSL
  https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh`
- Install dir: `~/.gno/bin` (binaries: `gno`, `gnokey`, `gnodev`, `gnoweb`)
- Versions (verified): **gno v1.8.0, gnokey v1.8.0** (`gnodev --help` works;
  `gnoweb --help` works). Toolchain = Gno v1.8.0 (matches the v1.8.0 the
  Tavern Wagers realm used).
- Source checkout (for stdlib): `~/.gno/src` — `git clone --depth 1
  --branch v1.8.0 https://github.com/gnolang/gno.git` (196 MB).
- Env (persisted in `~/.bashrc`):
  `export PATH="$HOME/.gno/bin:$PATH"` and `export GNOROOT="$HOME/.gno/src"`

## Gotcha: GNOROOT is mandatory with precompiled binaries

The precompiled binaries bake in `GNOROOT="/__w/gno/gno"` (the CI build
path). Without `GNOROOT` set, `gno fmt/lint/test` and `gno doc` fail
with `unable to load "/__w/gno/gno/gnovm/stdlibs"`. Fix: clone the repo
at the matching tag and export `GNOROOT` to it. No Go install needed
(precompiled binaries; building from source would need Go 1.25+).

## Gotcha: there is no `std` package in v1.8.0

The docs' `std.OriginCaller()` / `std.Address` API is gone. In v1.8.0:

- Caller identity: threaded `cur realm` parameter,
  `cur.Previous().Address()` returns the builtin `address` type
  (see `examples/gno.land/r/demo/defi/foo20/foo20.gno`).
- `init(cur realm)` — init takes `cur`; the deployer is captured as
  owner via `cur.Previous().Address()` (per `ownable` package docs).
- Do NOT use `chain/runtime/unsafe.OriginCaller()` (tx.origin equivalent;
  repo AGENTS.md forbids it beside a `cur realm` parameter).
- Test functions take `cur realm` as first param:
  `func TestX(cur realm, t *testing.T)`, calls as `Fn(cross(cur))`.
- `testing.SetOriginCaller(addr)` controls what `cur.Previous().Address()`
  returns inside test cross-calls (verified by probe).
- In `gno test`, `init` runs with NO user caller, so `owner` is empty
  there. Tests simulate the on-chain deploy by assigning `owner`
  directly (same-package assignment, as the counter example does with
  `counter = 0`).

## Testnet (Onyx / Test17)

- Chain ID: `onyx-1` (launched 2026-09-28; runs mainnet's code)
- RPC: `https://rpc.onyx.testnets.gno.land:443`
  (alias `https://rpc.latest.testnets.gno.land:443` always = current testnet)
- Web: `https://onyx.testnets.gno.land` (gnoweb; realm pages under `/r/<addr>/<name>`)
- Faucet: `https://faucet.gno.land` (paste `g1…` address, pick testnet)
- Gas floor: 1 ugnot / 1000 gas; storage deposit 100 ugnot / byte
- Mainnet for reference: chain `gnoland-1`, RPC `https://rpc.gno.land:443`
- Deploy namespace: `gno.land/r/<your-g1-addr>/…` (no registration needed)

## Verified commands (all run 1 Dec 2026, exit 0 unless noted)

```sh
export PATH="$HOME/.gno/bin:$PATH" GNOROOT="$HOME/.gno/src"
gno version            # gno version: v1.8.0
gnokey version         # gnokey version: v1.8.0
cd ~/workspace/gnome-tavern/r/guessdaily
gno mod init gno.land/r/jaegyeon/guessdaily   # wrote gnomod.toml (gno = "0.9")
gno fmt ./...          # FMT OK
gno lint ./...         # LINT OK
gno test -v ./...      # 3/3 PASS: TestDayOneFlow, TestSetDayResets, TestGuessOutOfRange
gnodev .               # node ready in ~3s; gnoweb http://127.0.0.1:8888
curl http://localhost:8888/r/jaegyeon/guessdaily   # HTTP 200, renders
                       # "Day 1 — guess the secret number (1-100).",
                       # "No winners yet today", "Total guesses today: 0"
```

## NOT done (blocked by task constraints, not by errors)

- No live `gnokey maketx call` against the local chain: `gnokey list`
  is empty — gnodev's auto-created `_default` dev key lives only in
  gnodev's in-memory keybase, not on disk — and creating a key was
  out of scope for this task. The documented call shape (from
  docs.gno.land) is in README.md.
- No testnet deploy, no wallet/key created, no faucet use, no GitHub repo.
- No private key or seed was written anywhere. (gnodev printed its
  auto-generated local dev mnemonic to /tmp/gnodev.log only; it was
  not copied anywhere and is devnet-only.)

## Module path note

Local module is `gno.land/r/jaegyeon/guessdaily` (placeholder namespace).
At deploy time re-init to the deployer's address namespace:
`gno.land/r/<g1-addr>/guessdaily` (see README.md step 2).
