-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.3
-- Anti-AFK + Auto Fish + Auto Summit + Auto Walk (dikontrol dari UI lewat Shared)
-- ============================================================

local Features = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ===== matikan instance lama sebelum jalan lagi =====
local ENV = (getgenv and getgenv()) or _G
if ENV.VRILZ_Stop then pcall(ENV.VRILZ_Stop) end
local RUNNING, conns = true, {}
local function track(c) table.insert(conns, c) return c end
ENV.VRILZ_Stop = function()
    RUNNING = false
    if Shared then
        Shared.AutoFish_Enabled = false
        Shared.AutoSummit_Enabled = false
    end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
end

-- ============================================================
-- ANTI-AFK v7
-- Kontrol: Shared.AntiAFK_Enabled | Status: Shared.AntiAFK_Status
-- ============================================================
function Features.startAntiAFK()
    if Features._antiAFKStarted then return end
    Features._antiAFKStarted = true

    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end

    local function service(name)
        local ok, s = pcall(game.GetService, game, name)
        if not ok then return nil end
        if cloneref then s = cloneref(s) end
        return s
    end

    local VirtualUser = service("VirtualUser")
    local VIM = service("VirtualInputManager")
    local startedAt = os.clock()
    local last = -100
    local count = 0
    local disabled = {}

    local function active() return RUNNING and Shared.AntiAFK_Enabled ~= false end

    local function pulse()
        if not active() then return end
        if os.clock() - last < 10 then return end -- anti dobel
        last = os.clock()

        -- cara 1: VirtualUser (klik kanan palsu)
        local ok1, err1 = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)

        -- cara 2: cadangan, tekan tombol yang tidak dipakai game
        local ok2, err2 = pcall(function()
            VIM:SendKeyEvent(true, Enum.KeyCode.F15, false, game)
            task.wait(0.1)
            VIM:SendKeyEvent(false, Enum.KeyCode.F15, false, game)
        end)

        if ok1 or ok2 then
            count = count + 1
            local menit = math.floor((os.clock() - startedAt) / 60)
            Shared.AntiAFK_Status = "Aktif " .. menit .. " menit | sinyal: " .. count
        else
            Shared.AntiAFK_Status = "❌ Executor tidak support"
            warn("[VRILZ] anti afk:", err1, err2)
        end
    end

    local own = LocalPlayer.Idled:Connect(pulse)
    track(own)

    -- matikan handler AFK lain di event Idled (kalau executor support)
    local function blockIdled()
        if not getconnections then return end
        pcall(function()
            for _, c in ipairs(getconnections(LocalPlayer.Idled)) do
                local f = c.Function
                if f ~= nil and f ~= pulse and c.Enabled ~= false then
                    c:Disable()
                    table.insert(disabled, c)
                end
            end
        end)
    end

    local function restoreIdled()
        for _, c in ipairs(disabled) do pcall(function() c:Enable() end) end
        disabled = {}
    end

    task.spawn(function()
        local nextPulse = 0
        while RUNNING do
            if active() then
                blockIdled()
                if os.clock() >= nextPulse then
                    nextPulse = os.clock() + 60
                    pulse()
                end
            else
                nextPulse = 0
                restoreIdled()
                Shared.AntiAFK_Status = "Mati"
            end
            task.wait(5)
        end
        restoreIdled()
    end)
end

-- ============================================================
-- AUTO FISH
-- Kontrol: Shared.AutoFish_Enabled  | Status: Shared.AutoFish_Status
-- ============================================================
function Features.startAutoFish()
    if Features._autoFishStarted then return end
    Features._autoFishStarted = true

    local RS = game:GetService("ReplicatedStorage")
    local PG = LocalPlayer:WaitForChild("PlayerGui")

    local DELAY = 0.15
    local EXTRA = 3

    local fish, toggleFn, mini, ms = nil, nil, nil, nil
    local ready = false
    local busy = false
    local lastPress = 0
    local lastSetup = -100
    local caught = 0
    local wasOn = false

    Shared.AutoFish_Status = "Idle"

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
        if not ok or typeof(s) ~= "Instance" then return false end
        return s.Name == "FishingSystem" and s:IsA("LocalScript")
    end

    local function finishMini()
        if busy then return end
        busy = true
        setStatus("Minigame instan...")
        local ok, err = pcall(function()
            task.wait(DELAY)
            if not (ms and ms.active) then return end
            local wasAuto = ms.isAutoMode
            ms.isAutoMode = false
            for _ = 1, (tonumber(ms.requiredTaps) or 12) + EXTRA do
                if not ms.active then break end
                pcall(mini.HandleClick)
            end
            if ms.active then ms.isAutoMode = wasAuto end
        end)
        if not ok then warn("[VRILZ] minigame:", err) end
        task.wait(1) -- cooldown
        busy = false
    end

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

        pcall(function()
            track(RS.FishingSystem.FishCaughtResult.OnClientEvent:Connect(function()
                caught = caught + 1
            end))
        end)

        track(RunService.Heartbeat:Connect(function()
            if Shared.AutoFish_Enabled and ms and ms.active and not ms.finished and not busy then
                task.spawn(finishMini)
            end
        end))

        return true
    end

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

    Shared.AutoFish_RodEquipped = false
    task.spawn(function()
        local miss = 0
        while RUNNING do
            task.wait(0.2)
            if equippedRod() then
                miss = 0
                Shared.AutoFish_RodEquipped = true
            else
                miss = miss + 0.2
                if miss >= 1 then
                    Shared.AutoFish_RodEquipped = false
                    if Shared.AutoFish_Enabled == true then
                        Shared.AutoFish_Enabled = false
                    end
                end
            end
        end
    end)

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

    task.spawn(function()
        while RUNNING or wasOn do
            task.wait(0.2)
            local on = RUNNING and Shared.AutoFish_Enabled == true

            if on then
                if not ready then
                    if os.clock() - lastSetup > 30 then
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
                    if not equipRod() then
                        setStatus("Rod tidak ketemu")
                    elseif not fish.isAutoFishing and os.clock() - lastPress > 1.5 then
                        lastPress = os.clock()
                        setStatus("Menyalakan Auto...")
                        setAuto(true)
                    elseif fish.isAutoFishing and not busy then
                        setStatus("Jalan | ikan: " .. caught)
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
-- AUTO SUMMIT (CP1-11, CP11 = Summit)
-- ============================================================
function Features.startAutoSummit()
    if Features._autoSummitStarted then return end
    Features._autoSummitStarted = true

    local RS = game:GetService("ReplicatedStorage")

    local CPS = {
        {number=1,  position=Vector3.new(38.2, 3.8, -1645.9)},
        {number=2,  position=Vector3.new(763.7, 286.5, -2631.6)},
        {number=3,  position=Vector3.new(1072.2, 262.6, -3990.8)},
        {number=4,  position=Vector3.new(395.3, 459.0, -4913.7)},
        {number=5,  position=Vector3.new(-625.9, 459.2, -5112.7)},
        {number=6,  position=Vector3.new(-1249.8, 1254.9, -5134.0)},
        {number=7,  position=Vector3.new(-2181.5, 1189.8, -4725.5)},
        {number=8,  position=Vector3.new(-2741.4, 1319.4, -3797.7)},
        {number=9,  position=Vector3.new(-2198.2, 1474.7, -2689.5)},
        {number=10, position=Vector3.new(-1288.9, 1631.3, -2248.5)},
        {number=11, position=Vector3.new(-1104.7, 2005.0, -3199.3)},
    }
    local SUMMIT_N = #CPS
    local BackBCPos = Vector3.new(3.0, 53.5, 330.7)

    local SPEED_PRESETS = {
        Low    = {WaitBetweenCP=10, SummitHold=5, BCHold=5},
        Medium = {WaitBetweenCP=7,  SummitHold=5, BCHold=5},
        High   = {WaitBetweenCP=5,  SummitHold=3, BCHold=3},
    }

    local Cfg = {
        TPHeight         = 35,
        StandLift        = 0.5, -- jarak telapak kaki dari tanah pas berhenti
        CPTolerance      = 30,
        MaxRetryPerCP    = 5,
        StartRenderDelay = 2,
    }

    local function applySpeed()
        local p = SPEED_PRESETS[Shared.AutoSummit_Speed or "Medium"] or SPEED_PRESETS.Medium
        for k, v in pairs(p) do Cfg[k] = v end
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

    local function on() return RUNNING and Shared.AutoSummit_Enabled == true end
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

    -- PENGAMAN: cegah karakter jatuh terguling / ragdoll
    local function setAntiFlip(hum, aktif)
        for _, state in ipairs({Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll}) do
            pcall(function() hum:SetStateEnabled(state, not aktif) end)
        end
    end

    -- PENGAMAN: badan tetap tegak, gak geser/muter, jatuhnya dibatasi biar gak mental
    local function stabilize(part, target)
        local v = part.AssemblyLinearVelocity
        part.CFrame = CFrame.new(target.X, part.Position.Y, target.Z)
        part.AssemblyLinearVelocity = Vector3.new(0, math.clamp(v.Y, -50, 0), 0)
        part.AssemblyAngularVelocity = Vector3.zero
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
            setAntiFlip(hum, true)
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
            setAntiFlip(hum, false)
        end
        if hrp then hrp.Anchored = false end
        saved = {}
    end

    local function tpDirect(targetPos, label)
        local hrp = getHRP()
        if not hrp then return false end

        local target = targetPos + Vector3.new(0, Cfg.TPHeight, 0)

        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero
        setStatus(label or "TP")

        -- muat area tujuan dulu biar gak jatuh tembus map
        pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 5) end)
        if not on() then return false end

        local r = getHRP()
        if r then
            local h = r.Parent:FindFirstChildOfClass("Humanoid")
            if h then setAntiFlip(h, true) end
            r.CFrame = CFrame.new(target)
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            r.Anchored = false
            local dropStartY = r.Position.Y
            local dropElapsed = 0
            while dropElapsed < 2.0 do
                if not on() then break end
                local rr = getHRP()
                if not rr then break end
                stabilize(rr, target)
                if (dropStartY - rr.Position.Y) >= Cfg.TPHeight then break end
                if rr.AssemblyLinearVelocity.Magnitude < 0.5 and dropElapsed > 0.3 then break end
                dropElapsed += task.wait() -- dicek tiap frame
            end
            local rFinal = getHRP()
            if rFinal and on() then
                rFinal.Anchored = true
                rFinal.AssemblyLinearVelocity = Vector3.zero
                rFinal.AssemblyAngularVelocity = Vector3.zero
                rFinal.CFrame = CFrame.new(target.X, rFinal.Position.Y, target.Z)

                -- PlatformStand bikin badan jatuh sampai nembus tanah, jadi angkat lagi
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances = { char }
                    params.RespectCanCollide = true
                    local origin = Vector3.new(rFinal.Position.X, targetPos.Y + 6, rFinal.Position.Z)
                    local hit = Workspace:Raycast(origin, Vector3.new(0, -30, 0), params)
                    if hit then
                        local height = rFinal.Size.Y / 2 + hum.HipHeight
                        if hum.RigType == Enum.HumanoidRigType.R6 then
                            local leg = char:FindFirstChild("Left Leg")
                            height = height + (leg and leg.Size.Y or 2)
                        end
                        local standY = hit.Position.Y + height + Cfg.StandLift
                        rFinal.CFrame = rFinal.CFrame + Vector3.new(0, standY - rFinal.Position.Y, 0)
                    end
                end
            end
        end
        return true
    end

    local function tpToCP(cp, label, maxRetry)
        maxRetry = maxRetry or Cfg.MaxRetryPerCP
        for attempt = 1, maxRetry do
            if not on() then return false end
            tpDirect(cp.position, label .. " (try " .. attempt .. ")")
            task.wait(0.15)
            local hrp = getHRP()
            if hrp then
                local dist = (hrp.Position - cp.position).Magnitude
                if dist <= Cfg.CPTolerance then
                    setStatus(string.format("%s ✅ (dist: %d)", label, math.floor(dist)))
                    return true
                end
                setStatus(string.format("%s ❌ missed (%d), retry %d/%d", label, math.floor(dist), attempt, maxRetry))
            end
            task.wait(0.3)
        end
        local hrp = getHRP()
        if hrp and on() then
            hrp.CFrame = CFrame.new(cp.position + Vector3.new(0, 3, 0))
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
                if not manual and lsCP and lsCP < SUMMIT_N and cp.number <= lsCP then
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
                    for s = Cfg.WaitBetweenCP, 1, -1 do
                        if not alive() then return end
                        setStatus("⏱️ CP " .. cp.number .. " — jeda " .. s .. "s")
                        task.wait(1)
                    end
                end
            end

            if not alive() then return end

            setStatus("🏠 Reset ke BC...")
            if not resetToBC() then
                setStatus("⚠️ Remote gagal, TP manual...")
                tpDirect(BackBCPos, "🏠 BackBC")
            end

            for s = Cfg.BCHold, 1, -1 do
                if not alive() then return end
                setStatus("🏠 Di BC, diam " .. s .. "s...")
                task.wait(1)
            end

            Shared.AutoSummit_CurrentCP = 0
        end
    end

    task.spawn(function()
        local wasOn = false
        local acc = 0
        while RUNNING or wasOn do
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
                task.spawn(mainLoop, runId)
            elseif not isOn and wasOn then
                wasOn = false
                runId += 1
                unlockChar()
                setStatus("Idle")
            end
        end
    end)

    track(LocalPlayer.CharacterAdded:Connect(function()
        saved = {}
        if on() then
            task.wait(2)
            if on() then lockChar() end
        end
    end))
end

-- ============================================================
-- AUTO WALK (isinya di file walklonely.lua)
-- Kontrol: Shared.AutoWalk_Enabled | Status: Shared.AutoWalk_Status
-- ============================================================
local WALK_URL = "https://raw.githubusercontent.com/anakpungut014-sys/projectvh/main/walklonely.lua"

function Features.startAutoWalk()
    if Features._autoWalkStarted then return end
    Features._autoWalkStarted = true

    -- matikan script auto walk terpisah kalau masih jalan
    if ENV.VRILZ_WalkStop then pcall(ENV.VRILZ_WalkStop) end

    Shared.AutoWalk_Status = "Memuat..."
    task.spawn(function()
        local ok, err = pcall(function()
            local src = game:HttpGet(WALK_URL .. "?t=" .. os.time())
            local start = assert(loadstring(src))()
            start(Shared, track, function() return RUNNING end)
        end)
        if not ok then
            Features._autoWalkStarted = false
            Shared.AutoWalk_Status = "Gagal memuat walklonely.lua"
            warn("[VRILZ] auto walk:", err)
        end
    end)
end

-- ============================================================
-- FEATURES.INIT
-- ============================================================
function Features.Init(sharedState)
    Shared = sharedState

    _G.VRILZ_Shared = Shared
    _G.VRILZ_UI_Shared = Shared

    if Shared.AutoFish_Enabled == nil then Shared.AutoFish_Enabled = false end
    if Shared.AutoSummit_Enabled == nil then Shared.AutoSummit_Enabled = false end
    if Shared.AutoWalk_Enabled == nil then Shared.AutoWalk_Enabled = false end

    for _, start in ipairs({Features.startAntiAFK, Features.startAutoFish, Features.startAutoSummit, Features.startAutoWalk}) do
        local ok, err = pcall(start)
        if not ok then warn("[VRILZ] gagal start:", err) end
    end
end

_G.VRILZ_Features = Features

return Features
