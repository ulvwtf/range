--[[
    MATCHA · RANGE BALAS (GC)
    ------------------------------------------------------------------
    API usada (docs Matcha):
      getgc(name | {names})            -> { {key, value, type, addr} }
      applygc(cache, key|{values}, v?) -> int
      task.wait(t)
      Players.LocalPlayer.CharacterAdded

    Cómo funciona:
      1. getgc escanea el GC de Lua por nombre de key.
      2. applygc reescribe solo valores cuyo tipo coincide (number).
      3. getgc es lento -> se corre cada CONFIG.refresh segundos.
         applygc es barato -> se corre cada CONFIG.tick segundos.
      4. En respawn/cambio de arma las tablas se reconstruyen:
         CharacterAdded fuerza un getgc nuevo.

    Si el juego usa hitscan, manda "Range"/"MaxRange".
    Si usa proyectil, manda lifetime + speed.
    Si las balas atraviesan enemigos, baja speed y sube lifetime
    (evita tunneling: sin CCD, un proyectil muy rápido salta hitboxes).
]]

local CONFIG = {
    refresh = 10,    -- segundos entre escaneos del GC
    tick    = 0.5,   -- segundos entre re-aplicaciones
    dry_run = false, -- true = solo escanea e imprime, no escribe
    verbose = true,  -- imprime el resumen de cada escaneo
}

-- Grupos de keys candidatas. El primer escaneo dice cuáles existen.
local GROUPS = {
    {
        label = "distancia",
        value = 10000,
        keys = {
            "Range", "BulletRange", "MaxRange", "WeaponRange",
            "ProjectileRange", "RangeStuds", "MaxDistance", "TravelDistance",
        },
    },
    {
        label = "vida del proyectil",
        value = 60,
        keys = {
            "BulletLifetime", "Lifetime", "ProjectileLifetime",
            "BulletLife", "TimeToLive",
        },
    },
    {
        label = "velocidad",
        value = 2000,
        keys = {
            "BulletSpeed", "ProjectileSpeed", "MuzzleVelocity",
            "BulletVelocity", "ProjectileVelocity",
        },
    },
    {
        label = "caída del proyectil",
        value = 0,
        keys = {
            "BulletDrop", "ProjectileDrop", "DropCompensation",
        },
    },
}

-- Aplanar keys y construir tabla de valores para applygc.
local ALL_KEYS, VALUES = {}, {}
for _, g in ipairs(GROUPS) do
    for _, k in ipairs(g.keys) do
        ALL_KEYS[#ALL_KEYS + 1] = k
        VALUES[k] = g.value
    end
end

local cache, lastScan = nil, 0

local function summarize(c)
    local byKey = {}
    for _, e in ipairs(c) do
        local row = byKey[e.key]
        if not row then
            row = { n = 0, types = {}, sample = e.value }
            byKey[e.key] = row
        end
        row.n = row.n + 1
        row.types[e.type] = true
    end
    return byKey
end

local function report(c)
    local byKey = summarize(c)
    local found = 0
    print("[range] escaneo GC:")
    for _, g in ipairs(GROUPS) do
        for _, k in ipairs(g.keys) do
            local row = byKey[k]
            if row then
                found = found + 1
                local types = {}
                for t in pairs(row.types) do types[#types + 1] = t end
                print(string.format(
                    "  %-22s x%-3d tipo=%-8s muestra=%-10s -> %s",
                    k, row.n, table.concat(types, ","),
                    tostring(row.sample), tostring(g.value)
                ))
            end
        end
    end
    if found == 0 then
        print("[range] 0 keys encontradas. Ajusta los nombres en GROUPS.")
    else
        print(string.format("[range] %d key(s) presentes.", found))
    end
    return found
end

local function rescan(reason)
    local ok, c = pcall(getgc, ALL_KEYS)
    if not ok then
        print("[range][err] getgc: " .. tostring(c))
        return nil
    end
    cache, lastScan = c, tick()
    if CONFIG.verbose then
        print(string.format("[range] getgc (%s): %d entradas", reason, #c))
        report(c)
    end
    return c
end

local function apply()
    if CONFIG.dry_run or not cache then return 0 end
    local ok, n = pcall(applygc, cache, VALUES)
    if not ok then
        print("[range][err] applygc: " .. tostring(n))
        return 0
    end
    return n
end

-- LocalPlayer puede ser nil si el script corre muy temprano.
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
while not LP do
    task.wait(0.5)
    LP = Players.LocalPlayer
end

rescan("inicio")
print("[range] aplicado: " .. apply() .. " valor(es)")

-- Respawn: las tablas del arma se reconstruyen -> cache nuevo.
LP.CharacterAdded:Connect(function()
    task.wait(2) -- deja cargar las tablas del arma
    rescan("respawn")
    print("[range] aplicado: " .. apply() .. " valor(es)")
end)

-- Loop principal: re-aplica barato, re-escanea caro.
task.spawn(function()
    while true do
        task.wait(CONFIG.tick)
        if tick() - lastScan >= CONFIG.refresh then
            rescan("refresh")
        end
        apply()
    end
end)