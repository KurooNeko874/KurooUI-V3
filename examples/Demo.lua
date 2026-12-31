-- KurooUI V3.0.0 | examples/Demo.lua
-- Final Showcase: Red Default Glass Theme, Purple Shimmer Premium Tab, All 9 Components,
-- Drag-Scroll Tabs & Sections, Config Manager, Global Search, Settings, & PC/Mobile Smart Controls

-- Di Roblox Studio:
local KurooUI = require(game:GetService("ReplicatedStorage"):WaitForChild("KurooUI_V3"))
-- Di Executor (langsung muat dari repo resmi KurooUI-V3):
-- local KurooUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/KurooNeko874/KurooUI-V3/main/dist/KurooUI_V3.lua"))()

local Window = KurooUI:CreateWindow({
	Title = "KurooUI",
	Subtitle = "V3.0",
	ToggleKey = Enum.KeyCode.K, -- PC: tekan K untuk buka/tutup (otomatis disembunyikan di Mobile)
	Theme = "Kuroo Red", -- Default warna merah glassmorphism
	IconPack = "lucide",
	ConfigFolder = "KurooUI_V3_Configs",
	MobileButton = {
		Enabled = true,
		ShowOnPC = false, -- Khusus PC disembunyikan secara default (bisa dinyalakan lewat Settings)
		Icon = "menu",
	},
})

-- ============================================================
-- LEFT DOCK TABS (WindUI Lucide Icons + Special Purple Shimmer Premium Tab)
-- ============================================================
local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local PremiumTab = Window:Premium({ Title = "Premium", Icon = "crown" }) -- Ungu Kaca + Animasi Shimmer Kiri -> Kanan!
local SpecialTab = Window:Special({ Title = "Special", Icon = "star" }) -- Kuning Emas Kaca + Animasi Shimmer Kiri -> Kanan!
local CombatTab = Window:AddTab({ Title = "Combat", Icon = "swords" })
local VisualTab = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local PlayerTab = Window:AddTab({ Title = "Player", Icon = "user" })
local TeleportTab = Window:AddTab({ Title = "Teleport", Icon = "compass" })
local StatsTab = Window:AddTab({ Title = "Stats", Icon = "stats" })
local MiscTab = Window:AddTab({ Title = "Misc", Icon = "sparkles" })

-- ============================================================
-- 1. MAIN TAB (Multiple Sections — drag/wheel/swipe horizontal!)
-- ============================================================
local FarmSec = MainTab:AddSection({ Title = "Auto Farm" })
local GridSec = MainTab:AddSection({ Title = "Icon Grid" })
local QuestSec = MainTab:AddSection({ Title = "Quests" })
local BossSec = MainTab:AddSection({ Title = "Bosses" })
local RaidSec = MainTab:AddSection({ Title = "Raids" })
local ShopSec = MainTab:AddSection({ Title = "Auto Shop" })

FarmSec:AddDivider("Farming Controls")

FarmSec:AddToggle({
	Title = "Auto Farm Level",
	Description = "Otomatis mengalahkan musuh terdekat untuk XP.",
	Flag = "AutoFarmLevel",
	Default = true,
	Callback = function(state)
		print("[KurooUI] Auto Farm Level:", state)
	end,
})

local attackSlider = FarmSec:AddSlider({
	Title = "Attack Distance",
	Description = "Jarak serangan karakter terhadap target.",
	Flag = "AttackDistance",
	Min = 5,
	Max = 50,
	Default = 15,
	Increment = 1,
	Suffix = " studs",
	Callback = function(val)
		print("[KurooUI] Attack Distance:", val)
	end,
})

FarmSec:AddDropdown({
	Title = "Target Weapon",
	Flag = "TargetWeapon",
	Options = { "Katana", "Dual Blade", "Crimson Scythe", "Combat Melee", "Fruit Power" },
	Default = "Katana",
	Searchable = true,
	Callback = function(selected)
		print("[KurooUI] Weapon:", selected)
	end,
})

FarmSec:AddDropdown({
	Title = "Auto Skills",
	Flag = "AutoSkills",
	Options = { "Skill Z", "Skill X", "Skill C", "Skill V", "Skill F" },
	Default = { "Skill Z", "Skill X" },
	Multi = true,
})

FarmSec:AddColorPicker({
	Title = "ESP Highlight Color",
	Flag = "ESPColor",
	Default = Color3.fromHex("#E11D48"),
})

FarmSec:AddInput({
	Title = "Custom Target",
	Flag = "CustomTarget",
	Placeholder = "Boss_01",
})

FarmSec:AddKeybind({
	Title = "Quick Farm Keybind",
	Description = "Otomatis tersembunyi jika dijalankan di Mobile.",
	Flag = "QuickFarmBind",
	Default = Enum.KeyCode.F,
	Mode = "Toggle",
})

FarmSec:AddButton({
	Title = "Teleport to Farm Area",
	Callback = function()
		KurooUI:Notify({
			Title = "Teleported",
			Content = "Berhasil pindah ke zona farming aktif!",
			Duration = 3,
			Type = "Success",
		})
	end,
})

FarmSec:AddButton({
	Title = "Reset Attack Distance",
	Description = "Kembalikan slider ke 15 studs (posisi visual + kode sinkron).",
	Callback = function()
		attackSlider:Reset()
		KurooUI:Notify({ Title = "Slider Reset", Content = "Attack Distance kembali ke 15 studs.", Duration = 2.5, Type = "Info" })
	end,
})

-- ============================================================
-- ICON GRID SHOWCASE (3 Kotak ke Samping, Rasio 1:1, Memanjang ke Bawah)
-- ============================================================
GridSec:AddIconGrid({
	Title = "Daftar Player (Live Avatar 1:1)",
	Description = "Otomatis menampilkan avatar headshot & DisplayName player di server.",
	PlayerList = true,
	IncludeLocalPlayer = true,
	AutoRefresh = true,
	Selectable = true,
	Callback = function(item)
		if item.Player then
			KurooUI:Notify({
				Title = "Player Dipilih",
				Content = item.Player.DisplayName .. " (@" .. item.Player.Name .. ")",
				Duration = 2.5,
				Type = "Info",
			})
		end
	end,
})

GridSec:AddIconGrid({
	Title = "Quick Buttons (3x4 Scrollable 1:1)",
	Description = "Maksimal 3x4 terlihat (15 item -> bisa di-scroll!). Klik lagi kotak terpilih untuk unselect.",
	Columns = 3,
	MaxRows = 4,
	Selectable = true,
	Items = {
		{ Title = "Sword", Image = "rbxassetid://81872698913435" },
		{ Title = "Shield", Image = "rbxassetid://110987169760162" },
		{ Title = "Speed", Image = "rbxassetid://130551565616516" },
		{ Title = "Roblox", UserId = 1 },
		{ Title = "Builderman", UserId = 156 },
		{ Title = "Spark", Icon = "flame" },
		{ Title = "Crown", Icon = "crown" },
		{ Title = "Gem", Icon = "gem" },
		{ Title = "Rocket", Icon = "rocket" },
		{ Title = "Target", Icon = "crosshair" },
		{ Title = "Box", Icon = "box" },
		{ Title = "Compass", Icon = "compass" },
		{ Title = "Backpack", Icon = "backpack" },
		{ Title = "Shop", Icon = "shopping-cart" },
		{ Title = "Star", Icon = "star" },
	},
	Callback = function(item, selected)
		KurooUI:Notify({
			Title = selected and "Grid Dipilih" or "Grid Dibatalkan",
			Content = (selected and "Memilih: " or "Unselect: ") .. tostring(item.Title),
			Duration = 2.2,
			Type = selected and "Success" or "Info",
		})
	end,
})

QuestSec:AddParagraph({
	Title = "Auto Quest System",
	Content = "Bar tombol section di atas bisa digeser kiri/kanan pakai drag mouse, scroll wheel (PC), atau swipe jari (Mobile).",
})
QuestSec:AddToggle({ Title = "Auto Accept Quest", Flag = "AutoQuest", Default = false })
QuestSec:AddButton({ Title = "Claim All Quests", Callback = function() KurooUI:Notify({ Title = "Quests", Content = "Semua quest diklaim!", Type = "Success" }) end })

BossSec:AddDropdown({ Title = "Target Boss", Flag = "TargetBoss", Options = { "Crimson King", "Shadow Lord", "Void Titan" }, Default = "Crimson King" })
BossSec:AddToggle({ Title = "Auto Hop Boss", Flag = "AutoHopBoss", Default = false })

RaidSec:AddToggle({ Title = "Auto Join Raid", Flag = "AutoRaid", Default = false })
ShopSec:AddToggle({ Title = "Auto Buy Legendary", Flag = "AutoBuyLeg", Default = false })

-- ============================================================
-- 2. PREMIUM TAB (Purple Glass + Left-to-Right Shimmer Effect)
-- ============================================================
local VipSec = PremiumTab:AddSection({ Title = "VIP Exclusive" })
local ScriptSec = PremiumTab:AddSection({ Title = "Utilities" })

VipSec:AddParagraph({
	Title = "KurooUI Premium Access",
	Content = "Tab khusus yang dipanggil lewat Window:Premium({...}) dengan efek kaca ungu dan animasi shimmer melintas kiri ke kanan.",
})
VipSec:AddToggle({ Title = "Ultra Fast Attack", Description = "Kecepatan serangan mode VIP.", Flag = "VipFastAttack", Default = true })
VipSec:AddToggle({ Title = "Auto Mirage & Race V4", Flag = "VipMirage", Default = false })
VipSec:AddSlider({ Title = "Tween Fly Speed", Flag = "VipFlySpeed", Min = 100, Max = 500, Default = 300, Increment = 10, Suffix = " spd" })
VipSec:AddButton({
	Title = "Activate VIP Boost",
	Icon = "crown",
	Callback = function()
		KurooUI:Notify({ Title = "VIP Active", Content = "Mode Premium berhasil diaktifkan!", Duration = 3.5, Type = "Success" })
	end,
})

ScriptSec:AddToggle({ Title = "Anti-Ban Stealth Mode", Flag = "VipStealth", Default = true })
ScriptSec:AddButton({ Title = "Server Hop Low Player", Callback = function() KurooUI:Notify({ Title = "Server Hop", Content = "Mencari server sepi...", Type = "Info" }) end })

-- ============================================================
-- 3. OTHER TABS
-- ============================================================
local AimSec = CombatTab:AddSection({ Title = "Aimbot" })
local AuraSec = CombatTab:AddSection({ Title = "Kill Aura" })
AimSec:AddToggle({ Title = "Enable Aimbot", Flag = "AimbotOn", Default = false })
AimSec:AddSlider({ Title = "FOV Radius", Flag = "AimbotFOV", Min = 30, Max = 360, Default = 120, Increment = 5, Suffix = " px" })
AimSec:AddKeybind({ Title = "Aimbot Hold", Flag = "AimbotKey", Default = Enum.UserInputType.MouseButton2, Mode = "Hold" })
AuraSec:AddToggle({ Title = "Kill Aura", Flag = "KillAura", Default = false })

local EspSec = VisualTab:AddSection({ Title = "ESP" })
EspSec:AddToggle({ Title = "Player ESP", Flag = "PlayerESP", Default = true })
EspSec:AddColorPicker({ Title = "Enemy Color", Flag = "EnemyColor", Default = Color3.fromRGB(239, 68, 68) })
EspSec:AddColorPicker({ Title = "Ally Color", Flag = "AllyColor", Default = Color3.fromRGB(34, 197, 94) })

local MoveSec = PlayerTab:AddSection({ Title = "Movement" })
MoveSec:AddSlider({
	Title = "WalkSpeed",
	Flag = "WalkSpeed",
	Min = 16,
	Max = 120,
	Default = 16,
	Increment = 1,
	Suffix = " ws",
	Callback = function(spd)
		local lp = game:GetService("Players").LocalPlayer
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = spd end
	end,
})
MoveSec:AddInput({ Title = "JumpPower", Numeric = true, Default = "50", Flag = "JumpPower" })

local IslandSec = TeleportTab:AddSection({ Title = "Locations" })
IslandSec:AddDropdown({ Title = "Select Island", Options = { "Starter Island", "Crimson Castle", "Sky Citadel", "Dark Fortress" }, Default = "Crimson Castle" })

local StatSec = StatsTab:AddSection({ Title = "Auto Stats" })
StatSec:AddToggle({ Title = "Auto Melee", Flag = "StatMelee", Default = false })
StatSec:AddToggle({ Title = "Auto Sword", Flag = "StatSword", Default = false })

local InfoSec = MiscTab:AddSection({ Title = "System" })
InfoSec:AddParagraph({ Title = "KurooUI V3.0.0", Content = "Tri-Dock Dark Glassmorphism UI Library untuk PC & Mobile." })
InfoSec:AddButton({
	Title = "Matikan Semua Toggle",
	Callback = function()
		Window:ResetAllToggles()
		KurooUI:Notify({ Title = "Reset Toggles", Content = "Semua toggle berhasil dimatikan.", Duration = 3, Type = "Warning" })
	end,
})

-- ============================================================
-- SPECIAL GOLDEN TAB (100% Kuning Emas Kaca + Animasi Shimmer!)
-- ============================================================
local SpecMainSec = SpecialTab:AddSection({ Title = "Exclusive" })
local SpecEventSec = SpecialTab:AddSection({ Title = "Events" })

SpecMainSec:AddParagraph({
	Title = "Special Gold Edition",
	Content = "Tab khusus Window:Special() berwarna kaca kuning emas lengkap dengan animasi shimmer di Tab dan Right Panel!",
})
SpecMainSec:AddToggle({ Title = "Golden Aura Mode", Description = "Aktifkan efek aura emas eksklusif.", Flag = "SpecGoldenAura", Default = true })
SpecMainSec:AddSlider({ Title = "Gold Multiplier", Flag = "SpecGoldMult", Min = 1, Max = 10, Default = 5, Increment = 1, Suffix = "x" })
SpecMainSec:AddButton({
	Title = "Claim Special Reward",
	Description = "Klaim bonus spesial harian secara instan.",
	Callback = function()
		KurooUI:Notify({ Title = "Special Reward", Content = "Bonus emas berhasil diklaim!", Duration = 3, Type = "Success" })
	end,
})
SpecEventSec:AddToggle({ Title = "Auto Event Boss", Flag = "SpecEventBoss", Default = false })
SpecEventSec:AddDropdown({ Title = "Event Mode", Options = { "New Year 2027", "Golden Rush", "Boss Raid" }, Default = "New Year 2027" })

-- Auto-load config terakhir jika user mengaktifkan Autoload
Window:LoadAutoloadConfig()

KurooUI:Notify({
	Title = "KurooUI V3.0 Ready",
	Content = "Tekan [K] di PC untuk buka/tutup UI. Selamat mencoba!",
	Duration = 4.5,
	Type = "Success",
})
