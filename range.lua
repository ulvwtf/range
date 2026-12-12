--[[
    MATCHA · ULV CHEATS (Native UI)
    Pestaña oficial en Matcha con Magic Bullet, Range y Car Boost.
]]

-- ── 1. Construcción del Menú Nativo ──
UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Bullet Mods", "Left")
    bullet_sec:Toggle("ulv_magic", "Magic Bullet", true)
    bullet_sec:SliderInt("ulv_range", "Bullet Range", 1000, 50000, 10000)
    bullet_sec:SliderInt("ulv_speed", "Bullet Speed", 1000, 15000, 5000)

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 3000, 800)
end)

-- ── 2. Lógica de Balas ──
local bullet_keys = {
    "Range", "range", "BulletRange", "MaxRange", "MaxDistance", 
    "Speed", "BulletSpeed", "MuzzleVelocity", "Velocity", 
    "Lifetime", "Life"
}
local cache_bullet = nil

local function update_bullets()
    if not cache_bullet then return end
    
    -- Fallbacks en caso de que el UI no cargue a tiempo
    local is_magic = UI.GetValue("ulv_magic")
    local range_val = UI.GetValue("ulv_range") or 10000
    local speed_val = UI.GetValue("ulv_speed") or 5000

    local v = {}
    for _, k in ipairs(bullet_keys) do
        if k:lower():find("life") then
            v[k] = 60.0
        elseif k:lower():find("speed") or k:lower():find("vel") then
            v[k] = speed_val
        else
            v[k] = range_val
        end
    end

    pcall(applygc, cache_bullet, v)

    if is_magic then
        -- Intenta atravesar colisiones
        pcall(setgc, "CanCollide", false)
    end
end

task.spawn(function()
    while true do
        task.wait(10) -- Escaneo del GC cada 10 segundos
        local ok, c = pcall(getgc, bullet_keys)
        if ok then cache_bullet = c end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1) -- Aplicación rápida para que el juego no lo resetee
        update_bullets()
    end
end)

-- ── 3. Lógica del Car Boost ──
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

run.Heartbeat:Connect(function()
    if not UI.GetValue("ulv_car_boost") then return end
    
    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                -- Busca la parte principal del auto
                local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body") or vehicle:FindFirstChild("Chassis")
                if base and base.AssemblyLinearVelocity then
                    local vel = base.AssemblyLinearVelocity
                    -- Solo aplica si el auto se está moviendo
                    if vel.Magnitude > 2 then
                        local target_speed = UI.GetValue("ulv_car_speed") or 800
                        base.AssemblyLinearVelocity = vel.Unit * target_speed
                    end
                end
            end
        end
    end
end)
