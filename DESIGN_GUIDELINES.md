# KurooUI V3 — Design System & Engineering Guidelines

> **Panduan Resmi untuk Developer & AI Agent**
> Baca dokumen ini sebelum menambah komponen, panel, tema, atau memodifikasi tampilan **KurooUI V3**. Semua elemen baru **WAJIB** mengikuti aturan di bawah ini agar desain tetap 100% seragam, solid, dan tidak terlihat "beda sendiri".

---

## 1. Filosofi & Arsitektur Tri-Dock Split-HUD

KurooUI V3 menggunakan arsitektur **Tri-Dock Split-HUD** dengan **bagian tengah layar 100% terbuka untuk gameplay** (PC & Mobile):

1. **Left Dock (`LeftDock`, lebar 192px PC / 150–180px Mobile)**
   - **Header (50px)**: Hanya judul bebas custom (`Window.Title`), **TANPA kapsul versi / tahun** agar developer bebas memberi nama Hub mereka (`KurooHUB`, dll.).
   - **Scrollable Tab List (`TabList`)**: Drag mouse + scroll wheel (PC) & touch swipe (Mobile). Terbagi otomatis ke dalam **3 kategori berdasarkan `LayoutOrder`**:
     - `NORMAL` (`LayoutOrder = 0` header, tab `1..9999`)
     - `PREMIUM` (`LayoutOrder = 10000` header ungu, tab `10001..19999`)
     - `SPECIAL` (`LayoutOrder = 20000` header emas, tab `20001+`)
   - **User Profile Footer (60px bawah)**: Kartu kaca timbul 3D menampilkan avatar headshot player (`rbxthumb://` + `GetUserThumbnailAsync` fallback), status dot hijau, `DisplayName`, dan `@Username`.
2. **Bottom Center Utility Bar (`BottomUtilityBar`)**
   - Kapsul kaca timbul 3D kompak di tengah bawah layar.
   - **ATURAN KETAT**: **Pure Icon-Only** — **DILARANG** menambah teks, **DILARANG** menambah hover tooltip, dan **DILARANG** menambah API tombol kustom.
   - Hanya berisi 4 tombol tetap: **Settings** (`settings`), **Theme Switcher** (`palette`), **Global Search** (`search`), dan **Hide UI** (`eye-off`, warna merah crimson).
3. **Right Panel (`RightPanel`, lebar 344px PC / 260–315px Mobile)**
   - **Top Section Bar (50px)**: Pill tombol Section horizontal **text-only** (tanpa ikon), bisa di-drag mouse, wheel horizontal, & swipe jari.
   - **Content Holder**: `ScrollingFrame` isi Section dengan **Staggered Slide-In / Slide-Out** saat pindah Tab atau Section.
4. **Top-Center Mini Watermark (`KurooWatermark`)**
   - Kapsul kaca 3D mini berisi `FPS | Ping | Jam (HH:MM:SS)` **tanpa teks judul UI**.
   - **Default ON**, tetap tampil saat UI di-hide, bisa di-drag PC & Mobile, dan **WAJIB ter-clamp ketat** di dalam tepi layar aman (`CoreUISafeInsets`) agar tidak pernah keluar frame HP/PC.

---

## 2. Aturan Visual: 3D Embossed Glassmorphism ("Kaca Timbul")

### A. Dilarang Menggunakan Warna Polos Datar (*Flat*)
Semua panel utama, kartu komponen, tombol aksi, dan kapsul **WAJIB** menggunakan **`Utility.AddGlassBevel(frame, opts)`** dengan gradasi warna-ke-gelap (*vertical color-to-dark gradient*):
- **Dock Utama**: `SurfaceTop` → `SurfaceBottom` + `Utility.AddDockShadow(dock, 14)` (dengan `ClipsDescendants = false` pada dock).
- **Card / Komponen Normal**: `CardTop` → `CardBottom`, `State = "raised"` (cahaya tipis di atas + bayangan lembut di bawah).
- **Tab / Pill / Item Aktif atau Tertekan**: **`State = "pressed"`** (efek bevel **TERBALIK**: bayangan gelap di atas + kilauan cahaya aksen di tepi bawah + `Rotation = 270`), memakai gradasi `ActiveTop` → `ActiveBottom` atau `AccentTop` → `AccentBottom`.

### B. Aturan Teknis Kritis `UIGradient` pada `TextButton` (WAJIB!)
> **PERINGATAN ROBLOX ENGINE**: Jika `Utility.AddGlassBevel` dipasang pada sebuah `TextButton`, `UIGradient` di dalamnya akan **mengalikan (menggelapkan) properti `.Text` bawaan tombol**!
- **SOLUSI WAJIB**: Selalu set `Text = ""` pada `TextButton` yang memakai `AddGlassBevel`, lalu buat **`TextLabel` anak (*child*)** di dalamnya untuk menampilkan tulisan tombol agar warna teks tetap tajam 100%.

### C. Aturan `SkipInnerStrips = true`
- Selalu kirim `SkipInnerStrips = true` ke `Utility.AddGlassBevel` apabila container tersebut memiliki `UIPadding`, `UIListLayout`, atau `UIGridLayout` (supaya garis kilau internal tidak tergeser padding atau dianggap item layout).

### D. Aturan Framing Komponen Grid / Daftar Padat
- Komponen berbentuk grid seperti `IconGrid` **WAJIB** dibungkus dalam **2 lapis frame solid**:
  1. Outer Card (`CardTop` → `CardBottom`, `State = "raised"`, `BackgroundTransparency = 0.05`)
  2. Inner Recessed Well (`SurfacePrimary` → `SurfaceBottom`, `State = "pressed"`, `BackgroundTransparency = 0.08`)
  - Tujuannya agar CMatrix di background Right Panel tidak mengganggu keterbacaan kotak/avatar.
- **Tanpa Badge Berlebihan**: Jangan menempelkan pill badge teks di pojok kotak `IconGrid`.

---

## 3. Tipografi & Ikon

### A. Font Wajib
- **Seluruh teks UI** (judul, tab, section, label, tombol, deskripsi, input, toast, search, settings, watermark, modal):
  ```lua
  Font = Enum.Font.SpecialElite
  ```
- **Satu-satunya pengecualian**: Lapisan hujan karakter `Core/CMatrix.lua` **WAJIB tetap memakai `Enum.Font.Code`** (monospace) agar kolom vertikal tetap lurus.
- **Skala Ukuran Teks Standar**:
  - Header Hub Title: `18px`
  - Panel Overlay Title / Modal Title: `14–15px`
  - Tab Title / Component Title: `12–13px`
  - Section Pill / Button Label / Input: `11–12px`
  - Description / Subtext / Watermark: `10–11px`
  - Category Divider (`NORMAL`, `PREMIUM`, `SPECIAL`): `10px`

### B. Ikon & Karakter Aman
- Gunakan **hanya** `window.Icons:Create(parent, iconName, size, color)` (WindUI Lucide `ImageLabel` dengan 54 fallback `rbxassetid://` terverifikasi di `Core/Icons.lua`).
- Ikon hanya dipakai pada **Tab**, **Bottom Utility Bar**, **Mobile Toggle**, **Toast**, **Header Search/Settings**, **Modal Warning**, dan opsional pada `Button` / `IconGrid`. **Tombol Section di kanan atas harus tetap bersih tanpa ikon.**
- **DILARANG** memakai simbol Unicode yang tidak didukung font Roblox seperti `✦`, `✧`, `✺` (akan muncul kotak `▯`). Untuk glints/hiasan visual gunakan `Frame` geometris (misal kotak rotasi `45°`) atau karakter terverifikasi (`★`, `*`, `+`, `•`).

---

## 4. Sistem Tema & Isolasi Tab Khusus

### A. 6 Tema Global Bawaan (`Core/Theme.lua`)
Default adalah **`Kuroo Red`**. Semua tema memakai token warna seragam:
- `SurfacePrimary`, `SurfaceTop`, `SurfaceBottom`
- `SurfaceSecondary`, `CardTop`, `CardBottom`
- `SurfaceHover`, `SurfaceActive`, `ActiveTop`, `ActiveBottom`
- `Accent`, `AccentTop`, `AccentBottom`, `AccentSoft`
- `MatrixNeon` *(warna neon menyala untuk CMatrix)*
- `BorderSubtle`, `BorderActive`, `TextPrimary`, `TextSecondary`, `TextOnAccent`
- `Success`, `Warning`, `Danger`

Tema spesial **`New Year 2027`** menandai `IsNewYear2027 = true` untuk mengaktifkan `Core/NewYearFX.lua` (tumpukan salju 3D atas, salju turun, micro-fireworks, shimmer emas) & CMatrix mode `"newyear2027"` (`2 0 2 7 ★`).

### B. Aturan Isolasi Tema Tab `Premium` & `Special` (WAJIB!)
- Setiap komponen di dalam `Section` **WAJIB** mengambil tema via:
  ```lua
  local theme = section:GetTheme()
  ```
  **JANGAN** langsung memakai `window.Theme` di dalam komponen `src/Components/*`!
- Dengan `section:GetTheme()`:
  - Komponen di tab biasa otomatis mengikuti tema global dan ikut berubah live lewat `theme:OnChanged(...)`.
  - Komponen di `Window:Premium(...)` otomatis terkunci **100% kaca ungu murni** (beserta Right Panel ungu shimmer & CMatrix neon ungu `#E040FB`).
  - Komponen di `Window:Special(...)` otomatis terkunci **100% kaca kuning emas 24K murni** (beserta Right Panel emas shimmer & CMatrix neon emas `#FFE600`).
- Jika membuat overlay global (seperti Search / Settings), selalu daftarkan pembaruan bevel, warna teks, dan ikon di dalam `theme:OnChanged(...)` agar tidak pernah ada warna tema lama yang tertinggal!

---

## 5. Animasi, Suara (SFX) & Manajemen Memori

- **Animasi**: Selalu gunakan preset dari `window.Animator:Tween(instance, props, presetName)` (`OpenDock`, `CloseDock`, `TabSwitch`, `SectionSwitch`, `Hover`, `Press`, `Toggle`, `Dropdown`, `Toast`, `StaggerIn`, `StaggerOut`).
- **Staggered Slide**: Setiap komponen baru yang dipanggil dari `Section:Add...` **WAJIB** mengembalikan `self:_registerCard(obj)` agar dibungkus `Slot` *AutomaticSize* dan otomatis mendapat efek Staggered Slide-In / Slide-Out saat pindah Tab & Section.
- **SFX**: Panggil `if window.Sound then window.Sound:Play("Click") end` (atau `"ToggleOn"`, `"ToggleOff"`, `"Tab"`, `"Section"`, `"Notify"`, `"Open"`, `"Close"`). Jangan membuat `Sound` baru sembarangan di luar `Core/Sound.lua`.
- **Zero Memory Leak**: Setiap `RBXScriptConnection` **WAJIB** didaftarkan via `window.Signals:Connect(signal, fn)`. Saat `Window:Destroy()` dipanggil, semua koneksi dan `ScreenGui` otomatis dibersihkan 100%.

---

## 6. Aturan Responsif PC & Mobile

1. `ScreenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets` untuk menghindari Dynamic Island & Roblox Topbar.
2. Semua perhitungan ukuran/drag/canvas di dalam `ScreenGui` **WAJIB** memperhitungkan `local sc = (window.UIScale and window.UIScale.Scale > 0) and window.UIScale.Scale or 1` (`logical = physical / sc`).
3. Komponen yang bisa digeser/drag di dalam `ScrollingFrame` (seperti Slider, ColorPicker, Opacity Slider) **WAJIB** mengunci scroll induk (`scrollFrame.ScrollingEnabled = false`) saat `InputBegan` dan mengembalikannya (`true`) saat `InputEnded`.
4. Semua overlay yang bisa di-drag (`MobileToggle`, `Watermark`) **WAJIB** di-clamp agar tidak bisa melewati tepi frame layar.
5. Semua komponen Keybind **WAJIB** otomatis disembunyikan dan dinonaktifkan ketika `window:IsMobile()` bernilai `true`.

---

## 7. Template & Checklist Menambah Komponen Baru

Jika kamu (atau AI agent lain) ingin menambahkan komponen baru, misalnya `src/Components/MyComponent.lua`:

```lua
-- KurooUI V3 | Components/MyComponent.lua
local MyComponent = {}
MyComponent.__index = MyComponent

function MyComponent.new(section, config)
	config = config or {}
	local window = section.Window
	local util = window.Utility
	local theme = section:GetTheme() -- WAJIB section:GetTheme(), JANGAN window.Theme!
	local anim = window.Animator
	local signals = window.Signals

	local self = setmetatable({
		Section = section,
		Window = window,
		Theme = theme,
		Title = config.Title or "Component",
		Flag = config.Flag,
	}, MyComponent)

	local frame = util.Create("Frame", {
		Name = "MyComp_" .. self.Title,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = theme:Get("CardTransparency"),
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = section.Content,
	})
	util.AddCorner(frame, 9)
	util.AddPadding(frame, 8, 10, 8, 10)

	local bevel = util.AddGlassBevel(frame, {
		TopColor = theme:Get("CardTop"),
		BottomColor = theme:Get("CardBottom"),
		LightColor = theme:Get("BorderSubtle"),
		State = "raised",
		Thickness = 1.15,
		SkipInnerStrips = true,
	})

	local titleLbl = util.Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = self.Title,
		Font = Enum.Font.SpecialElite, -- WAJIB SpecialElite
		TextSize = 12,
		TextColor3 = theme:Get("TextPrimary"),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
		Parent = frame,
	})
	theme:Bind(titleLbl, "TextColor3", "TextPrimary")

	theme:OnChanged(function(_, pal)
		bevel:SetGradient(pal.CardTop, pal.CardBottom)
		bevel:SetState("raised", pal.BorderSubtle)
	end)

	self.Frame = frame
	self.Bevel = bevel

	-- Daftarkan ke Global Search & Flag System
	window:RegisterElement({
		Type = "MyComponent",
		Title = self.Title,
		Tab = section.Tab,
		Section = section,
		Frame = frame,
		Flag = self.Flag,
		Object = self,
	})

	return self
end

return MyComponent
```

### Checklist Wajib Setelah Membuat / Mengubah Modul
1. Tambahkan method pembuatnya di `src/Layout/Section.lua` memakai `self:_registerCard(...)`.
2. Daftarkan `require(...)` di `src/init.lua`.
3. Tambahkan path modul ke `$ModuleOrder` & `Deps` di `tools/build.ps1`.
4. Jalankan `powershell -ExecutionPolicy Bypass -File ".\tools\build.ps1"` untuk membangun ulang `dist/KurooUI_V3.lua`.
5. **DILARANG** memasukkan kode demo/script game (`examples/Demo.lua`) ke dalam `src/` maupun `dist/KurooUI_V3.lua` — jaga library 100% bersih dan modular.
6. Uji di Roblox Studio (PC & Mobile, cek 0 error di Output, cek ganti tema live, cek tab `Premium` & `Special`).
