---
layout: post
title: "Outage Biznet Gio 14 Desember: Kronologi, Apresiasi, dan Pentingnya DR"
date: 2026-12-21 08:00:00 +0700
---

Senin pagi, 14 Desember 2026, layanan Biznet Gio Cloud mengalami gangguan besar. Server pelanggan tidak bisa dijangkau, website dan portalnya ikut mati, sehingga konsol VM pun tidak bisa dibuka. Penyebabnya belakangan diumumkan: serangan ransomware.

Tulisan ini merangkum kronologinya, apresiasi untuk tim yang membereskannya, dan peran disaster recovery (DR) saat provider utama tumbang.

## Kronologi

Dirangkum dari email resmi Biznet Gio ke pelanggan, ditambah catatan dari sisi pengguna. Semua waktu dalam WIB.

**Senin, 14 Desember**

- **06.45**: aktivitas tidak normal terdeteksi di salah satu node Object Storage.
- **07.45**: GIO Enterprise Cloud ikut terganggu.
- **09.30**: trafik internasional diblokir sebagai mitigasi.
- **10.00**: serangan diketahui sudah mencapai dua cluster NEO Lite.
- **±10.14**: salah satu VPS NEO Lite di Jawa Barat berhenti merespons, dari SSH sampai HTTPS (catatan pengguna).
- **11.00**: pemulihan node dimulai satu per satu.
- **11.55**: email pengumuman *major outage* masuk.
- **20.58**: NEO DNS pulih.

**Selasa, 15 Desember**

- **02.21**: satu cluster NEO Lite terhubung lagi, pemulihan storage berlanjut.
- **Menjelang siang**: CEO Biznet Gio mengirim penjelasan resmi. Investigasi awal mengarah ke ransomware, dan ada kemungkinan sebagian data pelanggan terpengaruh.

**Hari-hari berikutnya**

- **16 Desember**: jatuh tempo tagihan ditunda, tanpa suspend otomatis.
- **17 Desember, 17.00**: NEO Lite dinyatakan pulih dan masuk tahap pemantauan.
- **18 Desember**: Virtual Compute West Java pulih, region Jakarta masih dikerjakan.
- **21 Desember**: sebagian besar layanan sudah normal, dan kompensasi dijanjikan setelah penanganan selesai.

Dari VPS tadi mati sampai NEO Lite dinyatakan pulih, jaraknya sekitar 3 hari 7 jam.

## Salut untuk Tim Biznet Gio

Ransomware ini juga mengenai server management dan backup internal Biznet Gio. Artinya tim teknis harus memulihkan layanan pelanggan sambil membereskan alat kerjanya sendiri. Dari kronologi di atas, pekerjaan itu berlanjut sampai lewat tengah malam.

Keterbukaannya juga patut dihargai. Kata "ransomware" dan risiko terhadap data disampaikan langsung ke pelanggan sehari setelah kejadian, dan itu bukan email yang mudah ditulis. Terima kasih untuk semua yang begadang.

## DR yang Menyelamatkan

VPS yang mati itu menjalankan sistem harian: pembayaran dan notifikasi siswa bimbel, absensi, otomasi, dan API. Kalau pilihannya cuma menunggu, semuanya ikut berhenti sampai provider selesai.

Untungnya prosedur DR sudah siap sebelum kejadian. Layanan bisa dipulihkan dengan mudah di VPS provider lain, tinggal mengikuti prosedurnya. DNS juga dikelola di provider terpisah, jadi tidak ikut mati bersama server.

## Pelajaran

- **Backup harus ada di luar provider.** Di insiden ini, infrastruktur backup internal provider ikut kena.
- **DNS jangan satu provider dengan server.** Percuma punya server pengganti kalau domainnya tidak bisa diarahkan ke sana. Pakai DNS dari vendor lain, kalau bisa yang managed juga.
- **Registrar domain pun sebisanya di vendor lain.** Dengan begitu kita leluasa mengarahkan DNS-nya.
- **Tulis prosedurnya selagi tenang.** Saat server mati, yang dibutuhkan adalah daftar langkah, bukan ide.
- **Anggap secret di server lama sudah bocor.** Setelah insiden keamanan, ganti SSH key, token API, dan password database, walaupun belum ada bukti datanya diambil.

Provider mana pun bisa kena giliran. Yang bisa diatur adalah kesiapan saat itu terjadi.
