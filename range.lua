--[[
    MATCHA · RANGE BALAS (GC) — v2
    Usa events.on("character_created") para respawns (API nativa de Matcha).
    Fallback a polling si events no está disponible.
]]

local CONFIG = {
    refresh = 10,
    tick    = 0.5,
    dry_run = false,
    verbose = true,
}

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

-- ── Obtener LocalPlayer de forma segura ──
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
while not LP do
    task.wait(0.5)
    LP = Players.LocalPlayer
end

rescan("inicio")
print("[range] aplicado: " .. apply() .. " valor(es)")

-- ── Respawn: events.on (nativo de Matcha) con fallback a polling ──
local function onRespawn()
    task.wait(2)
    rescan("respawn")
    print("[range] aplicado: " .. apply() .. " valor(es)")
end

local hooked = false
if type(events) == "table" and type(events.on) == "function" then
    local ok, err = pcall(function()
        events.on("character_created", function(e)
            onRespawn()
        end)
    end)
    if ok then
        hooked = true
        print("[range] respawn hook: events.on('character_created')")
    else
        print("[range] events.on falló: " .. tostring(err) .. " — usando polling")
    end
end

if not hooked then
    local lastChar = LP.Character
    task.spawn(function()
        while task.wait(1) do
            if LP.Character ~= lastChar then
                lastChar = LP.Character
                onRespawn()
            end
        end
    end)
    print("[range] respawn hook: polling cada 1s")
end

-- ── Loop principal ──
task.spawn(function()
    while true do
        task.wait(CONFIG.tick)
        if tick() - lastScan >= CONFIG.refresh then
            rescan("refresh")
        end
        apply()
    end
end)
