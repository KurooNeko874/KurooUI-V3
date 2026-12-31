# KurooUI V3

**KurooUI V3** adalah Roblox Luau UI Library bergaya **Tri-Dock 3D Embossed Glassmorphism** yang dirancang dari nol untuk **PC & Mobile**, menjaga area tengah layar 100% terbuka untuk gameplay.

---

## Fitur Utama

- **Arsitektur Tri-Dock (PC & Mobile)**
  - **Left Dock**: Judul hub kustom, 3 grup tab otomatis (**`NORMAL`**, **`PREMIUM`** ungu shimmer, **`SPECIAL`** kuning emas 24K shimmer), dan kartu profil user di bawah (Avatar Headshot + Display Name + `@Username`).
  - **Bottom Center Utility Bar**: Kapsul kaca timbul 3D *icon-only* (Settings, Theme Switcher, Global Search, dan tombol merah Hide UI).
  - **Right Panel**: Bar tombol Section horizontal (bisa drag mouse, wheel horizontal, & swipe jari) + area isi Section dengan animasi **Staggered Slide-In / Slide-Out**.
  - **Mini FPS / Ping / Jam Watermark**: Pill kaca mini penampil `FPS | Ping | Jam (HH:MM:SS)` (default ON, bisa digeser bebas PC & Mobile dengan batasan tepi layar aman agar tidak keluar frame, tetap terlihat saat UI di-hide, bisa dimatikan di Settings).
- **Visual 3D Glassmorphism & Efek Hidup**
  - Efek kaca timbul 3D (*raised* saat normal, *inverted pressed* saat aktif) dengan gradasi warna-ke-gelap dan tipografi `Enum.Font.SpecialElite`.
  - **Neon CMatrix Background** (multi-depth, teks besar bercahaya neon, otomatis mengikuti warna tema, saklar ON/OFF di Settings).
  - **Background Opacity Slider** (`20%–100%`) real-time di Settings.
  - **UI Sound Effects (SFX)** halus pada perpindahan Tab, Section, Toggle, Klik, Notifikasi, dan Open/Close (saklar ON/OFF di Settings).
- **6 Tema Bawaan + Custom Theme**
  - `Kuroo Red` *(Default)*, `Sakura Blossom`, `New Year 2027` *(Special Edition: tumpukan salju 3D di tepi atas dock, salju turun, micro-fireworks, shimmer emas, & CMatrix angka `2 0 2 7 ★`)*, `Kuroo Indigo`, `Emerald Obsidian`, `Amber Carbon`.
- **10 Komponen Lengkap + Sistem Bawaan**
  - `Button`, `Toggle`, `Slider`, `Dropdown` (Single/Multi/Search), `Input`, `Keybind` (otomatis tersembunyi di Mobile), `ColorPicker` (HSV + Hex/RGB), `Paragraph`, `Divider`, dan **`IconGrid`** (`3×4` scrollable rasio 1:1 untuk AssetId, WindUI Icons, & Live Player Avatar List).
  - **Config Manager** (Save/Load/Overwrite/Delete/Autoload JSON di Executor FS & simulasi Studio), **Global Search**, **Settings Panel**, **Toast Notification**, dan **Popup Konfirmasi Unload UI**.
- **WindUI Lucide Icons**: Mendukung `Footagesus/Icons` + 54 ikon Lucide terverifikasi tertanam langsung (*offline & Studio safe*).

---

## Instalasi & Quick Start

### 1. Executor (`loadstring`)
Upload file bundle final [`dist/KurooUI_V3.lua`](dist/KurooUI_V3.lua) ke GitHub / host pilihanmu, lalu muat dengan:

```lua
local KurooUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/KurooNeko874/KurooUI-V3/main/dist/KurooUI_V3.lua"))()
```

### 2. Roblox Studio (`require`)
Salin folder `src/` ke `ReplicatedStorage` sebagai `ModuleScript` bernama `KurooUI_V3`, lalu panggil dari `LocalScript`:

```lua
local KurooUI = require(game:GetService("ReplicatedStorage"):WaitForChild("KurooUI_V3"))
```

### Contoh Singkat

```lua
local Window = KurooUI:CreateWindow({
	Title = "KurooHUB",
	ToggleKey = Enum.KeyCode.K,     -- Tombol buka/tutup di PC (otomatis disembunyikan di Mobile)
	Theme = "Kuroo Red",            -- Pilihan: "Kuroo Red", "Sakura Blossom", "New Year 2027", "Kuroo Indigo", "Emerald Obsidian", "Amber Carbon"
	Opacity = 0.92,                 -- Opacity background kaca (0.20 - 1.00)
	Watermark = true,               -- Mini FPS/Ping watermark (default true)
	SoundEnabled = true,            -- Efek suara UI (default true)
	MatrixEnabled = true,           -- Animasi CMatrix background (default true)
	ConfigFolder = "KurooHUB_Cfg",
	MobileButton = {
		Enabled = true,
		ShowOnPC = false,           -- Sembunyikan tombol melayang di PC secara default
		Icon = "menu",
	},
})

local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local FarmSec = MainTab:AddSection({ Title = "Auto Farm" })

FarmSec:AddToggle({
	Title = "Auto Farm",
	Flag = "AutoFarm",
	Default = false,
	Callback = function(state)
		print("Auto Farm:", state)
	end,
})

Window:LoadAutoloadConfig()
```

---

## Referensi API

### Window

```lua
local Window = KurooUI:CreateWindow(config)
```

| Method | Keterangan |
| :--- | :--- |
| `Window:AddTab({ Title, Icon })` | Menambahkan tab normal (otomatis masuk grup **`NORMAL`**). |
| `Window:Premium({ Title, Icon })` | Menambahkan tab VIP kaca ungu 100% + shimmer (otomatis masuk grup **`PREMIUM`**). Alias: `Window:AddPremiumTab(...)`. |
| `Window:Special({ Title, Icon })` | Menambahkan tab kaca kuning emas 24K 100% + shimmer (otomatis masuk grup **`SPECIAL`**). Alias: `Window:AddSpecialTab(...)`. |
| `Window:SetTitle(newTitle)` | Mengubah judul hub di Left Dock secara dinamis. |
| `Window:SetTheme(themeName)` | Mengganti tema secara live (menerima nama tema atau alias seperti `"Sakura"`, `"2027"`, `"Red"`). |
| `Window:RegisterTheme(name, palette)` | Mendaftarkan tema kustom baru. |
| `Window:SetOpacity(0.20 .. 1.00)` | Mengatur opacity latar belakang kaca dock & watermark secara real-time. |
| `Window:SetWatermarkEnabled(bool)` | Menampilkan / menyembunyikan Mini FPS Watermark. |
| `Window:SetMatrixEnabled(bool)` | Menyalakan / mematikan animasi CMatrix background. |
| `Window:SetVisible(bool)` / `Window:Toggle()` | Membuka / menyembunyikan Tri-Dock UI. |
| `Window:Notify({ Title, Content, Duration, Type })` | Menampilkan toast notifikasi (`Type`: `"Info"`, `"Success"`, `"Warning"`, `"Error"`). |
| `Window:ResetAllToggles(silent)` | Mematikan semua Toggle secara visual + state. |
| `Window:ResetAll(silent)` | Mengembalikan semua komponen ke nilai default. |
| `Window:SaveConfig(name)` / `LoadConfig(name)` / `LoadAutoloadConfig()` | Menyimpan & memuat konfigurasi JSON (termasuk Flags, Theme, Keybind, SFX, CMatrix, Watermark, dan Opacity). |
| `Window:Destroy()` | Menghapus UI dan memutus seluruh koneksi secara bersih tanpa memory leak. |

---

### Section

```lua
local Sec = Tab:AddSection({ Title = "Combat" })
```

Setiap komponen yang dibuat pada `Sec` secara otomatis mengikuti tema global — atau terkunci **ungu murni** di dalam `Window:Premium(...)` dan **emas murni** di dalam `Window:Special(...)`.

---

### 10 Komponen UI

#### 1. Button
```lua
Sec:AddButton({
	Title = "Teleport",
	Description = "Pindah ke lokasi target.",
	Icon = "compass", -- opsional
	Callback = function() end,
})
```

#### 2. Toggle
```lua
local tog = Sec:AddToggle({
	Title = "Kill Aura",
	Description = "Serang musuh otomatis.",
	Flag = "KillAura",
	Default = false,
	Callback = function(state) end,
})
-- Method: tog:Get(), tog:Set(bool, silent), tog:Reset(silent)
```

#### 3. Slider
```lua
local spd = Sec:AddSlider({
	Title = "WalkSpeed",
	Description = "Kecepatan jalan karakter.",
	Flag = "WalkSpeed",
	Min = 16,
	Max = 120,
	Default = 16,
	Increment = 1,
	Suffix = " ws",
	Callback = function(value) end,
})
-- Method: spd:Get(), spd:Set(num, silent), spd:Reset(silent)
```

#### 4. Dropdown (Single / Multi / Searchable)
```lua
local dd = Sec:AddDropdown({
	Title = "Target Weapon",
	Flag = "Weapon",
	Options = { "Katana", "Scythe", "Melee" },
	Default = "Katana", -- atau table { "Katana", "Melee" } jika Multi = true
	Multi = false,
	Searchable = true,
	Callback = function(selected) end,
})
-- Method: dd:Get(), dd:Set(val, silent), dd:Refresh(newOptions, keepSelection), dd:Reset(silent)
```

#### 5. Input
```lua
local inp = Sec:AddInput({
	Title = "Custom Target",
	Flag = "TargetName",
	Placeholder = "Masukkan nama...",
	Default = "",
	Numeric = false,
	Callback = function(text, enterPressed) end,
})
-- Method: inp:Get(), inp:Set(text, silent), inp:Reset(silent)
```

#### 6. Keybind *(Otomatis Disembunyikan & Dinonaktifkan di Mobile)*
```lua
local kb = Sec:AddKeybind({
	Title = "Quick Farm",
	Flag = "FarmKey",
	Default = Enum.KeyCode.F,
	Mode = "Toggle", -- "Toggle" | "Hold" | "Always"
	Callback = function(active) end,
})
-- Method: kb:Get(), kb:GetState(), kb:Set(keyCode, silent), kb:Reset(silent)
```

#### 7. ColorPicker
```lua
local cp = Sec:AddColorPicker({
	Title = "ESP Color",
	Flag = "EspColor",
	Default = Color3.fromRGB(225, 29, 72),
	Callback = function(color3) end,
})
-- Method: cp:Get(), cp:Set(color3, silent), cp:Reset(silent)
```

#### 8. Paragraph
```lua
local p = Sec:AddParagraph({
	Title = "Informasi",
	Content = "Teks panjang otomatis wrap.",
})
-- Method: p:SetTitle(str), p:SetContent(str)
```

#### 9. Divider
```lua
Sec:AddDivider("Farming Controls") -- atau tanpa teks: Sec:AddDivider()
```

#### 10. IconGrid (`3 × 4` Scrollable 1:1 dalam Solid Frame)
Menampilkan kotak ikon rasio **1:1** (3 kolom ke samping, maksimal 4 baris terlihat & otomatis bisa di-scroll jika > 12 item). Klik lagi kotak yang sedang aktif untuk membatalkan pilihan (*unselect*).

**A. Tombol Asset ID / WindUI Icon / Avatar UserId**
```lua
local grid = Sec:AddIconGrid({
	Title = "Quick Actions",
	Description = "Pilih aksi cepat.",
	Columns = 3,       -- default 3 kotak ke samping
	MaxRows = 4,       -- default maks 4 baris terlihat sebelum scroll
	Selectable = true, -- klik lagi = unselect
	Multi = false,
	Items = {
		{ Title = "Sword", Image = "rbxassetid://81872698913435" },
		{ Title = "Shield", Image = 110987169760162 }, -- angka AssetId langsung
		{ Title = "Roblox", UserId = 1 },              -- avatar headshot by UserId
		{ Title = "Spark", Icon = "flame" },           -- WindUI Lucide icon
	},
	Callback = function(item, isSelected)
		print(item.Title, isSelected)
	end,
})

-- Method dinamis:
-- grid:AddItem({ Title = "...", Image = "rbxassetid://..." })
-- grid:SetItems({ ... })
-- grid:RemoveItem("Sword")
-- grid:Clear()
-- grid:GetSelected()
-- grid:ClearSelection()
```

**B. Live Player Avatar List (Auto-Refresh & Terhubung dengan Tombol di Atasnya)**
```lua
local playerGrid

Sec:AddButton({
	Title = "Teleport ke Target",
	Callback = function()
		local chosen = playerGrid:GetSelected()
		if not chosen or not chosen.Player then
			KurooUI:Notify({ Title = "Info", Content = "Pilih player dulu di bawah!", Type = "Warning" })
			return
		end
		print("Teleport ke:", chosen.Player.DisplayName)
	end,
})

playerGrid = Sec:AddIconGrid({
	Title = "Server Players",
	Flag = "TargetPlayer",
	PlayerList = true,        -- otomatis isi avatar & DisplayName semua player di server
	IncludeLocalPlayer = true,
	AutoRefresh = true,       -- otomatis sinkron saat player join / leave
	Selectable = true,
})
```

---

## Tema Bawaan

| Nama Tema | Alias | Karakteristik |
| :--- | :--- | :--- |
| `Kuroo Red` *(Default)* | `"Red"`, `"Crimson"` | Kaca merah crimson-to-dark + Neon Crimson CMatrix |
| `Sakura Blossom` | `"Sakura"`, `"Pink"` | Kaca sakura pink-to-dark + Neon Sakura Pink CMatrix |
| `New Year 2027` *(Special)* | `"2027"`, `"New Year"` | Midnight Sky Navy + Champagne Gold + tumpukan salju 3D atas + salju turun + kembang api + CMatrix `2 0 2 7 ★` |
| `Kuroo Indigo` | `"Kuroo Dark"` | Kaca biru indigo gelap + Electric Indigo CMatrix |
| `Emerald Obsidian` | — | Kaca zamrud gelap + Cyber Neon Green CMatrix |
| `Amber Carbon` | — | Kaca karbon emas hangat + Neon Gold CMatrix |

---

## Panduan Desain & Pengembangan (Developer & AI)

Ingin menambah komponen baru, memperluas tema, atau meminta bantuan AI untuk memodifikasi **KurooUI V3** tanpa merusak gaya visualnya? Baca aturan desain lengkap di:

- **[`DESIGN_GUIDELINES.md`](./DESIGN_GUIDELINES.md)** — Aturan visual 3D Glassmorphism, font `SpecialElite`, isolasi tema `Premium`/`Special`, responsif PC/Mobile, serta template membuat komponen baru.
- **[`AGENTS.md`](./AGENTS.md)** — Ringkasan aturan otomatis yang langsung dibaca oleh AI coding assistant saat membuka repo ini.

---

## Build dari Source (`src/` → `dist/KurooUI_V3.lua`)

Jika kamu memodifikasi file modular di folder `src/`, jalankan bundler PowerShell berikut untuk membangun ulang file single-file:

```powershell
powershell -ExecutionPolicy Bypass -File ".\tools\build.ps1"
```

Hasil build otomatis tersimpan di [`dist/KurooUI_V3.lua`](dist/KurooUI_V3.lua) (100% murni library tanpa script demo).
