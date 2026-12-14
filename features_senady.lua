-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.2
-- Anti-AFK + Auto Fish (instan, hanya ROD yang terdeteksi)
-- Dikontrol dari UI lewat Shared
-- ============================================================

local Features = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- DAFTAR ROD (dari Rod Shop). Rod baru? tambahkan namanya di sini
-- ============================================================
local ROD_NAMES = {
    "Serpent's Trident", "Ornament Axe", "Dark Matter Scythe", "Cloud Weaver", "Tidal Bloom",
    "Frozen Krampus Scythe", "Blood Eclipse", "Kitty Guitar", "Butterfly Sword", "Green Retribution",
    "Eternal Flower", "Heartfelt Blade", "Holy Trident Dive", "Crescendo Scythe", "Candy Cane Trident",
    "Divine Staff", "1x1x1x1 Ban Hammer", "Blossom Guitar", "Ethereal Sword", "Oceanic Harpoon Dive",
    "Disco Rod", "Amethyst", "Electric Guitar", "Umbrella", "Katanaa",
    "Purple Saber", "Megalofriend", "Manifest", "Earthly", "Pirate Octopus",
    "Flery", "Crystalized", "ZombieRod", "Forsaken", "Aqua Prism",
    "Loving", "LightingPunk Rod", "Frozen Rod", "GhostRod", "Fluorescent Rod",
    "Polarized", "Lightning", "Lucky Rod", "Angelic Rod",
}

-- "[UNKNOWN] Ornament Axe" -> "ornamentaxe"
local function rodKey(name)
    return (tostring(name):lower():gsub("%b[]", ""):gsub("[^%w]", ""))
end

local ROD_SET = {}
for _, n in ipairs(ROD_NAMES) do ROD_SET[rodKey(n)] = true end

local function isRod(tool)
    if not (tool and tool:IsA("Tool")) then return false end
    local k = rodKey(tool.Name)
    return ROD_SET[k] == true or ROD_SET[k .. "rod"] == true
        or k:find("rod") ~= nil
end

-- ===== matikan instance lama sebelum jalan lagi =====
local ENV = (getgenv and getgenv()) or _G
if ENV.VRILZ_FeaturesStop then pcall(ENV.VRILZ_FeaturesStop) end
local RUNNING, conns = true, {}
local function track(c) table.insert(conns, c) return c end
ENV.VRILZ_FeaturesStop = function()
    RUNNING = false
    if Shared then Shared.AutoFish_Enabled = false end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end

-- ============================================================
-- ANTI-AFK (v5) — aman, tidak dobel
-- Saat Auto Fish ON, gerak/lompat dilewati supaya tidak ganggu mancing
-- ============================================================
function Features.startAntiAFK()
    if Features._antiAFKStarted then return end
    Features._antiAFKStarted = true

    local VirtualUser = game:GetService("VirtualUser")
    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end

    local busy = false
    local function featureBusy()
        return Shared.AutoFish_Enabled == true
    end

    local function doAction()
        if not RUNNING or Shared.AntiAFK_Enabled == false or busy then return end
        busy = true

        -- 1) VirtualUser: biar Roblox mendeteksi aktivitas
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0))
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.new(0, 0))
        end)

        -- 2) gerak 4 arah (dilewati kalau Auto Fish sedang jalan)
        if not featureBusy() then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                local dirs = {
                    Vector3.new(0, 0, -1), Vector3.new(1, 0, 0),
                    Vector3.new(0, 0, 1),  Vector3.new(-1, 0, 0),
                }
                for _, d in ipairs(dirs) do
                    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if not h or h.SeatPart or h.PlatformStand then break end
                    pcall(function() h:Move(d, false) end)
                    task.wait(0.15)
                end
                local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if h2 and not h2.SeatPart then
                    pcall(function() h2:Move(Vector3.zero, false) end)
                end
            end
        end

        -- 3) lompat sekali (dilewati kalau Auto Fish sedang jalan)
        if not featureBusy() then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                pcall(function() hum.Jump = true end)
            end
        end

        -- 4) mouse (kalau executor support)
        if type(mousemoverel) == "function" then
            pcall(function() mousemoverel(10, 10) end)
            task.wait(0.05)
            pcall(function() mousemoverel(-10, -10) end)
        end

        task.delay(0.3, function() busy = false end)
    end

    track(LocalPlayer.Idled:Connect(function()
        task.spawn(doAction)
    end))

    task.spawn(function()
        task.wait(20)
        while RUNNING do
            task.wait(60)
            doAction()
        end
    end)

    track(LocalPlayer.CharacterAdded:Connect(function() busy = false end))
end

-- ============================================================
-- AUTO FISH (instan)
-- Kontrol  : Shared.AutoFish_Enabled
-- Status   : Shared.AutoFish_Status / AutoFish_Rod / AutoFish_Caught
-- Aturan   : ON hanya bisa kalau player sedang memegang ROD.
--            Rod yang dipegang = rod pilihan. Kalau terlepas, dipasang
--            lagi otomatis. Tool selain rod diabaikan.
--            Tombol Auto bawaan game baru dinyalakan setelah rod terpegang.
-- ============================================================
function Features.startAutoFish()
    if Features._autoFishStarted then return end
    Features._autoFishStarted = true

    local RS = ReplicatedStorage
    local PG = LocalPlayer:WaitForChild("PlayerGui")

    local EXTRA = 3
    local fish, toggleFn, mini, ms
    local busy, lastPress, caught = false, 0, 0
    local lockedName
    local scriptEquipping = false

    Shared.AutoFish_Status = "Mati"
    Shared.AutoFish_Rod = "-"
    Shared.AutoFish_Caught = 0

    local function setStatus(s)
        if Shared then Shared.AutoFish_Status = s end
    end

    local function hasConst(f, name)
        local ok, c = pcall(debug.getconstants, f)
        if not ok or not c then return false end
        for _, v in pairs(c) do
            if v == name then return true end
        end
        return false
    end

    local function fromGame(f)
        local ok, s = pcall(function() return getfenv(f).script end)
        return ok and typeof(s) == "Instance" and s.Name == "FishingSystem" and s:IsA("LocalScript")
    end

    -- ===== cari state game =====
    local function setup()
        if not (getgc and debug and debug.getconstants and debug.getupvalues and getfenv and iscclosure) then
            return false, "Executor tidak support"
        end

        for _, f in ipairs(getgc(false)) do
            if type(f) == "function" and not iscclosure(f) and fromGame(f) then
                if not toggleFn and hasConst(f, "Auto-Fishing: ON") then
                    toggleFn = f
                end
                if not fish and hasConst(f, "isAutoFishing") then
                    local ok, ups = pcall(debug.getupvalues, f)
                    if ok and ups then
                        for _, u in pairs(ups) do
                            if type(u) == "table" and rawget(u, "isAutoFishing") ~= nil then
                                fish = u
                                break
                            end
                        end
                    end
                end
            end
            if fish and toggleFn then break end
        end
        if not fish then return false, "State auto fishing tidak ketemu" end

        local okm, m = pcall(function()
            return require(RS.FishingSystem.FishingModules.MinigameSystem)
        end)
        if okm then mini = m end
        if mini and mini.HandleClick then
            local ok, ups = pcall(debug.getupvalues, mini.HandleClick)
            if ok and ups then
                for _, u in pairs(ups) do
                    if type(u) == "table" and rawget(u, "requiredTaps") ~= nil then
                        ms = u
                    end
                end
            end
        end
        if not ms then return false, "State minigame tidak ketemu" end

        pcall(function()
            local ev = RS.FishingSystem:FindFirstChild("CatchResult")
            if ev and ev:IsA("RemoteEvent") then
                track(ev.OnClientEvent:Connect(function()
                    caught += 1
                    Shared.AutoFish_Caught = caught
                end))
            end
        end)

        return true
    end

    -- ===== selesaikan minigame: bar langsung penuh =====
    local function finishMini()
        if busy then return end
        busy = true
        setStatus("Minigame instan...")
        pcall(function()
            if not (ms and ms.active) then return end
            local wasAuto = ms.isAutoMode
            ms.isAutoMode = false

            for _ = 1, (tonumber(ms.requiredTaps) or 12) + EXTRA do
                if not ms.active or ms.finished then break end
                pcall(mini.HandleClick)
            end

            -- cadangan: kalau belum selesai, klik lagi maksimal 1.5 detik
            local t0 = os.clock()
            while ms.active and not ms.finished and os.clock() - t0 < 1.5 do
                pcall(mini.HandleClick)
                task.wait()
            end

            if ms.active then ms.isAutoMode = wasAuto end
        end)
        task.wait(0.5) -- jeda antar tangkapan
        busy = false
    end

    -- ===== rod yang sedang dipegang player =====
    local function equippedRod()
        local c = LocalPlayer.Character
        if not c then return nil end
        for _, t in ipairs(c:GetChildren()) do
            if isRod(t) then return t end
        end
        return nil
    end

    local function findToolByName(name)
        for _, holder in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
            if holder then
                for _, t in ipairs(holder:GetChildren()) do
                    if t:IsA("Tool") and t.Name == name then return t end
                end
            end
        end
        return nil
    end

    -- rod pilihan: ikut rod yang dipegang player (kecuali saat script memasang sendiri)
    local function chosenRod()
        local cur = equippedRod()
        if cur and not scriptEquipping and cur.Name ~= lockedName then
            lockedName = cur.Name
        end
        if not lockedName then return nil end
        return findToolByName(lockedName)
    end

    local function equipTool(tool)
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        scriptEquipping = true
        pcall(function() hum:EquipTool(tool) end)
        task.wait(0.5)
        scriptEquipping = false
        return equippedRod() == tool
    end

    -- dipakai UI: tombol ON hanya boleh kalau player sedang pegang rod
    function Features.CanStartAutoFish()
        return equippedRod() ~= nil
    end

    -- ===== nyalakan / matikan tombol Auto bawaan game =====
    local function setAuto(want)
        if not fish or fish.isAutoFishing == want then return end
        if toggleFn then
            pcall(toggleFn)
            task.wait(0.3)
            if fish.isAutoFishing == want then return end
        end
        local g = PG:FindFirstChild("FishingGui")
        local b = g and g:FindFirstChild("AutoButton")
        if b and getconnections then
            for _, cn in ipairs(getconnections(b.MouseButton1Click)) do
                pcall(function() cn:Fire() end)
            end
        end
    end

    -- ===== deteksi minigame =====
    track(RunService.Heartbeat:Connect(function()
        if Shared.AutoFish_Enabled == true and ms and ms.active and not ms.finished and not busy then
            task.spawn(finishMini)
        end
    end))

    -- ===== loop utama =====
    task.spawn(function()
        local ready, lastSetup, wasOn = false, -100, false
        while RUNNING or wasOn do
            task.wait(0.2)
            local on = RUNNING and Shared.AutoFish_Enabled == true

            local cur = equippedRod()
            Shared.AutoFish_Rod = cur and cur.Name or (lockedName and (lockedName .. " (di tas)") or "-")

            if on then
                if not ready then
                    if os.clock() - lastSetup > 10 then
                        lastSetup = os.clock()
                        setStatus("Mencari state game...")
                        local ok, res, err = pcall(setup)
                        if ok and res then
                            ready = true
                        else
                            local msg = tostring(ok and err or res)
                            setStatus("❌ " .. msg)
                            if Shared.Notify then
                                Shared.Notify("Auto Fish: " .. msg, "error")
                            end
                        end
                    end
                else
                    wasOn = true
                    local best = chosenRod()
                    if not best then
                        setStatus("Pegang rod dulu")
                        if fish.isAutoFishing then setAuto(false) end
                    elseif equippedRod() ~= best then
                        -- rod pilihan belum terpegang: matikan Auto, pasang dulu
                        setStatus("Memasang rod...")
                        if fish.isAutoFishing then setAuto(false) end
                        equipTool(best)
                    elseif not fish.isAutoFishing then
                        -- rod pilihan sudah terdeteksi dipegang, baru nyalakan Auto
                        if os.clock() - lastPress > 1.5 then
                            lastPress = os.clock()
                            setStatus("Menyalakan Auto...")
                            setAuto(true)
                        end
                    elseif not busy then
                        setStatus("Jalan | ikan: " .. caught)
                    end
                end
            elseif wasOn then
                wasOn = false
                lockedName = nil -- pilih ulang saat ON berikutnya
                setStatus("Mati")
                if ready then setAuto(false) end
            elseif not on then
                if Shared.AutoFish_Status ~= "Mati" and not ready then
                    setStatus("Mati")
                end
            end
        end
    end)
end

-- ============================================================
-- FEATURES.INIT
-- ============================================================
function Features.Init(sharedState)
    Shared = sharedState
    Shared.IsRod = isRod -- dipakai UI untuk buka gembok

    _G.VRILZ_Shared = Shared
    _G.VRILZ_UI_Shared = Shared

    if Shared.AutoFish_Enabled == nil then Shared.AutoFish_Enabled = false end

    for _, start in ipairs({Features.startAntiAFK, Features.startAutoFish}) do
        local ok, err = pcall(start)
        if not ok then warn("[VRILZ] gagal start:", err) end
    end
end

_G.VRILZ_Features = Features

return Features
