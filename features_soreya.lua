-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.0
-- Halloween: Ambil SEMUA candy priority tertinggi → balik base → ulangi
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
    local UIS = game:GetService("UserInputService")
    if not Shared then Shared = {} end
    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end

    -- ⭐ catat input asli terakhir (keyboard, mouse, touch)
    local lastInput = os.clock()
    UIS.InputBegan:Connect(function() lastInput = os.clock() end)
    UIS.InputChanged:Connect(function() lastInput = os.clock() end)

    local function userIsActive()
        return os.clock() - lastInput < 50
    end

    local function isCharBusy()
        if Shared.AutoFish_Enabled == true or Shared.AutoSummit_Enabled == true
            or Shared.SoloSummit_Enabled == true or Shared.GhostMode_Enabled == true then
            return true
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        return hrp ~= nil and hrp.Anchored
    end

    local function pulseVirtualUser()
        local ok = pcall(function()
            local cam = workspace.CurrentCamera
            local cf = cam and cam.CFrame or CFrame.new()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0), cf)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.new(0, 0), cf)
        end)
        -- cadangan kalau VirtualUser gagal di executor ini
        if not ok then
            pcall(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendKeyEvent(true, Enum.KeyCode.RightControl, false, game)
                task.wait(0.1)
                vim:SendKeyEvent(false, Enum.KeyCode.RightControl, false, game)
            end)
        end
    end

    local movingBusy = false
    local function nudgeChar()
        if movingBusy or isCharBusy() then return end
        movingBusy = true
        pcall(function()
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                hum:Move(Vector3.new(0, 0, -1), false)
                task.wait(0.15)
                hum:Move(Vector3.zero, false)
            end
        end)
        movingBusy = false
    end

    -- 1. Idled (Roblox: kamu diam ~2 menit) → pulse + gerak kecil
    LocalPlayer.Idled:Connect(function()
        if Shared.AntiAFK_Enabled == false then return end
        task.spawn(function()
            pulseVirtualUser()
            nudgeChar()
        end)
    end)

    -- 2. Cadangan tiap 60s, TAPI cuma kalau kamu memang diam
    task.spawn(function()
        while true do
            task.wait(60)
            if Shared.AntiAFK_Enabled ~= false and not userIsActive() then
                pulseVirtualUser()
            end
        end
    end)
end
-- ============================================================
-- 🎣 AUTO FISH v8.1 — HIDE FISHING MINIGAME ONLY (CRASH FIX)
-- ============================================================

local RS         = game:GetService("ReplicatedStorage")
local VIM        = game:GetService("VirtualInputManager")

local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
Shared = Shared or {}

-- ⚙ CONFIG
local SPEED_MIN = 0
local SPEED_MAX = 0.5
local SPEED_DEFAULT = 0.1

local function clampSpeed(v)
    v = tonumber(v) or SPEED_DEFAULT
    if v < SPEED_MIN then v = SPEED_MIN end
    if v > SPEED_MAX then v = SPEED_MAX end
    return v
end

local function isPremiumUser()
    if not Shared then return false end
    local kt = tostring(Shared.KeyType or ""):upper()
    return kt == "PREMIUM" or kt == "OWNER" or kt == "VIP"
end

local function isTurboOn()
    return isPremiumUser() and Shared and Shared.AutoFish_Turbo == true
end

local FishSpeed = {
    reelMaxTime = 8,
    castCooldown = SPEED_DEFAULT,
    castPowerWait = 0,
    loopDelay = 0.02,
    tapsPerFrame = 12,
}

local function applyTurboSpeed(v)
    v = clampSpeed(v)
    FishSpeed.castCooldown = 0
    FishSpeed.castPowerWait = 0
    FishSpeed.loopDelay = 0
    FishSpeed.tapsPerFrame = tonumber(Shared and Shared.AutoFish_Taps) or 10
end

-- ⭐ helper Ghost Mode
local function isGhostModeOn()
    return Shared and Shared.GhostMode_Enabled == true
end

-- ⭐ Speed normal (Turbo OFF / non-premium)
local function applyNormalSpeed()
    FishSpeed.castCooldown = 0.15
    FishSpeed.castPowerWait = 0.15
    FishSpeed.loopDelay = 0.05
    FishSpeed.tapsPerFrame = tonumber(Shared and Shared.AutoFish_Taps) or 10
end

-- ⭐ Recompute berdasarkan Turbo + premium + GHOST
local function refreshSpeed()
    FishSpeed.reelMaxTime = 8 -- Ghost Mode di bawah menimpa jadi 5
    if isGhostModeOn() then
        FishSpeed.castCooldown  = 0
        FishSpeed.castPowerWait = 0
        FishSpeed.loopDelay     = 0
        FishSpeed.tapsPerFrame  = 50
        FishSpeed.reelMaxTime   = 5
    elseif isTurboOn() then
        applyTurboSpeed(Shared.AutoFish_Speed or SPEED_DEFAULT)
    else
        applyNormalSpeed()
    end
end

-- ⭐ Legacy (input manual)
_G.VRILZ_ApplyFishSpeed = function(v)
    if not isPremiumUser() then return end
    if Shared then
        Shared.AutoFish_Speed = clampSpeed(v)
        Shared.AutoFish_Taps = nil
        Shared.AutoFish_Loop = nil
    end
    refreshSpeed()
end

-- ⭐ dipanggil dari dropdown preset
_G.VRILZ_ApplyFishPreset = function(cd, taps, loopDelay, presetName)
    if not isPremiumUser() then return end
    if Shared then
        Shared.AutoFish_Speed = clampSpeed(cd)
        Shared.AutoFish_Taps  = tonumber(taps) or 12
        Shared.AutoFish_Loop  = tonumber(loopDelay) or 0.02
        if presetName then Shared.AutoFish_PresetName = presetName end
    end
end

-- Init awal
if Shared and Shared.AutoFish_Speed == nil then
    Shared.AutoFish_Speed = SPEED_DEFAULT
end
if Shared and Shared.AutoFish_Enabled == nil then
    Shared.AutoFish_Enabled = false
end
if Shared and Shared.AutoFish_Turbo == nil then
    Shared.AutoFish_Turbo = false
end
refreshSpeed()

local FishState = {
    enabled = false,
    autoEquip = true, autoCast = true, autoPerfect = true, autoReel = true,
    reeling = false, reelAbort = false,
    stats = { cast = 0, caught = 0, perfect = 0, fail = 0 },
    status = "Idle", lastCastTime = 0, lastBiteTime = 0,
}

-- 📦 MODULE
local FishMiniGame, FishPowerBar
pcall(function() FishMiniGame  = require(RS.Modules.Fishing.MiniGameHandler)  end)
pcall(function() FishPowerBar = require(RS.Modules.Fishing.PowerBarHandler) end)

-- 🔧 ROD HELPERS
local function isFishingRod(tool)
    return tool and tool:IsA("Tool") and tool:FindFirstChild("Mechanics") ~= nil
end
local function getEquippedRod()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if isFishingRod(t) then return t end
    end
end
local function findRodInBackpack()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp then return nil end
    for _, t in ipairs(bp:GetChildren()) do
        if isFishingRod(t) then return t end
    end
end
local function getStatusValue(rod, name)
    local mech = rod and rod:FindFirstChild("Mechanics")
    local s = mech and mech:FindFirstChild("Status")
    local v = s and s:FindFirstChild(name)
    return (v and v.Value) or false
end
local function getRodRemotes(rod)
    local mech = rod and rod:FindFirstChild("Mechanics")
    return mech and mech:FindFirstChild("Remotes")
end

local function autoEquipRod()
    if getEquippedRod() then return true end
    local rod = findRodInBackpack()
    if not rod then FishState.status = "❌ Rod tidak terdeteksi"; return false end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    FishState.status = "Equipping " .. rod.Name
    pcall(function() hum:EquipTool(rod) end)
    task.wait(0.3)
    return getEquippedRod() ~= nil
end

local casting = false -- cegah main loop & recastNow cast barengan
local function autoCast()
    if casting then return false end
    local rod = getEquippedRod()
    if not rod then return false end
    if getStatusValue(rod, "FishingActive") or getStatusValue(rod, "MiniGameActive") then return false end
    local remotes = getRodRemotes(rod)
    local castEvent = remotes and remotes:FindFirstChild("CastEvent")
    if not castEvent then FishState.status = "❌ CastEvent tidak ada"; return false end
    FishState.status = "Casting..."
    casting = true
    pcall(function()
        castEvent:FireServer(true)
        if FishSpeed.castPowerWait > 0 then
            task.wait(FishSpeed.castPowerWait)
        end
        castEvent:FireServer(false, 90)
    end)
    casting = false
    FishState.stats.cast += 1
    FishState.lastCastTime = os.clock()
    return true
end

-- ⭐ CACHE function: pcall cuma sekali, habis itu langsung panggil
local _tapFn = nil
local function tapOnce()
    if _tapFn then
        _tapFn()
        return
    end
    if FishMiniGame and FishMiniGame.MobileTap then
        local ok = pcall(function() FishMiniGame.MobileTap() end)
        if ok then
            _tapFn = function() FishMiniGame.MobileTap() end
        end
    else
        local ok = pcall(function()
            VIM:SendMouseButtonEvent(0, 0, 0, true,  game, 0)
            VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
        end)
        if ok then
            _tapFn = function()
                VIM:SendMouseButtonEvent(0, 0, 0, true,  game, 0)
                VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end
        end
    end
end

-- ============================================================
-- 🙈 HIDE — FISHING MINIGAME ONLY (CRASH-PROOF)
-- ============================================================
local HideMini = {
    enabled   = false, -- dinyalakan saat Auto Fish ON
    keywords  = { "minigame", "reel", "fishbar", "catch", "fishing" },
    blacklist = { "vrilz", "backpack" },
}

local knownExact = {}
local hiddenNow  = {}
local hiding     = false
local prevSnap   = nil

local function isBlacklisted(n)
    n = n:lower()
    for _, b in ipairs(HideMini.blacklist) do
        if n:find(b:lower(), 1, true) then return true end
    end
    return false
end

local function isTarget(name)
    if isBlacklisted(name) then return false end
    local n = name:lower()
    if knownExact[n] then return true end
    for _, k in ipairs(HideMini.keywords) do
        if n:find(k:lower(), 1, true) then return true end
    end
    return false
end

local function learn(name)
    if isBlacklisted(name) then return end
    local n = name:lower()
    if not knownExact[n] then
        knownExact[n] = true
    end
end

local function hardHide(inst, prop)
    if hiddenNow[inst] then return end
    if prop == "Enabled" then
        if not inst:IsA("ScreenGui") then return end
        local ok, cur = pcall(function() return inst.Enabled end)
        if not ok then return end
        hiddenNow[inst] = { prop = "Enabled", val = cur }
        inst.Enabled = false
    else
        if not inst:IsA("GuiObject") then return end
        local ok, cur = pcall(function() return inst.Visible end)
        if not ok then return end
        hiddenNow[inst] = { prop = "Visible", val = cur }
        inst.Visible = false
    end
end

local function hideTargets()
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not isBlacklisted(g.Name) then
            if isTarget(g.Name) then
                hardHide(g, "Enabled")
            end
            for _, c in ipairs(g:GetChildren()) do
                if c:IsA("ScreenGui") then
                    if isTarget(c.Name) then hardHide(c, "Enabled") end
                elseif c:IsA("GuiObject") then
                    if isTarget(g.Name .. "/" .. c.Name) or isTarget(c.Name) then
                        hardHide(c, "Visible")
                    end
                end
            end
        end
    end
end

local function restoreAll()
    for inst, st in pairs(hiddenNow) do
        pcall(function()
            if inst and inst.Parent then
                if st.prop == "Enabled" then inst.Enabled = st.val
                else inst.Visible = st.val end
            end
        end)
    end
    table.clear(hiddenNow)
end

local function takeSnap()
    local snap = {}
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") then snap[g] = true end
    end
    return snap
end

-- 👀 WATCHER (tiap 0.05s)
task.spawn(function()
    while true do
        task.wait(0.05)
        local rod = getEquippedRod()
        local active = HideMini.enabled
            and ((rod and getStatusValue(rod, "MiniGameActive")) or false)

        if not active then
            if hiding then hiding = false; restoreAll() end
            prevSnap = takeSnap()
        else
            hiding = true
            if prevSnap then
                for _, g in ipairs(PlayerGui:GetChildren()) do
                    if g:IsA("ScreenGui") and not prevSnap[g] and not isBlacklisted(g.Name) then
                        learn(g.Name)
                        hardHide(g, "Enabled")
                    end
                end
            end
            prevSnap = takeSnap()
            hideTargets()
        end
    end
end)

-- 🧠 SNIFF: ambil nama GUI langsung dari MiniGameHandler (dicek tiap 2s)
task.spawn(function()
    local function reg(v)
        if typeof(v) == "Instance" then
            if v:IsA("ScreenGui") then
                if not isBlacklisted(v.Name) then learn(v.Name) end
            elseif v:IsA("GuiObject") then
                local sg = v:FindFirstAncestorOfClass("ScreenGui")
                if sg and not isBlacklisted(sg.Name) then
                    learn(sg.Name .. "/" .. v.Name)
                end
            end
        end
    end
    while true do
        if FishMiniGame then
            pcall(function() for _, v in pairs(FishMiniGame) do reg(v) end end)
            local getuv = getupvalues or getupvals
            if getuv then
                pcall(function()
                    for _, f in pairs(FishMiniGame) do
                        if type(f) == "function" then
                            for _, uv in ipairs(getuv(f)) do reg(uv) end
                        end
                    end
                end)
            end
        end
        task.wait(2)
    end
end)

-- 🔎 DEBUG
_G.VRILZ_DebugGui = function()
    print("=== PlayerGui ===")
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            print(("%-32s Enabled=%s"):format(g.Name, tostring(g.Enabled)))
            for _, c in ipairs(g:GetChildren()) do
                if c:IsA("GuiObject") then
                    print(("   └ %-30s Visible=%s"):format(c.Name, tostring(c.Visible)))
                end
            end
        end
    end
end
_G.VRILZ_HideMiniAdd = function(n) learn(n) end
_G.VRILZ_HideMiniRemove = function(n)
    knownExact[n:lower()] = nil
    print("[HideMini] removed:", n)
end

local recasting = false
local function recastNow()
    if recasting or not FishState.enabled or not FishState.autoCast then return end
    recasting = true
    task.spawn(function()
        local maxTries = isGhostModeOn() and 8 or 30
        for _ = 1, maxTries do
            local rod = getEquippedRod()
            if not FishState.enabled or not rod then break end
            if not getStatusValue(rod, "FishingActive")
               and not getStatusValue(rod, "MiniGameActive") then
                FishState.lastCastTime = 0
                if autoCast() then break end
            end
            RunService.Heartbeat:Wait()
        end
        recasting = false
    end)
end

-- ============================================================
-- ⚡ REEL — MULTI-TAP PER FRAME
-- ============================================================
local function doReelSpamTap()
    if FishState.reeling then return end
    FishState.reeling   = true
    FishState.reelAbort = false
    local rod   = getEquippedRod()
    local start = os.clock()
    local taps  = 0
    FishState.status = "⚡ INSTANT REEL..."

    -- ⭐ BURST INSTAN 250ms — cuma di Ghost Mode
    if isGhostModeOn() then
        local burstEnd = os.clock() + 0.25
        while os.clock() < burstEnd and FishState.enabled and not FishState.reelAbort do
            for _ = 1, FishSpeed.tapsPerFrame do
                tapOnce()
                taps += 1
            end
            task.wait()
        end
    end

    local miss = 0
    local minigameSeen = false

    while FishState.enabled
        and not FishState.reelAbort
        and os.clock() - start < FishSpeed.reelMaxTime do

        if rod then
            if getStatusValue(rod, "MiniGameActive") then
                minigameSeen = true
                miss = 0
            elseif minigameSeen then
                miss += 1
                if miss >= 1 then break end
            end
        end

        for _ = 1, FishSpeed.tapsPerFrame do
            tapOnce()
            taps += 1
        end

        RunService.Heartbeat:Wait()
    end

    local dur = os.clock() - start
    FishState.reeling = false
    FishState.status = string.format("✅ Reel %.2fs (%d tap)", dur, taps)
    recastNow()
end

-- ============================================================
-- ⚡ FAST REEL — fire remote MiniGame langsung (tanpa tap)
-- ============================================================
local FastReel = {
    enabled  = true,
    minDelay = 0.38,
    default  = 0.50,
    delays = {
        Darkmode = 0.425, -- jeda sebelum bar diisi penuh
        Godmode = 0.38,
        Extreme = 0.43,
        Insane  = 0.46,
        Turbo   = 0.50,
        Fast    = 0.55,
        Normal  = 0.60,
        Slow    = 0.65,
    },
}
_G.VRILZ_FastReel = FastReel

local function shouldFastReel()
    return FastReel.enabled and (isGhostModeOn() or isTurboOn())
end

local function isDarkMode()
    local name = tostring((Shared and Shared.AutoFish_PresetName) or ""):lower()
    return name:find("darkmode", 1, true) ~= nil
end

local function getFastDelay()
    local d
    if isGhostModeOn() then
        d = FastReel.delays.Godmode
    else
        local name = Shared and Shared.AutoFish_PresetName
        -- cocokkan nama preset tanpa peduli huruf besar/kecil atau emoji
        local lower = tostring(name or ""):lower()
        for key, value in pairs(FastReel.delays) do
            if lower:find(key:lower(), 1, true) then d = value break end
        end
        d = d or FastReel.default
    end
    return math.max(d, FastReel.minDelay)
end

local ReelAttempt = { success = false } -- verifikasi GotFish sebelum dianggap selesai

-- DARKMODE: tunggu 0.425s -> isi bar penuh lewat state game -> 1 tap biar diproses
local function getMiniState()
    local ok, state = pcall(function()
        local getups = (debug and debug.getupvalues) or getupvalues
        return getups(FishMiniGame.SedangSibuk)[1]
    end)
    if ok and type(state) == "table" then return state end
end

local function doReelDarkmode(state)
    FishState.reeling   = true
    FishState.reelAbort = false
    local start, aktifSejak = os.clock(), nil
    FishState.status = "Darkmode: tunggu bar..."
    while FishState.enabled and not FishState.reelAbort and os.clock() - start < 4 do
        if state.isActive and not state.isEnding then
            aktifSejak = aktifSejak or os.clock()
            if os.clock() - aktifSejak >= FastReel.delays.Darkmode then
                state.clickCount      = state.totalClicksNeeded
                state.clickCountFloat = state.totalClicksNeeded
                state.progress        = 1
                FishState.status = "Darkmode: bar penuh"
                pcall(FishMiniGame.MobileTap)
                task.wait(0.1)
            end
        elseif aktifSejak then
            break -- minigame sudah selesai
        end
        RunService.Heartbeat:Wait()
    end
    FishState.reeling = false
    FishState.status = string.format("✅ Darkmode %.2fs", os.clock() - start)
    recastNow()
end

local function doReelSpam()
    if FishState.reeling then return end

    if not shouldFastReel() then
        return doReelSpamTap()
    end
    if isDarkMode() then
        local state = getMiniState()
        if state then return doReelDarkmode(state) end
        return doReelSpamTap() -- executor tidak support getupvalues
    end

    local rod = getEquippedRod()
    local remotes = rod and getRodRemotes(rod)
    local mg = remotes and remotes:FindFirstChild("MiniGame")
    if not mg then
        return doReelSpamTap()
    end

    FishState.reeling   = true
    FishState.reelAbort = false
    ReelAttempt.success = false -- reset sekali saja, biar GotFish yang telat tetap kehitung
    local start      = os.clock()
    local baseDelay  = getFastDelay()
    local extraStep  = 0.05 -- nambah dikit tiap percobaan kalau belum kena
    local maxAttempts = 4   -- batas percobaan sebelum nyerah ke tap manual

    local function stopped()
        return not FishState.enabled or FishState.reelAbort or ReelAttempt.success
    end

    for attempt = 1, maxAttempts do
        if stopped() then break end

        -- kalau minigame sudah ditutup server, nembak lagi percuma
        if attempt > 1 and not getStatusValue(rod, "MiniGameActive") then
            break
        end

        local delay = baseDelay + (attempt - 1) * extraStep
        FishState.status = string.format("⚡ Fast reel (%.2fs, percobaan %d/%d)", delay, attempt, maxAttempts)

        local tStart = os.clock()
        while os.clock() - tStart < delay and not stopped() do
            RunService.Heartbeat:Wait()
        end
        if stopped() then break end

        pcall(function() mg:FireServer(true) end)

        -- tunggu GotFish; event "Stop" bisa datang duluan, jadi jangan putus karena reelAbort
        local t1 = os.clock()
        while os.clock() - t1 < 0.5 and FishState.enabled and not ReelAttempt.success do
            RunService.Heartbeat:Wait()
        end

        if not stopped() and attempt < maxAttempts then
            FishState.status = string.format("⚠️ Belum kena, ulangi (%d/%d)...", attempt, maxAttempts)
        end
    end

    FishState.reeling = false
    if ReelAttempt.success then
        FishState.status = "✅ Fast reel berhasil"
    elseif FishState.enabled and not FishState.reelAbort
        and getStatusValue(rod, "MiniGameActive") -- jangan spam tap kalau minigame sudah tutup
        and os.clock() - start < FishSpeed.reelMaxTime then
        return doReelSpamTap()
    end
    recastNow()
end

-- ============================================================
-- 🪝 HOOK EVENT ROD
-- ============================================================
local fishHookedRods = {}
local function hookRod(rod)
    if not rod or fishHookedRods[rod] then return end
    local remotes = getRodRemotes(rod)
    if not remotes then return end
    local miniGame     = remotes:FindFirstChild("MiniGame")
    local notifyClient = remotes:FindFirstChild("NotifyClient")
    if not miniGame or not notifyClient then return end
    fishHookedRods[rod] = true

    miniGame.OnClientEvent:Connect(function(action, info)
        if action == "Start" and HideMini.enabled then
            hideTargets()
        end
        if not FishState.enabled then return end
        if action == "Start" then
            FishState.lastBiteTime = os.clock()
            if not FishState.reeling then
                task.spawn(doReelSpam)
            end
        elseif action == "Stop" then
            FishState.reelAbort = true
            FishState.status = "Reel done"
            recastNow()
        end
    end)

    notifyClient.OnClientEvent:Connect(function(action, info)
        if not FishState.enabled then return end
        if action == "Bite" then
            FishState.lastBiteTime = os.clock()
            FishState.status = "🐟 Ikan nyangkut! LANGSUNG REEL..."
            if FishState.autoReel and not FishState.reeling then
                task.spawn(doReelSpam)
            end
        elseif action == "GotFish" then
            ReelAttempt.success = true
            FishState.stats.caught += 1
            local name = (typeof(info) == "table" and info.baseName) or tostring(info) or "Fish"
            FishState.status = "✅ Caught: " .. name
            if Shared and Shared.WebhookNotifyFish and _G.VRILZ_SendFishWebhook then
                task.spawn(function() _G.VRILZ_SendFishWebhook(info) end)
            end
            recastNow()
        elseif action == "CastFailed" then
            FishState.stats.fail += 1
            FishState.status = "❌ Cast failed"
        elseif action == "NoFishingZone" then
            FishState.status = "⚠ Not in fishing zone"
        end
    end)
end

-- ============================================================
-- 🔁 MAIN LOOP
-- ============================================================
local function startFishLoop()
    task.spawn(function()
        while true do
            if FishSpeed.loopDelay <= 0.01 then
                RunService.Heartbeat:Wait()
            else
                task.wait(FishSpeed.loopDelay)
            end
            if not FishState.enabled then continue end
            local char = LocalPlayer.Character
            if not char then FishState.status = "No character"; continue end
            if FishState.autoEquip and not getEquippedRod() then
                autoEquipRod()
                continue
            end
            local rod = getEquippedRod()
            if not rod then FishState.status = "Waiting for rod..."; continue end
            if not fishHookedRods[rod] then hookRod(rod) end
            if FishState.autoCast
                and not getStatusValue(rod, "FishingActive")
                and not getStatusValue(rod, "MiniGameActive")
                and not FishState.reeling
                and os.clock() - FishState.lastCastTime > FishSpeed.castCooldown then
                autoCast()
            end
            if FishState.autoReel
                and getStatusValue(rod, "MiniGameActive")
                and not FishState.reeling then
                FishState.lastBiteTime = os.clock()
                task.spawn(doReelSpam)
            end
        end
    end)
end

-- ============================================================
-- 🌐 EXPORT API
-- ============================================================
_G.VRILZ_FishState = FishState
_G.VRILZ_HideMini  = HideMini
_G.VRILZ_FishUI = {
    setStatus  = function(s) FishState.status = s end,
    setEnabled = function(v) FishState.enabled = v and true or false end,
    toggle     = function() FishState.enabled = not FishState.enabled end,
    isEnabled  = function() return FishState.enabled end,
    setHideMinigame = function(v)
        HideMini.enabled = v and true or false
        if not HideMini.enabled then restoreAll() end
    end,
    isHideMinigame  = function() return HideMini.enabled end,
}

-- ============================================================
-- 🚀 INIT
-- ============================================================
local function initAutoFish()
    startFishLoop()

    task.spawn(function()
        while true do
            task.wait(0.3)
            refreshSpeed()

            local wantOn = (Shared.AutoFish_Enabled == true)
            if wantOn ~= FishState.enabled then
                if wantOn then
                    FishState.autoEquip   = true
                    FishState.autoCast    = true
                    FishState.autoPerfect = true
                    FishState.autoReel    = true
                    FishState.reelAbort   = false
                    FishState.enabled     = true
                    HideMini.enabled         = true
                    local rod = getEquippedRod()
                    if rod and getStatusValue(rod, "MiniGameActive") then
                        hideTargets()
                    end
                else
                    FishState.enabled   = false
                    FishState.reelAbort = true
                    HideMini.enabled         = false
                    restoreAll()
                end
            end
        end
    end)
end

-- ============================================================
-- 🏔 AUTO SUMMIT v2 — STANDALONE (Baca AutoSummit_StartCP dari UI)
-- ============================================================

local SummitCfg = {
    FlySpeeds = { Low = 110, Medium = 125, High = 140 },
    FloorCheckDepth = 60,
    FloorTimeout = 8,
    WaitBetweenStep = 0.03,
    TPHeight = 5,
    WaitBetweenCP = 2.0,
    SoloWaits = { Low = 6, Medium = 5, High = 4 },   -- jeda per CP Solo Mode (detik)
    WaitAtBackBC = 0.8,
    SummitWaitBeforeReturn = 3.0,
    StartRenderDelay = 2.0,
    CPTolerance = 25,
    MaxRetryPerCP = 5,
}

local SummitCheckpoints = {
    {number = 1,  position = Vector3.new(464, 455, -8946)},
    {number = 2,  position = Vector3.new(450, 500, -9568)},
    {number = 3,  position = Vector3.new(398, 640, -10114)},
    {number = 4,  position = Vector3.new(487, 649, -10681)},
    {number = 5,  position = Vector3.new(1089, 736, -11156)},
    {number = 6,  position = Vector3.new(974, 746, -11809)},
    {number = 7,  position = Vector3.new(392, 896, -11839)},
    {number = 8,  position = Vector3.new(-326, 859, -11738)},
    {number = 9,  position = Vector3.new(-870, 864, -11737)},
    {number = 10, position = Vector3.new(-1282, 868, -12094)},
    {number = 11, position = Vector3.new(-1311, 900, -12834)},
    {number = 12, position = Vector3.new(-2327, 925, -12673)},
    {number = 13, position = Vector3.new(-2309, 928, -11857)},
    {number = 14, position = Vector3.new(-2445, 973, -11058)},
    {number = 15, position = Vector3.new(-3480, 993, -11015)},
    {number = 16, position = Vector3.new(-4226, 1012, -11018)},
    {number = 17, position = Vector3.new(-4651, 1091, -11665)},
    {number = 18, position = Vector3.new(-5544, 1113, -11652)},
    {number = 19, position = Vector3.new(-6767, 1106, -11507)},
    {number = 20, position = Vector3.new(-6761, 1115, -10801)},
}

local SummitTopPos = Vector3.new(-6766.2, 1310.5, -10078.6)
local SummitPrePos = Vector3.new(-6768.5, 1310.5, -10118.5) -- TP ke sini dulu, lalu jalan ke SummitTopPos
local SummitBackBCPos = nil -- diisi otomatis dari part BackBC di map

-- ═══ TERBANG + PENGAMAN ANTI-JATUH (dipakai Auto Summit dan Solo) ═══
local Fly = {}

function Fly.root()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

function Fly.hold(r, cf)
    r.Anchored = true
    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero
    if cf then r.CFrame = cf end
end

function Fly.floorBelow(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    params.RespectCanCollide = true
    params.IgnoreWater = true
    return workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -SummitCfg.FloorCheckDepth, 0), params)
end

-- tunggu lantai ke-load (karakter harus masih di-anchor)
function Fly.waitFloor(pos, alive)
    local stop = os.clock() + SummitCfg.FloorTimeout
    local lastRequest = -10
    while os.clock() < stop do
        if alive and not alive() then return nil end
        local hit = Fly.floorBelow(pos)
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

-- terbang mulus ke targetPos, mendarat hanya kalau ada lantai, lalu ditahan lagi
function Fly.to(targetPos, label, mode, state, alive, setStatus, stride)
    local root = Fly.root()
    if not root then return false end

    local target = targetPos + Vector3.new(0, SummitCfg.TPHeight, 0)
    state.inAir = true
    Fly.hold(root)

    local startPos = root.Position
    local flat = Vector3.new(target.X - startPos.X, 0, target.Z - startPos.Z)
    local dist = flat.Magnitude
    local dir = dist > 0.5 and flat.Unit or Vector3.zero
    local speed = SummitCfg.FlySpeeds[mode or "Low"] or SummitCfg.FlySpeeds.Low
    local traveled, lastStream = 0, 0

    while traveled < dist do
        local dt = task.wait(stride and SummitCfg.WaitBetweenStep or nil)
        if not alive() then return false end
        local r = Fly.root()
        if not r then return false end
        traveled = math.min(traveled + (stride or speed * dt), dist)
        local pos = Vector3.new(startPos.X + dir.X * traveled, target.Y, startPos.Z + dir.Z * traveled)
        Fly.hold(r, CFrame.new(pos))
        if os.clock() - lastStream > 0.5 then
            lastStream = os.clock()
            task.spawn(function()
                pcall(function() LocalPlayer:RequestStreamAroundAsync(pos, 2) end)
            end)
        end
        setStatus(string.format("%s [%d%%]", label or "TP", math.floor(traveled / dist * 100)))
    end

    local r = Fly.root()
    if not r then return false end
    Fly.hold(r, CFrame.new(target))

    -- PENGAMAN 1: jangan dilepas sebelum lantainya ada
    setStatus((label or "TP") .. " ⏳ tunggu lantai...")
    local floor = Fly.waitFloor(target, alive)
    r = Fly.root()
    if not alive() or not r then return false end
    if not floor then
        setStatus((label or "TP") .. " ⚠️ lantai belum ada, ditahan")
        return false
    end

    r.CFrame = CFrame.new(target)
    r.Anchored = false

    local startY, elapsed = target.Y, 0
    while elapsed < 2.0 do
        local dt = task.wait(0.05)
        elapsed = elapsed + dt
        if not alive() then return false end
        local rr = Fly.root()
        if not rr then return false end
        -- PENGAMAN 2: tembus lantai -> tarik balik dan tahan
        if rr.Position.Y < floor.Position.Y - 3 then
            Fly.hold(rr, CFrame.new(target))
            setStatus((label or "TP") .. " ⚠️ tembus lantai, ditarik balik")
            return false
        end
        if (startY - rr.Position.Y) >= 12 then break end
        if rr.AssemblyLinearVelocity.Magnitude < 0.5 and elapsed > 0.3 then break end
    end

    local last = Fly.root()
    if not last then return false end
    if (last.Position.Y - floor.Position.Y) <= 8 then
        state.inAir = false
        state.lastSafe = target
    end
    return true
end

-- TELEPORT TANPA ANCHOR (Solo): lantai tujuan dicek SEBELUM pindah
function Fly.jump(targetPos, label, state, alive, setStatus)
    local r = Fly.root()
    if not r then return false end
    local target = targetPos + Vector3.new(0, SummitCfg.TPHeight, 0)

    setStatus((label or "TP") .. " ⏳ cek lantai...")
    local floor = Fly.waitFloor(target, alive)
    r = Fly.root()
    if not alive() or not r then return false end
    if not floor then
        setStatus((label or "TP") .. " ⚠️ lantai belum ada, belum pindah")
        return false
    end

    state.inAir = true
    r.CFrame = CFrame.new(target)
    r.AssemblyLinearVelocity = Vector3.zero

    local elapsed = 0
    while elapsed < 1.0 do
        elapsed = elapsed + task.wait(0.05)
        if not alive() then return false end
        local rr = Fly.root()
        if not rr then return false end
        if rr.Position.Y < floor.Position.Y - 3 then
            rr.CFrame = CFrame.new(state.lastSafe or target)
            rr.AssemblyLinearVelocity = Vector3.zero
            setStatus((label or "TP") .. " ⚠️ tembus lantai, ditarik balik")
            return false
        end
        if rr.AssemblyLinearVelocity.Magnitude < 0.5 and elapsed > 0.3 then break end
    end

    state.inAir = false
    state.lastSafe = target
    return true
end

-- PENGAMAN 3: dimatikan di tengah jalan -> kembali ke titik aman terakhir
function Fly.rescue(state)
    if not state.inAir then return end
    local r = Fly.root()
    if r and state.lastSafe then
        Fly.hold(r, CFrame.new(state.lastSafe))
        Fly.waitFloor(state.lastSafe)
    end
    state.inAir = false
end

-- angka CP dari leaderstats (nil kalau tidak kebaca), isSummit
function Fly.readCP()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    local stat = ls and (ls:FindFirstChild("Checkpoint") or ls:FindFirstChild("CP") or ls:FindFirstChild("Stage"))
    if not stat then return nil, false end
    local v = tostring(stat.Value):lower()
    if v:find("summit") then return #SummitCheckpoints + 1, true end
    local n = tonumber(v) or tonumber(v:match("%d+"))
    if not n then return nil, false end
    return n, n > #SummitCheckpoints
end

-- belum kehitung: jalan kecil di sekitar CP + lompat biar benar-benar kesentuh
function Fly.walkTouch(center, reached, alive)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local r = Fly.root()
    if not (hum and r) then return false end
    if not Fly.floorBelow(r.Position) then return false end

    local walk, jp, jh = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight
    r.Anchored = false
    hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 16, 50, 7.2

    local ok = false
    for _, off in ipairs({ Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0),
        Vector3.new(0, 0, 4), Vector3.new(0, 0, -4), Vector3.new(0, 0, 0) }) do
        if ok or not alive() then break end
        hum:MoveTo(center + off)
        hum.Jump = true
        local stop = os.clock() + 1.0
        while os.clock() < stop and alive() do
            if reached() then ok = true break end
            local rr = Fly.root()
            if not rr then break end
            if rr.Position.Y < center.Y - 10 then
                rr.CFrame = CFrame.new(center + Vector3.new(0, SummitCfg.TPHeight, 0))
                rr.AssemblyLinearVelocity = Vector3.zero
                break
            end
            task.wait(0.1)
        end
    end

    if alive() then
        hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = walk, jp, jh
    end
    return ok
end

-- jalan kaki dari SummitPrePos ke SummitTopPos
function Fly.walkSummit(alive)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local r = Fly.root()
    if not (hum and r) then return false end
    -- jangan jalan kalau TP belum sampai atau belum ada lantai
    local flat = (r.Position - SummitPrePos) * Vector3.new(1, 0, 1)
    if flat.Magnitude > 20 or not Fly.floorBelow(r.Position) then return false end

    local walk, jp, jh = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight
    r.Anchored = false
    hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 16, 50, 7.2

    local arrived = false
    local stop = os.clock() + 8
    local lastPos, lastCheck = r.Position, os.clock()
    while os.clock() < stop and alive() do
        local rr = Fly.root()
        if not rr then break end
        if ((rr.Position - SummitTopPos) * Vector3.new(1, 0, 1)).Magnitude <= 4 then
            arrived = true
            break
        end
        hum:MoveTo(SummitTopPos)
        if os.clock() - lastCheck > 1 then
            if (rr.Position - lastPos).Magnitude < 2 then hum.Jump = true end -- nyangkut
            lastPos, lastCheck = rr.Position, os.clock()
        end
        task.wait(0.1)
    end

    hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = walk, jp, jh
    return arrived
end

local SummitRun = {
    enabled = false,
    status = "⏸️ Idle",
    loopCount = 0,
    summitCount = 0,
}

local function summitRoot()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

-- ═══ KUNCI char: FULL FREEZE ═══
local SummitSaved = {
    walk = nil, jump = nil, jumpHeight = nil,
    platformStand = nil, autoRotate = nil,
}

local function summitLockChar()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if hum then
        if SummitSaved.walk == nil then SummitSaved.walk = hum.WalkSpeed end
        if SummitSaved.jump == nil then SummitSaved.jump = hum.JumpPower end
        if SummitSaved.jumpHeight == nil then SummitSaved.jumpHeight = hum.JumpHeight end
        if SummitSaved.platformStand == nil then SummitSaved.platformStand = hum.PlatformStand end
        if SummitSaved.autoRotate == nil then SummitSaved.autoRotate = hum.AutoRotate end

        hum.WalkSpeed     = 0
        hum.JumpPower     = 0
        hum.JumpHeight    = 0
        hum.PlatformStand = false
        hum.AutoRotate    = false
    end
    if hrp then
        hrp.Anchored = true
        hrp.Velocity = Vector3.zero
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

local function summitUnlockChar()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    if hum then
        if SummitSaved.walk ~= nil then hum.WalkSpeed = SummitSaved.walk end
        if SummitSaved.jump ~= nil then hum.JumpPower = SummitSaved.jump end
        if SummitSaved.jumpHeight ~= nil then hum.JumpHeight = SummitSaved.jumpHeight end
        if SummitSaved.platformStand ~= nil then hum.PlatformStand = SummitSaved.platformStand end
        if SummitSaved.autoRotate ~= nil then hum.AutoRotate = SummitSaved.autoRotate end
    end
    if hrp then hrp.Anchored = false end

    SummitSaved.walk = nil
    SummitSaved.jump = nil
    SummitSaved.jumpHeight = nil
    SummitSaved.platformStand = nil
    SummitSaved.autoRotate = nil
end

-- ═══ DETEKSI CP: baca dari Leaderstats "Checkpoint" ═══
local function summitDetectCurrentCP()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if not ls then return 1, false end

    local stat = ls:FindFirstChild("Checkpoint")
    if not stat then return 1, false end

    local cpNum = tonumber(stat.Value) or 1
    if cpNum < 1 then cpNum = 1 end
    if cpNum > #SummitCheckpoints then cpNum = #SummitCheckpoints end

    return cpNum, true
end

-- ═══ DETEKSI CP DARI POSISI REAL (TANPA RADIUS) ═══
local function summitDetectCPByPosition()
    local root = summitRoot()
    if not root then return nil end

    local pos = root.Position
    local best, bestDist = nil, math.huge

    for _, cp in ipairs(SummitCheckpoints) do
        local d = (pos - cp.position).Magnitude
        if d < bestDist then
            bestDist = d
            best = cp
        end
    end

    if best then
        return best.number, bestDist
    end
    return nil
end

-- ═══ TENTUKAN CP AWAL: LANGSUNG KE CP BERIKUTNYA ═══
local function summitResolveStartCP()
    local lsCP = Fly.readCP()

    if not lsCP then
        return tonumber(Shared.AutoSummit_StartCP) or 1, "setting UI"
    end
    if lsCP < 0 or lsCP > #SummitCheckpoints then
        return 1, "leaderstats CP " .. lsCP .. " -> loop baru"
    end
    return lsCP + 1, "leaderstats CP " .. lsCP .. " -> lanjut"
end

-- ═══ NOTIF ═══
local function summitNotifyCP(cpNum)
    local msg = cpNum > #SummitCheckpoints and "📍 Next: SUMMIT" or ("📍 Next: CP " .. cpNum)
    if _G.VRILZ_Notify then
        _G.VRILZ_Notify(msg, "info")
    end
end

local function summitTpFast(targetPos, label)
    return Fly.to(targetPos, label, Shared.AutoSummit_SpeedMode, SummitRun,
        function() return SummitRun.enabled end,
        function(t) SummitRun.status = t end)
end

local function summitVerifyCP(cpPos, tolerance)
    tolerance = tolerance or SummitCfg.CPTolerance
    local root = summitRoot()
    if not root then return false, math.huge end
    local target = cpPos + Vector3.new(0, SummitCfg.TPHeight, 0)
    local dist = (root.Position - target).Magnitude
    return dist <= tolerance, dist
end

local function summitReadLeaderCP()
    return Fly.readCP()
end

-- CP sah HANYA kalau leaderstats sudah >= nomor CP
local function summitCPReached(cp)
    local lsCP = summitReadLeaderCP()
    return lsCP ~= nil and lsCP >= cp.number
end

local function summitTpToCP(cp, label, maxRetry)
    maxRetry = maxRetry or SummitCfg.MaxRetryPerCP
    for attempt = 1, maxRetry do
        if not SummitRun.enabled then return false end

        summitTpFast(cp.position, label .. " (try " .. attempt .. "/" .. maxRetry .. ")")
        task.wait(0.15)

        local reached = false
        for _ = 1, 10 do
            if summitCPReached(cp) then
                reached = true
                break
            end
            task.wait(0.1)
        end

        if not reached and SummitRun.enabled then
            SummitRun.status = label .. " 🚶 coba jalan di CP..."
            reached = Fly.walkTouch(cp.position,
                function() return summitCPReached(cp) end,
                function() return SummitRun.enabled end)
        end

        if not reached and Fly.readCP() == nil then
            SummitRun.status = "⚠️ Angka CP di leaderstats gak kebaca, ditahan"
            warn("[VRILZ] leaderstats CP tidak kebaca")
        end

        if reached then
            SummitRun.status = label .. " ✅ kesentuh"
            return true
        end

        SummitRun.status = string.format("%s ❌ belum kesentuh, retry %d/%d", label, attempt, maxRetry)
        task.wait(0.2)
    end
    return false
end

-- ═══ BALIK BC — nama objek: Workspace.BackBC.BackBC ═══
local function summitFindBackBC()
    local folder = workspace:FindFirstChild("BackBC")
    local part = folder and folder:FindFirstChild("BackBC")
    if part and part:IsA("BasePart") then return part end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n == "backbc" or n:find("back to bc")
                or n:find("backtobc") or n:find("back bc") then
                return obj
            end
        end
    end
    return nil
end

-- Dipakai Auto Summit dan Solo Mode.
local function summitBackBC(tpFn, alive, setStatus, noFallback)
    local part = summitFindBackBC()
    if part then SummitBackBCPos = part.Position end

    -- part belum pernah ketemu: jangan TP ke mana-mana, biar diulang
    if not SummitBackBCPos then
        setStatus("⚠️ Part BackBC belum ketemu di map")
        return false
    end

    local startRoot = summitRoot()
    local before = startRoot and startRoot.Position

    tpFn(SummitBackBCPos, "🏠 BackBC")
    task.wait(0.3)

    -- cari ulang, siapa tahu part baru ke-load setelah mendekat
    part = summitFindBackBC()
    if part then SummitBackBCPos = part.Position end
    local origin = SummitBackBCPos

    local function moved()
        local r = summitRoot()
        return r ~= nil and (r.Position - origin).Magnitude > 150
    end

    -- TP gagal (masih di tempat semula, jauh dari BackBC): jangan dianggap sukses
    local now = summitRoot()
    if before and now and (before - origin).Magnitude > 150
        and (now.Position - before).Magnitude < 30 then
        setStatus("⚠️ Belum sampai BackBC, ulangi")
        return false
    end

    for attempt = 1, 4 do
        if not alive() then return false end
        if moved() then return true end
        local r = summitRoot()
        if not r then return false end
        setStatus("🏠 Sentuh BackBC (try " .. attempt .. ")")

        local top = part and (part.Size.Y / 2 + 3) or 3
        if not Fly.waitFloor(origin + Vector3.new(0, top, 0), alive) then
            setStatus("⚠️ Lantai BackBC belum ada, ditahan")
            return false
        end
        r = summitRoot()
        if not r then return false end
        r.Anchored = false
        r.CFrame = CFrame.new(origin + Vector3.new(0, top, 0))
        r.AssemblyLinearVelocity = Vector3.new(0, -20, 0)
        task.wait(0.25)

        if not moved() and part then
            r.CFrame = CFrame.new(origin)
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(r, part, 0)
                    task.wait(0.1)
                    firetouchinterest(r, part, 1)
                end)
            end
            local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and fireproximityprompt then
                pcall(fireproximityprompt, prompt)
            end
        end

        for _ = 1, 10 do
            if moved() then return true end
            task.wait(0.15)
        end
    end

    -- cadangan 1: remote reset
    local storage = game:GetService("ReplicatedStorage")
    local events = storage:FindFirstChild("CPEvents")
    local remote = (events and events:FindFirstChild("ResetToBC")) or storage:FindFirstChild("ResetCPEvent")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer() end)
        task.wait(1.5)
        if moved() then return true end
    end

    if noFallback then return false end

    -- cadangan 2: terbang manual ke area CP 1
    if not alive() then return false end
    setStatus("⚠️ BackBC tidak merespon, TP manual ke bawah")
    tpFn(SummitCheckpoints[1].position, "🏠 Turun")
    return false
end

-- ═══ KE BACKBC: ulangi sampai berhasil, TIDAK lari ke CP 1 ═══
local function summitGoBackBC()
    while SummitRun.enabled do
        SummitRun.status = "🏠 Balik ke BackBC..."
        local ok = summitBackBC(summitTpFast,
            function() return SummitRun.enabled end,
            function(t) SummitRun.status = t end,
            true)
        if ok then return true end
        SummitRun.status = "🔄 BackBC belum kena, ulangi..."
        task.wait(1.0)
    end
    return false
end

local function summitMainLoop()
    for i = math.floor(SummitCfg.StartRenderDelay), 1, -1 do
        if not SummitRun.enabled then return end
        SummitRun.status = "⏳ Render... (" .. i .. "s)"
        task.wait(1)
    end

    local _, atSummit = summitReadLeaderCP()
    if atSummit then
        if not summitGoBackBC() then return end
        task.wait(SummitCfg.WaitAtBackBC)
    end

    local startNum, reason = summitResolveStartCP()
    if startNum < 1 then startNum = 1 end
    if startNum > #SummitCheckpoints + 1 then startNum = 1 end

    SummitRun.status = "🚀 Mulai dari CP " .. startNum .. " (" .. reason .. ")"
    summitNotifyCP(startNum)

    while SummitRun.enabled do
        SummitRun.loopCount += 1
        local n = SummitRun.loopCount

        local i = startNum
        while i <= #SummitCheckpoints do
            if not SummitRun.enabled then return end
            local cp = SummitCheckpoints[i]

            SummitRun.status = "🏔️ Loop #" .. n .. " — CP " .. cp.number

            local ok = summitTpToCP(cp, "CP " .. cp.number, SummitCfg.MaxRetryPerCP)

            if ok then
                SummitRun.status = "⏱️ CP " .. cp.number .. " done, tunggu 2s..."
                task.wait(SummitCfg.WaitBetweenCP)
                i += 1
            else
                SummitRun.status = "🔄 CP " .. cp.number .. " belum kesentuh, ulangi CP yang sama..."
                task.wait(1.0)
            end
        end

        if not SummitRun.enabled then return end

        SummitRun.status = "⭐ Loop #" .. n .. " — SUMMIT"
        local summitReached = false
        for attempt = 1, 5 do
            if not SummitRun.enabled then return end
            summitTpFast(SummitPrePos, "SUMMIT (try " .. attempt .. ")")
            SummitRun.status = "🚶 Jalan ke summit..."
            Fly.walkSummit(function() return SummitRun.enabled end)
            task.wait(0.2)

            local _, isSummit = summitReadLeaderCP()
            local root = summitRoot()
            local near = root and (root.Position - (SummitTopPos + Vector3.new(0, SummitCfg.TPHeight, 0))).Magnitude <= 30
            if isSummit or near then
                summitReached = true
                break
            end
        end
        if summitReached then
            SummitRun.summitCount += 1
        else
            SummitRun.status = "⚠️ Summit gak kesentuh, tetap ke BackBC"
        end

        task.wait(SummitCfg.SummitWaitBeforeReturn)
        if not SummitRun.enabled then return end

        if not summitGoBackBC() then return end
        task.wait(SummitCfg.WaitAtBackBC)

        if not SummitRun.enabled then return end

        startNum = 1
        SummitRun.status = "🔄 Loop berikutnya dari CP 1 (putaran baru)"
        summitNotifyCP(1)

        task.wait(0.5)
    end
end

local function initAutoSummit()
    if readfile and isfile then
        local ok, exists = pcall(isfile, "vrilz_summit_cp.txt")
        if ok and exists then
            local okRead, content = pcall(readfile, "vrilz_summit_cp.txt")
            if okRead and content then
                local num = tonumber(content)
                if num and num >= 1 and num <= 20 then
                    Shared.AutoSummit_StartCP = num
                end
            end
        end
    end
    if not Shared.AutoSummit_StartCP then
        Shared.AutoSummit_StartCP = 1
    end

    task.spawn(function()
        while true do
            task.wait(0.3)
            if not Shared then continue end
            local wantOn = Shared.AutoSummit_Enabled == true

            if wantOn and not SummitRun.enabled then
                if Shared.GhostMode_Enabled == true then
                    Shared.GhostMode_Enabled = false
                    task.wait(0.8)
                end
                local r0 = summitRoot()
                SummitRun.lastSafe = r0 and Fly.floorBelow(r0.Position) and r0.Position or nil
                SummitRun.inAir = false
                summitLockChar()
                SummitRun.enabled = true
                SummitRun.status = "🚀 Starting..."
                task.spawn(summitMainLoop)
            elseif not wantOn and SummitRun.enabled then
                SummitRun.enabled = false
                SummitRun.status = "⏹ Stopping..."
                task.wait(0.2)
                pcall(Fly.rescue, SummitRun)
                summitUnlockChar()
            end
        end
    end)

    task.spawn(function()
        local lastCP = -1
        while true do
            task.wait(1.0)
            local cpNum, valid = summitDetectCurrentCP()
            if valid and cpNum ~= lastCP then
                lastCP = cpNum
                Shared.AutoSummit_StartCP = cpNum
                if _G.VRILZ_UpdateSummitDropdown then
                    pcall(_G.VRILZ_UpdateSummitDropdown, cpNum)
                end
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        SummitSaved.walk = nil
        SummitSaved.jump = nil
        SummitSaved.jumpHeight = nil
        SummitSaved.platformStand = nil
        SummitSaved.autoRotate = nil
        if SummitRun.enabled then
            task.wait(2)
            summitLockChar()
        end
    end)

    _G.VRILZ_SaveSummitCP = function(num)
        num = tonumber(num) or 1
        if num < 1 then num = 1 end
        if num > 20 then num = 20 end
        Shared.AutoSummit_StartCP = num
        if writefile then
            pcall(writefile, "vrilz_summit_cp.txt", tostring(num))
        end
    end

    _G.VRILZ_SummitState = SummitRun
    _G.VRILZ_SummitDetectCP = summitDetectCurrentCP
end

-- ============================================================
-- 🛒 SHOP FEATURES — Auto Sell / Upgrade Rod / Buy Skin
-- ============================================================
local ShopSpeed = { loopDelay = 1.0 }

local ShopState = {
    autoSell      = false,
    autoUpgradeRod= false,
    autoBuySkin   = false,
    sellRarities  = {
        Common=false, Uncommon=false, Rare=false, Epic=false,
        Legendary=false, Mythic=false, SECRET=false, FORGOTTEN=false,
    },
    status = "Idle",
    stats  = { sold=0, koinsEarned=0, rodsUpgraded=0, skinsBought=0, lastError="" },
}

local ShopRemotes = {}
pcall(function()
    local M = RS:WaitForChild("Remote"):WaitForChild("Mancing")
    ShopRemotes.JualPilihan = M:WaitForChild("JualPilihan")
    ShopRemotes.JualSatu    = M:WaitForChild("JualSatu")
    local K = RS:WaitForChild("Remote"):WaitForChild("KoinShop")
    ShopRemotes.KoinAmbilData = K:WaitForChild("AmbilData")
    ShopRemotes.KoinBeli      = K:WaitForChild("Beli")
    ShopRemotes.KoinPakai     = K:WaitForChild("Pakai")
    local S = RS:WaitForChild("Remote"):WaitForChild("SkinShop")
    ShopRemotes.SkinAmbilPunya = S:WaitForChild("AmbilPunya")
    ShopRemotes.SkinMintaBeli  = S:WaitForChild("MintaBeli")
end)

local function getFishTools()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp then return {} end
    local out = {}
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and t:FindFirstChild("Handle") then
            local r = t:GetAttribute("Rarity")
            if r then
                table.insert(out, {
                    tool=t, uid=t:GetAttribute("UidIkan"), rarity=r,
                    harga=t:GetAttribute("Harga") or 0,
                })
            end
        end
    end
    return out
end

local function shouldSell(rarity)
    if not rarity then return false end
    local n = rarity
    if n:lower()=="secret" then n="SECRET" end
    if n:lower()=="mythical" then n="Mythic" end
    if n:lower()=="legend" then n="Legendary" end
    if n:lower()=="uncommon" then n="Uncommon" end
    if n:lower()=="forgotten" then n="FORGOTTEN" end
    return ShopState.sellRarities[n] == true
end

local function doAutoSell()
    local any = false
    for _, v in pairs(ShopState.sellRarities) do
        if v == true then any = true break end
    end
    if not any then
        ShopState.status = "⚠ Pilih rarity dulu di UI"
        return
    end

    local fishes = getFishTools()
    if #fishes == 0 then ShopState.status = "🐟 Backpack kosong" return end

    local toSell = {}
    for _, f in ipairs(fishes) do
        if shouldSell(f.rarity) then table.insert(toSell, f) end
    end
    if #toSell == 0 then
        ShopState.status = "✅ Tidak ada ikan cocok filter"
        return
    end

    ShopState.status = string.format("💰 Jual %d ikan...", #toSell)
    local uids = {}
    for _, f in ipairs(toSell) do if f.uid then table.insert(uids, f.uid) end end

    local ok, koin = false, 0
    if #uids > 0 and ShopRemotes.JualPilihan then
        local s, r = pcall(function() return ShopRemotes.JualPilihan:InvokeServer(uids) end)
        if s and type(r)=="number" and r>0 then koin=r; ok=true
        else ShopState.stats.lastError = "JualPilihan(uid): "..tostring(r) end
    end
    if not ok and ShopRemotes.JualSatu and #uids>0 then
        local total = 0
        for _, uid in ipairs(uids) do
            local s, r = pcall(function() return ShopRemotes.JualSatu:InvokeServer(uid) end)
            if s and type(r)=="number" then total += r end
            task.wait(0.1)
        end
        if total > 0 then koin=total; ok=true end
    end

    if ok then
        ShopState.stats.sold += #toSell
        ShopState.stats.koinsEarned += koin
        ShopState.status = string.format("✅ Jual %d → +%d Koin", #toSell, koin)
    else
        ShopState.status = "❌ Gagal: "..ShopState.stats.lastError
    end
end

local function doAutoUpgradeRod()
    if not ShopRemotes.KoinAmbilData then return end
    local s, data = pcall(function() return ShopRemotes.KoinAmbilData:InvokeServer() end)
    if not s or type(data)~="table" then return end
    local owned = data.rod or {}
    for name, isOwned in pairs(owned) do
        if not isOwned then
            ShopState.status = "🛒 Beli rod: "..name
            local s2, r = pcall(function() return ShopRemotes.KoinBeli:InvokeServer(name) end)
            if s2 and r then
                ShopState.stats.rodsUpgraded += 1
                ShopState.status = "✅ Beli rod: "..name
            else
                ShopState.status = "❌ Gagal beli rod: "..name
            end
            return
        end
    end
    ShopState.status = "✅ Semua rod udah punya"
end

local function doAutoBuySkin()
    if not ShopRemotes.SkinAmbilPunya then return end
    local s, owned = pcall(function() return ShopRemotes.SkinAmbilPunya:InvokeServer() end)
    if not s or type(owned)~="table" then return end
    local ItemDB = RS.Modules.Fishing.ItemDatabase
    local okDB, DB = pcall(require, ItemDB)
    if not okDB or not DB.GetAllSkins then return end
    local s2, skins = pcall(function() return DB.GetAllSkins() end)
    if not s2 or type(skins)~="table" then return end

    local koin = LocalPlayer:GetAttribute("Koin") or 0
    for _, sk in pairs(skins) do
        if type(sk)=="table" then
            local n = sk.Name or sk.nama or sk.id
            local p = sk.Price or sk.Harga or sk.price or 0
            if n and not owned[n] and p>0 and koin>=p then
                ShopState.status = "🛒 Beli skin: "..n
                local s3 = pcall(function() return ShopRemotes.SkinMintaBeli:InvokeServer(n) end)
                if s3 then
                    ShopState.stats.skinsBought += 1
                    ShopState.status = "✅ Beli skin: "..n
                    koin = koin - p
                end
                return
            end
        end
    end
end

local function startShopLoop()
    task.spawn(function()
        while true do
            task.wait(ShopSpeed.loopDelay)
            if not Shared then continue end
            ShopState.autoSell      = Shared.Shop_AutoSell_Enabled == true
            ShopState.autoUpgradeRod= Shared.Shop_AutoUpgradeRod_Enabled == true
            ShopState.autoBuySkin   = Shared.Shop_AutoBuySkin_Enabled == true
            if type(Shared.Shop_SellRarity) == "table" then
                for k, v in pairs(Shared.Shop_SellRarity) do
                    if ShopState.sellRarities[k] ~= nil then
                        ShopState.sellRarities[k] = v == true
                    end
                end
            end
            local fishBusy = _G.VRILZ_FishState and _G.VRILZ_FishState.reeling
            if fishBusy then continue end
            if ShopState.autoSell then pcall(doAutoSell) end
            if ShopState.autoUpgradeRod then pcall(doAutoUpgradeRod) end
            if ShopState.autoBuySkin then pcall(doAutoBuySkin) end
        end
    end)
end

_G.VRILZ_ShopState = ShopState
_G.VRILZ_ShopUI = {
    setStatus          = function(s) ShopState.status = s end,
    getStatus          = function() return ShopState.status end,
    setSellRarity      = function(r, e)
        if ShopState.sellRarities[r] ~= nil then ShopState.sellRarities[r] = e == true end
    end,
    getSellRarities    = function() return ShopState.sellRarities end,
    getStats           = function() return ShopState.stats end,
    listFishByRarity   = function()
        local fishes = getFishTools()
        local g = {}
        for _, f in ipairs(fishes) do
            g[f.rarity] = g[f.rarity] or {}
            table.insert(g[f.rarity], f.name or f.tool.Name)
        end
        return g, fishes
    end,
    sellNow = function() task.spawn(doAutoSell) end,
}
local function initShop() startShopLoop() end

-- ============================================================
-- 👻 GHOST MODE v3 — Real char invisible + DIKUNCI di tempat
-- ============================================================

local GHOST_DISTANCE = 15

local GhostState = {
    enabled         = false,
    clone           = nil,
    saved           = {},
    savedDisplay    = nil,
    savedCamSubject = nil,
    savedWalk       = nil,
    savedJump       = nil,
}

local function ghostLock(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hum then
        if GhostState.savedWalk == nil then GhostState.savedWalk = hum.WalkSpeed end
        if GhostState.savedJump == nil then GhostState.savedJump = hum.JumpPower end
        hum.WalkSpeed  = 0
        hum.JumpPower  = 0
        hum.JumpHeight = 0
    end
    if hrp then hrp.Anchored = true end
end

local function ghostUnlock(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hum then
        if GhostState.savedWalk ~= nil then hum.WalkSpeed  = GhostState.savedWalk end
        if GhostState.savedJump ~= nil then hum.JumpPower  = GhostState.savedJump end
        hum.JumpHeight = GhostState.savedJump or hum.JumpHeight
    end
    if hrp then hrp.Anchored = false end
    GhostState.savedWalk = nil
    GhostState.savedJump = nil
end

local function ghostHide(char)
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if GhostState.saved[d] == nil then GhostState.saved[d] = d.Transparency end
            d.Transparency = 1
            d.LocalTransparencyModifier = 1
        elseif d:IsA("Decal") then
            if GhostState.saved[d] == nil then GhostState.saved[d] = d.Transparency end
            d.Transparency = 1
        elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
            or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
            d.Enabled = false
        elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
            d.Enabled = false
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if GhostState.savedDisplay == nil then
            GhostState.savedDisplay = hum.DisplayDistanceType
        end
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    local hl = char:FindFirstChildOfClass("Highlight")
    if hl then hl.Enabled = false end
end

local function ghostRestore(char)
    for d, t in pairs(GhostState.saved) do
        if d and d.Parent then
            d.Transparency = t
            d.LocalTransparencyModifier = 0
        end
    end
    GhostState.saved = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
            or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles")
            or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
            d.Enabled = true
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and GhostState.savedDisplay then
        hum.DisplayDistanceType = GhostState.savedDisplay
        GhostState.savedDisplay = nil
    end
    local hl = char:FindFirstChildOfClass("Highlight")
    if hl then hl.Enabled = true end
end

local function ghostCreateClone(char)
    if GhostState.clone then
        GhostState.clone:Destroy()
        GhostState.clone = nil
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local oldArch = char.Archivable
    char.Archivable = true
    local ok, clone = pcall(function() return char:Clone() end)
    char.Archivable = oldArch
    if not ok or not clone then return end

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
            d:Destroy()
        end
    end
    for _, d in ipairs(clone:GetChildren()) do
        if d:IsA("Tool") then d:Destroy() end
    end

    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.HealthDisplayType  = Enum.HumanoidHealthDisplayType.AlwaysOff
        hum.PlatformStand      = true
        pcall(function() hum.EvaluateStateMachine = false end)
    end

    for _, cls in ipairs({"Shirt", "Pants", "ShirtGraphic"}) do
        local src = char:FindFirstChildOfClass(cls)
        if src then
            local old = clone:FindFirstChildOfClass(cls)
            if old then old:Destroy() end
            src:Clone().Parent = clone
        end
    end

    clone:PivotTo(hrp.CFrame * CFrame.new(0, 0, GHOST_DISTANCE))

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide = false
            d.Massless = true
        end
    end

    clone.Name = char.Name
    clone.Parent = workspace
    GhostState.clone = clone

    local cam = workspace.CurrentCamera
    local cloneHRP = clone:FindFirstChild("HumanoidRootPart")
    if cam and cloneHRP then
        cam.CameraSubject = cloneHRP
    end
end

local function ghostEnable()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    ghostCreateClone(char)
    task.wait(0.1)
    ghostHide(char)
    ghostLock(char)
    GhostState.enabled = true
end

local function ghostDisable()
    local char = LocalPlayer.Character
    if char then
        ghostUnlock(char)
        ghostRestore(char)
    end
    if GhostState.clone then
        GhostState.clone:Destroy()
        GhostState.clone = nil
    end
    local cam = workspace.CurrentCamera
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if cam and hum then
        cam.CameraSubject = hum
    end
    GhostState.enabled = false
end

local function initGhostMode()
    LocalPlayer.CharacterAdded:Connect(function()
        if GhostState.clone then
            GhostState.clone:Destroy()
            GhostState.clone = nil
        end
        GhostState.savedWalk = nil
        GhostState.savedJump = nil
        if GhostState.enabled then
            task.wait(2)
            pcall(ghostEnable)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(0.5)
            local wantOn = Shared and Shared.GhostMode_Enabled == true

            if wantOn and not GhostState.enabled then
                pcall(ghostEnable)
            elseif not wantOn and GhostState.enabled then
                pcall(ghostDisable)
            end

            if GhostState.enabled then
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if GhostState.clone and not GhostState.clone.Parent then
                        pcall(ghostCreateClone, char)
                    end
                    if GhostState.clone and GhostState.clone.Parent
                        and hrp.Transparency < 1 then
                        pcall(ghostHide, char)
                    end
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and (hum.WalkSpeed ~= 0 or not hrp.Anchored) then
                        pcall(ghostLock, char)
                    end
                end
                local cam = workspace.CurrentCamera
                local cloneHRP = GhostState.clone and GhostState.clone:FindFirstChild("HumanoidRootPart")
                if cam and cloneHRP and cam.CameraSubject ~= cloneHRP then
                    cam.CameraSubject = cloneHRP
                end
            end
        end
    end)
end

-- ============================================================
-- 🌐 AUTO JOIN SERVER — SEPI + REJOIN + JOB ID
-- ============================================================
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local JoinState = {
    enabled     = false,
    mode        = "server",
    keyword     = "",
    placeId     = nil,
    maxServers  = 150,
    retryDelay  = 5,
    retryCount  = 0,
    maxRetry    = 60,
    status      = "Idle",
    joining     = false,
    userIdCache = {},
}

local REJOIN_FILE = "vrilz_last_jobid.txt"

local function joinHttpGet(url)
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if req then
        local ok, res = pcall(function() return req({ Url = url, Method = "GET" }) end)
        if ok and res and res.Body then return res.Body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok then return body end
    return nil
end

local function joinHttpPost(url, bodyTable)
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if not req then return nil end
    local ok, res = pcall(function()
        return req({
            Url = url, Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode(bodyTable),
        })
    end)
    if ok and res and res.Body then return res.Body end
    return nil
end

local function joinResolveUserId(username)
    if not username or username == "" then return nil end
    local key = username:lower()
    if JoinState.userIdCache[key] then return JoinState.userIdCache[key] end
    local body = joinHttpPost("https://users.roblox.com/v1/usernames/users", {
        usernames = { username }, excludeBannedUsers = false,
    })
    if not body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or not data or not data.data or #data.data == 0 then return nil end
    local uid = tonumber(data.data[1].id)
    if uid then JoinState.userIdCache[key] = uid end
    return uid
end

local function joinScanServers(placeId, cursor)
    local url = string.format(
        "https://games.roblox.com/v1/games/%d/servers/Public?limit=100&sortOrder=Desc%s",
        placeId, cursor and ("&cursor=" .. cursor) or ""
    )
    local body = joinHttpGet(url)
    if not body then return nil, "HTTP failed" end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or not data or not data.data then return nil, "decode failed" end
    return data.data, nil, data.nextPageCursor
end

local function joinCheckPlayerInServer(placeId, jobId, targetUsername)
    local url = string.format(
        "https://games.roblox.com/v1/games/%d/servers/%s/players",
        placeId, jobId
    )
    local body = joinHttpGet(url)
    if not body then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or not data or not data.data then return false end
    local kw = targetUsername:lower()
    for _, p in ipairs(data.data) do
        if tostring(p.name or ""):lower() == kw then return true, p end
        if tostring(p.displayName or ""):lower() == kw then return true, p end
    end
    return false
end

local function joinFindServer(placeId, mode, keyword, maxScan)
    maxScan = maxScan or 150

    if mode == "jobid" then
        if not keyword or keyword == "" then return nil, "Server ID empty" end
        local raw = keyword:gsub("%s+", "")
        local isValid = raw:match(
            "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"
        )
        if not isValid then
            return nil, "Invalid Server ID format (must be UUID)"
        end
        return { id = raw, name = "Manual Server ID", playing = 0, maxPlayers = 0 }, nil, 1
    end

    if mode == "server" then
        local scanned, cursor, candidates = 0, nil, {}
        while scanned < maxScan do
            local servers, err, nextCursor = joinScanServers(placeId, cursor)
            if not servers then return nil, err end
            if #servers == 0 then break end
            for _, srv in ipairs(servers) do
                scanned = scanned + 1
                local playing = tonumber(srv.playing) or 0
                local maxP = tonumber(srv.maxPlayers) or 0
                if playing >= 1 and playing < maxP then
                    table.insert(candidates, srv)
                end
                if scanned >= maxScan then break end
            end
            if not nextCursor or nextCursor == "" then break end
            cursor = nextCursor
            task.wait(0.25)
        end
        if #candidates == 0 then
            return nil, string.format("Tidak ada server sepi (scan %d)", scanned)
        end
        table.sort(candidates, function(a, b)
            local pa = tonumber(a.playing) or 0
            local pb = tonumber(b.playing) or 0
            if pa ~= pb then return pa < pb end
            return (tonumber(a.maxPlayers) or 0) > (tonumber(b.maxPlayers) or 0)
        end)
        return candidates[1], nil, #candidates
    end

    if mode == "player" then
        local scanned, cursor = 0, nil
        while scanned < maxScan do
            local servers, err, nextCursor = joinScanServers(placeId, cursor)
            if not servers then return nil, err end
            if #servers == 0 then break end
            for _, srv in ipairs(servers) do
                scanned = scanned + 1
                if (tonumber(srv.playing) or 0) > 0 and srv.id then
                    local found = joinCheckPlayerInServer(placeId, srv.id, keyword)
                    if found then
                        JoinState.status = "🎯 Ketemu '" .. keyword .. "' di " .. tostring(srv.id):sub(1, 8)
                        return srv, nil, 1
                    end
                end
                if scanned >= maxScan then break end
                task.wait(0.15)
            end
            if not nextCursor or nextCursor == "" then break end
            cursor = nextCursor
            task.wait(0.3)
        end
        return nil, string.format("Player '%s' tidak ketemu (scan %d)", keyword, scanned)
    end

    return nil, "Mode invalid"
end

local function saveLastJobId(jobId, placeId)
    if not jobId then return end
    _G.VRILZ_LastJobId = { jobId = jobId, placeId = placeId or game.PlaceId }
    if writefile then
        pcall(writefile, REJOIN_FILE, jobId .. "|" .. tostring(placeId or game.PlaceId))
    end
end

local function loadLastJobId()
    if _G.VRILZ_LastJobId then return _G.VRILZ_LastJobId end
    if readfile and isfile then
        local ok, exists = pcall(isfile, REJOIN_FILE)
        if ok and exists then
            local okR, content = pcall(readfile, REJOIN_FILE)
            if okR and content then
                local jid, pid = content:match("^([^|]+)|(%d+)$")
                if jid then
                    _G.VRILZ_LastJobId = { jobId = jid, placeId = tonumber(pid) }
                    return _G.VRILZ_LastJobId
                end
            end
        end
    end
    return nil
end

local function joinDoJoin(server)
    if not server or not server.id then
        JoinState.status = "❌ Server invalid"
        return false
    end
    if JoinState.joining then return false end
    JoinState.joining = true
    JoinState.status = string.format("🚀 Join '%s' (%d/%d)...",
        tostring(server.name or "?"), tonumber(server.playing) or 0, tonumber(server.maxPlayers) or 0)
    local placeId = JoinState.placeId or game.PlaceId
    saveLastJobId(server.id, placeId)
    task.spawn(function()
        local ok, err = pcall(function()
            TeleportService:TeleportToPlaceInstance(placeId, server.id, LocalPlayer)
        end)
        if not ok then
            JoinState.status = "❌ Teleport gagal: " .. tostring(err)
            JoinState.joining = false
        end
    end)
    return true
end

local function joinRejoinNow()
    local last = loadLastJobId()
    if not last then
        JoinState.status = "❌ Belum ada JobId tersimpan"
        return false, "no saved jobid"
    end
    JoinState.status = "🔄 Rejoin ke server terakhir..."
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(last.placeId, last.jobId, LocalPlayer)
    end)
    if not ok then
        JoinState.status = "❌ Rejoin gagal: " .. tostring(err)
        return false, tostring(err)
    end
    return true
end

local function joinStartLoop()
    task.spawn(function()
        while true do
            task.wait(1)
            if not JoinState.enabled then JoinState.retryCount = 0; continue end
            if JoinState.joining then continue end
            if JoinState.mode == "player" and JoinState.keyword == "" then
                JoinState.status = "⚠ Username kosong"
                continue
            end
            if JoinState.mode == "jobid" and JoinState.keyword == "" then
                JoinState.status = "⚠ Job ID kosong"
                continue
            end
            if JoinState.retryCount >= JoinState.maxRetry then
                JoinState.status = "❌ Gagal setelah " .. JoinState.maxRetry .. "x"
                JoinState.enabled = false
                if Shared then Shared.AutoJoin_Enabled = false end
                continue
            end
            JoinState.retryCount = JoinState.retryCount + 1
            JoinState.status = string.format("🔍 Scan #%d (%s)...", JoinState.retryCount, JoinState.mode)
            local placeId = JoinState.placeId or game.PlaceId
            local server, err = joinFindServer(placeId, JoinState.mode, JoinState.keyword, JoinState.maxServers)
            if server then
                JoinState.status = "✅ Ketemu! Join..."
                joinDoJoin(server)
                return
            else
                JoinState.status = string.format("⏳ %s — retry %ds", err or "not found", JoinState.retryDelay)
                task.wait(JoinState.retryDelay)
            end
        end
    end)
end

local function joinNow(mode, keyword, placeId)
    JoinState.mode = mode or JoinState.mode
    JoinState.keyword = keyword or JoinState.keyword or ""
    JoinState.placeId = placeId or JoinState.placeId
    JoinState.retryCount = 0
    JoinState.joining = false
    if JoinState.mode == "player" then
        if JoinState.keyword == "" then
            JoinState.status = "⚠ Username kosong"
            return false, "empty"
        end
        local uid = joinResolveUserId(JoinState.keyword)
        if not uid then
            JoinState.status = "❌ Username tidak ditemukan"
            return false, "username not found"
        end
    end
    if JoinState.mode == "jobid" then
        if JoinState.keyword == "" then
            JoinState.status = "⚠ Server ID empty"
            return false, "empty"
        end
        local raw = JoinState.keyword:gsub("%s+", "")
        local isValid = raw:match(
            "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"
        )
        if not isValid then
            JoinState.status = "❌ Invalid Server ID (UUID required)"
            return false, "invalid uuid"
        end
        JoinState.keyword = raw
    end
    JoinState.status = "🔍 Manual scan (" .. JoinState.mode .. ")..."
    local server, err = joinFindServer(JoinState.placeId or game.PlaceId, JoinState.mode, JoinState.keyword, JoinState.maxServers)
    if server then
        joinDoJoin(server)
        return true
    else
        JoinState.status = "❌ " .. (err or "not found")
        return false, err
    end
end

local function initAutoJoin()
    loadLastJobId()
    task.spawn(function()
        while true do
            task.wait(0.5)
            if not Shared then continue end
            local wantOn = Shared.AutoJoin_Enabled == true
            if wantOn ~= JoinState.enabled then
                if wantOn then
                    JoinState.mode = Shared.AutoJoin_Mode or "server"
                    JoinState.keyword = Shared.AutoJoin_Keyword or ""
                    JoinState.placeId = Shared.AutoJoin_PlaceId
                    JoinState.maxServers = tonumber(Shared.AutoJoin_MaxScan) or 150
                    JoinState.retryDelay = tonumber(Shared.AutoJoin_RetryDelay) or 5
                    JoinState.maxRetry = tonumber(Shared.AutoJoin_MaxRetry) or 60
                    JoinState.retryCount = 0
                    JoinState.joining = false
                    JoinState.enabled = true
                    joinStartLoop()
                else
                    JoinState.enabled = false
                    JoinState.status = "⏹ Stopped"
                end
            end
        end
    end)

    _G.VRILZ_AutoJoin = {
        JoinNow = joinNow,
        RejoinNow = joinRejoinNow,
        GetState = function() return JoinState end,
        SetMode = function(m) JoinState.mode = m end,
        SetKeyword = function(k) JoinState.keyword = k end,
        SetPlaceId = function(p) JoinState.placeId = tonumber(p) end,
        ResolveUser = joinResolveUserId,
        GetLastJobId = loadLastJobId,
    }
end

-- ============================================================
-- 🏔 SOLO SUMMIT MODE
-- naik CP 1→20 dengan jeda per CP, dari CP 20 langsung SUMMIT → BackBC
-- ============================================================
local SoloState = {
    enabled = false,
    clone = nil,
    savedTransp = {},
    savedDisplay = nil,
    status = "⏸️ Idle",
    loopCount = 0,
    summitCount = 0,
}

local function soloRoot()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

-- ═══ HIDE real char (transparency=1, TANPA lock speed/anchor) ═══
local function soloHideRealChar()
    local char = LocalPlayer.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if SoloState.savedTransp[d] == nil then
                SoloState.savedTransp[d] = d.Transparency
            end
            d.Transparency = 1
            d.LocalTransparencyModifier = 1
        elseif d:IsA("Decal") then
            if SoloState.savedTransp[d] == nil then
                SoloState.savedTransp[d] = d.Transparency
            end
            d.Transparency = 1
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if SoloState.savedDisplay == nil then
            SoloState.savedDisplay = hum.DisplayDistanceType
        end
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
end

local function soloRestoreRealChar()
    local char = LocalPlayer.Character
    if not char then return end
    for d, t in pairs(SoloState.savedTransp) do
        if d and d.Parent then
            d.Transparency = t
            d.LocalTransparencyModifier = 0
        end
    end
    SoloState.savedTransp = {}
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and SoloState.savedDisplay then
        hum.DisplayDistanceType = SoloState.savedDisplay
        SoloState.savedDisplay = nil
    end
end

-- ═══ SPAWN CLONE di CP1 + camera nempel clone ═══
local function soloSpawnClone()
    if SoloState.clone then
        SoloState.clone:Destroy()
        SoloState.clone = nil
    end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    local oldArch = char.Archivable
    char.Archivable = true
    local ok, clone = pcall(function() return char:Clone() end)
    char.Archivable = oldArch
    if not ok or not clone then return end

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
            d:Destroy()
        end
    end
    for _, d in ipairs(clone:GetChildren()) do
        if d:IsA("Tool") then d:Destroy() end
    end

    local hum = clone:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        hum.PlatformStand = true
        pcall(function() hum.EvaluateStateMachine = false end)
    end

    for _, cls in ipairs({"Shirt", "Pants", "ShirtGraphic"}) do
        local src = char:FindFirstChildOfClass(cls)
        if src then
            local old = clone:FindFirstChildOfClass(cls)
            if old then old:Destroy() end
            src:Clone().Parent = clone
        end
    end

    local cp1 = SummitCheckpoints[1].position
    local offset = Vector3.new(0, SummitCfg.TPHeight, 0)
    clone:PivotTo(CFrame.new(cp1 + offset))

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Anchored = true
            d.CanCollide = false
            d.Massless = true
        end
    end

    clone.Name = char.Name
    clone.Parent = workspace
    SoloState.clone = clone

    local cam = workspace.CurrentCamera
    local cloneHRP = clone:FindFirstChild("HumanoidRootPart")
    if cam and cloneHRP then
        cam.CameraSubject = cloneHRP
    end
end

local function soloDestroyClone()
    if SoloState.clone then
        SoloState.clone:Destroy()
        SoloState.clone = nil
    end
end

-- ═══ TELEPORT (khusus Solo, tanpa anchor) ═══
local function soloTpStepByStep(targetPos, label)
    return Fly.jump(targetPos, label, SoloState,
        function() return SoloState.enabled end,
        function(t) SoloState.status = t end)
end

local function soloReadLeaderCP()
    return Fly.readCP()
end

-- CP sah HANYA kalau leaderstats sudah >= nomor CP
local function soloCPReached(cp)
    local lsCP = soloReadLeaderCP()
    return lsCP ~= nil and lsCP >= cp.number
end

-- ═══ TP KE CP + CEK + RETRY (khusus Solo) ═══
local function soloTpToCP(cp, label)
    local maxRetry = SummitCfg.MaxRetryPerCP
    for attempt = 1, maxRetry do
        if not SoloState.enabled then return false end

        soloTpStepByStep(cp.position, label .. " (try " .. attempt .. "/" .. maxRetry .. ")")
        task.wait(0.15)

        local reached = false
        for _ = 1, 10 do
            if soloCPReached(cp) then
                reached = true
                break
            end
            task.wait(0.1)
        end

        if not reached and SoloState.enabled then
            SoloState.status = label .. " 🚶 coba jalan di CP..."
            reached = Fly.walkTouch(cp.position,
                function() return soloCPReached(cp) end,
                function() return SoloState.enabled end)
        end

        if not reached and Fly.readCP() == nil then
            SoloState.status = "⚠️ Angka CP di leaderstats gak kebaca, ditahan"
            warn("[VRILZ] leaderstats CP tidak kebaca")
        end

        if reached then
            SoloState.status = label .. " ✅ kesentuh"
            return true
        end

        SoloState.status = string.format("%s ❌ belum kesentuh, retry %d/%d", label, attempt, maxRetry)
        task.wait(0.2)
    end
    return false
end

-- ═══ KE BACKBC: ulangi sampai berhasil, TIDAK lari ke CP 1 ═══
local function soloGoBackBC()
    while SoloState.enabled do
        SoloState.status = "🏠 Balik ke BackBC..."
        local ok = summitBackBC(soloTpStepByStep,
            function() return SoloState.enabled end,
            function(t) SoloState.status = t end,
            true)
        if ok then return true end
        SoloState.status = "🔄 BackBC belum kena, ulangi..."
        task.wait(1.0)
    end
    return false
end

-- ═══ MAIN LOOP ═══
local function soloMainLoop()
    for i = math.floor(SummitCfg.StartRenderDelay), 1, -1 do
        if not SoloState.enabled then return end
        SoloState.status = "⏳ Render... (" .. i .. "s)"
        task.wait(1)
    end

    local _, atSummit = soloReadLeaderCP()
    if atSummit then
        if not soloGoBackBC() then return end
        task.wait(SummitCfg.WaitAtBackBC)
    end

    local startNum = summitResolveStartCP()
    if startNum < 1 or startNum > #SummitCheckpoints + 1 then startNum = 1 end

    while SoloState.enabled do
        SoloState.loopCount += 1
        local n = SoloState.loopCount

        -- naik CP satu-satu; kalau gagal, ULANGI CP yang sama
        local i = startNum
        while i <= #SummitCheckpoints do
            if not SoloState.enabled then return end
            local cp = SummitCheckpoints[i]
            SoloState.status = "🏔️ Solo Loop #" .. n .. " — CP " .. cp.number

            local ok = soloTpToCP(cp, "CP " .. cp.number)

            if ok then
                SoloState.status = "✅ CP " .. cp.number .. " done"
                -- CP 20 tanpa jeda, langsung summit
                if i < #SummitCheckpoints then
                    task.wait(SummitCfg.SoloWaits[Shared.SoloSummit_SpeedMode or "Low"] or 6)
                end
                i += 1
            else
                SoloState.status = "🔄 CP " .. cp.number .. " belum kesentuh, ulangi CP yang sama..."
                task.wait(0.5)
            end
        end

        if not SoloState.enabled then return end

        -- SUMMIT (maksimal 5 percobaan)
        SoloState.status = "⭐ Loop #" .. n .. " — SUMMIT"
        local summitReached = false
        for attempt = 1, 5 do
            if not SoloState.enabled then return end
            soloTpStepByStep(SummitPrePos, "SUMMIT (try " .. attempt .. ")")
            SoloState.status = "🚶 Jalan ke summit..."
            Fly.walkSummit(function() return SoloState.enabled end)
            task.wait(0.15)

            local _, isSummit = soloReadLeaderCP()
            local r = soloRoot()
            local near = r and (r.Position - (SummitTopPos + Vector3.new(0, SummitCfg.TPHeight, 0))).Magnitude <= 30
            if isSummit or near then
                summitReached = true
                break
            end
            task.wait(0.3)
        end
        if summitReached then
            SoloState.summitCount += 1
        else
            SoloState.status = "⚠️ Summit gak kesentuh, tetap ke BackBC"
        end

        task.wait(SummitCfg.SummitWaitBeforeReturn)
        if not SoloState.enabled then return end

        -- habis summit WAJIB ke BackBC dulu
        if not soloGoBackBC() then return end
        task.wait(SummitCfg.WaitAtBackBC)

        startNum = 1
        task.wait(0.5)
    end
end

local function initSoloSummit()
    task.spawn(function()
        while true do
            task.wait(0.3)
            if not Shared then continue end
            local wantOn = Shared.SoloSummit_Enabled == true

            if wantOn and not SoloState.enabled then
                if Shared.AutoSummit_Enabled == true then
                    Shared.AutoSummit_Enabled = false
                    task.wait(0.8)
                end
                if Shared.GhostMode_Enabled == true then
                    Shared.GhostMode_Enabled = false
                    task.wait(0.5)
                end
                local r0 = soloRoot()
                SoloState.lastSafe = r0 and Fly.floorBelow(r0.Position) and r0.Position or nil
                SoloState.inAir = false
                SoloState.enabled = true
                SoloState.status = "🚀 Starting Solo Mode..."
                soloSpawnClone()
                task.wait(0.3)
                soloHideRealChar()
                task.spawn(soloMainLoop)
            elseif not wantOn and SoloState.enabled then
                SoloState.enabled = false
                SoloState.status = "⏹ Stopping..."
                task.wait(0.2)
                if SoloState.inAir and SoloState.lastSafe then
                    local back = soloRoot()
                    if back then
                        back.CFrame = CFrame.new(SoloState.lastSafe)
                        back.AssemblyLinearVelocity = Vector3.zero
                    end
                    SoloState.inAir = false
                end
                local r = soloRoot()
                if r then r.Anchored = false end
                soloDestroyClone()
                soloRestoreRealChar()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local cam = workspace.CurrentCamera
                if cam and hum then cam.CameraSubject = hum end
            end
        end
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        SoloState.savedTransp = {}
        SoloState.savedDisplay = nil
        if SoloState.enabled then
            task.wait(2)
            soloSpawnClone()
            soloHideRealChar()
        end
    end)

    _G.VRILZ_SoloState = SoloState
end


-- ============================================================
-- FEATURES.INIT
-- ============================================================
function Features.Init(sharedState)
    Shared = sharedState

    _G.VRILZ_Shared = Shared
    _G.VRILZ_UI_Shared = Shared

    pcall(Features.startAntiAFK)

    if not Features._autoFishStarted then
        Features._autoFishStarted = true
        pcall(initAutoFish)
    end

    if not Features._autoSummitStarted then
        Features._autoSummitStarted = true
        pcall(initAutoSummit)
    end

    if not Features._shopStarted then
        Features._shopStarted = true
        pcall(initShop)
    end

    if not Features._ghostStarted then
        Features._ghostStarted = true
        pcall(initGhostMode)
    end

    if not Features._autoJoinStarted then
        Features._autoJoinStarted = true
        pcall(initAutoJoin)
    end

    if not Features._soloSummitStarted then
        Features._soloSummitStarted = true
        pcall(initSoloSummit)
    end
end

_G.VRILZ_Features = Features

return Features
