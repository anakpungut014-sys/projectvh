-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.3
-- Anti-AFK + Auto Fish (instan, hanya ROD yang terdeteksi)
-- + Auto Summit Senady (anti-stuck)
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
    "Crystal Axe", "Azure Serpent Sword", "Rod Christmas", "Tideglass", "Candy Sword Delight",
    "Aligator Staff", "Candy Magic Staff", "Nova Rocket",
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

-- ===== status instance (dipakai semua fitur) =====
local ENV = (getgenv and getgenv()) or _G
local RUNNING, conns = true, {}
local function track(c) table.insert(conns, c) return c end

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
        return Shared.AutoFish_Enabled == true or Shared.AutoSummit_Enabled == true
            or Shared.AutoWalk_Enabled == true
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
-- 🏔 AUTO SUMMIT — MOUNT SENADY (gaya Soreya) v2.0
--  • Stealth move (bukan teleport instan) + jitter + heartbeat
--  • Anti-ketarik server: deteksi HRP lompat jauh → recovery
--  • Anti-stuck: deteksi HRP diam → recovery
--  • CP dianggap kesentuh: leaderstats / timeout diam / HRP stabil / loncat CP
--  • Ketarik 2x → paksa lanjut CP berikutnya (tidak loop)
-- ============================================================
local SummitCfg = {
    FlySpeeds = { Low = 150, Medium = 175, High = 200 },
    TPHeight = 5,
    SummitAt = 260,
    MinWaitBetweenCP = 0.5,
    WaitAtBase = 1.0,
    SummitWaitBeforeReturn = 1.0,
    StartRenderDelay = 1.0,
    MaxRetryPerCP = 5,
    FloorCheckDepth = 60,
    FloorTimeout = 8,

    -- ═══ BYPASS / STEALTH ═══
    Stealth = {
        MinFlightTime = 0.35,      -- dari 0.25, lebih natural
        MaxFlightTime = 6.0,       -- dari 5.0
        Jitter = 0.8,              -- dari 0.5, lebih halus tapi lebih hidup
        JitterFreq = 4.5,          -- dari 6.0, lebih lambat
        RandomWaitMin = 0.25,      -- dari 0.15
        RandomWaitMax = 0.65,      -- dari 0.45
        PullDistance = 35,         -- dari 80, lebih sensitif
        PullRetryWait = 0.8,       -- dari 1.2, recovery lebih cepat
        MaxPullsPerCP = 3,         -- dari 2, toleransi lebih
        StuckTime = 3.0,           -- dari 4.0
        HeartbeatEvery = 1.5,      -- dari 2.5, lebih sering
        CPStallTimeout = 8.0,      -- dari 5.0, tunggu lebih lama
        CPStableRadius = 20,       -- dari 30, lebih ketat
        CPStableTime = 1.5,        -- dari 1.2
        -- ═══ TAMBAHAN ANTI-CHEAT ═══
        VelocityLimit = 180,       -- velocity > ini dianggap ketarik
        PullWindow = 3.0,          -- window deteksi ketarik beruntun (detik)
        MaxPullsInWindow = 2,      -- 2x ketarik dalam window -> paksa lanjut
        LockRadius = 3,            -- geser > ini -> snap balik (lock posisi)
        LockDropY = 3,             -- jatuh > ini -> snap balik
        LockInterval = 0.05,       -- cek lock tiap 0.05s
    },
}

-- posisi HRP saat leaderstats.CP naik: CP 1 sampai CP 30
local SummitPoints = {
    {46.1,13.1,1380.5}, {136.1,121.0,2418.3}, {-179.4,220.3,3251.0}, {-1065.5,365.1,3568.2},
    {-1338.0,528.8,4261.5}, {-1518.6,769.1,4918.3}, {-2129.4,738.1,6100.6}, {-3242.9,737.1,6163.6},
    {-3273.6,740.9,6865.4}, {-2920.9,830.9,7688.2}, {-2928.6,845.8,8515.6}, {-3246.2,922.9,9265.7},
    {-3471.7,1021.1,9837.9}, {-3487.0,1021.1,10596.1}, {-3658.9,1045.1,11290.5}, {-3972.0,1113.1,12211.8},
    {-3999.5,1113.1,13093.6}, {-4033.1,1277.1,13992.6}, {-4342.4,1276.3,14975.8}, {-4744.8,1321.1,15839.1},
    {-4729.5,1321.1,16829.9}, {-4959.4,1392.9,17406.7}, {-5225.3,1528.9,18059.6}, {-5336.9,1732.9,18708.7},
    {-5379.8,1732.5,19671.9}, {-5398.3,1845.1,20389.0}, {-5695.2,1937.1,20876.8}, {-5744.0,1973.1,21185.0},
    {-6511.2,1976.9,21170.2}, {-6636.3,2044.9,21707.3},
}
local SummitCheckpoints = {}
for i, p in ipairs(SummitPoints) do
    SummitCheckpoints[i] = { number = i, position = Vector3.new(p[1], p[2], p[3]) }
end

local SummitTopPos  = Vector3.new(-6634.5, 2225.0, 22327.3)
local SummitBasePos = Vector3.new(49.6, 24.4, 1381.2)

local SummitRun = {
    enabled = false,
    running = false,
    inAir = false,
    status = "⏸️ Idle",
    loopCount = 0,
    summitCount = 0,
    lastReachedCP = 0,
}

local SummitSaved = {}
local summitLastLogAt = 0

local function summitLog(...) print("[Summit]", ...) end
local function summitLogf(...)
    if os.clock() - summitLastLogAt > 2 then
        summitLastLogAt = os.clock()
        print("[Summit]", ...)
    end
end

local function summitRoot()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function summitStat(name)
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local v = ls and ls:FindFirstChild(name)
    return v and tonumber(v.Value)
end

-- ============================================================
-- STEALTH / BYPASS
-- ============================================================
local Stealth = {
    lastPos = nil,
    lastMoveAt = 0,
    lastHeartbeat = 0,
    jitterPhase = 0,
    pulls = 0,
    stuckSince = nil,
}

local function stealthHeartbeat()
    local now = os.clock()
    if now - Stealth.lastHeartbeat < SummitCfg.Stealth.HeartbeatEvery then return end
    Stealth.lastHeartbeat = now

    pcall(function()
        local VU = game:GetService("VirtualUser")
        VU:CaptureController()
        VU:Button2Down(Vector2.new(0, 0))
        task.wait(0.02)
        VU:Button2Up(Vector2.new(0, 0))
    end)

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        -- gerak mikro 4 arah (lebih natural dari 1 arah)
        pcall(function() hum:Move(Vector3.new(0, 0, 0.05), false) end)
        task.wait(0.05)
        pcall(function() hum:Move(Vector3.new(0, 0, -0.05), false) end)
        task.wait(0.05)
        pcall(function() hum:Move(Vector3.new(0.05, 0, 0), false) end)
        task.wait(0.05)
        pcall(function() hum:Move(Vector3.zero, false) end)
    end
end

-- gerakan halus: pecah jarak jadi step kecil, jangan teleport instan
local function stealthMoveTo(root, targetPos, speed)
    local start = root.Position
    local dist = (targetPos - start).Magnitude
    if dist < 0.5 then return true end

    local cfg = SummitCfg.Stealth
    local minTime = math.max(cfg.MinFlightTime, dist / math.max(speed, 1))
    local totalTime = math.clamp(minTime, cfg.MinFlightTime, cfg.MaxFlightTime)
    local t0 = os.clock()

    while true do
        if not SummitRun.enabled then return false end
        local r = summitRoot()
        if not r then return false end

        local dt = task.wait()
        local elapsed = os.clock() - t0
        local alpha = math.clamp(elapsed / totalTime, 0, 1)

        -- smoothstep easing: tidak linear robot
        local ease = alpha * alpha * (3 - 2 * alpha)
        local base = start:Lerp(targetPos, ease)

        -- jitter halus
        Stealth.jitterPhase = Stealth.jitterPhase + dt * cfg.JitterFreq
        local jx = math.sin(Stealth.jitterPhase) * cfg.Jitter
        local jy = math.cos(Stealth.jitterPhase * 1.3) * cfg.Jitter * 0.5
        local jz = math.sin(Stealth.jitterPhase * 0.7) * cfg.Jitter
        local pos = base + Vector3.new(jx, jy, jz)

        r.CFrame = CFrame.new(pos)
        r.AssemblyLinearVelocity = Vector3.zero

        Stealth.lastPos = pos
        Stealth.lastMoveAt = os.clock()

        if alpha >= 1 then
            r.CFrame = CFrame.new(targetPos)
            return true
        end
    end
end

-- deteksi ketarik / stuck; return: "pull", jarak | "stuck" | nil
local function stealthGuard(expectedPos)
    local root = summitRoot()
    if not root then return nil end
    local cfg = SummitCfg.Stealth

    -- 1) jarak dari target
    if expectedPos then
        local d = (root.Position - expectedPos).Magnitude
        if d > cfg.PullDistance then
            Stealth.pulls = Stealth.pulls + 1
            return "pull", d
        end
    end

    -- 2) velocity aneh (server narik / teleport paksa)
    local vel = root.AssemblyLinearVelocity.Magnitude
    if vel > (cfg.VelocityLimit or 180) then
        Stealth.pulls = Stealth.pulls + 1
        return "pull", vel
    end

    -- 3) stuck
    if Stealth.lastPos then
        local moved = (root.Position - Stealth.lastPos).Magnitude
        if moved < 0.5 then
            Stealth.stuckSince = Stealth.stuckSince or os.clock()
            if os.clock() - Stealth.stuckSince > cfg.StuckTime then
                Stealth.stuckSince = nil
                return "stuck"
            end
        else
            Stealth.stuckSince = nil
        end
    end
    return nil
end

-- tidur yang langsung berhenti kalau dimatikan + heartbeat
local function summitSleep(t)
    local stop = os.clock() + t
    while SummitRun.enabled and RUNNING and os.clock() < stop do
        stealthHeartbeat()
        task.wait(math.min(0.1, math.max(0, stop - os.clock())))
    end
end

-- ═══ KUNCI / BUKA KUNCI karakter ═══
local function summitLockChar()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if hum then
        if SummitSaved.walk == nil then SummitSaved.walk = hum.WalkSpeed end
        if SummitSaved.jump == nil then SummitSaved.jump = hum.JumpPower end
        if SummitSaved.jumpHeight == nil then SummitSaved.jumpHeight = hum.JumpHeight end
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hum.JumpHeight = 0
        hum.PlatformStand = false
        hum.AutoRotate = false
    end
    if hrp then
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

local function summitUnlockChar()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if hum then
        local w, j, h = SummitSaved.walk, SummitSaved.jump, SummitSaved.jumpHeight
        if not w or w <= 1 then w = 16 end
        if not j or j <= 1 then j = 50 end
        if not h or h <= 0.5 then h = 7.2 end
        hum.WalkSpeed = w
        hum.JumpPower = j
        hum.JumpHeight = h
        hum.PlatformStand = false
        hum.AutoRotate = true
        hum.Sit = false
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        local cam = workspace.CurrentCamera
        if cam then pcall(function() cam.CameraSubject = hum end) end
    end
    if hrp then
        hrp.Anchored = false
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end

    SummitSaved.walk, SummitSaved.jump, SummitSaved.jumpHeight = nil, nil, nil
end

local SummitOffsets = {
    Vector3.new(0, 0, 0), Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 4), Vector3.new(0, 0, -4), Vector3.new(0, 3, 0),
}
local function summitOffset(n)
    if n < #SummitOffsets then return SummitOffsets[n + 1] end
    local k = n - #SummitOffsets
    local ang = math.rad(k * 60)
    local radius = math.min(6 + math.floor(k / 6) * 4, 30)
    return Vector3.new(math.cos(ang) * radius, 3, math.sin(ang) * radius)
end

-- ═══ PENGAMAN ANTI-JATUH ═══
local function summitFloorBelow(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    params.RespectCanCollide = true
    params.IgnoreWater = true
    return workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -SummitCfg.FloorCheckDepth, 0), params)
end

local function summitWaitFloor(pos, keepWaiting)
    local stop = os.clock() + SummitCfg.FloorTimeout
    local lastRequest = -10
    while os.clock() < stop do
        if keepWaiting and not SummitRun.enabled then return nil end
        local hit = summitFloorBelow(pos)
        if hit then return hit end
        if os.clock() - lastRequest > 1.5 then
            lastRequest = os.clock()
            task.spawn(function()
                pcall(function() LocalPlayer:RequestStreamAroundAsync(pos, 3) end)
            end)
        end
        task.wait(0.1)
    end
    return nil
end

-- ═══ TP STEP-BY-STEP + STEALTH ═══
local function summitTpFast(targetPos, label, offset, direct)
    local root = summitRoot()
    if not root then return false end

    local target = targetPos + Vector3.new(0, SummitCfg.TPHeight, 0) + (offset or Vector3.zero)
    local speed = SummitCfg.FlySpeeds[Shared.AutoSummit_Speed or "Medium"] or SummitCfg.FlySpeeds.Medium

    SummitRun.inAir = true
    root.Anchored = true
    root.AssemblyLinearVelocity = Vector3.zero

    local startPos = root.Position
    local hVec = Vector3.new(target.X - startPos.X, 0, target.Z - startPos.Z)
    local hDist = hVec.Magnitude

    -- ═══ BYPASS: gerak halus, bukan teleport instan ═══
    if not direct and hDist > 0.5 then
        -- turunkan kecepatan kalau terlalu tinggi (anti-cheat)
        local maxSpeed = SummitCfg.FlySpeeds[Shared.AutoSummit_Speed or "Medium"] or SummitCfg.FlySpeeds.Medium
        speed = math.min(speed, maxSpeed)
        SummitRun.status = string.format("%s 🛡️ stealth (%.0f studs)", label or "TP", hDist)
        local ok = stealthMoveTo(root, target, speed)
        if not ok then return false end
    else
        -- direct: snap instan (cuma untuk balik basecamp / ulang jalur)
        root.CFrame = CFrame.new(target)
        root.AssemblyLinearVelocity = Vector3.zero
    end

    stealthHeartbeat()

    pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 3) end)
    if not SummitRun.enabled then return false end

    local r = summitRoot()
    if not r then return false end
    r.CFrame = CFrame.new(target)
    r.AssemblyLinearVelocity = Vector3.zero

    SummitRun.status = (label or "TP") .. " ⏳ tunggu lantai..."
    local floor = summitWaitFloor(target, true)
    if not SummitRun.enabled then return false end
    r = summitRoot()
    if not r then return false end
    if not floor then
        SummitRun.status = (label or "TP") .. " ⚠️ lantai belum ada, ditahan"
        return false
    end

    r.CFrame = CFrame.new(target)
    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero
    r.Anchored = false

    -- kunci humanoid biar gak gerak sendiri (bukan anchor!)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hum.JumpHeight = 0
        hum.AutoRotate = false
        hum.PlatformStand = false
    end

    local dropStartY = r.Position.Y
    local elapsed = 0
    local landed = false
    while elapsed < 3.0 do
        if not SummitRun.enabled then return false end
        local rr = summitRoot()
        if not rr then return false end

        -- PENGAMAN 1: tembus lantai -> tarik balik + anchor sementara
        if rr.Position.Y < floor.Position.Y - 3 then
            rr.Anchored = true
            rr.AssemblyLinearVelocity = Vector3.zero
            rr.CFrame = CFrame.new(target)
            SummitRun.status = (label or "TP") .. " ⚠️ tembus lantai, ditarik balik"
            return false
        end

        -- PENGAMAN 2: mendarat = dekat lantai + diam
        local distToFloor = rr.Position.Y - floor.Position.Y
        if distToFloor <= 2.5 and rr.AssemblyLinearVelocity.Magnitude < 1.0 then
            landed = true
            break
        end

        task.wait(0.05)
        elapsed = elapsed + 0.05
    end

    if landed then
        SummitRun.status = (label or "TP") .. " 🦶 mendarat, tunggu trigger..."
        task.wait(0.6) -- diam 0.6s biar Touched / zona CP fire

        -- PENGAMAN 3: kalau selama diam malah jatuh lagi, tarik balik
        local rr = summitRoot()
        if rr and rr.Position.Y < floor.Position.Y - 3 then
            rr.Anchored = true
            rr.AssemblyLinearVelocity = Vector3.zero
            rr.CFrame = CFrame.new(target)
            SummitRun.status = (label or "TP") .. " ⚠️ jatuh lagi, ditarik balik"
            return false
        end

        -- PENGAMAN 3b: geser horizontal > 5 studs -> snap balik
        if rr then
            local hDist = Vector3.new(rr.Position.X - target.X, 0, rr.Position.Z - target.Z).Magnitude
            if hDist > 5 then
                rr.CFrame = CFrame.new(target.X, rr.Position.Y, target.Z)
                rr.AssemblyLinearVelocity = Vector3.zero
            end
        end
    else
        SummitRun.status = (label or "TP") .. " ⚠️ belum mendarat"
    end

    -- TIDAK di-anchor: biar fisika + Touched tetap jalan
    SummitRun.inAir = false
    local rFinal = summitRoot()
    if rFinal then
        Stealth.lastPos = rFinal.Position
    end
    return true
end

-- ============================================================
-- DETEKSI CP: 4 kondisi (leaderstats / timeout / stabil / loncat)
-- ============================================================
local SummitCP = {
    lastCPValue = nil,
    cpStuckSince = nil,
    stableSince = nil,
}

local function summitCPReached(cp)
    local cfg = SummitCfg.Stealth
    local v = summitStat("CP")

    -- 1) leaderstats normal
    if v and v >= cp.number then return true end

    -- 4) leaderstats loncat jauh (server set CP lebih tinggi dari target)
    if v and v > cp.number then
        return true
    end

    -- 2) leaderstats diam > timeout -> anggap lewat
    if v ~= nil then
        if SummitCP.lastCPValue == nil then
            SummitCP.lastCPValue = v
            SummitCP.cpStuckSince = os.clock()
        elseif v ~= SummitCP.lastCPValue then
            SummitCP.lastCPValue = v
            SummitCP.cpStuckSince = os.clock()
        elseif SummitCP.cpStuckSince and (os.clock() - SummitCP.cpStuckSince) >= cfg.CPStallTimeout then
            return true
        end
    end

    -- 3) HRP stabil di dekat CP
    local root = summitRoot()
    if root then
        local dist = (root.Position - (cp.position + Vector3.new(0, SummitCfg.TPHeight, 0))).Magnitude
        if dist <= cfg.CPStableRadius then
            if not SummitCP.stableSince then
                SummitCP.stableSince = os.clock()
            elseif (os.clock() - SummitCP.stableSince) >= cfg.CPStableTime then
                return true
            end
        else
            SummitCP.stableSince = nil
        end
    end
    return false
end

local function summitCPReset()
    SummitCP.lastCPValue = nil
    SummitCP.cpStuckSince = nil
    SummitCP.stableSince = nil
end

-- cadangan: lepas kunci, jalan kecil di sekitar CP + lompat
local function summitWalkTouch(cp)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = summitRoot()
    if not (hum and root) then return false end
    if not summitFloorBelow(root.Position) then return false end

    root.Anchored = false
    hum.WalkSpeed = 16
    hum.JumpPower = 50
    hum.JumpHeight = 7.2
    hum.AutoRotate = true

    local center = cp.position
    local spots = {
        Vector3.new(0, 0, 0), Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0),
        Vector3.new(0, 0, 4), Vector3.new(0, 0, -4), Vector3.new(0, 0, 0),
    }
    local reached = false
    for _, off in ipairs(spots) do
        if not SummitRun.enabled or reached then break end
        hum:MoveTo(center + off)
        hum.Jump = true
        local stop = os.clock() + 1.2
        while os.clock() < stop and SummitRun.enabled do
            if summitCPReached(cp) then reached = true break end
            local r = summitRoot()
            if not r then return false end
            if r.Position.Y < center.Y - 10 then
                r.CFrame = CFrame.new(center + Vector3.new(0, SummitCfg.TPHeight, 0))
                r.AssemblyLinearVelocity = Vector3.zero
                break
            end
            task.wait(0.1)
        end
    end

    if SummitRun.enabled then summitLockChar() end
    return reached
end

-- ============================================================
-- TP KE CP + GUARD + PAKSA LANJUT
-- ============================================================
local function summitTpToCP(cp, label, maxRetry, tryBase)
    summitCPReset()
    Stealth.pulls = 0
    local pullTimes = {}

    for attempt = 1, maxRetry do
        if not SummitRun.enabled then return false end

        local n = (tryBase or 0) + attempt - 1
        local targetBefore = cp.position + Vector3.new(0, SummitCfg.TPHeight, 0)
        summitTpFast(cp.position, string.format("%s (try %d/%d)", label, attempt, maxRetry), summitOffset(n))
        if not SummitRun.enabled then return false end

        -- ═══ GUARD: ketarik / stuck ═══
        local guard, extra = stealthGuard(targetBefore)
        if guard == "pull" then
            table.insert(pullTimes, os.clock())
            local recent = {}
            for _, t in ipairs(pullTimes) do
                if os.clock() - t <= (SummitCfg.Stealth.PullWindow or 3.0) then
                    table.insert(recent, t)
                end
            end
            pullTimes = recent

            SummitRun.status = string.format("%s ⚠️ ketarik (%.0f)", label, extra or 0)
            summitLogf(label .. " ketarik | jarak/vel =", math.floor(extra or 0),
                       "| pull dalam window =", #pullTimes)

            if #pullTimes >= (SummitCfg.Stealth.MaxPullsInWindow or 2) then
                SummitRun.status = label .. " ⏭️ ketarik beruntun, paksa lanjut"
                SummitRun.lastReachedCP = cp.number
                return true
            end

            task.wait(SummitCfg.Stealth.PullRetryWait)
        elseif guard == "stuck" then
            SummitRun.status = label .. " 🧊 stuck, recovery..."
            local r = summitRoot()
            if r then
                r.Anchored = true
                r.CFrame = CFrame.new(r.Position + Vector3.new(0, 6, 0))
                task.wait(0.4)
                r.CFrame = CFrame.new(targetBefore)
            end
            stealthHeartbeat()
        end

        -- ═══ LOOP TUNGGU + LOCK POSISI ═══
        local reached = false
        local waitCount = (cp.number == 15) and 30 or 20
        local lockRadius = SummitCfg.Stealth.LockRadius or 3
        local lockDropY = SummitCfg.Stealth.LockDropY or 3
        local lockInterval = SummitCfg.Stealth.LockInterval or 0.05

        for _ = 1, waitCount do
            if summitCPReached(cp) then reached = true break end

            -- ═══ LOCK POSISI: snap balik tiap frame kalau geser/jatuh ═══
            local rr = summitRoot()
            if rr then
                local hDist = Vector3.new(rr.Position.X - targetBefore.X, 0,
                                          rr.Position.Z - targetBefore.Z).Magnitude
                local dropY = targetBefore.Y - rr.Position.Y

                if hDist > lockRadius or dropY > lockDropY then
                    rr.Anchored = true
                    rr.AssemblyLinearVelocity = Vector3.zero
                    rr.AssemblyAngularVelocity = Vector3.zero
                    rr.CFrame = CFrame.new(targetBefore)
                    task.wait(0.1)
                    rr.Anchored = false
                end
            end

            if stealthGuard(targetBefore) then break end
            task.wait(lockInterval)
        end

        if not reached and SummitRun.enabled then
            SummitRun.status = label .. " 🚶 coba jalan di CP..."
            reached = summitWalkTouch(cp)
        end

        if reached then
            SummitRun.status = label .. " ✅ kesentuh"
            SummitRun.lastReachedCP = cp.number
            return true
        end

        -- jeda acak biar pola tidak robot
        local cfg = SummitCfg.Stealth
        local rnd = math.random(cfg.RandomWaitMin * 1000, cfg.RandomWaitMax * 1000) / 1000
        SummitRun.status = string.format("%s ❌ retry %d/%d (jeda %.1fs)", label, attempt, maxRetry, rnd)
        task.wait(rnd)
    end
    return false
end

-- jarak datar yang masih harus diterbangi setelah CP ke-i sampai summit
local function summitDistanceLeft(i)
    local total = 0
    for k = i, #SummitCheckpoints do
        local a = SummitCheckpoints[k].position
        local nextCp = SummitCheckpoints[k + 1]
        local b = nextCp and nextCp.position or SummitTopPos
        total = total + Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
    end
    return total
end

-- ═══ BACK TO BC ═══
local function summitIsBackText(text)
    local t = tostring(text):lower():gsub("<.->", ""):gsub("[^%a]", "")
    for _, key in ipairs({ "backtobc", "backbc", "backtobase", "balikbc", "balikbasecamp", "kembalikebasecamp", "basecamp" }) do
        if t:find(key, 1, true) then return true end
    end
    return false
end

local function summitFindBackBC()
    local root = summitRoot()
    if not root then return nil end
    local best, bestDist = nil, 1500

    for _, obj in ipairs(workspace:GetDescendants()) do
        local part
        if obj:IsA("BasePart") and summitIsBackText(obj.Name) then
            part = obj
        elseif obj:IsA("Model") and summitIsBackText(obj.Name) then
            part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
        elseif (obj:IsA("TextLabel") or obj:IsA("TextButton")) and summitIsBackText(obj.Text) then
            local gui = obj:FindFirstAncestorWhichIsA("LayerCollector")
            local adornee = gui and (gui:IsA("SurfaceGui") or gui:IsA("BillboardGui")) and gui.Adornee
            part = (adornee and adornee:IsA("BasePart")) and adornee or obj:FindFirstAncestorWhichIsA("BasePart")
        elseif obj:IsA("ProximityPrompt") and (summitIsBackText(obj.ActionText) or summitIsBackText(obj.ObjectText)) then
            part = obj:FindFirstAncestorWhichIsA("BasePart")
        end

        if part then
            local d = (part.Position - root.Position).Magnitude
            if d < bestDist then best, bestDist = part, d end
        end
    end
    return best
end

local function summitGateTarget(sign)
    local model = sign:FindFirstAncestorWhichIsA("Model")
    if model then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("TouchTransmitter") and d.Parent:IsA("BasePart") then
                return d.Parent, d.Parent.Position
            end
        end
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, sign }
    params.RespectCanCollide = true
    local hit = workspace:Raycast(sign.Position, Vector3.new(0, -40, 0), params)
    return sign, hit and (hit.Position + Vector3.new(0, 3, 0)) or sign.Position
end

local function summitBackToBC()
    SummitRun.status = "🔎 Cari Back to BC..."
    local part = summitFindBackBC()
    if not part then
        summitLog("Back to BC tidak ketemu di sekitar summit")
        return false
    end
    summitLog("Back to BC ketemu:", part:GetFullName())
    local sign = part
    local origin
    part, origin = summitGateTarget(sign)

    local function moved()
        local r = summitRoot()
        return r ~= nil and (r.Position - origin).Magnitude > 150
    end

    for attempt = 1, 4 do
        if not SummitRun.enabled then return false end
        if moved() then return true end
        SummitRun.status = "🏠 Sentuh Back to BC (try " .. attempt .. ")"
        summitTpFast(origin, "🏠 Back to BC")
        if moved() then return true end

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local r = summitRoot()
        if hum and r and summitFloorBelow(r.Position) then
            r.Anchored = false
            hum.WalkSpeed = 16
            local look = sign.CFrame.LookVector
            local right = sign.CFrame.RightVector
            local axis = sign.Size.X >= sign.Size.Z and look or right
            for _, off in ipairs({ axis * 6, axis * -6, axis * 6 }) do
                if moved() or not SummitRun.enabled then break end
                hum:MoveTo(origin + off)
                task.wait(0.8)
            end
            r = summitRoot()
            if r and not moved() and firetouchinterest then
                pcall(function()
                    firetouchinterest(r, part, 0)
                    task.wait(0.1)
                    firetouchinterest(r, part, 1)
                end)
            end
            local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and fireproximityprompt and not moved() then
                pcall(fireproximityprompt, prompt)
            end
        end

        for _ = 1, 20 do
            if moved() then return true end
            task.wait(0.15)
        end
        if SummitRun.enabled then summitLockChar() end
    end
    return false
end

-- ============================================================
-- MAIN LOOP
-- ============================================================
local function summitMainLoop()
    SummitRun.status = "⏳ Render..."
    summitSleep(SummitCfg.StartRenderDelay)

    while SummitRun.enabled and RUNNING do
        SummitRun.loopCount = SummitRun.loopCount + 1
        local n = SummitRun.loopCount

        local cp0 = summitStat("CP")
        local i = (cp0 and cp0 >= 0 and cp0 <= #SummitCheckpoints) and (cp0 + 1) or 1
        summitLog("Loop #" .. n .. " mulai dari CP " .. i .. " (leaderstats CP = " .. tostring(cp0) .. ")")

        local tries = 0
        local loopStart = os.clock()
        local deadline = loopStart + SummitCfg.SummitAt * (#SummitCheckpoints - i + 1) / #SummitCheckpoints

        while i <= #SummitCheckpoints do
            if not SummitRun.enabled or not RUNNING then return end
            stealthHeartbeat()
            local cp = SummitCheckpoints[i]
            SummitRun.status = "🏔️ Loop #" .. n .. " — CP " .. cp.number

            local ok = summitTpToCP(cp, "CP " .. cp.number, SummitCfg.MaxRetryPerCP, tries)
            if ok then
                tries = 0
                local speed = SummitCfg.FlySpeeds[Shared.AutoSummit_Speed or "Medium"] or SummitCfg.FlySpeeds.Medium
                local free = deadline - os.clock() - summitDistanceLeft(i) / speed
                local pause = math.max(SummitCfg.MinWaitBetweenCP, free / (#SummitCheckpoints - i + 1))
                SummitRun.status = string.format("⏱️ CP %d done, jeda %.1fs", cp.number, pause)
                summitSleep(pause)
                i = i + 1
            else
                if not SummitRun.enabled then return end
                tries = tries + SummitCfg.MaxRetryPerCP
                SummitRun.status = "🔄 CP " .. cp.number .. " belum kesentuh, ulangi jalur..."
                local prev = SummitCheckpoints[i - 1]
                summitTpFast(prev and prev.position or SummitBasePos, "↩️ Ulang jalur")
                summitSleep(1.0)
            end
        end

        if not SummitRun.enabled or not RUNNING then return end

        -- SUMMIT
        SummitRun.status = "⭐ Loop #" .. n .. " — SUMMIT"
        local before = summitStat("SUMMIT") or 0
        local reachedAt

        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local sv = ls and ls:FindFirstChild("SUMMIT")
        local conn = sv and sv.Changed:Connect(function()
            if not reachedAt and (summitStat("SUMMIT") or 0) > before then
                reachedAt = os.clock()
            end
        end)

        for attempt = 1, 5 do
            if not SummitRun.enabled then break end
            summitTpFast(SummitTopPos, "SUMMIT (try " .. attempt .. ")", summitOffset(attempt - 1))
            for _ = 1, 30 do
                if not reachedAt and (summitStat("SUMMIT") or 0) > before then
                    reachedAt = os.clock()
                end
                if reachedAt then break end
                task.wait(0.1)
            end
            if reachedAt then break end
        end
        if conn then conn:Disconnect() end
        if not SummitRun.enabled or not RUNNING then return end

        if reachedAt then
            SummitRun.summitCount = SummitRun.summitCount + 1
            summitLog(string.format("SUMMIT di detik %.1f | total sesi ini: %d",
                reachedAt - loopStart, SummitRun.summitCount))
        else
            SummitRun.status = "⚠️ Summit gak kesentuh, tetap balik ke basecamp"
        end

        summitSleep(SummitCfg.SummitWaitBeforeReturn)
        if not SummitRun.enabled or not RUNNING then return end

        SummitRun.status = "🏠 Balik ke basecamp..."
        if summitBackToBC() then
            SummitRun.inAir = false
            summitSleep(1.0)
            if SummitRun.enabled then summitLockChar() end
        elseif SummitRun.enabled then
            summitTpFast(SummitBasePos, "🏠 Basecamp", nil, true)
        end
        summitSleep(SummitCfg.WaitAtBase)
    end
end

local function summitFinish()
    if SummitRun.inAir then
        local cpNum = summitStat("CP") or 0
        local cp = SummitCheckpoints[cpNum]
        local spots = { cp and cp.position or SummitBasePos, SummitBasePos }
        for _, p in ipairs(spots) do
            local root = summitRoot()
            if not root then break end
            local target = p + Vector3.new(0, SummitCfg.TPHeight, 0)
            root.Anchored = true
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(target)
            if summitWaitFloor(target, false) then break end
        end
        summitLog("berhenti di tengah jalan -> dibawa ke titik aman")
        SummitRun.inAir = false
    end
    summitUnlockChar()
end

local function summitThread()
    SummitRun.running = true
    while SummitRun.enabled and RUNNING do
        local ok, err = pcall(summitMainLoop)
        if ok then break end
        warn("[Summit] error (diulang 2 detik lagi):", err)
        summitSleep(2)
    end
    SummitRun.enabled = false
    pcall(summitFinish)
    SummitRun.status = "⏸️ Idle"
    SummitRun.running = false
end

function Features.startAutoSummit()
    if Features._autoSummitStarted then return end
    Features._autoSummitStarted = true

    if Shared.AutoSummit_Speed == nil then Shared.AutoSummit_Speed = "Medium" end

    task.spawn(function()
        while RUNNING do
            task.wait(0.3)
            Shared.AutoSummit_CP = summitStat("CP")
            Shared.AutoSummit_Status = SummitRun.status
            local wantOn = Shared.AutoSummit_Enabled == true

            if wantOn and not SummitRun.enabled then
                if not SummitRun.running then
                    summitLog("ON | CP =", summitStat("CP"), "| SUMMIT =", summitStat("SUMMIT"))
                    if summitStat("CP") == nil then
                        warn("[Summit] leaderstats.CP tidak ketemu -> pakai cek jarak sebagai cadangan")
                    end
                    summitLockChar()
                    SummitRun.enabled = true
                    SummitRun.status = "🚀 Starting..."
                    task.spawn(summitThread)
                end
            elseif not wantOn and SummitRun.enabled then
                summitLog("OFF | di udara:", SummitRun.inAir)
                SummitRun.enabled = false
                SummitRun.status = "⏹ Stopping..."
            end
        end
    end)

    track(LocalPlayer.CharacterAdded:Connect(function()
        SummitSaved.walk, SummitSaved.jump, SummitSaved.jumpHeight = nil, nil, nil
        if SummitRun.enabled then
            task.wait(2)
            if SummitRun.enabled then summitLockChar() end
        end
    end))

    Features._summitStop = function()
        SummitRun.enabled = false
        if not SummitRun.running then pcall(summitUnlockChar) end
    end

    _G.VRILZ_SummitState = SummitRun
end

-- ============================================================
-- 🚶 AUTO WALK — isinya di walksenadi.lua
-- Kontrol : Shared.AutoWalk_Enabled
-- ============================================================
local WALK_URL = "https://raw.githubusercontent.com/anakpungut014-sys/projectvh/main/walksenadi.lua"

function Features.startAutoWalk()
    if Features._autoWalkStarted then return end
    Features._autoWalkStarted = true

    -- diunduh di thread sendiri biar fitur lain gak nunggu
    task.spawn(function()
        local ok, err = pcall(function()
            local chunk = assert(loadstring(game:HttpGet(WALK_URL)))
            if not RUNNING then return end
            chunk()(Shared, track, function() return RUNNING end)
        end)
        if not ok then
            Features._autoWalkStarted = false
            warn("[VRILZ] gagal memuat walksenadi.lua:", err)
            if Shared.Notify then Shared.Notify("Auto Walk gagal dimuat", "error") end
        end
    end)
end

-- ============================================================
-- FEATURES.STOP / FEATURES.INIT
-- ============================================================
function Features.Stop()
    RUNNING = false
    if Shared then
        Shared.AutoFish_Enabled = false
        Shared.AutoSummit_Enabled = false
        Shared.AutoWalk_Enabled = false
    end
    if Features._summitStop then pcall(Features._summitStop) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end

function Features.Init(sharedState)
    -- matikan instance lama (kalau script di-execute ulang), lalu daftarkan instance ini
    if ENV.VRILZ_FeaturesStop and ENV.VRILZ_FeaturesStop ~= Features.Stop then
        pcall(ENV.VRILZ_FeaturesStop)
    end
    ENV.VRILZ_FeaturesStop = Features.Stop

    Shared = sharedState
    Shared.IsRod = isRod -- dipakai UI untuk buka gembok

    _G.VRILZ_Shared = Shared
    _G.VRILZ_UI_Shared = Shared

    if Shared.AutoFish_Enabled == nil then Shared.AutoFish_Enabled = false end

    local function start(name, fn)
        local ok, err = pcall(fn)
        if not ok then warn("[VRILZ] gagal start " .. name .. ":", err) end
    end
    start("AntiAFK", Features.startAntiAFK)
    start("AutoFish", Features.startAutoFish)
    start("AutoSummit", Features.startAutoSummit)
    start("AutoWalk", Features.startAutoWalk)
end

_G.VRILZ_Features = Features

return Features
