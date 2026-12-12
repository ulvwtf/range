--[[
    MATCHA · ULV CHEATS (FIXED)
    - Pestaña nativa "ulv cheats" en Matcha.
    - Bullet TP blindado (no crashea si el target es nil).
    - Car Boost usando task.spawn (evita el error de Connect).
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Combat", "Left")
    bullet_sec:Toggle("ulv_tp", "Bullet TP", true)
    bullet_sec:SliderInt("ulv_tp_fov", "TP FOV", 10, 500, 200)
    bullet_sec:Tip("Teletransporta la bala al enemigo más cercano a la mira")

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 3000, 800)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- ── 1. Target Finding (Blindado contra nil) ──
local current_target = nil

task.spawn(function()
    while true do
        task.wait(0.05)
        if not UI.GetValue("ulv_tp") then
            current_target = nil
        else
            local fov = UI.GetValue("ulv_tp_fov") or 200
            local closest = nil
            local min_dist = fov
            local camera = workspace.CurrentCamera
            
            -- Si la cámara o el ViewportSize no cargaron, saltamos el frame
            if camera and camera.ViewportSize then
                local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
                
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        local head = p.Character:FindFirstChild("Head")
                        if head and head.Position then
                            -- pcall por si WorldToScreen falla en el limbo
                            local success, screen_pos, on_screen = pcall(WorldToScreen, head.Position)
                            
                            if success and on_screen and screen_pos then
                                -- Matemática a mano para evitar errores de Magnitude nil
                                local dx = screen_pos.X - center.X
                                local dy = screen_pos.Y - center.Y
                                local dist = math.sqrt(dx*dx + dy*dy)
                                
                                if dist < min_dist then
                                    min_dist = dist
                                    closest = head
                                end
                            end
                        end
                    end
                end
            end
            current_target = closest
        end
    end
end)

-- ── 2. Bullet TP (Polling a los Descendants) ──
local known_bullets = setmetatable({}, {__mode = "k"})

task.spawn(function()
    while true do
        task.wait(0.05) -- 20 veces por segundo para no tumbar la CPU
        if UI.GetValue("ulv_tp") and current_target then
            local parts = {}
            pcall(function() parts = workspace:GetDescendants() end)
            
            for _, part in ipairs(parts) do
                if part:IsA("BasePart") and not known_bullets[part] then
                    -- Filtramos personajes y partes grandes
                    if part.Size.Magnitude < 5 and part.Name ~= "HumanoidRootPart" and part.Name ~= "Head" then
                        known_bullets[part] = true
                        pcall(function()
                            part.CFrame = CFrame.new(current_target.Position)
                            part.AssemblyLinearVelocity = Vector3.zero
                        end)
                    end
                end
            end
        end
    end
end)

-- ── 3. Car Boost (Loop en vez de Heartbeat) ──
task.spawn(function()
    while true do
        task.wait(0.1)
        if UI.GetValue("ulv_car_boost") then
            local char = LP.Character
            if char then
                local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
                if seat then
                    local vehicle = seat:FindFirstAncestorOfClass("Model")
                    if vehicle then
                        local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body")
                        if base and base.AssemblyLinearVelocity then
                            local vel = base.AssemblyLinearVelocity
                            if vel.Magnitude > 2 then
                                local target_speed = UI.GetValue("ulv_car_speed") or 800
                                base.AssemblyLinearVelocity = vel.Unit * target_speed
                            end
                        end
                    end
                end
            end
        end
    end
end)
