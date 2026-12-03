-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.0
-- Anti-AFK + Auto Fish (dikontrol dari UI lewat Shared)
-- ============================================================

local Features = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- ANTI-AFK (FINAL v5) — SAFE, ANTI-KICK, ANTI-DOUBLE-FIRE
-- ============================================================
function Features.startAntiAFK()
    if Features._antiAFKStarted then return end
    Features._antiAFKStarted = true

    local VirtualUser = game:GetService("VirtualUser")
    if not Shared then Shared = {} end
    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end

    local _actionBusy = false

    -- Anti-AFK jangan ganggu Auto Fish yang lagi jalan
    local function isAnyFeatureBusy()
        return Shared.AutoFish_Enabled == true or Shared.AutoSummit_Enabled == true
    end

    local function doAntiAFKAction()
        if Shared.AntiAFK_Enabled == false then return end
        if _actionBusy then return end
        _actionBusy = true

        -- 1) VirtualUser capture (wajib, biar Roblox detect activity)
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0))
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.new(0, 0))
        end)

        -- 2) Movement beneran (dilewati kalau Auto Fish aktif)
        if not isAnyFeatureBusy() then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                local dirs = {
                    Vector3.new(0, 0, -1),
                    Vector3.new(1, 0, 0),
                    Vector3.new(0, 0, 1),
                    Vector3.new(-1, 0, 0),
                }
                for _, d in ipairs(dirs) do
                    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if not h or h.SeatPart or h.PlatformStand then break end
                    pcall(function() h:Move(d, false) end)
                    task.wait(0.15)
                end
                local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if h2 and not h2.SeatPart then
                    pcall(function() h2:Move(Vector3.new(0, 0, 0), false) end)
                end
            end
        end

        -- 3) Jump sekali (kalau aman)
        if not isAnyFeatureBusy() then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                pcall(function() hum.Jump = true end)
            end
        end

        -- 4) Mouse move (kalau ada)
        if type(mousemoverel) == "function" then
            pcall(function() mousemoverel(10, 10) end)
            task.wait(0.05)
            pcall(function() mousemoverel(-10, -10) end)
        end

        task.delay(0.3, function() _actionBusy = false end)
    end

    -- 1. IDLED LISTENER (Roblox fire ~20 detik sekali)
    LocalPlayer.Idled:Connect(function()
        task.spawn(function()
            if Shared.AntiAFK_Enabled == false then return end
            doAntiAFKAction()
        end)
    end)

    -- 2. PERIODIC 60 detik
    task.spawn(function()
        task.wait(20)
        while true do
            task.wait(60)
            if Shared.AntiAFK_Enabled ~= false then
                doAntiAFKAction()
            end
        end
    end)

    -- 3. RESPAWN SAFETY
    LocalPlayer.CharacterAdded:Connect(function()
        _actionBusy = false
    end)
end

-- ============================================================
-- AUTO FISH (dari VRILZ AUTO FISH v6)
-- Auto bawaan game + minigame instan
-- Kontrol: Shared.AutoFish_Enabled  | Status: Shared.AutoFish_Status
-- ============================================================
function Features.startAutoFish()
    if Features._autoFishStarted then return end
    Features._autoFishStarted = true

    local RS = game:GetService("ReplicatedStorage")
    local PG = LocalPlayer:WaitForChild("PlayerGui")

    local DELAY = 0.15   -- jeda sebelum minigame diselesaikan (naikkan kalau server menolak)
    local EXTRA = 3      -- tap tambahan

    local fish, toggleFn, mini, ms = nil, nil, nil, nil
    local ready = false
    local busy = false
    local lastPress = 0
    local lastSetup = 0
    local caught = 0
    local wasOn = false

    Shared.AutoFish_Status = "Idle"

    local function setStatus(s)
        if Shared then Shared.AutoFish_Status = s end
    end

    -- ===== cari state + toggle milik game =====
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
        if not ok or typeof(s) ~= "Instance" then return false end
        return s.Name == "FishingSystem" and s:IsA("LocalScript")
    end

    -- ===== selesaikan minigame =====
    local function finishMini()
        if busy then return end
        busy = true
        setStatus("Minigame instan...")
        task.wait(DELAY)
        if ms and ms.active then
            local wasAuto = ms.isAutoMode
            ms.isAutoMode = false
            local need = (tonumber(ms.requiredTaps) or 12) + EXTRA
            for _ = 1, need do
                if not ms.active then break end
                pcall(mini.HandleClick)
            end
            if ms.active then ms.isAutoMode = wasAuto end
        end
        busy = false
    end

    local function setup()
        if not (getgc and debug and debug.getconstants and debug.getupvalues and getfenv and iscclosure) then
            return false, "Executor tidak support"
        end

        for _, f in ipairs(getgc(true)) do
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
        if not fish then return false, "State game tidak ketemu" end

        pcall(function()
            mini = require(RS.FishingSystem.FishingModules.MinigameSystem)
        end)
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

        -- hitung ikan
        pcall(function()
            RS.FishingSystem.FishCaughtResult.OnClientEvent:Connect(function()
                caught = caught + 1
            end)
        end)

        -- deteksi minigame tiap frame
        RunService.Heartbeat:Connect(function()
            if Shared.AutoFish_Enabled and ms and ms.active and not ms.finished and not busy then
                task.spawn(finishMini)
            end
        end)

        return true
    end

    -- ===== equip rod =====
    local function isRod(t)
        if not t or not t:IsA("Tool") then return false end
        for _, a in ipairs({"RodType", "RodId", "RodName", "IsRod", "Rod", "FXKey"}) do
            if t:GetAttribute(a) ~= nil then return true end
        end
        local n = t.Name:lower()
        return n:find("rod") ~= nil or n:find("pancing") ~= nil or n:find("fishing") ~= nil
    end

    local function equippedRod()
        local c = LocalPlayer.Character
        if not c then return nil end
        for _, t in ipairs(c:GetChildren()) do
            if isRod(t) then return t end
        end
        return nil
    end

    local function equipRod()
        if equippedRod() then return true end
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local c = LocalPlayer.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if not bp or not hum then return false end
        for _, t in ipairs(bp:GetChildren()) do
            if isRod(t) then
                pcall(function() hum:EquipTool(t) end)
                task.wait(0.5)
                return equippedRod() ~= nil
            end
        end
        return false
    end

    -- ===== deteksi rod (jalan terus, walau Auto Fish OFF) =====
    Shared.AutoFish_RodEquipped = false
    task.spawn(function()
        local miss = 0
        while true do
            task.wait(0.2)
            if equippedRod() then
                miss = 0
                Shared.AutoFish_RodEquipped = true
            else
                miss = miss + 0.2
                -- jeda 1 detik biar gak kedip-kedip pas animasi game
                if miss >= 1 then
                    Shared.AutoFish_RodEquipped = false
                    if Shared.AutoFish_Enabled == true then
                        Shared.AutoFish_Enabled = false
                    end
                end
            end
        end
    end)
    
    -- ===== nyalakan / matikan Auto bawaan game =====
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

    -- ===== loop utama =====
    task.spawn(function()
        while true do
            task.wait(0.2)
            local on = Shared and Shared.AutoFish_Enabled == true

            if on then
                if not ready then
                    if os.clock() - lastSetup > 5 then
                        lastSetup = os.clock()
                        setStatus("Mencari state game...")
                        local ok, err = setup()
                        if ok then
                            ready = true
                        else
                            setStatus("❌ " .. tostring(err))
                            if Shared.Notify then
                                Shared.Notify("Auto Fish: " .. tostring(err), "error")
                            end
                        end
                    end
                else
                    wasOn = true
                    if not equipRod() then
                        setStatus("Rod tidak ketemu")
                    else
                        if not fish.isAutoFishing and os.clock() - lastPress > 1.5 then
                            lastPress = os.clock()
                            setStatus("Menyalakan Auto...")
                            setAuto(true)
                        elseif fish.isAutoFishing and not busy then
                            setStatus("Jalan | ikan: " .. caught)
                        end
                    end
                end
            elseif wasOn then
                wasOn = false
                setStatus("Idle")
                if ready then setAuto(false) end
            end
        end
    end)
end

-- ============================================================
-- AUTO SUMMIT (CP1-21, CP21 = Summit)
-- Kontrol: Shared.AutoSummit_Enabled
-- Status : Shared.AutoSummit_Status / CurrentCP / SummitCount / LeaderCP
-- Manual : Shared.AutoSummit_ManualCP (dari dropdown, dipakai sekali lalu di-nil-kan)
-- ============================================================
function Features.startAutoSummit()
    if Features._autoSummitStarted then return end
    Features._autoSummitStarted = true

    local RS = game:GetService("ReplicatedStorage")

    local CPS = {
        {number=1,  position=Vector3.new(5.05, -4.92, -521.93)},
        {number=2,  position=Vector3.new(20.60, -3.58, -1297.31)},
        {number=3,  position=Vector3.new(639.94, 121.88, -1645.38)},
        {number=4,  position=Vector3.new(1580.31, 74.44, -1635.54)},
        {number=5,  position=Vector3.new(1286.38, 249.22, -2317.66)},
        {number=6,  position=Vector3.new(511.13, 249.22, -3002.58)},
        {number=7,  position=Vector3.new(78.09, 620.14, -3109.27)},
        {number=8,  position=Vector3.new(-663.81, 620.22, -3287.10)},
        {number=9,  position=Vector3.new(-1388.03, 720.22, -3579.00)},
        {number=10, position=Vector3.new(-1145.31, 976.22, -4482.47)},
        {number=11, position=Vector3.new(-891.00, 976.22, -5248.00)},
        {number=12, position=Vector3.new(-897.26, 1379.23, -5584.32)},
        {number=13, position=Vector3.new(-1392.26, 1379.23, -6144.84)},
        {number=14, position=Vector3.new(-2365.83, 1460.60, -6593.05)},
        {number=15, position=Vector3.new(-3057.88, 1197.45, -6939.48)},
        {number=16, position=Vector3.new(-3803.11, 1179.01, -7183.72)},
        {number=17, position=Vector3.new(-4621.34, 1187.86, -7617.76)},
        {number=18, position=Vector3.new(-5137.37, 1043.22, -7120.19)},
        {number=19, position=Vector3.new(-5915.61, 1044.22, -7189.11)},
        {number=20, position=Vector3.new(-6654.00, 1044.22, -7219.00)},
        {number=21, position=Vector3.new(-7048.89, 1372.00, -7211.74)},
    }
    local SUMMIT_N = #CPS
    local BackBCPos = Vector3.new(-6834.07, 1317.09, -9902.57)

    -- ⭐ PRESET KECEPATAN (Medium = settingan lama kamu)
    local SPEED_PRESETS = {
        Low = {
            StepDistance    = 10,    -- loncat kecil-kecil
            WaitBetweenStep = 0.25,  -- jeda antar loncat lama
            WaitBetweenCP   = 6,     -- diem lama di tiap CP
            SummitHold      = 10,    -- diem di summit
            BCHold          = 10,    -- diem di BC
        },
        Medium = {
            StepDistance    = 30,
            WaitBetweenStep = 0.08,
            WaitBetweenCP   = 2.5,
            SummitHold      = 5,
            BCHold          = 5,
        },
        High = {
            StepDistance    = 60,
            WaitBetweenStep = 0.04,
            WaitBetweenCP   = 1,
            SummitHold      = 3,
            BCHold          = 3,
        },
    }

    local Cfg = {
        StepDistance     = 30,
        TPHeight         = 5,
        WaitBetweenStep  = 0.08,
        WaitBetweenCP    = 2.5,
        CPTolerance      = 30,
        MaxRetryPerCP    = 5,
        StartRenderDelay = 2,
        SummitHold       = 5,
        BCHold           = 5,
    }

    local function applySpeed()
        local p = SPEED_PRESETS[Shared.AutoSummit_Speed or "Medium"] or SPEED_PRESETS.Medium
        Cfg.StepDistance    = p.StepDistance
        Cfg.WaitBetweenStep = p.WaitBetweenStep
        Cfg.WaitBetweenCP   = p.WaitBetweenCP
        Cfg.SummitHold      = p.SummitHold
        Cfg.BCHold          = p.BCHold
    end

    if Shared.AutoSummit_Speed == nil then Shared.AutoSummit_Speed = "Medium" end
    applySpeed()

    local saved = {}
    local summitCount = 0
    local runId = 0

    Shared.AutoSummit_Status = "Idle"
    Shared.AutoSummit_CurrentCP = 0
    Shared.AutoSummit_SummitCount = 0
    Shared.AutoSummit_LeaderCP = nil

    local function on() return Shared and Shared.AutoSummit_Enabled == true end
    local function setStatus(s) if Shared then Shared.AutoSummit_Status = s end end

    local function getHRP()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getLeaderstatCP()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local cp = ls and ls:FindFirstChild("Checkpoint")
        if not cp then return nil end
        local n = tonumber(cp.Value)
        if not n or n < 0 then return nil end
        return n
    end

    local function lockChar()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then
            if saved.walk == nil then saved.walk = hum.WalkSpeed end
            if saved.jump == nil then saved.jump = hum.JumpPower end
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hum.PlatformStand = true
        end
        if hrp then
            hrp.Anchored = true
            hrp.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local function unlockChar()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then
            if saved.walk ~= nil then hum.WalkSpeed = saved.walk end
            if saved.jump ~= nil then hum.JumpPower = saved.jump end
            hum.PlatformStand = false
        end
        if hrp then hrp.Anchored = false end
        saved = {}
    end

    local function tpByStuds(targetPos, label)
        local hrp = getHRP()
        if not hrp then return false end

        local target = targetPos + Vector3.new(0, Cfg.TPHeight, 0)
        local startPos = hrp.Position
        local totalDist = (target - startPos).Magnitude
        local steps = math.max(1, math.ceil(totalDist / Cfg.StepDistance))

        local dir = target - startPos
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) else dir = dir.Unit end

        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero

        for i = 1, steps do
            if not on() then return false end
            local r = getHRP()
            if not r then return false end
            local dist = math.min(Cfg.StepDistance * i, totalDist)
            local pos = startPos + dir * dist
            r.CFrame = CFrame.new(Vector3.new(pos.X, target.Y, pos.Z))
            r.AssemblyLinearVelocity = Vector3.zero
            setStatus(string.format("%s [%d/%d]", label or "TP", i, steps))
            task.wait(Cfg.WaitBetweenStep)
        end

        local r = getHRP()
        if r then
            r.CFrame = CFrame.new(target)
            r.AssemblyLinearVelocity = Vector3.zero
            r.Anchored = false
            local dropStartY = r.Position.Y
            local dropElapsed = 0
            while dropElapsed < 2.0 do
                if not on() then break end
                local rr = getHRP()
                if not rr then break end
                if (dropStartY - rr.Position.Y) >= 12 then break end
                if rr.AssemblyLinearVelocity.Magnitude < 0.5 and dropElapsed > 0.3 then break end
                task.wait(0.05)
                dropElapsed += 0.05
            end
            local rFinal = getHRP()
            if rFinal and on() then
                rFinal.Anchored = true
                rFinal.AssemblyLinearVelocity = Vector3.zero
            end
        end
        return true
    end

    local function tpToCP(cp, label, maxRetry)
        maxRetry = maxRetry or Cfg.MaxRetryPerCP
        local goal = cp.position + Vector3.new(0, Cfg.TPHeight, 0)
        for attempt = 1, maxRetry do
            if not on() then return false end
            tpByStuds(cp.position, label .. " (try " .. attempt .. ")")
            task.wait(0.15)
            local hrp = getHRP()
            if hrp then
                local dist = (hrp.Position - goal).Magnitude
                if dist <= Cfg.CPTolerance then
                    setStatus(string.format("%s ✅ (dist: %d)", label, math.floor(dist)))
                    return true
                end
                setStatus(string.format("%s ❌ missed (%d), retry %d/%d", label, math.floor(dist), attempt, maxRetry))
                task.wait(0.3)
            end
        end
        local hrp = getHRP()
        if hrp then
            hrp.CFrame = CFrame.new(goal)
            task.wait(0.3)
        end
        return true
    end

    local function resetToBC()
        local cpe = RS:FindFirstChild("CPEvents")
        local r1 = cpe and cpe:FindFirstChild("ResetToBC")
        if r1 and pcall(function() r1:FireServer() end) then return true end
        local r2 = RS:FindFirstChild("ResetCPEvent")
        if r2 and pcall(function() r2:FireServer() end) then return true end
        return false
    end

    local function resolveStartCP()
        local lsCP = getLeaderstatCP()
        if not lsCP then return 1, "no leaderstats" end
        if lsCP >= SUMMIT_N then return 1, "leaderstats CP " .. lsCP .. " → loop baru CP 1" end
        return lsCP + 1, "leaderstats CP " .. lsCP .. " → mulai CP " .. (lsCP + 1)
    end

    local function mainLoop(myId)
        local function alive() return on() and runId == myId end

        for i = Cfg.StartRenderDelay, 1, -1 do
            if not alive() then return end
            setStatus("⏳ Render... (" .. i .. "s)")
            task.wait(1)
        end

        local loopCount = 0
        while alive() do
            loopCount += 1
            applySpeed()

            local manual = Shared.AutoSummit_ManualCP
            local startNum, reason
            if manual then
                startNum = math.clamp(manual, 1, SUMMIT_N)
                reason = "manual → mulai CP " .. startNum
                Shared.AutoSummit_ManualCP = nil
            else
                startNum, reason = resolveStartCP()
            end
            startNum = math.clamp(startNum, 1, SUMMIT_N)

            setStatus("🚀 Loop #" .. loopCount .. " — " .. reason)
            task.wait(1)

            for i = startNum, SUMMIT_N do
                if not alive() then return end
                local cp = CPS[i]
                Shared.AutoSummit_CurrentCP = cp.number

                local lsCP = getLeaderstatCP()
                if not manual and lsCP and cp.number <= lsCP and cp.number ~= SUMMIT_N then
                    setStatus("⏭️ Skip CP " .. cp.number .. " (udah lewat)")
                    task.wait(0.3)
                    continue
                end

                if i == SUMMIT_N then
                    setStatus("⭐ Loop #" .. loopCount .. " — SUMMIT")
                    if tpToCP(cp, "SUMMIT", 3) then
                        summitCount += 1
                        Shared.AutoSummit_SummitCount = summitCount
                        for s = Cfg.SummitHold, 1, -1 do
                            if not alive() then return end
                            setStatus("⭐ Summit! Diam " .. s .. "s...")
                            task.wait(1)
                        end
                    end
                else
                    setStatus("🏔️ Loop #" .. loopCount .. " — CP " .. cp.number)
                    tpToCP(cp, "CP " .. cp.number, Cfg.MaxRetryPerCP)
                    task.wait(Cfg.WaitBetweenCP)
                end
            end

            if not alive() then return end

            setStatus("🏠 Reset ke BC...")
            if not resetToBC() then
                setStatus("⚠️ Remote gagal, TP manual...")
                tpByStuds(BackBCPos, "🏠 BackBC")
            end

            for s = Cfg.BCHold, 1, -1 do
                if not alive() then return end
                setStatus("🏠 Di BC, diam " .. s .. "s...")
                task.wait(1)
            end

            Shared.AutoSummit_CurrentCP = 0
        end
    end

    -- Watcher: baca toggle dari UI + update leaderstats ke Shared (buat dropdown)
    task.spawn(function()
        local wasOn = false
        local acc = 0
        while true do
            task.wait(0.2)

            acc += 0.2
            if acc >= 0.4 then
                acc = 0
                Shared.AutoSummit_LeaderCP = getLeaderstatCP()
                applySpeed()
            end

            local isOn = on()
            if isOn and not wasOn then
                wasOn = true
                runId += 1
                lockChar()
                local id = runId
                task.spawn(mainLoop, id)
            elseif not isOn and wasOn then
                wasOn = false
                runId += 1
                unlockChar()
                setStatus("Idle")
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        saved = {}
        if on() then
            task.wait(2)
            if on() then lockChar() end
        end
    end)
end

-- ============================================================
-- FEATURES.INIT
-- ============================================================
function Features.Init(sharedState)
    Shared = sharedState

    if Shared.AutoFish_Enabled == nil then Shared.AutoFish_Enabled = false end
    if Shared.AutoSummit_Enabled == nil then Shared.AutoSummit_Enabled = false end

    Features.startAntiAFK()
    Features.startAutoFish()
    Features.startAutoSummit()
end

_G.VRILZ_Features = Features
_G.VRILZ_Shared = Shared
_G.VRILZ_UI_Shared = Shared

return Features
