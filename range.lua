--[[
    MATCHA · SPUD MENU (Range + No Recoil)
    Usa ImGui nativo de Matcha para controlar los valores en tiempo real.
]]

local state = {
    range_enabled = true,
    range_val     = 10000.0,
    no_recoil     = true,
}

local GROUPS = {
    {
        label = "distancia",
        keys = {
            "Range", "BulletRange", "MaxRange", "WeaponRange",
            "ProjectileRange", "RangeStuds", "MaxDistance", "TravelDistance",
        },
    },
    {
        label = "vida del proyectil",
        keys = {
            "BulletLifetime", "Lifetime", "ProjectileLifetime",
            "BulletLife", "TimeToLive",
        },
    },
    {
        label = "velocidad",
        keys = {
            "BulletSpeed", "ProjectileSpeed", "MuzzleVelocity",
            "BulletVelocity", "ProjectileVelocity",
        },
    },
    {
        label = "caída",
        keys = {
            "BulletDrop", "ProjectileDrop", "DropCompensation",
        },
    },
    {
        label = "recoil",
        keys = {
            "Recoil", "RecoilAmount", "VerticalRecoil", "HorizontalRecoil",
            "CameraRecoil", "RecoilKick", "RecoilPitch", "RecoilYaw",
            "RecoilModifier", "WeaponRecoil", "GunRecoil",
        },
    }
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
    if not ok then return nil end
    cache, lastScan = c, tick()
    print(string.format("[range] getgc (%s): %d entradas", reason, #c))
    return c
end

local function apply()
    if not cache then return 0 end
    
    local active_values = {}
    
    -- Inyectar valores de rango/proyectil
    if state.range_enabled then
        for _, k in ipairs(GROUPS[1].keys) do active_values[k] = state.range_val end
        for _, k in ipairs(GROUPS[2].keys) do active_values[k] = 60.0 end      -- lifetime
        for _, k in ipairs(GROUPS[3].keys) do active_values[k] = 2000.0 end    -- speed
        for _, k in ipairs(GROUPS[4].keys) do active_values[k] = 0.0 end       -- drop
    end

    -- Inyectar valores de retroceso (No Recoil)
    if state.no_recoil then
        for _, k in ipairs(GROUPS[5].keys) do active_values[k] = 0.0 end
    end

    local ok, n = pcall(applygc, cache, active_values)
    if not ok then
        print("[range][err] applygc: " .. tostring(n))
        return 0
    end
    return n
end

-- ── Hooks de respawn (polling) ──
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

-- Loop principal de aplicación de memoria
task.spawn(function()
    while true do
        task.wait(0.5)
        if tick() - lastScan >= 10 then
            rescan("refresh")
        end
        apply()
    end
end)

-- ── UI (ImGui Matcha) ──
local function render_ui()
    imgui.Begin("Spud Menu - Matcha")
    
    -- Toggle del rango
    local changed, new_val = imgui.Checkbox("Enable Range", state.range_enabled)
    if changed then state.range_enabled = new_val end
    
    -- Slider del valor del rango
    local val_changed, val_new = imgui.SliderFloat("Range Value", state.range_val, 1000.0, 50000.0)
    if val_changed then state.range_val = val_new end
    
    imgui.Separator()
    
    -- Toggle del No Recoil
    local rec_changed, rec_new = imgui.Checkbox("No Recoil", state.no_recoil)
    if rec_changed then state.no_recoil = rec_new end
    
    imgui.End()
end

-- Matcha usa events.on("render") para UI
if type(events) == "table" and type(events.on) == "function" then
    events.on("render", function()
        local ok, err = pcall(render_ui)
        if not ok then
            -- Evita spam en consola si la UI falla temporalmente
        end
    end)
else
    print("[range] events.on('render') no disponible para UI.")
end
