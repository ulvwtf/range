--[[
    MATCHA · SPUD TURBO (Integración nativa UI.AddTab)
    - Pestaña "Spud Turbo" en el menú de Matcha.
    - Sección Bullet: Range, Speed, Magic Toggle.
    - Sección Vehicle: Turbo Toggle, Speed Slider, Keybind.
]]

-- ── 1. Registrar la pestaña en el menú de Matcha ──
UI.AddTab("Spud Turbo", function(tab)
    -- Sección de Balas
    local bullet_sec = tab:Section("Bullet Mods", "Left")
    bullet_sec:Toggle("spud_bullet_on", "Enabled", true)
    bullet_sec:SliderInt("spud_bullet_range", "Range", 1000, 50000, 10000)
    bullet_sec:SliderInt("spud_bullet_speed", "Speed", 500, 10000, 5000)
    bullet_sec:Toggle("spud_magic_on", "Magic Bullet", true)
    bullet_sec:Tip("Ignora colisiones (si el juego lo permite)")

    -- Sección de Vehículo
    local vehicle_sec = tab:Section("Vehicle", "Right")
    vehicle_sec:Toggle("spud_vehicle_on", "Turbo Enabled", true)
    local kb = vehicle_sec:Keybind("spud_vehicle_kb", 0x56, "toggle") -- V key
    kb:AddToHotkey("Turbo", "spud_vehicle_on")
    vehicle_sec:SliderInt("spud_vehicle_speed", "Speed", 100, 2000, 500)
    vehicle_sec:Tip("Ajusta la velocidad máxima del turbo")
end)

-- ── 2. Lógica de Balas (GC) ──
local bullet_keys = {
    "Range", "range", "BulletRange", "MaxRange", "MaxDistance",
    "Speed", "BulletSpeed", "MuzzleVelocity", "Velocity",
    "RaycastDistance", "HitDistance", "Lifetime", "Life"
}
local cache_bullet, last_scan = nil, 0

local function scan_bullets()
    local ok, c = pcall(getgc, bullet_keys)
    if ok then cache_bullet, last_scan = c, tick() end
end

local function apply_bullets()
    -- Usamos UI.GetValue para leer los widgets en tiempo real
    if not UI.GetValue("spud_bullet_on") or not cache_bullet then return end

    local range_val = UI.GetValue("spud_bullet_range")
    local speed_val = UI.GetValue("spud_bullet_speed")
    local magic_on = UI.GetValue("spud_magic_on")

    local vals = {}
    for _, k in ipairs(bullet_keys) do
        if k == "Lifetime" or k == "Life" then
            vals[k] = 60.0
        elseif k == "Speed" or k == "BulletSpeed" or k == "Velocity" or k == "MuzzleVelocity" then
            vals[k] = speed_val
        else
            vals[k] = range_val
        end
    end

    pcall(applygc, cache_bullet, vals)

    -- Magic bullet: intenta desactivar colisiones (puede no funcionar en todos los juegos)
    if magic_on then
        pcall(setgc, "CanCollide", false)
    end
end

-- ── 3. Lógica del Turbo (Física del Vehículo) ──
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

run.Heartbeat:Connect(function()
    if not UI.GetValue("spud_vehicle_on") then return end

    local char = LP.Character
    if char then
        local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
        if seat then
            local vehicle = seat:FindFirstAncestorOfClass("Model")
            if vehicle then
                local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                if base and base.AssemblyLinearVelocity then
                    local vel = base.AssemblyLinearVelocity
                    if vel.Magnitude > 5 then -- Solo aplica si ya hay movimiento
                        local max_speed = UI.GetValue("spud_vehicle_speed")
                        -- Multiplica la velocidad actual, pero con un techo
                        local new_speed = math.min(vel.Magnitude * 3, max_speed)
                        base.AssemblyLinearVelocity = vel.Unit * new_speed
                    end
                end
            end
        end
    end
end)

-- ── 4. Loop de memoria para balas ──
task.spawn(function()
    while not LP do task.wait(0.5) end
    scan_bullets()
    while true do
        task.wait(0.1)
        if tick() - last_scan >= 10 then scan_bullets() end
        apply_bullets()
    end
end)
