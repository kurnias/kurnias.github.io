---
layout: post
title: "STM32 atau GD32? Mencari Tahu Isi ZT-703S Tanpa Membongkarnya"
date: 2026-12-28 19:56:58 +0700
---

Dua hari setelah ZT-703S ini [dipasangi OpenOSC v0.24.5](https://sind.hu/2026/12/26/flash-openosc-zt-703s-drive-rusak-satu-bug.html), v0.24.6 keluar. Isinya cukup banyak: trigger holdoff, dukungan current clamp, sensor suhu Pt100 sampai Pt2000, dan penanda harmonik di FFT. Yang paling bikin penasaran adalah **plugin**: program kecil buatan sendiri yang jalan langsung di alat.

Ada syaratnya. Plugin hanya untuk unit dengan CPU STM32, sedangkan ZT-703S yang beredar ada dua macam. Jadi sebelum bermain plugin, ada satu pertanyaan: unit ini yang mana?

Jawabannya dulu: **hampir pasti STM32, dan plugin-nya jalan**. Tapi layar About, yang kelihatannya paling meyakinkan, ternyata bukan bukti.

## Satu Model, Dua CPU

- **STM32H7B0**: chip asli dari pabrik. Marking-nya dihapus, jadi tidak bisa dikenali dengan mata.
- **GD32H737**: dokumentasi OpenOSC menyebutnya *modified GD32 ZT703S*, yaitu unit yang MCU-nya sudah diganti.

Unit GD32 punya build OpenOSC sendiri, dengan fitur lebih sedikit. Generatornya hanya PWM, tanpa gelombang arbitrer, dan tanpa plugin. Alasannya ada di script build: runtime plugin hanya dipasang `if not gd32:`, karena memori AXI SRAM di GD32 tidak cukup.

## Update Cukup Satu File

Paket v0.24.6 berisi Recovery (`.ZTK`) dan firmware (`.OSC`). SHA-256 Recovery-nya sama persis dengan v0.24.5 yang sudah terpasang, jadi cukup file `.OSC` yang diganti.

Urutannya:

1. Cocokkan hash file dengan catatan rilis.
2. Periksa isi file: model 703S, versi 0.24.6, CRC aplikasi `77928E36`.
3. Salin ke drive Recovery, cabut-pasang kabel, lalu bandingkan lagi salinannya. Dengan begitu yang dibaca benar-benar isi alat, bukan cache Windows.
4. Cocokkan versi dan CRC di layar alat sebelum menekan tombol konfirmasi.

Kali ini tidak ada drive rusak dan tidak ada bug.

Satu pengakuan: saran untuk menunggu 3–7 hari sebelum memasang pre-release dilanggar di sini. Setidaknya jalan mundurnya siap, karena file v0.24.5 masih ada di PC dan di drive alat.

## Kenapa Layar About Bukan Bukti

Setelah update, **Settings → Device → About** menampilkan **ZT703S / STM32H7B0**. Kelihatannya selesai.

![Layar About ZT-703S menampilkan OpenOSC 0.24.6, ZT703S / STM32H7B0, LVGL 9.6.0](/assets/images/posts/2026-12-28-zt703s-about-0-24-6.webp)

Ternyata di source OpenOSC, teks itu konstanta bernama `AboutText` yang ditulis saat firmware di-build. Firmware tidak membacanya dari chip. Yang tampil adalah label build, bukan hasil pemeriksaan hardware.

## Membuat Plugin Sendiri

Plugin OpenOSC adalah satu file `.OPL` berisi program WebAssembly kecil. Rilisnya tidak menyertakan plugin jadi, jadi harus di-build dengan SDK, memakai Node.js dan `clang` yang mendukung target wasm32.

Di Windows ada kejutan kecil: LLVM bawaan Visual Studio 2026 di PC ini cuma berisi `clang-format` dan `clang-tidy`, tanpa compiler. Akhirnya LLVM 22.1.8 dipasang lewat winget. Catatannya, `clang.exe` dan `wasm-ld.exe` dari paket itu tidak bertanda tangan Authenticode. Yang terverifikasi hanya hash installer-nya, yang dicocokkan winget.

Tiga contoh dari SDK diuji dulu di PC:

| Plugin | Fungsi | Hasil di PC |
| --- | --- | --- |
| HARMONICS | Generator: sinus + harmonik ke-3 | 1024 titik |
| MAP | Scope: peta level sinyal | 120 baris dari sinus 1 kHz |
| PRESSURE | DMM: 0,5–4,5 V jadi 0–10 bar | 2,5 V → 5,00 bar |

## Saatnya di Alat Sungguhan

Folder plugin dibuat dari **Settings → Plugins**, lalu file `.OPL` disalin lewat drive Recovery. Ketiganya terdeteksi, dan HARMONICS terbaca dengan id `openosc.harmonics`.

Saat **Enable** dipilih, alat meminta konfirmasi lengkap dengan nama, revisi, dan id plugin. Tombolnya harus ditekan di alat; perintah lewat USB atau Wi-Fi ditolak.

Hasilnya: status **One period of the fundamental**, tabel **1024 titik**, dan pratinjau gelombang di layar. Sama seperti simulasi di PC.

Dokumentasi plugin v0.24.6 menyebut langkah enable lewat tombol ini belum pernah dicoba di hardware. Sekarang sudah, setidaknya di satu ZT-703S.

## Jadi, Benar STM32?

Plugin yang jalan menunjukkan bahwa firmware-nya **build STM32**. Build itu memakai driver USB, clock, dan susunan RAM khusus STM32H7B0, yang berbeda dari build GD32. Karena Recovery, aplikasi, dan plugin semuanya jalan normal, kesimpulan yang paling masuk akal: chip-nya memang STM32H7B0.

Tapi itu tetap bukti tidak langsung. Dua jalan lain sempat dijajaki:

- **Plugin pembaca ID chip**: tidak mungkin. Plugin berjalan di sandbox dengan memori 64 KiB miliknya sendiri dan tidak bisa menyentuh register chip.
- **SCPI lewat USB**: tidak membantu, walaupun jawabannya menarik.

```text
OpenOSC,DS1052,<UID>,0.24.6
SYST:CAP?            -> MODEL=ZT703S, FW=0.24.6, CHAN=2, REC=524288, GEN=DAC,
                        DMM=25000, ...
SYST:CAL:FACT?       -> 1,36199,124,124,1,1
SYST:REC:INST?       -> 1,1
SYST:ERR?            -> 0,"No error"
```

`GEN=DAC` cocok dengan build STM32, tapi nilai itu juga ditentukan saat build. Kabar baiknya, kalibrasi pabrik masih terbaca, dan `SYST:REC:INST?` yang menjawab `1,1` berarti update berikutnya bisa lewat SCPI.

Bukti langsungnya ada di SWD: sambungkan ST-Link, lalu baca Device ID chip-nya. Itu untuk lain hari.

## Yang Belum Diuji

- Gelombang HARMONICS belum dikirim ke generator dan diukur di scope.
- MAP dan PRESSURE belum dicoba di alat.
- ID chip belum dibaca lewat SWD.

## Pelajaran

- **Teks di layar About bukan bukti hardware.** Bisa jadi itu cuma label dari build.
- **Cek hash sebelum memasang apa pun.** Kali ini hash juga menunjukkan ada satu langkah yang bisa dilewati.
- **Kalau mau tahu firmware punya fitur apa, baca script build-nya.** Satu baris `if not gd32:` menjelaskan kenapa plugin tidak ada di GD32.
- **Sandbox yang ketat itu bagus**, walaupun kadang menghalangi rasa penasaran.

Berikutnya: mengirim gelombang buatan sendiri ke generator, lalu melihat apakah scope-nya setuju.
