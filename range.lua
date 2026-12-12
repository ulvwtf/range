--[[
    MATCHA · ROBRUSH SPUD MENU (v3)
    - Apaga recoil, spreadX, spreadY, pointKick, bodyKick.
    - Hotkeys: [R] Recoil, [T] Range, [RightShift] Mostrar/Ocultar UI.
]]

local state = {
    range_enabled = true,
    range_val     = 10000,
    no_recoil     = true,
    ui_visible    = true
}

local GROUPS = {
    -- Rango
    { keys = {"Range", "range", "BulletRange", "MaxRange", "WeaponRange", "ProjectileRange", "RangeStuds", "MaxDistance", "TravelDistance"} },
    -- Proyectil
    { keys = {"Lifetime", "life", "BulletLifetime", "ProjectileLifetime", "BulletLife", "TimeToLive"} },
    { keys = {"Speed", "BulletSpeed", "ProjectileSpeed", "MuzzleVelocity", "BulletVelocity", "ProjectileVelocity"} },
    -- Dispersión
    { keys = {"Spread", "spread", "SpreadAngle", "BulletDrop", "ProjectileDrop", "DropCompensation"} },
    -- Recoil Principal + Variables del CombatClient
    { keys = {
        "recoil", "Recoil", "RecoilAmount", "VerticalRecoil", "HorizontalRecoil", 
        "CameraRecoil", "RecoilKick", "RecoilPitch", "RecoilYaw", "RecoilModifier", 
        "WeaponRecoil", "GunRecoil", "RecoilCamera", "RecoilV", "RecoilH", 
        "RecoilX", "RecoilY", "RecoilMult", "RecoilPower",
        -- Variables que encontramos en el decompilado:
        "spreadX", "spreadY", "spread", "pointKick", "bodyKick", "cameraShake"
    } }
}

local ALL_KEYS = {}
for _, g in ipairs(GROUPS) do
    for _, k in ipairs(g.keys) do
        ALL_KEYS[#ALL_KEYS + 1] = k
    end
end

local cache, lastScan = nil, 0

local function rescan(reason)
    local ok, c = pcall(getgc, ALL_KEYS)
    if ok then
        cache, lastScan = c, tick()
        local recoil_count = 0
        for _, e in ipairs(c) do
            if e.key:lower():find("recoil") or e.key:find("spread") then
                recoil_count = recoil_count + 1
            end
        end
        print(string.format("[range] getgc (%s): %d entradas | Recoil/Spread: %d", reason, #c, recoil_count))
    end
end

local function apply()
    if not cache then return 0 end
    local v = {}
    
    if state.range_enabled then
        for _, k in ipairs(GROUPS[1].keys) do v[k] = state.range_val end
        for _, k in ipairs(GROUPS[2].keys) do v[k] = 60.0 end
        for _, k in ipairs(GROUPS[3].keys) do v[k] = 2000.0 end
        for _, k in ipairs(GROUPS[4].keys) do v[k] = 0.0 end
    end

    if state.no_recoil then
        -- Forzamos a 0 todo lo que huela a recoil o spread
        for _, k in ipairs(GROUPS[5].keys) do v[k] = 0.0 end
    end

    local ok, n = pcall(applygc, cache, v)
    if not ok then print("[range][err] " .. tostring(n)) end
    return ok and n or 0
end

-- ── Sistema de Respawn ──
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
while not LP do task.wait(0.5) LP = Players.LocalPlayer end
rescan("inicio")

local lastChar = LP.Character
task.spawn(function()
    while task.wait(1) do
        if LP.Character ~= lastChar then
            lastChar = LP.Character
            task.wait(2)
            rescan("respawn")
        end
    end
end)

-- ── Loop de Memoria ──
task.spawn(function()
    while true do
        task.wait(0.1) -- Más rápido para contrarrestar el BindToRenderStep del juego
        if tick() - lastScan >= 10 then rescan("refresh") end
        apply()
    end
end)

-- ── Hotkeys (Respaldo por si la UI no dibuja) ──
local uis = game:GetService("UserInputService")
uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    -- Tecla R (0x52) para Recoil
    if input.KeyCode == Enum.KeyCode.R then
        state.no_recoil = not state.no_recoil
        print("[range] No Recoil: " .. (state.no_recoil and "ON" or "OFF"))
    end
    -- Tecla T (0x54) para Range
    if input.KeyCode == Enum.KeyCode.T then
        state.range_enabled = not state.range_enabled
        print("[range] Range: " .. (state.range_enabled and "ON" or "OFF"))
    end
    -- RightShift para UI
    if input.KeyCode == Enum.KeyCode.RightShift then
        state.ui_visible = not state.ui_visible
        print("[range] UI Visible: " .. (state.ui_visible and "ON" or "OFF"))
    end
end)

-- ── UI (Drawing API con protección pcall) ──
local ok_ui, err_ui = pcall(function()
    local menu_x, menu_y = 50, 50
    local menu_w, menu_h = 260, 180

    local bg = Drawing.new("Square")
    bg.Size = Vector2.new(menu_w, menu_h)
    bg.Position = Vector2.new(menu_x, menu_y)
    bg.Color = Color3.fromRGB(25, 25, 25)
    bg.Filled = true
    
    local title = Drawing.new("Text")
    title.Text = "Spud Menu | RobRush (R/T)"
    title.Size = 16
    title.Position = Vector2.new(menu_x + 10, menu_y + 10)
    title.Color = Color3.fromRGB(180, 255, 180)
    
    local range_txt = Drawing.new("Text")
    range_txt.Size = 14
    range_txt.Position = Vector2.new(menu_x + 10, menu_y + 50)
    
    local recoil_txt = Drawing.new("Text")
    recoil_txt.Size = 14
    recoil_txt.Position = Vector2.new(menu_x + 10, menu_y + 90)

    local function update_ui_loop()
        while true do
            task.wait(0.05)
            bg.Visible = state.ui_visible
            title.Visible = state.ui_visible
            range_txt.Visible = state.ui_visible
            recoil_txt.Visible = state.ui_visible
            
            if state.ui_visible then
                range_txt.Text = (state.range_enabled and "[ON] " or "[OFF] ") .. "Range: " .. tostring(state.range_val)
                range_txt.Color = state.range_enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                
                recoil_txt.Text = state.no_recoil and "[ON] No Recoil" or "[OFF] No Recoil"
                recoil_txt.Color = state.no_recoil and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
            end
        end
    end
    task.spawn(update_ui_loop)
end)

if not ok_ui then
    print("[range] Drawing API falló (UI desactivada). Usa R y T. Error: " .. tostring(err_ui))
end
