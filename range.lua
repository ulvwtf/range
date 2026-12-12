--[[
    MATCHA · ULV CHEATS
    - Pestaña nativa en Matcha.
    - Magic Bullet = Hitbox Expander (agranda el cuerpo de los enemigos).
    - Car Boost = Fuerza física al vehículo.
]]

UI.AddTab("ulv cheats", function(tab)
    local bullet_sec = tab:Section("Bullet Mods", "Left")
    bullet_sec:Toggle("ulv_magic", "Magic Bullet (Hitbox)", true)
    bullet_sec:SliderInt("ulv_hitbox_size", "Hitbox Size", 5, 100, 20)

    local car_sec = tab:Section("Vehicle", "Right")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 3000, 800)
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

-- ── Magic Bullet (Hitbox Expander) ──
task.spawn(function()
    while true do
        task.wait(0.5)
        local magic_on = UI.GetValue("ulv_magic")
        local size = UI.GetValue("ulv_hitbox_size") or 20

        if magic_on then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    local head = p.Character:FindFirstChild("Head")
                    if hrp then hrp.Size = Vector3.new(size, size, size) end
                    if head then head.Size = Vector3.new(size, size, size) end
                end
            end
        end
    end
end)

-- ── Car Boost ──
run.Heartbeat:Connect(function()
    if not UI.GetValue("ulv_car_boost") then return end
    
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
end)
