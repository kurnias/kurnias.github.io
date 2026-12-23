---
layout: post
title: "Beli Domain di Cloudflare, Ternyata Nameserver-nya Dikunci"
date: 2026-12-23 14:23:50 +0700
---

Satu domain baru masuk koleksi: **cjdw.net**. Dibaca "ce-je de-we", plesetan dari bahasa Jawa *seje dhewe*, alias beda sendiri. Mau dipakai untuk apa, belum tahu.

Kali ini belinya di Cloudflare Registrar. Pendaftarannya lancar, tapi begitu nameserver-nya mau diarahkan ke vanity nameserver `ns1` sampai `ns4.jejar.ing`, ternyata tidak bisa.

## Aturannya Memang Begitu

Ini bukan bug, dan bukan setting yang terlewat. Di [FAQ Cloudflare Registrar](https://developers.cloudflare.com/registrar/faq/) tertulis bahwa semua domain yang terdaftar di sana harus memakai nameserver Cloudflare.

Paket Business dan Enterprise memang punya fitur custom nameserver, tapi yang berubah cuma namanya. Server di belakangnya tetap Cloudflare, jadi tidak menolong kalau DNS-nya dikelola di tempat lain, misalnya ClouDNS.

Sayangnya, aturan ini baru ketahuan setelah domainnya terbeli.

## Bedanya dengan Dynadot

Di Dynadot, domain bebas diarahkan ke vanity nameserver sendiri. Registrar mengurus pendaftaran, DNS terserah pemiliknya.

| | Cloudflare Registrar | Dynadot |
|---|---|---|
| Nameserver pihak ketiga | Tidak bisa | Bebas |
| Vanity nameserver sendiri | Tidak bisa, kecuali versi bermerek dari Cloudflare (Business/Enterprise) | Bisa |

Di luar itu keduanya mirip. Privasi WHOIS sama-sama gratis, dan harga perpanjangan .net-nya terpaut kurang dari satu dolar per tahun. Jadi pembeda utamanya memang kebebasan nameserver. Kalau DNS-nya memang mau di Cloudflare, aturan ini tidak akan terasa.

## Jalan Keluarnya

1. **Terima saja.** Untuk domain yang belum punya layanan apa pun, DNS Cloudflare sudah cukup.
2. **Delegasikan subdomain.** Domain utama tetap di Cloudflare, tapi subdomain bisa diserahkan ke DNS lain lewat record NS:

   ```
   lab.cjdw.net.  NS  ns1.jejar.ing.
   lab.cjdw.net.  NS  ns2.jejar.ing.
   lab.cjdw.net.  NS  ns3.jejar.ing.
   lab.cjdw.net.  NS  ns4.jejar.ing.
   ```

   Setelah itu, buat zona `lab.cjdw.net` di penyedia DNS tujuan.
3. **Pindah registrar.** Domain baru harus menunggu 60 hari dulu. Kalau DNSSEC aktif, matikan sebelum pindah supaya domainnya tidak gagal di-resolve.

## Pelajaran

- **Cek kebijakan nameserver sebelum beli domain**, bukan cuma harga dan perpanjangannya.
- **Registrar dan DNS itu dua layanan berbeda.** Di Cloudflare Registrar keduanya satu paket. [Tulisan soal outage kemarin](/2026/12/21/outage-biznet-gio-dan-disaster-recovery.html) menyarankan registrar di vendor terpisah supaya leluasa mengarahkan DNS. Kasus ini contoh kebalikannya: kalau DNS Cloudflare bermasalah, nameserver-nya tidak bisa langsung dialihkan ke tempat lain.
- **Domain yang penting sebaiknya di registrar yang membebaskan nameserver.** Untuk domain iseng, Cloudflare tetap pilihan yang enak.

Jadi cjdw.net untuk sementara tinggal di Cloudflare, terpisah dari domain-domain lain di jejar.ing. Sesuai namanya: seje dhewe.
