# Multi-AI Usage Monitor

Pantau baki kuota Codex untuk 5 jam dan seminggu, masa kuota diperbaharui, baki kredit reset serta penggunaan token untuk 7 atau 30 hari.

## Pilih installer

| Sistem | Muat turun terus | Panduan |
| --- | --- | --- |
| Kubuntu dengan KDE Plasma 5 dan Qt 5.15 | [Kubuntu 3.1.1 (.deb)](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/kubuntu-v3.1.1/multi-ai-usage-monitor_3.1.1_all.deb) | [Pasang di Kubuntu](#pasang-di-kubuntu) |
| macOS Sonoma 14 atau lebih baharu, Intel dan Apple Silicon | [Mac 1.1 (.pkg)](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/macos-v1.1/Multi-AI-Usage-Monitor-1.1.pkg) | [Pasang di Mac](#pasang-di-mac) |

**Hanya nampak Source code di GitHub?** Versi lama `V3.1.0` hanya menyediakan kod sumber. Buka [Release Kubuntu](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/tag/kubuntu-v3.1.1) atau [Release Mac](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/tag/macos-v1.1), kembangkan **Assets** dan pilih fail **.deb** atau **.pkg**. Fail ZIP dan TAR.GZ untuk pengguna yang mahu membina aplikasi daripada kod sumber.

## Pasang di Kubuntu

### 1. Semak versi KDE Plasma

Buka **System Settings → About this System** dan cari **KDE Plasma Version**. Pakej ini menyokong **Plasma 5** dengan Qt 5.15, termasuk Kubuntu 24.04. Jika tertera **Plasma 6**, hentikan pemasangan kerana versi itu belum disokong.

Jika pernah memasang melalui `install.sh`, salinan lama dalam folder pengguna akan diberi keutamaan. Sebelum beralih kepada .deb, tekan **Ctrl + H** dalam Dolphin untuk melihat folder tersembunyi. Sandarkan dan pindahkan folder `~/.local/share/plasma/plasmoids/org.local.multiaiusage` ke luar folder `plasmoids`.

### 2. Pasang fail .deb

1. [Muat turun installer Kubuntu](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/kubuntu-v3.1.1/multi-ai-usage-monitor_3.1.1_all.deb).
2. Buka **Dolphin → Downloads** dan klik dua kali `multi-ai-usage-monitor_3.1.1_all.deb`.
3. Pilih **Discover** atau pemasang pakej tempatan jika diminta.
4. Klik **Install** dan masukkan kata laluan pengguna jika diminta. Pastikan internet tersedia supaya pengurus pakej boleh memasang Python dan komponen KDE yang diperlukan.

<details>
<summary>Jika fail dibuka sebagai arkib atau Discover gagal memasang</summary>

Buka **Konsole** dalam folder yang mengandungi fail .deb dan jalankan arahan berikut.

```bash
sudo apt update
sudo apt install ./multi-ai-usage-monitor_3.1.1_all.deb
```

</details>

### 3. Tambah widget pada desktop atau panel

1. Klik kanan pada ruang kosong desktop dan pilih **Add Widgets…**. Jika pilihan itu tersembunyi, buka **Enter Edit Mode** dahulu.
2. Cari **Multi-AI Usage Monitor** dan seret widget ke desktop atau panel.
3. Pilih **Codex**, tetapkan selang kemas kini, gaya meter dan warna, kemudian klik **Finish setup**.
4. Buka **Account & Controls** dan klik **Account Refresh**. Jika perlu, klik **Login** dan lengkapkan proses dalam pelayar.

Jika widget belum tersenarai, log keluar daripada sesi Kubuntu dan log masuk semula. Jika kuota masih kosong, lihat [Sambungkan Codex](#sambungkan-codex).

## Pasang di Mac

### 1. Semak macOS dan Python

1. Buka ** → About This Mac**. Pastikan versi macOS ialah **14** atau lebih baharu.
2. Tekan **Command + Space**, taip **Terminal** dan tekan **Return**.
3. Jalankan arahan berikut.

```bash
python3 --version
```

Jika tertera **Python 3.9** atau lebih baharu, teruskan ke langkah 2. Jika Python belum tersedia, pilih salah satu cara ini.

- **Tanpa Homebrew** — Buka [Python untuk macOS](https://www.python.org/downloads/macos/), muat turun pemasang Python 3 untuk macOS dan ikut arahan pemasangan.
- **Dengan Homebrew** — Jalankan `brew install python` dalam Terminal.

Buka tetingkap Terminal baharu dan semak semula dengan `python3 --version`.

### 2. Pasang fail .pkg

1. Jika monitor sedang berjalan, klik ikon carta pada menu bar dan pilih **Quit Monitor**.
2. [Muat turun installer Mac](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/macos-v1.1/Multi-AI-Usage-Monitor-1.1.pkg).
3. Buka **Finder → Downloads** dan klik dua kali `Multi-AI-Usage-Monitor-1.1.pkg`.
4. Klik **Continue**, pilih pemasangan untuk akaun sendiri jika diminta, kemudian klik **Install** dan **Close**.

### Jika muncul amaran “Not Opened”

Installer Mac 1.1 belum ditandatangani dengan Apple Developer ID dan belum melalui proses notarization Apple. macOS mungkin menyekatnya. Jika tiada amaran, teruskan ke langkah 3.

1. Klik **Done** untuk menutup amaran dan menyimpan fail.
2. Pastikan fail datang daripada Release Mac projek ini. Untuk menyemak fail dalam Downloads, jalankan arahan berikut.

   ```bash
   shasum -a 256 "$HOME/Downloads/Multi-AI-Usage-Monitor-1.1.pkg"
   ```

3. Bandingkan hasilnya dengan [SHA256SUMS.txt untuk Mac 1.1](https://github.com/Hijaz96/Multi-AI-Usage-Monitor/releases/download/macos-v1.1/SHA256SUMS.txt). Jika berbeza, hentikan pemasangan. Padanan hanya mengesahkan fail sama dengan keluaran projek. Ia tidak menjamin fail bebas perisian berbahaya.
4. **Hanya jika anda mempercayai fail ini**, buka **System Settings → Privacy & Security**. Skrol ke **Security**, cari nama installer dan klik **Open Anyway**.
5. Sahkan dengan Touch ID atau kata laluan Mac jika diminta. Klik **Open** dan sambung pemasangan.

Rujuk [panduan keselamatan Apple](https://support.apple.com/en-us/102445). Jika macOS melaporkan perisian berbahaya atau fail rosak, hentikan pemasangan.

### 3. Buka monitor buat kali pertama

1. Buka **Finder** dan tekan **Shift + Command + H** untuk masuk ke folder pengguna.
2. Buka **Applications → Multi-AI Usage Monitor**. Pemasang menyimpan aplikasi dalam `~/Applications` dan menetapkannya untuk dibuka setiap kali anda log masuk.
3. Klik ikon carta pada menu bar dan pilih **Account & Settings** untuk menyemak akaun. Jika diminta, pilih **Sign in with ChatGPT**.
4. Pastikan **Desktop Widget** ditanda pada menu bar. Aplikasi mengurus widget sendiri, jadi ia tidak muncul dalam galeri **Edit Widgets** Apple.

Klik pensel untuk memilih **Small**, **Medium** atau **Large**. Seret bahagian atas widget untuk memindahkannya. Klik **Dashboard** untuk melihat sejarah token. Butang **−** menyembunyikan dashboard. Pilih **Show / Hide Dashboard** untuk membukanya semula.

Dalam **Account & Settings**, pilih selang kemas kini 1, 5 atau 15 minit (lalai 5 minit), gaya **Numbers**, **Bars** atau **Rings**, dan warna pilihan. Klik **Save**. Widget bertukar kelabu apabila aplikasi lain aktif. Biarkan monitor berjalan di menu bar untuk terus menerima kemas kini.

## Sambungkan Codex

Jika kuota sudah dipaparkan, sambungan sudah berfungsi. **Codex CLI** diperlukan untuk mendapatkan baki kuota, menyemak akaun dan menggunakan kredit reset. Graf token hanya memerlukan Python dan rekod sesi tempatan dalam `~/.codex/sessions`.

1. Jika monitor mengesan CLI yang disertakan dengan aplikasi ChatGPT atau Codex, gunakan akaun sedia ada.
2. Jika tertera **Codex CLI not found**, ikut [panduan pemasangan Codex CLI oleh OpenAI](https://developers.openai.com/codex/cli/). Pastikan CLI boleh dicapai daripada aplikasi desktop.
3. Untuk CLI yang dipasang berasingan, buka Terminal atau Konsole dan jalankan `codex login`. Lengkapkan log masuk dalam pelayar.
4. Pilih **Refresh** pada Mac atau **Account Refresh** pada Kubuntu. Pada menu bar Mac, **5h** ialah baki kuota lima jam, **W** ialah baki mingguan dan **↻** ialah bilangan kredit reset. Simbol **—** bermaksud data belum tersedia.

> **Penting** — Mengesahkan **Reset** boleh menggunakan satu kredit sebenar. Gunakan **Refresh** jika anda hanya mahu mengemas kini paparan. Log keluar daripada Codex juga boleh menjejaskan sesi di VS Code. Jangan kongsi folder `~/.codex` atau maklumat log masuk.

## Nyahpasang

- **Kubuntu (.deb)** — Jalankan `sudo apt remove multi-ai-usage-monitor` dalam Konsole.
- **Mac (.pkg)** — Pilih **Quit Monitor**. Dalam Finder, tekan **Shift + Command + G** dan masukkan setiap laluan di bawah satu demi satu. Pindahkan kedua-dua item ke Trash, kemudian log keluar dan log masuk semula.

  - `~/Applications/Multi-AI Usage Monitor.app`
  - `~/Library/LaunchAgents/org.local.multiaiusage.login.plist`

<!-- SCREENSHOT_GALLERY_START -->
## Screenshots

See Multi-AI Usage Monitor in action on KDE Plasma 5.

### Dashboard and token analytics

| Main dashboard | Token analytics and controls |
|:---:|:---:|
| ![Multi-AI Monitor dashboard](screenshots/dashboard.png) | ![Token usage analytics](screenshots/token-analytics.png) |

### Responsive widget layouts

| Extra small | Small |
|:---:|:---:|
| ![Extra-small widget](screenshots/widget-xs.png) | ![Small widget](screenshots/widget-small.png) |

| Medium | Large |
|:---:|:---:|
| ![Medium widget](screenshots/widget-medium.png) | ![Large widget](screenshots/widget-large.png) |

### Settings and customization

| Numbers | Bars | Rings |
|:---:|:---:|:---:|
| ![Numbers meter style](screenshots/settings-numbers.png) | ![Bars meter style](screenshots/settings-bars.png) | ![Rings meter style](screenshots/settings-rings.png) |

> Screenshots show example quota and token usage values. Claude and Custom API options are marked as coming soon.
<!-- SCREENSHOT_GALLERY_END -->

## Developer notes

### Build from source

Run `bash macos/package.sh` to create and verify a universal installer under `build/`. Optional environment variables `SIGN_IDENTITY` and `INSTALLER_IDENTITY` select app and installer signing identities. Notarization is separate.

Build on your Mac with Apple Command Line Tools (Swift and Python 3) and a signed-in Codex CLI. The reader checks ChatGPT and Codex app bundles, common Homebrew paths and PATH.

```sh
bash macos/build.sh
open "build/Multi-AI Usage Monitor.app"
```

The experimental WidgetKit build (WIDGETKIT=1 bash macos/build.sh) is disabled by default because the extension crashed during registration on macOS 27. It shares only quota values, credits, reset times, update time and display preferences via ~/.local/state/multi-ai-monitor/usage.json.

For a signed WidgetKit test with full Xcode and XcodeGen, run `cd macos && xcodegen generate && open MultiAI.xcodeproj`. Choose the same development team for Monitor and CodexQuota, quit the standalone build, run Monitor and check Edit Widgets for Codex Usage. This configuration suppresses the standalone desktop tile. The signed build has not been verified.

### Kubuntu only — alternative per-user install
Extract the release and run `bash install.sh` from its directory.
The installer backs up an existing widget, installs required helper scripts and
replaces the original developer-specific `/home/uitm/` QML paths with your home directory.

**Important:** The installer has not been tested on another machine. The Codex
CLI location is currently specific to the ChatGPT Desktop Linux environment;
other distributions or CLI installs may require modifying the helper scripts.
Restart Plasma to reload the widget if necessary.

## License
No license has been selected yet. Do not assume open-source reuse rights
until the project owner adds a license.
