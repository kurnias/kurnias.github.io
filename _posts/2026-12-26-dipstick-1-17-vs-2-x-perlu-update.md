---
layout: post
title: "DipStick 1.17 ke 2.x: Perlu Update atau Tidak?"
date: 2026-12-26 22:49:44 +0700
---

DipStick 2.0 untuk NanoVNA-H4 rilis 20 Desember 2026, dan versi 2.01 menyusul di hari yang sama. Buat yang alatnya sudah lancar dengan DT-1.17, pertanyaannya sederhana: perlu ikut naik?

Jawaban singkatnya: **perlu kalau PORT 2 dipakai, atau kalau sering mengukur di luar band ham.** Kalau alatnya cuma untuk mengecek SWR antena, 1.17 masih cukup.

Belum kenal DipStick? Mulai dari [tulisan sebelumnya](https://sind.hu/2026/12/19/dipstick-nanovna-h4-antenna-analyzer.html), termasuk cara memasangnya.

## Kenapa Lompat ke 2.0?

DT-1.17 tinggal punya sisa ruang [20 byte](https://github.com/HamRadioDude/NanoVNA-DipStick/releases/tag/DT-2.0-test1). Tepat di atasnya ada kalibrasi pabrik yang sengaja tidak disentuh, jadi firmware-nya mentok.

Solusinya, firmware dipecah jadi dua bagian yang mengapit kalibrasi itu. Dari situlah datang ruang untuk fitur baru.

## Bedanya Apa?

| | DT-1.17 | DT-2.x |
| --- | --- | --- |
| Frekuensi di luar daftar band | Tidak ada | Custom range |
| Layar PORT 2 | Tidak ada | Loss/Gain, Filter Check, Choke Check |
| Titik tanpa kalibrasi | Bisa tetap diberi nilai | Angka abu-abu, NO CAL |
| Backup ke kartu exFAT | Bisa hang | Sudah diperbaiki |
| File pemasangan H4 | `.bin` | `.dfu` atau `.hex` |

Dengan layar PORT 2, alat ini bisa mengecek filter, atenuator, loss coax, dan choke balun, bukan cuma antena.

Perubahan NO CAL kelihatannya kecil, tapi penting. Angka tanpa kalibrasi bisa tampak bagus padahal tidak berarti apa-apa. Sekarang alatnya tidak lagi memberi label GOOD, OK, atau HIGH untuk angka seperti itu.

## Yang Tidak Berubah

Akurasinya. Generator, bridge, dan konektornya tetap sama. Di atas 300 MHz, H4 masih [mengandalkan harmonik](https://rigexpert.com/news/a-poor-mans-rigexpert-a-close-look-at-the-dipstick-firmware-for-nanovna-h4-december-11-2026-%C2%B7-rigexpert-ukraine-dipstick-makes-the-nanovna-h4-much-easier-to-use-but-it-does-not-turn-it-i/) dengan sinyal yang lebih lemah.

## Kalau Mau Naik

1. **Ambil [DT-2.01](https://github.com/HamRadioDude/NanoVNA-DipStick/releases/tag/DT-2.01), bukan 2.0.** Bedanya ada di Choke Check yang lebih sederhana dan warna tema.
2. **Backup dulu**, baik firmware maupun kalibrasinya.
3. **Jangan memasang file `.bin`.** Untuk 2.x, cara itu menghapus kalibrasi pabrik. Perintah lama dengan `-s 0x08000000` juga jangan dipakai.
4. **Cek lagi Generator chip** setelah update. Unit berlabel 4.4_ZK memakai SWC5351.
5. **Jalankan langkah THRU** sebelum memakai layar PORT 2.

```bash
dfu-util -a 0 -D NanoVNA-H4_DipStick-DT-2.01.dfu
```

Menurut [FAQ resminya](https://github.com/HamRadioDude/NanoVNA-DipStick/blob/main/FAQ.md), kalibrasi, hasil tersimpan, dan setelan dari DT-1.x tetap terbawa.

## Kapan Lebih Baik Menunggu?

Versi 2.x masih sangat baru. Di beberapa H4, kalibrasinya gagal padahal lancar di firmware bawaan, dan saat 2.0 dirilis penyebabnya [belum diketahui](https://github.com/HamRadioDude/NanoVNA-DipStick/issues/317).

Jadi kalau 1.17 sudah lancar dan alatnya mau dipakai akhir pekan ini, menunggu beberapa minggu tidak ada ruginya. Kalau ada filter atau balun yang sudah lama ingin diukur, 2.01 layak dicoba, asal backup-nya sudah aman.

*Catatan: perbandingan ini disusun dari halaman rilis, FAQ, dan laporan pengguna, bukan dari uji berdampingan kedua versi.*

---

**In English:** Should you move from DipStick DT-1.17 to 2.x on the NanoVNA-H4? Yes, if you need the PORT 2 screens (Loss/Gain, Filter Check, Choke Check) or a custom frequency range. If you only check antenna SWR, 1.17 is still fine. Get DT-2.01, make a backup first, and never flash the H4 file as a `.bin`. Accuracy does not change, because the hardware is the same. 73 de YD0ABC
