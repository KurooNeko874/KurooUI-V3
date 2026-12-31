# KurooUI V3 | tools/build.ps1
# Bundles modular src/ Lua files into a single standalone dist/KurooUI_V3.lua

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$SrcDir = Join-Path $RootDir "src"
$DistDir = Join-Path $RootDir "dist"
$OutFile = Join-Path $DistDir "KurooUI_V3.lua"

if (-not (Test-Path $DistDir)) {
    New-Item -ItemType Directory -Path $DistDir -Force | Out-Null
}

$ModuleOrder = @(
    "Core/Signals.lua",
    "Core/Utility.lua",
    "Core/Animator.lua",
    "Core/Theme.lua",
    "Core/Icons.lua",
    "Core/Sound.lua",
    "Core/CMatrix.lua",
    "Core/NewYearFX.lua",
    "Components/Button.lua",
    "Components/Toggle.lua",
    "Components/Slider.lua",
    "Components/Dropdown.lua",
    "Components/Input.lua",
    "Components/Keybind.lua",
    "Components/ColorPicker.lua",
    "Components/Paragraph.lua",
    "Components/Divider.lua",
    "Components/IconGrid.lua",
    "Systems/Notification.lua",
    "Systems/Watermark.lua",
    "Systems/ConfigManager.lua",
    "Systems/SearchPanel.lua",
    "Systems/SettingsPanel.lua",
    "Layout/Section.lua",
    "Layout/Tab.lua",
    "Layout/BottomBar.lua",
    "Layout/MobileToggle.lua",
    "Layout/Window.lua"
)

$sb = New-Object System.Text.StringBuilder

[void]$sb.AppendLine("--[[")
[void]$sb.AppendLine("    KurooUI V3 (Tri-Dock Glassmorphism Edition)")
[void]$sb.AppendLine("    Built from scratch | PC & Mobile Roblox Luau UI Library")
[void]$sb.AppendLine("    Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
[void]$sb.AppendLine("]]")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("local __KUROO_MODULES = {}")
[void]$sb.AppendLine("local __KUROO_CACHE = {}")
[void]$sb.AppendLine("local function __require(name)")
[void]$sb.AppendLine("    if __KUROO_CACHE[name] == nil then")
[void]$sb.AppendLine("        __KUROO_CACHE[name] = __KUROO_MODULES[name]()")
[void]$sb.AppendLine("    end")
[void]$sb.AppendLine("    return __KUROO_CACHE[name]")
[void]$sb.AppendLine("end")
[void]$sb.AppendLine("")

foreach ($relPath in $ModuleOrder) {
    $fullPath = Join-Path $SrcDir ($relPath -replace "/", "\")
    if (Test-Path $fullPath) {
        $modName = ($relPath -replace "\.lua$", "")
        $content = Get-Content -Path $fullPath -Raw -Encoding UTF8
        [void]$sb.AppendLine("-- ============================================================")
        [void]$sb.AppendLine("-- MODULE: $modName")
        [void]$sb.AppendLine("-- ============================================================")
        [void]$sb.AppendLine("__KUROO_MODULES[`"$modName`"] = function()")
        [void]$sb.AppendLine($content.TrimEnd())
        [void]$sb.AppendLine("end")
        [void]$sb.AppendLine("")
    }
}

[void]$sb.AppendLine("-- ============================================================")
[void]$sb.AppendLine("-- ENTRY POINT")
[void]$sb.AppendLine("-- ============================================================")
[void]$sb.AppendLine("local Deps = {")
[void]$sb.AppendLine("    Signals = __require(`"Core/Signals`"),")
[void]$sb.AppendLine("    Utility = __require(`"Core/Utility`"),")
[void]$sb.AppendLine("    Animator = __require(`"Core/Animator`"),")
[void]$sb.AppendLine("    Theme = __require(`"Core/Theme`"),")
[void]$sb.AppendLine("    Icons = __require(`"Core/Icons`"),")
[void]$sb.AppendLine("    Sound = __require(`"Core/Sound`"),")
[void]$sb.AppendLine("    CMatrix = __require(`"Core/CMatrix`"),")
[void]$sb.AppendLine("    NewYearFX = __require(`"Core/NewYearFX`"),")
[void]$sb.AppendLine("    Section = __require(`"Layout/Section`"),")
[void]$sb.AppendLine("    Tab = __require(`"Layout/Tab`"),")
[void]$sb.AppendLine("    BottomBar = __require(`"Layout/BottomBar`"),")
[void]$sb.AppendLine("    MobileToggle = __require(`"Layout/MobileToggle`"),")
[void]$sb.AppendLine("    Window = __require(`"Layout/Window`"),")
[void]$sb.AppendLine("    Components = {")
[void]$sb.AppendLine("        Button = __require(`"Components/Button`"),")
[void]$sb.AppendLine("        Toggle = __require(`"Components/Toggle`"),")
[void]$sb.AppendLine("        Slider = __require(`"Components/Slider`"),")
[void]$sb.AppendLine("        Dropdown = __require(`"Components/Dropdown`"),")
[void]$sb.AppendLine("        Input = __require(`"Components/Input`"),")
[void]$sb.AppendLine("        Keybind = __require(`"Components/Keybind`"),")
[void]$sb.AppendLine("        ColorPicker = __require(`"Components/ColorPicker`"),")
[void]$sb.AppendLine("        Paragraph = __require(`"Components/Paragraph`"),")
[void]$sb.AppendLine("        Divider = __require(`"Components/Divider`"),")
[void]$sb.AppendLine("        IconGrid = __require(`"Components/IconGrid`"),")
[void]$sb.AppendLine("    },")
[void]$sb.AppendLine("    Systems = {")
[void]$sb.AppendLine("        Notification = __require(`"Systems/Notification`"),")
[void]$sb.AppendLine("        Watermark = __require(`"Systems/Watermark`"),")
[void]$sb.AppendLine("        ConfigManager = __require(`"Systems/ConfigManager`"),")
[void]$sb.AppendLine("        SearchPanel = __require(`"Systems/SearchPanel`"),")
[void]$sb.AppendLine("        SettingsPanel = __require(`"Systems/SettingsPanel`"),")
[void]$sb.AppendLine("    },")
[void]$sb.AppendLine("}")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("local KurooUI = {")
[void]$sb.AppendLine("    Version = `"3.0.0`",")
[void]$sb.AppendLine("    ActiveWindow = nil,")
[void]$sb.AppendLine("}")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("function KurooUI:CreateWindow(config)")
[void]$sb.AppendLine("    local win = Deps.Window.new(Deps, config)")
[void]$sb.AppendLine("    self.ActiveWindow = win")
[void]$sb.AppendLine("    return win")
[void]$sb.AppendLine("end")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("function KurooUI:Notify(config)")
[void]$sb.AppendLine("    if self.ActiveWindow then")
[void]$sb.AppendLine("        return self.ActiveWindow:Notify(config)")
[void]$sb.AppendLine("    end")
[void]$sb.AppendLine("    return nil")
[void]$sb.AppendLine("end")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("return KurooUI")

[System.IO.File]::WriteAllText($OutFile, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Built $OutFile ($([Math]::Round((Get-Item $OutFile).Length / 1KB, 2)) KB)"
