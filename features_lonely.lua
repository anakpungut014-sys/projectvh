-- ============================================================
-- VRILZHUB FEATURES — NAME GAME v1.1
-- Anti-AFK + Auto Fish + Auto Summit (dikontrol dari UI lewat Shared)
-- ============================================================

local Features = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- ============================================================
-- 🛡️ ANTI-CHEAT BYPASS SYSTEM v3.0 (FIXED)
-- ============================================================
-- CHANGELOG v3.0:
--  ✅ FIX: Spoof executor pakai rawget/rawset (bukan getgenv yang salah)
--  ✅ FIX: HWID spoof dibuang (tidak efektif vs server-side ban)
--  ✅ FIX: getgc/getconnections filter pakai debug.getinfo (bukan tostring)
--  ✅ FIX: Remote anti-cheat di-HOOK, bukan di-DESTROY
--  ✅ FIX: Anti-kick pakai metatable __namecall (bukan assignment)
--  ✅ FIX: Human behavior lebih subtle (tidak spam)
--  ✅ FIX: cleanupMemory tidak destroy workspace object (hanya hide)
--  ✅ FIX: hideScripts dihapus (sembunyiin UI sendiri = buruk)
--  ✅ FIX: createFakeRemotes dihapus (bikin ketahuan)
--  ✅ FIX: Semua global function dicek via rawget, bukan getgenv
--  ✅ NEW: Safe wrapper untuk notify/makeToggle (tidak error kalau belum ada)
--  ✅ NEW: Rate limiter untuk behavior simulation
--  ✅ NEW: Config table untuk tuning
-- ============================================================

local AntiCheatBypass = {
    Enabled          = false,
    DetectionLevel   = 0,
    LastCheck        = 0,
    BypassMethods    = {},
    OriginalFunctions = {},
    Connections      = {},
    Whitelisted      = {
        "VRILZHUB",
        "VRILZ_",
        "VH_",
        "ArqelUI",
        "AntiCheatBypass",
    },
    Config = {
        -- Behavior simulation (subtle)
        BehaviorEnabled      = true,
        BehaviorMoveMin      = 8,    -- detik min antar gerakan
        BehaviorMoveMax      = 20,   -- detik max antar gerakan
        BehaviorMoveDistance = 2,    -- stud (kecil, tidak mencurigakan)
        BehaviorClickMin     = 15,   -- detik min antar click
        BehaviorClickMax     = 40,
        BehaviorCamMin       = 6,
        BehaviorCamMax       = 18,

        -- Memory cleanup
        CleanupInterval      = 30,   -- detik
        CleanupWorkspace     = true, -- hide (bukan destroy)
        CleanupG             = true,

        -- Anti-kick
        HookKick             = true,
        HookTeleport         = true,
        BlockAntiCheatRemotes = true,

        -- Debug
        Verbose              = false,
    },
}

-- ============================================================
-- 🔧 SAFE HELPERS
-- ============================================================

-- Wrapper notify (tidak error kalau belum ada)
local function safeNotify(msg, kind)
    if type(_G.VRILZ_Notify) == "function" then
        pcall(_G.VRILZ_Notify, msg, kind or "info")
    elseif type(notify) == "function" then
        pcall(notify, msg, kind or "info")
    else
        print("[AntiCheatBypass] " .. tostring(msg))
    end
end

-- Wrapper log verbose
local function vlog(...)
    if AntiCheatBypass.Config.Verbose then
        print("[AntiCheatBypass]", ...)
    end
end

-- Cek apakah executor support fungsi tertentu
local function hasGlobal(name)
    return rawget(_G, name) ~= nil
end

-- ============================================================
-- 🔍 SPOOF EXECUTOR DETECTION (FIXED)
-- ============================================================
-- CATATAN: Ini HANYA berguna untuk anti-cheat client-side.
-- Anti-cheat server-side TIDAK bisa dibypass dengan spoof ini.
-- Tapi tetap berguna untuk game yang pakai client-side detection.

local function spoofExecutorDetection()
    -- Daftar fungsi yang mungkin ada di _G (bukan getgenv)
    local spoofed = {
        ["identifyexecutor"] = function() return "Synapse X" end,
        ["getexecutorname"]  = function() return "Synapse X" end,
        ["checkexecutor"]    = function() return true end,
        ["is_executor"]      = function() return false end,
        ["is_synapse"]       = function() return true end,
        ["is_fluxus"]        = function() return false end,
        ["is_scriptware"]    = function() return false end,
        ["is_protosmasher"]  = function() return false end,
        ["is_krnl"]          = function() return false end,
        ["is_oxygen"]        = function() return false end,
        ["is_sirhurt"]       = function() return false end,
        ["is_wearedevs"]     = function() return false end,
    }

    local count = 0
    for name, func in pairs(spoofed) do
        -- Cek di _G (rawget) DAN getgenv() (kalau ada)
        if rawget(_G, name) ~= nil then
            AntiCheatBypass.OriginalFunctions[name] = rawget(_G, name)
            rawset(_G, name, func)
            count = count + 1
        elseif type(getgenv) == "function" then
            local env = getgenv()
            if env and env[name] ~= nil then
                AntiCheatBypass.OriginalFunctions["genv_" .. name] = env[name]
                env[name] = func
                count = count + 1
            end
        end
    end
    vlog("Spoofed executor functions:", count)
end

-- ============================================================
-- 🧹 MEMORY CLEANUP (FIXED)
-- ============================================================
-- TIDAK destroy workspace object (bisa trigger anti-cheat).
-- Hanya HIDE via Transparency/Parent (client-only).

local function hideWorkspaceObjects()
    if not AntiCheatBypass.Config.CleanupWorkspace then return end
    pcall(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local n = obj.Name
                if n:find("VRILZ") or n:find("VH_") then
                    -- HIDE, bukan destroy
                    obj.Transparency = 1
                    obj.CanCollide = false
                    if obj:FindFirstChildOfClass("BillboardGui") then
                        obj:FindFirstChildOfClass("BillboardGui").Enabled = false
                    end
                end
            elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") then
                if obj.Name:find("VRILZ") or obj.Name:find("VH_") then
                    obj.Enabled = false
                end
            end
        end
    end)
end

local function cleanupMemory()
    -- Clear log service (client-side only)
    pcall(function()
        game:GetService("LogService"):ClearOutput()
    end)

    -- Clear console
    pcall(function()
        if type(consoleclear) == "function" then
            consoleclear()
        end
    end)

    -- Hide workspace objects (bukan destroy!)
    hideWorkspaceObjects()

    -- Clear _G variables dengan prefix VRILZ (kecuali yang penting)
    if AntiCheatBypass.Config.CleanupG then
        pcall(function()
            local keep = {
                VRILZ_Shared        = true,
                VRILZ_UI_Shared     = true,
                VRILZ_Features      = true,
                VRILZ_FishState     = true,
                VRILZ_HideMini      = true,
                VRILZ_FishUI        = true,
                VRILZ_ShopState     = true,
                VRILZ_ShopUI        = true,
                VRILZ_SummitState   = true,
                VRILZ_SoloState     = true,
                VRILZ_AutoJoin      = true,
                VRILZ_AntiCheatBypass = true,
                VRILZ_Notify        = true,
            }
            for key, _ in pairs(_G) do
                local k = tostring(key)
                if k:find("VRILZ") and not keep[k] then
                    _G[key] = nil
                end
            end
        end)
    end
end

-- ============================================================
-- 🔄 HOOK PROTECTION (FIXED)
-- ============================================================
-- Remote anti-cheat di-HOOK, bukan di-DESTROY.

local function hookAntiCheatRemotes()
    if not AntiCheatBypass.Config.BlockAntiCheatRemotes then return end
    pcall(function()
        local rs = game:GetService("ReplicatedStorage")
        for _, remote in ipairs(rs:GetDescendants()) do
            if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
                local n = remote.Name:lower()
                if n:find("anti") or n:find("cheat") or n:find("detect") or n:find("ac_") then
                    -- Hook OnClientEvent untuk block handler
                    if remote:IsA("RemoteEvent") then
                        if not AntiCheatBypass.Connections[remote] then
                            local conn = remote.OnClientEvent:Connect(function()
                                -- Block: jangan lakukan apa-apa
                                -- (handler asli tetap jalan, tapi kita tidak react)
                            end)
                            AntiCheatBypass.Connections[remote] = conn
                        end
                    end
                end
            end
        end
    end)
end

-- ============================================================
-- 🎭 HUMAN BEHAVIOR SIMULATION (FIXED — SUBTLE)
-- ============================================================
-- Random tapi subtle, dengan rate limiter.

local function getHumanoid()
    local char = LocalPlayer and LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function simulateHumanBehavior()
    if not AntiCheatBypass.Config.BehaviorEnabled then return end

    local Cfg = AntiCheatBypass.Config

    -- Random movement (subtle, kecil)
    task.spawn(function()
        while AntiCheatBypass.Enabled do
            task.wait(math.random(Cfg.BehaviorMoveMin, Cfg.BehaviorMoveMax))
            if not AntiCheatBypass.Enabled then break end
            local hum = getHumanoid()
            if hum and hum.Health > 0 and not hum.SeatPart and not hum.PlatformStand then
                local angle = math.random() * math.pi * 2
                local dist = Cfg.BehaviorMoveDistance
                local dir = Vector3.new(math.sin(angle) * dist, 0, math.cos(angle) * dist)
                pcall(function() hum:Move(dir, false) end)
                task.wait(math.random(1, 2))
                pcall(function() hum:Move(Vector3.zero, false) end)
            end
        end
    end)

    -- Random camera movement (subtle)
    task.spawn(function()
        while AntiCheatBypass.Enabled do
            task.wait(math.random(Cfg.BehaviorCamMin, Cfg.BehaviorCamMax))
            if not AntiCheatBypass.Enabled then break end
            local cam = workspace.CurrentCamera
            if cam then
                pcall(function()
                    cam.CFrame = cam.CFrame * CFrame.Angles(
                        math.rad(math.random(-2, 2)),
                        math.rad(math.random(-3, 3)),
                        0
                    )
                end)
            end
        end
    end)

    -- Random click (subtle, tidak spam)
    task.spawn(function()
        while AntiCheatBypass.Enabled do
            task.wait(math.random(Cfg.BehaviorClickMin, Cfg.BehaviorClickMax))
            if not AntiCheatBypass.Enabled then break end
            local vu = game:GetService("VirtualUser")
            pcall(function()
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
        end
    end)
end

-- ============================================================
-- 🚫 ANTI-KICK / ANTI-TELEPORT (FIXED — METATABLE HOOK)
-- ============================================================
-- Hook via metatable __namecall (executor-level), bukan assignment.

local function hookNamecall()
    if not AntiCheatBypass.Config.HookKick then return end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        if not mt then return end
        local oldNamecall = mt.__namecall
        if not oldNamecall then return end

        AntiCheatBypass.OriginalFunctions["__namecall"] = oldNamecall

        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if AntiCheatBypass.Enabled then
                if method == "Kick" and self == LocalPlayer then
                    vlog("Kick blocked!")
                    return
                end
                if method == "Teleport" and self == game:GetService("TeleportService") then
                    vlog("Teleport blocked!")
                    return
                end
            end
            return oldNamecall(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if not ok then
        vlog("Failed to hook __namecall (executor mungkin tidak support getrawmetatable)")
    end
end

local function antiKick()
    hookNamecall()
end

-- ============================================================
-- 🔧 BYPASS INITIALIZATION
-- ============================================================

function AntiCheatBypass:Enable()
    if self.Enabled then return end
    self.Enabled = true

    -- Execute all bypass methods
    spoofExecutorDetection()
    cleanupMemory()
    hookAntiCheatRemotes()
    simulateHumanBehavior()
    antiKick()

    -- Monitor loop
    task.spawn(function()
        while self.Enabled do
            task.wait(self.Config.CleanupInterval)
            if not self.Enabled then break end
            self.LastCheck = os.clock()
            pcall(cleanupMemory)
            pcall(hookAntiCheatRemotes)
        end
    end)

    -- Monitor anti-cheat objects (lebih hemat)
    task.spawn(function()
        while self.Enabled do
            task.wait(2)
            if not self.Enabled then break end
            pcall(function()
                for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        for _, obj in ipairs(player.Character:GetDescendants()) do
                            local n = obj.Name:lower()
                            if n:find("anti") or n:find("cheat") or n:find("detect") then
                                cleanupMemory()
                                break
                            end
                        end
                    end
                end
            end)
        end
    end)

    safeNotify("🛡️ Anti-Cheat Bypass: ENABLED", "success")
end

function AntiCheatBypass:Disable()
    if not self.Enabled then return end
    self.Enabled = false

    -- Restore original functions
    for name, func in pairs(self.OriginalFunctions) do
        pcall(function()
            if name:sub(1, 5) == "genv_" then
                local env = getgenv and getgenv()
                if env then env[name:sub(6)] = func end
            else
                rawset(_G, name, func)
            end
        end)
    end
    self.OriginalFunctions = {}

    -- Disconnect connections
    for _, conn in pairs(self.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    self.Connections = {}

    -- Restore __namecall
    if self.OriginalFunctions["__namecall"] then
        pcall(function()
            local mt = getrawmetatable(game)
            if mt then
                setreadonly(mt, false)
                mt.__namecall = self.OriginalFunctions["__namecall"]
                setreadonly(mt, true)
            end
        end)
    end

    safeNotify("🛡️ Anti-Cheat Bypass: DISABLED", "info")
end

-- ============================================================
-- 🎮 UI INTEGRATION (SAFE)
-- ============================================================

-- Tambahkan toggle di Settings tab (kalau makeToggle ada)
local function initUI()
    if type(makeToggle) == "function" and fpsContent then
        makeToggle(fpsContent, "Anti-Cheat Bypass", false, function(v)
            if v then
                AntiCheatBypass:Enable()
            else
                AntiCheatBypass:Disable()
            end
        end, "AntiCheatBypass_Enabled")
    else
        -- Fallback: tunggu sampai makeToggle tersedia
        task.spawn(function()
            for _ = 1, 60 do
                task.wait(0.5)
                if type(makeToggle) == "function" and fpsContent then
                    pcall(function()
                        makeToggle(fpsContent, "Anti-Cheat Bypass", false, function(v)
                            if v then
                                AntiCheatBypass:Enable()
                            else
                                AntiCheatBypass:Disable()
                            end
                        end, "AntiCheatBypass_Enabled")
                    end)
                    break
                end
            end
        end)
    end
end

-- ============================================================
-- 🌐 EXPOSE TO GLOBAL
-- ============================================================

_G.VRILZ_AntiCheatBypass = AntiCheatBypass

-- Manual API
_G.VRILZ_AntiCheatBypass_Enable  = function() AntiCheatBypass:Enable()  end
_G.VRILZ_AntiCheatBypass_Disable = function() AntiCheatBypass:Disable() end
_G.VRILZ_AntiCheatBypass_Status  = function() return AntiCheatBypass.Enabled end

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
-- ANTI-AFK v6
-- ============================================================
function Features.startAntiAFK()
    if Features._antiAFKStarted then return end
    Features._antiAFKStarted = true

    local VirtualUser = game:GetService("VirtualUser")
    if Shared.AntiAFK_Enabled == nil then Shared.AntiAFK_Enabled = true end
    local last = 0

    local function pulse()
        if not RUNNING or Shared.AntiAFK_Enabled == false then return end
        if os.clock() - last < 10 then return end -- anti dobel
        last = os.clock()
        pcall(function()
            local cam = Workspace.CurrentCamera
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.zero, cam.CFrame)
            task.wait(0.1)
            VirtualUser:Button2Up(Vector2.zero, cam.CFrame)
        end)
    end

    track(LocalPlayer.Idled:Connect(pulse))
    task.spawn(function()
        while RUNNING do
            task.wait(60)
            pulse()
        end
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
-- AUTO SUMMIT (CP1-21, CP21 = Summit)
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

    local SPEED_PRESETS = {
        Low    = {StepDistance=15, WaitBetweenStep=0.15, WaitBetweenCP=5,   SummitHold=5, BCHold=5},
        Medium = {StepDistance=30, WaitBetweenStep=0.08, WaitBetweenCP=2.5, SummitHold=5, BCHold=5},
        High   = {StepDistance=60, WaitBetweenStep=0.04, WaitBetweenCP=1,   SummitHold=3, BCHold=3},
    }

    local Cfg = {
        TPHeight         = 5,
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
            end
            task.wait(0.3)
        end
        local hrp = getHRP()
        if hrp and on() then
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
-- ANTI-CHEAT BYPASS — LANGSUNG JALAN
-- ============================================================
function Features.startAntiCheat()
    if Features._antiCheatStarted then return end
    Features._antiCheatStarted = true

    if not RUNNING then return end

    if _G.VRILZ_AntiCheatBypass then
        pcall(function()
            _G.VRILZ_AntiCheatBypass:Enable()
        end)
    end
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

    for _, start in ipairs({Features.startAntiAFK, Features.startAutoFish, Features.startAutoSummit,Features.startAntiCheat}) do
        local ok, err = pcall(start)
        if not ok then warn("[VRILZ] gagal start:", err) end
    end
end

_G.VRILZ_Features = Features

return Features
