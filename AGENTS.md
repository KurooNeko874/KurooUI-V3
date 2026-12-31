# AGENTS.md — KurooUI V3 AI Assistant Rules

If you are an AI coding assistant working on **KurooUI V3** (or extending this Roblox Luau UI Library), you **MUST** read [`DESIGN_GUIDELINES.md`](./DESIGN_GUIDELINES.md) before modifying or creating any UI code.

## Non-Negotiable Visual & Architecture Invariants

1. **Tri-Dock Split-HUD Only**: Keep the screen center open for gameplay. Left Dock (custom title with NO version/year pill, `NORMAL`/`PREMIUM`/`SPECIAL` tab groups, bottom Player Profile footer), Bottom Utility Bar (**pure icon-only**, fixed 4 icons, NO tooltips/text/custom button API), Right Panel (text-only horizontal Section pills + scrollable content), Top-Center draggable screen-clamped Watermark (`FPS | Ping | HH:MM:SS`, NO hub title).
2. **3D Embossed Glassmorphism (No Flat UI)**: Every container/card/button MUST use `Utility.AddGlassBevel(...)` with Color-to-Dark gradients (`raised` when inactive, inverted `pressed` when active). Always pass `SkipInnerStrips = true` if the container has `UIPadding` or a layout object.
3. **Roblox `UIGradient` Text Rule**: NEVER put visible `.Text` directly on a `TextButton` with `AddGlassBevel`; always use `Text = ""` and add a child `TextLabel` so gradients never darken button text.
4. **Typography**: ALL UI text MUST use `Enum.Font.SpecialElite`. ONLY `src/Core/CMatrix.lua` keeps `Enum.Font.Code`. Never use unsupported Unicode stars (`✦`, `✧`, `✺`); use `window.Icons:Create(...)` (WindUI Lucide) or safe glyphs (`★`, `*`, `+`, `•`).
5. **Theme & Special Tab Isolation**: Components under `src/Components/` MUST use `section:GetTheme()` (NEVER `window.Theme` directly) so `Window:Premium(...)` stays 100% pure Purple Glass and `Window:Special(...)` stays 100% pure 24K Golden Glass. Always hook `theme:OnChanged(...)` so live theme switching leaves zero stale colors.
6. **Animations, SFX & Zero Leaks**: Register Section components via `Section:_registerCard(obj)` for Staggered Slide-In/Out, play UI sounds via `window.Sound:Play(...)`, and connect ALL events through `window.Signals:Connect(...)`.
7. **PC + Mobile Parity**: Respect `UIScale`, `CoreUISafeInsets`, scroll-lock during drag inputs, boundary-clamped draggables, and auto-hidden Keybinds on Mobile.
8. **Clean Library Separation**: Keep `examples/` completely separate from `src/` and `dist/KurooUI_V3.lua`. Always rebuild via `tools/build.ps1` after changing `src/`.
