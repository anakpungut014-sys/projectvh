-- ============================================================
-- VRILZHUB FEATURES — MOUNT FORGOTTEN v1.0
-- ============================================================

local Features = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local ENV = (getgenv and getgenv()) or _G
local RUNNING, conns = true, {}
local function track(c) table.insert(conns, c) return c end

-- ============================================================
-- ANTI-AFK (v5) — aman, tidak dobel
-- ============================================================
function Features.startAntiAFK()
    if Features._antiAFKStarted then return end
    Features._antiAFKStarted = true

    local VirtualUser = game:GetService("VirtualUser")
    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end

    local busy = false
    local function featureBusy()
        return Shared.AutoSummit_Enabled == true or Shared.AutoFish_Enabled == true
    end

    local function doAction()
        if not RUNNING or Shared.AntiAFK_Enabled == false or busy then return end
        busy = true

        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0))
            task.wait(0.05)
            VirtualUser:Button2Up(Vector2.new(0, 0))
        end)

        -- gerak & lompat dilewati kalau Auto Summit jalan (karakter sedang dikunci)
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
                if h2 and h2.Health > 0 then
                    pcall(function() h2.Jump = true end)
                end
            end
        end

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
-- 🏔 AUTO SUMMIT — MOUNT FORGOTTEN (gaya Senady) v1.0
--  • Gerak bertahap ke CP (bukan teleport instan)
--  • Anti-ketarik server: deteksi HRP lompat jauh / velocity aneh -> recovery
--  • Anti-stuck: deteksi HRP diam -> recovery
--  • CP dianggap kesentuh: leaderstats / timeout diam / HRP stabil / loncat CP
--  • Ketarik 2x dalam window -> paksa lanjut CP berikutnya (tidak loop)
--  • Setelah Summit: tunggu game balikin ke Basecamp, kalau tidak -> TP basecamp
-- ============================================================
local SummitCfg = {
    FlySpeeds = { Low = 120, Medium = 170, High = 230 },
    TPHeight = 4,
    SummitAt = 230,              -- total detik 1 putaran (log asli pemain: ~220 detik)
    MinWaitBetweenCP = 0.5,
    CPPauseSeconds = 3.0,          -- jeda tetap antar CP (detik)
    WaitAtBase = 5.0,            -- diam 5 detik di basecamp sebelum mulai lagi
    SummitWaitBeforeReturn = 3.0, -- diam 3 detik di summit sebelum fire remote balik ke BC
    StartRenderDelay = 1.0,
    MaxRetryPerCP = 5,
    FloorCheckDepth = 60,
    FloorTimeout = 8,
    CPWaitTime = 3.5,            -- tunggu leaderstats CP update sebelum dianggap gagal
    ReturnWait = 30,             -- batas retry fire remote sebelum TP manual

    Guard = {
        MinFlightTime = 0.35,
        MaxFlightTime = 6.0,
        RetryWait = 0.5,             -- jeda tetap antar retry
        PullDistance = 35,
        PullRetryWait = 0.8,
        MaxPullsPerCP = 3,
        StuckTime = 3.0,
        CPStallTimeout = 10.0,
        CPStableRadius = 20,
        CPStableTime = 1.5,
        VelocityLimit = 180,
        PullWindow = 3.0,
        MaxPullsInWindow = 2,
        LockInterval = 0.05,         -- jeda cek tiap langkah tunggu CP
    },
}

-- posisi HRP saat leaderstats.Checkpoint berubah: CP 1 sampai CP 20 (dari log)
local SummitPoints = {
    {1.9, 353.1, -262.5},      -- CP 1
    {93.6, 350.0, -708.0},     -- CP 2
    {757.0, 402.0, -740.7},    -- CP 3
    {1406.4, 518.2, -753.7},   -- CP 4
    {2037.9, 553.8, -885.1},   -- CP 5
    {2030.1, 554.0, -1698.3},  -- CP 6
    {2025.5, 714.0, -2561.6},  -- CP 7
    {2022.5, 777.6, -3286.5},  -- CP 8
    {2142.2, 824.6, -4015.9},  -- CP 9
    {3022.8, 768.2, -3885.7},  -- CP 10
    {4032.4, 778.7, -3992.5},  -- CP 11
    {4933.1, 769.1, -4150.1},  -- CP 12
    {4831.9, 909.1, -5177.0},  -- CP 13
    {4914.5, 995.1, -5930.0},  -- CP 14
    {5704.4, 1119.3, -5923.6}, -- CP 15
    {6724.2, 1138.0, -5908.5}, -- CP 16
    {7664.7, 1248.6, -6081.9}, -- CP 17
    {7551.3, 1388.6, -6789.5}, -- CP 18
    {6867.2, 1466.9, -7030.7}, -- CP 19
    {7452.2, 1512.3, -8132.1}, -- CP 20
}
local SummitCheckpoints = {}
for i, p in ipairs(SummitPoints) do
    SummitCheckpoints[i] = { number = i, position = Vector3.new(p[1], p[2], p[3]) }
end

local SummitTopPos  = Vector3.new(7416.7, 1920.6, -9014.1)
local SummitBasePos = Vector3.new(6.2, 356.0, 59.3)
local SUMMIT_NUM = #SummitCheckpoints + 1 -- Checkpoint "Summit" dianggap nomor 21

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

local function summitLog(...) end
local function summitLogf(...)
    if os.clock() - summitLastLogAt > 2 then
        summitLastLogAt = os.clock()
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

-- "Basecamp" -> 0 | "CP 7" -> 7 | "Summit" -> 21 | tidak ketemu -> nil
local function parseCheckpoint(text)
    text = tostring(text or ""):lower()
    if text == "" then return nil end
    if text:find("summit", 1, true) then return SUMMIT_NUM end
    if text:find("basecamp", 1, true) or text:find("base camp", 1, true) then return 0 end
    local n = text:match("cp%s*(%d+)")
    return n and tonumber(n) or nil
end

local function summitCPNum()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local v = ls and ls:FindFirstChild("Checkpoint")
    if v then
        local n = parseCheckpoint(v.Value)
        if n ~= nil then return n end
    end
    -- cadangan: attribute Cue = "checkpoint:31:CP 1:0"
    local cue = LocalPlayer:GetAttribute("Cue")
    if cue then
        local kind, _, label = tostring(cue):match("^(%w+):(%d+):(.-):")
        if kind == "summit" then return SUMMIT_NUM end
        if kind == "basecamp" then return 0 end
        local n = parseCheckpoint(label)
        if n ~= nil then return n end
    end
    return nil
end

-- ============================================================
-- GUARD: ANTI-KETARIK / ANTI-STUCK
-- ============================================================
local Guard = {
    lastPos = nil,
    lastMoveAt = 0,
    pulls = 0,
    stuckSince = nil,
}

-- gerakan halus: pecah jarak jadi step kecil, bukan teleport instan
local function summitMoveTo(root, targetPos, speed)
    local start = root.Position
    local dist = (targetPos - start).Magnitude
    if dist < 0.5 then return true end

    local cfg = SummitCfg.Guard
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

        local ease = alpha * alpha * (3 - 2 * alpha)
        local base = start:Lerp(targetPos, ease)

        local pos = base

        r.CFrame = CFrame.new(pos)
        r.AssemblyLinearVelocity = Vector3.zero

        Guard.lastPos = pos
        Guard.lastMoveAt = os.clock()

        if alpha >= 1 then
            r.CFrame = CFrame.new(targetPos)
            return true
        end
    end
end

-- deteksi ketarik / stuck; return: "pull", jarak | "stuck" | nil
local function summitGuard(expectedPos)
    local root = summitRoot()
    if not root then return nil end
    local cfg = SummitCfg.Guard

    if expectedPos then
        local d = (root.Position - expectedPos).Magnitude
        if d > cfg.PullDistance then
            Guard.pulls = Guard.pulls + 1
            return "pull", d
        end
    end

    local vel = root.AssemblyLinearVelocity.Magnitude
    if vel > (cfg.VelocityLimit or 180) then
        Guard.pulls = Guard.pulls + 1
        return "pull", vel
    end

    if Guard.lastPos then
        local moved = (root.Position - Guard.lastPos).Magnitude
        if moved < 0.5 then
            Guard.stuckSince = Guard.stuckSince or os.clock()
            if os.clock() - Guard.stuckSince > cfg.StuckTime then
                Guard.stuckSince = nil
                return "stuck"
            end
        else
            Guard.stuckSince = nil
        end
    end
    return nil
end

-- tidur yang langsung berhenti kalau dimatikan
local function summitSleep(t)
    local stop = os.clock() + t
    while SummitRun.enabled and RUNNING and os.clock() < stop do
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

-- ═══ TP STEP-BY-STEP ═══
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

    if not direct and hDist > 0.5 then
        SummitRun.status = string.format("%s ✈️ fly (%.0f studs)", label or "TP", hDist)
        local ok = summitMoveTo(root, target, speed)
        if not ok then return false end
    else
        root.CFrame = CFrame.new(target)
        root.AssemblyLinearVelocity = Vector3.zero
    end


    task.spawn(function()
        pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 3) end)
    end)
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

    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 0
        hum.JumpPower = 0
        hum.JumpHeight = 0
        hum.AutoRotate = false
        hum.PlatformStand = false
    end

    local elapsed = 0
    local landed = false
    while elapsed < 3.0 do
        if not SummitRun.enabled then return false end
        local rr = summitRoot()
        if not rr then return false end

        -- tembus lantai -> gagal, di-retry lewat jalur normal (tanpa tarik paksa)
        if rr.Position.Y < floor.Position.Y - 3 then
            SummitRun.status = (label or "TP") .. " ⚠️ tembus lantai, retry"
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
        task.wait(0.6)

        -- jatuh lagi -> gagal, di-retry (tanpa tarik paksa)
        local rr = summitRoot()
        if rr and rr.Position.Y < floor.Position.Y - 3 then
            SummitRun.status = (label or "TP") .. " ⚠️ jatuh lagi, retry"
            return false
        end
    else
        SummitRun.status = (label or "TP") .. " ⚠️ belum mendarat"
    end

    SummitRun.inAir = false
    local rFinal = summitRoot()
    if rFinal then
        Guard.lastPos = rFinal.Position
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
    local cfg = SummitCfg.Guard
    local v = summitCPNum()

    -- 1) + 4) leaderstats sama / loncat lebih tinggi dari target
    if v and v >= cp.number then return true end

    -- 2) leaderstats diam > timeout -> anggap lewat
    if v ~= nil then
        if SummitCP.lastCPValue == nil or v ~= SummitCP.lastCPValue then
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
        local stop = os.clock() + 1.2
        while os.clock() < stop and SummitRun.enabled do
            if summitCPReached(cp) then reached = true break end
            local r = summitRoot()
            if not r then return false end
            if r.Position.Y < center.Y - 10 then break end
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
    Guard.pulls = 0
    local pullTimes = {}

    for attempt = 1, maxRetry do
        if not SummitRun.enabled then return false end

        local n = (tryBase or 0) + attempt - 1
        local targetBefore = cp.position + Vector3.new(0, SummitCfg.TPHeight, 0)
        summitTpFast(cp.position, string.format("%s (try %d/%d)", label, attempt, maxRetry), summitOffset(n))
        if not SummitRun.enabled then return false end

        -- ═══ GUARD: ketarik / stuck ═══
        local guard, extra = summitGuard(targetBefore)
        if guard == "pull" then
            table.insert(pullTimes, os.clock())
            local recent = {}
            for _, t in ipairs(pullTimes) do
                if os.clock() - t <= (SummitCfg.Guard.PullWindow or 3.0) then
                    table.insert(recent, t)
                end
            end
            pullTimes = recent

            SummitRun.status = string.format("%s ⚠️ ketarik (%.0f)", label, extra or 0)
            summitLogf(label .. " ketarik | jarak/vel =", math.floor(extra or 0),
                       "| pull dalam window =", #pullTimes)

            if #pullTimes >= (SummitCfg.Guard.MaxPullsInWindow or 2) then
                SummitRun.status = label .. " ⏭️ ketarik beruntun, paksa lanjut"
                SummitRun.lastReachedCP = cp.number
                return true
            end

            task.wait(SummitCfg.Guard.PullRetryWait)
        elseif guard == "stuck" then
            SummitRun.status = label .. " 🧊 stuck, retry..."
        end

        -- ═══ LOOP TUNGGU (tanpa tarik/snap posisi) ═══
        local reached = false
        local waitStep = SummitCfg.Guard.LockInterval or 0.05
        local tWait = os.clock()
        local waitUntil = tWait + (SummitCfg.CPWaitTime or 3.5)

        while os.clock() < waitUntil do
            if not SummitRun.enabled then return false end
            if summitCPReached(cp) then reached = true break end
            -- hanya putus kalau beneran ketarik; diam di CP itu normal
            local g = summitGuard(targetBefore)
            if g == "pull" then break end
            task.wait(waitStep)
        end

        if not reached and SummitRun.enabled then
            SummitRun.status = label .. " 🚶 coba jalan di CP..."
            reached = summitWalkTouch(cp)
        end

        if reached then
            SummitRun.status = label .. " ✅ kesentuh"
            SummitRun.lastReachedCP = cp.number
            -- tahan diam di tempat selama jeda, supaya tidak hanyut / terlempar fisika
            local rh = summitRoot()
            if rh then
                rh.AssemblyLinearVelocity = Vector3.zero
                rh.AssemblyAngularVelocity = Vector3.zero
                rh.Anchored = true
            end
            summitLogf(label, "kesentuh dalam", string.format("%.1f", os.clock() - tWait), "detik")
            return true
        end

        local cfg = SummitCfg.Guard
        local rnd = cfg.RetryWait or 0.5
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

-- ═══ BALIK BASECAMP (setelah summit game biasanya otomatis balikin) ═══
local function summitAtBase()
    if summitCPNum() == 0 then return true end
    local r = summitRoot()
    return r ~= nil and (r.Position - SummitBasePos).Magnitude < 150
end

-- tombol "Basecamp" bawaan game: Root.CheckpointGui (hasil scan)
-- menekan tombol aslinya = game sendiri yang manggil RF.CheckpointReturn
-- dengan argumen yang benar, jadi aman dan tidak perlu nebak remote
local function summitFindBCButton()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local root = pg and pg:FindFirstChild("Root")
    local gui = root and root:FindFirstChild("CheckpointGui")
    if not gui then return nil end
    for _, o in ipairs(gui:GetDescendants()) do
        if o:IsA("TextButton") and tostring(o.Text):lower():find("basecamp", 1, true) then
            return o
        end
    end
    return nil
end

-- ambil controller CheckpointUI + index tombol dari handler Activated
-- (hasil scan: upvalue[1] = controller {_go, _remote, Toggle, _panel}, upvalue[2] = index)
local function summitGetHandlerInfo(btn)
    if not (btn and getconnections and debug and debug.getupvalues) then return nil end
    local ok, cons = pcall(getconnections, btn.Activated)
    if not (ok and cons) then return nil end
    for _, c in ipairs(cons) do
        local f = c.Function
        if f then
            local okU, ups = pcall(debug.getupvalues, f)
            if okU and ups then
                local ctrl, idx
                for _, u in pairs(ups) do
                    if type(u) == "table" and rawget(u, "_go") ~= nil and rawget(u, "_remote") ~= nil then
                        ctrl = u
                    elseif type(u) == "number" then
                        idx = u
                    end
                end
                if ctrl and idx then return ctrl, idx end
            end
        end
    end
    return nil
end

-- cara 1: fire handler tombol; cara 2: panggil _go(index) milik game langsung
local function summitClickButton(btn, direct)
    if not btn then return false end

    if direct then
        local ctrl, idx = summitGetHandlerInfo(btn)
        if ctrl and type(ctrl._go) == "function" then
            local ok, err = pcall(ctrl._go, ctrl, idx)
            if not ok then summitLog("_go error:", err) end
            return ok
        end
        return false
    end

    local fired = false
    if getconnections then
        for _, ev in ipairs({ btn.Activated, btn.MouseButton1Click }) do
            local ok, cons = pcall(getconnections, ev)
            if ok and cons then
                for _, c in ipairs(cons) do
                    pcall(function() c:Fire() end)
                    fired = true
                end
            end
        end
    end
    if not fired and firesignal then
        fired = pcall(firesignal, btn.Activated)
    end
    return fired
end

-- buka panel "Balik ke CP" kalau tertutup
local function summitOpenPanel(btn)
    local panel = btn and btn:FindFirstAncestor("Panel")
    if panel and panel:IsA("GuiObject") and not panel.Visible then
        local ctrl = summitGetHandlerInfo(btn)
        if ctrl and type(ctrl.Toggle) == "function" then
            pcall(ctrl.Toggle, ctrl)
            task.wait(0.4)
        end
    end
end

local function summitReturnToBase()
    SummitRun.status = "🏠 Fire remote balik ke BC..."

    -- lepas kunci supaya teleport dari server bisa masuk
    local r0 = summitRoot()
    if r0 then r0.Anchored = false end

    local stopAt = os.clock() + SummitCfg.ReturnWait
    local attempt = 0

    while os.clock() < stopAt do
        if not SummitRun.enabled or not RUNNING then return false end
        if summitAtBase() then return true end

        attempt = attempt + 1
        local btn = summitFindBCButton()
        if btn then
            -- ganjil: panggil _go(index) milik game (= fire CheckpointReturn)
            -- genap : fire tombol Basecamp; tiap 3x coba, buka panel dulu
            local direct = (attempt % 2 == 1)
            if attempt % 3 == 0 then summitOpenPanel(btn) end
            local ok = summitClickButton(btn, direct)
            if direct and not ok then ok = summitClickButton(btn, false) end
            SummitRun.status = "🏠 Fire remote Basecamp (try " .. attempt .. ")"
            summitLog("Back BC try", attempt, direct and "(_go)" or "(tombol)", "| ok =", ok)
        else
            summitLogf("tombol Basecamp di CheckpointGui tidak ketemu")
        end

        -- tunggu efek remote (maks 4 detik)
        local t = os.clock() + 4
        while os.clock() < t do
            if not SummitRun.enabled or not RUNNING then return false end
            if summitAtBase() then return true end
            task.wait(0.25)
        end
    end

    -- terakhir: TP langsung ke basecamp
    SummitRun.status = "🏠 TP manual ke basecamp"
    summitTpFast(SummitBasePos, "🏠 Basecamp", nil, true)
    task.wait(1.0)
    return summitAtBase()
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

        local cp0 = summitCPNum()
        local i = (cp0 and cp0 >= 0 and cp0 <= #SummitCheckpoints) and (cp0 + 1) or 1
        if i > #SummitCheckpoints then i = #SummitCheckpoints end
        summitLog("Loop #" .. n .. " mulai dari CP " .. i .. " (Checkpoint = " .. tostring(cp0) .. ")")

        local tries = 0
        local loopStart = os.clock()
        local deadline = loopStart + SummitCfg.SummitAt * (#SummitCheckpoints - i + 1) / #SummitCheckpoints

        while i <= #SummitCheckpoints do
            if not SummitRun.enabled or not RUNNING then return end
            local cp = SummitCheckpoints[i]
            SummitRun.status = "🏔️ Loop #" .. n .. " — CP " .. cp.number

            local ok = summitTpToCP(cp, "CP " .. cp.number, SummitCfg.MaxRetryPerCP, tries)
            if ok then
                tries = 0
                local pause = SummitCfg.CPPauseSeconds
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
        local before = summitStat("Summit") or 0
        local reachedAt

        local function summitDone()
            return (summitStat("Summit") or 0) > before or summitCPNum() == SUMMIT_NUM
        end

        for attempt = 1, 5 do
            if not SummitRun.enabled then break end
            summitTpFast(SummitTopPos, "SUMMIT (try " .. attempt .. ")", summitOffset(attempt - 1))
            for _ = 1, 30 do
                if summitDone() then reachedAt = os.clock() break end
                task.wait(0.1)
            end
            if reachedAt then break end
        end
        if not SummitRun.enabled or not RUNNING then return end

        if reachedAt then
            SummitRun.summitCount = SummitRun.summitCount + 1
            summitLog(string.format("SUMMIT di detik %.1f | total sesi ini: %d",
                reachedAt - loopStart, SummitRun.summitCount))
        else
            SummitRun.status = "⚠️ Summit gak kesentuh, tetap balik ke basecamp"
        end

        SummitRun.status = "🧍 Diam di summit " .. SummitCfg.SummitWaitBeforeReturn .. " detik..."
        summitSleep(SummitCfg.SummitWaitBeforeReturn)
        if not SummitRun.enabled or not RUNNING then return end

        if summitReturnToBase() then
            SummitRun.inAir = false
            if SummitRun.enabled then summitLockChar() end
        end
        SummitRun.status = "🧍 Diam di BC " .. SummitCfg.WaitAtBase .. " detik..."
        summitSleep(SummitCfg.WaitAtBase)
    end
end

local function summitFinish()
    if SummitRun.inAir then
        local cpNum = summitCPNum() or 0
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

-- ============================================================
-- 🏁 AUTO SPEED RUN — start di part SpeedRun -> CP 1-20 -> diam di CP 20
--   total SpeedRun_TargetSec sejak sentuh part -> TP summit -> ulang dari part start
-- ============================================================
local SPEEDRUN_PATH = { "SummitKitSistem", "SpeedRun", "SpeedRun" }

local function speedRunFindStart()
    local node = workspace
    for _, name in ipairs(SPEEDRUN_PATH) do
        node = node and node:FindFirstChild(name)
    end
    if not node then return nil end
    if node:IsA("BasePart") then return node.Position end
    if node:IsA("Model") then return node:GetPivot().Position end
    return nil
end

local function speedRunFindNode()
    local node = workspace
    for _, name in ipairs(SPEEDRUN_PATH) do
        node = node and node:FindFirstChild(name)
    end
    if node and (node:IsA("BasePart") or node:IsA("Model")) then return node end
    return nil
end

local function speedRunMainLoop()
    SummitRun.status = "⏳ Speed Run siap..."
    summitSleep(SummitCfg.StartRenderDelay)

    while SummitRun.enabled and RUNNING do
        -- kalau lagi di CP 1-20 / Summit, balik basecamp dulu lewat remote game
        if not summitAtBase() then
            SummitRun.status = "🏠 Balik basecamp dulu..."
            summitReturnToBase()
            if not SummitRun.enabled or not RUNNING then return end
        end

        local node = speedRunFindNode()
        local startPos = node and speedRunFindStart()
        if not startPos then
            SummitRun.status = "⚠️ Part SpeedRun tidak ketemu"
            summitSleep(2)
        else
            SummitRun.loopCount = SummitRun.loopCount + 1
            local n = SummitRun.loopCount
            local targetSec = math.clamp(tonumber(Shared.SpeedRun_TargetSec) or 230, 230, 240)
            local speed = SummitCfg.FlySpeeds[Shared.AutoSummit_Speed or "Medium"] or SummitCfg.FlySpeeds.Medium
            SummitRun.status = "🏁 Run #" .. n .. " — ke part start"

            -- timer mulai saat karakter BENAR-BENAR nyentuh part (Touched), bukan saat teleport
            local runStart = nil
            local touchConn
            if node:IsA("BasePart") then
                touchConn = node.Touched:Connect(function(hit)
                    local ch = LocalPlayer.Character
                    if runStart == nil and ch and hit:IsDescendantOf(ch) then
                        runStart = os.clock()
                    end
                end)
            end

            local ok = summitTpFast(startPos, "Start", nil, true)
            if not SummitRun.enabled or not RUNNING then
                if touchConn then touchConn:Disconnect() end
                return
            end

            -- cadangan kalau Touched tidak terpicu: pakai jarak ke part
            local tEnd = os.clock() + 8
            while runStart == nil and os.clock() < tEnd and SummitRun.enabled and RUNNING do
                local rr = summitRoot()
                if rr and (rr.Position - startPos).Magnitude < 8 then
                    runStart = os.clock()
                    break
                end
                task.wait(0.05)
            end
            if touchConn then touchConn:Disconnect() end
            if runStart == nil then runStart = os.clock() end
            if not SummitRun.enabled or not RUNNING then return end

            if not ok then
                SummitRun.status = "⚠️ Start gagal, coba lagi"
                summitSleep(2)
            else
                local r = summitRoot()
                if r then r.CFrame = CFrame.new(startPos + Vector3.new(0, 3, 0)) end
                summitSleep(1.0)

                local allOK = true
                local cpCount = #SummitCheckpoints
                for i = 1, cpCount do
                    if not SummitRun.enabled or not RUNNING then return end
                    local cp = SummitCheckpoints[i]
                    SummitRun.status = string.format("🏁 Run #%d — CP %d", n, cp.number)
                    if not summitTpToCP(cp, "CP " .. cp.number, SummitCfg.MaxRetryPerCP, 0) then
                        allOK = false
                        break
                    end
                    if i < cpCount then
                        -- jeda dibagi dari sisa waktu, maksimal CPPauseSeconds (3 detik)
                        local elapsed = os.clock() - runStart
                        local travel = 0
                        for k = i, cpCount - 1 do
                            local p1 = SummitCheckpoints[k].position
                            local p2 = SummitCheckpoints[k + 1].position
                            travel = travel + Vector3.new(p2.X - p1.X, 0, p2.Z - p1.Z).Magnitude
                        end
                        local slack = targetSec - elapsed - (travel / speed)
                        local pause = math.clamp(slack / (cpCount - i), 0, SummitCfg.CPPauseSeconds)
                        SummitRun.status = string.format("🏁 Run #%d — CP %d, jeda %.1fs", n, cp.number, pause)
                        summitSleep(pause)
                    end
                end

                if allOK and SummitRun.enabled then
                    -- diam di CP 20 sampai tepat targetSec sejak sentuh part
                    local remain = targetSec - (os.clock() - runStart)
                    if remain > 0 then
                        SummitRun.status = string.format("🧍 CP 20, diam %.1f detik lagi", remain)
                        summitSleep(remain)
                    else
                        SummitRun.status = "⚠️ Telat, sampai CP 20 sudah lewat waktu"
                    end
                    if not SummitRun.enabled or not RUNNING then return end

                    -- TP langsung ke summit (tanpa terbang)
                    local before = summitStat("Summit") or 0
                    local function speedSummitDone()
                        return (summitStat("Summit") or 0) > before or summitCPNum() == SUMMIT_NUM
                    end
                    for attempt = 1, 5 do
                        if not SummitRun.enabled or not RUNNING then return end
                        SummitRun.status = string.format("⭐ Run #%d — TP ke SUMMIT (try %d)", n, attempt)
                        summitTpFast(SummitTopPos, "SUMMIT (try " .. attempt .. ")", summitOffset(attempt - 1), true)
                        local reached = false
                        for _ = 1, 30 do
                            if speedSummitDone() then reached = true break end
                            task.wait(0.1)
                        end
                        if reached then break end
                    end
                elseif not allOK then
                    SummitRun.status = "🔄 Run #" .. n .. " gagal, ulang dari start"
                    summitSleep(2)
                end
            end
        end
    end
end

local function speedRunThread()
    SummitRun.running = true
    while SummitRun.enabled and RUNNING do
        local ok, err = pcall(speedRunMainLoop)
        if ok then break end
        warn("[SpeedRun] error (diulang 2 detik lagi):", err)
        summitSleep(2)
    end
    SummitRun.enabled = false
    pcall(summitFinish)
    SummitRun.status = "⏸️ Idle"
    SummitRun.running = false
end

function Features.startAutoSpeedRun()
    if Features._speedRunStarted then return end
    Features._speedRunStarted = true

    if Shared.SpeedRun_TargetSec == nil then Shared.SpeedRun_TargetSec = 230 end

    task.spawn(function()
        while RUNNING do
            task.wait(0.3)
            local wantOn = Shared.SpeedRun_Enabled == true

            if wantOn and not SummitRun.enabled and not SummitRun.running then
                if Shared.AutoSummit_Enabled == true then
                    -- Auto Summit lagi jalan, speed run gak boleh bareng
                    Shared.SpeedRun_Enabled = false
                    warn("[SpeedRun] matikan Auto Summit dulu sebelum pakai Speed Run")
                else
                    SummitRun.mode = "speed"
                    SummitRun.enabled = true
                    SummitRun.status = "🚀 Speed Run starting..."
                    task.spawn(speedRunThread)
                end
            elseif not wantOn and SummitRun.enabled and SummitRun.mode == "speed" then
                SummitRun.enabled = false
                SummitRun.status = "⏹ Stopping..."
            end
        end
    end)
end

function Features.startAutoSummit()
    if Features._autoSummitStarted then return end
    Features._autoSummitStarted = true

    if Shared.AutoSummit_Speed == nil then Shared.AutoSummit_Speed = "Medium" end

    task.spawn(function()
        while RUNNING do
            task.wait(0.3)
            Shared.AutoSummit_CP = summitCPNum()
            Shared.AutoSummit_Status = SummitRun.status
            local wantOn = Shared.AutoSummit_Enabled == true

            if wantOn and not SummitRun.enabled then
                if not SummitRun.running then
                    summitLog("ON | CP =", summitCPNum(), "| Summit =", summitStat("Summit"))
                    if summitCPNum() == nil then
                        warn("[Summit] leaderstats.Checkpoint tidak kebaca -> pakai cek jarak sebagai cadangan")
                    end
                    summitLockChar()
                    SummitRun.mode = "summit"
                    SummitRun.enabled = true
                    SummitRun.status = "🚀 Starting..."
                    task.spawn(summitThread)
                end
            elseif not wantOn and SummitRun.enabled and SummitRun.mode ~= "speed" then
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
-- AUTO FISH — mode Instan / Low / Medium / High
--   Instan : cast ke server, reel tetap 0.7s setelah mini game muncul, tanpa Auto bawaan
--   Low / Medium / High : bar diisi penuh, lalu remote reel dikirim setelah jeda
--            (Low 2.5s, Medium 1.5s, High otomatis cari batas tercepat yang
--             diterima server dan disimpan ke file)
-- Cast / loop ulang tetap lewat tombol Auto bawaan game (dinyalakan otomatis)
-- ============================================================
local FishRun = { enabled = false, caught = 0 }

function Features.startAutoFish()
    if Features._autoFishStarted then return end
    Features._autoFishStarted = true

    local RS = game:GetService("ReplicatedStorage")
    if Shared.AutoFish_Mode == nil then Shared.AutoFish_Mode = "Instan" end

    local FC, ARC
    local weStartedAuto = false
    local sess = { active = false }
    local cacheReel, lastScan = nil, 0
    local fishRemote
    local baseStatus, reelMsg, reelMsgAt = "⏸️ Idle", nil, 0

    -- jeda (detik) dari minigame muncul sampai remote reel dikirim
    local DELAY = { instan = 0.7, low = 2.5, medium = 1.5, high = 1.0 }
    local DELAY_FILE = "vrilz_forgotten_fish_high.txt"
    pcall(function()
        if readfile and isfile and isfile(DELAY_FILE) then
            local n = tonumber(readfile(DELAY_FILE))
            if n then DELAY.high = math.clamp(n, 0.3, 5) end
        end
    end)
    local function saveDelay()
        if writefile then pcall(writefile, DELAY_FILE, string.format("%.2f", DELAY.high)) end
    end

    local function setMsg(t)
        reelMsg, reelMsgAt = t, os.clock()
    end

    local function modeKey()
        local m = tostring(Shared.AutoFish_Mode or "Instan"):lower()
        if m == "low" or m == "medium" or m == "high" then return m end
        return "instan"
    end

    -- ===== modul game =====
    local function setup()
        if FC and ARC then return true end
        local ok, err = pcall(function()
            local fol = RS.Shared.Sistem.Fishing
            FC = require(fol.FishingController)
            ARC = require(fol.AutoFishingController)
        end)
        if not ok or type(FC) ~= "table" or type(ARC) ~= "table" then
            FC, ARC = nil, nil
            return false, tostring(err)
        end
        return true
    end

    local function findRod()
        for _, h in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
            if h then
                for _, t in ipairs(h:GetChildren()) do
                    if t:IsA("Tool") and t:GetAttribute("FishingRod") ~= nil then return t end
                end
            end
        end
    end

    local function autoOn()
        if not ARC then return false end
        local ok, v = pcall(function() return ARC:IsOn() end)
        return ok and v == true
    end
    local function toggleAuto()
        if ARC then pcall(function() ARC:Toggle() end) end
    end

    local function reelGuiVisible()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local root = pg and pg:FindFirstChild("Root")
        local g = root and root:FindFirstChild("Fishing")
        return g ~= nil and g.Visible == true
    end

    -- state minigame: FC._reel, cadangan cari lewat getgc
    local function findReel()
        if FC and type(FC._reel) == "table" then return FC._reel end
        if cacheReel then return cacheReel end
        if getgc and os.clock() - lastScan > 0.5 then
            lastScan = os.clock()
            local ok, list = pcall(getgc, true)
            if ok and list then
                for _, t in ipairs(list) do
                    if type(t) == "table" then
                        local okk, hit = pcall(function()
                            return type(rawget(t, "progress")) == "number"
                                and type(rawget(t, "done")) == "boolean"
                                and rawget(t, "started") ~= nil
                        end)
                        if okk and hit then
                            cacheReel = t
                            return t
                        end
                    end
                end
            end
        end
        return nil
    end

    -- isi bar penuh (progress = 1)
    local function fillBar()
        local r = findReel()
        if type(r) == "table" and not r.done and type(r.progress) == "number" then
            r.progress = 1
        end
    end

    local function getFishRemote()
        if fishRemote and fishRemote.Parent then return fishRemote end
        for _, d in ipairs(RS:GetDescendants()) do
            if d.Name == "FishingAction" and d:IsA("RemoteFunction") then
                fishRemote = d
                return d
            end
        end
    end

    -- kirim remote reel sekali (retry hanya kalau server balas "fast")
    local function fireReelRemote(s, m)
        local rem = getFishRemote()
        if not rem then
            setMsg("⚠️ Remote FishingAction tidak ketemu, pakai _finishReel")
            if FC and type(FC._finishReel) == "function" then pcall(FC._finishReel, FC) end
            return
        end
        local hadFast = false
        for _ = 1, (m == "instan" and 60 or 5) do
            if not (FishRun.enabled and s.active) then return end
            if m ~= "instan" then fillBar() end -- Instan: bar diisi setelah server terima
            local ok, a, b = pcall(function() return rem:InvokeServer("reel") end)
            warn(string.format("[FishLog] %.2fs ok=%s hasil=%s info=%s", os.clock() - s.t0, tostring(ok), tostring(a), tostring(b)))
            if ok and a == true then
                if m == "high" then
                    -- bersih tanpa "fast": turunin dikit buat nyari batas tercepat
                    if not hadFast then DELAY.high = math.max(0.3, DELAY.high - 0.05) end
                    saveDelay()
                end
                FishRun.caught = FishRun.caught + 1
                local nm = type(b) == "table" and b.name or nil
                setMsg(string.format("✅ %s: %s (%.2fs)", m, tostring(nm or "reel diterima"), os.clock() - s.t0))
                -- tunggu GUI minigame hilang, kalau nyangkut sinkron lewat fungsi game
                local t1 = os.clock()
                while os.clock() - t1 < 1.5 and s.active do
                    fillBar()
                    task.wait(0.1)
                end
                if s.active and FC and type(FC._finishReel) == "function" then
                    pcall(FC._finishReel, FC)
                end
                return
            end
            if ok and a == false and (tostring(b) == "fast" or (m == "instan" and tostring(b) == "early")) then
                hadFast = true
                if m == "instan" then
                    -- Instan tanpa jeda, cukup coba lagi sebentar kemudian
                    task.wait(0.1)
                else
                DELAY[m] = DELAY[m] + 0.1
                setMsg(string.format("⏱ %s: terlalu cepat, jeda naik %.2fs", m, DELAY[m]))
                while FishRun.enabled and s.active and os.clock() - s.t0 < DELAY[m] do
                    task.wait(0.03)
                end
                end
            else
                setMsg("❌ Reel gagal: " .. tostring(ok and b or a))
                return
            end
        end
    end

    -- ===== selesaikan minigame tiap frame =====
    track(RunService.Heartbeat:Connect(function()
        local vis = reelGuiVisible()
        if vis and not sess.active then
            sess = { active = true, t0 = os.clock(), fired = false }
            cacheReel = nil
        elseif (not vis) and sess.active then
            sess.active = false
        end
        if not (FishRun.enabled and sess.active) then return end

        local m = modeKey()
        if m ~= "instan" and not (FC and findReel()) then return end

        if not sess.fired and os.clock() - sess.t0 >= DELAY[m] then
            sess.fired = true
            task.spawn(fireReelRemote, sess, m)
        end
    end))

    -- ===== Instan: langsung ke server, tanpa GUI / Auto bawaan =====
    local castPos, castFrom

    -- titik lempar: ~12 stud di depan karakter, dicari permukaannya (termasuk air)
    warn("[FishTime] Auto Fish v-tetap-0.7 termuat")

    local function getCastPos(root)
        if castPos and castFrom and (root.Position - castFrom).Magnitude < 4 then return castPos end
        local ahead = root.Position + root.CFrame.LookVector * 12
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { LocalPlayer.Character }
        rp.IgnoreWater = false
        local hit = workspace:Raycast(ahead + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), rp)
        castPos = hit and hit.Position or (ahead - Vector3.new(0, 4, 0))
        castFrom = root.Position
        return castPos
    end

    task.spawn(function()
        while RUNNING do
            local pause = 0.3
            if Shared.AutoFish_Enabled == true and modeKey() == "instan" and not reelGuiVisible() then
                local char = LocalPlayer.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local rod, rem = findRod(), getFishRemote()
                if not rem then
                    setMsg("⚠️ Remote FishingAction tidak ketemu")
                elseif not (root and hum and rod) then
                    setMsg("🎒 Rod tidak ada di tas")
                else
                    if rod.Parent ~= char then
                        pcall(function() hum:EquipTool(rod) end)
                        task.wait(0.3)
                    end
                    local pos = getCastPos(root)
                    local t0 = os.clock()
                    local ok, a, b = pcall(function() return rem:InvokeServer("cast", pos) end)
                    local tCast = os.clock() - t0
                    if ok and a ~= false then
                        warn(string.format("[FishTime] cast diterima %.2fs, tunggu mini game", tCast))
                        -- reel TIDAK dikirim di sini; Heartbeat yang menarik saat mini game muncul
                        local t1 = os.clock()
                        while RUNNING and Shared.AutoFish_Enabled and not reelGuiVisible() and os.clock() - t1 < 20 do
                            task.wait()
                        end
                        local t2 = os.clock()
                        while RUNNING and reelGuiVisible() and os.clock() - t2 < 10 do
                            task.wait(0.05)
                        end
                        pause = 0.5
                    else
                        castPos = nil
                        setMsg("❌ Cast ditolak: " .. tostring(ok and b or a))
                        warn("[FishTime] cast ditolak:", tostring(ok), tostring(a), tostring(b))
                        pause = 2
                    end
                end
            end
            task.wait(pause)
        end
    end)

    -- ===== loop utama: rod, Auto bawaan (cast), status =====
    task.spawn(function()
        local lastToggle, lastSetup, hold = -100, -100, 0
        while RUNNING do
            task.wait(0.3)
            local wantOn = Shared.AutoFish_Enabled == true
            if wantOn then
                FishRun.enabled = true
                if modeKey() == "instan" then
                    if not (FC and ARC) then setup() end -- dipakai untuk menutup mini game
                    if weStartedAuto and autoOn() then toggleAuto() end
                    weStartedAuto = false
                    baseStatus = "⚡ Instan (langsung server)"
                elseif not (FC and ARC) then
                    if os.clock() - lastSetup > 5 then
                        lastSetup = os.clock()
                        local ok, err = setup()
                        baseStatus = ok and "✅ Modul ketemu" or ("❌ Modul fishing tidak ketemu: " .. tostring(err))
                    end
                elseif not findRod() then
                    baseStatus = "🎒 Rod tidak ada di tas"
                    if weStartedAuto and autoOn() then toggleAuto() weStartedAuto = false end
                elseif not autoOn() then
                    if ARC.OffReason == "nowater" then
                        baseStatus = "🌊 Tidak kena air, dekati air"
                        hold = os.clock() + 10
                    end
                    if os.clock() - lastToggle > 2 and os.clock() > hold then
                        lastToggle = os.clock()
                        baseStatus = "🎣 Nyalain Auto bawaan..."
                        toggleAuto()
                        weStartedAuto = true
                    end
                else
                    baseStatus = "🎣 Jalan"
                end
            elseif FishRun.enabled then
                FishRun.enabled = false
                if weStartedAuto and autoOn() then toggleAuto() end
                weStartedAuto = false
                baseStatus = "⏸️ Idle"
                reelMsg = nil
            end

            local msg = (reelMsg and os.clock() - reelMsgAt < 6) and reelMsg or baseStatus
            Shared.AutoFish_Status = msg .. "  |  Tangkapan: " .. FishRun.caught
        end
    end)

    Features._fishStop = function()
        FishRun.enabled = false
        if weStartedAuto and autoOn() then toggleAuto() end
        weStartedAuto = false
    end

    _G.VRILZ_AutoFishState = FishRun
end

-- ============================================================
-- FEATURES.STOP / FEATURES.INIT
-- ============================================================
function Features.Stop()
    RUNNING = false
    if Shared then
        Shared.AutoSummit_Enabled = false
        Shared.SpeedRun_Enabled = false
        Shared.AutoFish_Enabled = false
    end
    if Features._summitStop then pcall(Features._summitStop) end
    if Features._fishStop then pcall(Features._fishStop) end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end

function Features.Init(sharedState)
    -- matikan instance lama kalau script di-execute ulang
    if ENV.VRILZ_FeaturesStop and ENV.VRILZ_FeaturesStop ~= Features.Stop then
        pcall(ENV.VRILZ_FeaturesStop)
    end
    ENV.VRILZ_FeaturesStop = Features.Stop

    Shared = sharedState

    _G.VRILZ_Shared = Shared
    _G.VRILZ_UI_Shared = Shared

    local function start(name, fn)
        local ok, err = pcall(fn)
        if not ok then warn("[VRILZ] gagal start " .. name .. ":", err) end
    end
    start("AntiAFK", Features.startAntiAFK)
    start("AutoSummit", Features.startAutoSummit)
    start("SpeedRun", Features.startAutoSpeedRun)
    start("AutoFish", Features.startAutoFish)
end

_G.VRILZ_Features = Features

return Features
