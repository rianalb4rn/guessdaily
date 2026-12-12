# GuessDaily v2 — testnet deploy record (12 Dec 2026)

## Live realm
- URL: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2
- Package: `gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily2`
  (source `r/guessdaily2/`, package `guessdaily2`)
- Chain: Onyx / Test17 (`onyx-1`)
- Deployer: key `jaegyeon-deploy`, address
  `g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372` (same as v1)
- Day 1 secret: `~/workspace/gnome-tavern/day1-secret-v2.txt` (chmod 600,
  do NOT post publicly; day 1 already won by the deployer during
  verification, so start a fresh day with `SetDay` for any demo)

## Transactions (all verified in the official Onyx tx-indexer)
| Action | Height | TX hash (base64) | Notes |
|---|---|---|---|
| Deploy realm (`addpkg`) | 1797120 | `pY9LP5QzNgcagBnHRWndGhSGp29R5syJ/h9rz2oNQx4=` | gas used 26,890,641 (first simulation at gas-wanted 12,000,000 failed out-of-gas before broadcast; deployed with gas-wanted 30,000,000 + fee 40,000ugnot) |
| `SetDay(1, secret)` attempt 1 | 1797161 | `gJLUZ65cUeMq/I2vgiuxRmB1v3vDS6pjacNyv2bTMKI=` | FAILED out of gas (used 3,066,272 > wanted 3,000,000); fee spent |
| `SetDay(1, secret)` | 1797163 | `RF0pjntDND3Ny5E0qfK4k7RI8LomsoenkNW3DrxJwA4=` | gas used 3,066,972, gas-wanted 5,000,000, fee 10,000ugnot |
| `Guess(wrong)` | 1797165 | `03ZosSsMG0C5gCq1QWlSm2ehhXlEgd+SPvYj4knnC+A=` | hint path verified ("too high" in recent feed); gas used 3,093,469 |
| `Guess(secret)` — win | 1797167 | `M13nHjE66a8LZfOF6IQyLuzamWfumCFdGvCNatf3v88=` | win path verified; gas used 3,644,925 |

- Balance before: 98,736,400 ugnot. Balance after: 96,034,700 ugnot
  (~96.03 GNOT). Total spend ~2.70 GNOT (storage deposit + fees,
  including the failed SetDay attempt).
- Verified state after win (qeval): `Day()=1`, `TotalGuesses()=2`,
  `Leaderboard()` = deployer, 2 guesses (+95 points);
  `AllTimeLeaderboard()` = 95 points, 1 win, best 2, streak 1.

## RPC outage note (12 Dec 2026)
The official Onyx RPC (`https://rpc.onyx.testnets.gno.land:443`) was
hung during this deploy: TCP/TLS connected but `abci_query` never
answered (60–90s timeouts); `/status` answered only intermittently.
The chain itself was healthy (official tx-indexer height advancing,
gnoweb up). Broadcasts therefore went through the community fallback
full node `https://gnoland-onyx-rpc.hazennetworksolutions.com:443`
(signed locally with `gnokey-proxy`, chainid `onyx-1`; every tx then
verified independently in the official indexer
`https://indexer.onyx.testnets.gno.land/graphql/query`).
Calls used `-simulate skip` because the fallback node's simulation
panicked (`package not found` / GetBlockNode) before its store caught
up with the new package; state reads via qeval worked afterwards.
For mainnet deploy, prefer the official RPC
(`https://rpc.gno.land:443`, chainid `gnoland-1`) and normal simulation.

## Gas notes (v2)
- `addpkg` needs ~26.9M gas (realm + test file, ~19 KB total);
  use gas-wanted 30,000,000, fee 40,000ugnot.
- `call` needs ~3.1M gas (SetDay / wrong guess) to ~3.65M (winning
  guess); use gas-wanted 5,000,000, fee 10,000ugnot. The v1 figures
  (12M / 3M) are NOT enough for v2.
- Gas floor 1 ugnot / 1000 gas; storage deposit 100 ugnot / byte.
