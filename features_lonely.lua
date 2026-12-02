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
        return Shared.AutoFish_Enabled == true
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
-- FEATURES.INIT
-- ============================================================
function Features.Init(sharedState)
    Shared = sharedState

    if Shared.AutoFish_Enabled == nil then Shared.AutoFish_Enabled = false end

    Features.startAntiAFK()
    Features.startAutoFish()
end

_G.VRILZ_Features = Features
_G.VRILZ_Shared = Shared
_G.VRILZ_UI_Shared = Shared

return Features
