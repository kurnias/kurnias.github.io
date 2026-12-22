---
layout: post
title: "OpenOSC untuk Zoyi ZT-703S: From Zero to Hero"
date: 2026-12-22 20:10:56 +0700
---

Zoyi ZT-703S itu alat 3-in-1 yang murah: osiloskop dua kanal, multimeter, dan signal generator dalam satu genggaman. Yang bikin dia naik kelas justru bukan dari pabriknya, tapi dari [OpenOSC](https://github.com/bve/OpenOSC), firmware open source (GPL-3.0) yang mengganti total aplikasi bawaannya.

Tulisan ini peta jalannya, dari alat yang masih polos sampai bisa dikendalikan lewat script. Langkah dan angkanya kurangkum dari wiki resmi OpenOSC.

## Level 0: Pahami Dulu Risikonya

**Port USB-nya tidak terisolasi dari input ukur.** Begitu tersambung ke komputer, ground probe menyatu dengan ground USB. Mengukur rangkaian yang ground-nya beda potensial bisa merusak alat dan komputer, dan berbahaya buat orangnya. Jangan pernah mengukur tegangan PLN selagi kabel USB terpasang.

Soal flashing, risikonya lebih kecil dari yang kubayangkan. Bootloader dan kalibrasi pabrik tidak disentuh, jadi jalan pulang ke firmware asli tetap ada. Unduh dulu firmware resmi Zoyi untuk model yang sama sebagai cadangan. Tetap saja, OpenOSC masih aktif dikembangkan dan dipasang dengan risiko sendiri.

Satu lagi: pastikan labelnya memang **ZT703S**. Bentuk yang mirip belum tentu board-nya sama.

## Level 1: Pasang Firmware

Ambil dua file ZT703S dari **satu rilis yang sama** di halaman [rilis stabil](https://github.com/bve/OpenOSC/releases/latest): Recovery (`.ZTK`) dan firmware (`.OSC`).

**Pasang Recovery:**

1. Matikan alat, tahan **F1**, lalu nyalakan. Lepas saat muncul `USB: Disk Driver`.
2. Sambungkan ke komputer. Muncul drive bernama `FLASH`.
3. Salin file `.ZTK` ke folder `firmware`, tunggu sampai file itu hilang sendiri.
4. Alat restart ke OpenOSC Recovery. Kalau tidak, restart manual.

Kalau file-nya hilang tapi Recovery tidak muncul, ganti namanya jadi `ZOYI-703S-FW-V143.ZTK` dan salin ulang. Sebagian unit dengan Boot v1.0.15 memang minta nama seperti itu.

**Pasang firmware:**

1. Opsional tapi kusarankan: pilih **BACKUP FACTORY BOOT**, lalu simpan kedua file hasilnya di komputer.
2. Salin file `.OSC` ke `/openosc/UPDATE/`, lalu **eject drive dengan benar**.
3. Pilih **UPDATE FIRMWARE**, pilih file-nya, konfirmasi dengan **F3**.

Untuk masuk Recovery lagi nanti, tahan **F2** saat menyalakan alat.

## Level 2: Kenalan dan Kalibrasi

Tombol yang perlu dihafal cuma sedikit:

| Tombol | Tekan | Tahan |
| --- | --- | --- |
| MODE | Pindah scope / multimeter | Buka generator |
| MENU | Menu layar aktif | Settings |
| HOLD | Run / Stop | Simpan screenshot |
| AUTO | Auto Setup | Zoom & pan |

Sebelum percaya angkanya, nolkan dulu scope-nya. Biarkan alat hangat beberapa menit, hubungkan kedua input ke ground, lalu jalankan **Settings → Device → Scope calibration → Hardware zero (PWM)**. Prosesnya sekitar 15 detik.

## Level 3: Baca Protokol

Di sini dia mulai terasa lebih dari sekadar scope murah. Latihan pertama yang gampang: UART dari ESP32.

1. Ground probe ke GND, ujung probe CH1 ke pin TX.
2. Atur trigger supaya satu pesan utuh tertangkap.
3. Buka **Analyze → Decoder → Protocol**, pilih UART.
4. Pakai **Detect baud** kalau baud rate-nya belum diketahui.

Selain UART ada I²C, SPI, CAN, 1-Wire, Modbus RTU, sampai WS2812. Ingat batasnya: kanalnya cuma dua, jadi SPI hanya bisa clock dan satu jalur data.

## Level 4: Bode Plot Tanpa Komputer

Generator internal menyapu frekuensi, scope membandingkan masukan dan keluaran, lalu gain dan fase digambar di layar.

Coba dengan low-pass RC sederhana, 1 kΩ dan 100 nF:

1. Generator ke masukan filter **dan** CH1.
2. Keluaran filter ke CH2.
3. Aktifkan kedua kanal, lalu buka **Analyze → Bode (FRA)**.

Frekuensi cutoff-nya bisa dihitung dulu:

`fc = 1 / (2πRC) ≈ 1,59 kHz`

Di titik itu gain mestinya sekitar −3 dB dan fase −45°. Kalau hasil ukurnya dekat, berarti alat dan teori sama-sama benar. Di ZT703S, generator sinusnya mentok di 344 kHz, jadi ini untuk audio dan filter frekuensi rendah, bukan RF.

## Level 5: Hero, Kendalikan Lewat Script

OpenOSC bicara **SCPI**, bahasa standar alat ukur lab. Lewat USB dia muncul sebagai port serial biasa. Pindahkan alat ke layar multimeter, lalu:

```python
import serial

with serial.Serial("/dev/ttyACM0", 115200, timeout=10) as s:
    def tanya(cmd):
        s.write((cmd + "\n").encode())
        return s.readline().decode().strip()

    print(tanya("*IDN?"))
    s.write(b"CONF:VOLT:DC\n")
    print(tanya("READ?"), "V")
```

Dari sini tinggal imajinasi: log tegangan baterai semalaman, kirim ke n8n, atau uji komponen otomatis. Data USB hanya jalan di profil performa **200/100**, yang memang default.

Tidak mau menulis kode? [OpenOSC Panel](https://fyfar.github.io/openosc-panel/) mengendalikan alat langsung dari browser.

Bonus buat yang suka solder: ada mod **ESP32-C3 SuperMini** yang menambah Wi-Fi dan Bluetooth LE. Kalau alat jalan dari baterai dan semua kabel USB dicabut, masalah ground di Level 0 ikut hilang, karena tidak ada lagi sambungan listrik ke komputer. Batas tegangan inputnya tetap berlaku.

## Penutup

Ini alasan aku suka gizmo Cina yang murah dan bisa dioprek: hardware-nya sering lebih mampu daripada firmware bawaannya. Begitu firmware-nya terbuka, alat yang sama jadi punya decoder, Bode plot, dan SCPI, tanpa ganti barang.

Tidak perlu langsung ke Level 5. Pasang, nolkan, lalu tangkap satu UART dulu. Sisanya biasanya menyusul sendiri.
