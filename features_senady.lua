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

-- ===== matikan instance lama sebelum jalan lagi =====
local ENV = (getgenv and getgenv()) or _G
if ENV.VRILZ_FeaturesStop then pcall(ENV.VRILZ_FeaturesStop) end
local RUNNING, conns = true, {}
local function track(c) table.insert(conns, c) return c end
ENV.VRILZ_FeaturesStop = function()
    RUNNING = false
    if Shared then
        Shared.AutoFish_Enabled = false
        Shared.AutoSummit_Enabled = false
    end
    -- hentikan loop Auto Summit + buka kunci karakter (supaya tidak nyangkut WalkSpeed 0)
    if ENV.VH_SummitCleanup then pcall(ENV.VH_SummitCleanup) end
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
-- AUTO SUMMIT SENADY (v3 — aman saat OFF / ON ulang)
--  v3: OFF di tengah terbang -> karakter dibawa ke titik aman (CP terakhir), state humanoid
--      di-reset penuh. Loop dibungkus pcall (tidak bisa mati diam-diam). Ada log [Summit].
-- Perbaikan dari v1:
--  * Kunci karakter (WalkSpeed/Jump 0) sekarang AMAN: nilai asli disimpan per-humanoid,
--    selalu dibuka lagi saat OFF / script di-execute ulang / Stop, dan kalau WalkSpeed
--    nyangkut di 0 otomatis dikembalikan. Ini penyebab "gak bisa digerakin".
--  * Watchdog: kalau CP/SUMMIT tidak naik > 40 detik -> pulihkan sendiri
--    (reset state humanoid, tp ke CP terakhir, terakhir respawn).
--  * Terbang berhenti kalau ditarik balik server (rubberband/"bonk"), lalu coba lagi.
--  * Area tujuan di-stream dan ditahan DULU di ketinggian sebelum turun, jadi tidak
--    jatuh tembus map ke void karena lantai belum ke-load.
--  * Karakter mati / respawn ditangani, tidak dianggap macet.
--  * Lonjakan lag (dt besar) dibatasi supaya tidak "loncat" jauh dan kena anti-cheat.
-- ============================================================
;(function()
    local env = (getgenv and getgenv()) or _G

    -- matikan instance lama + buka kunci karakter kalau sebelumnya nyangkut
    if env.VH_SummitCleanup then pcall(env.VH_SummitCleanup) end

    -- posisi saat leaderstats.CP naik (hasil log): CP 1 sampai CP 30
    local CP = {
        {46.1,13.1,1380.5}, {136.1,121.0,2418.3}, {-179.4,220.3,3251.0}, {-1065.5,365.1,3568.2},
        {-1338.0,528.8,4261.5}, {-1518.6,769.1,4918.3}, {-2129.4,738.1,6100.6}, {-3242.9,737.1,6163.6},
        {-3273.6,740.9,6865.4}, {-2920.9,830.9,7688.2}, {-2928.6,845.8,8515.6}, {-3246.2,922.9,9265.7},
        {-3471.7,1021.1,9837.9}, {-3487.0,1021.1,10596.1}, {-3663.0,1045.1,11295.0}, {-3972.0,1113.1,12211.8},
        {-3999.5,1113.1,13093.6}, {-4033.1,1277.1,13992.6}, {-4342.4,1276.3,14975.8}, {-4744.8,1321.1,15839.1},
        {-4729.5,1321.1,16829.9}, {-4959.4,1392.9,17406.7}, {-5225.3,1528.9,18059.6}, {-5336.9,1732.9,18708.7},
        {-5379.8,1732.5,19671.9}, {-5398.3,1845.1,20389.0}, {-5695.2,1937.1,20876.8}, {-5744.0,1973.1,21185.0},
        {-6511.2,1976.9,21170.2}, {-6636.3,2044.9,21707.3},
    }
    local SUMMIT = {-6634.5, 2225.0, 22327.3} -- posisi saat SUMMIT +1 dan CP balik ke 0
    local BASE = {49.6, 24.4, 1381.2}

    local OFFSETS = {
        Vector3.new(0, 3, 0), Vector3.new(0, 1, 0), Vector3.new(4, 2, 0),
        Vector3.new(-4, 2, 0), Vector3.new(0, 2, 4), Vector3.new(0, 2, -4),
    }

    -- offset pendaratan: 6 pola awal, lalu cincin makin lebar (radius 6..30) kalau CP tidak mau naik
    local function offsetFor(n)
        if n < #OFFSETS then return OFFSETS[n + 1] end
        local k = n - #OFFSETS
        local ang = math.rad(k * 60)
        local radius = math.min(6 + math.floor(k / 6) * 4, 30)
        return Vector3.new(math.cos(ang) * radius, 3, math.sin(ang) * radius)
    end

    -- terbang: kecepatan (studs per detik); jeda (detik) hanya sekali setelah tiap CP kesentuh
    local STEPS = {
        Low    = { speed = 200, delay = 8 },
        Medium = { speed = 300, delay = 5 },
        High   = { speed = 500, delay = 3 },
    }
    local FLY_HEIGHT = 300      -- naik setinggi ini di atas titik tertinggi (start/tujuan) sebelum melaju
    local DESCEND_SPEED = 250   -- kecepatan turun maksimal saat mendarat
    local STUCK_TIMEOUT = 40    -- detik tanpa CP/SUMMIT naik -> dianggap macet, pulihkan
    local PULL_BACK_DIST = 80   -- kalau posisi melenceng segini dari yang kita set = ditarik server

    local function enabled()
        local S = _G.VRILZ_UI_Shared
        return S and S.AutoSummit_Enabled == true
    end

    local needRescue = false  -- true selama karakter 'menggantung' di udara / belum mendarat
    local failWhy = ""        -- alasan terakhir terbang gagal (buat log)
    local lastLogAt = 0

    local function log(...) print("[Summit]", ...) end
    local function logf(...) -- versi dibatasi (maks 1x / 2 detik) supaya console tidak banjir
        if os.clock() - lastLogAt > 2 then
            lastLogAt = os.clock()
            print("[Summit]", ...)
        end
    end

    local function stat(name)
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        local v = ls and ls:FindFirstChild(name)
        return v and tonumber(v.Value)
    end

    -- tidur yang langsung berhenti kalau Auto Summit dimatikan
    local function sleep(t)
        local stop = os.clock() + t
        while enabled() and os.clock() < stop do task.wait(0.1) end
    end

    local function waitFor(check, timeout)
        local stop = os.clock() + timeout
        while enabled() and os.clock() < stop do
            if check() then return true end
            task.wait(0.1)
        end
        return check()
    end

    local function getParts()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return char, root, hum
    end

    -- ===== KUNCI KARAKTER (aman): nilai asli disimpan per-humanoid =====
    -- ===== NOCLIP saat terbang: biar tidak nabrak atap/tebing/batu di jalur (penyebab nyangkut / mental) =====
    local ncConn, ncOrig = nil, {}
    local function setNoclip(on)
        if on then
            if ncConn then return end
            ncConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if not char then return end
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if ncOrig[d] == nil then ncOrig[d] = d.CanCollide end
                        d.CanCollide = false
                    end
                end
            end)
        else
            if ncConn then ncConn:Disconnect() ncConn = nil end
            for part, v in pairs(ncOrig) do
                if part and part.Parent then pcall(function() part.CanCollide = v end) end
            end
            ncOrig = {}
        end
    end

    local saved = nil

    local function lockChar()
        local _, root, hum = getParts()
        if hum then
            if not saved or saved.hum ~= hum then
                saved = {
                    hum = hum,
                    walk = hum.WalkSpeed > 0 and hum.WalkSpeed or 16,
                    jump = hum.JumpPower > 0 and hum.JumpPower or 50,
                    height = hum.JumpHeight > 0 and hum.JumpHeight or 7.2,
                }
            end
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hum.JumpHeight = 0
        end
        if root then root.AssemblyLinearVelocity = Vector3.zero end
    end

    local function unlockChar()
        setNoclip(false)
        local _, root, hum = getParts()
        if hum then
            local s = (saved and saved.hum == hum) and saved or nil
            -- kembalikan kalau masih ~0 (hasil kunci kita); nilai normal jangan disentuh
            if hum.WalkSpeed <= 1 then hum.WalkSpeed = s and s.walk or 16 end
            if hum.JumpPower <= 1 then hum.JumpPower = s and s.jump or 50 end
            if hum.JumpHeight <= 0.5 then hum.JumpHeight = s and s.height or 7.2 end
            hum.PlatformStand = false
            hum.Sit = false
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            local cam = workspace.CurrentCamera
            if cam then pcall(function() cam.CameraSubject = hum end) end
        end
        if root then
            root.Anchored = false
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        saved = nil
    end

    local function relock()
        local _, root = getParts()
        if root then root.AssemblyLinearVelocity = Vector3.zero end
    end

    -- tp langsung (muat area dulu supaya tidak jatuh)
    local function teleport(p, offset)
        local target = Vector3.new(p[1], p[2], p[3])
        pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 3) end)
        if not enabled() then return false end
        local _, root = getParts() -- ambil ulang, karakter bisa saja respawn selagi streaming
        if not root or not root.Parent then return false end
        root.AssemblyLinearVelocity = Vector3.zero
        local _, yaw = root.CFrame:ToOrientation()
        root.CFrame = CFrame.new(target + (offset or OFFSETS[1])) * CFrame.Angles(0, yaw, 0)
        needRescue = false -- sudah menapak di titik tujuan
        return true
    end

    -- berhenti dengan aman: buka kunci DULU, lalu kalau tadi masih di udara -> bawa ke titik aman
    -- (CP terakhir / basecamp) supaya tidak jatuh / nyangkut di dalam batu
    local function safeStop(cp)
        unlockChar()
        if not needRescue then return end
        cp = cp or stat("CP") or 0
        local p = (cp >= 1 and CP[cp]) or BASE
        local target = Vector3.new(p[1], p[2], p[3]) + Vector3.new(0, 3, 0)
        pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 3) end)
        local _, root, hum = getParts()
        if root and root.Parent and hum and hum.Health > 0 then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = CFrame.new(target)
            needRescue = false
            log("dibawa ke titik aman:", cp >= 1 and ("CP " .. cp) or "Basecamp")
        end
        unlockChar()
    end

    -- gerak lurus melewati titik-titik, posisi digeser tiap frame (tanpa anchor).
    -- return false kalau dimatikan / mati / timeout / ditarik balik server.
    local function moveAlong(root, hum, pts, speed, yaw)
        local seg, total = {}, 0
        for i = 1, #pts - 1 do
            seg[i] = (pts[i + 1] - pts[i]).Magnitude
            total = total + seg[i]
        end
        if total <= 0 then return true end

        local deadline = os.clock() + total / speed + 8
        local dist, lastStream, lastSet = 0, 0, nil
        while dist < total do
            local dt = math.min(RunService.Heartbeat:Wait(), 0.1) -- batasi lonjakan lag
            if not enabled() then failWhy = "dimatikan" return false end
            if not root.Parent or hum.Health <= 0 then failWhy = "karakter mati/respawn" return false end
            if os.clock() > deadline then failWhy = "timeout terbang" return false end
            if lastSet and (root.Position - lastSet).Magnitude > PULL_BACK_DIST then
                failWhy = string.format("ditarik balik server %.0f stud di (%.0f, %.0f, %.0f)",
                    (root.Position - lastSet).Magnitude, lastSet.X, lastSet.Y, lastSet.Z)
                return false -- ditarik balik server
            end

            dist = math.min(total, dist + speed * dt)
            local d, pos = dist, pts[#pts]
            for i = 1, #seg do
                if d <= seg[i] then
                    pos = pts[i]:Lerp(pts[i + 1], seg[i] > 0 and d / seg[i] or 1)
                    break
                end
                d = d - seg[i]
            end

            if os.clock() - lastStream > 0.5 then
                lastStream = os.clock()
                task.spawn(function()
                    pcall(function() LocalPlayer:RequestStreamAroundAsync(pos, 3) end)
                end)
            end

            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
            lastSet = pos
        end
        return true
    end

    -- tahan posisi di ketinggian sambil menunggu area tujuan ke-load
    local function streamHold(root, hum, holdPos, target, yaw)
        local done = false
        task.spawn(function()
            pcall(function() LocalPlayer:RequestStreamAroundAsync(target, 5) end)
            done = true
        end)
        local stop = os.clock() + 6
        while not done and os.clock() < stop do
            RunService.Heartbeat:Wait()
            if not enabled() or not root.Parent or hum.Health <= 0 then return false end
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = CFrame.new(holdPos) * CFrame.Angles(0, yaw, 0)
        end
        return true
    end

    -- terbang: naik tinggi -> melaju -> (tunggu area ke-load) -> turun mendarat di CP.
    -- return true kalau sudah mendarat di tujuan.
    local function flyToInner(p, offset, speed, force)
        if not enabled() then failWhy = "dimatikan" return false end
        local _, root, hum = getParts()
        if not root or not hum or hum.Health <= 0 then failWhy = "karakter belum siap" return false end

        local target = Vector3.new(p[1], p[2], p[3]) + (offset or OFFSETS[1])
        local start = root.Position

        -- sudah dekat: langsung pasang, tidak perlu terbang
        if not force and (target - start).Magnitude <= 60 then
            return teleport(p, offset)
        end

        local cy = math.max(start.Y, target.Y) + FLY_HEIGHT
        local up = Vector3.new(start.X, cy, start.Z)
        local over = Vector3.new(target.X, cy, target.Z)
        local _, yaw = root.CFrame:ToOrientation()

        needRescue = true -- mulai menggantung di udara
        if not moveAlong(root, hum, { start, up, over }, speed, yaw) then return false end
        if not streamHold(root, hum, over, target, yaw) then failWhy = "streaming/dimatikan" return false end
        if not moveAlong(root, hum, { over, target }, math.min(speed, DESCEND_SPEED), yaw) then return false end
        return teleport(p, offset)
    end

    -- pembungkus: error di dalam terbang tidak boleh mematikan loop
    local function flyTo(p, offset, speed, force)
        setNoclip(true)
        local ok, res = pcall(flyToInner, p, offset, speed, force)
        setNoclip(false)
        if not ok then
            failWhy = "error: " .. tostring(res)
            warn("[Summit] flyTo error:", res)
            return false
        end
        return res
    end

    -- pulihkan diri kalau macet
    local function recover(cp, n)
        local _, _, hum = getParts()
        unlockChar()
        if hum then
            pcall(function()
                hum.PlatformStand = false
                hum.Sit = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        if n >= 3 and hum then
            -- cara terakhir: respawn (game biasanya taruh di checkpoint terakhir)
            pcall(function() hum.Health = 0 end)
            sleep(6)
        else
            teleport(cp >= 1 and CP[cp] or BASE, OFFSETS[1])
            sleep(1)
        end
        if enabled() then lockChar() end
    end

    -- ===== token & cleanup =====
    env.VH_SummitToken = (env.VH_SummitToken or 0) + 1
    local token = env.VH_SummitToken

    env.VH_SummitCleanup = function()
        env.VH_SummitToken = (env.VH_SummitToken or 0) + 1 -- hentikan loop instance ini
        pcall(unlockChar)
        if needRescue then task.spawn(function() pcall(safeStop) end) end
    end

    -- cermin leaderstats.CP ke Shared tiap 0.15 detik, terpisah dari loop utama
    task.spawn(function()
        while env.VH_SummitToken == token do
            local S = _G.VRILZ_UI_Shared
            if S then S.AutoSummit_CP = stat("CP") end
            task.wait(0.15)
        end
    end)

    -- ===== loop utama =====
    task.spawn(function()
        local try, fails, recoveries = 0, 0, 0
        local wasOn = false
        local lastCp, lastTotal = nil, nil
        local lastProgress = os.clock()

        local function tick()
            local S = _G.VRILZ_UI_Shared -- diisi oleh UI.Init
            local on = (S and S.AutoSummit_Enabled) == true
            local cp, total = stat("CP"), stat("SUMMIT")
            if S then S.AutoSummit_CP = cp end

            if on and not wasOn then
                log("ON | CP =", cp, "| SUMMIT =", total)
                if not (cp and total) then
                    warn("[Summit] leaderstats CP/SUMMIT tidak ketemu -> tidak bisa jalan")
                end
            end

            if on then
                lockChar() -- idempotent, ikut karakter baru setelah respawn
            elseif wasOn then
                log("OFF | di udara:", needRescue)
                safeStop(cp) -- buka kunci + bawa ke titik aman kalau lagi menggantung
            end
            wasOn = on

            if not on then
                try, fails, recoveries = 0, 0, 0
                lastProgress = os.clock()
                return
            end
            if not (cp and total) then return end

            local _, root, hum = getParts()
            if not root or not hum or hum.Health <= 0 then
                -- lagi mati / respawn: tunggu, jangan dihitung macet
                lastProgress = os.clock()
                task.wait(0.5)
                return
            end

            -- ada kemajuan (CP atau SUMMIT berubah) -> reset semua hitungan
            if cp ~= lastCp or total ~= lastTotal then
                try, fails, recoveries = 0, 0, 0
                lastCp, lastTotal = cp, total
                lastProgress = os.clock()
            end

            if os.clock() - lastProgress > STUCK_TIMEOUT then
                -- WATCHDOG: macet terlalu lama
                recoveries = recoveries + 1
                log("macet > " .. STUCK_TIMEOUT .. "s -> pulihkan (ke-" .. recoveries .. ") | alasan terakhir:", failWhy)
                recover(cp, recoveries)
                if recoveries >= 3 then recoveries = 0 end
                try, fails = 0, 0
                lastProgress = os.clock()
                return
            end

            local cfg = STEPS[S.AutoSummit_Speed] or STEPS.Medium
            local off = offsetFor(try)
            -- tiap 6 kali gagal: terbang naik lalu mendarat ulang
            local force = try > 0 and try % 6 == 0

            if cp >= #CP then
                -- CP 30: tp ke puncak (CP balik ke 0), lalu ke basecamp
                local hit = teleport(SUMMIT, off)
                    and waitFor(function() return (stat("SUMMIT") or 0) > total end, 3)
                relock()
                if hit then
                    try = 0
                    lastProgress = os.clock()
                    sleep(2)
                    teleport(BASE)
                    relock()
                    sleep(3)
                    lastProgress = os.clock()
                else
                    try = try + 1
                end
            else
                -- terbang ke CP berikutnya; CP yang sama diulang sampai leaderstats naik
                local nextCp = cp + 1
                if flyTo(CP[nextCp], off, cfg.speed, force) then
                    try = try + 1
                    fails = 0
                    local hit = waitFor(function() return (stat("CP") or 0) >= nextCp end, 2)
                    relock()
                    if hit then
                        try = 0
                        lastProgress = os.clock()
                        sleep(cfg.delay) -- jeda hanya sekali per CP
                        lastProgress = os.clock()
                    else
                        logf("mendarat di CP " .. nextCp .. " tapi CP tidak naik | percobaan #" .. try
                            .. " | offset", off)
                    end
                else
                    -- terbang gagal (ditarik balik / jatuh / timeout)
                    fails = fails + 1
                    logf("terbang gagal:", failWhy, "| gagal beruntun =", fails)
                    if fails >= 3 then
                        fails = 0
                        teleport(cp >= 1 and CP[cp] or BASE, OFFSETS[1])
                        relock()
                        sleep(1)
                    end
                end
            end
        end

        while env.VH_SummitToken == token do
            task.wait(0.2)
            local ok, err = pcall(tick)
            if not ok then
                -- error tidak boleh mematikan loop: catat, tunggu sebentar, lanjut
                warn("[Summit] error di loop (lanjut):", err)
                task.wait(1)
            end
        end
    end)
end)()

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
