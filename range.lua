--[[
    MATCHA · ULV CHEATS (SOLO CAR BOOST)
    - Sin TP, sin balas, sin hitbox. Solo el auto.
    - Usa SetNetworkOwner + VehicleSeat + AssemblyLinearVelocity.
]]

pcall(function() UI.RemoveTab("ulv cheats") end)

UI.AddTab("ulv cheats", function(tab)
    local car_sec = tab:Section("Vehicle", "Left")
    car_sec:Toggle("ulv_car_boost", "Car Boost", true)
    car_sec:SliderInt("ulv_car_speed", "Boost Speed", 100, 5000, 1000)
    car_sec:Tip("Subí el slider y acelerá con W")
end)

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

task.spawn(function()
    while true do
        task.wait(0.05) -- Se ejecuta 20 veces por segundo
        if UI.GetValue("ulv_car_boost") then
            local char = LP.Character
            if char then
                -- Busca el asiento donde estás sentado
                local seat = char:FindFirstChildOfClass("VehicleSeat") or char:FindFirstChildOfClass("Seat")
                if seat then
                    local vehicle = seat:FindFirstAncestorOfClass("Model")
                    if vehicle then
                        local speed = UI.GetValue("ulv_car_speed") or 1000
                        
                        -- 1. Le damos el control de red al cliente para que el servidor no nos frene
                        for _, part in ipairs(vehicle:GetDescendants()) do
                            if part:IsA("BasePart") then
                                pcall(function() part:SetNetworkOwner(LP) end)
                            end
                        end

                        -- 2. Modificamos el motor del asiento (si es un VehicleSeat)
                        if seat:IsA("VehicleSeat") then
                            pcall(function()
                                seat.MaxSpeed = speed
                                seat.Torque = speed * 10
                            end)
                        end

                        -- 3. Le aplicamos la velocidad física directa
                        local base = vehicle.PrimaryPart or vehicle:FindFirstChild("Base") or vehicle:FindFirstChild("Body") or seat
                        if base and base.AssemblyLinearVelocity then
                            local vel = base.AssemblyLinearVelocity
                            -- Solo acelera si el auto ya se está moviendo (para no quedarse pegote)
                            if vel.Magnitude > 1 then
                                base.AssemblyLinearVelocity = vel.Unit * speed
                            end
                        end
                    end
                end
            end
        end
    end
end)
