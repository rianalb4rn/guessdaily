# GuessDaily v2 — Gnome Tavern Hackathon submission (improved build)

## What it is
A daily number-guessing game as a Gno realm on Gno.land (Onyx testnet).
Each day hides one secret number from 1–100, chosen by the owner when
starting the day with `SetDay(day, secret)`. Players call `Guess(n)` and
get "too low" / "too high" / "correct". Attempts are counted per player;
the realm keeps a leaderboard of the day's winners (fewest guesses wins,
first win breaks ties) and renders its own board via `Render` — no
separate website needed.

This is the improved v2 build, submitted as a new build replacing v1
(`r/guessdaily/`, deployed 1 Dec 2026). v2 is a fresh realm at a new
path (`r/guessdaily2/`); v1 stays untouched on-chain.

## What's new in v2
- **Waiting state.** Before the owner starts the first day, guessing is
  closed with an explicit message and the board renders a clear
  "waiting for the next day" status. (v1 guessed against a placeholder
  secret until the owner called `SetDay`.)
- **Player statistics across days.** Every player accumulates points,
  total wins, a best (fewest-guesses) win record, a consecutive-day win
  streak, and a lifetime guess count. Check yours with `MyStats()` or
  anyone's with `StatsOf(address)`.
- **Scoring.** Winning in k guesses earns `max(10, 100 − 5·(k−1))`
  points — 100 for a first-guess win, −5 per extra guess. The win
  message reports points earned and current streak.
- **All-time leaderboard.** Ranked by points, then wins, then best win
  (`AllTimeLeaderboard()`), alongside today's winners board.
- **Richer Render board.** Day status, today's totals (guesses /
  players / winners), today's winners table, a live feed of the 10 most
  recent guesses, the all-time table, and a scoring explainer.
- **Clean day rollover.** The day number must strictly increase, so a
  live day can never be silently reset; per-day counters (attempts,
  winners, total guesses, recent feed) reset on `SetDay` while all-time
  stats persist. (v1 never reset its total-guesses counter.)
- **More tests.** 5 test functions covering the waiting state, full day
  flow and points, streak build/reset across days, `SetDay` guards
  (owner-only, secret range, increasing day), and the recent-feed cap.
  `gno fmt`, `gno lint`, and `gno test` all pass.

## Live deployment
- Realm: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2
- Chain: Onyx / Test17 (`onyx-1`)
- Deploy tx: `pY9LP5QzNgcagBnHRWndGhSGp29R5syJ/h9rz2oNQx4=` (height 1797120, 12 Dec 2026)
- `SetDay(1, secret)` tx: `RF0pjntDND3Ny5E0qfK4k7RI8LomsoenkNW3DrxJwA4=` (height 1797163)
- Gameplay verified on-chain 12 Dec 2026: a wrong guess (hint path,
  tx `03ZosSsMG0C5gCq1QWlSm2ehhXlEgd+SPvYj4knnC+A=` @1797165), then the
  winning guess (tx `M13nHjE66a8LZfOF6IQyLuzamWfumCFdGvCNatf3v88=`
  @1797167). Leaderboard shows the deployer with 2 guesses (+95 points);
  all-time board: 95 points, 1 win, best 2, streak 1. All four txs
  confirmed `success: true` in the official Onyx tx-indexer.

## How to play (testnet)
1. Get GNOT from the faucet at https://faucet.gno.land (Onyx).
2. Open the realm URL above to see today's board, or guess with `gnokey`:
   `gnokey maketx call -pkgpath gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2 -func Guess -args <n> -gas-fee 10000ugnot -gas-wanted 5000000 -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your-key>`
3. Check the boards any time via the realm page or:
   `gnokey query vm/qeval --data "gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2.Leaderboard()" -remote https://rpc.onyx.testnets.gno.land:443`
   `gnokey query vm/qeval --data "gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2.AllTimeLeaderboard()" -remote https://rpc.onyx.testnets.gno.land:443`

## Design notes
- The secret is chosen by the owner with `SetDay`, never derived from
  public data, so it cannot be computed from the code. (An earlier v1
  draft derived it from the day number; that was fixed before deploy.)
- Caller identity uses the threaded `cur realm` parameter
  (`cur.Previous().Address()`), the Gno v1.8.0 idiom — never `tx.origin`.
- The realm renders itself via `Render`, so no separate website is
  needed for the demo.
- Mainnet readiness: the same package deploys unchanged to Gno.land
  mainnet (`gnoland-1`) under the deployer's namespace; only the
  `-chainid`/`-remote` flags change.

## Repo layout
- `r/guessdaily2/guessdaily2.gno` — the v2 realm
- `r/guessdaily2/guessdaily2_test.gno` — tests (`gno test` 5/5 pass)
- `r/guessdaily2/gnomod.toml` — module `gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2`
- `r/guessdaily/` — v1 realm (original submission, kept for reference)
- `README.md`, `NOTES.md`, `DEPLOY.md`, `DEPLOY-v2.md` — setup,
  toolchain, and deploy records

## Demo video
https://youtu.be/--ySm-zHwb8 (Unlisted, 55 seconds; local file
`demo.mp4`). Recorded against v1: the gameplay flow (guess → hint →
win → leaderboard) is identical in v2, but the video does not show the
new stats, streaks, all-time leaderboard, or richer board.
