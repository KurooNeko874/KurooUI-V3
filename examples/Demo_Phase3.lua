-- KurooUI V3 | examples/Demo_Phase3.lua
-- Phase 3 Demo: ColorPicker, Paragraph, Divider, Notification/Toast + Live Reset Slider & Reset All Toggles

local KurooUI = require(game:GetService("ReplicatedStorage"):WaitForChild("KurooUI_V3"))

local Window = KurooUI:CreateWindow({
	Title = "KurooUI",
	Subtitle = "V3.0 Phase 3",
	ToggleKey = Enum.KeyCode.K,
	Theme = "Kuroo Dark",
	IconPack = "lucide",
	MobileButton = { Enabled = true, Icon = "menu" },
})

local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local VisualTab = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local PlayerTab = Window:AddTab({ Title = "Player", Icon = "user" })
local MiscTab = Window:AddTab({ Title = "Misc", Icon = "sparkles" })

-- ============================================================
-- MAIN -> Showcase (Paragraph, Divider, ColorPicker, Reset & Notify)
-- ============================================================
local ExtraSec = MainTab:AddSection({ Title = "Extra UI" })
local FarmSec = MainTab:AddSection({ Title = "Auto Farm" })

local statusPara = ExtraSec:AddParagraph({
	Title = "KurooUI V3 — Tahap 3 Aktif",
	Content = "ColorPicker (HSV + Hex), Paragraph auto-wrap, Divider, dan Toast Notification di bagian atas tengah layar kini siap digunakan!",
})

ExtraSec:AddDivider("Color & Visual")

local espColor = ExtraSec:AddColorPicker({
	Title = "ESP Highlight Color",
	Description = "Klik kotak warna untuk membuka HSV & Hex picker.",
	Flag = "ESPColor",
	Default = Color3.fromRGB(99, 102, 241),
	Callback = function(col)
		statusPara:SetDesc(string.format("Warna dipilih: RGB(%d, %d, %d)",
			math.floor(col.R * 255 + 0.5),
			math.floor(col.G * 255 + 0.5),
			math.floor(col.B * 255 + 0.5)
		))
	end,
})

ExtraSec:AddDivider("Reset & Sync Demo")

local speedSlider = ExtraSec:AddSlider({
	Title = "WalkSpeed",
	Description = "Coba geser lalu klik Reset Slider di bawah — posisi knob ikut kembali!",
	Flag = "WalkSpeed",
	Min = 16, Max = 100, Default = 16, Increment = 1, Suffix = " ws",
	Callback = function(spd)
		local lp = game:GetService("Players").LocalPlayer
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = spd end
	end,
})

ExtraSec:AddToggle({ Title = "Auto Farm", Flag = "AutoFarm", Default = true })
ExtraSec:AddToggle({ Title = "Kill Aura", Flag = "KillAura", Default = true })

ExtraSec:AddButton({
	Title = "Reset Slider WalkSpeed",
	Description = "Mengembalikan slider + knob ke nilai default (16 ws).",
	Callback = function()
		speedSlider:Reset()
		KurooUI:Notify({ Title = "Slider Reset", Content = "WalkSpeed dikembalikan ke 16 ws (visual + kode sinkron).", Duration = 3, Type = "Info" })
	end,
})

ExtraSec:AddButton({
	Title = "Matikan Semua Toggle",
	Description = "Mematikan semua Toggle (switch visual ikut bergeser ke OFF).",
	Callback = function()
		Window:ResetAllToggles()
		KurooUI:Notify({ Title = "All Toggles OFF", Content = "Semua toggle berhasil dimatikan!", Duration = 3, Type = "Warning" })
	end,
})

ExtraSec:AddDivider("Toast Notifications")

ExtraSec:AddButton({
	Title = "Test Success Toast",
	Callback = function()
		KurooUI:Notify({ Title = "Berhasil!", Content = "Config berhasil disimpan ke storage.", Duration = 3.5, Type = "Success" })
	end,
})

ExtraSec:AddButton({
	Title = "Test Error Toast",
	Callback = function()
		KurooUI:Notify({ Title = "Gagal Memuat", Content = "File config tidak ditemukan.", Duration = 3.5, Type = "Error" })
	end,
})

-- Farm Section
FarmSec:AddToggle({ Title = "Auto Farm Level", Flag = "FarmLevel", Default = false })
FarmSec:AddDropdown({ Title = "Target Weapon", Flag = "Weapon", Options = { "Katana", "Dual Blade", "Scythe" }, Default = "Katana" })

-- Visuals Tab
local EspSec = VisualTab:AddSection({ Title = "ESP" })
EspSec:AddToggle({ Title = "Player Box ESP", Flag = "BoxESP", Default = true })
EspSec:AddColorPicker({ Title = "Enemy Color", Flag = "EnemyColor", Default = Color3.fromRGB(239, 68, 68) })
EspSec:AddColorPicker({ Title = "Team Color", Flag = "TeamColor", Default = Color3.fromRGB(34, 197, 94) })

-- Player Tab
local MoveSec = PlayerTab:AddSection({ Title = "Movement" })
MoveSec:AddInput({ Title = "Custom JumpPower", Numeric = true, Default = "50" })
MoveSec:AddKeybind({ Title = "Fly Keybind", Default = Enum.KeyCode.G, Mode = "Toggle" })

-- Misc Tab
local InfoSec = MiscTab:AddSection({ Title = "About" })
InfoSec:AddParagraph({ Title = "KurooUI V3", Content = "Tri-Dock Glassmorphism UI Library untuk PC & Mobile." })
InfoSec:AddButton({
	Title = "Reset Semua Komponen ke Default",
	Callback = function()
		Window:ResetAll()
		espColor:Reset()
		KurooUI:Notify({ Title = "Full Reset", Content = "Semua komponen dikembalikan ke nilai default.", Duration = 3, Type = "Success" })
	end,
})

-- Welcome notification on startup
KurooUI:Notify({
	Title = "KurooUI V3 Loaded",
	Content = "Tahap 3 siap dicoba! Klik toast ini untuk menutup lebih cepat.",
	Duration = 5,
	Type = "Success",
})
