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
-- 🏔 AUTO SUMMIT — MOUNT SENADY (gaya Soreya)
--  • Jalan step-by-step, HRP di-ANCHOR selama perjalanan (tidak ada tabrakan / fisika)
--  • Di CP: unanchor sebentar, jatuh natural (CP kesentuh), anchor lagi
--  • CP dianggap kena kalau leaderstats.CP >= nomor CP; gagal -> ulangi CP yang sama
--  • Kontrol dari UI: Shared.AutoSummit_Enabled, Shared.AutoSummit_Speed (Low/Medium/High)
--  • Angka kecepatan ada di SummitCfg (turunkan kalau kena bonk / anti-cheat)
-- ============================================================
local SummitCfg = {
    FlySpeeds = { Low = 150, Medium = 175, High = 200 }, -- kecepatan terbang (studs per detik)
    TPHeight = 5,
    SummitAt = 250,           -- ⏱️ target sampai SUMMIT (detik). 250 = 4 menit 10 detik
    MinWaitBetweenCP = 0.5,   -- jeda minimal per CP; jeda lainnya dihitung otomatis
    WaitAtBase = 1.0,
    SummitWaitBeforeReturn = 1.0,
    StartRenderDelay = 1.0,
    MaxRetryPerCP = 5,
    FloorCheckDepth = 60,     -- lantai harus ada maksimal segini di bawah titik tujuan (studs)
    FloorTimeout = 8,         -- tunggu lantai ke-load maksimal segini (detik)
}

-- posisi HRP saat leaderstats.CP naik: CP 1 sampai CP 30
local SummitPoints = {
    {46.1,13.1,1380.5}, {136.1,121.0,2418.3}, {-179.4,220.3,3251.0}, {-1065.5,365.1,3568.2},
    {-1338.0,528.8,4261.5}, {-1518.6,769.1,4918.3}, {-2129.4,738.1,6100.6}, {-3242.9,737.1,6163.6},
    {-3273.6,740.9,6865.4}, {-2920.9,830.9,7688.2}, {-2928.6,845.8,8515.6}, {-3246.2,922.9,9265.7},
    {-3471.7,1021.1,9837.9}, {-3487.0,1021.1,10596.1}, {-3663.0,1045.1,11295.0}, {-3972.0,1113.1,12211.8},
    {-3999.5,1113.1,13093.6}, {-4033.1,1277.1,13992.6}, {-4342.4,1276.3,14975.8}, {-4744.8,1321.1,15839.1},
    {-4729.5,1321.1,16829.9}, {-4959.4,1392.9,17406.7}, {-5225.3,1528.9,18059.6}, {-5336.9,1732.9,18708.7},
    {-5379.8,1732.5,19671.9}, {-5398.3,1845.1,20389.0}, {-5695.2,1937.1,20876.8}, {-5744.0,1973.1,21185.0},
    {-6511.2,1976.9,21170.2}, {-6636.3,2044.9,21707.3},
}
local SummitCheckpoints = {}
for i, p in ipairs(SummitPoints) do
    SummitCheckpoints[i] = { number = i, position = Vector3.new(p[1], p[2], p[3]) }
end

local SummitTopPos  = Vector3.new(-6634.5, 2225.0, 22327.3) -- posisi saat SUMMIT +1 dan CP balik ke 0
local SummitBasePos = Vector3.new(49.6, 24.4, 1381.2)       -- basecamp

local SummitRun = {
    enabled = false,   -- diminta jalan (diikuti bridge dari toggle UI)
    running = false,   -- thread utama masih hidup (termasuk beres-beres setelah OFF)
    inAir = false,     -- karakter lagi menggantung di tengah perjalanan
    status = "⏸️ Idle",
    loopCount = 0,
    summitCount = 0,
}

local SummitSaved = {}
local summitLastLogAt = 0

local function summitLog(...) print("[Summit]", ...) end
local function summitLogf(...) -- dibatasi 1x / 2 detik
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
        hum.PlatformStand = false -- jangan true: karakter jadi lemas & roboh saat dilepas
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
        -- nilai simpanan; kalau kosong / ~0 (hasil kunci), pakai default biar tidak nyangkut di 0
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

-- geser sedikit titik mendarat kalau CP tidak mau kesentuh (6 pola, lalu cincin makin lebar)
local SummitOffsets = {
    Vector3.new(0, 0, 0), Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0),
    Vector3.new(0, 0, 4), Vector3.new(0, 0, -4), Vector3.new(0, 3, 0),
}
local function summitOffset(n) -- n mulai dari 0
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
    params.RespectCanCollide = true -- zona trigger tembus tidak dihitung lantai
    params.IgnoreWater = true
    return workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -SummitCfg.FloorCheckDepth, 0), params)
end

-- tunggu sampai lantai di bawah pos benar-benar ada (karakter masih di-anchor)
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

-- ═══ TP STEP-BY-STEP ke targetPos (HRP anchored selama jalan, lalu jatuh natural di tujuan) ═══
local function summitTpFast(targetPos, label, offset, direct)
    local root = summitRoot()
    if not root then return false end

    local target = targetPos + Vector3.new(0, SummitCfg.TPHeight, 0) + (offset or Vector3.zero)

    SummitRun.inAir = true
    root.Anchored = true
    root.AssemblyLinearVelocity = Vector3.zero

    local startPos = root.Position
    local hVec = Vector3.new(target.X - startPos.X, 0, target.Z - startPos.Z)
    local hDist = hVec.Magnitude
    local dir = hDist > 0.5 and hVec.Unit or Vector3.zero
    local speed = SummitCfg.FlySpeeds[Shared.AutoSummit_Speed or "Medium"] or SummitCfg.FlySpeeds.Medium
    local traveled = 0
    local lastStream = 0

    -- direct = langsung pindah (dipakai cuma untuk balik ke basecamp)
    while not direct and traveled < hDist do
        if not SummitRun.enabled then return false end
        local r = summitRoot()
        if not r then return false end
        local dt = task.wait() -- per frame, jadi gerakannya halus
        traveled = math.min(traveled + speed * dt, hDist)
        local d = traveled
        r = summitRoot()
        if not r or not SummitRun.enabled then return false end
        local pos = Vector3.new(startPos.X + dir.X * d, target.Y, startPos.Z + dir.Z * d)
        r.CFrame = CFrame.new(pos)
        r.AssemblyLinearVelocity = Vector3.zero

        -- minta area di depan di-stream selama jalan (StreamingEnabled)
        if os.clock() - lastStream > 0.5 then
            lastStream = os.clock()
            task.spawn(function()
                pcall(function() LocalPlayer:RequestStreamAroundAsync(pos, 2) end)
            end)
        end

        SummitRun.status = string.format("%s [%d%%]", label or "TP", math.floor(traveled / hDist * 100))
    end

    -- pastikan lantai tujuan sudah ke-load sebelum dilepas (biar tidak tembus map)
    pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 3) end)
    if not SummitRun.enabled then return false end

    local r = summitRoot()
    if not r then return false end
    r.CFrame = CFrame.new(target)
    r.AssemblyLinearVelocity = Vector3.zero

    -- PENGAMAN 1: jangan dilepas sebelum lantainya ada
    SummitRun.status = (label or "TP") .. " ⏳ tunggu lantai..."
    local floor = summitWaitFloor(target, true)
    if not SummitRun.enabled then return false end
    r = summitRoot()
    if not r then return false end
    if not floor then
        SummitRun.status = (label or "TP") .. " ⚠️ lantai belum ada, ditahan"
        return false -- tetap anchored (tidak jatuh), nanti dicoba lagi
    end

    r.CFrame = CFrame.new(target)
    r.AssemblyLinearVelocity = Vector3.zero
    r.Anchored = false -- lepas: jatuh natural supaya CP kesentuh

    local dropStartY = r.Position.Y
    local elapsed = 0
    while elapsed < 2.0 do
        if not SummitRun.enabled then return false end
        local rr = summitRoot()
        if not rr then return false end
        -- PENGAMAN 2: kalau tembus lantai, langsung ditarik balik & ditahan
        if rr.Position.Y < floor.Position.Y - 3 then
            rr.Anchored = true
            rr.AssemblyLinearVelocity = Vector3.zero
            rr.CFrame = CFrame.new(target)
            SummitRun.status = (label or "TP") .. " ⚠️ tembus lantai, ditarik balik"
            return false
        end
        if (dropStartY - rr.Position.Y) >= 12 then break end -- sudah turun 12 studs
        if rr.AssemblyLinearVelocity.Magnitude < 0.5 and elapsed > 0.3 then break end -- sudah diam
        task.wait(0.05)
        elapsed = elapsed + 0.05
    end

    local rFinal = summitRoot()
    if rFinal and SummitRun.enabled then
        -- dianggap aman hanya kalau sudah dekat lantai
        SummitRun.inAir = (rFinal.Position.Y - floor.Position.Y) > 8
        rFinal.Anchored = true
        rFinal.AssemblyLinearVelocity = Vector3.zero
    end
    return true
end

-- CP dianggap kesentuh kalau leaderstats.CP >= nomornya (cadangan: cek jarak)
local function summitCPReached(cp)
    local v = summitStat("CP")
    if v then return v >= cp.number end
    local root = summitRoot()
    if not root then return false end
    return (root.Position - (cp.position + Vector3.new(0, SummitCfg.TPHeight, 0))).Magnitude <= 25
end

-- cadangan: lepas kunci, jalan kecil di sekitar CP + lompat, biar CP kesentuh secara fisik
local function summitWalkTouch(cp)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = summitRoot()
    if not (hum and root) then return false end
    if not summitFloorBelow(root.Position) then return false end -- tidak ada lantai, jangan dilepas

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
            if r.Position.Y < center.Y - 10 then -- jatuh: tarik balik
                r.CFrame = CFrame.new(center + Vector3.new(0, SummitCfg.TPHeight, 0))
                r.AssemblyLinearVelocity = Vector3.zero
                break
            end
            task.wait(0.1)
        end
    end

    -- kalau dimatikan di tengah jalan, biar summitFinish yang beres-beres
    if SummitRun.enabled then summitLockChar() end
    return reached
end

-- tp ke CP, ulangi sampai leaderstats naik
local function summitTpToCP(cp, label, maxRetry, tryBase)
    for attempt = 1, maxRetry do
        if not SummitRun.enabled then return false end

        local n = (tryBase or 0) + attempt - 1
        summitTpFast(cp.position, string.format("%s (try %d/%d)", label, attempt, maxRetry), summitOffset(n))
        if not SummitRun.enabled then return false end

        local reached = false
        for _ = 1, 15 do -- tunggu leaderstats update, maksimal 1.5 detik
            if summitCPReached(cp) then
                reached = true
                break
            end
            task.wait(0.1)
        end

        if not reached and SummitRun.enabled then
            SummitRun.status = label .. " 🚶 coba jalan di CP..."
            reached = summitWalkTouch(cp)
        end

        if reached then
            SummitRun.status = label .. " ✅ kesentuh"
            return true
        end

        SummitRun.status = string.format("%s ❌ belum kesentuh, retry %d/%d", label, attempt, maxRetry)
        summitLogf(label .. " belum kesentuh | leaderstats CP =", summitStat("CP"), "| percobaan #" .. (n + 1))
        task.wait(0.2)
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

-- ═══ BACK TO BC: cari tombol / part "Back to BC" di summit ═══
local function summitIsBackText(text)
    local t = tostring(text):lower():gsub("<.->", ""):gsub("[^%a]", "")
    for _, key in ipairs({ "backtobc", "backbc", "backtobase", "balikbc", "balikbasecamp", "kembalikebasecamp", "basecamp" }) do
        if t:find(key, 1, true) then return true end
    end
    return false
end

-- cocokkan nama part, tulisan di part (SurfaceGui / BillboardGui), atau ProximityPrompt
local function summitFindBackBC()
    local root = summitRoot()
    if not root then return nil end
    local best, bestDist = nil, 1500 -- cuma cari di sekitar summit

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

-- papan tulisan ada di atas pintu: cari part pintunya (yang bisa disentuh) di gerbang yang sama
local function summitGateTarget(sign)
    local model = sign:FindFirstAncestorWhichIsA("Model")
    if model then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("TouchTransmitter") and d.Parent:IsA("BasePart") then
                return d.Parent, d.Parent.Position
            end
        end
    end
    -- tidak ada part sentuh: tuju lantai di bawah papan
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, sign }
    params.RespectCanCollide = true
    local hit = workspace:Raycast(sign.Position, Vector3.new(0, -40, 0), params)
    return sign, hit and (hit.Position + Vector3.new(0, 3, 0)) or sign.Position
end

-- berhasil = karakter dipindah jauh oleh game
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
        -- dilepas hanya kalau ada lantai di bawahnya
        if hum and r and summitFloorBelow(r.Position) then
            r.Anchored = false
            hum.WalkSpeed = 16
            -- jalan menembus pintu: dari depan ke belakang, lalu balik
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

local function summitMainLoop()
    SummitRun.status = "⏳ Render..."
    summitSleep(SummitCfg.StartRenderDelay)

    while SummitRun.enabled and RUNNING do
        SummitRun.loopCount = SummitRun.loopCount + 1
        local n = SummitRun.loopCount

        -- lanjut dari CP berikutnya sesuai leaderstats (0 atau tidak kebaca -> CP 1)
        local cp0 = summitStat("CP")
        local i = (cp0 and cp0 >= 0 and cp0 <= #SummitCheckpoints) and (cp0 + 1) or 1
        summitLog("Loop #" .. n .. " mulai dari CP " .. i .. " (leaderstats CP = " .. tostring(cp0) .. ")")

        local tries = 0
        local loopStart = os.clock()
        -- kalau mulai di tengah jalan, targetnya dikecilkan sesuai sisa CP
        local deadline = loopStart + SummitCfg.SummitAt * (#SummitCheckpoints - i + 1) / #SummitCheckpoints

        while i <= #SummitCheckpoints do
            if not SummitRun.enabled or not RUNNING then return end
            local cp = SummitCheckpoints[i]
            SummitRun.status = "🏔️ Loop #" .. n .. " — CP " .. cp.number

            local ok = summitTpToCP(cp, "CP " .. cp.number, SummitCfg.MaxRetryPerCP, tries)
            if ok then
                tries = 0
                -- jeda = sisa waktu dikurangi waktu terbang yang tersisa, dibagi sisa CP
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
                -- balik dulu ke CP sebelumnya supaya jalur + streaming ke-reset, lalu coba lagi
                local prev = SummitCheckpoints[i - 1]
                summitTpFast(prev and prev.position or SummitBasePos, "↩️ Ulang jalur")
                summitSleep(1.0)
            end
        end

        if not SummitRun.enabled or not RUNNING then return end

        -- SUMMIT (maksimal 5 percobaan): berhasil kalau leaderstats.SUMMIT naik
        SummitRun.status = "⭐ Loop #" .. n .. " — SUMMIT"
        local before = summitStat("SUMMIT") or 0
        local reachedAt

        -- catat detik persis saat SUMMIT naik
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
            for _ = 1, 30 do -- tunggu maksimal 3 detik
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

        -- balik ke basecamp, lalu putaran baru
        SummitRun.status = "🏠 Balik ke basecamp..."
        if summitBackToBC() then
            SummitRun.inAir = false
            summitSleep(1.0)
            if SummitRun.enabled then summitLockChar() end
        elseif SummitRun.enabled then
            -- cadangan kalau tombolnya tidak ketemu / tidak merespon
            summitTpFast(SummitBasePos, "🏠 Basecamp", nil, true)
        end
        summitSleep(SummitCfg.WaitAtBase)
    end
end

-- beres-beres setelah berhenti: buka kunci; kalau berhenti di tengah perjalanan -> bawa ke titik aman
local function summitFinish()
    if SummitRun.inAir then
        local cpNum = summitStat("CP") or 0
        local cp = SummitCheckpoints[cpNum]
        local spots = { cp and cp.position or SummitBasePos, SummitBasePos }
        for _, p in ipairs(spots) do
            local root = summitRoot()
            if not root then break end
            local target = p + Vector3.new(0, SummitCfg.TPHeight, 0)
            root.Anchored = true -- tetap ditahan selama area di-load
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

    -- ⭐ Bridge: baca Shared.AutoSummit_Enabled (toggle UI) -> jalankan / hentikan loop
    task.spawn(function()
        while RUNNING do
            task.wait(0.3)
            Shared.AutoSummit_CP = summitStat("CP")
            Shared.AutoSummit_Status = SummitRun.status
            local wantOn = Shared.AutoSummit_Enabled == true

            if wantOn and not SummitRun.enabled then
                -- thread lama masih beres-beres setelah OFF? tunggu sampai selesai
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
                -- unlock + titik aman dikerjakan summitThread begitu loop berhenti
            end
        end
    end)

    -- ⭐ Respawn: reset simpanan, kunci lagi kalau masih ON
    track(LocalPlayer.CharacterAdded:Connect(function()
        SummitSaved.walk, SummitSaved.jump, SummitSaved.jumpHeight = nil, nil, nil
        if SummitRun.enabled then
            task.wait(2)
            if SummitRun.enabled then summitLockChar() end
        end
    end))

    Features._summitStop = function()
        SummitRun.enabled = false
        -- kalau thread masih jalan, biar summitFinish yang buka kunci (setelah di titik aman)
        if not SummitRun.running then pcall(summitUnlockChar) end
    end

    _G.VRILZ_SummitState = SummitRun
end


-- ============================================================
-- FEATURES.STOP / FEATURES.INIT
-- ============================================================
function Features.Stop()
    RUNNING = false
    if Shared then
        Shared.AutoFish_Enabled = false
        Shared.AutoSummit_Enabled = false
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
end

_G.VRILZ_Features = Features

return Features
