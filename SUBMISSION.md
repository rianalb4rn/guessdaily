# GuessDaily — Gnome Tavern Hackathon submission

## What it is
A daily number-guessing game as a Gno realm on Gno.land (Onyx testnet).
Each day has one secret number from 1–100. Players call `Guess(n)` and get
"too low" / "too high" / "correct". Attempts are counted per player, and the
realm keeps a leaderboard of the day's winners (fewest guesses wins).
The deployer starts each new day with `SetDay(day, secret)`.

## Live deployment
- Realm: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily
- Chain: Onyx / Test17 (`onyx-1`)
- Deploy tx: `ntDdorzNLvdUpBw1BsOOfgfGhe9E4+Dah2H1smsJIOo=` (height 1550031, 1 Dec 2026)
- `SetDay` tx: `ghJy5Xq3Ejewg9CkzsM46rhszH8Eh7fqtC/+bzwEej4=` (height 1550047)
- Gameplay verified on-chain: a wrong guess, then the winning guess;
  leaderboard shows the winner with 2 guesses.

## How to play (testnet)
1. Get GNOT from the faucet at https://faucet.gno.land (Onyx).
2. Open the realm URL above, or call it with `gnokey`:
   `gnokey maketx call -pkgpath gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily -func Guess -args <n> -gas-fee 5000ugnot -gas-wanted 3000000 -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>`
3. Check the leaderboard any time via the realm page or
   `gnokey query vm/qeval --data "gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily.Leaderboard()"`.

## Design notes
- The secret is chosen by the owner with `SetDay`, never derived from public
  data, so it cannot be computed from the code. An earlier draft derived it
  from the day number; that was fixed before deploy.
- Caller identity uses the threaded `cur realm` parameter
  (`cur.Previous().Address()`), the Gno v1.8.0 idiom — never `tx.origin`.
- The realm renders itself via `Render`, so no separate website is needed.

## Repo layout
- `r/guessdaily/guessdaily.gno` — the realm
- `r/guessdaily/guessdaily_test.gno` — tests (`gno test` 3/3 pass)
- `r/guessdaily/gnomod.toml` — module `gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily`
- `README.md`, `NOTES.md`, `DEPLOY.md` — setup, toolchain, and deploy record

## Demo video
https://youtu.be/--ySm-zHwb8 (Unlisted, 55 detik; file lokal `demo.mp4`).
