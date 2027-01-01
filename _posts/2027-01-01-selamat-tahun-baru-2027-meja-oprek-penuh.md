---
layout: post
title: "Selamat Tahun Baru 2027: Meja Oprek Penuh, Semoga Waktunya Juga"
date: 2027-01-01 20:42:50 +0700
image: /assets/images/posts/happy-new-year.jpg
---

Selamat Tahun Baru 2027!

Akhir 2026 ternyata jadi bulan oprek paling padat sejak blog ini hidup lagi. Bukan karena rencana, tapi karena beberapa gadget murah mendadak jadi *asyik* untuk dibongkar. Firmware open source bermunculan hampir bersamaan, komunitasnya ramai, dan meja kerja pelan-pelan berubah jadi lapak HT, alat ukur, dan kabel programming.

Sebelum menulis resolusi, rasanya pas untuk absen dulu satu per satu: siapa saja penghuni meja oprek ini, dan apa yang menunggu mereka di 2027.

## Baofeng UV-5R Mini: Lolos dari 0x88

HT mungil ini penutup tahun yang manis. Varian NRFB V0.05 terkenal sering gagal flash dengan `RESULT 0x88`, tapi unit saya akhirnya lolos dan sekarang menjalankan [Open-UV5R-Mini](https://github.com/MegaTheLEGEND/Open-UV5R-Mini). Ceritanya lengkap di [tulisan 31 Desember](https://sind.hu/2026/12/31/uv5r-mini-nrfb-v0-05-lolos-result-0x88.html).

**Di 2027:** APRS dengan posisi GPS lewat Bluetooth, tanpa harus mengubah firmware. Lalu menambahkan region TX Indonesia (144–148 MHz) yang belum ada di pilihan bawaan.

## Baofeng DM-32UV: Cek Stiker Dulu

Radio DMR yang tiba-tiba punya selusin firmware custom dalam dua bulan. Pelajaran pertamanya sederhana tapi penting: [cek stiker sebelum memasang RadioFoundry](https://sind.hu/2026/12/24/baofeng-dm-32uv-cek-stiker-sebelum-radiofoundry.html), karena ada dua versi hardware dengan chip RF berbeda.

**Di 2027:** mencoba dunia digital di luar DMR, dari P25 sampai NXDN, yang dibuka firmware-firmware komunitas.

## Radtel RT-950 Pro: Penjelajah Spektrum

Kalau DM-32UV soal protokol, RT-950 Pro soal spektrum: APRS analog, terima HF dengan SSB, dan cross-band repeat. Perbandingan keduanya sudah saya tulis di [DM-32UV atau RT-950 Pro?](https://sind.hu/2026/12/27/baofeng-dm-32uv-vs-radtel-rt-950-pro.html) Jawaban favorit tetap sama: keduanya.

**Di 2027:** mencicipi Ferrite, firmware berbasis Rust yang rilisnya nyaris tiap pekan, dan melihat sejauh mana paket APRS dari HT ini sampai.

## Quansheng UV-K10 Pro: Lolos Bea Cukai, Tersangkut di GPS

Yang satu ini sempat bikin deg-degan sebelum sampai. Dipesan langsung dari toko Quansheng di Alibaba dengan syarat DAP, jadi bea masuk urusan pembeli. Bea sudah dibayar lewat PayPal, tapi status di UPS tidak langsung ikut berubah, dan beberapa hari paketnya seperti menggantung. Akhirnya tiba juga 1 Desember. Pelajarannya singkat: DAP artinya siapkan anggaran bea masuk, dan simpan bukti bayarnya.

Pekerjaan rumah yang sebenarnya justru muncul setelah kardusnya dibuka: **GPS-nya susah lock.** Posisi muncul lalu hilang lagi, sejak radio pertama kali dinyalakan.

Tersangka utamanya kabel, seperti yang sempat saya [tulis di Bluesky](https://bsky.app/profile/sind.hu/post/3n5kdkkma4j2s). LZ1WOW menemukan kabel antena GPS di K10 Pro terjepit komponen di dekat port USB-C. Setelah kabelnya digeser, HDOP turun dari 9,4 ke 1,0 ([uvk10-gps-fix](https://github.com/dobrishinov/uvk10-gps-fix)). Gejalanya persis dengan unit saya.

Tapi ini masih dugaan. Unit saya belum dibongkar, jadi penyebabnya bisa saja lain.

**Di 2027:** buka casing, cek jalur kabel GPS, lalu bandingkan HDOP sebelum dan sesudah. Setelah GPS beres, baru pasang F4HWN v8.0.0 yang sudah punya build resmi untuk UV-K10 Pro, lengkap dengan APRS di latar belakang dan peta GPS offline. Tanpa GPS yang lock, dua fitur itu belum banyak gunanya.

## NanoVNA-H4: Ludes Gara-Gara DipStick

Ini contoh nyata firmware gratis menghidupkan hardware lama. Begitu [DipStick](https://sind.hu/2026/12/19/dipstick-nanovna-h4-antenna-analyzer.html) rilis, NanoVNA-H4 berubah jadi antenna analyzer yang enak dipakai: pilih band, baca satu angka SWR besar. Efek sampingnya, stok H4 di lapak langganan saya habis semua menjelang akhir tahun. Dan versinya terus bergerak, sampai perlu tulisan sendiri soal [DipStick 1.17 vs 2.x](https://sind.hu/2026/12/26/dipstick-1-17-vs-2-x-perlu-update.html).

**Di 2027:** naik ke atap dan menyetel ulang antena-antena yang selama ini cuma "kira-kira pas", terutama untuk HT-HT di atas.

## Zoyi ZT-703S: Osiloskop Saku dengan OpenOSC

Osiloskop saku yang berubah total dengan [OpenOSC](https://sind.hu/2026/12/22/openosc-zoyi-zt-703s-from-zero-to-hero.html). Perjalanannya tidak mulus: ada [drive rusak dan satu bug](https://sind.hu/2026/12/26/flash-openosc-zt-703s-drive-rusak-satu-bug.html), lalu pertanyaan apakah chipnya [STM32 atau GD32](https://sind.hu/2026/12/28/zt-703s-stm32-atau-gd32-plugin-openosc.html). Justru itu yang bikin seru.

**Di 2027:** menjadikannya alat ukur harian di meja oprek, termasuk mengintip sinyal audio dan data dari HT-HT di atas.

## Benang Merahnya

Semua gadget di atas murah, dan semuanya jadi menarik karena komunitas membuka firmwarenya. Hardware boleh sama dengan tahun lalu, tapi begitu kodenya terbuka, umurnya seolah diperpanjang dan fungsinya bertambah. Tahun 2027 sepertinya akan makin seru: proyek-proyek yang lahir akhir 2026 itu baru berumur beberapa bulan dan masih bergerak cepat.

Tapi ada sisi lainnya: **kalau tertarik, segera sikat unitnya sebelum mod-nya keburu populer.** Polanya berulang terus. Begitu sebuah firmware ramai dibicarakan, unit yang jadi acuan developer cepat ludes, seperti NanoVNA-H4 setelah DipStick. Atau pabrik diam-diam mengganti isinya dengan revisi baru:

- DM-32UV sekarang punya dua versi hardware dengan chip RF berbeda.
- ZT-703S bisa datang dengan CPU STM32 atau GD32.
- Sebagian UV-5R Mini NRFB V0.05 keluaran baru memakai chip flash yang belum dikenali Open-UV5R-Mini.

Entah karena *cost-down* atau sekadar stok komponen yang berganti, hasilnya sama: unit yang telat dibeli sering butuh usaha ekstra untuk dimod, atau malah belum bisa sama sekali. Jadi kalau melihat firmware baru yang menjanjikan, cek dulu revisi hardware yang dipakai developernya, lalu cari unit yang sama selagi masih ada.

Satu pengingat yang sama untuk semuanya: backup dulu sebelum flash, dan uji pancar pertama ke dummy load.

## Doa di Tahun yang Baru

Semoga di tahun 2027 kita semua diberi **kesehatan**, **rezeki yang cukup**, dan **waktu untuk ngoprek dan ngeblog**. Tiga-tiganya perlu: tanpa sehat tidak bisa begadang di meja solder, tanpa rezeki tidak bisa menebus bea cukai, dan tanpa waktu semua gadget ini cuma jadi pajangan.

Selamat Tahun Baru 2027. Sampai jumpa di tulisan oprek berikutnya.

---

**In English:** Happy New Year 2027! Late 2026 turned into a busy tinkering season thanks to open firmware arriving for cheap gadgets: the Baofeng UV-5R Mini (now running Open-UV5R-Mini), the Baofeng DM-32UV, the Radtel RT-950 Pro, a Quansheng UV-K10 Pro whose GPS keeps losing its fix (the suspect is a GPS antenna cable pinched near the USB-C port, as LZ1WOW found; not yet opened here), the NanoVNA-H4 that sold out locally after DipStick was released, and the Zoyi ZT-703S pocket oscilloscope with OpenOSC. The common lesson: if a mod catches your eye, grab the reference hardware early. Popular units sell out fast, and later batches often switch chips (cost-down or not), which can make modding harder or impossible for a while. Wishing everyone good health, enough fortune, and time to tinker and blog in 2027. 73 de YD0ABC
