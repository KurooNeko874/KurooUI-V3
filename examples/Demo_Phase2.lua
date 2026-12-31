-- KurooUI V3 | examples/Demo_Phase2.lua
-- Phase 2 Demo: Testing all 6 Core Components (Button, Toggle, Slider, Dropdown, Input, Keybind)

local KurooUI = require(game:GetService("ReplicatedStorage"):WaitForChild("KurooUI_V3"))

local Window = KurooUI:CreateWindow({
	Title = "KurooUI",
	Subtitle = "V3.0 Phase 2",
	ToggleKey = Enum.KeyCode.RightControl,
	Theme = "Kuroo Dark",
	IconPack = "lucide",
	MobileButton = {
		Enabled = true,
		Icon = "menu",
	},
})

-- Tabs
local MainTab = Window:AddTab({ Title = "Main", Icon = "home" })
local CombatTab = Window:AddTab({ Title = "Combat", Icon = "swords" })
local PlayerTab = Window:AddTab({ Title = "Player", Icon = "user" })
local MiscTab = Window:AddTab({ Title = "Misc", Icon = "sparkles" })

-- ============================================================
-- MAIN -> Auto Farm Section (All 6 Core Components)
-- ============================================================
local FarmSec = MainTab:AddSection({ Title = "Auto Farm" })
local QuestSec = MainTab:AddSection({ Title = "Quests" })
local BossSec = MainTab:AddSection({ Title = "Bosses" })

FarmSec:AddToggle({
	Title = "Auto Farm Level",
	Description = "Otomatis menyerang NPC terdekat sesuai target.",
	Flag = "AutoFarmLevel",
	Default = true,
	Callback = function(state)
		print("[KurooUI] Auto Farm Level:", state)
	end,
})

FarmSec:AddSlider({
	Title = "Attack Distance",
	Description = "Jarak karakter saat menyerang target.",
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
	Description = "Pilih senjata utama untuk farming.",
	Flag = "TargetWeapon",
	Options = { "Katana", "Dual Blade", "Dark Scythe", "Combat Melee", "Fruit Power" },
	Default = "Katana",
	Searchable = true,
	Callback = function(selected)
		print("[KurooUI] Target Weapon:", selected)
	end,
})

FarmSec:AddDropdown({
	Title = "Auto Skills",
	Description = "Multi-select skill yang dipakai otomatis.",
	Flag = "AutoSkills",
	Options = { "Skill Z", "Skill X", "Skill C", "Skill V", "Skill F" },
	Default = { "Skill Z", "Skill X" },
	Multi = true,
	Callback = function(list)
		print("[KurooUI] Auto Skills:", table.concat(list, ", "))
	end,
})

FarmSec:AddInput({
	Title = "Webhook URL / Tag",
	Description = "Masukkan nama target atau custom note.",
	Flag = "CustomTag",
	Placeholder = "Contoh: Boss_01",
	Callback = function(text)
		print("[KurooUI] Input:", text)
	end,
})

FarmSec:AddKeybind({
	Title = "Quick Farm Toggle",
	Description = "Tekan tombol untuk menyalakan/mematikan farm.",
	Flag = "QuickFarmBind",
	Default = Enum.KeyCode.F,
	Mode = "Toggle",
	Callback = function(active)
		print("[KurooUI] Keybind triggered:", active)
	end,
})

FarmSec:AddButton({
	Title = "Teleport to Farm Area",
	Description = "Langsung pindah ke zona farming aktif.",
	Icon = "compass",
	Callback = function()
		print("[KurooUI] Button clicked: Teleport to Farm Area")
	end,
})

-- Quests & Bosses
QuestSec:AddToggle({ Title = "Auto Accept Quest", Flag = "AutoQuest", Default = false })
QuestSec:AddButton({ Title = "Claim All Completed Quests", Callback = function() print("Claimed!") end })
BossSec:AddDropdown({ Title = "Select Boss", Options = { "Red King", "Shadow Lord", "Frost Titan" }, Default = "Red King" })

-- ============================================================
-- COMBAT TAB
-- ============================================================
local AimSec = CombatTab:AddSection({ Title = "Aimbot" })
local AuraSec = CombatTab:AddSection({ Title = "Kill Aura" })

AimSec:AddToggle({ Title = "Enable Aimbot", Flag = "AimbotOn", Default = false })
AimSec:AddSlider({ Title = "FOV Radius", Flag = "AimbotFOV", Min = 30, Max = 360, Default = 120, Increment = 5, Suffix = " px" })
AimSec:AddKeybind({ Title = "Aimbot Hold Key", Flag = "AimbotKey", Default = Enum.UserInputType.MouseButton2, Mode = "Hold" })

AuraSec:AddToggle({ Title = "Kill Aura", Flag = "KillAura", Default = false })
AuraSec:AddSlider({ Title = "Aura Range", Flag = "AuraRange", Min = 5, Max = 40, Default = 18, Increment = 0.5, Suffix = " m" })

-- ============================================================
-- PLAYER TAB
-- ============================================================
local MoveSec = PlayerTab:AddSection({ Title = "Movement" })
MoveSec:AddSlider({
	Title = "WalkSpeed",
	Flag = "WalkSpeed",
	Min = 16,
	Max = 120,
	Default = 16,
	Increment = 1,
	Callback = function(spd)
		local lp = game:GetService("Players").LocalPlayer
		local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = spd
		end
	end,
})
MoveSec:AddInput({ Title = "Custom JumpPower", Numeric = true, Default = "50", Placeholder = "50" })

-- ============================================================
-- MISC TAB
-- ============================================================
local ServerSec = MiscTab:AddSection({ Title = "Server" })
ServerSec:AddButton({ Title = "Print All Flags", Description = "Cetak semua nilai Flag ke Output.", Callback = function()
	for k, v in pairs(Window.Flags) do
		print("Flag:", k, "=", v)
	end
end })
