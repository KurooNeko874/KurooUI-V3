# Product Requirements Document (PRD) — KurooUI V3

> **Versi:** 3.0.0-draft  
> **Lokasi Proyek:** `E:\03_Coding_dan_Projects\Roblox_Development\Kuroo_SC_For_Roblox\03_UI_Libraries\Kuroo UI\KurooUI V3`  
> **Target Platform:** Roblox Luau UI Library (PC & Mobile)  
> **Gaya Visual:** Dark Modern / Glassmorphism  
> **Animasi:** Smooth & Snappy  
> **Sistem Icon:** WindUI Icons (`Footagesus/Icons` — Lucide & pack lain dari `KurooUI_WindVersion`)  
> **Dibangun:** Dari nol (0), terpisah dari KurooUI sebelumnya & WindVersion

---

## 1. Visi & Konsep Utama

**KurooUI V3** adalah UI Library Roblox berbasis **Split-HUD / Tri-Dock** yang dirancang agar pengguna tetap bisa melihat gameplay dan karakter di bagian tengah layar saat membuka menu.

Berbeda dari UI konvensional yang memakai satu jendela kotak besar di tengah layar, KurooUI V3 membagi antarmuka menjadi tiga area terpisah yang menempel di tepi layar:

```
┌────────────────────────────────────────────────────────────────────┐
│  Layar PC / HP (Area Tengah Terbuka untuk Gameplay)                │
│                                                                    │
│  ┌───────────┐                               ┌──────────────────┐  │
│  │  [Tab 1]  │                               │ [Sec 1][Sec 2][3]│  │
│  │  [Tab 2]  │                               ├──────────────────┤  │
│  │  [Tab 3]  │       Area Gameplay           │                  │  │
│  │  [Tab 4]  │      (Bebas / Transparan)     │  Isi dari        │  │
│  │  [Tab 5]  │                               │  Section Aktif   │  │
│  │  [Tab 6]  │                               │  (Scrollable)    │  │
│  │   ...     │   ┌───────────────────────┐   │                  │  │
│  │  [Tab N]  │   │ [⚙] [🎨] [🔍] [—] ... │   │                  │  │
│  └───────────┘   └───────────────────────┘   └──────────────────┘  │
│   Left Dock          Bottom Utility Bar           Right Panel      │
│  (Daftar Tab)       (Tombol Pengaturan /     (Section Bar + Konten)│
│                       Aksi Cepat)                                  │
└────────────────────────────────────────────────────────────────────┘
```

### Keunggulan Arsitektur Tri-Dock
1. **Unobstructed Center View:** Pemain tetap melihat karakter, musuh, dan kamera di tengah layar.
2. **Ergonomis di Mobile (Thumb-Friendly):** Ibu jari kiri memilih Tab, ibu jari kanan mengatur Section & komponen, dan tombol aksi cepat mudah dijangkau di bagian bawah.
3. **Hierarki 2-Tingkat yang Jelas:** `Tab (Kiri)` → `Section Button (Atas Kanan)` → `Isi Section (Badan Kanan)` menjaga menu tetap rapi meskipun fitur sangat banyak.
4. **Bottom Utility Bar:** Tempat khusus berisi **4 tombol ikon saja** (Settings, Theme Switcher, Search, dan Hide UI berwarna merah) tanpa memenuhi daftar Tab utama.

---

## 2. Spesifikasi Layout & Responsivitas (PC & Mobile)

UI menggunakan `ScreenGui` dengan `IgnoreGuiInset = true` (memperhitungkan safe area topbar Roblox secara otomatis) dan `UIScale` adaptif berdasarkan resolusi viewport.

| Elemen | Desktop (PC) | Mobile (Landscape) | Perilaku |
|---|---|---|---|
| **Margin Luar** | `16px` dari tepi layar (`Top: 48px` aman dari Roblox Topbar) | `10px` dari tepi (`Top: 40px`) | Konsisten & tidak menabrak tombol bawaan Roblox |
| **Left Dock (Tab)** | Lebar `170px – 190px`, tinggi `~82%` layar | Lebar `130px – 150px`, tinggi `~82%` layar | Vertical `ScrollingFrame` berisi daftar Tab (Icon + Judul) |
| **Bottom Utility Bar** | Tinggi `42px – 46px`, lebar fleksibel (`AutomaticSize.X`) di antara Left Dock & Right Panel, menempel sejajar batas bawah | Tinggi `38px – 42px`, kompak & mudah disentuh jari | Horizontal dock **pure icon-only** (tanpa teks/tooltip) berisi 4 tombol bawaan: **Settings**, **Theme Switcher**, **Search**, dan **Hide UI** (ikon merah) |
| **Center Zone** | Kosong (pass-through input) | Kosong (pass-through input) | Kamera & kontrol karakter tetap bisa digerakkan |
| **Right Panel** | Lebar `310px – 350px`, tinggi `~82%` layar | Lebar `250px – 290px`, tinggi `~82%` layar | Dibagi menjadi Top Section Bar (`~40px`) dan Content Body (sisa tinggi) |
| **Section Bar (Atas Kanan)** | Horizontal `ScrollingFrame` dengan `UIListLayout` | Horizontal `ScrollingFrame` (swipeable) | Menampilkan tombol-tombol section milik Tab yang sedang aktif |
| **Isi Section (Badan Kanan)** | Vertical `ScrollingFrame` | Vertical `ScrollingFrame` | Menampilkan semua komponen milik Section yang sedang aktif |

### Behavior Buka / Tutup UI
- **PC:** Keybind default (misal `RightControl`, bisa dikustomisasi saat `CreateWindow`) atau klik tombol Hide di Bottom Utility Bar.
- **Mobile (dan PC opsional):** **Floating Toggle Button** yang bisa digeser (*draggable*) dengan deteksi tap vs drag agar tidak salah klik, plus posisi tersimpan selama sesi.

---

## 3. Sistem Desain (Dark Modern / Glassmorphism)

Tampilan **Glassmorphism** di Roblox dicapai secara ringan & responsif dengan kombinasi:
- **Translucent Dark Surface** (`BackgroundTransparency = 0.14 – 0.25`)
- **Subtle Glass Border** (`UIStroke` tipis `1px`, warna terang transparan `0.82 – 0.88`)
- **Inner Gradient Sheen** (`UIGradient` diagonal halus untuk efek kedalaman kaca)
- **Soft Drop Shadow** (layer shadow ringan di balik panel)
- **Accent Glow** pada elemen aktif (Tab aktif, tombol Section aktif, Bottom Button aktif, Toggle ON, Slider fill)

### Palet Warna Default (`Kuroo Dark`)
| Token | Hex | Transparansi | Penggunaan |
|---|---|---|---|
| `SurfacePrimary` | `#0F1117` | `0.15` | Background Left Dock, Bottom Utility Bar, & Right Panel |
| `SurfaceSecondary` | `#171A24` | `0.20` | Card komponen (Toggle, Button, Slider, dll.) |
| `SurfaceHover` | `#1F2433` | `0.15` | State hover / pressed elemen |
| `BorderSubtle` | `#FFFFFF` | `0.88` | Glass border luar & dalam |
| `BorderActive` | `#6366F1` | `0.35` | Border elemen yang aktif / fokus |
| `Accent` | `#6366F1` | `0.00` | Aksen utama (Indigo Glow) |
| `AccentSoft` | `#818CF8` | `0.00` | Highlight / gradient ujung aksen |
| `TextPrimary` | `#F3F4F6` | `0.00` | Judul & label utama |
| `TextSecondary` | `#9CA3AF` | `0.00` | Deskripsi / sub-label / placeholder |
| `Success` | `#22C55E` | `0.00` | Notifikasi sukses |
| `Warning` | `#F59E0B` | `0.00` | Notifikasi peringatan |
| `Danger` | `#EF4444` | `0.00` | Notifikasi error / tombol hapus |

### Tipografi & Corner Radius
- **Font:** `Enum.Font.GothamMedium` (body), `Enum.Font.GothamBold` (judul/section aktif), `Enum.Font.Gotham` (deskripsi).
- **Corner Radius:** Panel utama & Bottom Bar `12px`, Card komponen `8px`, Tombol Section / Pill `7px`, Toggle knob `999px` (pill penuh).

### Theme Switcher (Built-in Presets)
Tersedia sistem tema dinamis (mengubah semua elemen secara live tanpa reload UI) dengan preset awal:
1. **Kuroo Dark** (Indigo/Slate Glass — default)
2. **Midnight Rose** (Crimson/Dark Glass)
3. **Emerald Obsidian** (Teal-Green/Dark Glass)
4. **Amber Carbon** (Gold-Amber/Charcoal Glass)
5. **Custom Theme API** (`Window:RegisterTheme(name, paletteTable)`)

---

## 4. Sistem Icon (WindUI Icons dari `KurooUI_WindVersion`)

Agar tidak perlu membuat atau memasukkan AssetId ikon secara manual satu per satu, KurooUI V3 memakai langsung sistem ikon dari **WindUI** yang sudah ada di `KurooUI_WindVersion`:

- **Sumber Icon:** `https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua` (Footagesus/Icons) dengan spritesheet (`Image`, `ImageRectSize`, `ImageRectOffset`).
- **Default Icon Pack:** `lucide` (mendukung ribuan ikon siap pakai hanya dengan nama string seperti `"home"`, `"settings"`, `"sword"`, `"palette"`, `"search"`, `"eye-off"`).
- **Multi-Pack & Custom Support:** Mendukung prefix pack lain (misal `"solar:..."`, `"craft:..."`, `"geist:..."`, `"sfsymbols:..."`) **serta** input langsung `"rbxassetid://..."` jika pengguna ingin memakai ikon custom sendiri.
- **Studio / Offline Fallback:** Saat dijalankan di Roblox Studio atau environment tanpa `HttpGet`, modul `Core/Icons.lua` menyediakan fallback aman (mengadopsi resolver lokal dari `KurooUI_WindVersion`) sehingga UI tetap tampil rapi tanpa error.
- **Aturan Penggunaan Icon:** Icon **hanya dipakai pada Tab** (Left Dock) dan **beberapa tombol yang memang perlu ikon** (4 tombol di Bottom Utility Bar, Floating Mobile Toggle, Notification, serta Button tertentu bila diperlukan). Tombol Section dan komponen reguler dibuat bersih berbasis teks tanpa ikon berlebihan.

---

## 5. Sistem Animasi (Smooth & Snappy)

Semua animasi dijalankan via `TweenService` dengan profil easing yang konsisten agar terasa cepat, responsif, dan ringan di PC maupun HP:

| Aksi | Durasi | EasingStyle / Direction | Efek Visual |
|---|---|---|---|
| **Open UI** | `0.28s` | `Quint` / `Out` | Left Dock slide-in dari kiri (`-X → 0`), Right Panel slide-in dari kanan (`+X → 0`), Bottom Utility Bar slide-in dari bawah (`+Y → 0`) + fade-in |
| **Close UI** | `0.22s` | `Quint` / `In` | Ketiga dock slide-out balik ke tepi masing-masing + fade-out; `Visible = false` setelah selesai |
| **Pindah Tab** | `0.18s` | `Quad` / `Out` | Highlight bar aksen meluncur ke Tab baru; Section Bar di kanan di-refresh dengan fade halus |
| **Pindah Section** | `0.16s` | `Quad` / `Out` | Pill tombol Section berpindah warna aksen; konten baru masuk dengan slide vertikal tipis (`+8px → 0`) + fade |
| **Hover / Press** | `0.12s` | `Quad` / `Out` | Warna background & border sedikit naik; micro-scale ringan saat klik (termasuk tombol Bottom Utility Bar) |
| **Toggle Switch** | `0.18s` | `Back` / `Out` (halus) | Knob berpindah kiri ↔ kanan + track berubah ke warna `Accent` |
| **Dropdown Open** | `0.20s` | `Quart` / `Out` | Ekspansi tinggi daftar opsi + rotasi ikon chevron `0° → 180°` |
| **Notification Toast** | `0.25s` | `Quint` / `Out` | Slide-in dari pojok kanan atas/bawah + progress bar durasi |

---

## 6. Daftar Komponen & Fitur

### A. Komponen Dasar
1. **Button** — Title, optional description, optional icon (hanya bila diperlukan), callback, efek klik.
2. **Toggle** — Switch on/off, default state, flag (untuk config), callback, method `:Set(bool)`.
3. **Slider** — Min, Max, Default, Increment/Step (support desimal), Suffix (misal `%`, `studs`), drag halus di PC & touch Mobile, plus klik angka untuk ketik manual (opsional).
4. **Dropdown** — Support **Single-Select** dan **Multi-Select**, opsi search/filter jika item banyak, method `:Refresh(options)` & `:Set(value)`.
5. **Input / Textbox** — Placeholder, numeric-only option, callback on focus lost / live change, clear button.
6. **Keybind** — Listen input keyboard/mouse, tampilkan badge tombol, mode `Toggle` / `Hold` / `Always`, callback saat dipicu.

### B. Komponen Tambahan
7. **Color Picker** — HSV color square + Hue bar + Hex/RGB input + preview swatch + alpha/transparency opsional.
8. **Paragraph / Label** — Judul + teks multi-baris auto-wrap (`AutomaticSize`), bisa di-update via `:SetTitle()` / `:SetDesc()`.
9. **Divider** — Garis pemisah tipis dengan opsi teks label di tengah.
10. **Notification / Toast** — Stack notifikasi rapi (judul, pesan, durasi, ikon WindUI otomatis sesuai tipe: `Info`, `Success`, `Warning`, `Error`, progress bar).

### C. Fitur Sistem & Bottom Utility Bar
11. **Bottom Utility Bar (Pure Icon-Only, Fixed 4 Tombol):** Dock tombol cepat di bagian bawah tengah — murni ikon tanpa teks label maupun tooltip hover, dan **tanpa API custom button**:
    - **Settings** (ikon `settings`) — membuka panel pengaturan Config & Theme di Right Panel.
    - **Theme Switcher** (ikon `palette`) — mengganti preset tema secara cepat.
    - **Search** (ikon `search`) — membuka pencarian fitur/komponen di seluruh Tab & Section.
    - **Hide UI** (ikon `eye-off` / `power`, **warna merah / `Danger` `#EF4444`**) — menyembunyikan UI dengan cepat.
12. **Config Manager** — Save, Load, Overwrite, Delete, List Configs, dan **Autoload** (otomatis muat config terakhir). Menggunakan `writefile`/`readfile`/`isfolder` dengan fallback aman di Roblox Studio.
13. **Theme Switcher** — Ganti preset tema secara real-time + tersimpan di config.
14. **Floating Toggle Button (Mobile) & Keybind (PC)** — Untuk menyembunyikan/menampilkan UI kapan saja.
15. **Clean Destroy (`Window:Destroy()`)** — Memutus semua `RBXScriptConnection` dan menghapus `ScreenGui` tanpa memory leak.

---

## 7. Rancangan API Publik (Developer Experience)

API dirancang bersih, mudah dibaca, dan konsisten mengikuti hierarki `Window → Tab → Section → Component`, dengan nama ikon langsung memakai string WindUI (Lucide):

```lua
local KurooUI = loadstring(...)() -- atau require(script.KurooUI)

local Window = KurooUI:CreateWindow({
    Title = "Kuroo Hub",
    Subtitle = "v3.0",
    ToggleKey = Enum.KeyCode.RightControl,
    Theme = "Kuroo Dark",
    IconPack = "lucide",
    ConfigFolder = "KurooUI_V3_Configs",
    MobileButton = {
        Enabled = true,
        Icon = "menu", -- atau text / rbxassetid
    }
})

-- 1. Buat Tab di Left Dock
local MainTab = Window:AddTab({
    Title = "Main",
    Icon = "home" -- otomatis pakai WindUI Lucide icon
})

-- 2. Buat Section (tombol di bagian atas Right Panel — bersih berbasis teks)
local FarmingSec = MainTab:AddSection({ Title = "Auto Farm" })
local CombatSec  = MainTab:AddSection({ Title = "Combat" })
local MiscSec    = MainTab:AddSection({ Title = "Misc" })

-- 3. Tambahkan Komponen ke dalam Isi Section
FarmingSec:AddToggle({
    Title = "Auto Farm Level",
    Description = "Otomatis menyerang NPC terdekat",
    Flag = "AutoFarmLevel",
    Default = false,
    Callback = function(state)
        print("AutoFarm:", state)
    end
})

FarmingSec:AddSlider({
    Title = "Attack Distance",
    Flag = "AttackDist",
    Min = 5,
    Max = 50,
    Default = 15,
    Increment = 1,
    Suffix = " studs",
    Callback = function(val) end
})

-- 4. Notifikasi
KurooUI:Notify({
    Title = "KurooUI V3",
    Content = "UI berhasil dimuat!",
    Duration = 4,
    Type = "Success"
})
```

---

## 8. Struktur Folder Proyek (`KurooUI V3`)

Disusun secara modular agar mudah dirawat, lalu digabungkan menjadi satu file siap `loadstring` lewat skrip bundler (`dist/KurooUI_V3.lua`).

```text
E:\03_Coding_dan_Projects\Roblox_Development\Kuroo_SC_For_Roblox\03_UI_Libraries\Kuroo UI\KurooUI V3\
├── PRD.md                    # Dokumen spesifikasi ini
├── src/
│   ├── init.lua              # Entry point utama & API Window
│   ├── Core/
│   │   ├── Icons.lua         # WindUI Icon loader (Footagesus/Icons + fallback Studio)
│   │   ├── Theme.lua         # Token warna, preset tema, live updater
│   │   ├── Animator.lua      # Preset TweenService (Smooth & Snappy)
│   │   ├── Utility.lua       # Helper CreateInstance, Drag, SafeFile
│   │   └── Signals.lua       # Connection manager & clean destroy
│   ├── Layout/
│   │   ├── Window.lua        # Tri-Dock container (Left Dock + Bottom Bar + Right Panel)
│   │   ├── Tab.lua           # Item Tab di Left Dock + switcher
│   │   ├── Section.lua       # Tombol Section di atas kanan + Content ScrollingFrame
│   │   ├── BottomBar.lua     # Bottom Utility Bar (Icon-only: Settings, Theme, Search, Hide merah)
│   │   └── MobileToggle.lua  # Floating draggable button untuk HP
│   ├── Components/
│   │   ├── Button.lua
│   │   ├── Toggle.lua
│   │   ├── Slider.lua
│   │   ├── Dropdown.lua
│   │   ├── Input.lua
│   │   ├── Keybind.lua
│   │   ├── ColorPicker.lua
│   │   ├── Paragraph.lua
│   │   └── Divider.lua
│   └── Systems/
│       ├── Notification.lua  # Toast notification manager
│       └── ConfigManager.lua # Save/Load/Delete/Autoload JSON config
├── examples/
│   └── Demo.lua              # Script demo lengkap semua komponen
├── tools/
│   └── build.ps1             # Bundler modular -> single file dist/KurooUI_V3.lua
└── dist/
    └── KurooUI_V3.lua        # Output bundle siap loadstring
```

---

## 9. Roadmap Pengembangan

- **Phase 1 — Foundation & Tri-Dock Shell:** `Icons` (WindUI), `Utility`, `Theme`, `Animator`, `Signals`, `Window` (Left Dock + Bottom Utility Bar + Right Panel), `Tab`, `Section`, `MobileToggle`, dan keybind open/close.
- **Phase 2 — Core Components:** `Button`, `Toggle`, `Slider`, `Dropdown` (Single & Multi), `Input`, `Keybind`.
- **Phase 3 — Extra Components:** `ColorPicker`, `Paragraph`, `Divider`, dan `Notification` (Toast).
- **Phase 4 — Systems & Settings Panel:** `ConfigManager` (Save/Load/Delete/Autoload), `Theme Switcher`, Search, serta integrasi penuh ke tombol **Settings** di Bottom Utility Bar.
- **Phase 5 — Demo, Bundler & Polish:** `examples/Demo.lua`, `tools/build.ps1` → `dist/KurooUI_V3.lua`, pengujian layout PC & Mobile serta verifikasi tidak ada memory leak.
