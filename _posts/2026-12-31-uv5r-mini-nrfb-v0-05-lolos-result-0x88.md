---
layout: post
title: "UV-5R Mini NRFB V0.05: Lolos dari RESULT 0x88 Saat Pasang Firmware Open"
date: 2026-12-31 10:43:53 +0700
---

Baofeng UV-5R Mini dengan suffix **NRFB** dan firmware pabrik **V0.05** adalah varian yang paling sering muncul di laporan gagal flash firmware custom. Gejalanya hampir selalu sama: semua blok terkirim, lalu loader menjawab `RESULT 0x88` dan layar radio hitam.

Unit saya persis varian itu: `5RMINI NRFB`, Firmware V0.05, Hardware V1.7. Hasil akhirnya dulu: **lolos**. [Open-UV5R-Mini](https://github.com/MegaTheLEGEND/Open-UV5R-Mini) terpasang dengan `RESULT 0x00`, 960 blok data terkirim tanpa satu pun diulang, dan SYSTEM INFO menunjukkan kalibrasi serta flash eksternal terbaca. Tulisan ini tentang urutan langkah yang membuatnya lolos, termasuk bagian yang sebenarnya untung.

## Apa Itu 0x88

Saat update lewat kabel, radio meminta image dalam blok 512 byte. Setelah 960 blok, loader memverifikasi hasilnya. `0x88` artinya verifikasi itu gagal. Radio lalu selalu masuk loader setiap dinyalakan, dengan layar gelap.

Ada dua penyebab yang sudah teridentifikasi komunitas:

1. **Timing di 9600 baud.** Satu jawaban 527 byte butuh sekitar 0,55 detik, sementara loader bertanya ulang setelah sekitar 0,58 detik. Kalau permintaannya tumpang tindih, flasher bisa mengirim ulang blok lama dan loader menyimpannya di alamat berikutnya. Flasher Python versi terbaru hanya menjawab permintaan paling akhir ([issue #118](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/118)).
2. **Data pabrik yang ikut diverifikasi.** Di sebagian radio V0.05, loader juga memeriksa data tone dan konfigurasi yang tersimpan di luar area update. Kalau CRC-nya tidak cocok, update yang benar pun ditolak. Di radio seperti itu, kembali ke stock juga bisa gagal dengan 0x88 ([#51](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/51), [#349](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/349)).

Penyebab pertama bisa dihindari dengan alat yang tepat. Penyebab kedua tidak bisa diperbaiki dari PC, hanya bisa diketahui lebih dulu.

## Langkah demi Langkah

### 1. Pastikan variannya, jangan menebak

Firmware dan Hardware ada di `MENU → Radio Info`. Suffix muncul sekitar satu detik saat radio dinyalakan sambil menahan tombol `8`.

Ini penting karena **radio V0.05 tidak menolak file V0.04**. Kalau dikirimi file yang salah, radio menghapus firmwarenya sendiri lalu tidak bisa boot. Dari kabel, V0.04 dan V0.05 tidak bisa dibedakan. Hanya layar Radio Info yang tahu.

### 2. Backup read-only, dua kali

Sebelum ada yang ditulis, channel, setting, dan area kalibrasi di `0xF000` dibaca lewat kabel K1, memakai skrip yang hanya bisa mengirim perintah baca. Hasil dua kali baca identik byte per byte.

Ada satu kejutan kecil: setelah satu handshake, radio stock menahan sesinya beberapa puluh detik. Skrip yang membuka sesi baru untuk tiap bagian gagal di bagian kedua. Solusinya, semua bagian dibaca dalam satu sesi.

### 3. File stock dengan hash yang benar

Baofeng tidak mempublikasikan firmware Mini. File stock V0.05 NRFB yang dipakai komunitas berasal dari salinan tidak resmi, dan hash-nya harus `054bddcc…2222772`. Semua alat menolak file lain, dan file ini juga satu-satunya jalan pulang lewat kabel.

### 4. MM9PDY dulu, sebagai uji loader

Ini langkah yang menurut saya paling berguna. [MM9PDY](https://github.com/pskillen/mm9pdy-firmware) adalah firmware pabrik V0.05 yang diberi fitur tambahan, dan dipasang lewat [Codeplug Studio](https://codeplug.mm9pdy.net) (minimal 2.24.0, karena versi lama salah mengenali V0.05 sebagai V0.04).

Yang menarik: image Open-UV5R-Mini untuk NRFB V0.05 memakai **loader yang sama**, yaitu loader MM9PDY 1.1.2. Kalau radio ini punya masalah penyebab kedua, MM9PDY pun mestinya gagal dengan 0x88, seperti di #349.

Hasilnya `Result: OK` dalam 2 menit 46 detik. Setelah itu radio dibaca ulang: kalibrasi dan memori channel identik dengan backup, dan yang berubah hanya catatan state. Ini belum bukti mutlak, tapi indikasi kuat bahwa data pabrik di radio ini cocok dengan yang diharapkan loader.

Bonusnya, MM9PDY tetap firmware pabrik, jadi seandainya gagal, jalan pulangnya paling pendek.

### 5. Flasher Python di 9600, bukan web flasher

Di NRFB V0.05, web flasher sering gagal saat *hand-over* ke loader, sedangkan CLI Python berhasil di dua radio pada 9600 baud ([#118](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/118)). Bawaan `--loader-baud` adalah 19200, jadi 9600 harus ditulis eksplisit.

### 6. Build sendiri, cek, latihan di emulator

Image dibangun lokal dari commit terbaru (`c3fd912`) dengan `make ufw-nrfb05`, memakai toolchain pi32v2-llvm. Hasilnya diperiksa dengan `ufwcheck.py`: header, CRC, loader, dan area tulis, semuanya OK.

Flasher punya radio emulasi (`--port emu`). Latihan dilakukan dua kali: normal, lalu dengan daya "diputus" di tengah penulisan dan dilanjutkan. Keduanya selesai dengan isi flash emulasi sama persis dengan image. Emulator tidak menguji loader radio sungguhan, tapi setidaknya alur dan perintahnya sudah benar sebelum radio disentuh.

### 7. Gerbang "I CAN OPEN THE CASE"

Saat dijalankan ke radio sungguhan, flasher berhenti dan meminta frasa `I CAN OPEN THE CASE`. Alasannya: begitu firmware Open terpasang, semua flash berikutnya lewat kabel, termasuk kembali ke stock, memakai update mode buatan Open sendiri. Kalau update mode itu gagal, jalan pulang satu-satunya adalah membuka casing, menyolder pad USB, dan memakai ESP32 untuk masuk ke mode download ROM.

Dump penuh flash radio ini belum saya punya, jadi itu risiko yang diambil dengan sadar. Pertimbangannya: di issue sudah ada laporan update mode Open berhasil dipakai lagi lewat kabel di NRFB V0.05 ([#53](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/53)), dan ada juga yang berhasil kembali ke stock walau flash eksternalnya tidak terbaca ([#158](https://github.com/MegaTheLEGEND/Open-UV5R-Mini/issues/158)). Frasanya saya ketik sendiri di terminal, setelah radio masuk update mode.

## Hasilnya

| Tahap | Hasil |
| --- | --- |
| Hand-over ke loader | Berhasil di percobaan pertama |
| Pengambilan loader | Normal; radio sempat mengulang beberapa permintaan header kecil, wajar di tahap ini |
| Penulisan | 960 blok × 512 byte, **tidak ada blok yang diulang**, sekitar 0,58 detik per blok |
| Durasi | 9 menit 52 detik di 9600 baud |
| Hasil loader | **`RESULT 0x00`** |
| SYSTEM INFO | CALIB OK, FLASH OK, baterai terbaca, 21 channel utuh |

![Layar SYSTEM INFO Open-UV5R-Mini di Baofeng UV-5R Mini: CALIB OK, FLASH OK, 21 channel terpakai, TX LOCK HAM ITU, versi dan build C3FD912, start normal](/assets/images/posts/system-info-open-uv5r-mini.jpeg)

`FLASH OK` juga kabar baik. Beberapa unit NRFB V0.05 baru berisi chip flash eksternal ID `684015` yang belum dikenali Open-UV5R-Mini. Di unit seperti itu kalibrasi tidak terbaca, TX ditolak, dan app tidak bisa dipasang. Unit ini tidak termasuk.

## Letak Kesalahan Saya

1. **Tidak membaca kode flasher sampai tuntas sebelum menjalankannya.** Gerbang konfirmasi tadi tidak muncul di mode emulator. Percobaan pertama ke radio dijalankan di latar belakang tanpa input, sehingga langsung berhenti di prompt. Untungnya flasher berhenti sebelum mengirim apa pun ke radio. Seharusnya kode bagian itu dibaca dulu, bukan hanya `--help`.
2. **Mengandalkan skrip backup tanpa mencobanya dulu di radio.** Asumsi "satu mode, satu sesi" ternyata salah. Tidak ada yang rusak karena skripnya hanya bisa membaca, tapi tetap satu putaran terbuang.
3. **TX LOCK terlewat.** Setelah flash, TX LOCK bawaannya `HAM US`, yang membuka UHF 420–450 MHz. Ini baru ketahuan dari SYSTEM INFO. Sekarang diganti ke **ITU** (144–146 dan 430–440 MHz). Akibatnya, TX di 146–148 MHz belum bisa. Region khusus Indonesia perlu ditambahkan sendiri di firmware.

## Yang Belum

- Dump penuh flash internal dan eksternal lewat jalur rescue (ESP32 + solder).
- Uji TX/RX sungguhan di lapangan.
- APRS. App-nya sudah bisa menerima posisi dari modul GPS lewat BLE, dan itu proyek berikutnya.

## Pelajaran

- **Untuk NRFB V0.05, 0x88 adalah masalah utama, bukan kemungkinan kecil.** Siapkan langkah pemulihannya sebelum mulai, dan simpan log tiap sesi flash.
- **Uji loader dengan firmware yang paling mirip stock dulu.** Kalau MM9PDY lolos tanpa 0x88, data pabrik radio kemungkinan besar cocok.
- **Pakai CLI Python, tulis `--loader-baud 9600` eksplisit**, dan pakai versi repo terbaru.
- **Latih alurnya di emulator**, termasuk skenario daya putus.
- **Baca peringatan flasher sebagai pertanyaan, bukan formalitas.** "I CAN OPEN THE CASE" menanyakan apakah kita benar-benar punya jalan pulang.
- **Cek SYSTEM INFO sebelum menekan PTT**: CALIB, FLASH, dan TX LOCK.

---

**In English:** A Baofeng UV-5R Mini NRFB V0.05 (HW V1.7), the variant behind most `RESULT 0x88` reports, was flashed with Open-UV5R-Mini (build `nrfb05`, commit `c3fd912`) and came out clean: `RESULT 0x00`, all 960 data blocks served once with no repeats, 9 min 52 s at 9600 baud, CALIB OK and FLASH OK. What helped: a read-only cable backup first, a verified stock V0.05 file, installing MM9PDY 1.1.2 first as a test of the very same loader (it passed, a strong hint that the radio's factory resources are fine), the Python CLI flasher at an explicit 9600 baud instead of the web flasher, a local build checked with `ufwcheck.py`, and an emulator rehearsal including a power cut. The flasher's "I CAN OPEN THE CASE" gate was accepted knowingly without a full flash dump yet. 73 de YD0ABC
