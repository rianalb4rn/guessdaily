# GuessDaily — Gnome Tavern Hackathon

Daily number-guessing game on Gno.land (testnet Onyx). Each day has one
secret number from 1–100; players call `Guess(n)` and get "too low" /
"too high" / "correct", attempts are counted per player, and the realm
keeps a leaderboard of the day's winners (fewest guesses wins). The
deployer (owner) starts each new day with `SetDay`. The realm renders
itself via `Render` — no separate website needed for the demo.

Status: **LIVE on Onyx testnet** (1 Dec 2026, ~20:56 WIB).
Realm: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily
Deploy tx `ntDdorzNLvdUpBw1BsOOfgfGhe9E4+Dah2H1smsJIOo=` @ height 1550031.
Day 1 started (`SetDay` tx `ghJy5Xq3Ejewg9CkzsM46rhszH8Eh7fqtC/+bzwEej4=`), gameplay
verified live: a wrong guess (hint path) then the winning guess, leaderboard
shows the deployer with 2 guesses. Full record in `DEPLOY.md`.
The realm renders itself via `Render` on gnoweb — no separate website needed.

## Layout

- `r/guessdaily/` — the realm (`guessdaily.gno`, `guessdaily_test.gno`,
  `gnomod.toml` with module `gno.land/r/jaegyeon/guessdaily`)
- `NOTES.md` — toolchain, testnet details, verified commands

## Run locally

```sh
export PATH="$HOME/.gno/bin:$PATH" GNOROOT="$HOME/.gno/src"
cd r/guessdaily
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
