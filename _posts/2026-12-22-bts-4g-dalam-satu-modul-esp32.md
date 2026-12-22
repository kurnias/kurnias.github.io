---
layout: post
title: "BTS 4G dalam Satu Modul ESP32"
date: 2026-12-22 19:53:06 +0700
---

Aku baru ketemu repo yang judulnya bikin baca dua kali: [ChipCell](https://github.com/whstudio123/ChipCell), base station LTE di dalam **satu ESP32-S31**. Chip yang sama memancarkan sinyal 4G, mengautentikasi SIM, lalu menyajikan halaman web ke HP. Tanpa SDR eksternal, tanpa core network terpisah.

Board-nya belum kupunya dan belum ada yang kucoba. Ini catatan kenapa proyek ini masuk daftar eksperimenku, dan urutan mencobanya.

## Apa yang Sudah Terbukti

Semua angka ini dari pembuatnya, diukur di lab berpelindung RF:

- Selnya di Band 41, 2500 MHz, TDD, lebar 5 MHz.
- iPhone 16 dan vivo S17t berhasil register dan membuka halaman dari board.
- Download HTTP di vivo sekitar 56 kbps.
- Halaman default terbuka dengan median 280 ms.

Batasannya juga jelas: satu HP saja, tanpa telepon, SMS, atau HTTPS. Jadi jangan bayangkan BTS pribadi buat di rumah. Kecepatannya sekelas modem dial-up, dan itu tidak mengurangi kerennya sama sekali.

## Kok Bisa Muat?

Radionya berjalan di 16 juta sampel kompleks per detik, jadi setengah frame LTE (5 ms) berisi 80.000 sampel IQ. Terlalu berat kalau semuanya dihitung langsung di mikrokontroler. Triknya: **jangan hitung yang sudah bisa ditebak.**

- **Bagian yang tetap diputar ulang.** Sinyal sinkronisasi, pilot, dan system information sudah disiapkan sebagai tabel, dengan jadwal yang berulang tiap 80 ms.
- **Yang dihitung cuma yang berubah.** Balasan untuk HP dibuat dengan IFFT 128 titik di 1,92 Msps, baru diinterpolasi ke 16 Msps.
- **Encoding cukup selisihnya.** Di random access response hanya 11 bit input yang bisa berubah, jadi cukup satu baseline dan 11 mask yang di-XOR.
- **Dua core dibagi tegas.** CPU1 memegang timing radio, CPU0 mengurus baseband dan IP.

Harganya adalah fleksibilitas: mengubah susunan resource LTE berarti membuat ulang tabelnya.

Ada bonus yang buatku sama menariknya. Pembuatnya juga membongkar register filter RC pemancar ESP32-S31, lengkap dengan hasil ukur 34 setting. Ini jenis dokumentasi yang jarang ada untuk radio di chip murah.

## Kenapa Layak Dicoba

Pertama, board resminya, ESP32-S31-Function-CoreBoard-1, dijual sekitar US$20 sebelum ongkir. Kedua, firmware-nya terbuka dengan lisensi GPL-3.0, jadi bisa dibaca sampai ke lapisan paling bawah. Ketiga, di roadmap-nya, target berikutnya adalah menjalankan ulang demo ini dari nol di board kedua. Mereproduksi hasil orang lain lalu melaporkannya, termasuk kalau gagal, sudah jadi kontribusi.

## Bagian yang Tidak Boleh Dianggap Enteng

**Ini pemancar di pita seluler berlisensi.** Izin amatir radioku tidak mencakup 2500 MHz, dan shielding saja tidak otomatis berarti boleh memancar. Yang bikin perlu ekstra hati-hati: board bisa mulai memancar begitu di-flash, dinyalakan, atau di-reset, bahkan tanpa SIM test. Kalau HP terus merespons, pancarannya tidak berhenti sendiri.

Selain board, demo lengkapnya butuh:

- kotak RF shield yang benar-benar tertutup,
- HP yang mendukung Band 41,
- USIM test yang bisa diprogram (SIM operator biasa tidak bisa),
- sinyal referensi LTE terisolasi di 2330,0 atau 2624,6 MHz untuk kalibrasi awal.

Yang terakhir ini menurutku paling merepotkan. Alat ukur juga jadi soal: NanoVNA-H4 punyaku dirancang sampai 1,5 GHz, jadi bukan alat yang tepat untuk memeriksa kebocoran di 2,5 GHz.

## Rencana Bertahap

1. **Baca dan build, tanpa flash.** Mulai dari `main/radio.c` dan `main/replay.c`, lalu pastikan firmware bisa dikompilasi dengan versi ESP-IDF yang mereka kunci.
2. **Terima saja dulu.** Begitu board datang, mulai dari [ESP-SDR](https://github.com/ESPARGOS/esp-sdr), proyek yang kode penerimanya dipakai ChipCell. Targetnya mengambil IQ mentah dan mengenal radionya tanpa menjalankan sel LTE.
3. **Baru sel LTE-nya.** Hanya kalau shield, alat ukur, sinyal referensi, dan urusan izinnya sudah beres.

Kalau berhenti di tahap dua pun aku sudah puas. Punya akses IQ mentah di board US$20 saja sudah membuka banyak ide lain.

Hasilnya, jalan atau gagal, akan kutulis di sini.
