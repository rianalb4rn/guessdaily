# GuessDaily — testnet deploy record (1 Dec 2026)

## Live realm
- URL: https://onyx.testnets.gno.land/r/g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372/guessdaily
- Chain: Onyx / Test17 (`onyx-1`), RPC https://rpc.onyx.testnets.gno.land:443

## Deployer
- Key name: `jaegyeon-deploy` (gnokey keybase `~/.config/gno`)
- Address: `g180rdcvad3u2ar2tnndmxx0ev72ut27zlnu3372`
- Mnemonic: `~/workspace/gnome-tavern/deployer-mnemonic.txt` (chmod 600, NEVER share)
- Key password: `~/workspace/gnome-tavern/deployer-password.txt` (chmod 600)
- Faucet: 100 GNOT, claimed by the user 1 Dec ~20:48 WIB

## Transactions (all verified on-chain)
| Action | Height | TX hash (base64) | Notes |
|---|---|---|---|
| Deploy realm (`addpkg`) | 1550031 | `ntDdorzNLvdUpBw1BsOOfgfGhe9E4+Dah2H1smsJIOo=` | gas used 10,422,551 (first try failed: gas-wanted 5,000,000 too low; redeployed with 12,000,000 + fee 20,000ugnot) |
| `SetDay(1, secret)` | 1550047 | `ghJy5Xq3Ejewg9CkzsM46rhszH8Eh7fqtC/+bzwEej4=` | gas used 2,196,163 (first try failed: gas-wanted 2,000,000 too low; redeployed with 3,000,000) |
| `Guess(73)` — wrong | 1550050 | `feIRi+/pbXGwfRj4IabGfUoAvcLIMClc4Io3Ag6muuQ=` | hint path verified; TotalGuesses became 1; cost 21,300ugnot |
| `Guess(secret)` — win | 1550053 | `ssHbSMztAtmRNEnL0nDOhkxuM8a3baS+xLqdnoX6Brc=` | win path verified; leaderboard: deployer, 2 guesses |

- Balance after 4 txs: 98,736,400 ugnot (~98.7 GNOT). Total spend ~1.26 GNOT.
- Day 1 secret: see `~/workspace/gnome-tavern/day1-secret.txt` (chmod 600, do NOT post publicly — it is the live answer for day 1). For the demo video, start a fresh day with `SetDay` and a new secret so the board is clean.

## Tooling fix (VM-specific, 1 Dec 2026)
- Stock `gnokey` v1.8.0 cannot reach the Onyx RPC from this VM: its RPC
  client builds a custom `http.Transport` with a `DialContext` that dials
  the origin directly and ignores `HTTPS_PROXY`, but the VM has no direct
  egress (all traffic must go through the egress proxy). Symptom:
  `tls: first record does not look like a TLS handshake`.
- Fix: patched `~/.gno/src/tm2/pkg/bft/rpc/lib/client/http/client.go`
  (add `Proxy: http.ProxyFromEnvironment`, and make `DialContext` dial the
  address the transport asks for instead of always dialing `remoteAddr`),
  then built `~/.gno/bin/gnokey-proxy` with Go 1.25.4
  (`go build -o ~/.gno/bin/gnokey-proxy ./gno.land/cmd/gnokey`,
  `TMPDIR=$HOME/tmp-build` because `/tmp` is a 512M tmpfs and the build
  needs more). All deploy/call/query commands above used `gnokey-proxy`.
- The patch is local-only (vendored source in `~/.gno/src`, never
  committed or pushed). Stock `gnokey` still fails against this RPC.

## Gas notes
- `addpkg` needs ~10.5M gas (realm + test file); use gas-wanted 12,000,000, fee 20,000ugnot.
- `call` needs ~2.2M gas; use gas-wanted 3,000,000, fee 5,000ugnot.
- Gas floor 1 ugnot / 1000 gas; storage deposit 100 ugnot / byte.
