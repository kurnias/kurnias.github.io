---
layout: post
title: "Baofeng DM-32UV: Cek Stiker Dulu Sebelum Pasang RadioFoundry"
date: 2026-12-24 13:51:21 +0700
---

Ada satu *rule of thumb* dalam ngoprek firmware gadget apa pun: **newer is not always better**. Selalu usahakan dapat versi yang tua. Seiring pembaruan, kadang hardware-nya berubah dan celah di firmware bawaannya ditutup, sehingga gadget itu kehilangan *hackability*-nya.

Baofeng DM-32UV contoh yang pas. Yang dijual sekarang ada dua macam di dalamnya, walaupun namanya sama. Buat yang mau memasang firmware custom, bedanya besar: yang satu relatif aman, yang lain bisa berhasil di-flash tapi radionya jadi tuli.

Unit yang jadi bahan tulisan ini berstiker **A6/DM**, nomor serinya berawalan **25DM32**, dan firmware pabriknya **DM32.01.01.046**. Setelah dicocokkan dengan catatan komunitas, semuanya menunjuk ke hardware lama. Kali ini, yang lama justru yang enak.

Catatan: unit tersebut **belum** di-flash. Ini hasil riset sebelum memasang, bukan laporan setelahnya.

## Cara Membedakannya

| | Hardware lama | Hardware baru |
| --- | --- | --- |
| Stiker | A6/DM, 96/ZXY | DM-B, ZXY-G |
| Awalan nomor seri | 25 | Umumnya 26 |
| Chip RF | FD6818 | FD6818B |
| Firmware pabrik | DM32.01.01.xxx | DM32.NRFB.01.050 |
| Setup RF di RadioFoundry | A | B |

Patokan stikernya dari [arsip M7OCM](https://github.com/M7OCM/DM-32UV), sedangkan soal nomor seri dari laporan para pemakai. Ini bukan spesifikasi resmi Baofeng, jadi jangan bersandar pada satu tanda saja. Cocokkan stiker, nomor seri, dan versi firmware sekaligus.

## Kenapa Chip RF Jadi Masalah

[RadioFoundry](https://github.com/RadioFoundry/RadioFoundry) adalah firmware open source (MIT) untuk beberapa radio DMR, termasuk DM-32UV. Dukungannya mencakup DMR, P25, NXDN, dan FM.

FD6818B di unit baru butuh setelan register yang berbeda. Kalau diberi setelan lama, synthesizer-nya tidak mengunci. Akibatnya bukan cuma tidak bisa menerima: [dokumentasi hardware RadioFoundry](https://radiofoundry.org/docs/spec/hardware-dm32) mencatat radio yang disetel ke 146,520 MHz malah memancar di 220,100 MHz. Itu bukan bug kecil, itu memancar di tempat yang salah.

Laporan dari pemilik unit baru juga senada: [flash berhasil, menu jalan, RF mati](https://github.com/RadioFoundry/RadioFoundry/issues/366). Ada juga yang [tidak bisa menerima DMR dari repeater](https://github.com/RadioFoundry/RadioFoundry/issues/1394).

RadioFoundry sekarang sudah mengenali kedua varian saat start-up, dan perbaikan untuk setup B terus dikerjakan. Jadi unit baru bukan jalan buntu, hanya perlu lebih sabar dan lebih rajin membaca issue terbaru.

## Yang Perlu Disiapkan Sebelum Flash

1. **Dump SPI flash penuh, simpan di dua tempat.** Isinya termasuk kalibrasi khusus tiap unit, jadi dump milik orang lain bukan pengganti.
2. **Simpan firmware pabrik yang cocok.** Untuk hardware lama, dokumentasi RadioFoundry merujuk ke `DM32.01.01.049.bin`. Versi 050 dibuat untuk hardware baru, jadi jangan ditukar. Sebaliknya, versi 046 sampai 049 membuat penerima unit baru mati.
3. **Hafalkan mode update.** Tahan **PTT + SK1** sambil menyalakan radio sampai LED hijau menyala.
4. **Jangan sentuh bootloader Baofeng.** Itu jalan pulangnya.
5. **Catat commit yang dipasang.** Proyeknya bergerak cepat, jadi "versi terbaru" minggu ini bisa berbeda dengan minggu depan.

## Setelah Flash: Lihat Huruf Ini Dulu

Di baris diagnostik RadioFoundry ada keterangan `rf A`, `rf B`, atau `rf -`. Inilah konfirmasi yang sebenarnya, lebih kuat daripada stiker.

Unit berstiker A6/DM mestinya `rf A`. Kalau yang muncul `rf -`, artinya kedua setup gagal mengunci dan firmware menolak memancar. Kalau hasilnya tidak sesuai dugaan, jangan tekan PTT sebelum tahu sebabnya.

## Penutup

Kalau mau beli DM-32UV untuk dioprek, minta penjual memotret stiker dan nomor serinya dulu. Kalau sudah telanjur punya yang DM-B, pantau dulu issue-nya sebelum memasang.

Revisi hardware terbaru memang biasanya yang dikejar orang. Untuk firmware custom, sering kali yang lebih berharga adalah revisi yang sudah lama dibongkar komunitas.

---

**In English:** The Baofeng DM-32UV now ships in two hardware versions. A6/DM stickers point to the older FD6818 radio, the easier target for RadioFoundry. DM-B / ZXY-G stickers, usually with serials starting with 26, point to the newer FD6818B, where owners have reported RF and DMR receive problems. Before flashing, dump the full SPI flash and keep the matching stock firmware. Afterwards, check the `rf A` / `rf B` diagnostic before transmitting. The unit behind this post is an A6/DM and has not been flashed yet. 73 de YD0ABC
