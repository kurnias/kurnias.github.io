---
layout: post
title: "Baofeng DM-32UV atau Radtel RT-950 Pro? Tentukan Dulu Arah Ngopreknya"
date: 2026-12-27 09:46:36 +0700
---

Baofeng DM-32UV atau Radtel RT-950 Pro? Jawaban paling enak tentu saja: **punya keduanya**. Dua HT ini hampir tidak saling menggantikan.

Kalau harus memilih satu, patokannya begini: **DM-32UV untuk suara digital, RT-950 Pro untuk APRS analog dan menjelajah spektrum.** Harganya berdekatan, jadi yang menentukan adalah mau dipakai untuk apa.

## Perbedaan Dasarnya

| | Baofeng DM-32UV | Radtel RT-950 Pro |
| --- | --- | --- |
| Suara bawaan pabrik | FM dan DMR Tier I/II | FM saja |
| Pancar | 2 m, 70 cm | 2 m, 70 cm, 27 MHz FM, 49–53 MHz |
| Terima di bawah 30 MHz | Tidak ada | LW, MW, SW, termasuk SSB dan CW |
| APRS bawaan | Lewat DMR | Analog, plus digipeater dan pesan |
| Pantau kanal | Dua | Tiga, dengan PTT masing-masing |
| Cross-band repeat | Tidak tercantum | Ada |
| Memori | 4.000 kanal | 960–990, tergantung firmware |
| Baterai | 2.500 mAh, USB-C | 2.600 mAh, USB-C |
| Rating tahan air | Tidak ada | Tidak ada |
| Harga di toko resmi | US$89,99 | US$79 |

Spesifikasi dirangkum dari ulasan NodakMesh untuk [DM-32UV](https://nodakmesh.org/blog/baofeng-dm32uv-first-look) dan [RT-950 Pro](https://nodakmesh.org/blog/radtel-rt-950-pro-first-look). Harga bisa berubah, dan ongkos kirim belum termasuk.

## Soal 10 Watt: Abaikan Saja

Keduanya diiklankan 10 W. Hasil ukurnya:

| | VHF | UHF | Alat ukur |
| --- | --- | --- | --- |
| [DM-32UV](https://www.miklor.com/COM/Review_DM32.php) | 7,6 W | 7,1 W | Bird |
| [RT-950 Pro](https://www.k0tfu.org/handheld-ham-radio-buyers-guide/radtel/rt-950-pro) | 9,67 W | 8,96 W | Surecom SW-102 |

Selisihnya cuma sekitar 1 dB, dengan penguji dan alat yang berbeda pula. [Pengukuran lain](https://hiramfirmware.org/lab/) pada RT-950 Pro malah hanya mendapat sekitar 6 W di 2 m dan 5 W di 70 cm. Antena yang bagus dan posisi yang tinggi jauh lebih terasa daripada selisih ini.

## Kekuatan DM-32UV: Suara Digital

DMR sudah jalan sejak keluar dari kotak. Tinggal siapkan DMR ID, codeplug, lalu repeater atau hotspot yang terjangkau.

Dengan firmware custom, pilihannya melebar ke P25 dan NXDN. Beberapa juga membawa YSF, D-STAR, atau M17, bahkan bisa menjadikan HT ini hotspot MMDVM.

Titik lemahnya:

- **APRS bawaannya bukan APRS analog.** Paketnya lewat DMR, jadi iGate dan digipeater APRS biasa tidak akan mendengarnya. Beberapa firmware custom menambahkan APRS FM.
- **Ada dua versi hardware.** Unit baru memakai chip RF yang berbeda, dan firmware yang salah bisa membuat radionya tuli. Cara mengeceknya ada di [tulisan sebelumnya](https://sind.hu/2026/12/24/baofeng-dm-32uv-cek-stiker-sebelum-radiofoundry.html).
- **CPS resminya hanya untuk Windows.** Dukungan CHIRP baru muncul di CHIRP-next pada Oktober 2026.

## Kekuatan RT-950 Pro: Spektrum

Di dalamnya ada [dua transceiver BK4829 dan satu penerima SI4732](https://hamradio.my/ferrite-firmware-radtel-rt-950-pro/), plus GPS dan Bluetooth. Kombinasi inilah yang membuatnya bisa memantau tiga kanal, menjadi cross-band repeater, sekaligus mendengarkan SSB di HF.

APRS-nya analog, jadi langsung nyambung dengan jaringan yang sudah ada, termasuk iGate di 144,390 MHz.

Titik lemahnya:

- **Tidak ada DMR.** Kalau repeater atau komunitas setempat sudah pindah ke DMR, radio ini tidak bisa ikut.
- **Kualitas penerimanya diperdebatkan.** [KE2YK](https://ke2yk.com/2025/10/22/dont-buy-the-hype-a-brutally-honest-review-of-the-rt950-pro/) mendapati sinyal lemah yang terlewat, sedangkan [Mobimail](https://www.mobimail.de/rt-950.htm) justru memuji sensitivitasnya.
- **Kabel programnya bukan tipe K1 yang umum**, jadi sebaiknya dibeli sekalian. Driver CHIRP-nya pun masih eksperimental.

## Komunitas Developer dan Firmware Custom

Di sinilah keduanya sama-sama sedang panas. Repo publik dua proyek terbesarnya, Ferrite dan RadioFoundry, baru dibuat akhir Oktober 2026, hanya selisih sehari. Dua bulan kemudian, masing-masing radio sudah punya belasan proyek turunan, CPS alternatif, dan alat bantu.

Angka di bawah diambil dari GitHub pada 27 Desember 2026.

### DM-32UV

| Firmware | Ciri khas | Lisensi | Bintang / fork | Kode terakhir |
| --- | --- | --- | --- | --- |
| [RadioFoundry](https://github.com/RadioFoundry/RadioFoundry) | Satu basis kode untuk banyak radio DMR | MIT | 446 / 237 | 26 Des |
| [DM32-nxdn-p25](https://github.com/donttellmeimcute/DM32-nxdn-p25) | P25, NXDN, YSF, trunking | GPL-3.0 | 214 / 74 | 26 Des |
| [OpenDMR](https://github.com/va3bpf/OpenDMR) | Vocoder buatan sendiri, terima SSB | Nonkomersial | 138 / 27 | 27 Des |
| [WaveX](https://github.com/uv32-wavex/wavex-dm32) | Tampilan ala ponsel, KISS TNC | GPL-3.0 | 70 / 26 | 23 Des |
| [RadioWorks](https://github.com/w2wfp/radioworks) | Turunan RadioFoundry dengan CPS sendiri | MIT | 40 / 6 | 22 Des |
| [N2UGS](https://github.com/einsteine77/n2ugs-cps) | Flash dan CPS lewat browser | GPL-3.0 | 10 / 2 | 26 Des |

Yang menonjol di sini adalah **keterbukaannya**. RadioFoundry berlisensi MIT, sehingga proyek lain bebas membangun di atasnya, dan memang itu yang terjadi. RadioFoundry juga punya lebih dari 800 issue dan pull request terbuka. Angka itu tanda ramai, sekaligus tanda banyak pekerjaan yang belum beres. Sebagian tentu milik radio lain yang ikut didukungnya.

Ritmenya cepat sekali. [Catatan N6JET](https://www.n6jet.com/dm32uv-firmware-comparison.html) menyebut WaveX melaju dari versi 1.0 ke 1.7 dalam dua belas hari, dan DM32-nxdn-p25 bisa merilis beberapa build sehari.

### RT-950 Pro

| Firmware | Ciri khas | Kode sumber | Bintang / fork | Aktivitas terakhir |
| --- | --- | --- | --- | --- |
| [Ferrite](https://github.com/FerriteFW/ferrite) | Rust, APRS, KISS TNC, siaga hemat daya | Publik, nonkomersial | 361 / 68 | 26 Des |
| [CEC Dock](https://github.com/phdlee/RT950-AppStore) | Fitur dipasang sebagai aplikasi dari app store | Tertutup | 37 / 6 | 26 Des |
| [Hiram](https://github.com/RAD950-Mode/hiram) | SSB, FT8, WSPR, FreeDV | Publik, nonkomersial | 28 / 7 | 26 Des |
| [PocketFox](https://github.com/lycanananas/PocketFox-RT950Pro) | Khusus FT8 mandiri | Di GitHub | 11 / 2 | 22 Des |
| [nicFW950](https://www.patreon.com/collection/1816951?view=expanded) | Dari pembuat nicFW untuk TD-H3 | Tertutup | – | Rilis 8 Des |
| [SPARK](https://hamradio.my/spark-firmware-radtel-rt-950-pro-aprs-sstv-shortwave/) | SSTV, APRS, CW, radar APRS | Tertutup | – | Pratinjau R1 |

Pusat gravitasinya **Ferrite**, dengan Discord yang aktif dan rilis tiap beberapa hari: 0.9.14, 0.9.16, dan 0.9.18 keluar antara 14 dan 22 Desember. Klaim konsumsi siaganya 18,6 mA, dibanding sekitar 130 mA di firmware pabrik. Hiram dan beberapa proyek kecil lain dibangun dari Ferrite.

CEC Dock juga layak dipantau. Pembuatnya Ian Lee KD8CEC, dan [SDK-nya](https://github.com/phdlee/RT950-DockSDK) sudah dibuka, jadi siapa pun bisa menulis aplikasi tanpa membongkar seluruh firmware. Statusnya masih beta. Selain itu ada BARA dari KG5ZZB, yang menonjolkan TNC untuk Winlink.

Khusus Hiram, ada catatan penting. Daya pancarnya di 17–10 m hanya sekitar 1 W, dan pengukuran pembuatnya sendiri menunjukkan harmonik kedua di 17 m hampir sekuat sinyal utamanya, yaitu [−1,3 dBc](https://hiramfirmware.org/lab/). Low-pass filter eksternal di situ wajib, bukan aksesori.

### Mana yang Lebih Hidup?

Seimbang, tapi karakternya berbeda.

- **DM-32UV lebih terbuka.** Banyak yang MIT atau GPL, enak untuk belajar, fork, dan ikut menyumbang kode. Risikonya pilihan terpecah dan cepat berubah.
- **RT-950 Pro lebih terpusat dan lebih ramah pemakai.** Ferrite jadi pilihan bawaan yang jelas, dan CEC Dock membuka jalur lewat aplikasi. Risikonya beberapa firmware tertutup, jadi nasibnya bergantung pada satu orang.

Satu catatan: jumlah bintang mengukur perhatian, bukan mutu. Proyek berumur dua bulan juga belum terbukti panjang umurnya.

## Jadi, Pilih yang Mana?

| Arah penggunaan | Pilihan |
| --- | --- |
| DMR, talkgroup, hotspot | DM-32UV |
| Eksperimen P25, NXDN, YSF, M17 | DM-32UV |
| Bongkar vocoder dan protokol digital | DM-32UV |
| Fork firmware berlisensi MIT atau GPL | DM-32UV |
| APRS analog, pesan, digipeater portabel | RT-950 Pro |
| Mendengarkan HF, SW, SSB, CW | RT-950 Pro |
| Cross-band repeater darurat | RT-950 Pro |
| SSTV, FT8, WSPR dari HT | RT-950 Pro |
| Belajar Rust embedded, atau menulis aplikasi kecil | RT-950 Pro |
| HT pertama yang tinggal pakai | Cari yang lebih sederhana |

**Pilih DM-32UV** kalau rasa penasarannya ada di *protokol*: time slot, vocoder, trunking, dan jaringan digital.

**Pilih RT-950 Pro** kalau rasa penasarannya ada di *spektrum*: ada apa di frekuensi ini, sejauh mana paket APRS sampai, dan apa lagi yang bisa diperas dari HT seharga ini.

**Masih ragu?** Lihat apa yang aktif di sekitar. Ada repeater DMR yang ramai, ambil DM-32UV. Kalau sepi, RT-950 Pro lebih banyak memberi mainan, karena siaran HF tetap bisa didengar walaupun tidak ada lawan bicara.

Dan kalau anggaran mengizinkan, kembali ke jawaban pertama: keduanya.

## Sebelum Flash dan Sebelum PTT

1. Backup penuh dulu, termasuk kalibrasinya, dan simpan firmware pabrik yang cocok.
2. Uji pancar pertama ke dummy load, bukan ke antena.
3. Bisa memancar di suatu frekuensi bukan berarti boleh. Ikuti izin dan band plan yang berlaku.

*Catatan: tulisan ini hasil riset dari ulasan, dokumentasi proyek, dan pengukuran pihak lain per 27 Desember 2026, bukan uji berdampingan. Firmware kedua radio bergerak cepat, jadi cek lagi halaman proyeknya sebelum memasang.*

---

**In English:** Baofeng DM-32UV or Radtel RT-950 Pro? Ideally both, because they barely overlap. Choose the DM-32UV for digital voice: DMR out of the box, with P25, NXDN and more through custom firmware. Choose the RT-950 Pro for spectrum exploration: analog APRS, HF receive with SSB, and cross-band repeat. Both have very active developer scenes. The DM-32UV side is more open, led by the MIT-licensed RadioFoundry. The RT-950 Pro side centers on Ferrite, with CEC Dock adding an app store. Back up before flashing, and use an external low-pass filter for any HF transmit experiments. 73 de YD0ABC
