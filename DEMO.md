# GuessDaily demo video

- File: `demo.mp4` (55 detik, 1280x720, ~3 MB), dibuat 1 Des 2026 ~21:05 WIB.
  Di-upload ke YouTube (Unlisted): https://youtu.be/--ySm-zHwb8.
- Segmen 1 (25 detik): halaman realm live di Onyx gnoweb — Day 1, leaderboard
  (pemenang 2 guesses), total guesses 2. Screenshot headless Chrome lewat
  proxy lokal (lihat `~/tmp-build/local-proxy.py`).
- Segmen 2 (30 detik): papan bukti on-chain — alamat realm, 3 tx hash
  (deploy, SetDay, win) + ringkasan verifikasi.
- Dibangun dari stills + zoom halus (ffmpeg zoompan), bukan rekaman layar
  interaktif, karena kedua adegan adalah halaman statis.
- Script perekam Xvfb asli ada di `record_demo.sh` (gagal di VM ini karena
  Chrome tidak bisa lewat proxy egress tanpa auth; solusinya proxy CONNECT
  lokal di 127.0.0.1:8888).
