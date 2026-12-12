--[[
    MATCHA · ULV CHEATS (Car Boost OVERDRIVE)
    - CFrame + AssemblyLinearVelocity: ignora todos los límites del juego.
]]

pcall(function() UI.RemoveTab("ulv cheats") end)

UI.AddTab("ulv cheats", function(tab)
    local car_sec = tab:Section("Vehicle", "Left")
    car_sec:Toggle("ulv_car_boost", "Car Boost (OVERDRIVE)", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 500, 50000, 10000)
    car_sec:Tip("Subí esto al palo y acelerá con W")
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local run = game:GetService("RunService")

task.spawn(function()
    while true do
        task.wait(0.01) -- 100 veces por segundo (frame-perfect)
        
        if UI.GetValue("ulv_car_boost") then
            local char = LP.Character
            if char then
                local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
                if seat then
                    local vehicle = seat:FindFirstAncestorOfClass("Model")
                    if vehicle then
                        local speed = UI.GetValue("ulv_car_speed") or 10000
                        
                        -- 1. Tomamos el control de red
                        for _, part in ipairs(vehicle:GetDescendants()) do
                            if part:IsA("BasePart") then
                                pcall(function() part:SetNetworkOwner(LP) end)
                            end
                        end

                        -- 2. Seteamos los límites del motor al máximo
                        if seat:IsA("VehicleSeat") then
                            pcall(function()
                                seat.MaxSpeed = speed
                                seat.Torque = speed * 100
                            end)
                        end

                        -- 3. Inyección física (AssemblyLinearVelocity)
                        local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body") or seat
                        if base and base.AssemblyLinearVelocity then
                            local vel = base.AssemblyLinearVelocity
                            -- Si el auto se mueve, le aplicamos la velocidad multiplicada
                            if vel.Magnitude > 1 then
                                base.AssemblyLinearVelocity = vel.Unit * speed
                                
                                -- 4. Inyección por CFrame (El Turbo Real)
                                -- Movemos el auto en la dirección en la que está yendo
                                local dt = 0.01
                                local move_dist = (speed / 100) * dt
                                base.CFrame = base.CFrame + (vel.Unit * move_dist)
                            end
                        end
                    end
                end
            end
        end
    end
end)
