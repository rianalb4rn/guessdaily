# GuessDaily — Gnome Tavern Hackathon

Daily number-guessing game on Gno.land (testnet Onyx). Each day has one
secret number from 1–100; players call `Guess(n)` and get "too low" /
"too high" / "correct", attempts are counted per player, and the realm
keeps a leaderboard of the day's winners (fewest guesses wins). The
deployer (owner) starts each new day with `SetDay`. The realm renders
itself via `Render` — no separate website needed for the demo.

Status: **v2 LIVE on Onyx testnet** (12 Dec 2026), improved build
replacing v1 for the Gnome Tavern resubmission.
Realm v2: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2
Deploy tx `pY9LP5QzNgcagBnHRWndGhSGp29R5syJ/h9rz2oNQx4=` @ height 1797120.
v2 adds a waiting state before the first `SetDay`, per-player all-time
stats (points, wins, best, streak), an all-time leaderboard, a richer
Render board with recent-guesses feed, and clean day rollover.
Gameplay verified live 12 Dec 2026 (wrong guess → hint, winning guess,
leaderboard 2 guesses / +95 points). Full record in `DEPLOY-v2.md`,
submission text in `SUBMISSION-v2.md`.

v1 (original submission, 1 Dec 2026) stays live untouched:
https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily
(deploy tx `ntDdorzNLvdUpBw1BsOOfgfGhe9E4+Dah2H1smsJIOo=` @ height
1550031; record in `DEPLOY.md`, text in `SUBMISSION.md`).
The realm renders itself via `Render` on gnoweb — no separate website needed.

## Layout

- `r/guessdaily2/` — the v2 realm (`guessdaily2.gno`,
  `guessdaily2_test.gno`, `gnomod.toml` with module
  `gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2`)
- `r/guessdaily/` — the v1 realm (kept for reference)
- `NOTES.md` — toolchain, testnet details, verified commands

## Run locally

```sh
export PATH="$HOME/.gno/bin:$PATH" GNOROOT="$HOME/.gno/src"
cd r/guessdaily2
gno fmt ./... && gno lint ./... && gno test ./...
gnodev .   # local chain + gnoweb at http://localhost:8888
```

## Before testnet deploy

1. Create a key (`gnokey add <name>`) — the deployer; NEVER share its
   mnemonic. Its `g1…` address becomes the realm namespace.
2. Re-init the module path: `gno mod init gno.land/r/<g1-addr>/guessdaily`.
3. Faucet funds at https://faucet.gno.land (chain `onyx-1`).
4. `gnokey maketx addpkg -pkgpath gno.land/r/<g1-addr>/guessdaily
   -pkgdir . -gas-fee 5000ugnot -gas-wanted 5000000
   -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <name>`
5. Realm will be browsable at
   `https://onyx.testnets.gno.land/r/<g1-addr>/guessdaily`.

Secret design: the daily secret is chosen by the owner with SetDay,
never derived from public data, so it cannot be computed from the
code. (An earlier draft derived it from the day number; fixed 1 Dec
because anyone reading the code could compute it and win in 1 guess.)
