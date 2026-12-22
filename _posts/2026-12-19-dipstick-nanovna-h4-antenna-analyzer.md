---
layout: post
title: "DipStick: NanoVNA-H4 Jadi Antenna Analyzer yang Enak Dipakai"
date: 2026-12-19 20:30:00 +0700
---

*Diperbarui 22 Desember 2026: langkah pemasangan mengikuti DT-2.01, plus kabar DipStick 2.0 untuk F V2.*

NanoVNA-H4 itu alat ukur hebat dengan masalah klasik: menunya. Mau tahu SWR antena saja harus lewat stimulus, trace, format, dan marker dulu. [DipStick](https://github.com/HamRadioDude/NanoVNA-DipStick) buatan HamRadioDude membalik urutannya: pegang alat dengan port di atas, pilih band, baca satu angka besar.

Unitku Zeenko NanoVNA-H4 dengan label hardware **4.4_ZK**, dan sekarang sudah jalan pakai DipStick. Ini catatan hal-hal yang menurutku penting sebelum ikut memasangnya.

## Galau Dulu: H4 atau F V2?

Sebelum beli, aku sempat galau: ambil H4, atau sekalian NanoVNA-F V2 yang lebih mahal? Di atas kertas F V2 memang menggoda.

| | NanoVNA-H4 | NanoVNA-F V2 |
| --- | --- | --- |
| Rentang frekuensi | 10 kHz – 1,5 GHz | 50 kHz – 3 GHz |
| Layar | 4 inci, 480×320 | 4,3 inci, 800×480 |
| Bodi | Plastik | Logam |
| Firmware bawaan | Open source | Tertutup |

Yang akhirnya memenangkan H4 ada dua. Pertama, antena yang kuurus ada di HF, VHF, dan UHF, jadi 1,5 GHz sudah cukup. Kedua, firmware-nya terbuka sejak awal, dan DipStick memang lahir di H4. Waktu aku menimbang-nimbang, versi untuk F V2 masih eksperimental: layar PORT 2 dan koneksi USB ke PC belum ada.

Lucunya, keadaan berubah cepat. Sekarang F V2 sudah punya DipStick 2.0, lengkap dengan PORT 2 dan USB, walaupun unit yang mengujinya masih sedikit. Jadi kalau memang butuh di atas 1,5 GHz, misalnya untuk 2,4 GHz, F V2 sekarang pilihan yang masuk akal. Cek dulu board-nya Rev.C atau Rev.D, karena file-nya beda.

Dan rupanya bukan cuma aku yang melirik H4. Begitu firmware ini rilis, stok H4 di lapak langgananku di Shopee dan Tokopedia habis semua. Firmware gratis bikin hardware lama jadi rebutan. Kalau nanti stoknya muncul lagi, jangan buru-buru: pastikan yang dibeli benar **H4 layar 4 inci**, bukan H 2,8 inci atau H4 PLUS yang belum didukung.

## Yang Berubah Layarnya, Bukan Alat Ukurnya

DipStick dibangun di atas [NanoVNA-D](https://github.com/DiSlord/NanoVNA-D) karya DiSlord, dan sama-sama GPL. Source keduanya sempat dibandingkan file per file: pengolahan sinyal, matematika VNA, dan driver codec-nya identik, sedangkan driver clock-nya hanya beda tiga baris. Yang dirombak adalah seluruh tampilannya.

Jadi jangan berharap H4 mendadak lebih akurat. RigExpert juga menyimpulkan hal yang sama dalam ulasannya, dan pembuat DipStick mengakuinya terang-terangan di README. Aku suka kejujuran seperti itu.

## Yang Paling Berguna

- **Antenna Check:** SWR besar di frekuensi target, impedansi, bandwidth 2:1, plus petunjuk antena perlu dipanjangkan atau dipendekkan.
- **Kalibrasi terpandu:** panah menunjuk ke port, lalu OPEN, SHORT, LOAD. Salah pasang, dia memberi tahu.
- **Tune Mode:** satu frekuensi, terbaca langsung. Pas untuk menyetel tuner atau whip.
- **Cable Check dan Coax Test:** panjang coax, loss per band, sampai impedansi kabel tak bermerek.
- **Layar PORT 2** (sejak DT-2.0): Loss/Gain, Filter Check, dan Choke Check.

Choke Check menarik buat yang suka melilit balun sendiri: dia menunjukkan berapa dB common-mode choke menahan di tiap band HF.

## Cek Label Belakang Dulu

Ini langkah yang paling gampang terlewat. H4 diproduksi dengan chip clock yang berbeda-beda, dan kalau setelannya tidak cocok, frekuensi yang keluar bisa salah. Lihat label di belakang alat:

| Label | Settings → Generator chip |
| --- | --- |
| 4.3_MS, 4.4_MS | MS5351 |
| 4.4_ZK | SWC5351 |

Periksa lagi **setiap habis update**, karena setelan ini bisa kembali ke awal.

## Cara Pasang

Langkah di bawah mengacu ke versi **DT-2.01**.

**Windows:** unduh Windows kit dari [halaman rilis](https://github.com/HamRadioDude/NanoVNA-DipStick/releases/tag/DT-2.01), ekstrak, lalu jalankan `install.bat`. Backup dibuat otomatis sebelum pemasangan.

**Linux atau Mac:** masuk mode DFU dengan menahan tombol jog sambil menyalakan alat. Layarnya memang tetap gelap. Lalu:

```bash
# pastikan alat terbaca
dfu-util -l

# backup dulu: firmware, setelan, dan kalibrasi
dfu-util -d 0483:df11 -a 0 -s 0x08000000:262144 -U h4-backup.bin

# pasang DipStick
dfu-util -a 0 -D NanoVNA-H4_DipStick-DT-2.01.dfu
```

Setelah selesai, matikan dan nyalakan lagi.

Tiga jebakan yang perlu diingat:

1. **Sejak DT-2.0 file untuk H4 adalah `.dfu` atau `.hex`, bukan `.bin`.** Banyak tutorial lama masih memakai `.bin`. Firmware-nya sekarang dua bagian yang mengapit kalibrasi pabrik, jadi `.bin` utuh justru akan menghapusnya.
2. **Jangan centang "Full chip erase"** kalau memakai STM32CubeProgrammer. Kalibrasi ikut hilang.
3. **Simpanan di slot 1 dan 2 firmware bawaan hilang** saat pemasangan pertama. Kalibrasi pabrik di slot 0 diimpor kalau firmware bawaannya cukup baru (1.2.50 bisa, 1.1.01 tidak). Ini satu alasan lagi untuk backup.

Kalau gagal, tenang. Mode DFU tertanam di chip dan tidak bisa terhapus, jadi backup tadi bisa dipasang lagi.

## Tetap Kalibrasi Sendiri

Begitu menyala, alat bisa langsung dipakai dengan kalibrasi berstatus **IMPORTED** atau **STARTER**. Keduanya kasar. Untuk angka yang bisa dipercaya, jalankan **Calibrate → HF all bands** dengan kit sendiri, tepat di titik antena akan disambung. Semenit selesai. Lalu simpan lewat **Settings → Back up to SD**.

Satu aturan yang berlaku untuk VNA mana pun: jangan pernah menyambungkannya ke radio yang sedang memancar.

## Kapan Tetap Pakai Firmware Bawaan?

DipStick menyapu sampai 201 titik, sementara NanoVNA-D sampai 401. Layar grafik klasiknya juga tidak ada lagi. Untuk pekerjaan lab yang butuh banyak trace, NanoVNA-D masih lebih cocok. Untuk naik ke atap dan menyetel antena, aku pilih DipStick.

Belum punya alatnya atau masih ragu? Coba dulu [demo interaktifnya di browser](https://nanovna-dipstick.com/demo/).

---

**In English:** DipStick turns the NanoVNA-H4 into an easy handheld antenna analyzer. It changes the interface, not the measurement engine. Before you flash: make a backup, use the `.dfu` file (not `.bin`) from DT-2.0 on, and match *Settings → Generator chip* to the label on the back. My 4.4_ZK unit needs SWC5351. Then run your own calibration. 73 de YD0ABC
