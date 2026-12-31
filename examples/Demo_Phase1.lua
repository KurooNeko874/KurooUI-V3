-- KurooUI V3 | examples/Demo_Phase1.lua
-- Phase 1 test script: Tri-Dock Shell (Left Dock Tabs, Right Panel Section Bar + Content, Bottom Utility Bar)

local KurooUI = require(game:GetService("ReplicatedStorage"):WaitForChild("KurooUI_V3"))

local Window = KurooUI:CreateWindow({
	Title = "KurooUI",
	Subtitle = "V3.0 Glass",
	ToggleKey = Enum.KeyCode.RightControl,
	Theme = "Kuroo Dark",
	IconPack = "lucide",
	MobileButton = {
		Enabled = true,
		Icon = "menu",
	},
})

-- Left Dock Tabs (with WindUI icons)
local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local CombatTab = Window:AddTab({ Title = "Combat", Icon = "swords" })
local VisualTab = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local PlayerTab = Window:AddTab({ Title = "Player", Icon = "user" })
local TeleportTab = Window:AddTab({ Title = "Teleport", Icon = "compass" })
local MiscTab = Window:AddTab({ Title = "Misc", Icon = "sparkles" })

-- Right Panel Sections for Main Tab (clean text-only pills)
local FarmSec = MainTab:AddSection({ Title = "Auto Farm" })
local QuestSec = MainTab:AddSection({ Title = "Quests" })
local BossSec = MainTab:AddSection({ Title = "Bosses" })

FarmSec:AddInfoCard("Auto Farm Section", "Area ini adalah isi dari Section 'Auto Farm'. Pada Tahap 2, Toggle, Slider, Dropdown, dan Button akan tampil di sini.")
FarmSec:AddInfoCard("Tri-Dock Layout Aktif", "Bagian tengah layar tetap 100% terbuka supaya gameplay dan karakter selalu terlihat jelas.")
FarmSec:AddInfoCard("Bottom Utility Bar", "Coba klik tombol palet di bawah untuk ganti tema secara live, atau tombol merah untuk menyembunyikan UI!")

QuestSec:AddInfoCard("Quests Section", "Berpindah section memakai animasi Smooth & Snappy (+8px slide-in halus).")
BossSec:AddInfoCard("Bosses Section", "Semua tombol section di atas kanan bisa di-scroll horizontal kalau jumlahnya banyak.")

-- Right Panel Sections for Combat Tab
local AimSec = CombatTab:AddSection({ Title = "Aimbot" })
local AuraSec = CombatTab:AddSection({ Title = "Kill Aura" })
AimSec:AddInfoCard("Combat — Aimbot", "Isi section Combat → Aimbot siap diisi komponen di Tahap 2.")
AuraSec:AddInfoCard("Combat — Kill Aura", "Isi section Combat → Kill Aura siap diisi komponen di Tahap 2.")

-- Visuals Tab
local EspSec = VisualTab:AddSection({ Title = "ESP" })
local WorldSec = VisualTab:AddSection({ Title = "World" })
EspSec:AddInfoCard("Visuals — ESP", "Preview tab Visuals → ESP.")
WorldSec:AddInfoCard("Visuals — World", "Preview tab Visuals → World.")

-- Player Tab
local MoveSec = PlayerTab:AddSection({ Title = "Movement" })
MoveSec:AddInfoCard("Player — Movement", "WalkSpeed, JumpPower, Fly, dan Noclip akan ditaruh di sini.")

-- Teleport Tab
local IslandSec = TeleportTab:AddSection({ Title = "Islands" })
IslandSec:AddInfoCard("Teleport — Islands", "Daftar lokasi teleport.")

-- Misc Tab
local ServerSec = MiscTab:AddSection({ Title = "Server" })
ServerSec:AddInfoCard("Misc — Server", "Rejoin, Server Hop, Anti-AFK, dan utilitas lainnya.")
