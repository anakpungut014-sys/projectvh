-- ============================================================
-- VRILZHUB UI — Mount Soreya v1.4 (AUTO-DETECT PC & MOBILE)
-- PC: 800x580 | Mobile: 88% x 78% viewport
-- ============================================================

local UI = {}
local Shared = nil

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- ====== AUTO-DETECT MOBILE ======
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ====== UI CONFIG ======
local UI_CONFIG = {
    MOBILE = {
    WIN_W = 340,
    WIN_H = 560,
    -- Note: di HP viewport < 452px, ini otomatis di-clamp jadi viewport.X - 32

    SIDEBAR_W = 64,     -- dari 58 → 64 (biar icon tab gak kejepit)
    TAB_H = 42,         -- dari 38 → 42
    TAB_ICON = 18,      -- dari 16 → 18
    TAB_SHOW_LABEL = false,
    CARD_HEADER = 32,   -- dari 30 → 32
    CARD_PAD_TOP = 10,
    CARD_PAD_BOT = 12,
    CARD_PAD_SIDE = 12,
    CARD_GAP = 8,
    TOGGLE_H = 36,      -- dari 34 → 36
    TOGGLE_W = 48,      -- dari 46 → 48
    TOGGLE_KNOB = 19,
    DROPDOWN_H = 40,    -- dari 38 → 40
    DROPDOWN_ITEM = 32,
    DROPDOWN_POPUP_W = 160,   -- dari 140 → 160 (biar teks gak kepotong)
    ACTION_H = 34,
    FONT_TITLE = 12,
    FONT_LABEL = 12,    -- dari 11 → 12
    FONT_MUTED = 10,    -- dari 9 → 10
    FONT_SMALL = 10,
    FONT_MED = 12,
    FONT_LARGE = 14,
    HEADER_H = 40,      -- dari 36 → 40
    SEARCH_H = 30,
    NOTIF_W = 280,      -- dari 260 → 280
    NOTIF_H = 48,
    OPEN_BTN = 52,
    CHAT_MSG_H = 46,
    CHAT_AVATAR = 22,
    CHAT_FONT = 11,
    CHAT_NAME_FONT = 10,
    CHAT_INPUT_H = 34,
    CHAT_SEND_W = 48,
    CHAT_BUBBLE_PAD = 8,
    CHAT_MAX_MSG = 100,
    CHAT_SHOW_AVATAR = false,
    CHAT_PANEL_H = 340,
},
    PC = {
        WIN_W = 720, WIN_H = 480,
        SIDEBAR_W = 152, TAB_H = 46, TAB_ICON = 17, TAB_SHOW_LABEL = true,
        CARD_HEADER = 36, CARD_PAD_TOP = 12, CARD_PAD_BOT = 14, CARD_PAD_SIDE = 16,
        CARD_GAP = 9, TOGGLE_H = 34, TOGGLE_W = 48, TOGGLE_KNOB = 18,
        DROPDOWN_H = 38, DROPDOWN_ITEM = 30, DROPDOWN_POPUP_W = 180, ACTION_H = 34,
        FONT_TITLE = 12, FONT_LABEL = 12, FONT_MUTED = 10, FONT_SMALL = 10,
        FONT_MED = 12, FONT_LARGE = 15,
        HEADER_H = 52, SEARCH_H = 34, NOTIF_W = 380, NOTIF_H = 52, OPEN_BTN = 56,
        -- LIVE CHAT
        CHAT_MSG_H = 54, CHAT_AVATAR = 30, CHAT_FONT = 12, CHAT_NAME_FONT = 11,
        CHAT_INPUT_H = 40, CHAT_SEND_W = 76, CHAT_BUBBLE_PAD = 12,
        CHAT_MAX_MSG = 200, CHAT_SHOW_AVATAR = true, CHAT_PANEL_H = 420,
    },
}

-- ====== KEY SYSTEM URL (dipindah ke atas biar ChatClient bisa akses) ======
local KEY_SYSTEM_URL = "https://key-system.vrilzwops.workers.dev"

local CFG = IS_MOBILE and UI_CONFIG.MOBILE or UI_CONFIG.PC

-- ⭐ Registry toggle (buat lock system)
_G.VRILZ_ToggleRegistry = _G.VRILZ_ToggleRegistry or {}

-- ====== THEME ======
local Themes = {
    Brutal = {
        BG = Color3.fromRGB(7, 8, 11), Surface = Color3.fromRGB(13, 14, 18),
        Surface2 = Color3.fromRGB(20, 20, 24), Surface3 = Color3.fromRGB(28, 28, 33),
        Stroke = Color3.fromRGB(255, 126, 20), Text = Color3.fromRGB(248, 249, 252),
        Muted = Color3.fromRGB(158, 162, 172), Accent = Color3.fromRGB(255, 126, 20),
        Accent2 = Color3.fromRGB(255, 170, 55), Accent3 = Color3.fromRGB(255, 210, 120),
        Success = Color3.fromRGB(70, 230, 140), Error = Color3.fromRGB(255, 75, 85),
    },
    Ice = {
        BG = Color3.fromRGB(5, 10, 20), Surface = Color3.fromRGB(10, 20, 35),
        Surface2 = Color3.fromRGB(15, 30, 50), Surface3 = Color3.fromRGB(20, 40, 65),
        Stroke = Color3.fromRGB(150, 220, 255), Text = Color3.fromRGB(240, 250, 255),
        Muted = Color3.fromRGB(150, 200, 240), Accent = Color3.fromRGB(50, 150, 255),
        Accent2 = Color3.fromRGB(150, 220, 255), Accent3 = Color3.fromRGB(255, 50, 80),
        Success = Color3.fromRGB(50, 255, 150), Error = Color3.fromRGB(255, 50, 80),
    },
    Fire = {
        BG = Color3.fromRGB(20, 5, 0), Surface = Color3.fromRGB(35, 10, 5),
        Surface2 = Color3.fromRGB(50, 15, 5), Surface3 = Color3.fromRGB(65, 20, 10),
        Stroke = Color3.fromRGB(255, 100, 50), Text = Color3.fromRGB(255, 240, 230),
        Muted = Color3.fromRGB(220, 170, 150), Accent = Color3.fromRGB(255, 100, 50),
        Accent2 = Color3.fromRGB(255, 200, 50), Accent3 = Color3.fromRGB(255, 50, 80),
        Success = Color3.fromRGB(50, 255, 150), Error = Color3.fromRGB(255, 50, 80),
    },
    Pink = {
        BG = Color3.fromRGB(20, 5, 15), Surface = Color3.fromRGB(35, 10, 25),
        Surface2 = Color3.fromRGB(50, 15, 35), Surface3 = Color3.fromRGB(65, 20, 45),
        Stroke = Color3.fromRGB(255, 105, 180), Text = Color3.fromRGB(255, 240, 250),
        Muted = Color3.fromRGB(230, 170, 210), Accent = Color3.fromRGB(255, 105, 180),
        Accent2 = Color3.fromRGB(255, 182, 220), Accent3 = Color3.fromRGB(255, 220, 245),
        Success = Color3.fromRGB(50, 255, 150), Error = Color3.fromRGB(255, 50, 80),
    },
    Green = {
        BG = Color3.fromRGB(5, 20, 10), Surface = Color3.fromRGB(10, 35, 20),
        Surface2 = Color3.fromRGB(15, 50, 30), Surface3 = Color3.fromRGB(20, 65, 40),
        Stroke = Color3.fromRGB(50, 255, 120), Text = Color3.fromRGB(240, 255, 245),
        Muted = Color3.fromRGB(170, 230, 190), Accent = Color3.fromRGB(50, 255, 120),
        Accent2 = Color3.fromRGB(150, 255, 180), Accent3 = Color3.fromRGB(200, 255, 220),
        Success = Color3.fromRGB(50, 255, 150), Error = Color3.fromRGB(255, 50, 80),
    },
    Blue = {
        BG = Color3.fromRGB(5, 10, 25), Surface = Color3.fromRGB(10, 20, 45),
        Surface2 = Color3.fromRGB(15, 30, 65), Surface3 = Color3.fromRGB(20, 40, 85),
        Stroke = Color3.fromRGB(50, 150, 255), Text = Color3.fromRGB(240, 245, 255),
        Muted = Color3.fromRGB(170, 200, 240), Accent = Color3.fromRGB(50, 150, 255),
        Accent2 = Color3.fromRGB(150, 200, 255), Accent3 = Color3.fromRGB(220, 235, 255),
        Success = Color3.fromRGB(50, 255, 150), Error = Color3.fromRGB(255, 50, 80),
    },
        Mustard = {
        BG = Color3.fromRGB(30, 25, 5), Surface = Color3.fromRGB(45, 38, 10),
        Surface2 = Color3.fromRGB(60, 50, 15), Surface3 = Color3.fromRGB(75, 62, 20),
        Stroke = Color3.fromRGB(230, 190, 50), Text = Color3.fromRGB(255, 250, 230),
        Muted = Color3.fromRGB(200, 180, 130), Accent = Color3.fromRGB(230, 190, 50),
        Accent2 = Color3.fromRGB(255, 220, 90), Accent3 = Color3.fromRGB(255, 240, 150),
        Success = Color3.fromRGB(150, 230, 100), Error = Color3.fromRGB(255, 80, 80),
    },
    Olive = {
        BG = Color3.fromRGB(20, 25, 10), Surface = Color3.fromRGB(35, 45, 20),
        Surface2 = Color3.fromRGB(50, 65, 30), Surface3 = Color3.fromRGB(65, 80, 40),
        Stroke = Color3.fromRGB(140, 170, 60), Text = Color3.fromRGB(245, 250, 235),
        Muted = Color3.fromRGB(180, 200, 140), Accent = Color3.fromRGB(140, 170, 60),
        Accent2 = Color3.fromRGB(180, 210, 90), Accent3 = Color3.fromRGB(210, 235, 140),
        Success = Color3.fromRGB(100, 220, 120), Error = Color3.fromRGB(255, 80, 80),
    },
}

local CurrentTheme = "Brutal"
local C = Themes[CurrentTheme]

local ThemeWidgets = {}
local function registerTheme(widget, key, property)
    table.insert(ThemeWidgets, {widget = widget, key = key, property = property})
end

local function applyTheme(themeName)
    CurrentTheme = themeName
    C = Themes[themeName]
    for _, item in ipairs(ThemeWidgets) do
        pcall(function()
            item.widget[item.property] = C[item.key]
        end)
    end
end

-- ============================================================
-- TITLE SYSTEM v2 — OWNER + PREMIUM CUSTOM TITLE + SAVE
-- ============================================================
local OWNER_USERID = 5126297278
_G.VRILZ_OwnerSet = {
    [5126297278] = true,
    [8798097498] = true,
}
_G.VRILZ_IsOwner = function(id) return _G.VRILZ_OwnerSet[id] == true end
local TITLE_GUI_NAME = "VRILZ_TitleTag"
local titleGuiRef = nil
local titleLoopRunning = false

-- ═══════════════════════════════════════════
-- SAVE/LOAD TITLE (pake writefile/readfile)
-- ═══════════════════════════════════════════
local TITLE_SAVE_FILE = "vrilz_title.txt"

-- ============================================================
-- WEBHOOK SAVE/LOAD + SENDER
-- ============================================================
local WEBHOOK_SAVE_FILE = "vrilz_webhook.txt"

local function saveWebhookURL(url)
    _G.VRILZ_WebhookURL = url
    if writefile then pcall(writefile, WEBHOOK_SAVE_FILE, url or "") end
end

local function loadWebhookURL()
    if _G.VRILZ_WebhookURL then return _G.VRILZ_WebhookURL end
    if readfile and isfile then
        local ok, exists = pcall(isfile, WEBHOOK_SAVE_FILE)
        if ok and exists then
            local okRead, content = pcall(readfile, WEBHOOK_SAVE_FILE)
            if okRead and content then
                content = content:gsub("^%s+", ""):gsub("%s+$", "")
                if content ~= "" then
                    _G.VRILZ_WebhookURL = content
                    return content
                end
            end
        end
    end
    return nil
end

local function sensorUsername(name)
    if not name or #name < 4 then return "***" end
    local len = #name
    local keep = math.max(2, math.floor(len * 0.3))
    local front = name:sub(1, keep)
    local back = name:sub(len - keep + 1)
    local stars = string.rep("*", math.max(1, len - keep * 2))
    return front .. stars .. back
end
_G.VRILZ_SensorUsername = sensorUsername

local WEBHOOK_RARITY_COLORS = {
    ["Common"] = 0xC8C8C8, ["UnCommon"] = 0x64FF64, ["Uncommon"] = 0x64FF64,
    ["Rare"] = 0x6496FF, ["Epic"] = 0xC864FF, ["Legendary"] = 0xFFC832,
    ["Mythical"] = 0xFF64C8, ["Mythic"] = 0xFF64C8, ["Secret"] = 0xFF5050,
}

-- ⭐ PROFILE WEBHOOK CONFIG (taruh SEBELUM sendFishWebhook)
local VH_AVATAR = "https://raw.githubusercontent.com/vrilz-bot-exploit/vrilzhub/main/WhatsApp%20Image%202026-10-16%20at%2018.56.22.jpeg"

local function sendFishWebhook(info)
    if not Shared or not Shared.WebhookEnabled then return end
    local url = Shared.WebhookURL
    if not url or url == "" then return end
    if typeof(info) ~= "table" then return end

    local fishName     = info.baseName or "Unknown"
    local fishRarity   = info.rarity or info.grade or "Unknown"
    local fishChance   = tonumber(info.chance) or 0
    local fishMutation = info.mutation or "Normal"
    local fishSize     = info.size or "Normal"
    local fishWeight   = tonumber(info.weight) or 0
    local fishWater    = info.waterType or "?"

    -- ═══ FILTER RARITY ═══
    local filter = Shared.WebhookSelectedRarities or {}
    local anySelected = false
    for _, v in pairs(filter) do if v == true then anySelected = true break end end
    if anySelected and not filter[fishRarity] then return end

    -- ═══ FORMAT CHANCE ═══
    local chanceStr
    if fishChance >= 1 then chanceStr = string.format("%.2f%%", fishChance)
    elseif fishChance >= 0.01 then chanceStr = string.format("%.2f%%", fishChance * 100)
    elseif fishChance >= 0.0001 then chanceStr = string.format("%.4f%%", fishChance * 100)
    else chanceStr = string.format("%.6f%%", fishChance * 100) end

    -- ═══ WARNA PER RARITY ═══
    local RARITY_COLORS = {
        ["Common"]    = 0xB0B4BC,
        ["UnCommon"]  = 0x7CF29E,
        ["Uncommon"]  = 0x7CF29E,
        ["Rare"]      = 0x5BA8FF,
        ["Epic"]      = 0xB86CFF,
        ["Legendary"] = 0xFFC93C,
        ["Mythical"]  = 0xFF6BD6,
        ["Mythic"]    = 0xFF6BD6,
        ["Secret"]    = 0xFF4D6D,
    }
    local RARITY_EMOJI = {
        ["Common"]    = "⚪",
        ["UnCommon"]  = "🟢",
        ["Uncommon"]  = "🟢",
        ["Rare"]      = "🔵",
        ["Epic"]      = "🟣",
        ["Legendary"] = "🟡",
        ["Mythical"]  = "🔴",
        ["Mythic"]    = "🔴",
        ["Secret"]    = "🟥",
    }

    local embedColor  = RARITY_COLORS[fishRarity] or 0x5865F2
    local rarityEmoji = RARITY_EMOJI[fishRarity]  or "⚪"

    -- ═══ USER FIELD ═══
    local userField = "`Disabled`"
    if Shared.WebhookShowUser then
        userField = "`" .. sensorUsername(LocalPlayer.DisplayName) .. "`"
    end

    -- ═══ THUMBNAIL IKAN (TETAP MUNCUL) ═══
    local fishImage = nil
    local fishAssetId = nil
    pcall(function()
        local RS = game:GetService("ReplicatedStorage")
        local imgDB = RS.Modules.Fishing.FishingImageDatabase
        local data = require(imgDB)
        if data and data.Fish then
            local key = info.originalName or info.baseName
            local fishData = data.Fish[key]
            if not fishData then
                for fishName, fd in pairs(data.Fish) do
                    if tostring(fishName):lower() == tostring(key):lower() then
                        fishData = fd
                        break
                    end
                end
            end
            local icon
            if fishData then
                if type(fishData) == "table" then
                    icon = fishData.Icon or fishData.icon
                elseif type(fishData) == "string" or type(fishData) == "number" then
                    icon = fishData
                end
            end
            if not icon and data.Default then
                icon = type(data.Default) == "table" and data.Default.Icon or data.Default
            end
            if icon then
                fishAssetId = tostring(icon):match("%d+")
            end
        end
    end)

    -- ⭐ RESOLVE assetId → URL gambar (Discord butuh URL, bukan JSON)
    if fishAssetId then
        local thumbApiUrl = "https://thumbnails.roblox.com/v1/assets?assetIds="
            .. fishAssetId .. "&size=420x420&format=Png"
        local ok, res = pcall(function() return game:HttpGet(thumbApiUrl) end)
        if ok and res then
            local okDec, decoded = pcall(function()
                return game:GetService("HttpService"):JSONDecode(res)
            end)
            if okDec and decoded and decoded.data and decoded.data[1] then
                local entry = decoded.data[1]
                if entry.state == "Completed" and entry.imageUrl then
                    fishImage = entry.imageUrl
                elseif entry.state == "Pending" then
                    task.wait(1)
                    local ok2, res2 = pcall(function() return game:HttpGet(thumbApiUrl) end)
                    if ok2 and res2 then
                        local okDec2, dec2 = pcall(function()
                            return game:GetService("HttpService"):JSONDecode(res2)
                        end)
                        if okDec2 and dec2 and dec2.data and dec2.data[1]
                            and dec2.data[1].state == "Completed" then
                            fishImage = dec2.data[1].imageUrl
                        end
                    end
                end
            end
        end
    end

    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if not req then return end
    local HttpService = game:GetService("HttpService")
    local ping = Shared.WebhookPingEveryone and "@everyone" or ""

    -- ═══ LAYOUT ═══
    local divider = "▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬"

    local description = table.concat({
        "> **" .. fishName .. "** was just caught! 🎣",
        "",
        divider,
        "",
        "**" .. rarityEmoji .. "  RARITY**  ·  `" .. string.upper(fishRarity) .. "`",
        "**🎲  CHANCE**   ·  `" .. chanceStr .. "`",
        "",
        divider,
    }, "\n")

    local fields = {
        { name = "🌊  Water Type", value = "```fix\n" .. fishWater .. "\n```", inline = true },
        { name = "⚖️  Weight", value = "```yaml\n" .. string.format("%.2f kg", fishWeight) .. "\n```", inline = true },
        { name = "📏  Size", value = "```yaml\n" .. fishSize .. "\n```", inline = true },
    }

    if fishMutation and fishMutation ~= "Normal" then
        table.insert(fields, {
            name = "✨  Mutation",
            value = "```diff\n+ " .. fishMutation .. "\n```",
            inline = true,
        })
        if #fields % 3 ~= 0 then
            table.insert(fields, { name = "\u{200b}", value = "\u{200b}", inline = true })
        end
    end

    table.insert(fields, { name = "👤  Caught By", value = userField, inline = false })

    -- ═══ EMBED — CUMA GANTI ICON, IKAN TETAP ═══
    local embed = {
        author = {
            name = "🐟  VRILZHUB  ·  FISHING LOG",
            icon_url = VH_AVATAR,          -- ⭐ GANTI (bukan emoji polos)
        },
        title = rarityEmoji .. "  " .. fishName,
        description = description,
        color = embedColor,
        fields = fields,
        footer = {
            text = "VRILZHUB  •  " .. os.date("%d %b %Y  ·  %H:%M:%S"),
            icon_url = VH_AVATAR,          -- ⭐ GANTI (bukan emoji polos)
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    }

    -- ⭐ IKAN TETAP MUNCUL (thumbnail)
    if fishImage then
        embed.thumbnail = { url = fishImage }
    end

    -- ⭐ PAYLOAD — CUMA GANTI AVATAR, IKAN AMAN ═══
    local payload = HttpService:JSONEncode({
        username = "VRILZHUB",
        avatar_url = VH_AVATAR,            -- ⭐ GANTI (bukan emoji polos)
        content = ping,
        embeds = { embed },
    })

    pcall(function()
        req({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = payload,
        })
    end)
end
_G.VRILZ_SendFishWebhook = sendFishWebhook

local function sendTestWebhook()
    if not Shared or not Shared.WebhookURL or Shared.WebhookURL == "" then return false end
    local req = (syn and syn.request) or (http and http.request) or http_request or request
    if not req then return false end

    local HttpService = game:GetService("HttpService")
    local ping = Shared.WebhookPingEveryone and "@everyone" or ""
    local divider = "▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬"

    local payload = HttpService:JSONEncode({
        username = "VRILZHUB",
        avatar_url = VH_AVATAR,            -- ⭐ GANTI (bukan emoji polos)
        content = ping,
        embeds = {
            {
                author = {
                    name = "🔔  VRILZHUB  ·  SYSTEM NOTIFICATION",
                    icon_url = VH_AVATAR,  -- ⭐ GANTI
                },
                title = "✅  Webhook Successfully Connected",
                description = table.concat({
                    "> The **VRILZHUB** system is now connected to this webhook.",
                    "",
                    divider,
                    "",
                    "**📡  Status**  ·  `ONLINE`",
                    "**🔐  Security**  ·  `Encrypted`",
                    "**⚙️  Endpoint**  ·  `Discord API v10`",
                    "",
                    divider,
                    "",
                    "> All fishing notifications will appear here.",
                }, "\n"),
                color = 0x5865F2,
                fields = {
                    { name = "👤  User", value = "```yaml\n" .. sensorUsername(LocalPlayer.DisplayName) .. "\n```", inline = true },
                    { name = "⏰  Time", value = "```yaml\n" .. os.date("%H:%M:%S") .. "\n```", inline = true },
                    { name = "📅  Date", value = "```yaml\n" .. os.date("%d/%m/%Y") .. "\n```", inline = true },
                },
                footer = {
                    text = "VRILZHUB  •  Premium Notification System",
                    icon_url = VH_AVATAR,  -- ⭐ GANTI
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            },
        },
    })

    local ok = pcall(function()
        req({
            Url = Shared.WebhookURL,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = payload,
        })
    end)
    return ok
end
_G.VRILZ_SendTestWebhook = sendTestWebhook

local function saveCustomTitle(title)
    if writefile then
        pcall(function()
            writefile(TITLE_SAVE_FILE, title or "")
        end)
    end
    -- Simpen juga ke _G biar cepet akses
    _G.VRILZ_CustomTitle = title
end

local function loadCustomTitle()
    -- Cek _G dulu
    if _G.VRILZ_CustomTitle then
        return _G.VRILZ_CustomTitle
    end
    
    -- Cek file
    if readfile and isfile then
        local ok, exists = pcall(isfile, TITLE_SAVE_FILE)
        if ok and exists then
            local okRead, content = pcall(readfile, TITLE_SAVE_FILE)
            if okRead and content then
                content = content:gsub("^%s+", ""):gsub("%s+$", "")
                if content ~= "" then
                    _G.VRILZ_CustomTitle = content
                    return content
                end
            end
        end
    end
    
    return nil
end

local function clearCustomTitle()
    _G.VRILZ_CustomTitle = nil
    if delfile and isfile then
        local ok, exists = pcall(isfile, TITLE_SAVE_FILE)
        if ok and exists then
            pcall(delfile, TITLE_SAVE_FILE)
        end
    end
end

-- ═══════════════════════════════════════════
-- CEK APAKAH USER BISA CUSTOM TITLE
-- ═══════════════════════════════════════════
local function canCustomTitle()
    -- Owner = selalu bisa
    if _G.VRILZ_IsOwner(LocalPlayer.UserId) then
        return true
    end
    
    -- Cek key type = PREMIUM
    if Shared and Shared.KeyType then
        local kt = tostring(Shared.KeyType):upper()
        if kt == "PREMIUM" or kt == "OWNER" or kt == "VIP" then
            return true
        end
    end
    
    return false
end

-- ═══════════════════════════════════════════
-- GET TITLE TEXT
-- ═══════════════════════════════════════════
local function getTitleText()
    -- Owner
    if _G.VRILZ_IsOwner(LocalPlayer.UserId) then
        local custom = _G.VRILZ_CustomTitle
        if custom and custom ~= "" then
            return "[👑 " .. custom .. "]"
        end
        return "[👑 OWNER]"
    end
    
    -- Premium user — cek custom title
    if canCustomTitle() then
        local custom = _G.VRILZ_CustomTitle
        if custom and custom ~= "" then
            return "[👑 " .. custom .. "]"
        end
    end
    
    -- Default
    return "[VH COMMUNITY]"
end

local function getTitleColors()
    -- Owner ATAU Premium = rainbow
    if _G.VRILZ_IsOwner(LocalPlayer.UserId) or canCustomTitle() then
        return {
            Color3.fromRGB(255, 0, 0),
            Color3.fromRGB(255, 127, 0),
            Color3.fromRGB(255, 255, 0),
            Color3.fromRGB(0, 255, 0),
            Color3.fromRGB(0, 255, 255),
            Color3.fromRGB(0, 0, 255),
            Color3.fromRGB(139, 0, 255),
            Color3.fromRGB(255, 0, 255),
        }
    else
        return {
            Color3.fromRGB(255, 0, 0),
            Color3.fromRGB(255, 255, 255),
        }
    end
end

local function removeTitle()
    if titleGuiRef then
        pcall(function() titleGuiRef:Destroy() end)
        titleGuiRef = nil
    end
end

local function buildTitle()
    removeTitle()

    local char = LocalPlayer.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    local bb = Instance.new("BillboardGui")
    bb.Name = TITLE_GUI_NAME
    bb.Size = UDim2.fromOffset(220, 32)
    bb.StudsOffset = Vector3.new(0, 2.8, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 500
    bb.Adornee = head
    bb.Parent = head
    titleGuiRef = bb

    local lbl = Instance.new("TextLabel")
    lbl.Name = "TitleLabel"
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.Text = getTitleText()
    lbl.TextColor3 = Color3.fromRGB(255, 0, 0)
    lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 15
    lbl.TextScaled = false
    lbl.TextWrapped = false
    lbl.Parent = bb

    -- Animasi rainbow
    if not titleLoopRunning then
        titleLoopRunning = true
        task.spawn(function()
            local idx = 1
            while titleLoopRunning do
                task.wait(0.12)
                if not Shared.ShowTitle then
                    idx = 1
                    continue
                end
                local colors = getTitleColors()
                if titleGuiRef and titleGuiRef.Parent then
                    local label = titleGuiRef:FindFirstChild("TitleLabel")
                    if label then
                        label.TextColor3 = colors[idx]
                    end
                end
                idx = idx + 1
                if idx > #colors then idx = 1 end
            end
        end)
    end
end

local function refreshTitle()
    if Shared.ShowTitle then
        buildTitle()
    else
        removeTitle()
    end
end

-- Auto refresh pas karakter respawn
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    refreshTitle()
end)

-- Expose function biar UI bisa panggil
_G.VRILZ_RefreshTitle = refreshTitle

-- ====== NOTIFICATION ======
local NotifHolder = nil

local function setupNotifHolder(parent)
    NotifHolder = Instance.new("Frame")
    NotifHolder.Name = "NotifHolder"
    NotifHolder.AnchorPoint = Vector2.new(0.5, 0)
    NotifHolder.Position = UDim2.new(0.5, 0, 0, 20)
    NotifHolder.Size = UDim2.fromOffset(420, 320)
    NotifHolder.BackgroundTransparency = 1
    NotifHolder.ZIndex = 500
    NotifHolder.Parent = parent
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Top
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = NotifHolder
end

-- ============================================================
-- 🌠 PREMIUM METEOR GLOW NOTIFICATION v3
-- Meteor jatuh dari atas + text auto-fit (gak pernah keluar)
-- ============================================================
local function notify(text, type)
    if not NotifHolder then return end
    type = type or "info"

    -- ═══ WARNA PER TYPE (NO GREEN) ═══
    local color, glowColor, icon, gradientTop, gradientBot
    if type == "success" then
        color = Color3.fromRGB(80, 180, 255)          -- biru cyan (bukan ijo)
        glowColor = Color3.fromRGB(120, 220, 255)
        icon = "✓"
        gradientTop = Color3.fromRGB(18, 40, 65)
        gradientBot = Color3.fromRGB(8, 16, 28)
    elseif type == "error" then
        color = Color3.fromRGB(255, 90, 100)
        glowColor = Color3.fromRGB(255, 40, 70)
        icon = "✕"
        gradientTop = Color3.fromRGB(62, 24, 28)
        gradientBot = Color3.fromRGB(22, 8, 10)
    elseif type == "warning" then
        color = Color3.fromRGB(255, 200, 80)
        glowColor = Color3.fromRGB(255, 160, 30)
        icon = "!"
        gradientTop = Color3.fromRGB(60, 46, 16)
        gradientBot = Color3.fromRGB(22, 18, 8)
    else
        color = Color3.fromRGB(170, 130, 255)         -- ungu buat info
        glowColor = Color3.fromRGB(200, 160, 255)
        icon = "✦"
        gradientTop = Color3.fromRGB(35, 22, 60)
        gradientBot = Color3.fromRGB(14, 10, 26)
    end

    -- ═══ UKURAN KECIL ═══
    local isMob = IS_MOBILE
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local maxW = isMob and math.min(vp.X - 40, 230) or 270
    local notifW = math.clamp(maxW, 190, 290)
    local notifH = isMob and 46 or 52

    -- ═══ MAIN CONTAINER ═══
    local notif = Instance.new("Frame")
    notif.Size = UDim2.fromOffset(notifW, notifH)
    notif.BackgroundColor3 = gradientBot
    notif.BorderSizePixel = 0
    notif.ZIndex = 501
    notif.ClipsDescendants = true        -- ⭐ meteor kepotong di dalam card
    notif.Parent = NotifHolder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = notif

    -- ═══ GRADIENT BODY ═══
    local bodyGradient = Instance.new("UIGradient")
    bodyGradient.Rotation = 115
    bodyGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, gradientTop),
        ColorSequenceKeypoint.new(0.5, gradientBot),
        ColorSequenceKeypoint.new(1, gradientBot),
    })
    bodyGradient.Parent = notif

    -- ═══ NEON STROKE ═══
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = 1.5
    stroke.Transparency = 0.12
    stroke.Parent = notif

    -- ═══ TOP GLOSS ═══
    local gloss = Instance.new("Frame")
    gloss.Size = UDim2.new(1, -16, 0, 1)
    gloss.Position = UDim2.fromOffset(8, 1)
    gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    gloss.BackgroundTransparency = 0.75
    gloss.BorderSizePixel = 0
    gloss.ZIndex = 503
    gloss.Parent = notif
    local glc = Instance.new("UICorner")
    glc.CornerRadius = UDim.new(1, 0)
    glc.Parent = gloss

    -- ═══ METEOR LAYER (di dalam card, di belakang konten) ═══
    local meteorLayer = Instance.new("Frame")
    meteorLayer.Name = "MeteorLayer"
    meteorLayer.Size = UDim2.fromScale(1, 1)
    meteorLayer.BackgroundTransparency = 1
    meteorLayer.ZIndex = 502
    meteorLayer.ClipsDescendants = true
    meteorLayer.Parent = notif

    -- ═══ ICON ═══
    local iconSize = isMob and 26 or 30
    local iconBg = Instance.new("Frame")
    iconBg.Size = UDim2.fromOffset(iconSize, iconSize)
    iconBg.Position = UDim2.new(0, isMob and 8 or 10, 0.5, 0)
    iconBg.AnchorPoint = Vector2.new(0, 0.5)
    iconBg.BackgroundColor3 = color
    iconBg.BorderSizePixel = 0
    iconBg.ZIndex = 505
    iconBg.Parent = notif
    local ic = Instance.new("UICorner")
    ic.CornerRadius = UDim.new(1, 0)
    ic.Parent = iconBg

    local iconGrad = Instance.new("UIGradient")
    iconGrad.Rotation = 135
    iconGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color),
        ColorSequenceKeypoint.new(1, glowColor),
    })
    iconGrad.Parent = iconBg

    local iconGlow = Instance.new("Frame")
    iconGlow.Size = UDim2.new(1, 6, 1, 6)
    iconGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
    iconGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    iconGlow.BackgroundColor3 = glowColor
    iconGlow.BackgroundTransparency = 0.7
    iconGlow.BorderSizePixel = 0
    iconGlow.ZIndex = 504
    iconGlow.Parent = iconBg
    local igc = Instance.new("UICorner")
    igc.CornerRadius = UDim.new(1, 0)
    igc.Parent = iconGlow

    local iconLbl = Instance.new("TextLabel")
    iconLbl.Size = UDim2.fromScale(1, 1)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Text = icon
    iconLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    iconLbl.Font = Enum.Font.GothamBlack
    iconLbl.TextSize = isMob and 14 or 16
    iconLbl.ZIndex = 506
    iconLbl.Parent = iconBg

    -- ═══ TEXT LABEL (AUTO-FIT) ═══
    local textX = (isMob and 8 or 10) + iconSize + (isMob and 7 or 9)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -(textX + (isMob and 7 or 10)), 1, -4)
    label.Position = UDim2.fromOffset(textX, 2)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(248, 250, 255)
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextWrapped = true
    label.TextTruncate = Enum.TextTruncate.None
    label.ZIndex = 505
    label.Parent = notif

    local baseSize = isMob and 11 or 12
    local minSize = isMob and 8 or 9
    label.TextSize = baseSize

    local function autoFit()
        local fitSize = baseSize
        label.TextSize = fitSize
        local safety = 20
        while not label.TextFits and fitSize > minSize and safety > 0 do
            fitSize = fitSize - 1
            label.TextSize = fitSize
            safety = safety - 1
            task.wait()
        end
        if not label.TextFits and fitSize <= minSize then
            label.TextTruncate = Enum.TextTruncate.AtEnd
        end
    end
    task.defer(autoFit)

    -- ═══ METEOR DI DALAM CARD (horizontal streak) ═══
    local function spawnInnerMeteor()
        if not notif.Parent or not meteorLayer.Parent then return end

        local meteor = Instance.new("Frame")
        meteor.Name = "InnerMeteor"
        meteor.AnchorPoint = Vector2.new(0.5, 0.5)
        meteor.BackgroundColor3 = glowColor
        meteor.BorderSizePixel = 0
        meteor.ZIndex = 502

        -- Ukuran meteor kecil (di dalam card)
        local headSize = math.random(4, 6)
        meteor.Size = UDim2.fromOffset(headSize, headSize)
        local yPos = math.random(15, 85) / 100
        meteor.Position = UDim2.fromScale(-0.1, yPos)
        meteor.Parent = meteorLayer

        local mc = Instance.new("UICorner")
        mc.CornerRadius = UDim.new(1, 0)
        mc.Parent = meteor

        -- Head glow (halo kecil)
        local headGlow = Instance.new("Frame")
        headGlow.AnchorPoint = Vector2.new(0.5, 0.5)
        headGlow.Position = UDim2.fromScale(0.5, 0.5)
        headGlow.Size = UDim2.fromOffset(headSize * 2.5, headSize * 2.5)
        headGlow.BackgroundColor3 = glowColor
        headGlow.BackgroundTransparency = 0.6
        headGlow.BorderSizePixel = 0
        headGlow.ZIndex = 501
        headGlow.Parent = meteor
        local hgc = Instance.new("UICorner")
        hgc.CornerRadius = UDim.new(1, 0)
        hgc.Parent = headGlow

        -- TRAIL memanjang (ke kiri, karena meteor gerak ke kanan)
        local trail = Instance.new("Frame")
        trail.AnchorPoint = Vector2.new(1, 0.5)
        trail.Position = UDim2.fromScale(0.5, 0.5)
        trail.Size = UDim2.fromOffset(math.random(35, 60), 2)
        trail.BackgroundColor3 = color
        trail.BackgroundTransparency = 0.25
        trail.BorderSizePixel = 0
        trail.ZIndex = 501
        trail.Parent = meteor

        local trailGrad = Instance.new("UIGradient")
        trailGrad.Rotation = 0
        trailGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.4, 0.15),
            NumberSequenceKeypoint.new(1, 0),
        })
        trailGrad.Parent = trail

        -- Spark kecil di trail
        for i = 1, math.random(2, 4) do
            local spark = Instance.new("Frame")
            spark.AnchorPoint = Vector2.new(0.5, 0.5)
            spark.Position = UDim2.new(1, math.random(-30, -8), 0.5, math.random(-2, 2))
            spark.Size = UDim2.fromOffset(math.random(2, 3), math.random(2, 3))
            spark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            spark.BackgroundTransparency = 0.4
            spark.BorderSizePixel = 0
            spark.ZIndex = 501
            spark.Parent = meteor
            local sc = Instance.new("UICorner")
            sc.CornerRadius = UDim.new(1, 0)
            sc.Parent = spark
        end

        -- Animasi: geser dari kiri ke kanan (di dalam card)
        local duration = math.random(90, 140) / 100
        TweenService:Create(meteor, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Position = UDim2.fromScale(1.1, yPos),
        }):Play()

        -- Fade out di ujung kanan
        task.delay(duration * 0.85, function()
            if meteor.Parent then
                TweenService:Create(meteor, TweenInfo.new(duration * 0.15), {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(trail, TweenInfo.new(duration * 0.15), {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(headGlow, TweenInfo.new(duration * 0.15), {
                    BackgroundTransparency = 1,
                }):Play()
            end
        end)

        task.delay(duration + 0.1, function()
            if meteor then meteor:Destroy() end
        end)
    end

    -- Spawn meteor berkala (di dalam card)
    task.spawn(function()
        task.wait(0.2)
        spawnInnerMeteor()
        while notif.Parent do
            task.wait(math.random(8, 16) / 10)
            if not notif.Parent then break end
            spawnInnerMeteor()
        end
    end)

    -- ═══ ANIMASI MASUK: SLIDE DARI KANAN (halus) ═══
    notif.Position = UDim2.new(0.5, notifW + 10, 0, 0)
    TweenService:Create(notif, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    -- Icon pulse
    task.spawn(function()
        while notif.Parent do
            task.wait(1.4)
            if not notif.Parent then break end
            TweenService:Create(iconGlow, TweenInfo.new(0.5), {BackgroundTransparency = 0.85}):Play()
            task.wait(0.5)
            TweenService:Create(iconGlow, TweenInfo.new(0.5), {BackgroundTransparency = 0.65}):Play()
        end
    end)

    -- ═══ ANIMASI HILANG: FADE + SLIDE KECIL KE KANAN (no flying out) ═══
    task.delay(3.5, function()
        if not notif.Parent then return end

        TweenService:Create(notif, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Position = UDim2.fromOffset(30, 0),          -- geser dikit aja
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(notifW * 0.9, notifH),  -- mengecil dikit
        }):Play()

        TweenService:Create(stroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
        TweenService:Create(label, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        TweenService:Create(iconLbl, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        TweenService:Create(iconBg, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(iconGlow, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(gloss, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()

        task.wait(0.4)
        if notif then notif:Destroy() end
    end)
end

notify = function() end
_G.VRILZ_Notify = notify 
-- ====== CARD (RIPPLE SAJA) ======
local function makeCard(parent, title, layoutOrder)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = C.Surface
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.LayoutOrder = layoutOrder or 1
    card.ZIndex = 1
    card.Parent = parent
    registerTheme(card, "Surface", "BackgroundColor3")
    card.BackgroundTransparency = 0.55

    -- Layered card depth: soft shadow + glossy surface.
    local cardShadow = Instance.new("Frame")
    cardShadow.Name = "CardShadow"
    cardShadow.Size = UDim2.new(1, 8, 1, 10)
    cardShadow.Position = UDim2.fromOffset(0, 5)
    cardShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    cardShadow.BackgroundTransparency = 0.48
    cardShadow.BorderSizePixel = 0
    cardShadow.ZIndex = 0
    cardShadow.Parent = card
    local cardShadowCorner = Instance.new("UICorner")
    cardShadowCorner.CornerRadius = UDim.new(0, 14)
    cardShadowCorner.Parent = cardShadow

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 13)
    corner.Parent = card

    local cardGradient = Instance.new("UIGradient")
    cardGradient.Rotation = 90
    cardGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 25, 29)),
        ColorSequenceKeypoint.new(0.55, C.Surface),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 14)),
    })

    local gloss = Instance.new("Frame")
    gloss.Name = "Gloss"
    gloss.Size = UDim2.new(1, -18, 0, 1)
    gloss.Position = UDim2.fromOffset(9, 1)
    gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    gloss.BackgroundTransparency = 0.86
    gloss.BorderSizePixel = 0
    gloss.ZIndex = 2
    gloss.Parent = card
    local glossCorner = Instance.new("UICorner")
    glossCorner.CornerRadius = UDim.new(1, 0)
    glossCorner.Parent = gloss

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.Accent
    stroke.Thickness = 1.6
    stroke.Transparency = 0.22
    stroke.Parent = card
    registerTheme(stroke, "Accent", "Color")
  
    -- Header
    local headerFrame = Instance.new("Frame")
    headerFrame.Size = UDim2.new(1, 0, 0, CFG.CARD_HEADER)
    headerFrame.BackgroundColor3 = C.Surface2
    headerFrame.BorderSizePixel = 0
    headerFrame.ZIndex = 2
    headerFrame.Parent = card
    registerTheme(headerFrame, "Surface2", "BackgroundColor3")
    headerFrame.BackgroundTransparency = 0.45

    local headerGradient = Instance.new("UIGradient")
    headerGradient.Rotation = 0
    headerGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 34, 39)),
        ColorSequenceKeypoint.new(0.55, C.Surface2),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 22)),
    })

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 13)
    headerCorner.Parent = headerFrame

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(8, 8)
    dot.Position = UDim2.new(0, 12, 0.5, -4)
    dot.BackgroundColor3 = C.Accent
    dot.BorderSizePixel = 0
    dot.ZIndex = 3
    dot.Parent = headerFrame

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot
    registerTheme(dot, "Accent", "BackgroundColor3")

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -30, 1, 0)
    titleLabel.Position = UDim2.fromOffset(26, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = C.Text
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = CFG.FONT_TITLE
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 3
    titleLabel.Parent = headerFrame
    registerTheme(titleLabel, "Text", "TextColor3")

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 0, 0)
    content.Position = UDim2.new(0, 0, 0, CFG.CARD_HEADER)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.BackgroundTransparency = 1
    content.ZIndex = 2
    content.Parent = card

    local contentPad = Instance.new("UIPadding")
    contentPad.PaddingTop = UDim.new(0, CFG.CARD_PAD_TOP)
    contentPad.PaddingBottom = UDim.new(0, CFG.CARD_PAD_BOT)
    contentPad.PaddingLeft = UDim.new(0, CFG.CARD_PAD_SIDE)
    contentPad.PaddingRight = UDim.new(0, CFG.CARD_PAD_SIDE)
    contentPad.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, CFG.CARD_GAP)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = content

    return card, content
end

-- ====== TOGGLE ======
local function makeToggle(parent, text, default, callback, sharedKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, CFG.TOGGLE_H)
    frame.BackgroundTransparency = 1
    frame.ZIndex = 3
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -(CFG.TOGGLE_W + 12), 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = C.Text
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = CFG.FONT_LABEL
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 4
    label.Parent = frame
    registerTheme(label, "Text", "TextColor3")

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(CFG.TOGGLE_W + 6, IS_MOBILE and 28 or 26)
    btn.Position = UDim2.new(1, -CFG.TOGGLE_W, 0.5, -(IS_MOBILE and 13 or 12))
    btn.BackgroundColor3 = default and C.Accent or C.Surface3
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.ZIndex = 4
    btn.Parent = frame
    registerTheme(btn, default and "Accent" or "Surface3", "BackgroundColor3")

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    local btnStroke = Instance.new("UIStroke")
    btnStroke.Color = default and C.Accent or Color3.fromRGB(80, 82, 90)
    btnStroke.Thickness = 1
    btnStroke.Transparency = 0.15
    btnStroke.Parent = btn
    if default then registerTheme(btnStroke, "Accent", "Color") end

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(CFG.TOGGLE_KNOB, CFG.TOGGLE_KNOB)
    knob.Position = default and UDim2.new(1, -(CFG.TOGGLE_KNOB + 3), 0.5, -CFG.TOGGLE_KNOB/2) or UDim2.new(0, 3, 0.5, -CFG.TOGGLE_KNOB/2)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 5
    knob.Parent = btn

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    -- ⭐ STATE: kalau sharedKey dikasih, baca dari Shared. Kalau ngga, pakai local
    local state = default
    if sharedKey and Shared and Shared[sharedKey] ~= nil then
        state = Shared[sharedKey]
    end

    -- ⭐ FUNGSI VISUAL: dipisah biar bisa dipanggil dari refresh
    local function updateVisual(v, animate)
        state = v
        local bgTarget = v and C.Accent or C.Surface3
        local knobTarget = v 
            and UDim2.new(1, -(CFG.TOGGLE_KNOB + 3), 0.5, -CFG.TOGGLE_KNOB/2)
            or UDim2.new(0, 3, 0.5, -CFG.TOGGLE_KNOB/2)
        
        if animate then
            TweenService:Create(btn, TweenInfo.new(0.2), { BackgroundColor3 = bgTarget }):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), { Position = knobTarget }):Play()
        else
            btn.BackgroundColor3 = bgTarget
            knob.Position = knobTarget
        end
    end

    -- Apply state awal
    updateVisual(state, false)

    btn.MouseButton1Click:Connect(function()
        local newState = not state
        updateVisual(newState, true)
        if sharedKey and Shared then
            Shared[sharedKey] = newState
        end
        if callback then callback(newState) end
    end)

        -- ⭐ REGISTER KE REFRESH SYSTEM
    if sharedKey and _G.VRILZ_RegisterWidget then
        _G.VRILZ_RegisterWidget(function()
            if not btn.Parent then return end
            local fresh = Shared and Shared[sharedKey]
            if fresh ~= nil and fresh ~= state then
                updateVisual(fresh, false)
            end
        end)
    end

    -- ⭐ REGISTER buat lock system (Solo Mode ↔ Auto Summit)
    if sharedKey then
        _G.VRILZ_ToggleRegistry[sharedKey] = {
            frame = frame, btn = btn, knob = knob,
            label = label, stroke = btnStroke, baseText = text,
        }
    end
end
    
-- ============================================================
-- 🔒 TOGGLE LOCK REGISTRY
-- ============================================================
_G.VRILZ_ToggleRegistry = _G.VRILZ_ToggleRegistry or {}

local function _applyToggleLock(entry, locked, reason)
    if not entry or not entry.frame or not entry.frame.Parent then return end

    -- dibuat sekali saja (fungsi ini dipanggil tiap 0.3 detik)
    if not entry.overlay then
        if not locked then return end

        local function make(class, props, parent)
            local o = Instance.new(class)
            for k, v in pairs(props) do o[k] = v end
            o.Parent = parent
            return o
        end
        local function round(p, r)
            make("UICorner", { CornerRadius = r or UDim.new(1, 0) }, p)
        end
        local function grad(p, a, b, rot)
            make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90 }, p)
        end
        local WHITE = Color3.new(1, 1, 1)

        -- penutup solid: teks + toggle tidak kelihatan, klik juga diblok
        local cover = make("TextButton", {
            Name = "LockCover",
            Position = UDim2.fromOffset(-3, 0),
            Size = UDim2.new(1, 12, 1, 0),   -- toggle nongol 6px ke kanan
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 20,
        }, entry.frame)
        round(cover, UDim.new(0, 9))
        grad(cover, Color3.fromRGB(46, 36, 40), Color3.fromRGB(16, 12, 16))
        entry.coverStroke = make("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1.5,
            Transparency = 0.25,
        }, cover)

        -- ===== GEMBOK 3D =====
        local lock = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 20, 0.5, 0),
            Size = UDim2.fromOffset(22, 28),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, cover)

        -- gagang besi
        local shackle = make("Frame", {
            Position = UDim2.fromOffset(6, 4),
            Size = UDim2.fromOffset(10, 15),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, lock)
        round(shackle)
        local metal = make("UIStroke", { Thickness = 3, Color = WHITE }, shackle)
        grad(metal, Color3.fromRGB(245, 248, 255), Color3.fromRGB(110, 115, 130), 25)

        -- sisi bawah (efek tebal)
        local depth = make("Frame", {
            Position = UDim2.fromOffset(1, 14),
            Size = UDim2.fromOffset(20, 14),
            BackgroundColor3 = Color3.fromRGB(125, 72, 10),
            BorderSizePixel = 0,
            ZIndex = 22,
        }, lock)
        round(depth, UDim.new(0, 5))

        -- badan emas
        local body = make("Frame", {
            Position = UDim2.fromOffset(1, 11),
            Size = UDim2.fromOffset(20, 15),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 23,
        }, lock)
        round(body, UDim.new(0, 5))
        grad(body, Color3.fromRGB(255, 232, 140), Color3.fromRGB(214, 138, 22), 100)

        -- kilap
        local shine = make("Frame", {
            Position = UDim2.fromOffset(3, 2),
            Size = UDim2.fromOffset(14, 2),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            ZIndex = 24,
        }, body)
        round(shine)

        -- lubang kunci
        local hole = make("Frame", {
            Position = UDim2.fromOffset(8, 5),
            Size = UDim2.fromOffset(4, 4),
            BackgroundColor3 = Color3.fromRGB(65, 35, 5),
            BorderSizePixel = 0,
            ZIndex = 24,
        }, body)
        round(hole)
        make("Frame", {
            Position = UDim2.fromOffset(9, 8),
            Size = UDim2.fromOffset(2, 4),
            BackgroundColor3 = Color3.fromRGB(65, 35, 5),
            BorderSizePixel = 0,
            ZIndex = 24,
        }, body)

        -- ===== TEKS =====
        local function text(y, h, size, color, font)
            return make("TextLabel", {
                Position = UDim2.new(0, 38, 0.5, y),
                Size = UDim2.new(1, -42, 0, h),
                BackgroundTransparency = 1,
                TextColor3 = color,
                Font = font,
                TextSize = size,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 21,
            }, cover)
        end
        text(-13, 14, 12, Color3.fromRGB(255, 210, 110), Enum.Font.GothamBlack).Text = "LOCKED"
        entry.reasonLabel = text(1, 12, 9, Color3.fromRGB(190, 175, 180), Enum.Font.GothamSemibold)

        -- diklik: gembok goyang + notif
        local busy = false
        cover.MouseButton1Click:Connect(function()
            if busy then return end
            busy = true
            notify("🔒 " .. (entry.reason or "Locked"), "warning")
            for _, angle in ipairs({ 16, -14, 10, -6, 0 }) do
                TweenService:Create(lock, TweenInfo.new(0.06), { Rotation = angle }):Play()
                task.wait(0.06)
            end
            task.wait(1)
            busy = false
        end)

        entry.overlay = cover
    end

    entry.reason = reason
    entry.reasonLabel.Text = reason or ""
    entry.coverStroke.Color = C.Accent   -- ikut tema
    entry.overlay.Visible = locked
    entry.btn.Interactable = not locked
end

_G.VRILZ_LockToggleByKey = function(key, locked, reason)
    local entry = _G.VRILZ_ToggleRegistry[key]
    if entry then _applyToggleLock(entry, locked, reason) end
end

-- ====== DROPDOWN GLOBAL ======
_G.VRILZ_DropdownLayer = nil
_G.VRILZ_DropdownCloseOverlay = nil
_G.VRILZ_DropdownActive = nil

local function setupDropdownLayer(parent)
    _G.VRILZ_DropdownLayer = Instance.new("Frame")
    _G.VRILZ_DropdownLayer.Name = "DropdownLayer"
    _G.VRILZ_DropdownLayer.Size = UDim2.fromScale(1, 1)
    _G.VRILZ_DropdownLayer.BackgroundTransparency = 1
    _G.VRILZ_DropdownLayer.ZIndex = 2000
    _G.VRILZ_DropdownLayer.Parent = parent

    _G.VRILZ_DropdownCloseOverlay = Instance.new("TextButton")
    _G.VRILZ_DropdownCloseOverlay.Size = UDim2.fromScale(1, 1)
    _G.VRILZ_DropdownCloseOverlay.BackgroundTransparency = 1
    _G.VRILZ_DropdownCloseOverlay.Text = ""
    _G.VRILZ_DropdownCloseOverlay.ZIndex = 1999
    _G.VRILZ_DropdownCloseOverlay.Visible = false
    _G.VRILZ_DropdownCloseOverlay.Parent = _G.VRILZ_DropdownLayer

    _G.VRILZ_DropdownCloseOverlay.MouseButton1Click:Connect(function()
        if _G.VRILZ_DropdownActive and _G.VRILZ_DropdownActive.close then
            _G.VRILZ_DropdownActive.close()
        end
        _G.VRILZ_DropdownActive = nil
        _G.VRILZ_DropdownCloseOverlay.Visible = false
    end)
end

-- ============================================================
-- ⭐ STARFIELD HELPER — Bintang kelap-kelip untuk background opsi
-- ============================================================
local function attachStarfield(parentFrame, starCount, color)
    starCount = starCount or 5
    color = color or Color3.fromRGB(255, 255, 255)

    local starLayer = Instance.new("Frame")
    starLayer.Name = "StarfieldLayer"
    starLayer.Size = UDim2.fromScale(1, 1)
    starLayer.BackgroundTransparency = 1
    starLayer.ClipsDescendants = true
    starLayer.ZIndex = parentFrame.ZIndex - 1
    starLayer.Parent = parentFrame

    for i = 1, starCount do
        local star = Instance.new("Frame")
        local sz = math.random(1, 2)
        star.Name = "Star_" .. i
        star.Size = UDim2.fromOffset(sz, sz)
        star.Position = UDim2.fromScale(math.random(5, 95) / 100, math.random(5, 95) / 100)
        star.BackgroundColor3 = color
        star.BackgroundTransparency = math.random(40, 80) / 100
        star.BorderSizePixel = 0
        star.ZIndex = parentFrame.ZIndex - 1
        star.Parent = starLayer

        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(1, 0)
        sc.Parent = star

        -- Animasi kelap-kelip (twinkle)
        task.spawn(function()
            local baseTrans = star.BackgroundTransparency
            task.wait(math.random(0, 200) / 100)
            while star.Parent and starLayer.Parent do
                TweenService:Create(star, TweenInfo.new(math.random(30, 80) / 100, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = math.max(0, baseTrans - 0.6)
                }):Play()
                task.wait(math.random(40, 100) / 100)
                if not star.Parent then break end
                TweenService:Create(star, TweenInfo.new(math.random(50, 120) / 100, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = baseTrans
                }):Play()
                task.wait(math.random(60, 180) / 100)
            end
        end)
    end

    return starLayer
end

local function makeDropdownGlobal(anchorFrame, items, default, onSelect, icons)
    local isOpen = false
    local selectedValue = default or items[1] or "Choose..."

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, CFG.DROPDOWN_H)
    container.BackgroundColor3 = C.Surface3
    container.BorderSizePixel = 0
    container.ZIndex = 3
    container.Parent = anchorFrame
    registerTheme(container, "Surface3", "BackgroundColor3")
    container.BackgroundTransparency = 0.55

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 9)
    corner.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.Accent
    stroke.Thickness = 1
    stroke.Transparency = 0.6
    stroke.Parent = container
    registerTheme(stroke, "Accent", "Color")

    local selectedLbl = Instance.new("TextLabel")
    selectedLbl.Size = UDim2.new(1, -44, 1, 0)
    selectedLbl.Position = UDim2.fromOffset(12, 0)
    selectedLbl.BackgroundTransparency = 1
    selectedLbl.Text = selectedValue
    selectedLbl.TextColor3 = C.Text
    selectedLbl.Font = Enum.Font.GothamSemibold
    selectedLbl.TextSize = CFG.FONT_LABEL
    selectedLbl.TextXAlignment = Enum.TextXAlignment.Left
    selectedLbl.ZIndex = 4
    selectedLbl.Parent = container
    registerTheme(selectedLbl, "Text", "TextColor3")

    -- ikon di samping pilihan aktif (cuma kalau dropdown dikasih ikon)
    local selectedIcon
    if icons and icons[selectedValue] then
        selectedIcon = Instance.new("ImageLabel")
        selectedIcon.Size = UDim2.fromOffset(18, 18)
        selectedIcon.Position = UDim2.new(0, 12, 0.5, -9)
        selectedIcon.BackgroundTransparency = 1
        selectedIcon.Image = icons[selectedValue]
        selectedIcon.ImageColor3 = C.Accent2
        selectedIcon.ZIndex = 4
        selectedIcon.Parent = container
        registerTheme(selectedIcon, "Accent2", "ImageColor3")
        selectedLbl.Position = UDim2.fromOffset(38, 0)
        selectedLbl.Size = UDim2.new(1, -70, 1, 0)
    end

    -- Real chevron: draw the two strokes instead of using a glyph.
    -- This guarantees the icon can never render as a square/tofu character.
    local arrow = Instance.new("Frame")
    arrow.Name = "DropdownChevron"
    arrow.Size = UDim2.fromOffset(IS_MOBILE and 20 or 22, IS_MOBILE and 16 or 18)
    arrow.Position = UDim2.new(1, -(IS_MOBILE and 27 or 29), 0.5, -(IS_MOBILE and 8 or 9))
    arrow.BackgroundTransparency = 1
    arrow.BorderSizePixel = 0
    arrow.ZIndex = 4
    arrow.Parent = container

    local chevronL = Instance.new("Frame")
    chevronL.Name = "Left"
    chevronL.Size = UDim2.fromOffset(IS_MOBILE and 8 or 9, 2)
    chevronL.Position = UDim2.new(0.5, -(IS_MOBILE and 7 or 8), 0.5, -1)
    chevronL.BackgroundColor3 = C.Accent2
    chevronL.BorderSizePixel = 0
    chevronL.Rotation = 45
    chevronL.ZIndex = 5
    chevronL.Parent = arrow
    registerTheme(chevronL, "Accent2", "BackgroundColor3")

    local chevronR = Instance.new("Frame")
    chevronR.Name = "Right"
    chevronR.Size = UDim2.fromOffset(IS_MOBILE and 8 or 9, 2)
    chevronR.Position = UDim2.new(0.5, 1, 0.5, -1)
    chevronR.BackgroundColor3 = C.Accent2
    chevronR.BorderSizePixel = 0
    chevronR.Rotation = -45
    chevronR.ZIndex = 5
    chevronR.Parent = arrow
    registerTheme(chevronR, "Accent2", "BackgroundColor3")

    local listFrame = Instance.new("ScrollingFrame")
    local popupWidth = CFG.DROPDOWN_POPUP_W
    listFrame.Size = UDim2.fromOffset(popupWidth, 0)
    listFrame.BackgroundColor3 = C.Surface2
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 4
    listFrame.ScrollBarImageColor3 = C.Accent
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.Visible = false
    listFrame.ZIndex = 2001
    listFrame.Parent = _G.VRILZ_DropdownLayer
    registerTheme(listFrame, "Surface2", "BackgroundColor3")

    local listShadow = Instance.new("Frame")
    listShadow.Name = "DropdownShadow"
    listShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    listShadow.Position = UDim2.new(0.5, 0, 0.5, 6)
    listShadow.Size = UDim2.new(1, 10, 1, 10)
    listShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    listShadow.BackgroundTransparency = 0.35
    listShadow.BorderSizePixel = 0
    listShadow.ZIndex = 2000
    listShadow.Visible = false
    listShadow.Parent = listFrame
    local listShadowCorner = Instance.new("UICorner")
    listShadowCorner.CornerRadius = UDim.new(0, 12)
    listShadowCorner.Parent = listShadow

    local listGradient = Instance.new("UIGradient")
    listGradient.Rotation = 90
    listGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 31, 36)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 13, 16)),
    })
    listGradient.Parent = listFrame

    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 10)
    listCorner.Parent = listFrame

    local listStroke = Instance.new("UIStroke")
    listStroke.Color = C.Accent
    listStroke.Transparency = 0.2
    listStroke.Thickness = 2
    listStroke.Parent = listFrame
    registerTheme(listStroke, "Accent", "Color")

    local listTopGlow = Instance.new("Frame")
    listTopGlow.Size = UDim2.new(1, -18, 0, 2)
    listTopGlow.Position = UDim2.fromOffset(9, 1)
    listTopGlow.BackgroundColor3 = C.Accent2
    listTopGlow.BackgroundTransparency = 0.08
    listTopGlow.BorderSizePixel = 0
    listTopGlow.ZIndex = 2003
    listTopGlow.Parent = listFrame
    local listTopCorner = Instance.new("UICorner")
    listTopCorner.CornerRadius = UDim.new(1, 0)
    listTopCorner.Parent = listTopGlow
    registerTheme(listTopGlow, "Accent2", "BackgroundColor3")

    local popupHighlight = Instance.new("Frame")
    popupHighlight.Size = UDim2.new(1, -16, 0, 1)
    popupHighlight.Position = UDim2.fromOffset(8, 4)
    popupHighlight.BackgroundColor3 = Color3.new(1, 1, 1)
    popupHighlight.BackgroundTransparency = 0.88
    popupHighlight.BorderSizePixel = 0
    popupHighlight.ZIndex = 2003
    popupHighlight.Parent = listFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 2)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    local listPad = Instance.new("UIPadding")
    listPad.PaddingTop = UDim.new(0, 4)
    listPad.PaddingBottom = UDim.new(0, 4)
    listPad.PaddingLeft = UDim.new(0, 4)
    listPad.PaddingRight = UDim.new(0, 4)
    listPad.Parent = listFrame

    local itemHeight = CFG.DROPDOWN_ITEM
    local maxH = math.min(#items * (itemHeight + 2) + 10, IS_MOBILE and 126 or 148)

    local function closeList()
        isOpen = false
        chevronL.Rotation = 45
        chevronR.Rotation = -45
        local w = listFrame.Size.X.Offset
        TweenService:Create(listFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Size = UDim2.fromOffset(w, 0)}):Play()
        task.delay(0.2, function()
            if not isOpen then listFrame.Visible = false end
        end)
        if _G.VRILZ_DropdownCloseOverlay then
            _G.VRILZ_DropdownCloseOverlay.Visible = false
        end
        _G.VRILZ_DropdownActive = nil
    end

    local function openList()
        if _G.VRILZ_DropdownActive and _G.VRILZ_DropdownActive.close then
            _G.VRILZ_DropdownActive.close()
        end

        isOpen = true
        listFrame.Visible = true
        chevronL.Rotation = -45
        chevronR.Rotation = 45

        -- Compact popover: jangan selebar field/window.
        local width = math.min(CFG.DROPDOWN_POPUP_W, math.max(140, container.AbsoluteSize.X - 12))
        listFrame.Size = UDim2.fromOffset(width, 0)

        local containerAbsX = container.AbsolutePosition.X
        local containerAbsY = container.AbsolutePosition.Y
        local containerAbsW = container.AbsoluteSize.X
        local containerAbsH = container.AbsoluteSize.Y
        local viewport = workspace.CurrentCamera.ViewportSize
        local screenW = viewport.X
        local screenH = viewport.Y
        local spaceBelow = screenH - (containerAbsY + containerAbsH + 8)
        local realMaxH = math.min(maxH, math.max(spaceBelow, 90))

        -- Tetap tepat di bawah dropdown, rata kanan dengan tombol <>.
        local popupRight = math.min(screenW - 8, containerAbsX + containerAbsW)
        local popupLeft = math.max(8, popupRight - width)
        listFrame.Position = UDim2.fromOffset(popupLeft, containerAbsY + containerAbsH + 6)

        TweenService:Create(listFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(width, realMaxH)
        }):Play()

        if _G.VRILZ_DropdownCloseOverlay then
            _G.VRILZ_DropdownCloseOverlay.Visible = true
        end

        _G.VRILZ_DropdownActive = {
            close = closeList,
            listFrame = listFrame,
            container = container
        }
    end

    container.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if isOpen then closeList() else openList() end
        end
    end)

        for i, item in ipairs(items) do
        local opt = Instance.new("TextButton")
        opt.Size = UDim2.new(1, -8, 0, itemHeight)
        opt.Position = UDim2.fromOffset(4, 0)
        opt.BackgroundColor3 = C.Surface3
        opt.Text = ""
        opt.AutoButtonColor = false
        opt.ZIndex = 2002
        opt.LayoutOrder = i
        opt.ClipsDescendants = true
        opt.Parent = listFrame
        registerTheme(opt, "Surface3", "BackgroundColor3")

        local optCorner = Instance.new("UICorner")
        optCorner.CornerRadius = UDim.new(0, 8)
        optCorner.Parent = opt

        -- ⭐ BACKGROUND GRADIENT
        local optGradient = Instance.new("UIGradient")
        optGradient.Rotation = 90
        optGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Surface3),
            ColorSequenceKeypoint.new(0.5, C.Surface2),
            ColorSequenceKeypoint.new(1, C.Surface3),
        })
        optGradient.Parent = opt

        -- ⭐ BINTANG KELAP-KELIP DI BACKGROUND
        attachStarfield(opt, 5, C.Accent2)

        local optStroke = Instance.new("UIStroke")
        optStroke.Color = C.Accent
        optStroke.Thickness = 1
        optStroke.Transparency = 1
        optStroke.Parent = opt

        -- ⭐ LABEL NAMA dengan gradient shimmer
        local nameLbl = Instance.new("TextLabel")
        nameLbl.Name = "OptionName"
        nameLbl.Size = UDim2.new(1, -12, 1, 0)
        nameLbl.Position = UDim2.fromOffset(8, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = item
        nameLbl.TextColor3 = C.Text
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = CFG.FONT_LABEL
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
        nameLbl.ZIndex = 2003
        nameLbl.Parent = opt
        registerTheme(nameLbl, "Text", "TextColor3")

        if icons and icons[item] then
            local optIcon = Instance.new("ImageLabel")
            optIcon.Size = UDim2.fromOffset(16, 16)
            optIcon.Position = UDim2.new(0, 8, 0.5, -8)
            optIcon.BackgroundTransparency = 1
            optIcon.Image = icons[item]
            optIcon.ZIndex = 2003
            optIcon.Parent = opt
            if item == selectedValue then
                optIcon.ImageColor3 = Color3.new(1, 1, 1)
            else
                optIcon.ImageColor3 = C.Accent2
                registerTheme(optIcon, "Accent2", "ImageColor3")
            end
            nameLbl.Position = UDim2.fromOffset(32, 0)
            nameLbl.Size = UDim2.new(1, -36, 1, 0)
        end

        -- ⭐ EFEK GRADIENT DI NAMA
        local nameGradient = Instance.new("UIGradient")
        nameGradient.Rotation = 0
        nameGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Text),
            ColorSequenceKeypoint.new(0.5, C.Accent2),
            ColorSequenceKeypoint.new(1, C.Text),
        })
        nameGradient.Parent = nameLbl

        -- ⭐ SHIMMER (cahaya bergerak di nama)
        task.spawn(function()
            local offset = 0
            while nameLbl.Parent and opt.Parent do
                offset = offset + 0.04
                if offset > 1 then offset = 0 end
                nameGradient.Offset = Vector2.new(offset, 0)
                task.wait(0.05)
            end
        end)

        if item == selectedValue then
            opt.BackgroundColor3 = C.Accent
            nameLbl.TextColor3 = Color3.new(1, 1, 1)
            nameLbl.TextStrokeColor3 = C.Accent2
            nameLbl.TextStrokeTransparency = 0.3
            optStroke.Transparency = 0.15
            nameGradient.Enabled = false
        end

        opt.MouseEnter:Connect(function()
            if item ~= selectedValue then
                TweenService:Create(opt, TweenInfo.new(0.15), {BackgroundColor3 = C.Surface2}):Play()
                nameLbl.TextColor3 = C.Accent2
                nameLbl.TextStrokeColor3 = C.Accent
                nameLbl.TextStrokeTransparency = 0.4
            end
            TweenService:Create(optStroke, TweenInfo.new(0.15), {Transparency = item == selectedValue and 0.15 or 0.45}):Play()
        end)
        opt.MouseLeave:Connect(function()
            if item ~= selectedValue then
                TweenService:Create(opt, TweenInfo.new(0.15), {BackgroundColor3 = C.Surface3}):Play()
                nameLbl.TextColor3 = C.Text
                nameLbl.TextStrokeTransparency = 1
            end
            TweenService:Create(optStroke, TweenInfo.new(0.15), {Transparency = item == selectedValue and 0.15 or 1}):Play()
        end)

        opt.MouseButton1Click:Connect(function()
            selectedValue = item
            selectedLbl.Text = item
            if selectedIcon and icons[item] then selectedIcon.Image = icons[item] end
            closeList()
            if onSelect then onSelect(item) end
        end)
    end
    
    return container
end

-- ====== DROPDOWN MULTI-SELECT (NONE LOGIC) ======
local function makeDropdownMulti(anchorFrame, items, sharedTable, itemColors, onChanged)
    local isOpen = false

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, CFG.DROPDOWN_H)
    container.BackgroundColor3 = C.Surface3
    container.BorderSizePixel = 0
    container.ZIndex = 3
    container.Parent = anchorFrame
    registerTheme(container, "Surface3", "BackgroundColor3")

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = container

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.Accent
    stroke.Thickness = 1
    stroke.Transparency = 0.6
    stroke.Parent = container
    registerTheme(stroke, "Accent", "Color")

    local selectedLbl = Instance.new("TextLabel")
    selectedLbl.Size = UDim2.new(1, -44, 1, 0)
    selectedLbl.Position = UDim2.fromOffset(12, 0)
    selectedLbl.BackgroundTransparency = 1
    selectedLbl.Text = "..."
    selectedLbl.TextColor3 = C.Text
    selectedLbl.Font = Enum.Font.GothamSemibold
    selectedLbl.TextSize = CFG.FONT_LABEL
    selectedLbl.TextXAlignment = Enum.TextXAlignment.Left
    selectedLbl.ZIndex = 4
    selectedLbl.Parent = container
    registerTheme(selectedLbl, "Text", "TextColor3")

    -- Draw the rarity chevron from two small strokes so it never becomes a square/tofu glyph.
    local arrow = Instance.new("Frame")
    arrow.Name = "RarityChevron"
    arrow.Size = UDim2.fromOffset(IS_MOBILE and 20 or 22, IS_MOBILE and 16 or 18)
    arrow.Position = UDim2.new(1, -(IS_MOBILE and 27 or 29), 0.5, -(IS_MOBILE and 8 or 9))
    arrow.BackgroundTransparency = 1
    arrow.BorderSizePixel = 0
    arrow.ZIndex = 4
    arrow.Parent = container

    local arrowL = Instance.new("Frame")
    arrowL.Size = UDim2.fromOffset(IS_MOBILE and 8 or 9, 2)
    arrowL.Position = UDim2.new(0.5, -(IS_MOBILE and 7 or 8), 0.5, -1)
    arrowL.BackgroundColor3 = C.Accent
    arrowL.BorderSizePixel = 0
    arrowL.Rotation = 45
    arrowL.ZIndex = 5
    arrowL.Parent = arrow
    registerTheme(arrowL, "Accent", "BackgroundColor3")

    local arrowR = Instance.new("Frame")
    arrowR.Size = UDim2.fromOffset(IS_MOBILE and 8 or 9, 2)
    arrowR.Position = UDim2.new(0.5, 1, 0.5, -1)
    arrowR.BackgroundColor3 = C.Accent
    arrowR.BorderSizePixel = 0
    arrowR.Rotation = -45
    arrowR.ZIndex = 5
    arrowR.Parent = arrow
    registerTheme(arrowR, "Accent", "BackgroundColor3")

    local listFrame = Instance.new("ScrollingFrame")
    local popupWidth = CFG.DROPDOWN_POPUP_W
    listFrame.Size = UDim2.fromOffset(popupWidth, 0)
    listFrame.BackgroundColor3 = C.Surface2
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 4
    listFrame.ScrollBarImageColor3 = C.Accent
    listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.Visible = false
    listFrame.ZIndex = 2001
    listFrame.Parent = _G.VRILZ_DropdownLayer
    registerTheme(listFrame, "Surface2", "BackgroundColor3")

    local listGradient = Instance.new("UIGradient")
    listGradient.Rotation = 90
    listGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 31, 36)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 13, 16)),
    })
    listGradient.Parent = listFrame

    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 10)
    listCorner.Parent = listFrame

    local listStroke = Instance.new("UIStroke")
    listStroke.Color = C.Accent
    listStroke.Transparency = 0.2
    listStroke.Thickness = 2
    listStroke.Parent = listFrame
    registerTheme(listStroke, "Accent", "Color")

    local listShadow = Instance.new("Frame")
    listShadow.Name = "DropdownShadow"
    listShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    listShadow.Position = UDim2.new(0.5, 0, 0.5, 6)
    listShadow.Size = UDim2.new(1, 10, 1, 10)
    listShadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    listShadow.BackgroundTransparency = 0.35
    listShadow.BorderSizePixel = 0
    listShadow.ZIndex = 2000
    listShadow.Visible = false
    listShadow.Parent = listFrame
    local listShadowCorner = Instance.new("UICorner")
    listShadowCorner.CornerRadius = UDim.new(0, 12)
    listShadowCorner.Parent = listShadow

    local popupHighlight = Instance.new("Frame")
    popupHighlight.Size = UDim2.new(1, -16, 0, 1)
    popupHighlight.Position = UDim2.fromOffset(8, 4)
    popupHighlight.BackgroundColor3 = Color3.new(1, 1, 1)
    popupHighlight.BackgroundTransparency = 0.88
    popupHighlight.BorderSizePixel = 0
    popupHighlight.ZIndex = 2003
    popupHighlight.Parent = listFrame

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 2)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = listFrame

    local listPad = Instance.new("UIPadding")
    listPad.PaddingTop = UDim.new(0, 4)
    listPad.PaddingBottom = UDim.new(0, 4)
    listPad.PaddingLeft = UDim.new(0, 4)
    listPad.PaddingRight = UDim.new(0, 4)
    listPad.Parent = listFrame

    local itemHeight = CFG.DROPDOWN_ITEM
    local maxH = math.min(#items * (itemHeight + 2) + 10, IS_MOBILE and 126 or 148)

    local optionButtons = {}

    local function updateLabel()
        local selected = {}
        for _, r in ipairs(items) do
            if sharedTable[r] then table.insert(selected, r) end
        end
        if #selected == 0 then
            selectedLbl.Text = "Select Rarity..."
        elseif #selected == 1 and selected[1] == "None" then
            selectedLbl.Text = "None"
        elseif #selected <= 2 then
            selectedLbl.Text = table.concat(selected, ", ")
        else
            selectedLbl.Text = #selected .. " rarity is selected"
        end
    end

    local function updateButtonVisual(item)
        local opt = optionButtons[item]
        if not opt then return end
        local on = sharedTable[item] == true
        opt.chk.Text = on and "✓" or "○"
        opt.bg.BackgroundColor3 = on and C.Surface2 or C.Surface3

        -- ⭐ JANGAN override TextColor3 — biarkan gradient shimmer yang urus
        -- Cuma update stroke buat highlight selected
        if on then
            opt.txt.TextStrokeColor3 = C.Accent
            opt.txt.TextStrokeTransparency = 0.4
        else
            opt.txt.TextStrokeTransparency = 1
        end
    end

    local function closeList()
        isOpen = false
        arrowL.Rotation = 45
        arrowR.Rotation = -45
        local w = listFrame.Size.X.Offset
        TweenService:Create(listFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Size = UDim2.fromOffset(w, 0)}):Play()
        task.delay(0.2, function()
            if not isOpen then listFrame.Visible = false end
        end)
        if _G.VRILZ_DropdownCloseOverlay then
            _G.VRILZ_DropdownCloseOverlay.Visible = false
        end
        _G.VRILZ_DropdownActive = nil
    end

    local function openList()
        if _G.VRILZ_DropdownActive and _G.VRILZ_DropdownActive.close then
            _G.VRILZ_DropdownActive.close()
        end

        isOpen = true
        listFrame.Visible = true
        arrowL.Rotation = -45
        arrowR.Rotation = 45

        -- Compact popover: jangan selebar field/window.
        local width = math.min(CFG.DROPDOWN_POPUP_W, math.max(140, container.AbsoluteSize.X - 12))
        listFrame.Size = UDim2.fromOffset(width, 0)

        local containerAbsX = container.AbsolutePosition.X
        local containerAbsY = container.AbsolutePosition.Y
        local containerAbsW = container.AbsoluteSize.X
        local containerAbsH = container.AbsoluteSize.Y
        local viewport = workspace.CurrentCamera.ViewportSize
        local screenW = viewport.X
        local screenH = viewport.Y
        local spaceBelow = screenH - (containerAbsY + containerAbsH + 8)
        local realMaxH = math.min(maxH, math.max(spaceBelow, 90))

        -- Tetap tepat di bawah dropdown, rata kanan dengan tombol <>.
        local popupRight = math.min(screenW - 8, containerAbsX + containerAbsW)
        local popupLeft = math.max(8, popupRight - width)
        listFrame.Position = UDim2.fromOffset(popupLeft, containerAbsY + containerAbsH + 6)

        TweenService:Create(listFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(width, realMaxH)
        }):Play()

        if _G.VRILZ_DropdownCloseOverlay then
            _G.VRILZ_DropdownCloseOverlay.Visible = true
        end

        _G.VRILZ_DropdownActive = {
            close = closeList,
            listFrame = listFrame,
            container = container
        }
    end

    container.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if isOpen then closeList() else openList() end
        end
    end)

        for i, item in ipairs(items) do
        local opt = Instance.new("TextButton")
        opt.Size = UDim2.new(1, -8, 0, itemHeight)
        opt.Position = UDim2.fromOffset(4, 0)
        opt.BackgroundColor3 = C.Surface3
        opt.Text = ""
        opt.AutoButtonColor = false
        opt.ZIndex = 2002
        opt.LayoutOrder = i
        opt.ClipsDescendants = true
        opt.Parent = listFrame
        registerTheme(opt, "Surface3", "BackgroundColor3")

        local optCorner = Instance.new("UICorner")
        optCorner.CornerRadius = UDim.new(0, 5)
        optCorner.Parent = opt

        -- ⭐ BACKGROUND GRADIENT
        local optGradient = Instance.new("UIGradient")
        optGradient.Rotation = 90
        optGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Surface3),
            ColorSequenceKeypoint.new(0.5, C.Surface2),
            ColorSequenceKeypoint.new(1, C.Surface3),
        })
        optGradient.Parent = opt

        -- ⭐ BINTANG KELAP-KELIP
        attachStarfield(opt, 5, C.Accent2)

        local chk = Instance.new("TextLabel")
        chk.Size = UDim2.fromOffset(24, itemHeight)
        chk.Position = UDim2.fromOffset(8, 0)
        chk.BackgroundTransparency = 1
        chk.Text = sharedTable[item] and "✓" or "○"
        chk.TextColor3 = C.Accent
        chk.Font = Enum.Font.GothamBold
        chk.TextSize = 14
        chk.ZIndex = 2003
        chk.Parent = opt

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -40, 1, 0)
        txt.Position = UDim2.fromOffset(36, 0)
        txt.BackgroundTransparency = 1
        txt.Text = item
        txt.TextColor3 = C.Text
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = CFG.FONT_LABEL
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.TextTruncate = Enum.TextTruncate.AtEnd
        txt.ZIndex = 2003
        txt.Parent = opt

        -- ⭐ EFEK GRADIENT DI NAMA
        local txtGradient = Instance.new("UIGradient")
        txtGradient.Rotation = 0
        txtGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Text),
            ColorSequenceKeypoint.new(0.5, C.Accent2),
            ColorSequenceKeypoint.new(1, C.Text),
        })
        txtGradient.Parent = txt

        -- ⭐ SHIMMER
        task.spawn(function()
            local offset = 0
            while txt.Parent and opt.Parent do
                offset = offset + 0.04
                if offset > 1 then offset = 0 end
                txtGradient.Offset = Vector2.new(offset, 0)
                task.wait(0.05)
            end
        end)

        if sharedTable[item] then
            opt.BackgroundColor3 = C.Surface2
            txt.TextColor3 = C.Accent2
            txt.TextStrokeColor3 = C.Accent
            txt.TextStrokeTransparency = 0.4
        end

        optionButtons[item] = {bg = opt, chk = chk, txt = txt}

        -- ⭐ HOVER EFFECT (glow + nama nyala) — TAMBAH INI
        opt.MouseEnter:Connect(function()
            if not sharedTable[item] then
                TweenService:Create(opt, TweenInfo.new(0.15), {BackgroundColor3 = C.Surface2}):Play()
                txt.TextStrokeColor3 = C.Accent
                txt.TextStrokeTransparency = 0.4
            end
        end)

        opt.MouseLeave:Connect(function()
            if not sharedTable[item] then
                TweenService:Create(opt, TweenInfo.new(0.15), {BackgroundColor3 = C.Surface3}):Play()
                txt.TextStrokeTransparency = 1
            end
        end)

        opt.MouseButton1Click:Connect(function()
            local isNone = (item == "None")

            if isNone then
                if sharedTable["None"] then
                    local anyOther = false
                    for _, r in ipairs(items) do
                        if r ~= "None" and sharedTable[r] then anyOther = true break end
                    end
                    if not anyOther then return end
                    sharedTable["None"] = false
                    updateButtonVisual("None")
                else
                    for _, r in ipairs(items) do
                        if r ~= "None" then sharedTable[r] = false end
                    end
                    sharedTable["None"] = true
                    for _, r in ipairs(items) do updateButtonVisual(r) end
                end
            else
                sharedTable[item] = not sharedTable[item]
                if sharedTable[item] then
                    if sharedTable["None"] then
                        sharedTable["None"] = false
                        updateButtonVisual("None")
                    end
                else
                    local anyOn = false
                    for _, r in ipairs(items) do
                        if r ~= "None" and sharedTable[r] then anyOn = true break end
                    end
                    if not anyOn then
                        sharedTable["None"] = true
                        updateButtonVisual("None")
                    end
                end
                updateButtonVisual(item)
            end

            updateLabel()
            if onChanged then onChanged(sharedTable) end
        end)
    end

    updateLabel()
    return container
end

-- ============================================================
-- 🌌 LIGHTS EFFECT LAYER v3 — REALISTIC METEOR SHOWER
-- ============================================================
local function buildLightsEffectLayer(mainFrame)
    local layer = Instance.new("Frame")
    layer.Name = "LightsEffectLayer"
    layer.Size = UDim2.fromScale(1, 1)
    layer.Position = UDim2.fromScale(0, 0)
    layer.BackgroundTransparency = 1
    layer.ClipsDescendants = true
    layer.ZIndex = 4
    layer.Active = false
    layer.Parent = mainFrame

    local layerCorner = Instance.new("UICorner")
    layerCorner.CornerRadius = UDim.new(0, 18)
    layerCorner.Parent = layer

    local active = true
    layer.Destroying:Connect(function()
        active = false
    end)

    -- ══════════════════════════════════════════
    -- STARFIELD — bintang kedap-kedip (twinkle)
    -- ══════════════════════════════════════════
    local starfield = Instance.new("Frame")
    starfield.Name = "Starfield"
    starfield.Size = UDim2.fromScale(1, 1)
    starfield.BackgroundTransparency = 1
    starfield.ClipsDescendants = true
    starfield.ZIndex = 5
    starfield.Parent = layer

    local starColors = {
        Color3.fromRGB(255, 255, 255),   -- putih
        Color3.fromRGB(180, 220, 255),   -- biru muda
        Color3.fromRGB(255, 220, 180),   -- kuning lembut
        Color3.fromRGB(200, 180, 255),   -- ungu
        Color3.fromRGB(255, 180, 220),   -- pink lembut
    }
    local starCount = IS_MOBILE and 45 or 70

    for i = 1, starCount do
        local star = Instance.new("Frame")
        local sz = math.random(1, 3)
        star.Name = "Star_" .. i
        star.Size = UDim2.fromOffset(sz, sz)
        star.Position = UDim2.fromScale(math.random(0, 1000) / 1000, math.random(0, 1000) / 1000)
        star.BackgroundColor3 = starColors[math.random(1, #starColors)]
        star.BackgroundTransparency = math.random(40, 85) / 100
        star.BorderSizePixel = 0
        star.ZIndex = 6
        star.Parent = starfield

        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(1, 0)
        sc.Parent = star

        -- Glow halo tipis di sekitar bintang
        local starGlow = Instance.new("Frame")
        starGlow.AnchorPoint = Vector2.new(0.5, 0.5)
        starGlow.Position = UDim2.fromScale(0.5, 0.5)
        starGlow.Size = UDim2.new(3, 0, 3, 0)
        starGlow.BackgroundColor3 = star.BackgroundColor3
        starGlow.BackgroundTransparency = 0.92
        starGlow.BorderSizePixel = 0
        starGlow.ZIndex = 5
        starGlow.Parent = star
        local sgc = Instance.new("UICorner")
        sgc.CornerRadius = UDim.new(1, 0)
        sgc.Parent = starGlow

        -- Twinkle animation
        local baseTrans = star.BackgroundTransparency
        local baseGlowTrans = starGlow.BackgroundTransparency
        local minTrans = math.max(0, baseTrans - 0.55)
        local minGlowTrans = math.max(0, baseGlowTrans - 0.10)

        task.spawn(function()
            task.wait(math.random(0, 400) / 100)  -- delay random awal
            while star.Parent and active do
                local upDur = math.random(50, 120) / 100
                local downDur = math.random(60, 140) / 100

                TweenService:Create(star, TweenInfo.new(upDur, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = minTrans
                }):Play()
                TweenService:Create(starGlow, TweenInfo.new(upDur, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = minGlowTrans
                }):Play()

                task.wait(upDur + math.random(0, 80) / 100)

                TweenService:Create(star, TweenInfo.new(downDur, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = baseTrans
                }):Play()
                TweenService:Create(starGlow, TweenInfo.new(downDur, Enum.EasingStyle.Sine), {
                    BackgroundTransparency = baseGlowTrans
                }):Play()

                task.wait(downDur + math.random(0, 200) / 100)
            end
        end)
    end

    -- ══════════════════════════════════════════
    -- SATELIT muter di orbit (2 satelit)
    -- ══════════════════════════════════════════
    local function createSatellite(radiusPct, speed, startAngle, color)
        local orbitCenter = Instance.new("Frame")
        orbitCenter.Name = "SatelliteOrbit"
        orbitCenter.AnchorPoint = Vector2.new(0.5, 0.5)
        orbitCenter.Position = UDim2.fromScale(0.5, 0.5)
        orbitCenter.Size = UDim2.fromScale(1, 1)
        orbitCenter.BackgroundTransparency = 1
        orbitCenter.ZIndex = 6
        orbitCenter.Parent = layer

        -- Satelit body
        local sat = Instance.new("Frame")
        sat.Name = "Satellite"
        sat.AnchorPoint = Vector2.new(0.5, 0.5)
        sat.Size = UDim2.fromOffset(IS_MOBILE and 6 or 8, IS_MOBILE and 6 or 8)
        sat.BackgroundColor3 = color
        sat.BorderSizePixel = 0
        sat.ZIndex = 7
        sat.Parent = orbitCenter

        local satCorner = Instance.new("UICorner")
        satCorner.CornerRadius = UDim.new(1, 0)
        satCorner.Parent = sat

        -- Glow
        local satGlow = Instance.new("Frame")
        satGlow.AnchorPoint = Vector2.new(0.5, 0.5)
        satGlow.Position = UDim2.fromScale(0.5, 0.5)
        satGlow.Size = UDim2.new(2.5, 0, 2.5, 0)
        satGlow.BackgroundColor3 = color
        satGlow.BackgroundTransparency = 0.75
        satGlow.BorderSizePixel = 0
        satGlow.ZIndex = 6
        satGlow.Parent = sat
        local sgc2 = Instance.new("UICorner")
        sgc2.CornerRadius = UDim.new(1, 0)
        sgc2.Parent = satGlow

        -- Panel satelit (2 strip tipis)
        local panelL = Instance.new("Frame")
        panelL.AnchorPoint = Vector2.new(1, 0.5)
        panelL.Position = UDim2.new(0.5, -3, 0.5, 0)
        panelL.Size = UDim2.fromOffset(6, 2)
        panelL.BackgroundColor3 = Color3.fromRGB(200, 220, 255)
        panelL.BackgroundTransparency = 0.3
        panelL.BorderSizePixel = 0
        panelL.ZIndex = 7
        panelL.Parent = sat

        local panelR = Instance.new("Frame")
        panelR.AnchorPoint = Vector2.new(0, 0.5)
        panelR.Position = UDim2.new(0.5, 3, 0.5, 0)
        panelR.Size = UDim2.fromOffset(6, 2)
        panelR.BackgroundColor3 = Color3.fromRGB(200, 220, 255)
        panelR.BackgroundTransparency = 0.3
        panelR.BorderSizePixel = 0
        panelR.ZIndex = 7
        panelR.Parent = sat

        -- Animasi orbit
        task.spawn(function()
            local angle = startAngle or 0
            while sat.Parent and active do
                task.wait(0.03)
                angle = angle + speed
                if angle > math.pi * 2 then angle = angle - math.pi * 2 end

                -- Orbit ellipse
                local rx = radiusPct * 0.5
                local ry = radiusPct * 0.25
                local x = 0.5 + math.cos(angle) * rx
                local y = 0.5 + math.sin(angle) * ry
                sat.Position = UDim2.fromScale(x, y)

                -- Skala satelit
                local depth = math.sin(angle)
                local scale = 0.7 + (depth + 1) * 0.25
                local baseSize = IS_MOBILE and 6 or 8
                sat.Size = UDim2.fromOffset(baseSize * scale, baseSize * scale)
                sat.BackgroundTransparency = 0.3 - depth * 0.3
            end
        end)
    end

    -- 2 satelit muter
    createSatellite(0.85, 0.012, 0, Color3.fromRGB(180, 220, 255))
    createSatellite(0.70, -0.018, math.pi, Color3.fromRGB(255, 180, 200))

    -- ══════════════════════════════════════════
    -- METEOR JATUH (REALISTIS)
    -- ══════════════════════════════════════════
    local meteorColors = {
        Color3.fromRGB(255, 200, 120),  -- oranye api
        Color3.fromRGB(150, 220, 255),  -- biru ice
        Color3.fromRGB(255, 160, 200),  -- pink
        Color3.fromRGB(200, 180, 255),  -- ungu
    }

    local function spawnMeteor()
        if not active or not layer.Parent then return end

        local pickColor = meteorColors[math.random(1, #meteorColors)]
        
        -- Tentukan arah diagonal (Miring melintasi layar)
        local goRight = math.random() > 0.5
        local startX, endX
        
        if goRight then
            startX = math.random(-20, 10) / 100
            endX = startX + math.random(80, 120) / 100
        else
            startX = math.random(90, 120) / 100
            endX = startX - math.random(80, 120) / 100
        end

        local startY = -0.2
        local endY = 1.2

        -- Hitung sudut miring secara presisi buat ekornya
        local angleDeg = math.deg(math.atan2(endY - startY, endX - startX)) - 90

        -- ══════════════════════════════════════════
        -- 1. KEPALA METEOR (BOLA SEMPURNA)
        -- ══════════════════════════════════════════
        local meteor = Instance.new("Frame")
        meteor.Name = "MeteorHead"
        meteor.AnchorPoint = Vector2.new(0.5, 0.5)
        meteor.Size = UDim2.fromOffset(8, 8) -- Ukuran fix, dijamin bulat
        meteor.Position = UDim2.fromScale(startX, startY)
        meteor.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- Inti putih panas
        meteor.BorderSizePixel = 0
        meteor.ZIndex = 15
        meteor.Parent = layer

        local mc = Instance.new("UICorner")
        mc.CornerRadius = UDim.new(1, 0) -- 1,0 = Lingkaran sempurna
        mc.Parent = meteor

        -- Glow luar (halo cahaya)
        local headGlow = Instance.new("Frame")
        headGlow.AnchorPoint = Vector2.new(0.5, 0.5)
        headGlow.Position = UDim2.fromScale(0.5, 0.5)
        headGlow.Size = UDim2.fromOffset(24, 24)
        headGlow.BackgroundColor3 = pickColor
        headGlow.BackgroundTransparency = 0.3
        headGlow.BorderSizePixel = 0
        headGlow.ZIndex = 14
        headGlow.Parent = meteor
        local hgc = Instance.new("UICorner")
        hgc.CornerRadius = UDim.new(1, 0)
        hgc.Parent = headGlow

        -- ══════════════════════════════════════════
        -- 2. EKOR KOMET MULTI-LAYER (REALISTIS)
        -- ══════════════════════════════════════════
        local trailHolder = Instance.new("Frame")
        trailHolder.AnchorPoint = Vector2.new(0.5, 0.5)
        trailHolder.Position = UDim2.fromScale(0.5, 0.5)
        trailHolder.Size = UDim2.fromOffset(1, 1)
        trailHolder.BackgroundTransparency = 1
        trailHolder.Rotation = angleDeg -- Ekor miring sesuai arah
        trailHolder.ZIndex = 10
        trailHolder.Parent = meteor

        local trailLength = math.random(100, 150)

        -- Layer 1: Ekor Luar (Besar & Transparan / Efek Gas)
        local outerTrail = Instance.new("Frame")
        outerTrail.AnchorPoint = Vector2.new(0.5, 1)
        outerTrail.Position = UDim2.new(0.5, 0, 0.5, 0)
        outerTrail.Size = UDim2.fromOffset(12, trailLength)
        outerTrail.BackgroundColor3 = pickColor
        outerTrail.BorderSizePixel = 0
        outerTrail.ZIndex = 11
        outerTrail.Parent = trailHolder
        
        local outerGrad = Instance.new("UIGradient")
        outerGrad.Rotation = 90
        outerGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),      -- Ujung ekor hilang total
            NumberSequenceKeypoint.new(0.5, 0.85), -- Tengah samar
            NumberSequenceKeypoint.new(1, 0.4),    -- Deket kepala terang
        })
        outerGrad.Parent = outerTrail

        -- Layer 2: Ekor Tengah (Warna Meteor / Inti Ekor)
        local midTrail = Instance.new("Frame")
        midTrail.AnchorPoint = Vector2.new(0.5, 1)
        midTrail.Position = UDim2.new(0.5, 0, 0.5, 0)
        midTrail.Size = UDim2.fromOffset(6, trailLength * 0.9)
        midTrail.BackgroundColor3 = pickColor
        midTrail.BorderSizePixel = 0
        midTrail.ZIndex = 12
        midTrail.Parent = trailHolder
        
        local midGrad = Instance.new("UIGradient")
        midGrad.Rotation = 90
        midGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.4, 0.6),
            NumberSequenceKeypoint.new(1, 0.1),
        })
        midGrad.Parent = midTrail

        -- Layer 3: Ekor Dalam (Putih Panas / Laser Core)
        local coreTrail = Instance.new("Frame")
        coreTrail.AnchorPoint = Vector2.new(0.5, 1)
        coreTrail.Position = UDim2.new(0.5, 0, 0.5, 0)
        coreTrail.Size = UDim2.fromOffset(2, trailLength * 0.7)
        coreTrail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        coreTrail.BorderSizePixel = 0
        coreTrail.ZIndex = 13
        coreTrail.Parent = trailHolder
        
        local coreGrad = Instance.new("UIGradient")
        coreGrad.Rotation = 90
        coreGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.7, 0.3),
            NumberSequenceKeypoint.new(1, 0),
        })
        coreGrad.Parent = coreTrail

        -- Percikan Api (Sparks) yang berjatuhan
        for s = 1, math.random(4, 7) do
            local spark = Instance.new("Frame")
            spark.AnchorPoint = Vector2.new(0.5, 0.5)
            spark.Position = UDim2.new(0.5, math.random(-6, 6), 0.5, -math.random(10, trailLength - 10))
            spark.Size = UDim2.fromOffset(math.random(1, 3), math.random(1, 3))
            spark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            spark.BackgroundTransparency = math.random(10, 50) / 100
            spark.BorderSizePixel = 0
            spark.ZIndex = 12
            spark.Parent = trailHolder
            local spc = Instance.new("UICorner")
            spc.CornerRadius = UDim.new(1, 0)
            spc.Parent = spark
        end

        -- ══════════════════════════════════════════
        -- 3. ANIMASI JATUH
        -- ══════════════════════════════════════════
        local duration = math.random(150, 250) / 100 -- 1.5 - 2.5 detik
        
        -- Gerak mulus ke titik ujung
        TweenService:Create(meteor, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
            Position = UDim2.fromScale(endX, endY),
        }):Play()

        -- Fade Out pas mendekati ujung layar
        task.delay(duration * 0.8, function()
            if meteor.Parent then
                TweenService:Create(meteor, TweenInfo.new(duration * 0.2, Enum.EasingStyle.Quad), {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(headGlow, TweenInfo.new(duration * 0.2, Enum.EasingStyle.Quad), {
                    BackgroundTransparency = 1,
                }):Play()
                -- Fade out semua layer ekor secara barengan
                for _, child in ipairs(trailHolder:GetChildren()) do
                    if child:IsA("Frame") and child.Name ~= "Spark" then -- Spark udah transparan natural
                        local targetTrans = child.BackgroundTransparency + 0.3
                        TweenService:Create(child, TweenInfo.new(duration * 0.2), {
                            BackgroundTransparency = targetTrans
                        }):Play()
                    end
                end
            end
        end)

        -- Hapus objek
        task.delay(duration + 0.2, function()
            if meteor then meteor:Destroy() end
        end)
    end

    -- Loop spawn meteor
    task.spawn(function()
        task.wait(1.5)
        while active do
            spawnMeteor()
            if math.random() < 0.3 then
                task.wait(math.random(10, 30) / 100)
                spawnMeteor()
            end
            task.wait(math.random(150, 350) / 100)  -- 1.5-3.5 detik
        end
    end)
    return layer
end

-- ============================================================
-- ⚡ LIGHTNING EFFECT LAYER v4 — Rapi, gak numpuk, tetap bagus
-- ============================================================
local function buildLightningEffectLayer(mainFrame)
    local layer = Instance.new("Frame")
    layer.Name = "LightningEffectLayer"
    layer.Size = UDim2.fromScale(1, 1)
    layer.Position = UDim2.fromScale(0, 0)
    layer.BackgroundTransparency = 1
    layer.ClipsDescendants = true
    layer.ZIndex = 7
    layer.Active = false
    layer.Parent = mainFrame

    local layerCorner = Instance.new("UICorner")
    layerCorner.CornerRadius = UDim.new(0, 18)
    layerCorner.Parent = layer

    local lightningActive = true
    layer.Destroying:Connect(function()
        lightningActive = false
    end)

    -- ══════════════════════════════════════════
    -- LOCK: cegah petir numpuk. Cuma 1 sambaran pada satu waktu.
    -- ══════════════════════════════════════════
    local currentBoltHolder = nil

    -- ══════════════════════════════════════════
    -- HELPER: 1 segmen garis petir miring
    -- ══════════════════════════════════════════
    local function makeSegment(parent, p1, p2, thickness, color, transparency, zIndex)
        local dx = (p2.x - p1.x) * 1000
        local dy = (p2.y - p1.y) * 1000
        local length = math.sqrt(dx * dx + dy * dy)
        local angle = math.deg(math.atan2(dy, dx))
        local midX = (p1.x + p2.x) / 2
        local midY = (p1.y + p2.y) / 2

        local seg = Instance.new("Frame")
        seg.AnchorPoint = Vector2.new(0.5, 0.5)
        seg.Position = UDim2.fromScale(midX, midY)
        seg.Size = UDim2.fromOffset(length, thickness)
        seg.Rotation = angle
        seg.BackgroundColor3 = color
        seg.BackgroundTransparency = transparency
        seg.BorderSizePixel = 0
        seg.ZIndex = zIndex
        seg.Parent = parent

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = seg

        return seg
    end

    -- ══════════════════════════════════════════
    -- HELPER: generate zig-zag path
    -- ══════════════════════════════════════════
    local function generateBoltPath(startX, startY, endY, segments, jitter)
        local path = { {x = startX, y = startY} }
        for i = 1, segments do
            local t = i / segments
            local py = startY + (endY - startY) * t
            local px = startX + math.random(-jitter, jitter) / 100
            px = math.clamp(px, 0.03, 0.97)
            py = math.clamp(py, 0.03, 0.97)
            table.insert(path, {x = px, y = py})
        end
        return path
    end

    -- ══════════════════════════════════════════
    -- SPAWN 1 PETIR (dijamin cuma 1 aktif)
    -- ══════════════════════════════════════════
    local function spawnLightningBolt()
        if not lightningActive or not layer.Parent then return end

        -- ⭐ Kalau masih ada petir aktif → hapus dulu (anti numpuk)
        if currentBoltHolder and currentBoltHolder.Parent then
            currentBoltHolder:Destroy()
            currentBoltHolder = nil
        end

        -- ═══ Posisi petir ═══
        local startX = math.random(20, 80) / 100
        local startY = 0.03
        local endY = math.random(55, 85) / 100
        local endX = math.clamp(startX + math.random(-15, 15) / 100, 0.05, 0.95)

        local boltHolder = Instance.new("Frame")
        boltHolder.Name = "LightningBolt"
        boltHolder.Size = UDim2.fromScale(1, 1)
        boltHolder.BackgroundTransparency = 1
        boltHolder.ClipsDescendants = true
        boltHolder.ZIndex = 8
        boltHolder.Parent = layer
        currentBoltHolder = boltHolder

        local allFrames = {}
        local RED_CORE  = Color3.fromRGB(255, 30, 30)
        local RED_GLOW  = Color3.fromRGB(255, 80, 80)
        local WHITE_HOT = Color3.fromRGB(255, 230, 230)
        local DARK_RED  = Color3.fromRGB(180, 0, 0)

        -- Jalur utama
        local mainSegments = math.random(6, 8)
        local mainPath = generateBoltPath(startX, startY, endY, mainSegments, 5)

        for i = 1, #mainPath - 1 do
            local p1 = mainPath[i]
            local p2 = mainPath[i + 1]

            table.insert(allFrames, makeSegment(boltHolder, p1, p2, math.random(10, 13), RED_GLOW, 0.5, 8))
            table.insert(allFrames, makeSegment(boltHolder, p1, p2, math.random(5, 7), RED_CORE, 0.15, 9))
            table.insert(allFrames, makeSegment(boltHolder, p1, p2, 3, RED_CORE, 0, 10))
            table.insert(allFrames, makeSegment(boltHolder, p1, p2, 1.2, WHITE_HOT, 0, 11))

            -- Cabang (cuma 40% chance, biar gak terlalu banyak)
            if math.random() < 0.4 then
                local branchStart = p1
                local branchLenY = math.random(10, 20) / 100
                local branchLenX = math.random(-15, 15) / 100
                local branchEnd = {
                    x = math.clamp(branchStart.x + branchLenX, 0.03, 0.97),
                    y = math.clamp(branchStart.y + branchLenY, 0.03, 0.98)
                }

                local subSegs = math.random(2, 3)
                local branchPath = { branchStart }
                for s = 1, subSegs do
                    local st = s / subSegs
                    local sx = branchStart.x + (branchEnd.x - branchStart.x) * st + math.random(-4, 4) / 100
                    local sy = branchStart.y + (branchEnd.y - branchStart.y) * st + math.random(-2, 2) / 100
                    sx = math.clamp(sx, 0.03, 0.97)
                    sy = math.clamp(sy, 0.03, 0.98)
                    table.insert(branchPath, {x = sx, y = sy})
                end

                for bs = 1, #branchPath - 1 do
                    local bp1 = branchPath[bs]
                    local bp2 = branchPath[bs + 1]
                    table.insert(allFrames, makeSegment(boltHolder, bp1, bp2, math.random(4, 5), RED_GLOW, 0.65, 8))
                    table.insert(allFrames, makeSegment(boltHolder, bp1, bp2, 1.5, RED_CORE, 0.1, 9))
                end
            end
        end

        -- Impact glow di titik bawah
        local impactX = mainPath[#mainPath].x
        local impactY = mainPath[#mainPath].y

        local impact = Instance.new("Frame")
        impact.AnchorPoint = Vector2.new(0.5, 0.5)
        impact.Position = UDim2.fromScale(impactX, impactY)
        impact.Size = UDim2.fromOffset(28, 28)
        impact.BackgroundColor3 = RED_GLOW
        impact.BackgroundTransparency = 0.4
        impact.BorderSizePixel = 0
        impact.ZIndex = 9
        impact.Parent = boltHolder
        local ic = Instance.new("UICorner")
        ic.CornerRadius = UDim.new(1, 0)
        ic.Parent = impact
        table.insert(allFrames, impact)

        local impactCore = Instance.new("Frame")
        impactCore.AnchorPoint = Vector2.new(0.5, 0.5)
        impactCore.Position = UDim2.fromScale(impactX, impactY)
        impactCore.Size = UDim2.fromOffset(10, 10)
        impactCore.BackgroundColor3 = WHITE_HOT
        impactCore.BorderSizePixel = 0
        impactCore.ZIndex = 11
        impactCore.Parent = boltHolder
        local icc = Instance.new("UICorner")
        icc.CornerRadius = UDim.new(1, 0)
        icc.Parent = impactCore
        table.insert(allFrames, impactCore)

        -- ═══ Animasi flicker (4 tahap) ═══
        for _, f in ipairs(allFrames) do
            local origTrans = f.BackgroundTransparency
            f.BackgroundTransparency = 1
            task.delay(0.01, function()
                if f.Parent then
                    TweenService:Create(f, TweenInfo.new(0.04, Enum.EasingStyle.Linear), {
                        BackgroundTransparency = origTrans
                    }):Play()
                end
            end)
        end

        task.delay(0.08, function()
            if not boltHolder.Parent then return end
            for _, f in ipairs(allFrames) do
                if f.Parent then
                    f.BackgroundTransparency = math.min(0.85, f.BackgroundTransparency + 0.5)
                end
            end
        end)

        task.delay(0.16, function()
            if not boltHolder.Parent then return end
            for _, f in ipairs(allFrames) do
                if f.Parent then
                    f.BackgroundTransparency = math.max(0, f.BackgroundTransparency - 0.4)
                end
            end
        end)

        task.delay(0.28, function()
            for _, f in ipairs(allFrames) do
                if f.Parent then
                    TweenService:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
                        BackgroundTransparency = 1
                    }):Play()
                end
            end
        end)

        -- Cleanup (dan reset currentBoltHolder)
        task.delay(0.85, function()
            if boltHolder and boltHolder.Parent then
                boltHolder:Destroy()
            end
            if currentBoltHolder == boltHolder then
                currentBoltHolder = nil
            end
        end)
    end

    -- ══════════════════════════════════════════
    -- LOOP SPAWN — 1 sambaran, jeda 3-6 detik
    -- ══════════════════════════════════════════
    task.spawn(function()
        task.wait(2) -- delay awal
        while lightningActive do
            -- ⭐ Cuma spawn kalau gak ada petir aktif (anti numpuk)
            if not currentBoltHolder then
                spawnLightningBolt()
            end

            -- ⭐ Jeda 3-6 detik sebelum cek lagi
            task.wait(math.random(300, 600) / 100)
        end
    end)

    return layer
end

-- ====== FPS WINDOW ======
local function buildFPSWindow(parent)
    local fpsWin = Instance.new("Frame")
    fpsWin.Name = "FPSWindow"
    fpsWin.Size = UDim2.fromOffset(IS_MOBILE and 160 or 180, IS_MOBILE and 64 or 70)
    fpsWin.Position = UDim2.fromOffset(20, 90)
    fpsWin.BackgroundColor3 = C.Surface
    fpsWin.BackgroundTransparency = 0.1
    fpsWin.BorderSizePixel = 0
    fpsWin.Visible = false
    fpsWin.ZIndex = 60
    fpsWin.Parent = parent
    registerTheme(fpsWin, "Surface", "BackgroundColor3")

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = fpsWin

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.Accent
    stroke.Thickness = 1.5
    stroke.Transparency = 0.3
    stroke.Parent = fpsWin
    registerTheme(stroke, "Accent", "Color")

    local fpsLbl = Instance.new("TextLabel")
    fpsLbl.Size = UDim2.new(1, -20, 0, 24)
    fpsLbl.Position = UDim2.fromOffset(10, 8)
    fpsLbl.BackgroundTransparency = 1
    fpsLbl.Text = "FPS: --"
    fpsLbl.TextColor3 = C.Text
    fpsLbl.Font = Enum.Font.GothamBold
    fpsLbl.TextSize = IS_MOBILE and 12 or 14
    fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
    fpsLbl.ZIndex = 61
    fpsLbl.Parent = fpsWin
    registerTheme(fpsLbl, "Text", "TextColor3")

    local pingLbl = Instance.new("TextLabel")
    pingLbl.Size = UDim2.new(1, -20, 0, 20)
    pingLbl.Position = UDim2.fromOffset(10, IS_MOBILE and 30 or 34)
    pingLbl.BackgroundTransparency = 1
    pingLbl.Text = "PING: --"
    pingLbl.TextColor3 = C.Accent2
    pingLbl.Font = Enum.Font.GothamBold
    pingLbl.TextSize = IS_MOBILE and 11 or 12
    pingLbl.TextXAlignment = Enum.TextXAlignment.Left
    pingLbl.ZIndex = 61
    pingLbl.Parent = fpsWin
    registerTheme(pingLbl, "Accent2", "TextColor3")

    local frames, last = 0, os.clock()
    RunService.RenderStepped:Connect(function()
        frames = frames + 1
        local elapsed = os.clock() - last
        if elapsed >= 0.5 then
            local fps = math.floor(frames / elapsed)
            local ping = 0
            pcall(function()
                ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            fpsLbl.Text = "FPS: " .. fps
            pingLbl.Text = "PING: " .. ping .. "ms"
            frames = 0
            last = os.clock()
        end
    end)

    return fpsWin
end

-- ============================================================
-- 🏷 TAG SCRIPT PER GAME (untuk Live Chat) — PINDAH KE ATAS
-- ============================================================
local SCRIPT_TAGS = {
    [118517641508250] = "MT SOREYA",  -- Mount Soreya
    [76427490154192]  = "MT LONELY",  -- Mount Lonely
    [124216119978534] = "RAP",        -- Ride a Pet
    [120219252362013]     = "TFFA",       -- Throw Food
    [96058414266541]  = "MT SENADY",  -- Mount Senady
}

local function getScriptTag()
    return SCRIPT_TAGS[game.PlaceId]
end

-- ============================================================
-- LIVE CHAT CLIENT (global via Cloudflare Worker + D1)
-- ============================================================
_G.VRILZ_ChatClient = _G.VRILZ_ChatClient or {
    listeners = {},
    lastTs = 0,
    polling = false,
}
local ChatClient = _G.VRILZ_ChatClient

local function getChatHttpRequest()
    return (syn and syn.request)
        or (http and http.request)
        or (http_request)
        or (request)
end

local function chatHttpJSON(url, method, bodyTable)
    local HttpService = game:GetService("HttpService")
    local ok, res = pcall(function()
        local req = getChatHttpRequest()
        if req then
            local opts = {
                Url = url,
                Method = method,
                Headers = {["Content-Type"] = "application/json"},
            }
            if bodyTable then opts.Body = HttpService:JSONEncode(bodyTable) end
            return req(opts)
        end
        if method == "POST" then
            return {
                StatusCode = 200,
                Body = HttpService:PostAsync(url, HttpService:JSONEncode(bodyTable), Enum.HttpContentType.ApplicationJson)
            }
        else
            return {StatusCode = 200, Body = HttpService:GetAsync(url)}
        end
    end)
    if not ok or not res then return nil end
    local okDecode, data = pcall(function()
        return HttpService:JSONDecode(res.Body or res.body or "")
    end)
    if not okDecode then return nil end
    return data
end

function ChatClient.onMessage(cb)
    table.insert(ChatClient.listeners, cb)
end

function ChatClient.send(text)
    if type(text) ~= "string" then return false, "invalid" end
    text = text:gsub("[\n\r]", " "):sub(1, 200)
    if text == "" then return false, "empty" end

    local data = chatHttpJSON(
        KEY_SYSTEM_URL:gsub("/$", "") .. "/api/chat/send",
        "POST",
        {
            userId = LocalPlayer.UserId,
            username = LocalPlayer.Name,
            displayName = LocalPlayer.DisplayName,
            text = text,
            scriptTag = getScriptTag() or "",
        }
    )
    if data and data.success then return true end
    return false, (data and data.message) or "network error"
end

function ChatClient.pollOnce()
    local url = KEY_SYSTEM_URL:gsub("/$", "") .. "/api/chat/poll?since=" .. tostring(ChatClient.lastTs)
    local data = chatHttpJSON(url, "GET", nil)
    if not data or not data.success or type(data.messages) ~= "table" then return end

    for _, m in ipairs(data.messages) do
        local ts = tonumber(m.ts or 0)
        if ts > ChatClient.lastTs then ChatClient.lastTs = ts end
            local msg = {
            userId = tonumber(m.i or 0),
            username = tostring(m.u or "?"),
            displayName = tostring(m.d or m.u or "?"),
            text = tostring(m.t or ""),
            time = os.date("%H:%M", math.floor(ts / 1000)),
            ts = ts,
            scriptTag = tostring(m.g or ""),
        }
        table.insert(Shared.LiveChat_Messages, msg)
        while #Shared.LiveChat_Messages > Shared.LiveChat_MaxMessages do
            table.remove(Shared.LiveChat_Messages, 1)
        end
        for _, cb in ipairs(ChatClient.listeners) do
            task.spawn(cb, msg)
        end
    end
end

function ChatClient.start()
    if ChatClient.polling then return end
    ChatClient.polling = true
    task.spawn(function()
        while ChatClient.polling do
            pcall(ChatClient.pollOnce)
            task.wait(Shared.LiveChat_PollInterval or 1.5)
        end
    end)
end

-- ===== CHAT SUPABASE =====
do
    local SB_URL = "https://bhfmdennkfgtmyukpvsa.supabase.co"
    local SB_KEY = "sb_publishable_19SzebQ3lTUid2lmJZMX6g_0TkUCHks"

    -- ===== FILTER KATA TERLARANG =====
    local function squeeze(s) -- "anjiiing" -> "anjing"
        local out, last = {}, nil
        for c in s:gmatch(".") do
            if c ~= last then out[#out + 1] = c; last = c end
        end
        return table.concat(out)
    end

    local BAD = {}
    for w in ([[anjing anjg ajg bangsat bajingan kontol memek pepek ngentot entot ngewe
        jancok jancuk goblok goblog tolol kampret lonte perek jablay bokep colmek coli
        kimak puki pantek asu tai taik fuck fucking shit bitch dick pussy nigga nigger porn]]):gmatch("%a+") do
        BAD[squeeze(w)] = true
    end

    local function badWord(w)
        if w == "" then return false end
        w = squeeze(w)
        if BAD[w] then return true end
        for _, suf in ipairs({ "nya", "lu", "lo", "mu" }) do
            if w:sub(-#suf) == suf and BAD[w:sub(1, -#suf - 1)] then return true end
        end
        return false
    end

    local LEET = { ["4"] = "a", ["@"] = "a", ["3"] = "e", ["1"] = "i", ["0"] = "o", ["5"] = "s", ["$"] = "s" }
    local TLDS = { "com", "net", "org", "gg", "io", "xyz", "ly", "dev", "app", "site", "link", "my%.id" }

    local function isBlocked(text)
        local low = tostring(text):lower()

        -- link
        if low:find("https?%s*:") or low:find("www%.") or low:find("t%.me/") then return true end
        for _, tld in ipairs(TLDS) do
            if low:find("[%w%-]%." .. tld .. "%f[%W]") then return true end
        end

        -- loadstring / httpget
        local leet = low:gsub("[4@310$5]", LEET)
        local compact = leet:gsub("%A", "")
        if compact:find("loadstring") or compact:find("httpget") then return true end

        -- kata jorok (termasuk "a n j i n g")
        local single = ""
        for w in leet:gmatch("%a+") do
            if #w == 1 then
                single = single .. w
            else
                if badWord(single) or badWord(w) then return true end
                single = ""
            end
        end
        return badWord(single)
    end

    local function sbCall(fn, body)
        local Http = game:GetService("HttpService")
        local req = getChatHttpRequest()
        if not req then return nil end
        local ok, data = pcall(function()
            local res = req({
                Url = SB_URL .. "/rest/v1/rpc/" .. fn,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json", ["apikey"] = SB_KEY },
                Body = Http:JSONEncode(body),
            })
            return Http:JSONDecode(res.Body)
        end)
        return ok and data or nil
    end

    function ChatClient.send(text)
        if type(text) ~= "string" then return false, "invalid" end
        text = text:gsub("[\n\r]", " "):sub(1, 200)
        if text == "" then return false, "empty" end

        -- owner bebas filter
        if not _G.VRILZ_IsOwner(LocalPlayer.UserId)	 and isBlocked(text) then
            return false, "Message blocked (link / banned word)"
        end

        local secret = ""
        pcall(function() secret = (readfile("vrilz_owner.txt"):gsub("%s+", "")) end)

        local data = sbCall("chat_send", {
            p_user_id = LocalPlayer.UserId,
            p_username = LocalPlayer.Name,
            p_display = LocalPlayer.DisplayName,
            p_text = text,
            p_tag = getScriptTag() or "",
            p_secret = secret,
        })
        if data and data.success then
            ChatClient.lastPoll = 0
            return true
        end
        return false, (data and data.message) or "network error"
    end

    function ChatClient.pollOnce()
        local data = sbCall("chat_poll", { p_since = ChatClient.lastTs })
        if not data or not data.success or type(data.messages) ~= "table" then return end

        for _, m in ipairs(data.messages) do
            local ts = tonumber(m.ts or 0)
            if ts > ChatClient.lastTs then ChatClient.lastTs = ts end
            local uid = tonumber(m.i or 0)
            local body = tostring(m.t or "")
            if not _G.VRILZ_IsOwner(uid) and isBlocked(body) then
                body = "*** message blocked ***"
            end
            local msg = {
                userId = uid,
                username = tostring(m.u or "?"),
                displayName = tostring(m.d or m.u or "?"),
                text = body,
                time = os.date("%H:%M", math.floor(ts / 1000)),
                ts = ts,
                scriptTag = tostring(m.g or ""),
            }
            table.insert(Shared.LiveChat_Messages, msg)
            while #Shared.LiveChat_Messages > Shared.LiveChat_MaxMessages do
                table.remove(Shared.LiveChat_Messages, 1)
            end
            for _, cb in ipairs(ChatClient.listeners) do
                task.spawn(cb, msg)
            end
        end
    end

    function ChatClient.start()
        if ChatClient.polling then return end
        ChatClient.polling = true
        task.spawn(function()
            while ChatClient.polling do
                local visible = ChatClient.isVisible and ChatClient.isVisible()
                if visible and os.clock() - (ChatClient.lastPoll or 0) >= 10 then
                    ChatClient.lastPoll = os.clock()
                    pcall(ChatClient.pollOnce)
                end
                task.wait(1)
            end
        end)
    end
end

-- ============================================================
-- 🎮 GRAPHICS ENGINE — FPS BOOST + 4K HD MODE
-- ============================================================
local GFX = {
    FPSEnabled = false,
    HDEnabled = false,
    Original = {},
    Created = {},
    LoopThread = nil,
    TextureBackup = {},
    HiddenParts = {},
    Connections = {},
}

local function gfx_save(obj, prop)
    local ok, val = pcall(function() return obj[prop] end)
    if ok then table.insert(GFX.Original, {obj = obj, prop = prop, value = val}) end
end

local function gfx_restore()
    for _, item in ipairs(GFX.Original) do
        pcall(function() item.obj[item.prop] = item.value end)
    end
    GFX.Original = {}
end

local function gfx_add(inst)
    table.insert(GFX.Created, inst)
    return inst
end

local function gfx_cleanup()
    for _, inst in ipairs(GFX.Created) do
        pcall(function() if inst and inst.Parent then inst:Destroy() end end)
    end
    GFX.Created = {}
end

-- ===== FPS BOOST v5 — HIDE ALL VISUAL EFFECTS + HD REALISTIC (NO PATAH-PATAH) =====
-- ⭐ SEMUA VISUAL EFFECT DI-HIDE, LIGHTING NATURAL HD, 100% NO LAG
local function gfx_enableFPS()
    if GFX.FPSEnabled then return end
    GFX.FPSEnabled = true

    -- Reset tracking dulu (biar gak numpuk kalau enable berkali-kali)
    GFX.HiddenParts = {}
    GFX.Connections = {}

    -- ═══════════════════════════════════════════════════════════
    -- 1. SAVE LIGHTING STATE (buat restore nanti)
    -- ═══════════════════════════════════════════════════════════
    gfx_save(Lighting, "GlobalShadows")
    gfx_save(Lighting, "ShadowSoftness")
    gfx_save(Lighting, "Ambient")
    gfx_save(Lighting, "OutdoorAmbient")
    gfx_save(Lighting, "Brightness")
    gfx_save(Lighting, "ExposureCompensation")
    gfx_save(Lighting, "EnvironmentDiffuseScale")
    gfx_save(Lighting, "EnvironmentSpecularScale")
    gfx_save(Lighting, "ColorShift_Top")
    gfx_save(Lighting, "ColorShift_Bottom")
    gfx_save(Lighting, "ClockTime")
    gfx_save(Lighting, "GeographicLatitude")
    gfx_save(Lighting, "FogEnd")
    gfx_save(Lighting, "FogStart")

    -- ═══════════════════════════════════════════════════════════
    -- 2. APPLY HD REALISTIC LIGHTING (natural, gak overbright)
    -- ═══════════════════════════════════════════════════════════
    pcall(function()
        Lighting.GlobalShadows = false         -- shadows off = FPS naik drastis
        Lighting.ShadowSoftness = 0
        Lighting.Ambient = Color3.fromRGB(80, 82, 90)      -- natural gray
        Lighting.OutdoorAmbient = Color3.fromRGB(105, 110, 120) -- outdoor natural
        Lighting.Brightness = 1.4              -- natural (bukan 2.5)
        Lighting.ExposureCompensation = 0
        Lighting.EnvironmentDiffuseScale = 0.5
        Lighting.EnvironmentSpecularScale = 0.5
        Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
        Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
        Lighting.ClockTime = 14.5              -- siang natural
        Lighting.GeographicLatitude = 0
        Lighting.FogEnd = 100000
        Lighting.FogStart = 0
    end)

    -- Set graphics quality rendah (FPS boost utama)
    pcall(function()
        local userGameSettings = UserSettings and UserSettings():GetService("UserGameSettings")
        if userGameSettings then
            -- Save dulu
            GFX._origQuality = userGameSettings.SavedQualityLevel
            userGameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel3
        end
    end)
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
    end)

    -- ═══════════════════════════════════════════════════════════
    -- 3. HIDE SEMUA VISUAL EFFECT (PARTICLE, BEAM, TRAIL, DLL)
    -- ═══════════════════════════════════════════════════════════
    local function hideEffect(obj)
        if not obj or not obj.Parent then return end
        if GFX.HiddenParts[obj] then return end  -- ⭐ biar gak double save

        -- Simpan original state
        local backup = { obj = obj }
        pcall(function() backup.enabled = obj.Enabled end)
        pcall(function() backup.rate = obj.Rate end)
        pcall(function() backup.transparency = obj.Transparency end)
        pcall(function() backup.visible = obj.Visible end)
        pcall(function() backup.brightness = obj.Brightness end)
        pcall(function() backup.density = obj.Density end)
        pcall(function() backup.haze = obj.Haze end)
        GFX.HiddenParts[obj] = backup

        -- Hide semua property
        pcall(function() obj.Enabled = false end)
        pcall(function() obj.Transparency = 1 end)
        pcall(function() obj.Visible = false end)
        pcall(function() obj.Rate = 0 end)
        pcall(function() obj.Brightness = 0 end)
        pcall(function() obj.LightEmission = 0 end)
        pcall(function() obj.Density = 0 end)
        pcall(function() obj.Haze = 0 end)
        pcall(function() obj.Glare = 0 end)
    end

    -- ═══ KATEGORI EFFECT YANG DI-HIDE ═══
    local EFFECT_CLASSES = {
        "ParticleEmitter",
        "Beam",
        "Trail",
        "Smoke",
        "Fire",
        "Sparkles",
        "PointLight",
        "SpotLight",
        "SurfaceLight",
        "Explosion",
    }

    -- Skip VRILZ objects (ESP/Highlight jangan di-hide)
    local function isVrilzObject(obj)
        local p = obj
        local depth = 0
        while p and depth < 5 do
            if p.Name and tostring(p.Name):find("VRILZ_", 1, true) then
                return true
            end
            p = p.Parent
            depth = depth + 1
        end
        return false
    end

    -- ═══ SCAN SEMUA EFFECT DI WORKSPACE ═══
    task.spawn(function()
        local function scanEffects()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if not GFX.FPSEnabled then break end

                local isEffect = false
                for _, class in ipairs(EFFECT_CLASSES) do
                    if obj:IsA(class) then
                        isEffect = true
                        break
                    end
                end

                if isEffect and not isVrilzObject(obj) then
                    hideEffect(obj)
                end
            end
        end

        scanEffects()

        -- ═══ WATCH EFFECT BARU (muncul belakangan) ═══
        local conn = Workspace.DescendantAdded:Connect(function(obj)
            if not GFX.FPSEnabled then return end
            task.defer(function()
                if not obj or not obj.Parent then return end

                local isEffect = false
                for _, class in ipairs(EFFECT_CLASSES) do
                    if obj:IsA(class) then
                        isEffect = true
                        break
                    end
                end

                if isEffect and not isVrilzObject(obj) then
                    hideEffect(obj)
                end

                -- ⭐ Cek descendants juga (misal Model baru yang ada particle di dalamnya)
                pcall(function()
                    for _, d in ipairs(obj:GetDescendants()) do
                        if not GFX.FPSEnabled then break end
                        for _, class in ipairs(EFFECT_CLASSES) do
                            if d:IsA(class) and not isVrilzObject(d) then
                                hideEffect(d)
                                break
                            end
                        end
                    end
                end)
            end)
        end)
        table.insert(GFX.Connections, conn)

        -- ═══ HIDE EFFECT DI LIGHTING JUGA ═══
        for _, obj in ipairs(Lighting:GetDescendants()) do
            for _, class in ipairs(EFFECT_CLASSES) do
                if obj:IsA(class) then
                    hideEffect(obj)
                    break
                end
            end
        end

        notify("✨ FPS Boost ON — " .. tostring(#Workspace:GetDescendants()) .. " objects scanned", "success")
    end)

    -- ═══════════════════════════════════════════════════════════
    -- 4. HIDE POST-PROCESSING EFFECT BERAT (Atmosphere, DOF, SunRays, Bloom)
    -- ═══════════════════════════════════════════════════════════
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Atmosphere") then
            gfx_save(obj, "Density")
            gfx_save(obj, "Haze")
            pcall(function()
                obj.Density = 0
                obj.Haze = 0
            end)
        elseif obj:IsA("SunRaysEffect") or obj:IsA("DepthOfFieldEffect") or obj:IsA("BloomEffect") or obj:IsA("BlurEffect") then
            gfx_save(obj, "Enabled")
            gfx_save(obj, "Intensity")
            pcall(function()
                obj.Enabled = false
                obj.Intensity = 0
            end)
        elseif obj:IsA("ColorCorrectionEffect") then
            gfx_save(obj, "Brightness")
            gfx_save(obj, "Contrast")
            gfx_save(obj, "Saturation")
            pcall(function()
                obj.Brightness = 0
                obj.Contrast = 0
                obj.Saturation = 0
            end)
        end
    end

    -- ═══════════════════════════════════════════════════════════
    -- 5. COLOR CORRECTION RINGAN (HD realistic, gak flat)
    -- ═══════════════════════════════════════════════════════════
    local oldCC = Lighting:FindFirstChild("VRILZ_FPS_CC")
    if oldCC then oldCC:Destroy() end

    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "VRILZ_FPS_CC"
    cc.Brightness = 0.02       -- tipis, biar gak gelap
    cc.Contrast = 0.05         -- sedikit kontras
    cc.Saturation = 0.06       -- warna tetap hidup
    cc.TintColor = Color3.fromRGB(255, 255, 255)
    cc.Parent = Lighting
    gfx_add(cc)

    -- ═══════════════════════════════════════════════════════════
    -- 6. RE-APPLY LOOP (effect baru kadang muncul lagi / respawn)
    -- ═══════════════════════════════════════════════════════════
    if not GFX.LoopThread then
        GFX.LoopThread = task.spawn(function()
            while GFX.FPSEnabled do
                task.wait(2)  -- ⭐ 2s, hemat CPU
                if not GFX.FPSEnabled then break end

                -- Re-apply graphics quality
                pcall(function()
                    settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
                end)

                -- Re-hide effect yang muncul lagi (batched)
                local count = 0
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if count >= 100 then break end  -- ⭐ batasi per pass
                    if not GFX.FPSEnabled then break end

                    local isEffect = false
                    for _, class in ipairs(EFFECT_CLASSES) do
                        if obj:IsA(class) then
                            isEffect = true
                            break
                        end
                    end

                    if isEffect and not isVrilzObject(obj) then
                        if not GFX.HiddenParts[obj] then
                            hideEffect(obj)
                            count = count + 1
                        elseif obj.Enabled ~= false then
                            pcall(function() obj.Enabled = false end)
                            count = count + 1
                        end
                    end
                end
            end
        end)
    end

    notify("FPS Boost ON ✅", "success")
end

local function gfx_disableFPS()
    if not GFX.FPSEnabled then return end
    GFX.FPSEnabled = false
    GFX.LoopThread = nil

    -- ═══ DISCONNECT WATCHER ═══
    for _, conn in ipairs(GFX.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    GFX.Connections = {}

    -- ═══ RESTORE SEMUA EFFECT YANG DISEMBUNYIKAN ═══
    for obj, backup in pairs(GFX.HiddenParts) do
        if obj and obj.Parent then
            pcall(function()
                if backup.enabled ~= nil then obj.Enabled = backup.enabled end
                if backup.rate ~= nil then obj.Rate = backup.rate end
                if backup.transparency ~= nil then obj.Transparency = backup.transparency end
                if backup.visible ~= nil then obj.Visible = backup.visible end
                if backup.brightness ~= nil then obj.Brightness = backup.brightness end
                if backup.density ~= nil then obj.Density = backup.density end
                if backup.haze ~= nil then obj.Haze = backup.haze end
            end)
        end
    end
    GFX.HiddenParts = {}

    -- ═══ RESTORE GRAPHICS QUALITY ═══
    if GFX._origQuality then
        pcall(function()
            local userGameSettings = UserSettings and UserSettings():GetService("UserGameSettings")
            if userGameSettings then
                userGameSettings.SavedQualityLevel = GFX._origQuality
            end
        end)
        GFX._origQuality = nil
    end
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level10
    end)

    -- ═══ RESTORE LIGHTING STATE ═══
    gfx_restore()

    -- ═══ HAPUS COLOR CORRECTION TAMBAHAN ═══
    local cc = Lighting:FindFirstChild("VRILZ_FPS_CC")
    if cc then cc:Destroy() end

    notify("FPS Boost disabled", "info")
end

-- ===== 4K HD MODE =====
local function gfx_enableHD()
    if GFX.HDEnabled then return end
    GFX.HDEnabled = true

    -- Auto-disable FPS Boost
    if GFX.FPSEnabled then
        gfx_disableFPS()
        notify("⚠️ FPS Boost turned off (conflicts with 4K HD)", "warning")
    end

    -- Render
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level10 end)
    pcall(function() settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04 end)
    pcall(function() settings().Rendering.AntiAliasing = Enum.AntiAliasingMode.MSAA_4x end)
    pcall(function() settings().Rendering.EagerBulkExecution = false end)
    pcall(function() workspace.StreamingTargetRadius = 1024 end)
    pcall(function() workspace.StreamingMinRadius = 256 end)

    -- Lighting
    gfx_save(Lighting, "GlobalShadows")
    gfx_save(Lighting, "EnvironmentDiffuseScale")
    gfx_save(Lighting, "EnvironmentSpecularScale")
    gfx_save(Lighting, "Ambient")
    gfx_save(Lighting, "OutdoorAmbient")
    gfx_save(Lighting, "Brightness")
    gfx_save(Lighting, "ClockTime")
    gfx_save(Lighting, "ExposureCompensation")
    gfx_save(Lighting, "FogEnd")
    gfx_save(Lighting, "FogStart")
    gfx_save(Lighting, "ShadowSoftness")
    pcall(function()
    Lighting.GlobalShadows = true
    Lighting.ShadowSoftness = 0.35
    Lighting.EnvironmentDiffuseScale = 0.6
    Lighting.EnvironmentSpecularScale = 0.6
    Lighting.Brightness = 1.4          -- natural, bukan 2.5
    Lighting.ExposureCompensation = 0  -- netral, gak overbright
    Lighting.ClockTime = 14.5
    Lighting.GeographicLatitude = 0
    Lighting.Ambient = Color3.fromRGB(70, 72, 82)
    Lighting.OutdoorAmbient = Color3.fromRGB(95, 100, 110)
    Lighting.FogEnd = 100000
    Lighting.FogStart = 0
end)
    pcall(function()
        gfx_save(Lighting, "Technology")
        Lighting.Technology = Enum.Technology.Future
    end)

    -- Post FX
    for _, name in ipairs({"VRILZ_HD_Bloom","VRILZ_HD_SunRays","VRILZ_HD_DOF",
                            "VRILZ_HD_ColorCorrection","VRILZ_HD_Atmosphere","VRILZ_HD_Sky"}) do
        local old = Lighting:FindFirstChild(name)
        if old then old:Destroy() end
    end

    local bloom = Instance.new("BloomEffect")
bloom.Name = "VRILZ_HD_Bloom"
bloom.Intensity = 0.5          -- dari 1.4 → 0.5 (halus)
bloom.Size = 20
bloom.Threshold = 1.1          -- cuma highlight yg glow, bukan semua
bloom.Parent = Lighting
gfx_add(bloom)

local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "VRILZ_HD_SunRays"
sunRays.Intensity = 0.08       -- dari 0.18 → 0.08 (tipis)
sunRays.Spread = 0.6
sunRays.Parent = Lighting
gfx_add(sunRays)

local dof = Instance.new("DepthOfFieldEffect")
dof.Name = "VRILZ_HD_DOF"
dof.FarIntensity = 0.12
dof.FocusDistance = 45
dof.InFocusRadius = 32
dof.NearIntensity = 0.04
dof.Parent = Lighting
gfx_add(dof)

local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "VRILZ_HD_ColorCorrection"
cc.Brightness = 0              -- dari 0.03 → 0
cc.Contrast = 0.08             -- dari 0.18 → 0.08 (gak terlalu kontras)
cc.Saturation = 0.06           -- dari 0.15 → 0.06 (natural)
cc.TintColor = Color3.fromRGB(255, 255, 255)  -- netral, gak ada tint
cc.Parent = Lighting
gfx_add(cc)

local atmo = Instance.new("Atmosphere")
atmo.Name = "VRILZ_HD_Atmosphere"
atmo.Density = 0.12            -- dari 0.32 → 0.12 (tipis)
atmo.Offset = 0.1
atmo.Color = Color3.fromRGB(200, 202, 208)
atmo.Decay = Color3.fromRGB(108, 115, 128)
atmo.Glare = 0.05              -- dari 0.18 → 0.05 (gak silau)
atmo.Haze = 0.3                -- dari 1.3 → 0.3 (penting!)
atmo.Parent = Lighting
gfx_add(atmo)
    
    if not Lighting:FindFirstChildOfClass("Sky") then
        local sky = Instance.new("Sky")
        sky.Name = "VRILZ_HD_Sky"
        sky.SkyboxBk = "rbxassetid://159454299"
        sky.SkyboxDn = "rbxassetid://159454296"
        sky.SkyboxFt = "rbxassetid://159454293"
        sky.SkyboxLf = "rbxassetid://159454286"
        sky.SkyboxRt = "rbxassetid://159454300"
        sky.SkyboxUp = "rbxassetid://159454288"
        sky.SunAngularSize = 22
        sky.MoonAngularSize = 12
        sky.StarCount = 3500
        sky.Parent = Lighting
        gfx_add(sky)
    end

    -- Terrain
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            gfx_save(terrain, "WaterWaveSize")
            gfx_save(terrain, "WaterWaveSpeed")
            gfx_save(terrain, "WaterReflectance")
            gfx_save(terrain, "WaterTransparency")
            terrain.WaterWaveSize = 0.18
            terrain.WaterWaveSpeed = 12
            terrain.WaterReflectance = 0.18
            terrain.WaterTransparency = 0.08
        end
    end)

    -- Materials
    pcall(function()
        local ms = game:GetService("MaterialService")
        if ms then
            gfx_save(ms, "Use2022Materials")
            ms.Use2022Materials = true
        end
    end)

    -- Texture sharpen
    task.spawn(function()
        local count = 0
        for _, obj in ipairs(workspace:GetDescendants()) do
            if count >= 800 then break end
            if obj:IsA("Texture") then
                pcall(function()
                    table.insert(GFX.TextureBackup, {obj = obj, u = obj.StudsPerTileU, v = obj.StudsPerTileV})
                    obj.StudsPerTileU = obj.StudsPerTileU * 0.6
                    obj.StudsPerTileV = obj.StudsPerTileV * 0.6
                end)
                count = count + 1
            elseif obj:IsA("Decal") or obj:IsA("SurfaceAppearance") then
                count = count + 1
            end
        end
    end)

    -- Continuous re-apply
    if not GFX.LoopThread then
GFX.LoopThread = task.spawn(function()
    while GFX.HDEnabled do
        task.wait(2)
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level10 end)
        pcall(function()
            Lighting.GlobalShadows = true
            Lighting.EnvironmentDiffuseScale = 0.6
            Lighting.EnvironmentSpecularScale = 0.6
            Lighting.Brightness = 1.4
            Lighting.ExposureCompensation = 0
        end)
        pcall(function() workspace.StreamingTargetRadius = 1024 end)
    end
end)
    end

    notify("🎮 4K HD Mode: ON", "success")
end

local function gfx_disableHD()
    if not GFX.HDEnabled then return end
    GFX.HDEnabled = false
    GFX.LoopThread = nil

    gfx_cleanup()

    for _, item in ipairs(GFX.TextureBackup) do
        pcall(function()
            if item.obj and item.obj.Parent then
                item.obj.StudsPerTileU = item.u
                item.obj.StudsPerTileV = item.v
            end
        end)
    end
    GFX.TextureBackup = {}

    gfx_restore()

    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level06 end)

    notify("🎮 4K HD Mode: OFF", "info")
end

-- ============================================================
-- 🌐 USER SCRIPT ONLINE — via Supabase (RPC presence_ping)
-- ============================================================
_G.VRILZ_Presence = _G.VRILZ_Presence or {}

do
    local P = _G.VRILZ_Presence
    local SB_URL = "https://bhfmdennkfgtmyukpvsa.supabase.co"
    local SB_KEY = "sb_publishable_19SzebQ3lTUid2lmJZMX6g_0TkUCHks"

    local function ping(leave)
        local req = getChatHttpRequest()
        if not req then return nil end
        local Http = game:GetService("HttpService")
        local ok, data = pcall(function()
            local res = req({
                Url = SB_URL .. "/rest/v1/rpc/presence_ping",
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json", ["apikey"] = SB_KEY },
                Body = Http:JSONEncode({ p_user_id = LocalPlayer.UserId, p_leave = leave == true }),
            })
            return Http:JSONDecode(res.Body or res.body)
        end)
        if ok and type(data) == "table" then return tonumber(data.online) end
        return nil
    end

    function P.Start()
        P.Token = (P.Token or 0) + 1 -- matiin loop lama kalau script di-execute ulang
        local my = P.Token
        P.Started = true
        task.spawn(function()
            while P.Started and P.Token == my do
                local n = ping(false)
                if n then P.OnlineCount = n end
                task.wait(30)
            end
        end)
    end

    function P.Stop()
        P.Started = false
        task.spawn(ping, true)
    end
end

-- ============================================================
-- ⚠️ CLOSE CONFIRMATION POPUP (refined)
-- ============================================================
local function showCloseConfirmation(parent, onConfirm, onCancel)
    -- Dim background blocker
    local blocker = Instance.new("TextButton")
    blocker.Name = "CloseConfirmBlocker"
    blocker.Size = UDim2.fromScale(1, 1)
    blocker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    blocker.BackgroundTransparency = 0.5
    blocker.Text = ""
    blocker.AutoButtonColor = false
    blocker.ZIndex = 900
    blocker.Parent = parent

    -- Popup card
    local popup = Instance.new("Frame")
    popup.Name = "CloseConfirmPopup"
    popup.AnchorPoint = Vector2.new(0.5, 0.5)
    popup.Position = UDim2.fromScale(0.5, 0.5)
    popup.Size = UDim2.fromOffset(0, 0)
    popup.BackgroundColor3 = C.Surface
    popup.BorderSizePixel = 0
    popup.ZIndex = 901
    popup.ClipsDescendants = true
    popup.Parent = blocker

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 20)
    pc.Parent = popup

    local pgrad = Instance.new("UIGradient")
    pgrad.Rotation = 135
    pgrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 38, 42)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(34, 24, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 15, 18)),
    })
    pgrad.Parent = popup

    local pstroke = Instance.new("UIStroke")
    pstroke.Color = C.Error
    pstroke.Thickness = 1.5
    pstroke.Transparency = 0.4
    pstroke.Parent = popup

    -- top inner highlight (glassy edge)
    local pHighlight = Instance.new("Frame")
    pHighlight.Size = UDim2.new(1, -24, 0, 1)
    pHighlight.Position = UDim2.new(0, 12, 0, 1)
    pHighlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    pHighlight.BackgroundTransparency = 0.85
    pHighlight.BorderSizePixel = 0
    pHighlight.ZIndex = 902
    pHighlight.Parent = popup

    -- Warning icon (halo + ring)
    local iconHalo = Instance.new("Frame")
    iconHalo.Size = UDim2.fromOffset(62, 62)
    iconHalo.Position = UDim2.new(0.5, 0, 0, 16)
    iconHalo.AnchorPoint = Vector2.new(0.5, 0)
    iconHalo.BackgroundColor3 = C.Error
    iconHalo.BackgroundTransparency = 0.92
    iconHalo.BorderSizePixel = 0
    iconHalo.ZIndex = 902
    iconHalo.Parent = popup
    local ihc = Instance.new("UICorner")
    ihc.CornerRadius = UDim.new(1, 0)
    ihc.Parent = iconHalo

    local iconFrame = Instance.new("Frame")
    iconFrame.Size = UDim2.fromOffset(44, 44)
    iconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    iconFrame.Position = UDim2.fromScale(0.5, 0.5)
    iconFrame.BackgroundColor3 = C.Error
    iconFrame.BackgroundTransparency = 0.88
    iconFrame.BorderSizePixel = 0
    iconFrame.ZIndex = 903
    iconFrame.Parent = iconHalo
    local ifc = Instance.new("UICorner")
    ifc.CornerRadius = UDim.new(1, 0)
    ifc.Parent = iconFrame

    local iconStroke = Instance.new("UIStroke")
    iconStroke.Color = C.Error
    iconStroke.Thickness = 1
    iconStroke.Transparency = 0.5
    iconStroke.Parent = iconFrame

    local iconLbl = Instance.new("TextLabel")
    iconLbl.Size = UDim2.fromScale(1, 1)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Text = "⚠"
    iconLbl.TextColor3 = C.Error
    iconLbl.Font = Enum.Font.GothamBlack
    iconLbl.TextSize = 20
    iconLbl.ZIndex = 904
    iconLbl.Parent = iconFrame

    -- Title
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -40, 0, 22)
    titleLbl.Position = UDim2.new(0, 20, 0, 88)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "Are you sure you want to close?"
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextSize = 15
    titleLbl.TextXAlignment = Enum.TextXAlignment.Center
    titleLbl.ZIndex = 903
    titleLbl.Parent = popup

    -- Description
    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -40, 0, 32)
    descLbl.Position = UDim2.new(0, 20, 0, 114)
    descLbl.BackgroundTransparency = 1
    descLbl.Text = "All features will stop working and\nthe script will be fully unloaded."
    descLbl.TextColor3 = Color3.fromRGB(200, 195, 200)
    descLbl.Font = Enum.Font.GothamMedium
    descLbl.TextSize = 11
    descLbl.TextWrapped = true
    descLbl.TextYAlignment = Enum.TextYAlignment.Top
    descLbl.ZIndex = 903
    descLbl.Parent = popup

    -- Divider with center fade
    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, -40, 0, 1)
    divider.Position = UDim2.new(0, 20, 0, 156)
    divider.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
    divider.BackgroundTransparency = 0.88
    divider.BorderSizePixel = 0
    divider.ZIndex = 903
    divider.Parent = popup

    local dividerGrad = Instance.new("UIGradient")
    dividerGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.88),
        NumberSequenceKeypoint.new(1, 1),
    })
    dividerGrad.Parent = divider

    -- Button row
    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, -40, 0, 40)
    btnRow.Position = UDim2.new(0, 20, 0, 168)
    btnRow.BackgroundTransparency = 1
    btnRow.ZIndex = 903
    btnRow.Parent = popup

    local btnLayout = Instance.new("UIListLayout")
    btnLayout.FillDirection = Enum.FillDirection.Horizontal
    btnLayout.Padding = UDim.new(0, 10)
    btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    btnLayout.Parent = btnRow

    -- ============================================================
    -- GO BACK BUTTON (Safe) — soft glass (Green)
    -- ============================================================
    local backBtn = Instance.new("TextButton")
    backBtn.Size = UDim2.new(0.5, -5, 1, 0)
    backBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 90)
    backBtn.BackgroundTransparency = 0
    backBtn.Text = "←  Go Back"
    backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    backBtn.Font = Enum.Font.GothamBold
    backBtn.TextSize = 12
    backBtn.BorderSizePixel = 0
    backBtn.AutoButtonColor = false
    backBtn.LayoutOrder = 1
    backBtn.ZIndex = 904
    backBtn.ClipsDescendants = true
    backBtn.Parent = btnRow

    local bbCorner = Instance.new("UICorner")
    bbCorner.CornerRadius = UDim.new(0, 12)
    bbCorner.Parent = backBtn

    -- Gradient hijau
    local bbGrad = Instance.new("UIGradient")
    bbGrad.Rotation = 90
    bbGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 220, 140)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(46, 160, 90)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 110, 60)),
    })
    bbGrad.Parent = backBtn

    -- Gloss atas
    local bbGloss = Instance.new("Frame")
    bbGloss.Size = UDim2.new(1, -4, 0.5, 0)
    bbGloss.Position = UDim2.fromOffset(2, 1)
    bbGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    bbGloss.BackgroundTransparency = 0.88
    bbGloss.BorderSizePixel = 0
    bbGloss.ZIndex = 904
    bbGloss.Parent = backBtn

    local bbGlossCorner = Instance.new("UICorner")
    bbGlossCorner.CornerRadius = UDim.new(0, 10)
    bbGlossCorner.Parent = bbGloss

    local bbGlossGrad = Instance.new("UIGradient")
    bbGlossGrad.Rotation = 90
    bbGlossGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(1, 1),
    })
    bbGlossGrad.Parent = bbGloss

    local bbStroke = Instance.new("UIStroke")
    bbStroke.Color = Color3.fromRGB(200, 255, 220)
    bbStroke.Thickness = 1
    bbStroke.Transparency = 0.4
    bbStroke.Parent = backBtn

    local bbInner = Instance.new("Frame")
    bbInner.Size = UDim2.new(1, -2, 1, -2)
    bbInner.Position = UDim2.fromOffset(1, 1)
    bbInner.BackgroundTransparency = 1
    bbInner.BorderSizePixel = 0
    bbInner.ZIndex = 904
    bbInner.Parent = backBtn

    local bbInnerCorner = Instance.new("UICorner")
    bbInnerCorner.CornerRadius = UDim.new(0, 11)
    bbInnerCorner.Parent = bbInner

    local bbInnerStroke = Instance.new("UIStroke")
    bbInnerStroke.Color = Color3.fromRGB(255, 255, 255)
    bbInnerStroke.Thickness = 1
    bbInnerStroke.Transparency = 0.9
    bbInnerStroke.Parent = bbInner

    -- ============================================================
    -- CLOSE BUTTON (Danger)
    -- ============================================================
    local closeConfirmBtn = Instance.new("TextButton")
    closeConfirmBtn.Size = UDim2.new(0.5, -5, 1, 0)
    closeConfirmBtn.BackgroundColor3 = C.Error
    closeConfirmBtn.Text = "X  Close Script"
    closeConfirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeConfirmBtn.Font = Enum.Font.GothamBold
    closeConfirmBtn.TextSize = 12
    closeConfirmBtn.BorderSizePixel = 0
    closeConfirmBtn.AutoButtonColor = false
    closeConfirmBtn.LayoutOrder = 2
    closeConfirmBtn.ZIndex = 904
    closeConfirmBtn.ClipsDescendants = true
    closeConfirmBtn.Parent = btnRow

    local cbc = Instance.new("UICorner")
    cbc.CornerRadius = UDim.new(0, 12)
    cbc.Parent = closeConfirmBtn

    local cbGrad = Instance.new("UIGradient")
    cbGrad.Rotation = 90
    cbGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 128, 138)),
        ColorSequenceKeypoint.new(0.45, C.Error),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(138, 18, 28)),
    })
    cbGrad.Parent = closeConfirmBtn

    local cbGloss = Instance.new("Frame")
    cbGloss.Size = UDim2.new(1, -4, 0.5, 0)
    cbGloss.Position = UDim2.fromOffset(2, 1)
    cbGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    cbGloss.BackgroundTransparency = 0.88
    cbGloss.BorderSizePixel = 0
    cbGloss.ZIndex = 904
    cbGloss.Parent = closeConfirmBtn

    local cbGlossCorner = Instance.new("UICorner")
    cbGlossCorner.CornerRadius = UDim.new(0, 10)
    cbGlossCorner.Parent = cbGloss

    local cbGlossGrad = Instance.new("UIGradient")
    cbGlossGrad.Rotation = 90
    cbGlossGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(1, 1),
    })
    cbGlossGrad.Parent = cbGloss

    local cbStroke = Instance.new("UIStroke")
    cbStroke.Color = Color3.fromRGB(255, 215, 215)
    cbStroke.Thickness = 1
    cbStroke.Transparency = 0.4
    cbStroke.Parent = closeConfirmBtn

    local cbInner = Instance.new("Frame")
    cbInner.Size = UDim2.new(1, -2, 1, -2)
    cbInner.Position = UDim2.fromOffset(1, 1)
    cbInner.BackgroundTransparency = 1
    cbInner.BorderSizePixel = 0
    cbInner.ZIndex = 904
    cbInner.Parent = closeConfirmBtn

    local cbInnerCorner = Instance.new("UICorner")
    cbInnerCorner.CornerRadius = UDim.new(0, 11)
    cbInnerCorner.Parent = cbInner

    local cbInnerStroke = Instance.new("UIStroke")
    cbInnerStroke.Color = Color3.fromRGB(255, 255, 255)
    cbInnerStroke.Thickness = 1
    cbInnerStroke.Transparency = 0.9
    cbInnerStroke.Parent = cbInner

    -- ============================================================
    -- HOVER — halus + glow
    -- ============================================================
    backBtn.MouseEnter:Connect(function()
        TweenService:Create(bbStroke, TweenInfo.new(0.18), { Transparency = 0.1 }):Play()
        TweenService:Create(bbInnerStroke, TweenInfo.new(0.18), { Transparency = 0.75 }):Play()
        TweenService:Create(bbGloss, TweenInfo.new(0.18), { BackgroundTransparency = 0.8 }):Play()
    end)
    backBtn.MouseLeave:Connect(function()
        TweenService:Create(bbStroke, TweenInfo.new(0.18), { Transparency = 0.4 }):Play()
        TweenService:Create(bbInnerStroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
        TweenService:Create(bbGloss, TweenInfo.new(0.18), { BackgroundTransparency = 0.88 }):Play()
    end)

    closeConfirmBtn.MouseEnter:Connect(function()
        TweenService:Create(closeConfirmBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            BackgroundColor3 = Color3.fromRGB(255, 96, 106)
        }):Play()
        TweenService:Create(cbStroke, TweenInfo.new(0.18), { Transparency = 0.1 }):Play()
        TweenService:Create(cbInnerStroke, TweenInfo.new(0.18), { Transparency = 0.75 }):Play()
        TweenService:Create(cbGloss, TweenInfo.new(0.18), { BackgroundTransparency = 0.8 }):Play()
    end)
    closeConfirmBtn.MouseLeave:Connect(function()
        TweenService:Create(closeConfirmBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
            BackgroundColor3 = Color3.fromRGB(220, 38, 48)
        }):Play()
        TweenService:Create(cbStroke, TweenInfo.new(0.18), { Transparency = 0.4 }):Play()
        TweenService:Create(cbInnerStroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
        TweenService:Create(cbGloss, TweenInfo.new(0.18), { BackgroundTransparency = 0.88 }):Play()
    end)

    -- Animate in
    local targetW = IS_MOBILE and math.min(320, (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 400) - 40) or 340
    local targetH = 224
    popup.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(popup, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(targetW, targetH)
    }):Play()

    local function destroyPopup(cb)
        TweenService:Create(popup, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
            Size = UDim2.fromOffset(0, 0)
        }):Play()
        TweenService:Create(blocker, TweenInfo.new(0.25), {
            BackgroundTransparency = 1
        }):Play()
        task.wait(0.28)
        blocker:Destroy()
        if cb then cb() end
    end

    backBtn.MouseButton1Click:Connect(function()
        destroyPopup(function()
            if onCancel then onCancel() end
        end)
    end)

    closeConfirmBtn.MouseButton1Click:Connect(function()
        destroyPopup(function()
            if onConfirm then onConfirm() end
        end)
    end)

    -- Click outside = cancel (safe default)
    blocker.MouseButton1Click:Connect(function(input)
        if not input then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            local pos = input.Position
            local pPos = popup.AbsolutePosition
            local pSize = popup.AbsoluteSize
            if pos.X < pPos.X or pos.X > pPos.X + pSize.X
                or pos.Y < pPos.Y or pos.Y > pPos.Y + pSize.Y then
                destroyPopup(function()
                    if onCancel then onCancel() end
                end)
            end
        end
    end)
end

-- ============================================================
-- BUILD MAIN WINDOW
-- ============================================================
local function buildMainWindow(parent)
    local screenGui = parent
    local viewport = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)

local winW, winH
if IS_MOBILE then
    -- Mobile: target 400 x 520 (pakai math biar aman di layar kecil)
    winW = math.min(400, math.floor(viewport.X * 0.88))
    winH = math.min(520, math.floor(viewport.Y * 0.78))
else
    -- Samakan dengan SenaHub: 720 x 480
    winW = math.min(720, math.floor(viewport.X * 0.90))
    winH = math.min(480, math.floor(viewport.Y * 0.88))
end

    local main = Instance.new("Frame")
main.Name = "MainWindow"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(winW, winH)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.BorderSizePixel = 0
main.ZIndex = 1
main.Parent = screenGui
registerTheme(main, "BG", "BackgroundColor3")

-- ⭐⭐⭐ FOTO ANIME BACKGROUND ⭐⭐⭐
local animeBg = Instance.new("ImageLabel")
animeBg.Name = "AnimeBackground"
animeBg.Size = UDim2.fromScale(1, 1)
animeBg.Position = UDim2.fromScale(0, 0)
animeBg.BackgroundTransparency = 1
-- ⭐⭐⭐ GITHUB IMAGE LOADER ⭐⭐⭐
local GITHUB_ANIME_URL = "https://raw.githubusercontent.com/vrilz-vd/anime/refs/heads/main/tokyoanime.jpe"
local GITHUB_ANIME_CACHE = "vrilz_anime_bg_v5.png"

local function loadGithubImage()
    -- Cek apakah executor support getcustomasset
    if not (writefile and isfile and getcustomasset) then
        warn("[BG] Executor does not support getcustomasset")
        return nil
    end
    
    -- Cek cache dulu
    if isfile(GITHUB_ANIME_CACHE) then
        local ok, asset = pcall(getcustomasset, GITHUB_ANIME_CACHE)
        if ok and asset then
            return asset
        end
    end
    
    -- Download dari GitHub
    local ok, content = pcall(function()
        return game:HttpGet(GITHUB_ANIME_URL)
    end)
    
    if not ok or not content then
        warn("[BG] ❌ Failed to download from GitHub")
        return nil
    end
    
    -- Simpan ke file lokal
    pcall(writefile, GITHUB_ANIME_CACHE, content)
    
    -- Convert ke asset
    local ok2, asset = pcall(getcustomasset, GITHUB_ANIME_CACHE)
    if ok2 and asset then
        return asset
    end
    
    warn("[BG] ❌ Failed to convert to asset")
    return nil
end

-- Pasang ke ImageLabel
local bgAsset = loadGithubImage()
if bgAsset then
    animeBg.Image = bgAsset
else
    animeBg.Image = ""
    animeBg.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
end
-- ⭐⭐⭐ END GITHUB IMAGE LOADER ⭐⭐⭐
animeBg.ScaleType = Enum.ScaleType.Crop
animeBg.ZIndex = 1
animeBg.Parent = main

local animeBgCorner = Instance.new("UICorner")
animeBgCorner.CornerRadius = UDim.new(0, 0)
animeBgCorner.Parent = animeBg

    local bevel = Instance.new("Frame")
    bevel.Name = "WindowBevel"
    bevel.Size = UDim2.new(1, -2, 1, -2)
    bevel.Position = UDim2.fromOffset(1, 1)
    bevel.BackgroundTransparency = 1
    bevel.BorderSizePixel = 0
    bevel.ZIndex = 1
    bevel.Parent = main
    local bevelCorner = Instance.new("UICorner")
    bevelCorner.CornerRadius = UDim.new(0, 0)
    bevelCorner.Parent = bevel
    local bevelStroke = Instance.new("UIStroke")
    bevelStroke.Color = Color3.fromRGB(255, 255, 255)
    bevelStroke.Thickness = 1
    bevelStroke.Transparency = 0.88
    bevelStroke.Parent = bevel

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 0)
    corner.Parent = main

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(23, 24, 29)),
        ColorSequenceKeypoint.new(0.45, C.BG),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 6, 9)),
    })

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.Accent
    stroke.Thickness = 2.6
    stroke.Transparency = 0.08
    stroke.Parent = main
    registerTheme(stroke, "Accent", "Color")

    -- HEADER
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, CFG.HEADER_H)
    header.BackgroundColor3 = C.Surface
    header.BorderSizePixel = 0
    header.ZIndex = 10
    header.Parent = main
    header.Active = true
    registerTheme(header, "Surface", "BackgroundColor3")
    header.BackgroundTransparency = 0.35

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 0)
    headerCorner.Parent = header

    local headerGlow = Instance.new("Frame")
    headerGlow.Size = UDim2.new(1, -24, 0, 2)
    headerGlow.Position = UDim2.new(0, 12, 1, -2)
    headerGlow.BackgroundColor3 = C.Accent
    headerGlow.BackgroundTransparency = 0.15
    headerGlow.BorderSizePixel = 0
    headerGlow.ZIndex = 12
    headerGlow.Parent = header
    local headerGlowCorner = Instance.new("UICorner")
    headerGlowCorner.CornerRadius = UDim.new(1, 0)
    headerGlowCorner.Parent = headerGlow
    registerTheme(headerGlow, "Accent", "BackgroundColor3")

    local headerFix = Instance.new("Frame")
    headerFix.Size = UDim2.new(1, 0, 0, 14)
    headerFix.Position = UDim2.new(0, 0, 1, -14)
    headerFix.BackgroundTransparency = 1
    headerFix.BorderSizePixel = 0
    headerFix.ZIndex = 10
    headerFix.Parent = header

   -- ⭐⭐⭐ VH LOGO 3D + PETIR MERAH ⭐⭐⭐
local logoHolder = Instance.new("Frame")
logoHolder.Name = "HeaderLogo"
logoHolder.Size = UDim2.fromOffset(IS_MOBILE and 32 or 38, IS_MOBILE and 32 or 38)
logoHolder.Position = UDim2.fromOffset(IS_MOBILE and 10 or 12, (CFG.HEADER_H - (IS_MOBILE and 32 or 38)) / 2)
logoHolder.BackgroundColor3 = Color3.fromRGB(15, 5, 5)
logoHolder.BackgroundTransparency = 1
logoHolder.ZIndex = 11
logoHolder.ClipsDescendants = true
logoHolder.Parent = header

local lhCorner = Instance.new("UICorner")
lhCorner.CornerRadius = UDim.new(0, 8)
lhCorner.Parent = logoHolder

-- Garis tepi menyala
local lhStroke = Instance.new("UIStroke")
lhStroke.Color = C.Accent
lhStroke.Thickness = 1.5
lhStroke.Transparency = 0.2
lhStroke.Parent = logoHolder

local textSizeVal = IS_MOBILE and 14 or 18

-- Efek 3D Shadow
local vhShadow = Instance.new("TextLabel")
vhShadow.Size = UDim2.fromScale(1, 1)
vhShadow.Position = UDim2.fromOffset(2, 2)
vhShadow.BackgroundTransparency = 1
vhShadow.Text = "VH"
vhShadow.TextColor3 = Color3.fromRGB(0, 0, 0)
vhShadow.TextTransparency = 0.2
vhShadow.Font = Enum.Font.GothamBlack
vhShadow.TextSize = textSizeVal
vhShadow.ZIndex = 12
vhShadow.Parent = logoHolder

-- Efek 3D Depth (Warna Orange/Accent)
local vhDepth = Instance.new("TextLabel")
vhDepth.Size = UDim2.fromScale(1, 1)
vhDepth.Position = UDim2.fromOffset(1, 1)
vhDepth.BackgroundTransparency = 1
vhDepth.Text = "VH"
vhDepth.TextColor3 = C.Accent
vhDepth.Font = Enum.Font.GothamBlack
vhDepth.TextSize = textSizeVal
vhDepth.ZIndex = 13
vhDepth.Parent = logoHolder

-- Teks Utama Putih
local vhFace = Instance.new("TextLabel")
vhFace.Size = UDim2.fromScale(1, 1)
vhFace.BackgroundTransparency = 1
vhFace.Text = "VH"
vhFace.TextColor3 = Color3.fromRGB(255, 255, 255)
vhFace.Font = Enum.Font.GothamBlack
vhFace.TextSize = textSizeVal
vhFace.TextStrokeColor3 = C.Accent
vhFace.TextStrokeTransparency = 0
vhFace.ZIndex = 14
vhFace.Parent = logoHolder
registerTheme(vhFace, "Accent", "TextStrokeColor3")  -- ⭐ TAMBAH INI

-- ⚡ EFEK PETIR MERAH ⚡
local lightningHolder = Instance.new("Frame")
lightningHolder.Size = UDim2.fromScale(1, 1)
lightningHolder.BackgroundTransparency = 1
lightningHolder.ClipsDescendants = true
lightningHolder.ZIndex = 15
lightningHolder.Parent = logoHolder

task.spawn(function()
    while logoHolder.Parent do
        task.wait(math.random(10, 25) / 10) -- Jeda acak
        if not logoHolder.Parent then break end
        
        -- Bikin garis petir
        local bolt = Instance.new("Frame")
        bolt.AnchorPoint = Vector2.new(0.5, 0.5)
        bolt.Size = UDim2.fromOffset(1.5, math.random(8, 12))
        bolt.Position = UDim2.fromScale(math.random(20, 80)/100, math.random(20, 80)/100)
        bolt.Rotation = math.random(-45, 45)
        bolt.BackgroundColor3 = Color3.fromRGB(255, 50, 50) -- MERAH NYALA
        bolt.BorderSizePixel = 0
        bolt.ZIndex = 16
        bolt.Parent = lightningHolder
        
        -- Animasi kilat hilang
        task.wait(0.05)
        bolt.BackgroundTransparency = 1
        task.wait(0.05)
        if bolt then bolt:Destroy() end
    end
end)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0, 300, 0, 20)
    title.Position = UDim2.fromOffset(IS_MOBILE and 48 or 58, IS_MOBILE and 8 or 10)
    title.BackgroundTransparency = 1
    title.Text = "VRILZHUB"
    title.TextColor3 = C.Text
    title.Font = Enum.Font.GothamBold
    title.TextSize = IS_MOBILE and 13 or 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 11
    title.Parent = header
    registerTheme(title, "Text", "TextColor3")

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(0, 300, 0, 14)
    subtitle.Position = UDim2.fromOffset(IS_MOBILE and 48 or 58, IS_MOBILE and 26 or 28)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Mount Soreya · v1.4"
    subtitle.TextColor3 = C.Muted
    subtitle.Font = Enum.Font.GothamSemibold
    subtitle.TextSize = IS_MOBILE and 9 or 10
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.ZIndex = 11
    subtitle.Parent = header
    registerTheme(subtitle, "Muted", "TextColor3")

    -- PLAYER PROFILE CHIP
    local profile = Instance.new("Frame")
    profile.Name = "PlayerProfile"
    local headerGap = IS_MOBILE and 10 or 14
    local closeW = IS_MOBILE and 28 or 32
    local minW = IS_MOBILE and 28 or 32
    local closeRight = IS_MOBILE and 8 or 10
    local closeLeft = -(closeRight + closeW)
    local minLeft = closeLeft - headerGap - minW
    local profileRight = minLeft - headerGap

    profile.Size = UDim2.fromOffset(IS_MOBILE and 126 or 168, IS_MOBILE and 34 or 38)
    profile.AnchorPoint = Vector2.new(1, 0.5)
    profile.Position = UDim2.new(1, profileRight, 0.5, 0)
    profile.BackgroundColor3 = C.Surface2
    profile.BorderSizePixel = 0
    profile.ZIndex = 12
    profile.Parent = header
    registerTheme(profile, "Surface2", "BackgroundColor3")
    local profileCorner = Instance.new("UICorner")
    profileCorner.CornerRadius = UDim.new(1, 0)
    profileCorner.Parent = profile
    local profileStroke = Instance.new("UIStroke")
    profileStroke.Color = C.Accent
    profileStroke.Thickness = 1
    profileStroke.Transparency = 0.45
    profileStroke.Parent = profile
    registerTheme(profileStroke, "Accent", "Color")

    local profileAvatar = Instance.new("ImageLabel")
    profileAvatar.Size = UDim2.fromOffset(IS_MOBILE and 27 or 31, IS_MOBILE and 27 or 31)
    profileAvatar.Position = UDim2.fromOffset(4, IS_MOBILE and 3.5 or 3.5)
    profileAvatar.BackgroundColor3 = C.Surface3
    profileAvatar.BorderSizePixel = 0
    profileAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
    profileAvatar.ZIndex = 13
    profileAvatar.Parent = profile
    local profileAvatarCorner = Instance.new("UICorner")
    profileAvatarCorner.CornerRadius = UDim.new(1, 0)
    profileAvatarCorner.Parent = profileAvatar
    local profileAvatarStroke = Instance.new("UIStroke")
    profileAvatarStroke.Color = C.Accent2
    profileAvatarStroke.Thickness = 1
    profileAvatarStroke.Parent = profileAvatar
    registerTheme(profileAvatarStroke, "Accent2", "Color")

    local profileName = Instance.new("TextLabel")
    profileName.Size = UDim2.new(1, -(IS_MOBILE and 60 or 68), 0, 16)
    profileName.Position = UDim2.fromOffset(IS_MOBILE and 37 or 43, 4)
    profileName.BackgroundTransparency = 1
    profileName.Text = LocalPlayer.DisplayName
    profileName.TextColor3 = C.Text
    profileName.Font = Enum.Font.GothamBold
    profileName.TextSize = IS_MOBILE and 10 or 11
    profileName.TextXAlignment = Enum.TextXAlignment.Left
    profileName.TextTruncate = Enum.TextTruncate.AtEnd
    profileName.ZIndex = 13
    profileName.Parent = profile
    registerTheme(profileName, "Text", "TextColor3")

    local profileUser = Instance.new("TextLabel")
    profileUser.Size = UDim2.new(1, -(IS_MOBILE and 60 or 68), 0, 12)
    profileUser.Position = UDim2.fromOffset(IS_MOBILE and 37 or 43, 20)
    profileUser.BackgroundTransparency = 1
    profileUser.Text = "@" .. LocalPlayer.Name
    profileUser.TextColor3 = C.Muted
    profileUser.Font = Enum.Font.GothamSemibold
    profileUser.TextSize = IS_MOBILE and 8 or 9
    profileUser.TextXAlignment = Enum.TextXAlignment.Left
    profileUser.TextTruncate = Enum.TextTruncate.AtEnd
    profileUser.ZIndex = 13
    profileUser.Parent = profile
    registerTheme(profileUser, "Muted", "TextColor3")

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.fromOffset(minW, IS_MOBILE and 28 or 32)
    minBtn.Position = UDim2.new(1, minLeft, 0.5, -(IS_MOBILE and 14 or 16))
    minBtn.BackgroundColor3 = C.Surface3
    minBtn.Text = "−"
    minBtn.TextColor3 = C.Text
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = IS_MOBILE and 18 or 20
    minBtn.BorderSizePixel = 0
    minBtn.ZIndex = 14
    minBtn.Parent = header
    registerTheme(minBtn, "Surface3", "BackgroundColor3")
    registerTheme(minBtn, "Text", "TextColor3")

    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(1, 0)
    minCorner.Parent = minBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(closeW, IS_MOBILE and 28 or 32)
    closeBtn.Position = UDim2.new(1, closeLeft, 0.5, -(IS_MOBILE and 14 or 16))
    closeBtn.BackgroundColor3 = C.Surface3
    closeBtn.Text = "×"
    closeBtn.TextColor3 = C.Text
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = IS_MOBILE and 20 or 22
    closeBtn.BorderSizePixel = 0
    closeBtn.ZIndex = 14
    closeBtn.Parent = header
    registerTheme(closeBtn, "Surface3", "BackgroundColor3")
    registerTheme(closeBtn, "Text", "TextColor3")

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(1, 0)
    closeCorner.Parent = closeBtn

    -- BODY
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -20, 1, -(CFG.HEADER_H + 20))
    body.Position = UDim2.new(0, 10, 0, CFG.HEADER_H + 10)
    body.BackgroundTransparency = 1
    body.ZIndex = 2
    body.Parent = main

    local sidebarW = CFG.SIDEBAR_W
    -- SIDEBAR CONTAINER
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
    sidebar.BackgroundColor3 = C.Surface
    sidebar.BorderSizePixel = 0
    sidebar.ZIndex = 3
    sidebar.ClipsDescendants = true
    sidebar.Parent = body
    registerTheme(sidebar, "Surface", "BackgroundColor3")
    sidebar.BackgroundTransparency = 0.5

    local sidebarCorner = Instance.new("UICorner")
    sidebarCorner.CornerRadius = UDim.new(0, 14)
    sidebarCorner.Parent = sidebar

    local sidebarStroke = Instance.new("UIStroke")
    sidebarStroke.Color = C.Accent
    sidebarStroke.Thickness = 1
    sidebarStroke.Transparency = 0.7
    sidebarStroke.Parent = sidebar
    registerTheme(sidebarStroke, "Accent", "Color")

    local sidebarGlow = Instance.new("Frame")
    sidebarGlow.Size = UDim2.new(1, -18, 0, 2)
    sidebarGlow.Position = UDim2.fromOffset(9, 1)
    sidebarGlow.BackgroundColor3 = C.Accent2
    sidebarGlow.BackgroundTransparency = 0.1
    sidebarGlow.BorderSizePixel = 0
    sidebarGlow.ZIndex = 5
    sidebarGlow.Parent = sidebar
    local sidebarGlowCorner = Instance.new("UICorner")
    sidebarGlowCorner.CornerRadius = UDim.new(1, 0)
    sidebarGlowCorner.Parent = sidebarGlow
    registerTheme(sidebarGlow, "Accent2", "BackgroundColor3")

    -- SCROLLING FRAME DI DALAM SIDEBAR
    local sidebarScroll = Instance.new("ScrollingFrame")
    sidebarScroll.Size = UDim2.fromScale(1, 1)
    sidebarScroll.BackgroundTransparency = 1
    sidebarScroll.BorderSizePixel = 0
    sidebarScroll.ScrollBarThickness = 2
    sidebarScroll.ScrollBarImageColor3 = C.Accent
    sidebarScroll.ScrollBarImageTransparency = 0.5
    sidebarScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebarScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sidebarScroll.ZIndex = 4
    sidebarScroll.Parent = sidebar

    local sidebarLayout = Instance.new("UIListLayout")
    sidebarLayout.Padding = UDim.new(0, 4)
    sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    sidebarLayout.Parent = sidebarScroll

    local sidebarPad = Instance.new("UIPadding")
    sidebarPad.PaddingTop = UDim.new(0, IS_MOBILE and 6 or 10)
    sidebarPad.PaddingBottom = UDim.new(0, IS_MOBILE and 6 or 10)
    sidebarPad.PaddingLeft = UDim.new(0, 6)
    sidebarPad.PaddingRight = UDim.new(0, 6)
    sidebarPad.Parent = sidebarScroll

    local pageHolder = Instance.new("ScrollingFrame")
    pageHolder.Size = UDim2.new(1, -(sidebarW + 10), 1, 0)
    pageHolder.Position = UDim2.new(0, sidebarW + 10, 0, 0)
    pageHolder.BackgroundTransparency = 1
    pageHolder.BorderSizePixel = 0
    pageHolder.ScrollBarThickness = 4
    pageHolder.ScrollBarImageColor3 = C.Accent
    pageHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
    pageHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pageHolder.ZIndex = 3
    pageHolder.Parent = body
    registerTheme(pageHolder, "Accent", "ScrollBarImageColor3")

    local pageHolderPad = Instance.new("UIPadding")
    pageHolderPad.PaddingTop = UDim.new(0, 4)
    pageHolderPad.PaddingBottom = UDim.new(0, 40)
    pageHolderPad.PaddingLeft = UDim.new(0, IS_MOBILE and 6 or 10)
    pageHolderPad.PaddingRight = UDim.new(0, IS_MOBILE and 6 or 10)
    pageHolderPad.Parent = pageHolder

        -- Resize handle (PC + Mobile)
do
        local resizeHandle = Instance.new("TextButton")
    local handleSize = IS_MOBILE and 32 or 22
    resizeHandle.Size = UDim2.fromOffset(handleSize, handleSize)
    resizeHandle.Position = UDim2.new(1, -handleSize, 1, -handleSize) -- ⭐ Mentok di pojok
    resizeHandle.AnchorPoint = Vector2.new(1, 1)
    resizeHandle.BackgroundTransparency = 1
    resizeHandle.Text = "" -- ⭐ Hapus teksnya
    resizeHandle.TextColor3 = Color3.fromRGB(0, 0, 0) -- ⭐ Jadiin item (transparan)
    resizeHandle.TextSize = IS_MOBILE and 22 or 17
    resizeHandle.Font = Enum.Font.GothamBold
    resizeHandle.AutoButtonColor = false
    resizeHandle.Active = false
    resizeHandle.ZIndex = 100
    resizeHandle.Parent = main
    -- (registerTheme dihapus biar gak ada warna orange)

    -- Hit target lebih gede biar gampang di-tap di HP
    local hitPad = Instance.new("TextButton")
    hitPad.AnchorPoint = Vector2.new(1, 1)
    hitPad.Size = UDim2.fromOffset(IS_MOBILE and 24 or 16, IS_MOBILE and 24 or 16)
    hitPad.Position = UDim2.new(1, 0, 1, 0) -- ⭐ Mentok 100% di pojok kanan bawah
    hitPad.BackgroundTransparency = 1
    hitPad.Text = ""
    hitPad.AutoButtonColor = false
    hitPad.Active = true
    hitPad.ZIndex = 200
    hitPad.Parent = main
    
    local resizing = false
    local resizeStart = nil
    local startSize = nil
    local resizeInput = nil

    local function isResizeInput(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch
    end

    hitPad.InputBegan:Connect(function(i)
        if not isResizeInput(i) then return end
        if resizing then return end  -- ⭐ FIX: jangan re-trigger

        resizing = true
        resizeStart = i.Position
        startSize = main.Size
        resizeInput = i
    end)

    -- ⭐ FIX: reset via global InputEnded, gak peduli End state
    UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        resizing = false
        resizeInput = nil
        resizeStart = nil
        startSize = nil
    end
end)

    UserInputService.InputChanged:Connect(function(i)
    if not resizing then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement
        and i.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    if not resizeStart or not startSize then return end

    local deltaX = i.Position.X - resizeStart.X
    local deltaY = i.Position.Y - resizeStart.Y

    local minW = IS_MOBILE and 260 or 600
    local minH = IS_MOBILE and 300 or 400
    local maxW = IS_MOBILE and (viewport.X - 8) or 1200
    local maxH = IS_MOBILE and (viewport.Y - 20) or 800

    local newX = math.clamp(startSize.X.Offset + deltaX, minW, maxW)
    local newY = math.clamp(startSize.Y.Offset + deltaY, minH, maxH)
    main.Size = UDim2.fromOffset(newX, newY)
end)
    end
        
    -- OPEN BUTTON
    local openBtn = Instance.new("TextButton")
    openBtn.Size = UDim2.fromOffset(CFG.OPEN_BTN, CFG.OPEN_BTN)
    openBtn.Position = UDim2.fromOffset(20, 20)
    openBtn.BackgroundColor3 = C.Surface
    openBtn.Text = ""
    openBtn.TextColor3 = C.Accent
    openBtn.Font = Enum.Font.GothamBold
    openBtn.TextSize = IS_MOBILE and 14 or 16
    openBtn.BorderSizePixel = 0
    openBtn.Visible = false
    openBtn.ZIndex = 400
    openBtn.Parent = screenGui
    registerTheme(openBtn, "Surface", "BackgroundColor3")
    registerTheme(openBtn, "Accent", "TextColor3")

    local openCorner = Instance.new("UICorner")
    openCorner.CornerRadius = UDim.new(0, 16)
    openCorner.Parent = openBtn

    local openGradient = Instance.new("UIGradient")
    openGradient.Rotation = 135
    openGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 35, 40)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 14)),
    })
    openGradient.Parent = openBtn

    local openStroke = Instance.new("UIStroke")
    openStroke.Color = C.Accent
    openStroke.Thickness = 2
    openStroke.Transparency = 0.3
    openStroke.Parent = openBtn

    -- MINIMIZE ICON ONLY: clearer VH + lightweight lightning effect
    local vhShadow = Instance.new("TextLabel")
    vhShadow.Name = "VH3DShadow"
    vhShadow.Size = UDim2.fromScale(1, 1)
    vhShadow.Position = UDim2.fromOffset(2, 3)
    vhShadow.BackgroundTransparency = 1
    vhShadow.Text = "VH"
    vhShadow.TextColor3 = Color3.fromRGB(0, 0, 0)
    vhShadow.TextTransparency = 0.05
    vhShadow.TextSize = IS_MOBILE and 22 or 26
    vhShadow.Font = Enum.Font.GothamBlack
    vhShadow.ZIndex = 401
    vhShadow.Parent = openBtn

    local vhDepth = Instance.new("TextLabel")
    vhDepth.Name = "VH3DDepth"
    vhDepth.Size = UDim2.fromScale(1, 1)
    vhDepth.Position = UDim2.fromOffset(1, 1)
    vhDepth.BackgroundTransparency = 1
    vhDepth.Text = "VH"
    vhDepth.TextColor3 = C.Accent
    vhDepth.TextTransparency = 0
    vhDepth.TextSize = IS_MOBILE and 22 or 26
    vhDepth.Font = Enum.Font.GothamBlack
    vhDepth.ZIndex = 402
    vhDepth.Parent = openBtn
    registerTheme(vhDepth, "Accent", "TextColor3")

    local vhFace = Instance.new("TextLabel")
    vhFace.Name = "VH3DFace"
    vhFace.Size = UDim2.fromScale(1, 1)
    vhFace.Position = UDim2.fromOffset(0, 0)
    vhFace.BackgroundTransparency = 1
    vhFace.Text = "VH"
    vhFace.TextColor3 = Color3.fromRGB(255, 255, 255)
    vhFace.TextSize = IS_MOBILE and 22 or 26
    vhFace.Font = Enum.Font.GothamBlack
    vhFace.TextStrokeColor3 = C.Accent
    vhFace.TextStrokeTransparency = 0
    vhFace.ZIndex = 403
    vhFace.Parent = openBtn
    registerTheme(vhFace, "Accent", "TextStrokeColor3")

        local lightningLoopThread = nil -- ⚡ Variabel buat nyimpen thread loop

    local function playMinimizeLightning()
        -- Matiin loop sebelumnya kalau ada
        if lightningLoopThread then
            task.cancel(lightningLoopThread)
            lightningLoopThread = nil
        end

        -- Mulai loop petir merah nyambar terus-terusan
        lightningLoopThread = task.spawn(function()
            while openBtn.Visible do
                -- 1. Efek Getar VH
                local origPos = openBtn.Position
                task.spawn(function()
                    for i = 1, 4 do
                        openBtn.Position = origPos + UDim2.fromOffset(math.random(-3, 3), math.random(-3, 3))
                        task.wait(0.03)
                    end
                    openBtn.Position = origPos
                end)

                -- 2. Efek Petir Merah
                local holder = Instance.new("Frame")
                holder.Name = "MinimizeLightning"
                holder.Size = UDim2.fromScale(1, 1)
                holder.BackgroundTransparency = 1
                holder.ClipsDescendants = true
                holder.ZIndex = 410
                holder.Parent = openBtn

                local segments = {
                    {0.46, 0.18, 18, -28},
                    {0.56, 0.39, 15, 24},
                    {0.48, 0.58, 16, -22},
                    {0.57, 0.77, 13, 26},
                }

                for _, seg in ipairs(segments) do
                    local bolt = Instance.new("Frame")
                    bolt.AnchorPoint = Vector2.new(0.5, 0.5)
                    bolt.Size = UDim2.fromOffset(2, seg[3])
                    bolt.Position = UDim2.fromScale(seg[1], seg[2])
                    bolt.Rotation = seg[4]
                    bolt.BackgroundColor3 = Color3.fromRGB(255, 30, 30) -- ⚡ MERAH
                    bolt.BorderSizePixel = 0
                    bolt.ZIndex = 411
                    bolt.Parent = holder
                    local bc = Instance.new("UICorner")
                    bc.CornerRadius = UDim.new(1, 0)
                    bc.Parent = bolt
                end

                -- 3. Kilatan Merah
                local flash = Instance.new("Frame")
                flash.Size = UDim2.fromScale(1, 1)
                flash.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                flash.BackgroundTransparency = 0.8
                flash.BorderSizePixel = 0
                flash.ZIndex = 410
                flash.Parent = holder
                local fc = Instance.new("UICorner")
                fc.CornerRadius = UDim.new(0, 16)
                fc.Parent = flash

                -- 4. Animasi Hilang
                TweenService:Create(flash, TweenInfo.new(0.15), {BackgroundTransparency = 1}):Play()
                for _, child in ipairs(holder:GetChildren()) do
                    if child:IsA("Frame") and child ~= flash then
                        TweenService:Create(child, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
                    end
                end
                
                -- Jeda sebelum nyambar lagi (acak biar natural)
                task.wait(math.random(3, 10) / 10) 
                if holder then holder:Destroy() end

                -- Jeda antar sambaran
                task.wait(math.random(5, 15) / 10)
            end
        end)
    end

    local openDrag, openDS, openSP = false, nil, nil
    openBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            openDrag = true
            openDS = i.Position
            openSP = openBtn.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if openDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - openDS
            openBtn.Position = UDim2.new(openSP.X.Scale, openSP.X.Offset + d.X, openSP.Y.Scale, openSP.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            openDrag = false
        end
    end)

    local savedSize = UDim2.fromOffset(winW, winH)

    openBtn.MouseButton1Click:Connect(function()
        openBtn.Visible = false
        main.Visible = true
        main.Size = UDim2.fromOffset(0, 0)
        TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = savedSize
        }):Play()
    end)

    minBtn.MouseButton1Click:Connect(function()
        savedSize = main.Size
        TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(0, 0)
        }):Play()
        task.delay(0.3, function()
            main.Visible = false
            openBtn.Visible = true
            playMinimizeLightning()
        end)
    end)

closeBtn.MouseButton1Click:Connect(function()
    showCloseConfirmation(screenGui, function()
        -- ── CONFIRMED: user really wants to close ──
        -- Turn off all active features so nothing keeps running
        if Shared then
            for k, v in pairs(Shared) do
                if type(k) == "string" and k:match("_Enabled$") and v == true then
                    Shared[k] = false
                end
            end
        end

        -- Stop GPU/Graphics loops
        if GFX then
            if GFX.FPSEnabled then pcall(gfx_disableFPS) end
            if GFX.HDEnabled then pcall(gfx_disableHD) end
        end

        -- Stop chat polling
        if _G.VRILZ_ChatClient then
            _G.VRILZ_ChatClient.polling = false
        end

        -- Stop presence heartbeat
        if _G.VRILZ_Presence and _G.VRILZ_Presence.Stop then
            _G.VRILZ_Presence.Stop()
        end

        -- Remove title tag above character
        if Shared then Shared.ShowTitle = false end
        if _G.VRILZ_RefreshTitle then pcall(_G.VRILZ_RefreshTitle) end

        -- Shrink & destroy GUI
        TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(0, 0)
        }):Play()
        task.delay(0.35, function()
            pcall(function() screenGui:Destroy() end)
        end)
    end, function()
        -- ── CANCELED: user clicked "Go Back" ──
        notify("✓ Cancelled — script still running", "info")
    end)
end)
    -- TAB SYSTEM
    local pages = {}
    local navs = {}

        local function registerTab(id, icon, label, isAsset)
        local tabH = CFG.TAB_H
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, tabH)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 5
        btn.Parent = sidebarScroll

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 11)
        corner.Parent = btn

        local tabStroke = Instance.new("UIStroke")
        tabStroke.Color = Color3.fromRGB(255, 126, 20)
        tabStroke.Thickness = 1
        tabStroke.Transparency = 0.82
        tabStroke.Parent = btn
        registerTheme(tabStroke, "Accent", "Color")

                       -- ⭐ LOGIKA BARU: Cek apakah pakai Asset ID (gambar) atau Emoji (text)
if isAsset then
    -- 1. Bikin wadah kotak di belakang icon
    local iconBox = Instance.new("Frame")
    iconBox.Name = "IconBox"
    if CFG.TAB_SHOW_LABEL then
        iconBox.Size = UDim2.fromOffset(26, 26)
        iconBox.Position = UDim2.fromOffset(8, (tabH - 26) / 2)
    else
        iconBox.Size = UDim2.fromOffset(28, 28)
        iconBox.Position = UDim2.new(0.5, -14, 0.5, -14)
    end
    iconBox.BackgroundColor3 = Color3.fromRGB(40, 40, 45) -- Warna kotak default (gelap)
    iconBox.BackgroundTransparency = 0.2
    iconBox.BorderSizePixel = 0
    iconBox.ZIndex = 5
    iconBox.Parent = btn
    
    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 6)
    boxCorner.Parent = iconBox

    -- ⭐ Glow stroke buat icon aktif (default transparan)
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Name = "BoxStroke"
    boxStroke.Color = Color3.fromRGB(190, 130, 255)
    boxStroke.Thickness = 1.5
    boxStroke.Transparency = 1
    boxStroke.Parent = iconBox

    -- ⭐ UIScale buat efek membesar
    local boxScale = Instance.new("UIScale")
    boxScale.Name = "BoxScale"
    boxScale.Scale = 1
    boxScale.Parent = iconBox

    -- 2. Icon di dalam kotak
    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.fromScale(0.8, 0.8)
    ic.Position = UDim2.fromScale(0.1, 0.1)
    ic.BackgroundTransparency = 1
    ic.ZIndex = 6
    ic.Parent = iconBox
    ic.ScaleType = Enum.ScaleType.Fit
    ic.ImageColor3 = Color3.fromRGB(255, 255, 255)

    local rawId = tostring(icon):gsub("%D", "")
    ic.Image = "rbxassetid://" .. rawId

            if CFG.TAB_SHOW_LABEL then
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -44, 1, 0)
                lbl.Position = UDim2.fromOffset(42, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = label
                lbl.TextColor3 = C.Muted
                lbl.TextSize = CFG.FONT_LABEL
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.ZIndex = 6
                lbl.Parent = btn
                registerTheme(lbl, "Muted", "TextColor3")
                navs[id] = {btn = btn, ic = ic, lbl = lbl, isAsset = true, box = iconBox}
            else
                navs[id] = {btn = btn, ic = ic, lbl = nil, isAsset = true, box = iconBox}
            end
        else
            -- Mode lama (Emoji / Teks)
            local ic = Instance.new("TextLabel")
            if CFG.TAB_SHOW_LABEL then
                ic.Size = UDim2.fromOffset(28, tabH)
                ic.Position = UDim2.fromOffset(10, 0)
            else
                ic.Size = UDim2.fromScale(1, 1)
                ic.Position = UDim2.fromOffset(0, 0)
            end
            ic.BackgroundTransparency = 1
            ic.Text = icon
            ic.TextSize = CFG.TAB_ICON
            ic.Font = Enum.Font.GothamBold
            ic.TextColor3 = C.Accent
            ic.ZIndex = 6
            ic.Parent = btn
            registerTheme(ic, "Accent", "TextColor3")

            if CFG.TAB_SHOW_LABEL then
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -44, 1, 0)
                lbl.Position = UDim2.fromOffset(42, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = label
                lbl.TextColor3 = C.Muted
                lbl.TextSize = CFG.FONT_LABEL
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.ZIndex = 6
                lbl.Parent = btn
                registerTheme(lbl, "Muted", "TextColor3")
                navs[id] = {btn = btn, ic = ic, lbl = lbl, isAsset = false}
            else
                navs[id] = {btn = btn, ic = ic, lbl = nil, isAsset = false}
            end
        end

                    local function switchTo()
    if not pages or not navs then return end

    -- Hide semua page, tampilkan yang aktif
    for n, p in pairs(pages) do
        if p and p.Parent then p.Visible = false end
    end
    if pages[id] and pages[id].Parent then
        pages[id].Visible = true
    end

    -- ⭐ Sembunyiin bintang/UFO/petir di tab Live Chat
    do
        local onChat = (id == "LiveChat")
        local lights = main:FindFirstChild("LightsEffectLayer")
        if lights then
            lights.Visible = (not onChat) and (Shared.LightsEffect_Enabled ~= false)
        end
        local bolt = main:FindFirstChild("LightningEffectLayer")
        if bolt then
            bolt.Visible = (not onChat) and (Shared.LightningEffect_Enabled == true)
        end
    end

    -- ═══ PALET MEWAH: CRIMSON + GOLD ═══
    local RED       = Color3.fromRGB(235, 40, 55)
    local RED_DEEP  = Color3.fromRGB(110, 10, 24)
    local RED_DARK  = Color3.fromRGB(60, 6, 14)
    local RED_GLOW  = Color3.fromRGB(255, 95, 110)
    local GOLD      = Color3.fromRGB(255, 205, 120)
    local ORANGE    = Color3.fromRGB(255, 126, 20)
    local WHITE     = Color3.new(1, 1, 1)

    local tBack = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local tSoft = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    for n, x in pairs(navs) do
        if not x or not x.btn or not x.btn.Parent then continue end
        local isActive = (n == id)

        -- ═══ BUAT EFEK SEKALI SAJA (lazy) ═══
        if not x.fx then
            local fx = {}
            x.btn.ClipsDescendants = true

            -- Gradient crimson (cuma nyala pas aktif)
            fx.grad = Instance.new("UIGradient")
            fx.grad.Rotation = 90
            fx.grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, RED),
                ColorSequenceKeypoint.new(0.5, RED_DEEP),
                ColorSequenceKeypoint.new(1, RED_DARK),
            })
            fx.grad.Enabled = false
            fx.grad.Parent = x.btn

-- ⭐ GRADIENT ORANYE MEWAH (khusus tab TIDAK aktif)
fx.gradIdle = Instance.new("UIGradient")
fx.gradIdle.Rotation = 90
fx.gradIdle.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,    Color3.fromRGB(255, 190, 70)),   -- gold-orange terang
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 150, 30)),   -- orange mewah
    ColorSequenceKeypoint.new(0.7,  Color3.fromRGB(220, 105, 10)),   -- orange tua
    ColorSequenceKeypoint.new(1,    Color3.fromRGB(160, 65, 0)),     -- bronze deep
})
fx.gradIdle.Enabled = true
fx.gradIdle.Parent = x.btn

            -- Garis emas di kiri
            fx.bar = Instance.new("Frame")
            fx.bar.AnchorPoint = Vector2.new(0, 0.5)
            fx.bar.Position = UDim2.new(0, 3, 0.5, 0)
            fx.bar.Size = UDim2.fromOffset(3, 0)
            fx.bar.BackgroundColor3 = GOLD
            fx.bar.BorderSizePixel = 0
            fx.bar.ZIndex = 8
            fx.bar.Parent = x.btn
            local bc = Instance.new("UICorner")
            bc.CornerRadius = UDim.new(1, 0)
            bc.Parent = fx.bar

            -- Glow merah di belakang icon
            fx.glow = Instance.new("Frame")
            fx.glow.AnchorPoint = Vector2.new(0.5, 0.5)
            if CFG.TAB_SHOW_LABEL then
                fx.glow.Position = UDim2.new(0, 21, 0.5, 0)
            else
                fx.glow.Position = UDim2.new(0.5, 0, 0.5, 0)
            end
            fx.glow.Size = UDim2.fromOffset(38, 38)
            fx.glow.BackgroundColor3 = RED_GLOW
            fx.glow.BackgroundTransparency = 1
            fx.glow.BorderSizePixel = 0
            fx.glow.ZIndex = 4
            fx.glow.Parent = x.btn
            local gc = Instance.new("UICorner")
            gc.CornerRadius = UDim.new(1, 0)
            gc.Parent = fx.glow

            -- Kilau (sheen) yang lewat pas tab diklik
            fx.sheen = Instance.new("Frame")
            fx.sheen.AnchorPoint = Vector2.new(0.5, 0.5)
            fx.sheen.Position = UDim2.new(-0.3, 0, 0.5, 0)
            fx.sheen.Size = UDim2.fromOffset(14, 120)
            fx.sheen.Rotation = 20
            fx.sheen.BackgroundColor3 = WHITE
            fx.sheen.BackgroundTransparency = 1
            fx.sheen.BorderSizePixel = 0
            fx.sheen.ZIndex = 9
            fx.sheen.Parent = x.btn

            x.fx = fx
        end
        local fx = x.fx

        local btnStroke = x.btn:FindFirstChildOfClass("UIStroke")
        local boxStroke = x.box and x.box:FindFirstChild("BoxStroke")
        local boxScale  = x.box and x.box:FindFirstChild("BoxScale")

        -- ═══ TOMBOL TAB ═══
fx.grad.Enabled = isActive
fx.gradIdle.Enabled = not isActive

TweenService:Create(x.btn, tSoft, {
    BackgroundColor3 = WHITE,
    BackgroundTransparency = isActive and 0.08 or 0,
}):Play()

if btnStroke then
    TweenService:Create(btnStroke, tSoft, {
        Color = isActive and GOLD or Color3.fromRGB(255, 165, 55),
        Thickness = isActive and 1.8 or 1.5,
        Transparency = isActive and 0.05 or 0.1,
    }):Play()
end

        -- Garis emas kiri
        TweenService:Create(fx.bar, tBack, {
            Size = UDim2.fromOffset(3, isActive and math.floor(CFG.TAB_H * 0.55) or 0),
        }):Play()

        -- Glow merah
        TweenService:Create(fx.glow, tSoft, {
            BackgroundTransparency = isActive and 0.62 or 1,
        }):Play()

        -- ═══ KOTAK ICON: MERAH + MEMBESAR + GLOW EMAS ═══
if x.box then
    TweenService:Create(x.box, tSoft, {
        BackgroundColor3 = isActive and RED or Color3.fromRGB(210, 100, 15),
        BackgroundTransparency = isActive and 0 or 0.05,
    }):Play()
end
        if boxScale then
            TweenService:Create(boxScale, tBack, {
                Scale = isActive and 1.22 or 1,
            }):Play()
        end
        if boxStroke then
            boxStroke.Color = GOLD
            TweenService:Create(boxStroke, tSoft, {
                Thickness = isActive and 2 or 1.5,
                Transparency = isActive and 0.05 or 1,
            }):Play()
        end

        -- Icon tetap putih
        if x.isAsset then
            x.ic.ImageColor3 = WHITE
            x.ic.ImageTransparency = 0
        else
            x.ic.TextColor3 = WHITE
        end

        -- ═══ TEKS (PC): IKUT MEMBESAR + EMAS ═══
if x.lbl then
    x.lbl.TextStrokeColor3 = isActive and RED_GLOW or Color3.fromRGB(140, 60, 0)

    -- ⭐ UIScale dari tengah biar gak geser posisi
    if not x.lblScale then
        local s = Instance.new("UIScale")
        s.Name = "LabelScale"
        s.Scale = 1
        s.Parent = x.lbl
        x.lblScale = s
    end
    TweenService:Create(x.lblScale, tBack, {
        Scale = isActive and 1.10 or 1, -- membesar 10% dari tengah
    }):Play()

    TweenService:Create(x.lbl, tSoft, {
        TextColor3 = isActive and GOLD or Color3.fromRGB(255, 225, 180),
        TextStrokeTransparency = isActive and 0.55 or 0.6,
    }):Play()
end

        -- ═══ KILAU LEWAT (cuma di tab yang baru diklik) ═══
        if isActive then
            fx.sheen.Position = UDim2.new(-0.3, 0, 0.5, 0)
            fx.sheen.BackgroundTransparency = 0.82
            TweenService:Create(fx.sheen, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(1.3, 0, 0.5, 0),
                BackgroundTransparency = 1,
            }):Play()
        end
    end
end

                btn.MouseButton1Click:Connect(function()
            local ok, err = pcall(switchTo)
            if not ok then warn("[TAB] switchTo error: " .. tostring(err)) end
        end)

        -- ⭐ FIX: pastikan _G.VRILZ_SwitchTab BENERAN table
        if type(_G.VRILZ_SwitchTab) ~= "table" then
            _G.VRILZ_SwitchTab = {}
        end
        _G.VRILZ_SwitchTab[id] = switchTo
    end

-- ===== 2-COLUMN PAGE HELPER (support header slot) =====
local function createTwoColumnPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = C.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.ScrollingEnabled = true
    page.Visible = false
    page.ZIndex = 7
    page.Parent = pageHolder

    -- ⭐ LAYOUT UTAMA VERTIKAL
    local mainLayout = Instance.new("UIListLayout")
    mainLayout.Padding = UDim.new(0, IS_MOBILE and 8 or 12)
    mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
    mainLayout.Parent = page

    -- ⭐ HEADER SLOT (full-width paling atas)
    local headerSlot = Instance.new("Frame")
    headerSlot.Name = "HeaderSlot"
    headerSlot.Size = UDim2.new(1, 0, 0, 0)
    headerSlot.AutomaticSize = Enum.AutomaticSize.Y
    headerSlot.BackgroundTransparency = 1
    headerSlot.LayoutOrder = 1
    headerSlot.ZIndex = 7
    headerSlot.Parent = page

    local headerLayout = Instance.new("UIListLayout")
    headerLayout.Padding = UDim.new(0, IS_MOBILE and 8 or 12)
    headerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    headerLayout.Parent = headerSlot

    -- Row 2 kolom (kiri | kanan)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 0)
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.BackgroundTransparency = 1
    row.LayoutOrder = 2
    row.ZIndex = 7
    row.Parent = page

    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.Padding = UDim.new(0, IS_MOBILE and 8 or 12)
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Parent = row

    -- Kolom kiri
    local leftCol = Instance.new("Frame")
    leftCol.Name = "LeftColumn"
    leftCol.Size = UDim2.new(0.5, -(IS_MOBILE and 4 or 6), 0, 0)
    leftCol.AutomaticSize = Enum.AutomaticSize.Y
    leftCol.BackgroundTransparency = 1
    leftCol.LayoutOrder = 1
    leftCol.ZIndex = 7
    leftCol.Parent = row

    local leftLayout = Instance.new("UIListLayout")
    leftLayout.Padding = UDim.new(0, IS_MOBILE and 8 or 12)
    leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
    leftLayout.Parent = leftCol

    -- Kolom kanan
    local rightCol = Instance.new("Frame")
    rightCol.Name = "RightColumn"
    rightCol.Size = UDim2.new(0.5, -(IS_MOBILE and 4 or 6), 0, 0)
    rightCol.AutomaticSize = Enum.AutomaticSize.Y
    rightCol.BackgroundTransparency = 1
    rightCol.LayoutOrder = 2
    rightCol.ZIndex = 7
    rightCol.Parent = row

    local rightLayout = Instance.new("UIListLayout")
    rightLayout.Padding = UDim.new(0, IS_MOBILE and 8 or 12)
    rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rightLayout.Parent = rightCol

    -- Sync canvas height
    local function syncCanvas()
        page.CanvasSize = UDim2.new(0, 0, 0, mainLayout.AbsoluteContentSize.Y + 120)
    end
    mainLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas)
    task.defer(syncCanvas)

    -- ⭐ RETURN 4 VALUE
    return page, leftCol, rightCol, headerSlot
end

-- TAB INFO (2 KOLOM)
do
    local infoPage, infoLeft, infoRight = createTwoColumnPage("Info")
    pages.Info = infoPage

    -- ═══ KOLOM KIRI ═══
    local infoCard, infoContent = makeCard(infoLeft, "CLIENT INFORMATION", 1)

    local avRow = Instance.new("Frame")
    avRow.Size = UDim2.new(1, 0, 0, IS_MOBILE and 60 or 70)
    avRow.BackgroundTransparency = 1
    avRow.LayoutOrder = 1
    avRow.Parent = infoContent

    local avSz = IS_MOBILE and 50 or 60
    local avatarGlow = Instance.new("Frame")
    avatarGlow.Size = UDim2.fromOffset(avSz + 8, avSz + 8)
    avatarGlow.Position = UDim2.fromOffset(-4, 1)
    avatarGlow.BackgroundColor3 = C.Accent
    avatarGlow.BackgroundTransparency = 0.84
    avatarGlow.BorderSizePixel = 0
    avatarGlow.ZIndex = 2
    avatarGlow.Parent = avRow
    local avatarGlowCorner = Instance.new("UICorner")
    avatarGlowCorner.CornerRadius = UDim.new(1, 0)
    avatarGlowCorner.Parent = avatarGlow
    registerTheme(avatarGlow, "Accent", "BackgroundColor3")

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.fromOffset(avSz, avSz)
    avatar.Position = UDim2.fromOffset(0, 5)
    avatar.BackgroundColor3 = C.Surface3
    avatar.BorderSizePixel = 0
    avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
    avatar.ZIndex = 3
    avatar.Parent = avRow

    local avCorner = Instance.new("UICorner")
    avCorner.CornerRadius = UDim.new(1, 0)
    avCorner.Parent = avatar

    local avStroke = Instance.new("UIStroke")
    avStroke.Color = C.Accent
    avStroke.Thickness = 2.5
    avStroke.Parent = avatar
    registerTheme(avStroke, "Accent", "Color")

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -(avSz + 15), 0, 22)
    nameLbl.Position = UDim2.fromOffset(avSz + 15, IS_MOBILE and 10 or 12)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = LocalPlayer.DisplayName
    nameLbl.TextColor3 = C.Text
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = IS_MOBILE and 13 or 15
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.ZIndex = 3
    nameLbl.Parent = avRow
    registerTheme(nameLbl, "Text", "TextColor3")

    local userLbl = Instance.new("TextLabel")
    userLbl.Size = UDim2.new(1, -(avSz + 15), 0, 16)
    userLbl.Position = UDim2.fromOffset(avSz + 15, IS_MOBILE and 30 or 34)
    userLbl.BackgroundTransparency = 1
    userLbl.Text = "@" .. LocalPlayer.Name
    userLbl.TextColor3 = C.Muted
    userLbl.Font = Enum.Font.GothamSemibold
    userLbl.TextSize = IS_MOBILE and 10 or 11
    userLbl.TextXAlignment = Enum.TextXAlignment.Left
    userLbl.TextTruncate = Enum.TextTruncate.AtEnd
    userLbl.ZIndex = 3
    userLbl.Parent = avRow
    registerTheme(userLbl, "Muted", "TextColor3")

    local sessionLbl = Instance.new("TextLabel")
    sessionLbl.Size = UDim2.new(1, 0, 0, 20)
    sessionLbl.BackgroundTransparency = 1
    sessionLbl.Text = "Session: 00:00"
    sessionLbl.TextColor3 = C.Accent2
    sessionLbl.Font = Enum.Font.GothamBold
    sessionLbl.TextSize = CFG.FONT_LABEL
    sessionLbl.TextXAlignment = Enum.TextXAlignment.Left
    sessionLbl.LayoutOrder = 2
    sessionLbl.ZIndex = 3
    sessionLbl.Parent = infoContent
    registerTheme(sessionLbl, "Accent2", "TextColor3")

    local keyTypeLbl = Instance.new("TextLabel")
    keyTypeLbl.Size = UDim2.new(1, 0, 0, 20)
    keyTypeLbl.BackgroundTransparency = 1
    keyTypeLbl.Text = "Key Type: " .. tostring(Shared.KeyType or "UNKNOWN")
    keyTypeLbl.TextColor3 = C.Text
    keyTypeLbl.Font = Enum.Font.GothamBold
    keyTypeLbl.TextSize = CFG.FONT_LABEL
    keyTypeLbl.TextXAlignment = Enum.TextXAlignment.Left
    keyTypeLbl.LayoutOrder = 3
    keyTypeLbl.ZIndex = 3
    keyTypeLbl.Parent = infoContent
    registerTheme(keyTypeLbl, "Text", "TextColor3")

    local keyExpiryLbl = Instance.new("TextLabel")
    keyExpiryLbl.Size = UDim2.new(1, 0, 0, 20)
    keyExpiryLbl.BackgroundTransparency = 1
    keyExpiryLbl.TextColor3 = C.Muted
    keyExpiryLbl.Font = Enum.Font.GothamSemibold
    keyExpiryLbl.TextSize = CFG.FONT_LABEL
    keyExpiryLbl.TextXAlignment = Enum.TextXAlignment.Left
    keyExpiryLbl.LayoutOrder = 4
    keyExpiryLbl.ZIndex = 3
    keyExpiryLbl.Parent = infoContent
    registerTheme(keyExpiryLbl, "Muted", "TextColor3")

    local function refreshKeyInfo()
        local keyType = tostring(Shared.KeyType or "UNKNOWN"):upper()
        local expiresAt = tonumber(Shared.KeyExpiresAt or 0) or 0
        local isAccount = Shared.LoginMode == "ACCOUNT"
        if isAccount then
            keyTypeLbl.Size = UDim2.new(1, 0, 0, 38)
            keyTypeLbl.Text = "Account: " .. tostring(Shared.AccountName or "-") .. "\nTier: " .. keyType
        else
            keyTypeLbl.Size = UDim2.new(1, 0, 0, 20)
            keyTypeLbl.Text = "Key Type: " .. keyType
        end
        if expiresAt > 0 then
            local secondsLeft = math.max(0, math.floor(expiresAt / 1000 - os.time()))
            local days = math.floor(secondsLeft / 86400)
            local hours = math.floor((secondsLeft % 86400) / 3600)
            local mins = math.floor((secondsLeft % 3600) / 60)
            local expiryText = os.date("%d/%m/%Y %H:%M:%S", math.floor(expiresAt / 1000))
            keyExpiryLbl.Text = string.format("Expired: %s\nRemaining: %dd %02dh %02dm", expiryText, days, hours, mins)
            if secondsLeft <= 0 then
                keyExpiryLbl.Text = isAccount and "Expired: BALANCE EXPIRED" or "Expired: KEY EXPIRED"
                keyExpiryLbl.TextColor3 = C.Error
            else
                keyExpiryLbl.TextColor3 = C.Muted
            end
        else
            keyExpiryLbl.Text = "Expired: -"
        end
    end
    refreshKeyInfo()

    local sessionStart = os.clock()
    task.spawn(function()
        while sessionLbl.Parent do
            task.wait(1)
            local elapsed = math.floor(os.clock() - sessionStart)
            local m = math.floor(elapsed / 60)
            local s = elapsed % 60
            sessionLbl.Text = string.format("Session: %02d:%02d", m, s)
        end
    end)

    -- ⭐ Card update info (kiri bawah)
    local updateCard, updateContent = makeCard(infoLeft, "📢 UPDATE INFORMATION", 2)

    local infoLines = {
        "Version        : 1.4",
        "Last Update    : 02 Nov 2026",
        "Status         : Online ✅",
        "Changelog      : Fast Reel, Auto Tp, Auto Summit",
        "                  Webhook, Good Mode, Crash Exploit",
    }
    for i, line in ipairs(infoLines) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 14)
        lbl.BackgroundTransparency = 1
        lbl.Text = line
        lbl.TextColor3 = C.Muted
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = CFG.FONT_MUTED
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextWrapped = true
        lbl.LayoutOrder = i
        lbl.ZIndex = 3
        lbl.Parent = updateContent
        registerTheme(lbl, "Muted", "TextColor3")
    end

    -- ═══ KOLOM KANAN ═══
    local explCard, explContent = makeCard(infoRight, "🎮 EXPLOIT SUPPORT", 1)

    local explLines = {
    "✅ Delta       ✅ Fluxus",
    "✅ Xeno        ✅ Codex",
    "✅ Solara      ✅ Wave",
    "✅ Madium      ✅ Real",
    "✅ Potasium    ✅ AWP",
    "✅ Hydrogen    ✅ Velocity",
    "✅ Wave        ✅ Swift",
    "✅ Trigon      ✅ Cryptic",
    "✅ Arceus      ✅ Nihon",
}
    for i, line in ipairs(explLines) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 14)
        lbl.BackgroundTransparency = 1
        lbl.Text = line
        lbl.TextColor3 = C.Muted
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = CFG.FONT_MUTED
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = i
        lbl.ZIndex = 3
        lbl.Parent = explContent
        registerTheme(lbl, "Muted", "TextColor3")
    end

    -- ⭐ Discord card (kanan bawah)
    local discordCard, discordContent = makeCard(infoRight, "💬 JOIN DISCORD", 2)
    local DISCORD_LINK = "https://discord.gg/psWhrYWbq"

    local discordLinkLbl = Instance.new("TextLabel")
    discordLinkLbl.Size = UDim2.new(1, 0, 0, 18)
    discordLinkLbl.BackgroundTransparency = 1
    discordLinkLbl.Text = "discord.gg/psWhrYWbq"
    discordLinkLbl.TextColor3 = C.Accent
    discordLinkLbl.Font = Enum.Font.GothamBold
    discordLinkLbl.TextSize = CFG.FONT_LABEL
    discordLinkLbl.TextXAlignment = Enum.TextXAlignment.Center
    discordLinkLbl.LayoutOrder = 1
    discordLinkLbl.ZIndex = 3
    discordLinkLbl.Parent = discordContent
    registerTheme(discordLinkLbl, "Accent", "TextColor3")

    local discordBtn = Instance.new("TextButton")
    discordBtn.Size = UDim2.new(1, 0, 0, 32)
    discordBtn.BackgroundColor3 = C.Accent
    discordBtn.Text = "[ CLICK TO JOIN ]"
    discordBtn.TextColor3 = Color3.new(1, 1, 1)
    discordBtn.Font = Enum.Font.GothamBold
    discordBtn.TextSize = CFG.FONT_LABEL
    discordBtn.AutoButtonColor = false
    discordBtn.LayoutOrder = 2
    discordBtn.ZIndex = 3
    discordBtn.Parent = discordContent
    registerTheme(discordBtn, "Accent", "BackgroundColor3")

    local discordBtnCorner = Instance.new("UICorner")
    discordBtnCorner.CornerRadius = UDim.new(0, 8)
    discordBtnCorner.Parent = discordBtn

        local discordResetThread = nil

    discordBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_LINK) end)

        -- Ubah teks tombol jadi COPIED!
        discordBtn.Text = "[ COPIED! ]"

        -- Kalau spam klik → reset timer dulu, biar 3 detik dihitung dari klik terakhir
        if discordResetThread then
            task.cancel(discordResetThread)
            discordResetThread = nil
        end

        -- 3 detik lagi balik ke CLICK TO JOIN
        discordResetThread = task.delay(3, function()
            if discordBtn and discordBtn.Parent then
                discordBtn.Text = "[ CLICK TO JOIN ]"
            end
            discordResetThread = nil
        end)
    end)
end

-- ============================================================
-- 🏔 AUTO SUMMIT TAB — kiri: kontrol | kanan: speed mode + status
-- ============================================================
do
    local summitPage, summitLeft, summitRight = createTwoColumnPage("AutoSummit")
    pages.AutoSummit = summitPage

    local summitCard, summitContent = makeCard(summitLeft, "🏔 Auto Summit", 1)
    local cpCard, cpContent = makeCard(summitLeft, "📍 Start CP", 2)
    local speedCard, speedContent = makeCard(summitRight, "⚡ Speed Mode", 1)
    local statCard, statContent = makeCard(summitRight, "📊 Live Status", 2)

    -- helper: teks
    local function text(parent, order, value, colorKey, size, height)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, height or 16)
        l.BackgroundTransparency = 1
        l.Text = value
        l.TextColor3 = C[colorKey]
        l.Font = Enum.Font.GothamBold
        l.TextSize = size or CFG.FONT_MUTED
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.LayoutOrder = order
        l.ZIndex = 3
        l.Parent = parent
        registerTheme(l, colorKey, "TextColor3")
        return l
    end

    -- helper: wadah supaya urutan toggle / dropdown rapi
    local function slot(parent, order, height)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, height)
        f.BackgroundTransparency = 1
        f.LayoutOrder = order
        f.ZIndex = 3
        f.Parent = parent
        return f
    end

    -- helper: kotak berbingkai
    local function box(parent, order, height)
        local f = slot(parent, order, height)
        f.BackgroundColor3 = C.Surface3
        f.BackgroundTransparency = 0.5
        f.BorderSizePixel = 0
        registerTheme(f, "Surface3", "BackgroundColor3")
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 9)
        c.Parent = f
        local s = Instance.new("UIStroke")
        s.Color = C.Accent
        s.Thickness = 1
        s.Transparency = 0.5
        s.Parent = f
        registerTheme(s, "Accent", "Color")
        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, 10)
        p.PaddingRight = UDim.new(0, 10)
        p.Parent = f
        return f
    end

    -- ═══ KIRI: Current CP + toggle ═══
    local cpCurrentLabel = text(box(summitContent, 1, 34), 1, "📍 Current CP: --", "Accent", CFG.FONT_MED, 34)

    makeToggle(slot(summitContent, 2, CFG.TOGGLE_H), "Enable Auto Summit (ALL)", false, function(v)
        Shared.AutoSummit_Enabled = v
        if v then
            notify("🏔 Auto Summit: ON", "success")
        else
            notify("🏔 Auto Summit: OFF", "info")
        end
    end, "AutoSummit_Enabled")

    makeToggle(slot(summitContent, 3, CFG.TOGGLE_H), "Solo Mode (Clone @ CP1)", false, function(v)
        if v and Shared.AutoSummit_Enabled then
            Shared.SoloSummit_Enabled = false
            notify("⚠ Disable Auto Summit first!", "error")
            return
        end
        Shared.SoloSummit_Enabled = v
        if v then Shared.AutoSummit_Enabled = false end
        notify("🏔 Solo Mode: " .. (v and "ON" or "OFF"), v and "success" or "info")
    end, "SoloSummit_Enabled")

    task.spawn(function()
        while summitContent.Parent do
            task.wait(0.3)
            if _G.VRILZ_LockToggleByKey then
                _G.VRILZ_LockToggleByKey("AutoSummit_Enabled", Shared.SoloSummit_Enabled == true,
                    "Disable Solo Mode first")
                _G.VRILZ_LockToggleByKey("SoloSummit_Enabled", Shared.AutoSummit_Enabled == true,
                    "Disable Auto Summit first")
            end
        end
    end)

    -- ═══ KIRI: Start CP ═══
    text(cpContent, 1, "Start CP (override):", "Muted")

    local savedCP = 1
    if readfile and isfile then
        local ok, exists = pcall(isfile, "vrilz_summit_cp.txt")
        if ok and exists then
            local okRead, content = pcall(readfile, "vrilz_summit_cp.txt")
            local num = okRead and tonumber(content)
            if num and num >= 1 and num <= 20 then savedCP = num end
        end
    end
    Shared.AutoSummit_StartCP = savedCP

    local cpItems = {}
    for i = 1, 20 do cpItems[i] = "CP " .. i end

    local cpDropdown = makeDropdownGlobal(cpContent, cpItems, "CP " .. savedCP, function(selected)
        local num = tonumber(selected:match("%d+")) or 1
        Shared.AutoSummit_StartCP = num
        if writefile then pcall(writefile, "vrilz_summit_cp.txt", tostring(num)) end
        notify("🏔 Start CP: " .. selected, "info")
    end)
    cpDropdown.LayoutOrder = 2

    -- ═══ KANAN: Speed Mode ═══
    local MODES = { "Low", "Medium", "High" }

    local function speedPicker(order, title, sharedKey, studs)
        Shared[sharedKey] = Shared[sharedKey] or "Low"
        text(speedContent, order, title, "Text", CFG.FONT_LABEL, 18)
        local holder = slot(speedContent, order + 1, CFG.DROPDOWN_H)
        local info
        makeDropdownGlobal(holder, MODES, Shared[sharedKey], function(selected)
            Shared[sharedKey] = selected
            info.Text = studs[selected] .. " studs per step"
            notify("⚡ " .. title .. ": " .. selected .. " (" .. studs[selected] .. " studs)", "success")
        end)
        info = text(speedContent, order + 2, studs[Shared[sharedKey]] .. " studs per step", "Muted", CFG.FONT_SMALL, 14)
    end

    -- angka studs di sini cuma tampilan; yang dipakai ada di features (SummitCfg)
    speedPicker(1, "Summit Mode", "AutoSummit_SpeedMode", { Low = 40, Medium = 60, High = 80 })
    speedPicker(4, "Solo Mode", "SoloSummit_SpeedMode", { Low = 60, Medium = 80, High = 100 })

    -- ═══ KANAN: Live Status ═══
    local autoLbl = text(box(statContent, 1, 30), 1, "Auto: Idle", "Text", CFG.FONT_SMALL, 30)
    local soloLbl = text(box(statContent, 2, 30), 1, "Solo: Idle", "Text", CFG.FONT_SMALL, 30)
    local countLbl = text(statContent, 3, "⭐ Total summit: 0", "Accent2", CFG.FONT_LABEL, 18)

    -- ═══ AUTO-UPDATE: current CP, dropdown, status ═══
    task.spawn(function()
        local lastCP = -1
        while summitContent.Parent do
            task.wait(0.5)
            local ls = game.Players.LocalPlayer:FindFirstChild("leaderstats")
            local stat = ls and ls:FindFirstChild("Checkpoint")
            if stat then
                local cpNum = tonumber(stat.Value) or 1
                if cpNum ~= lastCP then
                    lastCP = cpNum
                    cpCurrentLabel.Text = "📍 Current CP: " .. cpNum
                    Shared.AutoSummit_StartCP = cpNum
                    if _G.VRILZ_UpdateSummitDropdown then
                        pcall(_G.VRILZ_UpdateSummitDropdown, cpNum)
                    end
                end
            else
                cpCurrentLabel.Text = "📍 Current CP: --"
            end

            local auto, solo = _G.VRILZ_SummitState, _G.VRILZ_SoloState
            autoLbl.Text = "Auto: " .. ((auto and auto.enabled) and tostring(auto.status) or "OFF")
            soloLbl.Text = "Solo: " .. ((solo and solo.enabled) and tostring(solo.status) or "OFF")
            countLbl.Text = "⭐ Total summit: " .. (((auto and auto.summitCount) or 0) + ((solo and solo.summitCount) or 0))
        end
    end)

    _G.VRILZ_UpdateSummitDropdown = function(num)
        if cpDropdown then
            local lbl = cpDropdown:FindFirstChildOfClass("TextLabel")
            if lbl then lbl.Text = "CP " .. tostring(num) end
        end
    end
end

-- ============================================================
-- 🎣 AUTO FISH TAB
-- ============================================================
do
    local fishPage, fishLeft, fishRight = createTwoColumnPage("AutoFish")
    pages.AutoFish = fishPage

    -- ═══════════════════════════════════════════
    -- KIRI: card Auto Fish (toggle AutoFish)
    -- ═══════════════════════════════════════════
    local fishCard, fishContent = makeCard(fishLeft, "Auto Fish", 1)

    local fishStatusLbl = Instance.new("TextLabel")
    fishStatusLbl.Size = UDim2.new(1, 0, 0, 16)
    fishStatusLbl.BackgroundTransparency = 1
    fishStatusLbl.Text = "Status: Idle"
    fishStatusLbl.TextColor3 = C.Muted
    fishStatusLbl.Font = Enum.Font.GothamSemibold
    fishStatusLbl.TextSize = CFG.FONT_MUTED
    fishStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
    fishStatusLbl.LayoutOrder = 2
    fishStatusLbl.ZIndex = 3
    fishStatusLbl.Parent = fishContent
    registerTheme(fishStatusLbl, "Muted", "TextColor3")

    task.spawn(function()
        while fishStatusLbl.Parent do
            task.wait(0.5)
            local FS = _G.VRILZ_FishState
            if FS then
                local stats = FS.stats or {}
                if FS.enabled then
                    fishStatusLbl.Text = string.format("%s | Cast:%d Caught:%d",
                        FS.status or "Running", stats.cast or 0, stats.caught or 0)
                    fishStatusLbl.TextColor3 = Color3.fromRGB(80, 220, 140)
                else
                    fishStatusLbl.Text = "Status: OFF"
                    fishStatusLbl.TextColor3 = C.Muted
                end
            else
                fishStatusLbl.Text = "Status: ❌ Fish not ready"
                fishStatusLbl.TextColor3 = Color3.fromRGB(255, 90, 100)
            end
        end
    end)

    makeToggle(fishContent, "Enable Auto Fish (ALL)", false, function(v)
        if v then
            notify("🎣 Auto Fish: ON", "success")
        else
            notify("🎣 Auto Fish: OFF", "info")
        end
    end, "AutoFish_Enabled")

    -- ═══════════════════════════════════════════
    -- KANAN: card AUTO TURBO (premium / locked)
    -- ═══════════════════════════════════════════
    local turboCard, turboContent = makeCard(fishRight, "⚡ Auto Turbo", 1)

    local function _isPremUser()
        if _G.VRILZ_IsOwner(LocalPlayer.UserId) then return true end
        if Shared and Shared.KeyType then
            local kt = tostring(Shared.KeyType):upper()
            return kt == "PREMIUM" or kt == "OWNER" or kt == "VIP"
        end
        return false
    end

    local turboContainer = Instance.new("Frame")
    turboContainer.Size = UDim2.new(1, 0, 0, 0)
    turboContainer.AutomaticSize = Enum.AutomaticSize.Y
    turboContainer.BackgroundTransparency = 1
    turboContainer.ZIndex = 3
    turboContainer.Parent = turboContent

    local turboLayout = Instance.new("UIListLayout", turboContainer)
    turboLayout.Padding = UDim.new(0, CFG.CARD_GAP)
    turboLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local SPEED_MIN = 0
    local SPEED_MAX = 0.5
    local SPEED_DEFAULT = 0.1

    local function _clampSpeed(v)
        v = tonumber(v) or SPEED_DEFAULT
        if v < SPEED_MIN then v = SPEED_MIN end
        if v > SPEED_MAX then v = SPEED_MAX end
        return v
    end

    local function _getSpeed()
        local s = Shared and Shared.AutoFish_Speed
        if type(s) ~= "number" then
            if Shared then Shared.AutoFish_Speed = SPEED_DEFAULT end
            s = SPEED_DEFAULT
        end
        return _clampSpeed(s)
    end

    local function rebuildTurbo()
        for _, c in ipairs(turboContainer:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end

        if _isPremUser() then
            -- ⭐ Toggle Turbo
            makeToggle(turboContainer, "⚡ Enable Turbo Mode", false, function(v)
                if v then
                    notify("⚡ Turbo: ON", "success")
                else
                    local lastPreset = (Shared and Shared.AutoFish_PresetName) or "Turbo"
                    notify("⚡ Turbo: OFF (preset " .. lastPreset .. " saved)", "info")
                end
            end, "AutoFish_Turbo")

                        -- ⭐ Dropdown preset speed (GANTI input manual)
            local presetHolder = Instance.new("Frame")
            presetHolder.Size = UDim2.new(1, 0, 0, CFG.DROPDOWN_H)
            presetHolder.BackgroundTransparency = 1
            presetHolder.LayoutOrder = 2
            presetHolder.ZIndex = 3
            presetHolder.Parent = turboContainer

            -- ⭐ Ikon preset (Lucide) ditanam di script: tidak perlu download / upload apa pun
            local PRESET_ICONS = {}
            do
                local DATA = {
                Slow     = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAABmJLR0QA/wD/AP+gvaeTAAAEXElEQVR4nO2ZS6hVVRiAv//6qlSIaiCVWYlBg572nIiFDSoxIiyIDJJwEpRQIERFQeUkw7BJBWENggZ6swyMoiSj6GVIhaaYJL20LG9qUer9Gux7bbfvWvfuezzeo7i/0Tlr///6H3uvtf61FjQ0NDQ0NDQ0NDQ0NByHRLs7VKcCM4DpwHnAmcApwNg+kV3ADmArsAH4EPg0Ig6225cRQ52mPqFutjV+U19SZ6ltfylHDPUq9U21t8XAU2xU71JHdzq+LOpk9dU2B17lK/XaTsc6gL6303MEAy/Tqz6vju903KgT1C9aDORPi3G+u0X93eqMIxFXrQlHnQhsAk6vIb4XWAO8C3wCbImIP0p9jQOmAJdQrBazgbNq9HsQmBkRH9TxuW2oE9WParylr9X56knD7D/Ua9Ruh55T9qnTj1SsKedGq2/V/EzXqJNbtDNGfVTdX8POTvXcdseac2xJzeD76VEXOIy1XL1U3TBMO186zC8tR9ZR9QZg9WAyg7AeeJqi4ssxBrgDuA0Y1YKN1cAzgzzfCWyMiP2DdZIMTp0AbKQoY1PsA0ZiaeoFDvBfGT1c9gIrgcURsSkl0JVRfJB88EuBqcCKFp2qyxZgJnAjRRJaYQJwJ7BBXVhLQ51ksW6nWGepRFXnqjuGOX6H4oDF3HNiyc6iNvX9SJ0ELM4o/2Wx06vKn2a9ZbIOe9SrEza61F/a0H+vOqvcd1fF0Fjg7kxulkTE1kT778CpQ2a2HuOBf6qNEdEL3NOG/gN4qtpwCPUm4LWEYg9wdkTsrj5Q5wEvJ3QElgO5WXgOMCnR/kZEzEkpqG8DsxKPNgNrS//H9Mnl6pLLI+KzlIHlmU8nudyoo8yfAazKGO/XnTfIZ5qs9iwqxhS7rGyf1fHqxxn5+3NO/ZBRuKxdQVSS901G//WMTqjbMzpXJORvy8gu65fpKglPIb3Z+Qn4PBUA8FAmvtURMUCnTN8R2OOZx7NTCYwIKQqgFAMmzzqUJ8ELMzLr+gxXuZ3izK+KwGM17b9Csd5XCSC3ZL2fab/of04UxdwDGdlt/T/K42bAEtfHOepzCQdvzchvBxZoKmdJvgemJdrnqCuAXyvtJ2f6ub7k51jgOuCMjOza/h+HVgF1KXBfDYePddZHxKHhVR4CV3bAmZGml8qwKCdg4sj60hEejoj3yg3lBPw8ws6MJH8D90bEk9UH5QSkytxjnR7gReCCiFiWEqhz+bCI4oCjTDfFVrPMXuDm4XpYYiHF1rdd9n8ENkfEoFvpOglYHxHvlBvUVH2/vyo3HNS5nbCfOxA5bmgS0GkHOk15DujNyKxUqxNJqhw93Pv9nP3uxJhvm/1yAr7LyNQtkLYNLTIoOfvV2b6t9stDYBXFTq5Vug9D92iwD+oLmQOEodhmcYF6TNtHHaeubMH4+YdtvEP2B9wMWdzr3QLMBy4GTkjo9QLfUnx2z0bEnlYdONrsNzQ0NDQ0NDQ0NDQ0HBf8C9hFshcMQXjwAAAAAElFTkSuQmCC",
                Normal   = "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",
                Fast     = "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",
                Turbo    = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAABmJLR0QA/wD/AP+gvaeTAAAD60lEQVR4nO2bT4hVVRzHv2cycGKIJoiIBqeoLGhVEUJlErSpRehAMgQucisTuNe0tS6VNraNAm1T4CIhwcVAUkRGMVCGyCgUJqSopc2nxT0PbnF/95577znvvnudz27eO7/f+X3OufPOuf+kde5uXNcF5AGmJL0qaaukOUl/SvpW0hfOuWtd1pYc4CXgHMVcBd4DJmrCogEsAH8Z8nk+GtwgePm/A+RHLHVdczQayAP8Acx0XXtrGsqP2BmrjqlYieoALEj6RNK9RpNfJe2Q9Lnx/XMp6hoLATN/HpjPtS3iSKx6xnoEBM78a865C/7vN412l2LXlpw6M+/bbyRb/4vY2qVLbQLkLwCPF8QUsQrc05VLbZrI+7jjRvtDXXg0ooX8/cANI6YfK0BTeR+724j5adwejWgj7+NPGXH7xunRiAjyjwB3jNinxulSm7byPsdeI3Z5XB6NiCHv85w14if3LDCi/JNG/G3g4XG41CaWvM910MhxMrVHI2LK+3wrRp5dqRw2NA2k/olNVb4XJW0u+GpN0nXg9YoUq5JWnHNrIf21ImDm/3NiE5jzg5J8oVwG9gPTqdyTyPu8RyMMwIhzwFxv5H3uPREHAOB7Yh4JKeV9/lngt8iDEGfrDGxPKZ/r5+XIg7BKdrfJpPImA9n++ztJ9xlNav3aB/Q3K+kdSc9KCr3wMSNpp4pXtWeccyttCvo09czHoKTObW2SzgC3eiA/D1wy6nyhTeItRtKLEyZ/3qjzBhUrQdVlcesW1JlY//Nt8JPwlSRru33COXezLEfVVviy8fnbgCSF3rNfk/SjpI+dc1cCY0oJkL8m6f22nUyRbS9j8TvwSquiVHnYQ7Zkv9W2n1Fn+yMOwGgQHkwsvxBF3nc4TbatjMmeXsjnOp6LPAhHeyOfK2Aa2Ie93tbhYM2+k8nXft6G7Bmdzcqe4iqLn5F0QsVL7Rbn3NeB/VX92t+WtOic+ywk39gAdhmz9TOBDzoBm4BfSmb+DrCY2qURwMk2h3/f5R8iu5RdxNMB8f2VlyRgySj8bEBsv+UlCVg2it9bETcI+SeAtYLi/wEeLYnrv7xUunX+siRmGPKSBPxgSLxrtB+U/POGxE3ggYL2w5GXJOCwIXK8oO3g5KfILpUVsfC/tsOSlyRgmyFzFdiYazdPl2d1qQAOGELHcm2GKS9JwIeG1Hb//UTKN34+oIDrxue7gQ2SDkl6zGgzmae0dQAWS2a3jP4e9nnI7iJZT3cPW34E2attd6e8lF0uA44FyN8CdnRdbxL8ICwBVwz5b8geiJoIkr2ESPZq2xvKXnCalXRR0mlJy845UvW7zjr1+BcLT9xZyW0hhwAAAABJRU5ErkJggg==",
                Insane   = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAABmJLR0QA/wD/AP+gvaeTAAAE/0lEQVR4nO2bXYxdUxTH/3umPjqVtsOUoqUMHlqlQyIt0ZaaaQQNEp40UYIgaUQkJI1MPNHEgxfVTBAPPoImjTEhoaK+XiaqPJhWPzJTlJKpSsOUzsfPw7lXx8xd+5x9z8dt4/6SSe7s2Wuv/1r7nHv2XmePVKdOnTp1igWYAnQCA6WfTqCx1roKAWgGtjCZzlpryx3gLOCbCsED7K+1vlwBWoBvjeDLLChaV0MRToCpknokzY/peksBcooHeClm5stsr7XWzAFuTRh8mUW11pwZwFTg+8AEdNVad2YAaz2BfmS0HwFm11p7JgA7jCA/BE4BfjL+/lyttacGmG8EdxS4uNRnndHn73KfExbgfiO4TeP6zAQOGf0+AFzeOvNcB1xktL9X/uCc+13Ss0a/dkn3ZS2qMICNxsx2TOjXBOwz+v4JLMxTZ55XwFGjvWn8L865IUlrPX03Ay1ZChtPngn42Wi/fGKDc+4dSW8a/VslvQtMy0pYIQA3GZf1V0b/ZqLagMVW4LSi46gaYAbR46wSSwybq4C/PEnoBc4sOpaqAXqMQLo9NncBY54k9ANxu8rjA2CVEcQYcIXH7nFPAgAOAouLjKUqgAbs5fCmGNvOmCQcPlGSsNoIYAQ4P8b2Ufy3w28c77cD0AjsNgJ4MoH9ncCQJwl7gdOLiKVqgAcN8b0J7a8uzbZFNwXsG8YLaiSgrg9Mp/LjbQRosuwmjNEWk4R7soswXsz6CgK8dX3gU0P4pQF+ryEqmFRikCJuBWAxMFpBQH+M3SuG8OWB/tdYlwCwPlVwCQV8YTgfAsy9BfC6Ybe0Cg1vGWMdBmaki9Dv+DpP9gGuN+xOBQ4YNq1V6Di7FGwlHkofqe34tZgE9AGzJtg0YNcGfqXKb2/gaWPMT7KJdrLDkz1ZH89+oqXsSuBu4HNP3w0p9Myh8nfRMDA9y9jLDpckCD6Ef4ujKTRZyV2RdIyQgsikQkZKnnHO7U45hnW5J14ehyRgXkDfOLolPZXBODuM9nOTDhCSAOvx8qKkPwLG6ZJ0h3NuNMDGYtBoT/wdEJIA69v6bUkLJb0qadhj3ytppXPuAeecVTANhbQDTAnoa83yTOfcgKTVwCOSOiQtkDRL0pCkXZI+ds7tTCPUoNloT3xFhiTggNE+r/zBOXdQ0hsBY6blQqPdqkhPIuQW2Gu0twWMkTWW7z2ZewIuMJ65v+DZA+QF0VG7QUPTnLyc/mA4XJ6LQ7+WDkPLQMg4oTP3vtH+cOA4WWBtenpy8wisMLI+ClyWm+PJOtqwi6XX5um4AdhlON5KAXW5kgarJtGXuwbsgw8Aj+XqXN5TJQBr8vZf3hZbV8EwcHOOvm+j8hYYohcwIeuaVEJu9MzCEWBVDj5vx35xOgbckLXPOEEve5IwAjxBBusDont+nWfmATZmEVOosGnYJ7/LfAZUXUcAFuGvKAFsIzqLXDzAediLozKjwGagnQT/FEH00qWjZOObdYheyiTe+1ci9SMDuETSFklzE3QfVFTF2SZpn47t51sUbaqulLRM0hkJxhqQ1O6cy37dHwowF9geM1tZ8iVwTq3j/g9Ex926cg58DHiBWt3zSSC6f7/LIfidFP2oqxbgJOBe7NMhIfQRvQ8sZpGTJYADlgEb8B+Bm0g/8DywlJzX9sUdKlD0NkdRFadV0mwdq+kdUlRy2yPpa+fcj0XqqvN/5h9pKh5/8dIMqwAAAABJRU5ErkJggg==",
                Extreme  = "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",
                Godmode  = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAABmJLR0QA/wD/AP+gvaeTAAAE5ElEQVR4nO2aSWxVVRjH/4dKnRIpgxYSTAyCJQqOATaa1KKyBhMXomJiNJKI7liggrGLqgkLTEjYqahx2EgMLnBIVNrEjQsHiNViTRjEUEsUC5TS/lzc+/Tl9Xznnvtm0vdL3ua9b/h/55x7pvukFi1atGhRX4BlwFvAcPp5E1jaaF11AVgF/M10/gLuarS+mgK0AT96ii/wA9DWaJ01A9gUKL7ApkbrrAlAe/q8ZzEMtDdab9UBnokovsCWeulyHqHXSHpI0nJJI5I+cs4NVpIEuFrSkKSFkS5/SLrROTdWYd7lkjZImi/psKQPnXNnQg6rgRMlvXEReAGY1lg5hGwzevpi+vGxrYJ8DnjeE/sEsMpy6gBOBoblXuDyMsTMBU4bMd9IPz5OA3PLyNdOssew+B2Y43PcHHAq8BUwP6egPiPWeeCG9HPesOnLmWse8GVEHU/7nHdHOAIMAssiBS0Cxow4u4rsdhk2Y8CiyFxLgZ8ia3jdF+DlSGeAEeCeCFFWo54BOovsOtPvfOyOyHM3cCqH/pd8QXpyBIBk2G4MiFoCjBu+vR77XsP2ArAkkOdh7EfIoscXqB27FyymgFfwrBDA24aPd3ID5pCMLB97jeKfAyZzav4HazIH9ucMVuAD4IqiOCsCwrYGenOr4TMJ3FbSWaGZPsR+K7+ALYbTEWA0I/B/KwSwz7A5DlwVyH9lauNjX2ozL80VYhQYMn57NtQAXYbTCHBzIGiBn4FHA79vNpP/ryG0HD9CsgqFGEq1Wo9TV5aAYcNxNXAtMJAhICRsdkQDzCa7oS36gQWpVh+/leab5dHwqaFtnXPulKS1kt7PKsTDDufcRJZRarOjjPjvSbrPOTci6QHD5kBmFGCD0XoHi2wc9rLl43vA19iWhlnAd5Gxp1Itrsj/oGH7YEzyDmDC4zxByR6a5ILDWusLTALdscUXxe4he4kbp+QChWQ5tfR3xCbvNxKu99h2Y084F4An8hZfFPspoxhIdn7dHp/1hv1AnsTbjSB7DPuFwE7gF5JeOU6yEVpZbvFFsW8F3gGOkZwNBoHXgOsM+z2G9u15kq4xggxXWlCtIdmz+FiTJ0gb8KcRKOok2AiAmwzNoxi3zd6Z2Tk3KekLI8+6agmuAZa2z9KaphFamqw1s5kboPz1vxRgsTGc7NNUAyF8mr2+3KCHjIDd1ZVfOcC9htZDIb+s3dml9BhYmoLDP6sBzHNBppz6U1YDBCE5n5/1DKspIi8r6wHJneKUR+c5AvcPUsYIcM6dk9Tv+0nJqbBZuF+et1ySvnbOnQ05xpzQrMfAWnIagTX8Le3xACuN2fUkFbwuqxYkR/PS13kFVlQryVEjwe1VSVCZtjsMbcdiOij2kuJz4/tmWA3M4e+cI8v5ssgkByQ97vn+SQIvLeqENRlHPf9RzzCwQMk7++hrrQYzJakzvR8MElVQGuibSlXVkYGY4qV8PfpqmWIaQbTW6AZwzn0saWdZcupLn3Puk5pFBx4DfjWWnkZyhMDbaouyNjIk62uXpMXl+NeAo5X+katFixYzk1yTILBWUq+SCbDhJ8ESkDQo6UXnnHWlP43oIoBbJH0rqeluhEsYl3Snc+5wjHGeneBGNX/xUqIxej9wqRxuakaeBnhXyfBqdsaVaI1ixk+CLVq0aDGj+RecDpjH3NuGwwAAAABJRU5ErkJggg==",
                Darkmode = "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",
                }
                local function decode(str)
                    local map = {}
                    local alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                    for i = 1, #alpha do map[alpha:byte(i)] = i - 1 end
                    local out, acc, bits = {}, 0, 0
                    for i = 1, #str do
                        local v = map[str:byte(i)]
                        if v then
                            acc = acc * 64 + v
                            bits = bits + 6
                            if bits >= 8 then
                                bits = bits - 8
                                out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                                acc = acc % 2 ^ bits
                            end
                        end
                    end
                    return table.concat(out)
                end
                local toAsset = getcustomasset or getsynasset
                if writefile and toAsset then
                    for name, b64 in pairs(DATA) do
                        local ok, asset = pcall(function()
                            local file = "vrilz_preset_" .. name:lower() .. ".png"
                            writefile(file, decode(b64))
                            return toAsset(file)
                        end)
                        if ok then PRESET_ICONS[name] = asset end
                    end
                end
            end

                        local PRESETS = {
                ["Slow"]     = { cd = 0.5,   taps = 3,  loop = 0.08,  label = "Slow"     },
                ["Normal"]   = { cd = 0.35,  taps = 5,  loop = 0.05,  label = "Normal"   },
                ["Fast"]     = { cd = 0.2,   taps = 8,  loop = 0.03,  label = "Fast"     },
                ["Turbo"]    = { cd = 0.1,   taps = 12, loop = 0.02,  label = "Turbo"    },
                ["Insane"]   = { cd = 0.1,   taps = 20, loop = 0.01,  label = "Insane"   },
                ["Extreme"]  = { cd = 0.07,  taps = 30, loop = 0.005, label = "Extreme"  },
                ["Godmode"]  = { cd = 0.05,  taps = 50, loop = 0.001, label = "Godmode"  },
                ["Darkmode"] = { cd = 0.05,  taps = 50, loop = 0.001, label = "Darkmode" },
            }
            local PRESET_NAMES = { "Slow", "Normal", "Fast", "Turbo", "Insane", "Extreme", "Godmode", "Darkmode" }

                        -- Cari preset yang cocok dengan Shared sekarang (cd + taps + loop)
            local curPreset = "Turbo"
            local curCd   = (Shared and Shared.AutoFish_Speed) or 0.1
            local curTaps = (Shared and Shared.AutoFish_Taps) or 12
            local curLoop = (Shared and Shared.AutoFish_Loop) or 0.02
            for name, p in pairs(PRESETS) do
                if math.abs(p.cd - curCd) < 0.01
                   and p.taps == curTaps
                   and math.abs(p.loop - curLoop) < 0.005 then
                    curPreset = name
                    break
                end
            end

            makeDropdownGlobal(presetHolder, PRESET_NAMES, curPreset, function(selected)
    local p = PRESETS[selected]
    if not p then return end
    if Shared then
        Shared.AutoFish_Speed = p.cd
        Shared.AutoFish_Taps  = p.taps
        Shared.AutoFish_Loop  = p.loop
        Shared.AutoFish_PresetName = p.label
    end
    if _G.VRILZ_ApplyFishPreset then
        pcall(_G.VRILZ_ApplyFishPreset, p.cd, p.taps, p.loop)
    end
    -- ⭐ Notif: kasih tau user harus ON Turbo manual
    if Shared and Shared.AutoFish_Turbo then
        notify("⚡ Speed: " .. p.label .. " (active)", "success")
    else
        notify("⚡ Preset: " .. p.label .. " — turn Turbo ON to activate", "info")
    end
end, PRESET_ICONS)

            -- Info
            local info = Instance.new("TextLabel")
            info.Size = UDim2.new(1, 0, 0, 14)
            info.BackgroundTransparency = 1
            info.Text = "Further right = faster"
            info.TextColor3 = C.Muted
            info.Font = Enum.Font.GothamSemibold
            info.TextSize = CFG.FONT_SMALL
            info.TextXAlignment = Enum.TextXAlignment.Left
            info.LayoutOrder = 3
            info.ZIndex = 3
            info.Parent = turboContainer
            registerTheme(info, "Muted", "TextColor3")

            -- Status
            local statusFrame = Instance.new("Frame")
            statusFrame.Size = UDim2.new(1, 0, 0, 40)
            statusFrame.BackgroundColor3 = C.Surface3
            statusFrame.BackgroundTransparency = 0.5
            statusFrame.BorderSizePixel = 0
            statusFrame.LayoutOrder = 4
            statusFrame.ZIndex = 3
            statusFrame.Parent = turboContainer
            registerTheme(statusFrame, "Surface3", "BackgroundColor3")

            local sfc = Instance.new("UICorner")
            sfc.CornerRadius = UDim.new(0, 8)
            sfc.Parent = statusFrame

            local sfs = Instance.new("UIStroke")
            sfs.Color = C.Accent2
            sfs.Thickness = 1
            sfs.Transparency = 0.3
            sfs.Parent = statusFrame
            registerTheme(sfs, "Accent2", "Color")

            local st = Instance.new("TextLabel")
            st.Size = UDim2.new(1, -20, 1, 0)
            st.Position = UDim2.fromOffset(10, 0)
            st.BackgroundTransparency = 1
            st.Text = "Turbo: OFF"
            st.TextColor3 = C.Muted
            st.Font = Enum.Font.GothamBold
            st.TextSize = CFG.FONT_LABEL
            st.TextXAlignment = Enum.TextXAlignment.Left
            st.ZIndex = 4
            st.Parent = statusFrame

            -- ⭐ Update status label tiap 0.5s
                task.spawn(function()
                while st.Parent do
                    task.wait(0.5)
                    if Shared and Shared.AutoFish_Turbo then
                        local name = (Shared and Shared.AutoFish_PresetName) or "Turbo"
                        st.Text = "✅ " .. name .. "  •  " .. string.format("%.2fs", _getSpeed())
                        st.TextColor3 = C.Accent2
                    else
                        st.Text = "Turbo: OFF"
                        st.TextColor3 = C.Muted
                    end
                end
            end)

        else
            -- ═══ NON-PREMIUM: LOCKED ═══
            local lockedFrame = Instance.new("Frame")
            lockedFrame.Size = UDim2.new(1, 0, 0, 60)
            lockedFrame.BackgroundColor3 = C.Surface3
            lockedFrame.BackgroundTransparency = 0.5
            lockedFrame.BorderSizePixel = 0
            lockedFrame.LayoutOrder = 1
            lockedFrame.ZIndex = 3
            lockedFrame.Parent = turboContainer
            registerTheme(lockedFrame, "Surface3", "BackgroundColor3")

            local lc = Instance.new("UICorner")
            lc.CornerRadius = UDim.new(0, 8)
            lc.Parent = lockedFrame

            local ls = Instance.new("UIStroke")
            ls.Color = C.Muted
            ls.Thickness = 1
            ls.Transparency = 0.6
            ls.Parent = lockedFrame

            local lockIcon = Instance.new("TextLabel")
            lockIcon.Size = UDim2.fromOffset(28, 28)
            lockIcon.Position = UDim2.fromOffset(10, 16)
            lockIcon.BackgroundTransparency = 1
            lockIcon.Text = "🔒"
            lockIcon.TextColor3 = C.Muted
            lockIcon.Font = Enum.Font.GothamBold
            lockIcon.TextSize = 18
            lockIcon.ZIndex = 4
            lockIcon.Parent = lockedFrame
            registerTheme(lockIcon, "Muted", "TextColor3")

            local lockTitle = Instance.new("TextLabel")
            lockTitle.Size = UDim2.new(1, -50, 0, 18)
            lockTitle.Position = UDim2.fromOffset(42, 14)
            lockTitle.BackgroundTransparency = 1
            lockTitle.Text = "AUTO TURBO LOCKED"
            lockTitle.TextColor3 = C.Muted
            lockTitle.Font = Enum.Font.GothamBold
            lockTitle.TextSize = CFG.FONT_LABEL
            lockTitle.TextXAlignment = Enum.TextXAlignment.Left
            lockTitle.ZIndex = 4
            lockTitle.Parent = lockedFrame
            registerTheme(lockTitle, "Muted", "TextColor3")

            local lockDesc = Instance.new("TextLabel")
            lockDesc.Size = UDim2.new(1, -50, 0, 16)
            lockDesc.Position = UDim2.fromOffset(42, 32)
            lockDesc.BackgroundTransparency = 1
            lockDesc.Text = "Premium only"
            lockDesc.TextColor3 = C.Muted
            lockDesc.Font = Enum.Font.GothamSemibold
            lockDesc.TextSize = CFG.FONT_MUTED
            lockDesc.TextXAlignment = Enum.TextXAlignment.Left
            lockDesc.ZIndex = 4
            lockDesc.Parent = lockedFrame
            registerTheme(lockDesc, "Muted", "TextColor3")
        end
    end

    rebuildTurbo()

    -- Auto-refresh kalau key berubah
    task.spawn(function()
        local lastPrem = _isPremUser()
        while turboContainer.Parent do
            task.wait(2)
            local now = _isPremUser()
            if now ~= lastPrem then
                lastPrem = now
                rebuildTurbo()
            end
        end
    end)
end

-- ============================================================
-- 🔔 WEBHOOK TAB — PREMIUM EDITION
-- ============================================================
do
    local whPage, whLeft, whRight = createTwoColumnPage("Webhook")
    pages.Webhook = whPage

    -- ═══ KIRI: URL INPUT ═══
    local urlCard, urlContent = makeCard(whLeft, "🔗 WEBHOOK URL", 1)

    local urlHint = Instance.new("TextLabel")
    urlHint.Size = UDim2.new(1, 0, 0, 14)
    urlHint.BackgroundTransparency = 1
    urlHint.Text = "Paste Discord webhook URL:"
    urlHint.TextColor3 = C.Muted
    urlHint.Font = Enum.Font.GothamSemibold
    urlHint.TextSize = CFG.FONT_MUTED
    urlHint.TextXAlignment = Enum.TextXAlignment.Left
    urlHint.LayoutOrder = 1
    urlHint.ZIndex = 3
    urlHint.Parent = urlContent
    registerTheme(urlHint, "Muted", "TextColor3")

    local urlWrap = Instance.new("Frame")
    urlWrap.Size = UDim2.new(1, 0, 0, 44)
    urlWrap.BackgroundColor3 = C.Surface3
    urlWrap.BackgroundTransparency = 0.3
    urlWrap.BorderSizePixel = 0
    urlWrap.ClipsDescendants = true
    urlWrap.LayoutOrder = 2
    urlWrap.ZIndex = 3
    urlWrap.Parent = urlContent
    registerTheme(urlWrap, "Surface3", "BackgroundColor3")

    local urlWrapCorner = Instance.new("UICorner")
    urlWrapCorner.CornerRadius = UDim.new(0, 10)
    urlWrapCorner.Parent = urlWrap

    local urlWrapStroke = Instance.new("UIStroke")
    urlWrapStroke.Color = C.Accent
    urlWrapStroke.Thickness = 1.5
    urlWrapStroke.Transparency = 0.5
    urlWrapStroke.Parent = urlWrap
    registerTheme(urlWrapStroke, "Accent", "Color")

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 3, 1, -16)
    accentBar.Position = UDim2.new(0, 0, 0, 8)
    accentBar.BackgroundColor3 = C.Accent
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 5
    accentBar.Parent = urlWrap
    registerTheme(accentBar, "Accent", "BackgroundColor3")

    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 2)
    accentCorner.Parent = accentBar

    local urlIcon = Instance.new("TextLabel")
    urlIcon.Size = UDim2.fromOffset(28, 28)
    urlIcon.Position = UDim2.new(0, 10, 0.5, -14)
    urlIcon.BackgroundTransparency = 1
    urlIcon.Text = "🔗"
    urlIcon.TextSize = 14
    urlIcon.ZIndex = 5
    urlIcon.Parent = urlWrap

    local urlBox = Instance.new("TextBox")
    urlBox.Size = UDim2.new(1, -54, 1, 0)
    urlBox.Position = UDim2.fromOffset(44, 0)
    urlBox.BackgroundTransparency = 1
    urlBox.Text = Shared.WebhookURL or ""
    urlBox.PlaceholderText = "https://discord.com/api/webhooks/..."
    urlBox.PlaceholderColor3 = C.Muted
    urlBox.TextColor3 = C.Text
    urlBox.Font = Enum.Font.GothamSemibold
    urlBox.TextSize = CFG.FONT_MUTED
    urlBox.TextXAlignment = Enum.TextXAlignment.Left
    urlBox.TextTruncate = Enum.TextTruncate.AtEnd
    urlBox.ClearTextOnFocus = false
    urlBox.ZIndex = 5
    urlBox.Parent = urlWrap
    registerTheme(urlBox, "Text", "TextColor3")

    urlBox.FocusLost:Connect(function()
        local url = urlBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
        if url ~= "" and (url:find("discord.com/api/webhooks") or url:find("discordapp.com/api/webhooks")) then
            Shared.WebhookURL = url
            saveWebhookURL(url)
            urlWrapStroke.Color = C.Success
            accentBar.BackgroundColor3 = C.Success
            notify("✅ URL saved", "success")
            task.delay(2, function()
                TweenService:Create(urlWrapStroke, TweenInfo.new(0.5), { Transparency = 0.5 }):Play()
            end)
        elseif url ~= "" then
            urlWrapStroke.Color = C.Error
            accentBar.BackgroundColor3 = C.Error
            notify("❌ Invalid URL", "error")
        end
    end)

    task.defer(function()
        if Shared.WebhookURL and Shared.WebhookURL ~= "" then
            urlWrapStroke.Color = C.Success
            accentBar.BackgroundColor3 = C.Success
        end
    end)

    -- ═══ TOGGLES ═══
    local toggleCard, toggleContent = makeCard(whLeft, "⚙️ SETTINGS", 2)

    makeToggle(toggleContent, "Enable Webhook", false, function(v)
        Shared.WebhookEnabled = v
        if v and Shared.WebhookURL == "" then
            notify("⚠️ Set the URL first!", "warning")
        else
            notify(v and "🔔 Webhook: ON" or "🔔 Webhook: OFF", v and "success" or "info")
        end
    end, "WebhookEnabled")

    makeToggle(toggleContent, "Ping @everyone", false, function(v)
        Shared.WebhookPingEveryone = v
    end, "WebhookPingEveryone")

    makeToggle(toggleContent, "Show Username (masked)", true, function(v)
        Shared.WebhookShowUser = v
    end, "WebhookShowUser")

    makeToggle(toggleContent, "Notify Got Fish", true, function(v)
        Shared.WebhookNotifyFish = v
    end, "WebhookNotifyFish")

    -- ═══ RARITY FILTER ═══
    local rarityCard, rarityContent = makeCard(whLeft, "⭐ RARITY FILTER", 3)

    local rarityHint = Instance.new("TextLabel")
    rarityHint.Size = UDim2.new(1, 0, 0, 14)
    rarityHint.BackgroundTransparency = 1
    rarityHint.Text = "Select rarities to send:"
    rarityHint.TextColor3 = C.Muted
    rarityHint.Font = Enum.Font.GothamSemibold
    rarityHint.TextSize = CFG.FONT_MUTED
    rarityHint.TextXAlignment = Enum.TextXAlignment.Left
    rarityHint.LayoutOrder = 1
    rarityHint.ZIndex = 3
    rarityHint.Parent = rarityContent
    registerTheme(rarityHint, "Muted", "TextColor3")

    local rarityHolder = Instance.new("Frame")
    rarityHolder.Size = UDim2.new(1, 0, 0, CFG.DROPDOWN_H)
    rarityHolder.BackgroundTransparency = 1
    rarityHolder.LayoutOrder = 2
    rarityHolder.ZIndex = 3
    rarityHolder.Parent = rarityContent

    local rarityItems = { "Common", "UnCommon", "Rare", "Epic", "Legendary", "Mythical", "Secret" }

    if next(Shared.WebhookSelectedRarities or {}) == nil then
        Shared.WebhookSelectedRarities = {}
        for _, r in ipairs(rarityItems) do Shared.WebhookSelectedRarities[r] = true end
    end

    makeDropdownMulti(rarityHolder, rarityItems, Shared.WebhookSelectedRarities, nil, function(t)
        local count = 0
        for _, v in pairs(t) do if v == true then count = count + 1 end end
        if count == 0 then notify("⚠️ No rarity selected", "warning") end
    end)

    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, 0, 0, 30)
    btnRow.BackgroundTransparency = 1
    btnRow.LayoutOrder = 3
    btnRow.ZIndex = 3
    btnRow.Parent = rarityContent

    local selectAllBtn = Instance.new("TextButton")
    selectAllBtn.Size = UDim2.new(0.48, 0, 1, 0)
    selectAllBtn.BackgroundColor3 = C.Success
    selectAllBtn.Text = "✓ ALL"
    selectAllBtn.TextColor3 = Color3.new(1, 1, 1)
    selectAllBtn.Font = Enum.Font.GothamBold
    selectAllBtn.TextSize = CFG.FONT_MUTED
    selectAllBtn.BorderSizePixel = 0
    selectAllBtn.Parent = btnRow
    registerTheme(selectAllBtn, "Success", "BackgroundColor3")

    local saCorner = Instance.new("UICorner")
    saCorner.CornerRadius = UDim.new(0, 6)
    saCorner.Parent = selectAllBtn

    local clearAllBtn = Instance.new("TextButton")
    clearAllBtn.Size = UDim2.new(0.48, 0, 1, 0)
    clearAllBtn.Position = UDim2.new(0.52, 0, 0, 0)
    clearAllBtn.BackgroundColor3 = C.Error
    clearAllBtn.Text = "✕ NONE"
    clearAllBtn.TextColor3 = Color3.new(1, 1, 1)
    clearAllBtn.Font = Enum.Font.GothamBold
    clearAllBtn.TextSize = CFG.FONT_MUTED
    clearAllBtn.BorderSizePixel = 0
    clearAllBtn.Parent = btnRow
    registerTheme(clearAllBtn, "Error", "BackgroundColor3")

    local caCorner = Instance.new("UICorner")
    caCorner.CornerRadius = UDim.new(0, 6)
    caCorner.Parent = clearAllBtn

    selectAllBtn.MouseButton1Click:Connect(function()
        for _, r in ipairs(rarityItems) do Shared.WebhookSelectedRarities[r] = true end
        notify("✅ All rarities selected", "success")
    end)

    clearAllBtn.MouseButton1Click:Connect(function()
        for _, r in ipairs(rarityItems) do Shared.WebhookSelectedRarities[r] = false end
        notify("⚠️ All rarities unchecked", "warning")
    end)

    -- ═══ KANAN: TEST BUTTON ═══
    local testCard, testContent = makeCard(whRight, "🧪 TEST CONNECTION", 1)

    local testDesc = Instance.new("TextLabel")
    testDesc.Size = UDim2.new(1, 0, 0, 28)
    testDesc.BackgroundTransparency = 1
    testDesc.Text = "Send a test message to Discord to check the URL and mention work."
    testDesc.TextColor3 = C.Muted
    testDesc.Font = Enum.Font.GothamSemibold
    testDesc.TextSize = CFG.FONT_MUTED
    testDesc.TextWrapped = true
    testDesc.TextXAlignment = Enum.TextXAlignment.Left
    testDesc.TextYAlignment = Enum.TextYAlignment.Top
    testDesc.LayoutOrder = 1
    testDesc.ZIndex = 3
    testDesc.Parent = testContent
    registerTheme(testDesc, "Muted", "TextColor3")

    local testBtn = Instance.new("TextButton")
    testBtn.Size = UDim2.new(1, 0, 0, 46)
    testBtn.BackgroundColor3 = C.Accent
    testBtn.Text = ""
    testBtn.BorderSizePixel = 0
    testBtn.AutoButtonColor = false
    testBtn.LayoutOrder = 2
    testBtn.ZIndex = 3
    testBtn.Parent = testContent
    registerTheme(testBtn, "Accent", "BackgroundColor3")

    local tbCorner = Instance.new("UICorner")
    tbCorner.CornerRadius = UDim.new(0, 10)
    tbCorner.Parent = testBtn

    local tbGrad = Instance.new("UIGradient")
    tbGrad.Rotation = 135
    tbGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.Accent3),
        ColorSequenceKeypoint.new(0.5, C.Accent),
        ColorSequenceKeypoint.new(1, C.Accent2),
    })
    tbGrad.Parent = testBtn

    local testLbl = Instance.new("TextLabel")
    testLbl.Size = UDim2.fromScale(1, 1)
    testLbl.BackgroundTransparency = 1
    testLbl.Text = "🚀  SEND TEST NOTIFICATION"
    testLbl.TextColor3 = Color3.new(1, 1, 1)
    testLbl.Font = Enum.Font.GothamBlack
    testLbl.TextSize = CFG.FONT_LABEL
    testLbl.ZIndex = 6
    testLbl.Parent = testBtn

    testBtn.MouseButton1Click:Connect(function()
        if not Shared.WebhookURL or Shared.WebhookURL == "" then
            notify("❌ Set the URL first!", "error")
            return
        end
        testLbl.Text = "⏳  SENDING..."
        task.spawn(function()
            local ok = _G.VRILZ_SendTestWebhook()
            if ok then
                testLbl.Text = "✅  SENT!"
                notify("✅ Test sent to Discord", "success")
            else
                testLbl.Text = "❌  FAILED"
                notify("❌ Failed to send", "error")
            end
            task.wait(2.5)
            testLbl.Text = "🚀  SEND TEST NOTIFICATION"
        end)
    end)

    -- ═══ PREVIEW FORMAT ═══
    local previewCard, previewContent = makeCard(whRight, "📋 PREVIEW FORMAT", 2)

    local previewLines = {
        "🐟 **NEW FISH CAUGHT!**", "",
        "🎣 Fish: **Magma Swordfish**",
        "⭐ Rarity: **Legendary**",
        "🎲 Chance: **0.002%**",
        "🌊 Water: **Lake**",
        "⚖️ Weight: **63.11 kg**", "",
        "✨ Mutation: **Sandy**",
        "👤 User: **Vri***ub12**", "",
        "_The fish image appears as a thumbnail_",
    }
    for i, line in ipairs(previewLines) do
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 16)
        lbl.BackgroundTransparency = 1
        lbl.Text = line
        lbl.TextColor3 = C.Muted
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = CFG.FONT_MUTED
        lbl.TextWrapped = true
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = i
        lbl.ZIndex = 3
        lbl.Parent = previewContent
        registerTheme(lbl, "Muted", "TextColor3")
    end
end

-- TAB SETTINGS
do
    local setPage, setLeft, setRight, setHeader = createTwoColumnPage("Settings")
    pages.Settings = setPage
    -- ═══ ANTI-AFK CARD (kolom kiri) ═══
    local afkCard, afkContent = makeCard(setLeft, "🛡 ANTI-AFK", 1)

    local afkLbl = Instance.new("TextLabel")
    afkLbl.Size = UDim2.new(1, 0, 0, 16)
    afkLbl.BackgroundTransparency = 1
    afkLbl.Text = "Prevent kick due to idling for 20 minutes:"
    afkLbl.TextColor3 = C.Muted
    afkLbl.Font = Enum.Font.GothamSemibold
    afkLbl.TextSize = CFG.FONT_MUTED
    afkLbl.TextXAlignment = Enum.TextXAlignment.Left
    afkLbl.ZIndex = 3
    afkLbl.Parent = afkContent
    registerTheme(afkLbl, "Muted", "TextColor3")

    makeToggle(afkContent, "Enable Anti-AFK", true, function(v)
        Shared.AntiAFK_Enabled = v
        if v then notify("🛡 Anti-AFK: ON", "success")
        else notify("🛡 Anti-AFK: OFF", "info") end
    end, "AntiAFK_Enabled")

    -- ═══ THEME CARD ═══
    local themeCard, themeContent = makeCard(setLeft, "THEME", 2)

    local themeLbl = Instance.new("TextLabel")
    themeLbl.Size = UDim2.new(1, 0, 0, 16)
    themeLbl.BackgroundTransparency = 1
    themeLbl.Text = "Select Theme:"
    themeLbl.TextColor3 = C.Muted
    themeLbl.Font = Enum.Font.GothamSemibold
    themeLbl.TextSize = CFG.FONT_MUTED
    themeLbl.TextXAlignment = Enum.TextXAlignment.Left
    themeLbl.ZIndex = 3
    themeLbl.Parent = themeContent

    local themeList = {"Brutal", "Ice", "Fire", "Pink", "Green", "Blue", "Mustard", "Olive"}
    makeDropdownGlobal(themeContent, themeList, CurrentTheme, function(v)
        applyTheme(v)
        notify("Theme: " .. v, "success")
    end)

    -- ═══ TITLE CARD ═══
    local titleCard, titleContent = makeCard(setLeft, "👑 TITLE", 3)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, 0, 0, 16)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "Show title above character:"
    titleLbl.TextColor3 = C.Muted
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = CFG.FONT_MUTED
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 3
    titleLbl.Parent = titleContent
    registerTheme(titleLbl, "Muted", "TextColor3")

    makeToggle(titleContent, "Show Title", true, function(v)
        Shared.ShowTitle = v
        if _G.VRILZ_RefreshTitle then _G.VRILZ_RefreshTitle() end
        if v then notify("👑 Title: ON", "success")
        else notify("👑 Title: OFF", "info") end
    end, "ShowTitle")

    local customTitleHolder = Instance.new("Frame")
    customTitleHolder.Name = "CustomTitleHolder"
    customTitleHolder.Size = UDim2.new(1, 0, 0, 0)
    customTitleHolder.AutomaticSize = Enum.AutomaticSize.Y
    customTitleHolder.BackgroundTransparency = 1
    customTitleHolder.ZIndex = 3
    customTitleHolder.Parent = titleContent

    local customTitleLayout = Instance.new("UIListLayout")
    customTitleLayout.Padding = UDim.new(0, CFG.CARD_GAP)
    customTitleLayout.SortOrder = Enum.SortOrder.LayoutOrder
    customTitleLayout.Parent = customTitleHolder

    local function rebuildCustomTitleUI()
        for _, c in ipairs(customTitleHolder:GetChildren()) do
            if not c:IsA("UIListLayout") then c:Destroy() end
        end

        local canCustom = false
        if _G.VRILZ_IsOwner(LocalPlayer.UserId) then
            canCustom = true
        elseif Shared and Shared.KeyType then
            local kt = tostring(Shared.KeyType):upper()
            if kt == "PREMIUM" or kt == "OWNER" or kt == "VIP" then
                canCustom = true
            end
        end

        if canCustom then
            local customLbl = Instance.new("TextLabel")
            customLbl.Size = UDim2.new(1, 0, 0, 16)
            customLbl.BackgroundTransparency = 1
            customLbl.Text = "Custom Title (auto UPPERCASE, max 15):"
            customLbl.TextColor3 = C.Accent
            customLbl.Font = Enum.Font.GothamBold
            customLbl.TextSize = CFG.FONT_MUTED
            customLbl.TextXAlignment = Enum.TextXAlignment.Left
            customLbl.LayoutOrder = 1
            customLbl.Parent = customTitleHolder

            local customBox = Instance.new("TextBox")
            customBox.Size = UDim2.new(1, 0, 0, 34)
            customBox.BackgroundColor3 = C.Surface3
            customBox.BorderSizePixel = 0
            customBox.Text = _G.VRILZ_CustomTitle or ""
            customBox.PlaceholderText = "Enter Text"
            customBox.PlaceholderColor3 = C.Muted
            customBox.TextColor3 = C.Text
            customBox.Font = Enum.Font.GothamBold
            customBox.TextSize = CFG.FONT_LABEL
            customBox.TextXAlignment = Enum.TextXAlignment.Center
            customBox.ClearTextOnFocus = false
            customBox.LayoutOrder = 2
            customBox.Parent = customTitleHolder

            local cbCorner = Instance.new("UICorner")
            cbCorner.CornerRadius = UDim.new(0, 8)
            cbCorner.Parent = customBox

            local btnRow = Instance.new("Frame")
            btnRow.Size = UDim2.new(1, 0, 0, 32)
            btnRow.BackgroundTransparency = 1
            btnRow.LayoutOrder = 3
            btnRow.Parent = customTitleHolder

            local saveBtn = Instance.new("TextButton")
            saveBtn.Size = UDim2.new(0.48, 0, 1, 0)
            saveBtn.BackgroundColor3 = C.Success
            saveBtn.Text = "💾 SAVE"
            saveBtn.TextColor3 = Color3.new(1, 1, 1)
            saveBtn.Font = Enum.Font.GothamBold
            saveBtn.TextSize = CFG.FONT_LABEL
            saveBtn.BorderSizePixel = 0
            saveBtn.Parent = btnRow

            local clearBtn = Instance.new("TextButton")
            clearBtn.Size = UDim2.new(0.48, 0, 1, 0)
            clearBtn.Position = UDim2.new(0.52, 0, 0, 0)
            clearBtn.BackgroundColor3 = C.Error
            clearBtn.Text = "🗑 CLEAR"
            clearBtn.TextColor3 = Color3.new(1, 1, 1)
            clearBtn.Font = Enum.Font.GothamBold
            clearBtn.TextSize = CFG.FONT_LABEL
            clearBtn.BorderSizePixel = 0
            clearBtn.Parent = btnRow

            saveBtn.MouseButton1Click:Connect(function()
                local txt = customBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
                if txt == "" then notify("❌ Empty!", "error") return end
                txt = txt:upper():sub(1, 15):gsub("[^%w%s]", "")
                customBox.Text = txt
                _G.VRILZ_CustomTitle = txt
                saveCustomTitle(txt)
                notify("✅ Saved: " .. txt, "success")
                if _G.VRILZ_RefreshTitle then _G.VRILZ_RefreshTitle() end
            end)

            clearBtn.MouseButton1Click:Connect(function()
                customBox.Text = ""
                clearCustomTitle()
                notify("🗑 Cleared", "info")
                if _G.VRILZ_RefreshTitle then _G.VRILZ_RefreshTitle() end
            end)
        else
            local lockedFrame = Instance.new("Frame")
            lockedFrame.Size = UDim2.new(1, 0, 0, 52)
            lockedFrame.BackgroundColor3 = C.Surface3
            lockedFrame.BackgroundTransparency = 0.5
            lockedFrame.BorderSizePixel = 0
            lockedFrame.Parent = customTitleHolder

            local lc = Instance.new("UICorner")
            lc.CornerRadius = UDim.new(0, 8)
            lc.Parent = lockedFrame

            local lt = Instance.new("TextLabel")
            lt.Size = UDim2.new(1, -20, 0, 20)
            lt.Position = UDim2.fromOffset(10, 8)
            lt.BackgroundTransparency = 1
            lt.Text = "🔒 Custom Title (Premium only)"
            lt.TextColor3 = C.Muted
            lt.Font = Enum.Font.GothamBold
            lt.TextSize = CFG.FONT_LABEL
            lt.TextXAlignment = Enum.TextXAlignment.Left
            lt.Parent = lockedFrame
        end
    end

    rebuildCustomTitleUI()
    _G.VRILZ_RebuildCustomTitle = rebuildCustomTitleUI

    -- ═══ GRAPHICS CARD ═══
    local fpsCard, fpsContent = makeCard(setRight, "⚡ GRAPHICS", 4)
    local fpsWin = buildFPSWindow(screenGui)
    UI._fpsWindow = fpsWin

    local lightsLayer = buildLightsEffectLayer(main)
    lightsLayer.Visible = true

    local lightningLayer = buildLightningEffectLayer(main)
    lightningLayer.Visible = false

    makeToggle(fpsContent, "FPS Boost", false, function(v)
        Shared.FPSBoost_Enabled = v
        if v then gfx_enableFPS() else gfx_disableFPS() end
    end, "FPSBoost_Enabled")

    makeToggle(fpsContent, "4K HD Mode", false, function(v)
        Shared.HD4K_Enabled = v
        if v then gfx_enableHD() else gfx_disableHD() end
    end, "HD4K_Enabled")

    makeToggle(fpsContent, "FPS Window", false, function(v)
        if fpsWin then fpsWin.Visible = v end
    end)

    makeToggle(fpsContent, "Lights Effect", true, function(v)
        Shared.LightsEffect_Enabled = v
        if lightsLayer then
            lightsLayer.Visible = v and not (pages.LiveChat and pages.LiveChat.Visible)
        end
        if v then
            notify("✨ Lights Effect: ON (meteor + stars)", "success")
        else
            notify("✨ Lights Effect: OFF", "info")
        end
    end, "LightsEffect_Enabled")

    makeToggle(fpsContent, "Lightning Effect", false, function(v)
        Shared.LightningEffect_Enabled = v
        if lightningLayer then
            lightningLayer.Visible = v and not (pages.LiveChat and pages.LiveChat.Visible)
        end
        if v then
            notify("⚡ Lightning Effect: ON (red lightning)", "success")
        else
            notify("⚡ Lightning Effect: OFF", "info")
        end
    end, "LightningEffect_Enabled")
end

                       -- ============================================================
        -- 💬 LIVE CHAT TAB — PREMIUM CLEAN v3
        -- Gradient halus · Glow subtle · Simetris · Elegan
        -- ============================================================
        do
            local liveChatPage = Instance.new("Frame")
            liveChatPage.Name = "LiveChat"
            liveChatPage.Size = UDim2.fromScale(1, 1)
            liveChatPage.BackgroundTransparency = 1
            liveChatPage.BorderSizePixel = 0
            liveChatPage.Visible = false
            liveChatPage.ZIndex = 7
            liveChatPage.Parent = pageHolder
            pages.LiveChat = liveChatPage

            local chatShown = false
            local msgCounter = 0
            local OWNER_IDS = _G.VRILZ_OwnerSet

            local PC_ACCENT      = Color3.fromRGB(235, 40, 55)    -- merah
            local PC_ACCENT2     = Color3.fromRGB(255, 205, 120)  -- emas
            local PC_ACCENT_GLOW = Color3.fromRGB(255, 95, 110)   -- merah glow
            local PC_BG_TOP      = Color3.fromRGB(34, 10, 16)
            local PC_BG_BOT      = Color3.fromRGB(13, 5, 8)
            local PC_ROW_TOP     = Color3.fromRGB(48, 14, 22)
            local PC_ROW_BOT     = Color3.fromRGB(22, 7, 11)
            local PC_BORDER      = Color3.fromRGB(140, 30, 46)

            
            -- ═══════════════════════════════════════════════════════════
            -- CONTENT
            -- ═══════════════════════════════════════════════════════════

            local content = Instance.new("Frame")
            content.Size = UDim2.fromScale(1, 1)
            content.Position = UDim2.new(0, 0, 0, 0)
            content.BackgroundTransparency = 1
            content.ZIndex = 2
            content.Parent = liveChatPage

                        -- ═══ KARTU TOGGLE LIVE CHAT ═══
            local showFrame = Instance.new("Frame")
            showFrame.Name = "ShowFrame"
            showFrame.Size = UDim2.new(1, 0, 0, 64)
            showFrame.BackgroundTransparency = 1
            showFrame.ZIndex = 3
            showFrame.Parent = content

            local heroCard = Instance.new("TextButton")
            heroCard.Name = "ChatToggleCard"
            heroCard.Size = UDim2.fromScale(1, 1)
            heroCard.BackgroundColor3 = Color3.new(1, 1, 1)
            heroCard.BorderSizePixel = 0
            heroCard.Text = ""
            heroCard.AutoButtonColor = false
            heroCard.ClipsDescendants = true
            heroCard.ZIndex = 4
            heroCard.Parent = showFrame

            local heroCorner = Instance.new("UICorner")
            heroCorner.CornerRadius = UDim.new(0, 16)
            heroCorner.Parent = heroCard

            local heroGrad = Instance.new("UIGradient")
            heroGrad.Rotation = 115
            heroGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 38, 62)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 24, 42)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 14, 25)),
            })
            heroGrad.Parent = heroCard

            -- border gradient berputar (biru → ungu → emas)
            local heroStroke = Instance.new("UIStroke")
            heroStroke.Color = Color3.new(1, 1, 1)
            heroStroke.Thickness = 1.6
            heroStroke.Transparency = 0.2
            heroStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            heroStroke.Parent = heroCard

            local heroStrokeGrad = Instance.new("UIGradient")
            heroStrokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PC_ACCENT),
                ColorSequenceKeypoint.new(0.35, PC_ACCENT2),
                ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 205, 120)),
                ColorSequenceKeypoint.new(0.8, PC_ACCENT2),
                ColorSequenceKeypoint.new(1, PC_ACCENT),
            })
            heroStrokeGrad.Parent = heroStroke

            task.spawn(function()
    while heroCard.Parent do
        if liveChatPage.Visible and main.Visible and showFrame.Visible then
            heroStrokeGrad.Rotation = (os.clock() * 70) % 360
            task.wait(0.03)
        else
            task.wait(0.5)
        end
    end
end)

            -- gloss tipis di atas
            local heroGloss = Instance.new("Frame")
            heroGloss.Size = UDim2.new(1, -28, 0, 1)
            heroGloss.Position = UDim2.fromOffset(14, 1)
            heroGloss.BackgroundColor3 = Color3.new(1, 1, 1)
            heroGloss.BackgroundTransparency = 0.8
            heroGloss.BorderSizePixel = 0
            heroGloss.ZIndex = 6
            heroGloss.Parent = heroCard

            -- kilau lewat
            local heroShine = Instance.new("Frame")
            heroShine.Size = UDim2.new(0, 70, 2, 0)
            heroShine.Position = UDim2.new(-0.4, 0, -0.5, 0)
            heroShine.BackgroundColor3 = Color3.new(1, 1, 1)
            heroShine.BackgroundTransparency = 0.93
            heroShine.BorderSizePixel = 0
            heroShine.Rotation = 25
            heroShine.ZIndex = 5
            heroShine.Parent = heroCard
            task.spawn(function()
                while heroShine.Parent do
                    task.wait(3.2)
                    if not heroShine.Parent then break end
                    heroShine.Position = UDim2.new(-0.4, 0, -0.5, 0)
                    TweenService:Create(heroShine, TweenInfo.new(1.2, Enum.EasingStyle.Quad), {
                        Position = UDim2.new(1.3, 0, -0.5, 0),
                    }):Play()
                    task.wait(1.3)
                end
            end)

            -- icon + glow
            local iconHolder = Instance.new("Frame")
            iconHolder.Size = UDim2.fromOffset(40, 40)
            iconHolder.Position = UDim2.new(0, 14, 0.5, 0)
            iconHolder.AnchorPoint = Vector2.new(0, 0.5)
            iconHolder.BackgroundColor3 = Color3.new(1, 1, 1)
            iconHolder.BorderSizePixel = 0
            iconHolder.ZIndex = 6
            iconHolder.Parent = heroCard
            local ihCorner = Instance.new("UICorner")
            ihCorner.CornerRadius = UDim.new(0, 12)
            ihCorner.Parent = iconHolder
            local ihGrad = Instance.new("UIGradient")
            ihGrad.Rotation = 135
            ihGrad.Color = ColorSequence.new(PC_ACCENT_GLOW, PC_ACCENT2)
            ihGrad.Parent = iconHolder

            local iconGlow = Instance.new("Frame")
            iconGlow.Size = UDim2.new(1, 12, 1, 12)
            iconGlow.Position = UDim2.fromScale(0.5, 0.5)
            iconGlow.AnchorPoint = Vector2.new(0.5, 0.5)
            iconGlow.BackgroundColor3 = PC_ACCENT
            iconGlow.BackgroundTransparency = 0.78
            iconGlow.BorderSizePixel = 0
            iconGlow.ZIndex = 5
            iconGlow.Parent = iconHolder
            local igCorner = Instance.new("UICorner")
            igCorner.CornerRadius = UDim.new(0, 14)
            igCorner.Parent = iconGlow
            task.spawn(function()
                while iconGlow.Parent do
                    TweenService:Create(iconGlow, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {BackgroundTransparency = 0.92}):Play()
                    task.wait(1.5)
                    if not iconGlow.Parent then break end
                    TweenService:Create(iconGlow, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {BackgroundTransparency = 0.78}):Play()
                    task.wait(1.5)
                end
            end)

            local chatEmoji = Instance.new("TextLabel")
            chatEmoji.Size = UDim2.fromScale(1, 1)
            chatEmoji.BackgroundTransparency = 1
            chatEmoji.Text = "💬"
            chatEmoji.TextSize = 19
            chatEmoji.Font = Enum.Font.GothamBold
            chatEmoji.ZIndex = 7
            chatEmoji.Parent = iconHolder

            -- teks
            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -150, 0, 18)
            titleLbl.Position = UDim2.new(0, 66, 0.5, -19)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text = "LIVE CHAT"
            titleLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
            titleLbl.Font = Enum.Font.GothamBlack
            titleLbl.TextSize = 14
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.ZIndex = 6
            titleLbl.Parent = heroCard

            local subLbl = Instance.new("TextLabel")
            subLbl.Size = UDim2.new(1, -150, 0, 14)
            subLbl.Position = UDim2.new(0, 66, 0.5, 2)
            subLbl.BackgroundTransparency = 1
            subLbl.Text = ""
            subLbl.Font = Enum.Font.GothamSemibold
            subLbl.TextSize = 10
            subLbl.TextXAlignment = Enum.TextXAlignment.Left
            subLbl.TextTruncate = Enum.TextTruncate.AtEnd
            subLbl.ZIndex = 6
            subLbl.Parent = heroCard

            -- switch toggle
            local trackGlow = Instance.new("Frame")
            trackGlow.AnchorPoint = Vector2.new(0.5, 0.5)
            trackGlow.Position = UDim2.new(1, -39, 0.5, 0)
            trackGlow.Size = UDim2.fromOffset(62, 38)
            trackGlow.BackgroundColor3 = PC_ACCENT
            trackGlow.BackgroundTransparency = 1
            trackGlow.BorderSizePixel = 0
            trackGlow.ZIndex = 5
            trackGlow.Parent = heroCard
            local tgc = Instance.new("UICorner")
            tgc.CornerRadius = UDim.new(1, 0)
            tgc.Parent = trackGlow

            local track = Instance.new("Frame")
            track.Size = UDim2.fromOffset(50, 26)
            track.Position = UDim2.new(1, -64, 0.5, -13)
            track.BackgroundColor3 = Color3.fromRGB(44, 50, 70)
            track.BorderSizePixel = 0
            track.ZIndex = 6
            track.Parent = heroCard
            local trc = Instance.new("UICorner")
            trc.CornerRadius = UDim.new(1, 0)
            trc.Parent = track
            local trStroke = Instance.new("UIStroke")
            trStroke.Color = PC_ACCENT
            trStroke.Thickness = 1
            trStroke.Transparency = 0.6
            trStroke.Parent = track

            local knob = Instance.new("Frame")
            knob.Size = UDim2.fromOffset(20, 20)
            knob.Position = UDim2.new(0, 3, 0.5, -10)
            knob.BackgroundColor3 = Color3.new(1, 1, 1)
            knob.BorderSizePixel = 0
            knob.ZIndex = 7
            knob.Parent = track
            local kc = Instance.new("UICorner")
            kc.CornerRadius = UDim.new(1, 0)
            kc.Parent = knob

            local function setToggleVisual(on, instant)
                local info = TweenInfo.new(instant and 0 or 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                TweenService:Create(track, info, {
                    BackgroundColor3 = on and PC_ACCENT or Color3.fromRGB(44, 50, 70),
                }):Play()
                TweenService:Create(knob, info, {
                    Position = on and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
                }):Play()
                TweenService:Create(trackGlow, info, {
                    BackgroundTransparency = on and 0.72 or 1,
                }):Play()
                subLbl.Text = on and "● Connected · Global chat" or "Switch on to join global chat"
                subLbl.TextColor3 = on and Color3.fromRGB(120, 230, 170) or Color3.fromRGB(150, 170, 200)
            end

            -- panel kosong saat toggle OFF
            local offFrame = Instance.new("Frame")
            offFrame.Name = "ChatOffState"
            offFrame.Position = UDim2.new(0, 0, 0, 72)
            offFrame.Size = UDim2.new(1, 0, 1, -72)
            offFrame.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
            offFrame.BackgroundTransparency = 0.25
            offFrame.BorderSizePixel = 0
            offFrame.ZIndex = 3
            offFrame.Parent = content
            local ofc = Instance.new("UICorner")
            ofc.CornerRadius = UDim.new(0, 14)
            ofc.Parent = offFrame
            local ofs = Instance.new("UIStroke")
            ofs.Color = PC_BORDER
            ofs.Thickness = 1
            ofs.Transparency = 0.65
            ofs.Parent = offFrame

            local offIcon = Instance.new("TextLabel")
            offIcon.AnchorPoint = Vector2.new(0.5, 0.5)
            offIcon.Position = UDim2.new(0.5, 0, 0.5, -34)
            offIcon.Size = UDim2.fromOffset(44, 44)
            offIcon.BackgroundTransparency = 1
            offIcon.Text = "💬"
            offIcon.TextSize = 32
            offIcon.TextTransparency = 0.45
            offIcon.Font = Enum.Font.GothamBold
            offIcon.ZIndex = 4
            offIcon.Parent = offFrame

            local offTitle = Instance.new("TextLabel")
            offTitle.AnchorPoint = Vector2.new(0.5, 0.5)
            offTitle.Position = UDim2.new(0.5, 0, 0.5, 4)
            offTitle.Size = UDim2.new(1, -24, 0, 18)
            offTitle.BackgroundTransparency = 1
            offTitle.Text = "Live Chat is OFF"
            offTitle.TextColor3 = Color3.fromRGB(220, 230, 250)
            offTitle.Font = Enum.Font.GothamBlack
            offTitle.TextSize = 13
            offTitle.ZIndex = 4
            offTitle.Parent = offFrame

            local offDesc = Instance.new("TextLabel")
            offDesc.AnchorPoint = Vector2.new(0.5, 0.5)
            offDesc.Position = UDim2.new(0.5, 0, 0.5, 28)
            offDesc.Size = UDim2.new(1, -30, 0, 28)
            offDesc.BackgroundTransparency = 1
            offDesc.Text = "Turn on the switch above to join global chat with other players."
            offDesc.TextColor3 = Color3.fromRGB(130, 150, 180)
            offDesc.Font = Enum.Font.GothamSemibold
            offDesc.TextSize = 10
            offDesc.TextWrapped = true
            offDesc.ZIndex = 4
            offDesc.Parent = offFrame

            setToggleVisual(false, true)

            -- ═══════════════════════════════════════════════════════════
            -- STATE 2: CHAT FRAME
            -- ═══════════════════════════════════════════════════════════
            local chatFrame = Instance.new("Frame")
            chatFrame.Name = "ChatFrame"
            chatFrame.Position = UDim2.fromScale(0, 0)
            chatFrame.Size = UDim2.fromScale(1, 1)
            chatFrame.BackgroundColor3 = Color3.new(1, 1, 1)
            chatFrame.BackgroundTransparency = 0
            chatFrame.BorderSizePixel = 0
            chatFrame.ClipsDescendants = true
            chatFrame.Visible = false
            chatFrame.ZIndex = 8
            chatFrame.Parent = content

local function chatAktif()
    return chatFrame.Visible and liveChatPage.Visible and main.Visible
end

            local cfCorner = Instance.new("UICorner")
            cfCorner.CornerRadius = UDim.new(0, 16)
            cfCorner.Parent = chatFrame

            local cfGrad = Instance.new("UIGradient")
            cfGrad.Rotation = 90
            cfGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 22, 38)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 18)),
            })
            cfGrad.Parent = chatFrame

            local cfStroke = Instance.new("UIStroke")
            cfStroke.Color = Color3.new(1, 1, 1)
            cfStroke.Thickness = 1.5
            cfStroke.Transparency = 0.25
            cfStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            cfStroke.Parent = chatFrame

            local cfStrokeGrad = Instance.new("UIGradient")
            cfStrokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PC_ACCENT),
                ColorSequenceKeypoint.new(0.4, PC_ACCENT2),
                ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 205, 120)),
                ColorSequenceKeypoint.new(1, PC_ACCENT),
            })
            cfStrokeGrad.Parent = cfStroke
            task.spawn(function()
    while chatFrame.Parent do
        if chatAktif() then
            cfStrokeGrad.Rotation = (os.clock() * 60) % 360
            task.wait(0.03)
        else
            task.wait(0.5)
        end
    end
end)

            local cfPad = Instance.new("UIPadding")
            cfPad.PaddingTop = UDim.new(0, 8)
            cfPad.PaddingBottom = UDim.new(0, 8)
            cfPad.PaddingLeft = UDim.new(0, 8)
            cfPad.PaddingRight = UDim.new(0, 8)
            cfPad.Parent = chatFrame

            -- 🔥 EMBER MERAH (kayak key system)
            local emberLayer = Instance.new("Frame")
            emberLayer.Name = "ChatEmbers"
            emberLayer.Size = UDim2.fromScale(1, 1)
            emberLayer.BackgroundTransparency = 1
            emberLayer.ClipsDescendants = true
            emberLayer.ZIndex = 1
            emberLayer.Parent = chatFrame

            for _ = 1, 10 do
                task.spawn(function()
                    task.wait(math.random() * 4)
                    while emberLayer.Parent do
                        if chatAktif() then
                            local sz = math.random(2, 3)
                            local x = math.random(3, 97) / 100
                            local e = Instance.new("Frame")
                            e.Size = UDim2.fromOffset(sz, sz)
                            e.Position = UDim2.new(x, 0, 1, 6)
                            e.BackgroundColor3 = (math.random() < 0.5) and PC_ACCENT_GLOW or PC_ACCENT2
                            e.BackgroundTransparency = math.random(35, 65) / 100
                            e.BorderSizePixel = 0
                            e.ZIndex = 1
                            e.Parent = emberLayer
                            local ec = Instance.new("UICorner")
                            ec.CornerRadius = UDim.new(1, 0)
                            ec.Parent = e
                            local dur = math.random(40, 75) / 10
                            TweenService:Create(e, TweenInfo.new(dur, Enum.EasingStyle.Sine), {
                                Position = UDim2.new(math.clamp(x + math.random(-10, 10) / 100, 0, 1), 0, 0, -6),
                                BackgroundTransparency = 1,
                            }):Play()
                            task.wait(dur)
                            e:Destroy()
                        else
                            task.wait(1)
                        end
                    end
                end)
            end

            -- ✨ KILAU lewat (sheen merah-putih)
            local chatSheen = Instance.new("Frame")
            chatSheen.AnchorPoint = Vector2.new(0.5, 0.5)
            chatSheen.Position = UDim2.new(-0.2, 0, 0.5, 0)
            chatSheen.Size = UDim2.fromOffset(40, 600)
            chatSheen.Rotation = 20
            chatSheen.BackgroundColor3 = Color3.new(1, 1, 1)
            chatSheen.BackgroundTransparency = 0.95
            chatSheen.BorderSizePixel = 0
            chatSheen.ZIndex = 1
            chatSheen.Parent = chatFrame
            task.spawn(function()
                while chatSheen.Parent do
                    task.wait(5)
                    if chatAktif() then
                        chatSheen.Position = UDim2.new(-0.2, 0, 0.5, 0)
                        TweenService:Create(chatSheen, TweenInfo.new(1.6, Enum.EasingStyle.Quad), {
                            Position = UDim2.new(1.2, 0, 0.5, 0),
                        }):Play()
                    end
                end
            end)

            -- ⭐ SAFETY: kartu toggle & panel OFF otomatis hilang kalau chat tampil
            chatFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                showFrame.Visible = not chatFrame.Visible
                offFrame.Visible = not chatFrame.Visible
            end)

                        -- ═══ CHAT HEADER — CRIMSON + GOLD (MEWAH) ═══
            local chatHeader = Instance.new("Frame")
            chatHeader.Size = UDim2.new(1, 0, 0, 30)
            chatHeader.BackgroundColor3 = Color3.new(1, 1, 1)
            chatHeader.BorderSizePixel = 0
            chatHeader.ClipsDescendants = true
            chatHeader.ZIndex = 4
            chatHeader.Parent = chatFrame

            local chCorner = Instance.new("UICorner")
            chCorner.CornerRadius = UDim.new(0, 8)
            chCorner.Parent = chatHeader

            -- gradient merah yang "bernafas" (geser pelan kiri-kanan)
            local chGrad = Instance.new("UIGradient")
            chGrad.Rotation = 0
            chGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 6, 16)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(165, 20, 40)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 6, 16)),
            })
            chGrad.Parent = chatHeader

            -- border emas-merah berputar
            local chStroke = Instance.new("UIStroke")
            chStroke.Color = Color3.new(1, 1, 1)
            chStroke.Thickness = 1.3
            chStroke.Transparency = 0.15
            chStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            chStroke.Parent = chatHeader

            local chStrokeGrad = Instance.new("UIGradient")
            chStrokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PC_ACCENT),
                ColorSequenceKeypoint.new(0.5, PC_ACCENT2),
                ColorSequenceKeypoint.new(1, PC_ACCENT),
            })
            chStrokeGrad.Parent = chStroke

            -- gloss tipis atas
            local chGloss = Instance.new("Frame")
            chGloss.Size = UDim2.new(1, -16, 0, 1)
            chGloss.Position = UDim2.fromOffset(8, 1)
            chGloss.BackgroundColor3 = Color3.new(1, 1, 1)
            chGloss.BackgroundTransparency = 0.8
            chGloss.BorderSizePixel = 0
            chGloss.ZIndex = 4
            chGloss.Parent = chatHeader

            -- kilau lewat
            local chShine = Instance.new("Frame")
            chShine.AnchorPoint = Vector2.new(0.5, 0.5)
            chShine.Position = UDim2.new(-0.1, 0, 0.5, 0)
            chShine.Size = UDim2.fromOffset(26, 70)
            chShine.Rotation = 20
            chShine.BackgroundColor3 = Color3.new(1, 1, 1)
            chShine.BackgroundTransparency = 0.85
            chShine.BorderSizePixel = 0
            chShine.ZIndex = 4
            chShine.Parent = chatHeader

            -- garis emas bawah
            local chLine = Instance.new("Frame")
            chLine.Size = UDim2.new(1, -24, 0, 1)
            chLine.Position = UDim2.new(0, 12, 1, -1)
            chLine.BackgroundColor3 = PC_ACCENT2
            chLine.BorderSizePixel = 0
            chLine.ZIndex = 6
            chLine.Parent = chatHeader
            local chLineGrad = Instance.new("UIGradient")
            chLineGrad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 1),
            })
            chLineGrad.Parent = chLine

            -- dot live (emas, berdenyut)
            local chDot = Instance.new("Frame")
            chDot.Size = UDim2.fromOffset(7, 7)
            chDot.Position = UDim2.new(0, 12, 0.5, -3.5)
            chDot.BackgroundColor3 = PC_ACCENT2
            chDot.BorderSizePixel = 0
            chDot.ZIndex = 5
            chDot.Parent = chatHeader
            local chDotCorner = Instance.new("UICorner")
            chDotCorner.CornerRadius = UDim.new(1, 0)
            chDotCorner.Parent = chDot

            -- judul dengan shimmer emas
            local chTitle = Instance.new("TextLabel")
            chTitle.Size = UDim2.new(1, -150, 1, 0)
            chTitle.Position = UDim2.fromOffset(26, 0)
            chTitle.BackgroundTransparency = 1
            chTitle.Text = "LIVE CHAT · GLOBAL"
            chTitle.TextColor3 = Color3.new(1, 1, 1)
            chTitle.Font = Enum.Font.GothamBlack
            chTitle.TextSize = 10
            chTitle.TextXAlignment = Enum.TextXAlignment.Left
            chTitle.ZIndex = 5
            chTitle.Parent = chatHeader
            local chTitleGrad = Instance.new("UIGradient")
            chTitleGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 240)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 240, 240)),
                ColorSequenceKeypoint.new(0.5, PC_ACCENT2),
                ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 240, 240)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 240, 240)),
            })
            chTitleGrad.Parent = chTitle

            -- tombol HIDE (merah gelap + emas)
            local HIDE_BG = Color3.fromRGB(70, 10, 22)
            local HIDE_TX = Color3.fromRGB(255, 215, 160)

            local chHide = Instance.new("TextButton")
            chHide.Size = UDim2.fromOffset(58, 20)
            chHide.Position = UDim2.new(1, -66, 0.5, -10)
            chHide.BackgroundColor3 = HIDE_BG
            chHide.Text = "▼ HIDE"
            chHide.TextColor3 = HIDE_TX
            chHide.Font = Enum.Font.GothamBold
            chHide.TextSize = 9
            chHide.BorderSizePixel = 0
            chHide.AutoButtonColor = false
            chHide.ZIndex = 5
            chHide.Parent = chatHeader
            local chHideCorner = Instance.new("UICorner")
            chHideCorner.CornerRadius = UDim.new(0, 5)
            chHideCorner.Parent = chHide
            local chHideStroke = Instance.new("UIStroke")
            chHideStroke.Color = PC_ACCENT2
            chHideStroke.Thickness = 1
            chHideStroke.Transparency = 0.55
            chHideStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            chHideStroke.Parent = chHide

            chHide.MouseEnter:Connect(function()
                TweenService:Create(chHide, TweenInfo.new(0.15), {
                    BackgroundColor3 = PC_ACCENT, TextColor3 = Color3.new(1, 1, 1),
                }):Play()
            end)
            chHide.MouseLeave:Connect(function()
                TweenService:Create(chHide, TweenInfo.new(0.15), {
                    BackgroundColor3 = HIDE_BG, TextColor3 = HIDE_TX,
                }):Play()
            end)

            -- jumlah online (real-time)
            local playerOnlineLbl = Instance.new("TextLabel")
            playerOnlineLbl.AnchorPoint = Vector2.new(1, 0.5)
            playerOnlineLbl.Position = UDim2.new(1, -72, 0.5, 0)
            playerOnlineLbl.Size = UDim2.fromOffset(64, 16)
            playerOnlineLbl.BackgroundTransparency = 1
            playerOnlineLbl.Text = "... online"
            playerOnlineLbl.TextColor3 = Color3.fromRGB(255, 205, 150)
            playerOnlineLbl.Font = Enum.Font.GothamBold
            playerOnlineLbl.TextSize = 9
            playerOnlineLbl.TextXAlignment = Enum.TextXAlignment.Right
            playerOnlineLbl.ZIndex = 5
            playerOnlineLbl.Parent = chatHeader

            local function updateOnlineCount()
                if playerOnlineLbl.Parent then
                    local n = _G.VRILZ_Presence and _G.VRILZ_Presence.OnlineCount
                    playerOnlineLbl.Text = (n and tostring(n) or "...") .. " online"
                end
            end

            -- percikan emas naik
            local function headerSpark()
                local sz = math.random(2, 3)
                local x = math.random(5, 95) / 100
                local s = Instance.new("Frame")
                s.Size = UDim2.fromOffset(sz, sz)
                s.Position = UDim2.new(x, 0, 1, 2)
                s.BackgroundColor3 = (math.random() < 0.6) and PC_ACCENT2 or PC_ACCENT_GLOW
                s.BackgroundTransparency = 0.3
                s.BorderSizePixel = 0
                s.ZIndex = 4
                s.Parent = chatHeader
                local sc = Instance.new("UICorner")
                sc.CornerRadius = UDim.new(1, 0)
                sc.Parent = s
                local dur = math.random(10, 18) / 10
                TweenService:Create(s, TweenInfo.new(dur, Enum.EasingStyle.Sine), {
                    Position = UDim2.new(x + math.random(-5, 5) / 100, 0, 0, -3),
                    BackgroundTransparency = 1,
                }):Play()
                task.delay(dur, function() s:Destroy() end)
            end

            -- 1 loop buat semua animasi header (hemat)
            task.spawn(function()
                local lastShine, lastSpark, lastCount = 0, 0, 0
                while chatHeader.Parent do
                    local t = os.clock()
                    if chatAktif() then
                        chGrad.Offset = Vector2.new(math.sin(t * 0.8) * 0.3, 0)
                        chStrokeGrad.Rotation = (t * 90) % 360
                        chTitleGrad.Offset = Vector2.new(((t * 0.5) % 2) - 1, 0)
                        chDot.BackgroundTransparency = 0.3 + 0.3 * math.sin(t * 3.5)

                        if t - lastShine > 3.5 then
                            lastShine = t
                            chShine.Position = UDim2.new(-0.1, 0, 0.5, 0)
                            TweenService:Create(chShine, TweenInfo.new(1, Enum.EasingStyle.Quad), {
                                Position = UDim2.new(1.1, 0, 0.5, 0),
                            }):Play()
                        end
                        if t - lastSpark > 0.35 then
                            lastSpark = t
                            headerSpark()
                        end
                    end
                    if t - lastCount > 1 then
                        lastCount = t
                        updateOnlineCount()
                    end
                    task.wait(chatAktif() and 0.03 or 0.5)
                end
            end)

            -- ═══════════════════════════════════════════════════════════
            -- AREA CHAT — BACKGROUND MEWAH (CanvasGroup = efek 100% ke-clip)
            -- ═══════════════════════════════════════════════════════════
            local LIST_SIZE = UDim2.new(1, 0, 1, -(30 + 40 + 12))
            local LIST_POS  = UDim2.new(0, 0, 0, 30 + 6)

            -- border berputar merah-emas (di belakang, gak ngeblok scroll)
            local listBorder = Instance.new("Frame")
            listBorder.Size = LIST_SIZE
            listBorder.Position = LIST_POS
            listBorder.BackgroundTransparency = 1
            listBorder.BorderSizePixel = 0
            listBorder.ZIndex = 2
            listBorder.Parent = chatFrame
            Instance.new("UICorner", listBorder).CornerRadius = UDim.new(0, 12)
            local lbStroke = Instance.new("UIStroke")
            lbStroke.Color = Color3.new(1, 1, 1)
            lbStroke.Thickness = 1.3
            lbStroke.Transparency = 0.2
            lbStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            lbStroke.Parent = listBorder
            local borderGrad = Instance.new("UIGradient")
            borderGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PC_ACCENT),
                ColorSequenceKeypoint.new(0.3, Color3.fromRGB(60, 8, 16)),
                ColorSequenceKeypoint.new(0.5, PC_ACCENT2),
                ColorSequenceKeypoint.new(0.7, Color3.fromRGB(60, 8, 16)),
                ColorSequenceKeypoint.new(1, PC_ACCENT),
            })
            borderGrad.Parent = lbStroke

            -- background (CanvasGroup → clip ikut sudut bulat, efek gak bakal nongol keluar)
            local listBg = Instance.new("CanvasGroup")
            listBg.Name = "ChatListBg"
            listBg.Size = LIST_SIZE
            listBg.Position = LIST_POS
            listBg.BackgroundColor3 = Color3.new(1, 1, 1)
            listBg.BorderSizePixel = 0
            listBg.ZIndex = 3
            listBg.Parent = chatFrame
            Instance.new("UICorner", listBg).CornerRadius = UDim.new(0, 12)

            local bgGrad = Instance.new("UIGradient")
            bgGrad.Rotation = 125
            bgGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 10, 20)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 6, 11)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 3, 6)),
            })
            bgGrad.Parent = listBg

            local function fx(props)
                local f = Instance.new("Frame")
                f.BorderSizePixel = 0
                f.ZIndex = 3
                for k, v in pairs(props) do f[k] = v end
                f.Parent = listBg
                return f
            end
            local function fadeGrad(p, rot, seq)
                local g = Instance.new("UIGradient")
                g.Rotation = rot
                g.Transparency = seq
                g.Parent = p
                return g
            end
            local beamSeq = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.86),
                NumberSequenceKeypoint.new(1, 1),
            })

            -- aurora merah & emas yang goyang pelan
            local auroraA = fx({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0.5, 0, 2.2, 0), BackgroundColor3 = PC_ACCENT })
            fadeGrad(auroraA, 0, beamSeq)
            local auroraB = fx({ AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0.4, 0, 2.2, 0), BackgroundColor3 = PC_ACCENT2 })
            fadeGrad(auroraB, 0, NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.92),
                NumberSequenceKeypoint.new(1, 1),
            }))

            -- glow atas (merah) & bawah (emas)
            local topGlow = fx({ Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = PC_ACCENT })
            fadeGrad(topGlow, 90, NumberSequence.new(0.72, 1))
            local botGlow = fx({ AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = PC_ACCENT2 })
            fadeGrad(botGlow, 270, NumberSequence.new(0.85, 1))

            -- watermark VRILZHUB samar di tengah
            local wm = Instance.new("TextLabel")
            wm.AnchorPoint = Vector2.new(0.5, 0.5)
            wm.Position = UDim2.fromScale(0.5, 0.5)
            wm.Size = UDim2.new(1, 0, 0, 60)
            wm.Rotation = -6
            wm.BackgroundTransparency = 1
            wm.Text = "VRILZHUB"
            wm.TextColor3 = PC_ACCENT2
            wm.TextTransparency = 0.93
            wm.Font = Enum.Font.GothamBlack
            wm.TextSize = IS_MOBILE and 34 or 48
            wm.ZIndex = 3
            wm.Parent = listBg

            -- siku emas di 4 pojok
            local function bracket(sx, sy)
                local ap = Vector2.new(sx, sy)
                local pos = UDim2.new(sx, sx == 0 and 7 or -7, sy, sy == 0 and 7 or -7)
                fx({ AnchorPoint = ap, Position = pos, Size = UDim2.fromOffset(16, 2), BackgroundColor3 = PC_ACCENT2, BackgroundTransparency = 0.2 })
                fx({ AnchorPoint = ap, Position = pos, Size = UDim2.fromOffset(2, 16), BackgroundColor3 = PC_ACCENT2, BackgroundTransparency = 0.2 })
            end
            bracket(0, 0) bracket(1, 0) bracket(0, 1) bracket(1, 1)

            -- bintang kelap-kelip
            local bgStars = {}
            for i = 1, 16 do
                local s = fx({
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(math.random(4, 96) / 100, math.random(4, 96) / 100),
                    Size = UDim2.fromOffset(3, 3),
                    Rotation = 45,
                    BackgroundColor3 = (math.random() < 0.5) and PC_ACCENT2 or Color3.new(1, 1, 1),
                })
                bgStars[i] = { f = s, ph = math.random() * 6.28, sp = math.random(8, 20) / 10 }
            end

            -- kilau lewat
            local bgSheen = fx({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(-0.3, 0, 0.5, 0), Size = UDim2.new(0, 60, 2, 0), Rotation = 18, BackgroundColor3 = Color3.new(1, 1, 1) })
            fadeGrad(bgSheen, 0, NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.9),
                NumberSequenceKeypoint.new(1, 1),
            }))

            -- ember naik
            local function spawnEmber()
                local sz = math.random(2, 4)
                local x = math.random(3, 97) / 100
                local e = fx({
                    Size = UDim2.fromOffset(sz, sz),
                    Position = UDim2.new(x, 0, 1, 4),
                    BackgroundColor3 = (math.random() < 0.5) and PC_ACCENT_GLOW or PC_ACCENT2,
                    BackgroundTransparency = 0.35,
                })
                Instance.new("UICorner", e).CornerRadius = UDim.new(1, 0)
                local dur = math.random(35, 70) / 10
                TweenService:Create(e, TweenInfo.new(dur, Enum.EasingStyle.Sine), {
                    Position = UDim2.new(math.clamp(x + math.random(-8, 8) / 100, 0, 1), 0, 0, -6),
                    BackgroundTransparency = 1,
                }):Play()
                task.delay(dur, function() e:Destroy() end)
            end

            -- 1 loop animasi (berhenti kalau chat disembunyikan → hemat)
            task.spawn(function()
                local lastSheen, lastEmber = 0, 0
                while listBg.Parent do
                    if chatAktif() then
                        local t = os.clock()
                        auroraA.Position = UDim2.new(0.3 + math.sin(t * 0.35) * 0.2, 0, 0.5, 0)
                        auroraA.Rotation = 20 + math.sin(t * 0.4) * 10
                        auroraB.Position = UDim2.new(0.7 + math.cos(t * 0.3) * 0.2, 0, 0.5, 0)
                        auroraB.Rotation = -25 + math.cos(t * 0.45) * 10
                        borderGrad.Rotation = (t * 70) % 360
                        wm.TextTransparency = 0.92 + 0.03 * math.sin(t * 1.5)
                        for _, s in ipairs(bgStars) do
                            s.f.BackgroundTransparency = 0.2 + 0.75 * (0.5 + 0.5 * math.sin(t * s.sp + s.ph))
                        end
                        if t - lastSheen > 4.5 then
                            lastSheen = t
                            bgSheen.Position = UDim2.new(-0.3, 0, 0.5, 0)
                            TweenService:Create(bgSheen, TweenInfo.new(1.4, Enum.EasingStyle.Quad), {
                                Position = UDim2.new(1.3, 0, 0.5, 0),
                            }):Play()
                        end
                        if t - lastEmber > 0.45 then
                            lastEmber = t
                            spawnEmber()
                        end
                        task.wait(0.03)
                    else
                        task.wait(0.5)
                    end
                end
            end)

            -- List Pesan (sekarang transparan, nempel di atas background)
            local listFrame = Instance.new("ScrollingFrame")
            listFrame.Name = "ChatList"
            listFrame.Size = LIST_SIZE
            listFrame.Position = LIST_POS
            listFrame.BackgroundTransparency = 1
            listFrame.BorderSizePixel = 0
            listFrame.ScrollBarThickness = 3
            listFrame.ScrollBarImageColor3 = PC_ACCENT2
            listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
            listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
            listFrame.ScrollingEnabled = true
            listFrame.ScrollingDirection = Enum.ScrollingDirection.Y
            listFrame.ElasticBehavior = Enum.ElasticBehavior.Never
            listFrame.ZIndex = 4
            listFrame.Parent = chatFrame

            local lp = Instance.new("UIPadding")
            lp.PaddingTop = UDim.new(0, 8)
            lp.PaddingBottom = UDim.new(0, 8)
            lp.PaddingLeft = UDim.new(0, 8)
            lp.PaddingRight = UDim.new(0, 8)
            lp.Parent = listFrame

            local ll = Instance.new("UIListLayout")
            ll.Padding = UDim.new(0, 7)
            ll.SortOrder = Enum.SortOrder.LayoutOrder
            ll.Parent = listFrame

            local emptyLbl = Instance.new("TextLabel")
            emptyLbl.Size = UDim2.new(1, 0, 0, 40)
            emptyLbl.BackgroundTransparency = 1
            emptyLbl.Text = "No messages yet... say hi! 👋"
            emptyLbl.TextColor3 = Color3.fromRGB(130, 150, 180)
            emptyLbl.Font = Enum.Font.GothamSemibold
            emptyLbl.TextSize = 9
            emptyLbl.ZIndex = 5
            emptyLbl.Parent = listFrame

            -- Input
                        local inputBg = Instance.new("Frame")
            inputBg.Size = UDim2.new(1, 0, 0, 40)
            inputBg.Position = UDim2.new(0, 0, 1, -40)
            inputBg.BackgroundColor3 = Color3.new(1, 1, 1)
            inputBg.BorderSizePixel = 0
            inputBg.ZIndex = 4
            inputBg.Parent = chatFrame

            local ic = Instance.new("UICorner")
            ic.CornerRadius = UDim.new(0, 20)
            ic.Parent = inputBg

            local igrad = Instance.new("UIGradient")
            igrad.Rotation = 90
            igrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 34, 54)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 20, 34)),
            })
            igrad.Parent = inputBg

            local is_ = Instance.new("UIStroke")
            is_.Color = PC_ACCENT
            is_.Thickness = 1.2
            is_.Transparency = 0.6
            is_.Parent = inputBg

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, -72, 1, 0)
            box.Position = UDim2.fromOffset(12, 0)
            box.BackgroundTransparency = 1
            box.Text = ""
            box.PlaceholderText = "Type a message"
            box.PlaceholderColor3 = Color3.fromRGB(120, 140, 170)
            box.TextColor3 = Color3.fromRGB(230, 240, 255)
            box.Font = Enum.Font.GothamSemibold
            box.TextSize = 10
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.ClearTextOnFocus = false
            box.ZIndex = 5
            box.Parent = inputBg

            box.Focused:Connect(function()
                TweenService:Create(is_, TweenInfo.new(0.2), {Transparency = 0, Color = PC_ACCENT_GLOW}):Play()
            end)
            box.FocusLost:Connect(function()
                TweenService:Create(is_, TweenInfo.new(0.2), {Transparency = 0.6, Color = PC_ACCENT}):Play()
            end)
            -- placeholder animasi: Type a message. → .. → ... → ....
            task.spawn(function()
                local d = 0
                while box.Parent do
                    d = d % 4 + 1
                    box.PlaceholderText = "Type a message" .. string.rep(".", d)
                    task.wait(0.4)
                end
            end)

            local sendBtn = Instance.new("TextButton")
            sendBtn.Size = UDim2.fromOffset(56, 28)
            sendBtn.Position = UDim2.new(1, -62, 0.5, -14)
            sendBtn.BackgroundColor3 = PC_ACCENT
            sendBtn.Text = IS_MOBILE and "▶" or "SEND"
            sendBtn.TextColor3 = Color3.fromRGB(20, 26, 40)
            sendBtn.Font = Enum.Font.GothamBold
            sendBtn.TextSize = IS_MOBILE and 12 or 10
            sendBtn.AutoButtonColor = false
            sendBtn.BorderSizePixel = 0
            sendBtn.ZIndex = 5
            sendBtn.Parent = inputBg

            -- ⭐ COOLDOWN 10 DETIK + TIMER HITUNG MUNDUR
            local CHAT_COOLDOWN = 10
            local cooldownUntil = 0
            local cooldownRunning = false

            -- Timer label — tepat di kiri tombol SEND, selaras, gak rebutan
            local cooldownLbl = Instance.new("TextLabel")
            cooldownLbl.Name = "CooldownTimer"
            cooldownLbl.AnchorPoint = Vector2.new(1, 0.5)
            cooldownLbl.Position = UDim2.new(1, -62 - 6, 0.5, 0)  -- 62 = lebar SEND, gap 6px
            cooldownLbl.Size = UDim2.fromOffset(44, 20)
            cooldownLbl.BackgroundTransparency = 1
            cooldownLbl.Text = ""
            cooldownLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            cooldownLbl.Font = Enum.Font.GothamBold
            cooldownLbl.TextSize = IS_MOBILE and 11 or 10
            cooldownLbl.TextXAlignment = Enum.TextXAlignment.Right
            cooldownLbl.TextYAlignment = Enum.TextYAlignment.Center
            cooldownLbl.Visible = false
            cooldownLbl.ZIndex = 6
            cooldownLbl.Parent = inputBg

            -- Geser box biar gak ketiban timer
            box.Size = UDim2.new(1, -(72 + 50), 1, 0)  -- 72 = SEND + gap, 50 = timer + gap

            local sc = Instance.new("UICorner")
            sc.CornerRadius = UDim.new(1, 0)
            sc.Parent = sendBtn

            local scGrad = Instance.new("UIGradient")
            scGrad.Rotation = 90
            scGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PC_ACCENT_GLOW),
                ColorSequenceKeypoint.new(1, PC_ACCENT),
            })
            scGrad.Parent = sendBtn

            sendBtn.MouseEnter:Connect(function()
                TweenService:Create(sendBtn, TweenInfo.new(0.15), {
                    BackgroundColor3 = PC_ACCENT_GLOW,
                }):Play()
            end)
            sendBtn.MouseLeave:Connect(function()
                TweenService:Create(sendBtn, TweenInfo.new(0.15), {
                    BackgroundColor3 = PC_ACCENT,
                }):Play()
            end)
            -- ❌ efek gagal kirim (pesan kosong): tombol jadi FAILED + getar
            local SEND_POS = sendBtn.Position
            local SEND_TEXT = IS_MOBILE and "▶" or "SEND"
            local SEND_SIZE = IS_MOBILE and 12 or 10
            local failBusy = false
            local function failSend()
                if failBusy then return end
                failBusy = true
                notify("✕ Write a message first!", "error")
                task.spawn(function()
                    sendBtn.Text = "FAILED"
                    sendBtn.TextSize = 9
                    sendBtn.TextColor3 = Color3.new(1, 1, 1)
                    sendBtn.BackgroundColor3 = Color3.fromRGB(150, 10, 25)
                    is_.Color = Color3.fromRGB(255, 60, 75)
                    is_.Transparency = 0

                    -- getar kiri-kanan
                    for _, dx in ipairs({ -7, 7, -6, 6, -4, 4, -2, 2, 0 }) do
                        sendBtn.Position = SEND_POS + UDim2.fromOffset(dx, 0)
                        task.wait(0.035)
                    end
                    sendBtn.Position = SEND_POS

                    task.wait(1.1)
                    if not sendBtn.Parent then return end
                    sendBtn.Text = SEND_TEXT
                    sendBtn.TextSize = SEND_SIZE
                    sendBtn.TextColor3 = Color3.fromRGB(20, 26, 40)
                    TweenService:Create(sendBtn, TweenInfo.new(0.2), { BackgroundColor3 = PC_ACCENT }):Play()
                    TweenService:Create(is_, TweenInfo.new(0.2), { Color = PC_ACCENT, Transparency = 0.6 }):Play()
                    failBusy = false
                end)
            end

            -- ═══════════════════════════════════════════════════════════
            -- RENDER MESSAGE — Bubble tipis gradient, avatar ring tipis
            -- ═══════════════════════════════════════════════════════════
            local function scrollBottom()
                task.defer(function()
                    listFrame.CanvasPosition = Vector2.new(0, listFrame.AbsoluteCanvasSize.Y)
                end)
            end
            -- lebar maksimal bubble, ikut ukuran list (window bisa di-resize)
            local sizeCons = {}
            local function bubbleMaxW()
                local w = listFrame.AbsoluteSize.X
                if w < 50 then w = 300 end
                local av = IS_MOBILE and 24 or 28
                return math.max(110, math.floor((w - 16) * 0.86) - av - 6)
            end
            listFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local m = bubbleMaxW()
                for i = #sizeCons, 1, -1 do
                    local s = sizeCons[i]
                    if s.c.Parent then
                        s.c.MaxSize = Vector2.new(m - s.off, 9999)
                    else
                        table.remove(sizeCons, i)
                    end
                end
            end)

local bubbleFx = {}

task.spawn(function()
    while listFrame.Parent do
        if chatAktif() then
            local now = os.clock()
            local top = listFrame.AbsolutePosition.Y
            local bottom = top + listFrame.AbsoluteSize.Y

            for i = #bubbleFx, 1, -1 do
                local f = bubbleFx[i]
                if not f.bubble.Parent then
                    table.remove(bubbleFx, i)
                else
                    local y = f.bubble.AbsolutePosition.Y
                    local t = now - f.start
                    -- cuma animasikan bubble yang ada di layar
                    if t > 0 and y < bottom and y + f.bubble.AbsoluteSize.Y > top then
                        f.grad.Offset = Vector2.new((t / 1.8) % 1 * 2 - 1, 0)
                        local k = 0.5 - 0.5 * math.cos(t * math.pi)
                        f.stroke.Transparency = 0.55 - 0.5 * k
                        f.stroke.Thickness = 1 + 0.8 * k
                    end
                end
            end
            task.wait(0.03)
        else
            task.wait(0.5)
        end
    end
end)

                        local function renderMessage(msg)
                if emptyLbl.Parent then emptyLbl:Destroy() end

                local isMe = (msg.userId == LocalPlayer.UserId)
                local isOwner = (OWNER_IDS[msg.userId] == true)
                local avSize = IS_MOBILE and 24 or 28

                local ACC, bgTop, bgBot
                if isOwner then
                    ACC = Color3.fromRGB(255, 205, 100)
                    bgTop, bgBot = Color3.fromRGB(74, 54, 20), Color3.fromRGB(30, 22, 10)
                elseif isMe then
                    ACC = Color3.fromRGB(255, 95, 110)
                    bgTop, bgBot = Color3.fromRGB(100, 16, 30), Color3.fromRGB(42, 8, 15)
                else
                    ACC = Color3.fromRGB(240, 150, 160)
                    bgTop, bgBot = Color3.fromRGB(44, 15, 22), Color3.fromRGB(21, 8, 12)
                end

                local function mk(class, props, parent)
                    local o = Instance.new(class)
                    for k, v in pairs(props) do o[k] = v end
                    o.Parent = parent
                    return o
                end
                local function round(p, r) mk("UICorner", { CornerRadius = UDim.new(0, r) }, p) end

                msgCounter = msgCounter + 1
                local row = mk("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = msgCounter,
                    ZIndex = 5,
                }, listFrame)
                mk("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = isMe and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, row)

                -- AVATAR (ring gradient merah-emas)
                local avRing = mk("Frame", {
                    Size = UDim2.fromOffset(avSize, avSize),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    LayoutOrder = isMe and 2 or 1,
                    ZIndex = 6,
                }, row)
                round(avRing, avSize)
                mk("UIGradient", {
                    Rotation = 45,
                    Color = ColorSequence.new(ACC, isOwner and Color3.fromRGB(255, 140, 60) or PC_ACCENT2),
                }, avRing)
                local avImg = mk("ImageLabel", {
                    Size = UDim2.new(1, -3, 1, -3),
                    Position = UDim2.fromOffset(1, 1),
                    BackgroundColor3 = PC_BG_TOP,
                    BorderSizePixel = 0,
                    Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(msg.userId) .. "&w=100&h=100",
                    ZIndex = 7,
                }, avRing)
                round(avImg, avSize)

                                -- BUBBLE (lebar ngikutin pesan, max ~86% list)
                local maxW = bubbleMaxW()
                local bubble = mk("Frame", {
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    LayoutOrder = isMe and 1 or 2,
                    ZIndex = 6,
                }, row)
                local bCon = mk("UISizeConstraint", { MaxSize = Vector2.new(maxW, 9999) }, bubble)
                table.insert(sizeCons, { c = bCon, off = 0 })
                round(bubble, 10)
                mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(bgTop, bgBot) }, bubble)
                local bStroke = mk("UIStroke", {
                    Color = ACC, Thickness = 1, Transparency = 1,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                }, bubble)

                -- garis aksen samping
                round(mk("Frame", {
                    Size = UDim2.new(0, 2, 1, -12),
                    Position = isMe and UDim2.new(1, -4, 0, 6) or UDim2.fromOffset(2, 6),
                    BackgroundColor3 = ACC,
                    BorderSizePixel = 0,
                    ZIndex = 8,
                }, bubble), 2)

                local inner = mk("Frame", {
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    ZIndex = 7,
                }, bubble)
                mk("UIPadding", {
                    PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
                }, inner)
                mk("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = isMe and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left,
                }, inner)

                -- BARIS NAMA + BADGE + JAM (pendek, ngikutin isi)
                local head = mk("Frame", {
                    Size = UDim2.fromOffset(0, 13),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    ZIndex = 8,
                }, inner)
                mk("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 5),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, head)

                local function censorName(n)
                    n = tostring(n or "")
                    if n == "" then return "**" end
                    return n:sub(1, 2) .. "***"
                end
                local shownName = isOwner and msg.displayName
                    or (isMe and "You" or censorName(msg.displayName))

                mk("TextLabel", {
                    Size = UDim2.new(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Text = shownName,
                    TextColor3 = ACC,
                    Font = Enum.Font.GothamBlack,
                    TextSize = IS_MOBILE and 9 or 10,
                    LayoutOrder = 1,
                    ZIndex = 9,
                }, head)

                -- ✔ CENTANG MERAH PUTIH, CEKLIS TERGAMBAR (khusus owner)
                if isOwner then
                    local RED   = Color3.fromRGB(235, 40, 55)
                    local WHITE = Color3.fromRGB(250, 238, 240)

                    local holder = mk("Frame", {
                        Size = UDim2.fromOffset(12, 12),
                        BackgroundTransparency = 1,
                        LayoutOrder = 1,
                        ZIndex = 9,
                    }, head)

                    -- badge bergerigi + kilau putih
                    for _, rot in ipairs({ 0, 45 }) do
                        local seal = mk("Frame", {
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5, 0.5),
                            Size = UDim2.fromOffset(10, 10),
                            Rotation = rot,
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            BorderSizePixel = 0,
                            ZIndex = 9,
                        }, holder)
                        round(seal, 3)

                        local grad = mk("UIGradient", {
                            Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0, RED),
                                ColorSequenceKeypoint.new(0.35, RED),
                                ColorSequenceKeypoint.new(0.5, WHITE),
                                ColorSequenceKeypoint.new(0.65, RED),
                                ColorSequenceKeypoint.new(1, RED),
                            }),
                            Rotation = -rot,
                            Offset = Vector2.new(-1, 0),
                        }, seal)
                        TweenService:Create(grad,
                            TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
                            { Offset = Vector2.new(1, 0) }):Play()
                    end

                    -- garis ceklis (koordinat dalam kotak 12x12)
                    local function line(x1, y1, x2, y2)
                        local dx, dy = x2 - x1, y2 - y1
                        local len = math.sqrt(dx * dx + dy * dy)
                        local f = mk("Frame", {
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Rotation = math.deg(math.atan2(dy, dx)),
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            BorderSizePixel = 0,
                            Visible = false,
                            ZIndex = 10,
                        }, holder)
                        round(f, 1)
                        mk("UIStroke", {
                            Color = Color3.fromRGB(95, 10, 20),
                            Thickness = 0.5,
                            Transparency = 0.3,
                        }, f)

                        local from = {
                            Position = UDim2.fromScale(x1 / 12, y1 / 12),
                            Size = UDim2.fromScale(0, 1.6 / 12),
                        }
                        local to = {
                            Position = UDim2.fromScale((x1 + x2) / 24, (y1 + y2) / 24),
                            Size = UDim2.fromScale(len / 12, 1.6 / 12),
                        }

                        return function(time)
                            f.Position, f.Size, f.Visible = from.Position, from.Size, true
                            TweenService:Create(f, TweenInfo.new(time, Enum.EasingStyle.Linear), to):Play()
                            task.wait(time)
                        end, f
                    end

                    local drawA, lineA = line(3, 6.2, 5.2, 8.4)
                    local drawB, lineB = line(5.2, 8.4, 9, 4.2)

                    task.spawn(function()
                        task.wait() -- tunggu badge masuk layar
                        while holder.Parent do
                            lineA.Visible, lineB.Visible = false, false
                            drawA(0.15)
                            drawB(0.25)
                            task.wait(1.6)
                        end
                    end)
                end

                local function pill(text, col, order)
                    local p = mk("TextLabel", {
                        Size = UDim2.new(0, 0, 0, 11),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = col,
                        BackgroundTransparency = 0.82,
                        Text = text,
                        TextColor3 = col,
                        Font = Enum.Font.GothamBold,
                        TextSize = 7,
                        LayoutOrder = order,
                        ZIndex = 9,
                    }, head)
                    round(p, 4)
                    mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, p)
                    mk("UIStroke", {
                        Color = col, Thickness = 1, Transparency = 0.6,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    }, p)
                end

                if isOwner then pill("👑 OWNER", Color3.fromRGB(255, 205, 100), 2) end
                local tag = (msg.scriptTag and msg.scriptTag ~= "") and msg.scriptTag or nil
                if tag then pill(tag, Color3.fromRGB(255, 170, 120), 3) end

                mk("TextLabel", {
                    Size = UDim2.new(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Text = msg.time or "",
                    TextColor3 = Color3.fromRGB(176, 130, 138),
                    Font = Enum.Font.GothamSemibold,
                    TextSize = IS_MOBILE and 7 or 8,
                    LayoutOrder = 9,
                    ZIndex = 9,
                }, head)

                -- ISI PESAN (auto lebar, wrap kalau kepanjangan)
                local body = mk("TextLabel", {
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    Text = msg.text,
                    TextColor3 = Color3.fromRGB(250, 238, 240),
                    TextTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    TextSize = IS_MOBILE and 9 or 10,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    LayoutOrder = 2,
                    ZIndex = 8,
                }, inner)
                local tCon = mk("UISizeConstraint", { MaxSize = Vector2.new(maxW - 20, 9999) }, body)
                table.insert(sizeCons, { c = tCon, off = 20 })

                                -- fade-in
                local ti = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                TweenService:Create(bubble, ti, { BackgroundTransparency = 0.05 }):Play()
                TweenService:Create(bStroke, ti, { Transparency = 0.55 }):Play()
                TweenService:Create(body, ti, { TextTransparency = 0 }):Play()

                -- ✨ 1. TEKS BERKILAU
body.TextColor3 = Color3.new(1, 1, 1)

local base = Color3.fromRGB(250, 238, 240)
local textGrad = mk("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, base),
        ColorSequenceKeypoint.new(0.35, base),
        ColorSequenceKeypoint.new(0.5, ACC),
        ColorSequenceKeypoint.new(0.65, base),
        ColorSequenceKeypoint.new(1, base),
    }),
    Offset = Vector2.new(-1, 0),
}, body)

table.insert(bubbleFx, {
    bubble = bubble, stroke = bStroke, grad = textGrad,
    start = os.clock() + 0.35,
})

-- batasi 40 pesan di layar biar nggak menumpuk
local rows = {}
for _, c in ipairs(listFrame:GetChildren()) do
    if c:IsA("Frame") then table.insert(rows, c) end
end
table.sort(rows, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
for i = 1, #rows - 40 do
    rows[i]:Destroy()
end

                scrollBottom()
            end

            -- Hydrate
            for _, m in ipairs(Shared.LiveChat_Messages) do
                renderMessage(m)
            end

            ChatClient.onMessage(function(msg)
                if chatShown then
                    renderMessage(msg)
                end
            end)

            -- Send
                        local function doSend()
                local now = os.clock()
                if now < cooldownUntil then
                    local left = math.ceil(cooldownUntil - now)
                    notify("⏳ Wait " .. left .. " more seconds", "warning")
                    return
                end

                local text = box.Text
                if text:gsub("%s+", "") == "" then
                    failSend()
                    return
                end

                sendBtn.Text = "..."
                sendBtn.Active = false

                task.spawn(function()
                    local ok, err = ChatClient.send(text)
                    if ok then
                        box.Text = ""

                        -- Mulai cooldown 10 detik
                        cooldownUntil = os.clock() + CHAT_COOLDOWN
                        cooldownRunning = true
                        cooldownLbl.Visible = true

                        -- Timer hitung mundur
                        task.spawn(function()
                            while cooldownRunning do
                                local left = math.ceil(cooldownUntil - os.clock())
                                if left <= 0 then
                                    cooldownLbl.Visible = false
                                    cooldownLbl.Text = ""
                                    cooldownRunning = false
                                    sendBtn.Active = true
                                    break
                                end
                                cooldownLbl.Text = tostring(left) .. "s"
                                task.wait(0.2)
                            end
                        end)
                    else
                        notify("Chat: " .. tostring(err), "error")
                        sendBtn.Active = true
                    end
                    sendBtn.Text = IS_MOBILE and "▶" or "SEND"
                end)
            end

            sendBtn.MouseButton1Click:Connect(doSend)
            box.FocusLost:Connect(function(enter)
                if enter then doSend() end
            end)

            -- ═══════════════════════════════════════════════════════════
            -- OPEN / CLOSE
            -- ═══════════════════════════════════════════════════════════
            local toggleToken = 0

            local function openChat()
                if chatShown then return end
                chatShown = true
                toggleToken = toggleToken + 1
                local my = toggleToken

                offFrame.Visible = false
                setToggleVisual(true)          -- switch geser ke ON dulu

                task.delay(0.35, function()    -- baru kartu toggle disembunyikan
                    if my ~= toggleToken or not chatShown then return end
                    showFrame.Visible = false
                    chatFrame.Visible = true
                    ChatClient.lastPoll = 0
                    pcall(function()
                        if ChatClient and ChatClient.start then ChatClient.start() end
                    end)
                    task.defer(scrollBottom)
                end)
            end

            local function closeChat()
                if not chatShown then return end
                chatShown = false
                toggleToken = toggleToken + 1

                chatFrame.Visible = false
                showFrame.Visible = true       -- kartu toggle muncul lagi
                offFrame.Visible = true
                setToggleVisual(false)
            end

            heroCard.MouseButton1Click:Connect(function()
                if chatShown then
                    closeChat()
                else
                    openChat()
                    notify("💬 Live Chat: ON", "success")
                end
            end)

            chHide.MouseButton1Click:Connect(function()
                closeChat()
                notify("💬 Live Chat: OFF", "info")
            end)
ChatClient.isVisible = function()
    return chatShown and liveChatPage.Visible and main.Visible
end
    end

-- ============================================================
-- 🛒 SHOP TAB — Auto Sell / Upgrade Rod / Buy Skin
-- ============================================================
do
    local shopPage, shopLeft, shopRight = createTwoColumnPage("Shop")
    pages.Shop = shopPage

    -- ═══ KIRI: AUTO SELL ═══
    local sellCard, sellContent = makeCard(shopLeft, "💰 AUTO SELL", 1)

    local sellDesc = Instance.new("TextLabel")
    sellDesc.Size = UDim2.new(1, 0, 0, 26)
    sellDesc.BackgroundTransparency = 1
    sellDesc.Text = "Auto-sell fish by rarity. Select rarities below first."
    sellDesc.TextColor3 = C.Muted
    sellDesc.Font = Enum.Font.GothamSemibold
    sellDesc.TextSize = CFG.FONT_MUTED
    sellDesc.TextWrapped = true
    sellDesc.TextXAlignment = Enum.TextXAlignment.Left
    sellDesc.LayoutOrder = 1
    sellDesc.Parent = sellContent
    registerTheme(sellDesc, "Muted", "TextColor3")

    makeToggle(sellContent, "Enable Auto Sell", false, function(v)
        Shared.Shop_AutoSell_Enabled = v
        if v then notify("💰 Auto Sell: ON", "success")
        else notify("💰 Auto Sell: OFF", "info") end
    end, "Shop_AutoSell_Enabled")

    -- ⭐ Dropdown rarity — DEFAULT NONE
    local rarityHint = Instance.new("TextLabel")
    rarityHint.Size = UDim2.new(1, 0, 0, 16)
    rarityHint.BackgroundTransparency = 1
    rarityHint.Text = "Rarities to sell:"
    rarityHint.TextColor3 = C.Muted
    rarityHint.Font = Enum.Font.GothamSemibold
    rarityHint.TextSize = CFG.FONT_MUTED
    rarityHint.TextXAlignment = Enum.TextXAlignment.Left
    rarityHint.LayoutOrder = 2
    rarityHint.Parent = sellContent
    registerTheme(rarityHint, "Muted", "TextColor3")

    local rarityHolder = Instance.new("Frame")
    rarityHolder.Size = UDim2.new(1, 0, 0, CFG.DROPDOWN_H)
    rarityHolder.BackgroundTransparency = 1
    rarityHolder.LayoutOrder = 3
    rarityHolder.Parent = sellContent

    local sellRarityItems = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "SECRET", "FORGOTTEN" }

    -- ⭐ DEFAULT: SEMUA FALSE
    if not Shared.Shop_SellRarity then
        Shared.Shop_SellRarity = {}
        for _, r in ipairs(sellRarityItems) do
            Shared.Shop_SellRarity[r] = false
        end
    end

    makeDropdownMulti(rarityHolder, sellRarityItems, Shared.Shop_SellRarity, nil, function(t)
        local cnt = 0
        for _, v in pairs(t) do if v == true then cnt = cnt + 1 end end
        if cnt == 0 then
            notify("⚠️ Select at least 1 rarity", "warning")
        end
    end)

    -- Status + stats
    local sellStatusLbl = Instance.new("TextLabel")
    sellStatusLbl.Size = UDim2.new(1, 0, 0, 16)
    sellStatusLbl.BackgroundTransparency = 1
    sellStatusLbl.Text = "Status: Idle"
    sellStatusLbl.TextColor3 = C.Muted
    sellStatusLbl.Font = Enum.Font.GothamSemibold
    sellStatusLbl.TextSize = CFG.FONT_MUTED
    sellStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
    sellStatusLbl.LayoutOrder = 4
    sellStatusLbl.Parent = sellContent
    registerTheme(sellStatusLbl, "Muted", "TextColor3")

    task.spawn(function()
        while sellStatusLbl.Parent do
            task.wait(0.5)
            local SS = _G.VRILZ_ShopState
            if SS then
                local st = SS.stats or {}
                sellStatusLbl.Text = string.format("%s | Sold:%d +%d Coins",
                    SS.status or "Idle", st.sold or 0, st.koinsEarned or 0)
            end
        end
    end)

    -- ═══ KANAN: UPGRADE ROD + BUY SKIN ═══
    local rodCard, rodContent = makeCard(shopRight, "⚙️ AUTO UPGRADE ROD", 1)
    local rodDesc = Instance.new("TextLabel")
    rodDesc.Size = UDim2.new(1, 0, 0, 26)
    rodDesc.BackgroundTransparency = 1
    rodDesc.Text = "Automatically buy new rods you don't own yet."
    rodDesc.TextColor3 = C.Muted
    rodDesc.Font = Enum.Font.GothamSemibold
    rodDesc.TextSize = CFG.FONT_MUTED
    rodDesc.TextWrapped = true
    rodDesc.TextXAlignment = Enum.TextXAlignment.Left
    rodDesc.LayoutOrder = 1
    rodDesc.Parent = rodContent
    registerTheme(rodDesc, "Muted", "TextColor3")

    makeToggle(rodContent, "Enable Auto Upgrade Rod", false, function(v)
        Shared.Shop_AutoUpgradeRod_Enabled = v
        if v then notify("⚙️ Upgrade Rod: ON", "success")
        else notify("⚙️ Upgrade Rod: OFF", "info") end
    end, "Shop_AutoUpgradeRod_Enabled")

    local skinCard, skinContent = makeCard(shopRight, "🎨 AUTO BUY SKIN", 2)
    local skinDesc = Instance.new("TextLabel")
    skinDesc.Size = UDim2.new(1, 0, 0, 26)
    skinDesc.BackgroundTransparency = 1
    skinDesc.Text = "Automatically buy affordable skins you don't own yet."
    skinDesc.TextColor3 = C.Muted
    skinDesc.Font = Enum.Font.GothamSemibold
    skinDesc.TextSize = CFG.FONT_MUTED
    skinDesc.TextWrapped = true
    skinDesc.TextXAlignment = Enum.TextXAlignment.Left
    skinDesc.LayoutOrder = 1
    skinDesc.Parent = skinContent
    registerTheme(skinDesc, "Muted", "TextColor3")

    makeToggle(skinContent, "Enable Auto Buy Skin", false, function(v)
        Shared.Shop_AutoBuySkin_Enabled = v
        if v then notify("🎨 Buy Skin: ON", "success")
        else notify("🎨 Buy Skin: OFF", "info") end
    end, "Shop_AutoBuySkin_Enabled")
end

-- ============================================================
-- 👤 TP PLAYER TAB — v5 (badge result: Success / Failed + UI)
-- ============================================================
do
    local tpPlayerPage = Instance.new("Frame")
    tpPlayerPage.Name = "TpPlayer"
    tpPlayerPage.Size = UDim2.fromScale(1, 1)
    tpPlayerPage.BackgroundTransparency = 1
    tpPlayerPage.BorderSizePixel = 0
    tpPlayerPage.Visible = false
    tpPlayerPage.ZIndex = 7
    tpPlayerPage.Parent = pageHolder
    pages.TpPlayer = tpPlayerPage

    -- ========================================================
    -- HEADER
    -- ========================================================
    local headerWrap = Instance.new("Frame")
    headerWrap.Size = UDim2.new(1, -20, 0, 48)
    headerWrap.Position = UDim2.fromOffset(10, 6)
    headerWrap.BackgroundTransparency = 1
    headerWrap.ZIndex = 8
    headerWrap.Parent = tpPlayerPage

    local tpHeader = Instance.new("TextLabel")
    tpHeader.Size = UDim2.new(1, 0, 0, 24)
    tpHeader.Position = UDim2.fromOffset(0, 0)
    tpHeader.BackgroundTransparency = 1
    tpHeader.Text = "👤  TP PLAYER"
    tpHeader.TextColor3 = C.Text
    tpHeader.Font = Enum.Font.GothamBold
    tpHeader.TextSize = IS_MOBILE and 13 or 15
    tpHeader.TextXAlignment = Enum.TextXAlignment.Left
    tpHeader.Active = false
    tpHeader.Selectable = false
    tpHeader.ZIndex = 8
    tpHeader.Parent = headerWrap
    registerTheme(tpHeader, "Text", "TextColor3")

    local tpInfo = Instance.new("TextLabel")
    tpInfo.Size = UDim2.new(1, 0, 0, 18)
    tpInfo.Position = UDim2.fromOffset(0, 24)
    tpInfo.BackgroundTransparency = 1
    tpInfo.Text = "Loading players..."
    tpInfo.TextColor3 = C.Muted
    tpInfo.Font = Enum.Font.GothamSemibold
    tpInfo.TextSize = CFG.FONT_MUTED
    tpInfo.TextXAlignment = Enum.TextXAlignment.Left
    tpInfo.Active = false
    tpInfo.Selectable = false
    tpInfo.ZIndex = 8
    tpInfo.Parent = headerWrap
    registerTheme(tpInfo, "Muted", "TextColor3")

    -- ========================================================
    -- PLAYER LIST
    -- ========================================================
    local tpList = Instance.new("ScrollingFrame")
    tpList.Name = "PlayerList"
    tpList.Size = UDim2.new(1, -20, 1, -70)
    tpList.Position = UDim2.fromOffset(10, 60)
    tpList.BackgroundTransparency = 1
    tpList.BorderSizePixel = 0
    tpList.ScrollBarThickness = 4
    tpList.ScrollBarImageColor3 = C.Accent
    tpList.CanvasSize = UDim2.new(0, 0, 0, 0)
    tpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tpList.ScrollingDirection = Enum.ScrollingDirection.Y
    tpList.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
    tpList.ZIndex = 8
    tpList.Parent = tpPlayerPage
    registerTheme(tpList, "Accent", "ScrollBarImageColor3")

    local tpLayout = Instance.new("UIListLayout")
    tpLayout.Padding = UDim.new(0, 8)
    tpLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tpLayout.Parent = tpList

    local tpPadding = Instance.new("UIPadding")
    tpPadding.PaddingBottom = UDim.new(0, 10)
    tpPadding.PaddingTop = UDim.new(0, 4)
    tpPadding.Parent = tpList

    local playerRows = {}

    local function makePassive(gui)
        pcall(function() gui.Active = false end)
        pcall(function() gui.Selectable = false end)
    end

    -- ========================================================
    -- BADGE STATE — text lengkap: TP / ... / Success / Failed
    -- ========================================================
    local function setBadgeState(badge, label, state)
        if not badge or not badge.Parent then return end

        if state == "idle" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = C.Accent, BackgroundTransparency = 0.05}):Play()
            label.Text = "TP"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 10 or 11
            if badge:FindFirstChild("UIGradient") then
                badge.UIGradient.Enabled = true
            end

        elseif state == "loading" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(255, 190, 70), BackgroundTransparency = 0}):Play()
            label.Text = "..."
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 11 or 12

        elseif state == "success" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(60, 200, 110), BackgroundTransparency = 0}):Play()
            label.Text = "Success"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 9 or 10
            task.delay(1.4, function()
                if badge and badge.Parent and label and label.Parent then
                    setBadgeState(badge, label, "idle")
                end
            end)

        elseif state == "failed" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(230, 70, 70), BackgroundTransparency = 0}):Play()
            label.Text = "Failed"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 9 or 10
            task.delay(1.4, function()
                if badge and badge.Parent and label and label.Parent then
                    setBadgeState(badge, label, "idle")
                end
            end)
        end
    end

    -- ========================================================
    -- TELEPORT
    -- ========================================================
    local RunService = game:GetService("RunService")
    local tpToken = 0

    local function teleportBehind(targetPlayer, badge, badgeLabel)
        if not targetPlayer or targetPlayer == LocalPlayer then
            return false
        end

        local myChar = LocalPlayer.Character
        if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then
            notify("❌ Your character is not ready", "error")
            setBadgeState(badge, badgeLabel, "failed")
            return false
        end

        local targetChar = targetPlayer.Character
        if not targetChar or not targetChar:FindFirstChild("HumanoidRootPart") then
            notify("❌ " .. targetPlayer.DisplayName .. " is not spawned yet", "error")
            setBadgeState(badge, badgeLabel, "failed")
            return false
        end

        tpToken += 1
        local myToken = tpToken
        setBadgeState(badge, badgeLabel, "loading")

        task.spawn(function()
            local success = false

            -- Phase 1: stream
            if workspace.StreamingEnabled then
                pcall(function()
                    LocalPlayer:RequestStreamAroundAsync(
                        targetPlayer.Character and targetPlayer.Character.HumanoidRootPart.Position
                        or Vector3.zero
                    )
                end)
                for _ = 1, 6 do
                    if tpToken ~= myToken then return end
                    RunService.Heartbeat:Wait()
                end
            end

            -- Phase 2: re-fetch
            myChar = LocalPlayer.Character
            targetChar = targetPlayer.Character
            if not myChar or not myChar:FindFirstChild("HumanoidRootPart")
                or not targetChar or not targetChar:FindFirstChild("HumanoidRootPart") then
                notify("❌ Target disappeared during teleport", "error")
                setBadgeState(badge, badgeLabel, "failed")
                return
            end

            local myRoot = myChar.HumanoidRootPart
            local targetRoot = targetChar.HumanoidRootPart

            local myHum = myChar:FindFirstChildOfClass("Humanoid")
            if myHum then myHum.Sit = false end

            local destCF = targetRoot.CFrame * CFrame.new(0, 0, 3)
            local startPos = myRoot.CFrame.Position
            local dist = (destCF.Position - startPos).Magnitude

            -- Phase 3: step teleport
            local stepSize = 20
            local steps = math.clamp(math.ceil(dist / stepSize), 1, 80)

            for i = 1, steps do
                if tpToken ~= myToken then return end
                if not myRoot or not myRoot.Parent then
                    setBadgeState(badge, badgeLabel, "failed")
                    return
                end

                local t = i / steps
                local eased = 1 - (1 - t) ^ 2
                local pos = startPos:Lerp(destCF.Position, eased)

                myRoot.CFrame = CFrame.new(pos) * (myRoot.CFrame - myRoot.CFrame.Position)
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero

                RunService.Heartbeat:Wait()
            end

            if tpToken ~= myToken then return end

            -- Phase 4: final snap
            for _ = 1, 8 do
                if tpToken ~= myToken then return end
                if myRoot and myRoot.Parent then
                    myRoot.CFrame = destCF
                    myRoot.AssemblyLinearVelocity = Vector3.zero
                    myRoot.AssemblyAngularVelocity = Vector3.zero
                end
                RunService.Heartbeat:Wait()
            end

            -- Verify
            if myRoot and myRoot.Parent and targetRoot and targetRoot.Parent then
                local finalDist = (myRoot.Position - targetRoot.Position).Magnitude
                success = finalDist < 15
            end

            if success then
                setBadgeState(badge, badgeLabel, "success")
                notify("✓ Teleported behind " .. targetPlayer.DisplayName, "success")
            else
                setBadgeState(badge, badgeLabel, "failed")
                notify("✗ Teleport failed — target moved or out of range", "error")
            end
        end)

        return true
    end

    -- ========================================================
    -- CREATE PLAYER ROW
    -- ========================================================
    local function createPlayerRow(player)
        if not player or player == LocalPlayer then return end
        if playerRows[player] then return end

        local rowHeight = IS_MOBILE and 62 or 68

        local row = Instance.new("Frame")
        row.Name = "Player_" .. player.UserId
        row.Size = UDim2.new(1, -4, 0, rowHeight)
        row.BackgroundColor3 = C.Surface2
        row.BackgroundTransparency = 0.05
        row.BorderSizePixel = 0
        row.ClipsDescendants = false
        row.ZIndex = 9
        row.Parent = tpList
        registerTheme(row, "Surface2", "BackgroundColor3")

        local rowCorner = Instance.new("UICorner")
        rowCorner.CornerRadius = UDim.new(0, 14)
        rowCorner.Parent = row

        local rowStroke = Instance.new("UIStroke")
        rowStroke.Color = C.Accent
        rowStroke.Thickness = 1
        rowStroke.Transparency = 0.85
        rowStroke.Parent = row
        registerTheme(rowStroke, "Accent", "Color")

        -- ===== AVATAR =====
        local avatarSize = IS_MOBILE and 46 or 50
        local pad = 10

        local avatarRing = Instance.new("Frame")
        avatarRing.Size = UDim2.fromOffset(avatarSize + 4, avatarSize + 4)
        avatarRing.Position = UDim2.new(0, pad - 2, 0.5, -(avatarSize + 4) / 2)
        avatarRing.BackgroundColor3 = C.Accent
        avatarRing.BackgroundTransparency = 0.45
        avatarRing.BorderSizePixel = 0
        avatarRing.ZIndex = 9
        avatarRing.Parent = row
        makePassive(avatarRing)
        registerTheme(avatarRing, "Accent", "BackgroundColor3")

        local ringCorner = Instance.new("UICorner")
        ringCorner.CornerRadius = UDim.new(1, 0)
        ringCorner.Parent = avatarRing

        local avatar = Instance.new("ImageLabel")
        avatar.Name = "Avatar"
        avatar.Size = UDim2.fromOffset(avatarSize, avatarSize)
        avatar.Position = UDim2.new(0, pad, 0.5, -avatarSize / 2)
        avatar.BackgroundColor3 = C.Surface3
        avatar.BorderSizePixel = 0
        avatar.ZIndex = 10
        avatar.Parent = row
        makePassive(avatar)
        registerTheme(avatar, "Surface3", "BackgroundColor3")

        local avatarCorner = Instance.new("UICorner")
        avatarCorner.CornerRadius = UDim.new(1, 0)
        avatarCorner.Parent = avatar

        task.spawn(function()
            local ok, image = pcall(function()
                return Players:GetUserThumbnailAsync(
                    player.UserId,
                    Enum.ThumbnailType.HeadShot,
                    Enum.ThumbnailSize.Size100x100
                )
            end)
            if ok and image and avatar and avatar.Parent then
                avatar.Image = image
            end
        end)

        -- ===== TEXT =====
        local textX = pad + avatarSize + 12

        local displayName = Instance.new("TextLabel")
        displayName.Size = UDim2.new(1, -(textX + 100), 0, 22)
        displayName.Position = UDim2.fromOffset(textX, IS_MOBILE and 10 or 13)
        displayName.BackgroundTransparency = 1
        displayName.Text = player.DisplayName
        displayName.TextColor3 = C.Text
        displayName.Font = Enum.Font.GothamBold
        displayName.TextSize = IS_MOBILE and 12 or 13
        displayName.TextXAlignment = Enum.TextXAlignment.Left
        displayName.TextTruncate = Enum.TextTruncate.AtEnd
        displayName.Active = false
        displayName.Selectable = false
        displayName.ZIndex = 10
        displayName.Parent = row
        registerTheme(displayName, "Text", "TextColor3")

        local subRow = Instance.new("Frame")
        subRow.Size = UDim2.new(1, -(textX + 100), 0, 16)
        subRow.Position = UDim2.fromOffset(textX, IS_MOBILE and 32 or 37)
        subRow.BackgroundTransparency = 1
        subRow.ZIndex = 10
        subRow.Parent = row
        makePassive(subRow)

        local statusDot = Instance.new("Frame")
        statusDot.Size = UDim2.fromOffset(6, 6)
        statusDot.Position = UDim2.new(0, 0, 0.5, -3)
        statusDot.BackgroundColor3 = Color3.fromRGB(80, 220, 120)
        statusDot.BorderSizePixel = 0
        statusDot.ZIndex = 10
        statusDot.Parent = subRow
        makePassive(statusDot)

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = statusDot

        local username = Instance.new("TextLabel")
        username.Size = UDim2.new(1, -12, 1, 0)
        username.Position = UDim2.fromOffset(12, 0)
        username.BackgroundTransparency = 1
        username.Text = "@" .. player.Name
        username.TextColor3 = C.Muted
        username.Font = Enum.Font.GothamSemibold
        username.TextSize = IS_MOBILE and 9 or 10
        username.TextXAlignment = Enum.TextXAlignment.Left
        username.TextTruncate = Enum.TextTruncate.AtEnd
        username.Active = false
        username.Selectable = false
        username.ZIndex = 10
        username.Parent = subRow
        registerTheme(username, "Muted", "TextColor3")

        -- ===== BADGE (lebih lebar biar "Success"/"Failed" muat) =====
        local badgeW = IS_MOBILE and 64 or 72
        local badgeH = 30

        local badge = Instance.new("TextButton")
badge.Text = ""
badge.AutoButtonColor = false
badge.Active = true
badge.Selectable = true
        badge.Size = UDim2.fromOffset(badgeW, badgeH)
        badge.Position = UDim2.new(1, -(badgeW + 12), 0.5, -badgeH / 2)
        badge.BackgroundColor3 = C.Accent
        badge.BackgroundTransparency = 0.05
        badge.BorderSizePixel = 0
        badge.ZIndex = 10
        badge.Parent = row
        makePassive(badge)
        registerTheme(badge, "Accent", "BackgroundColor3")

        local badgeCorner = Instance.new("UICorner")
        badgeCorner.CornerRadius = UDim.new(1, 0)
        badgeCorner.Parent = badge

        -- gradient accent biar nggak polos
        local badgeGradient = Instance.new("UIGradient")
        badgeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 220, 220)),
        })
        badgeGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.75),
            NumberSequenceKeypoint.new(1, 1),
        })
        badgeGradient.Rotation = 45
        badgeGradient.Parent = badge

        local badgeLabel = Instance.new("TextLabel")
        badgeLabel.Size = UDim2.fromScale(1, 1)
        badgeLabel.BackgroundTransparency = 1
        badgeLabel.Text = "TP"
        badgeLabel.TextColor3 = Color3.new(1, 1, 1)
        badgeLabel.Font = Enum.Font.GothamBold
        badgeLabel.TextSize = IS_MOBILE and 10 or 11
        badgeLabel.Active = false
        badgeLabel.Selectable = false
        badgeLabel.ZIndex = 11
        badgeLabel.Parent = badge

-- ===== CLICK hanya di badge =====
badge.MouseButton1Click:Connect(function()
    teleportBehind(player, badge, badgeLabel)
end)

-- ===== HOVER hanya di badge =====
badge.MouseEnter:Connect(function()
    if badge and badge.Parent then
        TweenService:Create(badge, TweenInfo.new(0.12),
            {BackgroundTransparency = -0.1}):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.12),
            {Transparency = 0.4}):Play()
    end
end)

badge.MouseLeave:Connect(function()
    if badge and badge.Parent then
        TweenService:Create(badge, TweenInfo.new(0.12),
            {BackgroundTransparency = 0.05}):Play()
        TweenService:Create(rowStroke, TweenInfo.new(0.12),
            {Transparency = 0.85}):Play()
    end
end)

        playerRows[player] = row
    end

    -- ========================================================
    -- REMOVE / REFRESH
    -- ========================================================
    local function removePlayerRow(player)
        local row = playerRows[player]
        if row then
            playerRows[player] = nil
            pcall(function() row:Destroy() end)
        end
    end

    local function refreshPlayers()
        local currentPlayers = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                currentPlayers[player] = true
                if not playerRows[player] then
                    createPlayerRow(player)
                end
            end
        end

        for player, row in pairs(playerRows) do
            if not currentPlayers[player] then
                removePlayerRow(player)
            end
        end

        local count = 0
        for _ in pairs(currentPlayers) do count = count + 1 end
        tpInfo.Text = count .. (count == 1 and " player in server" or " players in server")
    end

    Players.PlayerAdded:Connect(function(player)
        if player ~= LocalPlayer then
            createPlayerRow(player)
            refreshPlayers()
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        removePlayerRow(player)
        task.defer(refreshPlayers)
    end)

    refreshPlayers()
end

-- ============================================================
-- 🌐 AUTO JOIN TAB — PREMIUM UI
-- ============================================================
do
    local joinPage = Instance.new("Frame")
    joinPage.Name = "AutoJoin"
    joinPage.Size = UDim2.fromScale(1, 1)
    joinPage.BackgroundTransparency = 1
    joinPage.BorderSizePixel = 0
    joinPage.Visible = false
    joinPage.ZIndex = 7
    joinPage.Parent = pageHolder
    pages.AutoJoin = joinPage

    -- SCROLL
    local joinScroll = Instance.new("ScrollingFrame")
    joinScroll.Size = UDim2.new(1, -20, 1, -20)
    joinScroll.Position = UDim2.fromOffset(10, 10)
    joinScroll.BackgroundTransparency = 1
    joinScroll.BorderSizePixel = 0
    joinScroll.ScrollBarThickness = 4
    joinScroll.ScrollBarImageColor3 = C.Accent
    joinScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    joinScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    joinScroll.ZIndex = 8
    joinScroll.Parent = joinPage
    registerTheme(joinScroll, "Accent", "ScrollBarImageColor3")

    local joinLayout = Instance.new("UIListLayout")
    joinLayout.Padding = UDim.new(0, 14)
    joinLayout.SortOrder = Enum.SortOrder.LayoutOrder
    joinLayout.Parent = joinScroll

    local joinPad = Instance.new("UIPadding")
    joinPad.PaddingBottom = UDim.new(0, 16)
    joinPad.PaddingTop = UDim.new(0, 8)
    joinPad.Parent = joinScroll

    -- ========================================================
    -- SPINNER HELPER
    -- ========================================================
    local function makeSpinner(parent, size)
        local spinner = Instance.new("Frame")
        spinner.Name = "Spinner"
        spinner.Size = UDim2.fromOffset(size, size)
        spinner.Position = UDim2.new(0.5, -size/2, 0.5, -size/2)
        spinner.BackgroundTransparency = 1
        spinner.Visible = false
        spinner.ZIndex = 10
        spinner.Parent = parent

        local dots = {}
        local r = size / 2 - 2
        for i = 1, 8 do
            local dot = Instance.new("Frame")
            local angle = (i - 1) * (math.pi * 2 / 8)
            local cx = size / 2 + math.cos(angle) * r
            local cy = size / 2 + math.sin(angle) * r
            dot.Size = UDim2.fromOffset(3, 3)
            dot.Position = UDim2.fromOffset(cx - 1.5, cy - 1.5)
            dot.BackgroundColor3 = Color3.new(1, 1, 1)
            dot.BackgroundTransparency = (i - 1) * 0.1
            dot.BorderSizePixel = 0
            dot.ZIndex = 10
            dot.Parent = spinner
            local dc = Instance.new("UICorner")
            dc.CornerRadius = UDim.new(1, 0)
            dc.Parent = dot
            dots[i] = dot
        end

        local rotation = 0
        local spinning = false
        local spinThread = nil

        local function startSpin()
            if spinThread then return end
            spinning = true
            spinThread = task.spawn(function()
                while spinning and spinner.Parent do
                    rotation = rotation + 0.3
                    for i, dot in ipairs(dots) do
                        if not dot.Parent then break end
                        local angle = rotation + (i - 1) * (math.pi * 2 / 8)
                        local cx = size / 2 + math.cos(angle) * r
                        local cy = size / 2 + math.sin(angle) * r
                        dot.Position = UDim2.fromOffset(cx - 1.5, cy - 1.5)
                    end
                    task.wait(0.05)
                end
                spinThread = nil
            end)
        end

        local function stopSpin()
            spinning = false
            if spinThread then
                pcall(function() task.cancel(spinThread) end)
                spinThread = nil
            end
        end

        return spinner, stopSpin, startSpin
    end

    -- ========================================================
    -- HERO BUTTON HELPER (tombol besar premium)
    -- ========================================================
    local function makeHeroButton(parent, icon, title, subtitle, c1, c2, layoutOrder)
        -- container utama
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, IS_MOBILE and 64 or 72)
        btn.BackgroundColor3 = c1
        btn.Text = ""
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.ZIndex = 3
        btn.LayoutOrder = layoutOrder or 1
        btn.Parent = parent

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 14)
        corner.Parent = btn

        -- gradient background
        local grad = Instance.new("UIGradient")
        grad.Rotation = 135
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2),
        })
        grad.Parent = btn

        -- stroke glow
        local stroke = Instance.new("UIStroke")
        stroke.Color = c2
        stroke.Thickness = 1.5
        stroke.Transparency = 0.2
        stroke.Parent = btn

        -- top gloss line
        local gloss = Instance.new("Frame")
        gloss.Size = UDim2.new(1, -24, 0, 1)
        gloss.Position = UDim2.fromOffset(12, 1)
        gloss.BackgroundColor3 = Color3.new(1, 1, 1)
        gloss.BackgroundTransparency = 0.7
        gloss.BorderSizePixel = 0
        gloss.ZIndex = 4
        gloss.Parent = btn
        local glc = Instance.new("UICorner")
        glc.CornerRadius = UDim.new(1, 0)
        glc.Parent = gloss

        -- ICON BOX (kiri)
        local iconSize = IS_MOBILE and 34 or 38
        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.fromOffset(iconSize, iconSize)
        iconBox.Position = UDim2.new(0, 12, 0.5, -iconSize/2)
        iconBox.BackgroundColor3 = Color3.new(1, 1, 1)
        iconBox.BackgroundTransparency = 0.85
        iconBox.BorderSizePixel = 0
        iconBox.ZIndex = 5
        iconBox.Parent = btn
        local ibc = Instance.new("UICorner")
        ibc.CornerRadius = UDim.new(0, 9)
        ibc.Parent = iconBox

        local iconLbl = Instance.new("TextLabel")
        iconLbl.Size = UDim2.fromScale(1, 1)
        iconLbl.BackgroundTransparency = 1
        iconLbl.Text = icon
        iconLbl.TextColor3 = Color3.new(1, 1, 1)
        iconLbl.Font = Enum.Font.GothamBold
        iconLbl.TextSize = IS_MOBILE and 16 or 18
        iconLbl.ZIndex = 6
        iconLbl.Parent = iconBox

        -- TITLE (tengah)
        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -(iconSize + 40), 0, 20)
        titleLbl.Position = UDim2.fromOffset(iconSize + 24, IS_MOBILE and 12 or 14)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = title
        titleLbl.TextColor3 = Color3.new(1, 1, 1)
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = IS_MOBILE and 13 or 14
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.ZIndex = 5
        titleLbl.Parent = btn

        -- SUBTITLE (bawah title)
        local subLbl = Instance.new("TextLabel")
        subLbl.Size = UDim2.new(1, -(iconSize + 40), 0, 16)
        subLbl.Position = UDim2.fromOffset(iconSize + 24, IS_MOBILE and 32 or 36)
        subLbl.BackgroundTransparency = 1
        subLbl.Text = subtitle
        subLbl.TextColor3 = Color3.new(1, 1, 1)
        subLbl.TextTransparency = 0.25
        subLbl.Font = Enum.Font.GothamSemibold
        subLbl.TextSize = IS_MOBILE and 10 or 11
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLbl.ZIndex = 5
        subLbl.Parent = btn

        -- spinner
        local spinner, stopSpin, startSpin = makeSpinner(btn, 22)

        local loading = false
        local function setLoading(v, loadingText)
            loading = v
            if v then
                btn.Active = false
                btn.Selectable = false
                titleLbl.Text = loadingText or "Loading..."
                subLbl.Text = "Please wait..."
                spinner.Visible = true
                startSpin()
                iconLbl.Text = ""
                TweenService:Create(btn, TweenInfo.new(0.2),
                    {BackgroundColor3 = Color3.fromRGB(50, 50, 60)}):Play()
                TweenService:Create(stroke, TweenInfo.new(0.2),
                    {Transparency = 0.5}):Play()
                grad.Enabled = false
            else
                btn.Active = true
                btn.Selectable = true
                titleLbl.Text = title
                subLbl.Text = subtitle
                spinner.Visible = false
                stopSpin()
                iconLbl.Text = icon
                TweenService:Create(btn, TweenInfo.new(0.2),
                    {BackgroundColor3 = c1}):Play()
                TweenService:Create(stroke, TweenInfo.new(0.2),
                    {Transparency = 0.2}):Play()
                grad.Enabled = true
            end
        end

        btn.MouseEnter:Connect(function()
            if loading then return end
            TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.05}):Play()
            TweenService:Create(btn, TweenInfo.new(0.15),
                {Size = UDim2.new(1, 2, 0, IS_MOBILE and 64 or 72)}):Play()
        end)
        btn.MouseLeave:Connect(function()
            if loading then return end
            TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.2}):Play()
            TweenService:Create(btn, TweenInfo.new(0.15),
                {Size = UDim2.new(1, 0, 0, IS_MOBILE and 64 or 72)}):Play()
        end)

        return btn, titleLbl, subLbl, setLoading
    end

    -- ========================================================
    -- 1. HOPE SERVER (gradient orange premium)
    -- ========================================================
    local hopeBtn, hopeTitle, hopeSub, setHopeLoading = makeHeroButton(
        joinScroll,
        "🔍",
        "Hope Server",
        "Find low-player server",
        Color3.fromRGB(255, 140, 40),
        Color3.fromRGB(255, 80, 120),
        1
    )

    hopeBtn.MouseButton1Click:Connect(function()
        if not _G.VRILZ_AutoJoin then
            _G.VRILZ_Notify("❌ AutoJoin not ready", "error")
            return
        end
        if hopeBtn.Active == false then return end

        setHopeLoading(true, "Finding server...")
        _G.VRILZ_Notify("🔍 Searching for low-player server...", "info")

        task.spawn(function()
            task.wait(5)
            local ok, err = _G.VRILZ_AutoJoin.JoinNow("server", "", Shared.AutoJoin_PlaceId)
            task.wait(0.4)
            setHopeLoading(false)
            if ok then
                _G.VRILZ_Notify("✅ Server found! Joining...", "success")
            else
                _G.VRILZ_Notify("❌ " .. tostring(err), "error")
            end
        end)
    end)

    -- ========================================================
    -- 2. REJOIN (gradient biru premium)
    -- ========================================================
    local rejoinBtn, rejoinTitle, rejoinSub, setRejoinLoading = makeHeroButton(
        joinScroll,
        "🔄",
        "Rejoin Server",
        "Return to last server",
        Color3.fromRGB(50, 130, 255),
        Color3.fromRGB(120, 80, 255),
        2
    )

    rejoinBtn.MouseButton1Click:Connect(function()
        if not _G.VRILZ_AutoJoin then
            _G.VRILZ_Notify("❌ AutoJoin not ready", "error")
            return
        end
        if rejoinBtn.Active == false then return end

        setRejoinLoading(true, "Rejoining...")
        _G.VRILZ_Notify("🔄 Rejoining last server...", "info")

        task.spawn(function()
            task.wait(3)
            local ok, err = _G.VRILZ_AutoJoin.RejoinNow()
            task.wait(0.4)
            setRejoinLoading(false)
            if ok then
                _G.VRILZ_Notify("✅ Rejoin successful!", "success")
            else
                _G.VRILZ_Notify("❌ " .. tostring(err), "error")
            end
        end)
    end)

    -- ========================================================
    -- 3. JOIN BY SERVER ID (card premium)
    -- ========================================================
    local idCard = Instance.new("Frame")
    idCard.Size = UDim2.new(1, 0, 0, IS_MOBILE and 64 or 72)
    idCard.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    idCard.BorderSizePixel = 0
    idCard.ZIndex = 3
    idCard.LayoutOrder = 3
    idCard.Parent = joinScroll
    registerTheme(idCard, "Surface2", "BackgroundColor3")

    local idCorner = Instance.new("UICorner")
    idCorner.CornerRadius = UDim.new(0, 14)
    idCorner.Parent = idCard

    local idGrad = Instance.new("UIGradient")
    idGrad.Rotation = 135
    idGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 40)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 28)),
    })
    idGrad.Parent = idCard

    local idStroke = Instance.new("UIStroke")
    idStroke.Color = Color3.fromRGB(80, 220, 140)
    idStroke.Thickness = 1.5
    idStroke.Transparency = 0.35
    idStroke.Parent = idCard

    local idGloss = Instance.new("Frame")
    idGloss.Size = UDim2.new(1, -24, 0, 1)
    idGloss.Position = UDim2.fromOffset(12, 1)
    idGloss.BackgroundColor3 = Color3.new(1, 1, 1)
    idGloss.BackgroundTransparency = 0.8
    idGloss.BorderSizePixel = 0
    idGloss.ZIndex = 4
    idGloss.Parent = idCard
    local idGlc = Instance.new("UICorner")
    idGlc.CornerRadius = UDim.new(1, 0)
    idGlc.Parent = idGloss

    -- icon box
    local idIconSize = IS_MOBILE and 34 or 38
    local idIconBox = Instance.new("Frame")
    idIconBox.Size = UDim2.fromOffset(idIconSize, idIconSize)
    idIconBox.Position = UDim2.new(0, 12, 0.5, -idIconSize/2)
    idIconBox.BackgroundColor3 = Color3.fromRGB(80, 220, 140)
    idIconBox.BackgroundTransparency = 0.85
    idIconBox.BorderSizePixel = 0
    idIconBox.ZIndex = 5
    idIconBox.Parent = idCard
    local idIbc = Instance.new("UICorner")
    idIbc.CornerRadius = UDim.new(0, 9)
    idIbc.Parent = idIconBox

    local idIconLbl = Instance.new("TextLabel")
    idIconLbl.Size = UDim2.fromScale(1, 1)
    idIconLbl.BackgroundTransparency = 1
    idIconLbl.Text = "🆔"
    idIconLbl.TextColor3 = Color3.new(1, 1, 1)
    idIconLbl.Font = Enum.Font.GothamBold
    idIconLbl.TextSize = IS_MOBILE and 16 or 18
    idIconLbl.ZIndex = 6
    idIconLbl.Parent = idIconBox

    -- input
    local idBox = Instance.new("TextBox")
    idBox.Size = UDim2.new(1, -(idIconSize + 40), 0, 20)
    idBox.Position = UDim2.fromOffset(idIconSize + 24, IS_MOBILE and 12 or 14)
    idBox.BackgroundTransparency = 1
    idBox.PlaceholderText = "Paste Server ID"
    idBox.Text = ""
    idBox.TextColor3 = Color3.new(1, 1, 1)
    idBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
    idBox.Font = Enum.Font.GothamBold
    idBox.TextSize = IS_MOBILE and 12 or 13
    idBox.TextXAlignment = Enum.TextXAlignment.Left
    idBox.ClearTextOnFocus = false
    idBox.ZIndex = 5
    idBox.Parent = idCard

    local idHint = Instance.new("TextLabel")
    idHint.Size = UDim2.new(1, -(idIconSize + 40), 0, 16)
    idHint.Position = UDim2.fromOffset(idIconSize + 24, IS_MOBILE and 32 or 36)
    idHint.BackgroundTransparency = 1
    idHint.Text = "Valid UUID = auto join"
    idHint.TextColor3 = Color3.fromRGB(80, 220, 140)
    idHint.TextTransparency = 0.3
    idHint.Font = Enum.Font.GothamSemibold
    idHint.TextSize = IS_MOBILE and 10 or 11
    idHint.TextXAlignment = Enum.TextXAlignment.Left
    idHint.ZIndex = 5
    idHint.Parent = idCard

    idBox.Focused:Connect(function()
        TweenService:Create(idStroke, TweenInfo.new(0.15), {Transparency = 0.05}):Play()
    end)
    idBox.FocusLost:Connect(function()
        TweenService:Create(idStroke, TweenInfo.new(0.15), {Transparency = 0.35}):Play()
    end)

    -- ⭐ AUTO-JOIN: paste ID valid → langsung join tanpa klik
    local lastAutoJoinId = nil
    local autoJoinCooldown = false

    idBox:GetPropertyChangedSignal("Text"):Connect(function()
        local raw = idBox.Text:gsub("%s+", "")
        if raw == "" then
            lastAutoJoinId = nil
            return
        end

        local isValid = raw:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil

        if isValid and raw ~= lastAutoJoinId and not autoJoinCooldown then
            lastAutoJoinId = raw
            autoJoinCooldown = true

            TweenService:Create(idStroke, TweenInfo.new(0.2),
                {Color = Color3.fromRGB(80, 220, 140), Transparency = 0.05}):Play()

            _G.VRILZ_Notify("✅ Valid Server ID detected! Joining...", "success")

            task.spawn(function()
                task.wait(1)
                if _G.VRILZ_AutoJoin then
                    local ok, err = _G.VRILZ_AutoJoin.JoinNow("jobid", raw, Shared.AutoJoin_PlaceId)
                    if not ok then
                        _G.VRILZ_Notify("❌ " .. tostring(err), "error")
                    end
                end
                task.wait(3)
                autoJoinCooldown = false
            end)
        elseif not isValid and #raw > 0 and #raw >= 30 then
            TweenService:Create(idStroke, TweenInfo.new(0.2),
                {Color = Color3.fromRGB(255, 80, 90), Transparency = 0.05}):Play()
            task.delay(1.5, function()
                if idStroke then
                    TweenService:Create(idStroke, TweenInfo.new(0.3),
                        {Color = Color3.fromRGB(80, 220, 140), Transparency = 0.35}):Play()
                end
            end)
        end
    end)
end

-- ========================================================
-- 🎯 AREA TELEPORT TAB — dropdown + 3 spot/area + style TpPlayer
-- ========================================================
do
    -- ══════════════════════════════════════════════
    -- LOGIC
    -- ══════════════════════════════════════════════
    local AreaTP = {
        enabled       = false,
        anchorAfter   = true,
        anchorSeconds = 5,
        stepDistance  = 40,
        stepDelay     = 0.03,
        status        = "⏸️ Idle",
        busy          = false,
        anchored      = false,
    }

    local function areaRoot()
        local ch = LocalPlayer.Character
        return ch and ch:FindFirstChild("HumanoidRootPart")
    end

    local function areaAnchor(seconds)
        local root = areaRoot()
        if not root then return false end
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local savedWalk, savedJump, savedAnchor = nil, nil, root.Anchored
        if hum then savedWalk, savedJump = hum.WalkSpeed, hum.JumpPower end
        root.Anchored = true
        root.Velocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        if hum then hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0 end
        AreaTP.anchored = true
        task.spawn(function()
            task.wait(seconds or 5)
            local r2 = areaRoot()
            local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if r2 then r2.Anchored = savedAnchor or false end
            if h2 then
                if savedWalk then h2.WalkSpeed = savedWalk end
                if savedJump then h2.JumpPower = savedJump end
                h2.JumpHeight = savedJump or h2.JumpHeight
            end
            AreaTP.anchored = false
            AreaTP.status = "✅ Anchor finished"
        end)
        return true
    end

    local function areaTpStep(targetPos, label)
        if AreaTP.busy then return false end
        local root = areaRoot()
        if not root then return false end
        AreaTP.busy = true
        AreaTP.enabled = true
        AreaTP.status = "🛫 TP by Step → " .. (label or "target")
        local start = root.Position
        local total = (targetPos - start).Magnitude
        local steps = math.max(1, math.ceil(total / math.max(1, AreaTP.stepDistance)))
        local dir = targetPos - start
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) else dir = dir.Unit end

        for i = 1, steps do
            if not AreaTP.enabled then AreaTP.busy = false; return false end
            local r = areaRoot()
            if not r then AreaTP.busy = false; return false end
            local dist = math.min(AreaTP.stepDistance * i, total)
            local pos = start + dir * dist
            pos = Vector3.new(pos.X, targetPos.Y, pos.Z)
            r.CFrame = CFrame.new(pos)
            r.Velocity = Vector3.zero
            r.AssemblyLinearVelocity = Vector3.zero
            AreaTP.status = string.format("🛫 Step %d/%d → %s", i, steps, label or "target")
            task.wait(AreaTP.stepDelay)
        end

        local rF = areaRoot()
        if rF then
            rF.CFrame = CFrame.new(targetPos)
            rF.Velocity = Vector3.zero
            rF.AssemblyLinearVelocity = Vector3.zero
        end
        AreaTP.busy = false
        AreaTP.status = "✅ Arrived at " .. (label or "target")
        if AreaTP.anchorAfter then
            task.wait(0.15)
            areaAnchor(AreaTP.anchorSeconds)
        end
        return true
    end

    -- gambar ikon ditanam di script (PNG base64), cadangan: asset lama
    function AreaTP.icon(name, data, backup)
        local ok, asset = pcall(function()
            local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
            local out, acc, bits = {}, 0, 0
            for ch in data:gmatch("[%w+/]") do
                acc = (acc * 64 + abc:find(ch, 1, true) - 1) % 16777216
                bits = bits + 6
                if bits >= 8 then
                    bits = bits - 8
                    out[#out + 1] = string.char(math.floor(acc / 2 ^ bits) % 256)
                end
            end
            local file = "vrilz_area_" .. name .. ".png"
            writefile(file, table.concat(out))
            return (getcustomasset or getsynasset)(file)
        end)
        return (ok and asset) or backup
    end

    _G.VRILZ_AreaTP = {
        TpByStep = function(x, y, z)
            return areaTpStep(Vector3.new(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0), "Coord")
        end,
        AnchorNow = function(sec) return areaAnchor(tonumber(sec) or AreaTP.anchorSeconds) end,
        SetAnchorAfter = function(b) AreaTP.anchorAfter = b == true end,
        SetAnchorSeconds = function(s) AreaTP.anchorSeconds = math.max(0, tonumber(s) or 5) end,
        GetStatus = function() return AreaTP.status end,
        IsBusy = function() return AreaTP.busy end,
    }

    -- ══════════════════════════════════════════════
    -- UI PAGE
    -- ══════════════════════════════════════════════
    local areaPage = Instance.new("Frame")
    areaPage.Name = "AreaTp"
    areaPage.Size = UDim2.fromScale(1, 1)
    areaPage.BackgroundTransparency = 1
    areaPage.BorderSizePixel = 0
    areaPage.Visible = false
    areaPage.ZIndex = 7
    areaPage.Parent = pageHolder
    pages.AreaTp = areaPage

    -- HEADER
    local hWrap = Instance.new("Frame")
    hWrap.Size = UDim2.new(1, -20, 0, 48)
    hWrap.Position = UDim2.fromOffset(10, 6)
    hWrap.BackgroundTransparency = 1
    hWrap.ZIndex = 8
    hWrap.Parent = areaPage

    local hTitle = Instance.new("TextLabel")
    hTitle.Size = UDim2.new(1, 0, 0, 24)
    hTitle.BackgroundTransparency = 1
    hTitle.Text = "AREA TELEPORT"
    hTitle.TextColor3 = C.Text
    hTitle.Font = Enum.Font.GothamBold
    hTitle.TextSize = IS_MOBILE and 13 or 15
    hTitle.TextXAlignment = Enum.TextXAlignment.Left
    hTitle.ZIndex = 8
    hTitle.Parent = hWrap
    registerTheme(hTitle, "Text", "TextColor3")

    -- ikon header pakai gambar (ganti emoji)
    do
        hTitle.Position = UDim2.fromOffset(28, 0)
        hTitle.Size = UDim2.new(1, -28, 0, 24)
        local hIcon = Instance.new("ImageLabel")
        hIcon.Size = UDim2.fromOffset(22, 22)
        hIcon.Position = UDim2.fromOffset(0, 1)
        hIcon.BackgroundTransparency = 1
        hIcon.Image = "rbxassetid://76481180163232"
        hIcon.ScaleType = Enum.ScaleType.Fit
        hIcon.ZIndex = 8
        hIcon.Parent = hWrap
    end

    local hInfo = Instance.new("TextLabel")
    hInfo.Size = UDim2.new(1, 0, 0, 18)
    hInfo.Position = UDim2.fromOffset(0, 24)
    hInfo.BackgroundTransparency = 1
    hInfo.Text = "Click an area → pick a spot → TP"
    hInfo.TextColor3 = C.Muted
    hInfo.Font = Enum.Font.GothamSemibold
    hInfo.TextSize = CFG.FONT_MUTED
    hInfo.TextXAlignment = Enum.TextXAlignment.Left
    hInfo.ZIndex = 8
    hInfo.Parent = hWrap
    registerTheme(hInfo, "Muted", "TextColor3")

    -- SCROLL LIST
    local aList = Instance.new("ScrollingFrame")
    aList.Size = UDim2.new(1, -20, 1, -70)
    aList.Position = UDim2.fromOffset(10, 60)
    aList.BackgroundTransparency = 1
    aList.BorderSizePixel = 0
    aList.ScrollBarThickness = 4
    aList.ScrollBarImageColor3 = C.Accent
    aList.CanvasSize = UDim2.new(0, 0, 0, 0)
    aList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    aList.ScrollingDirection = Enum.ScrollingDirection.Y
    aList.ZIndex = 8
    aList.Parent = areaPage
    registerTheme(aList, "Accent", "ScrollBarImageColor3")

    local aLayout = Instance.new("UIListLayout")
    aLayout.Padding = UDim.new(0, 8)
    aLayout.SortOrder = Enum.SortOrder.LayoutOrder
    aLayout.Parent = aList

    local aPad = Instance.new("UIPadding")
    aPad.PaddingTop = UDim.new(0, 4)
    aPad.PaddingBottom = UDim.new(0, 10)
    aPad.Parent = aList

    -- ══════════════════════════════════════════════
    -- ⭐ DATA — 3 SPOT PER AREA
    -- ══════════════════════════════════════════════
        local AREA_DATA = {
        {
            name = "Telaga", icon = "🌊",
            assetId = AreaTP.icon("telaga", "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", "92465070257053"),
            color = Color3.fromRGB(232, 190, 96),
            spots = {
                { name = "Spot 1", pos = Vector3.new(-9411.1, 870.8, -10348.9) },
                { name = "Spot 2", pos = Vector3.new(-9413.3, 873.8, -10424.2) },
                { name = "Spot 3", pos = Vector3.new(-9423.8, 873.8, -10269.5) },
            },
        },
        {
            name = "Void Core", icon = "🌀",
            assetId = AreaTP.icon("void_core", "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", "114410599270643"),
            color = Color3.fromRGB(232, 190, 96),
            spots = {
                { name = "Spot 1", pos = Vector3.new(-10245.1, 1343.5, -1935.1) },
                { name = "Spot 2", pos = Vector3.new(-10443.6, 1342.5, -2118.6) },
                { name = "Spot 3", pos = Vector3.new(-10277.3, 1342.5, -1827.7) },
            },
        },
        {
            name = "Core", icon = "💎",
            assetId = AreaTP.icon("core", "iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAMAAAC8EZcfAAACQFBMVEUAAAAaFiUMChYiHC4UER21hjctJC70143Sp1Cpei7rx3PFmUbYtWrjuFpGOS8OCyHOrGRvVzWuikfkvWhWRTKQd0q5lE3csVaJZzP+45d3ZknCkz08Mi2+kD3rzYOYczf9vn3//wBkTC6vmWf+6KO9fj3//3+qqVX40npnWUWZg1T//6r/qlX///8jHBz/f38vJR28pG96YTi/v3//AACFbEO/vz/MmWbtyXXz1Yv115P114zz1o3qyHfsyHX12I6ZhmPdwXvy1o/PqFT/qqpVS0Lz1Yx/fwB/f3/RqVbcxYbpxXLSqVnbtmrsx3PsyHXEmEfRqFfRrGHSqlnYtm7atWjSu4LMzJnrxW744qG0hje3iTrNpVfUrWDbt2n44JxJNh6BXiyqVVWijmbHmkTRqFf/vz/vwl1dUDqqey6oeS2qey6hfkG0hTa7lUvAjjjVrmHYs2blvmjpzI3446JfUUKney61iTmyhDbKmEvInk7EmELZtWXZtGb/fwDmvF3jvWvy0X/75aT44qB/fz+cnDmqVQCpeSy1hjq3iTq5jkS2kTCqqqrPqGXSrWThtlvpvV7gvGrivm/lvWnhu2zvzoD61H//5pL54p754p744Z744J764qX446J/cVmPf2Kqf1W6jUK8kD69kD28k0e7kUS+k0XMZmbGjTjMmTPDljzAk0DbslbbsFXcsFXMzGbU1H/lmUziqnHnuVzlvF/nvF/uzYHvz4L40H/x0Hv336D65aL//8wAAAAAAAAAAAA4FfmoAAAAwHRSTlMA//////7//f7+/v7+/v///v/+/v///v7//v/+//7+/wUB///9BQID/v//AwMB/wL///8EAf8EBdExE1HQE3GM//9uEwP/rgICMP8tq6hOrDKLT1EOi/8Fhsht1nenUtP//wP/0NME//9NjMz/FQ//13WDFm3/L1aPD1SLMMgCVKh4L6kEBgOsK68yDgMUNDPSKk192s8SCjFIc7MWU///BnNFxjKjxQUJBSJ7MqXHBQYKCRZwg2yiJq9pnQUAAAD1EOirAAAX3ElEQVR42s2dh3/b1rXHgQvgEgRAkAABiKJokiItSqSWJUuxZVvejuMRO4mTNGlGs9M2qyPta19X0nS+jve659t77/3+uHfOuQAJTgCynPR8ohGSJr/+nXHPHYAl6VBscb1zudnsfIis02xe7qwvSr8ZtthZba5uTnpmHZ7ofLCY66ud74rfVk/t/fz06YvnLp6D/y6ePr23d+r/xDOd5ur6B0PXaXYI7au/uHjuzJlcbj5uuVzuzJn7z53e+xm+ZrO5vPO+06Hvfv2LX95/Jnf06FEiGjN6FChP4Z9odt4/xnWi+/kvf0VsuWS7/+Ieqt3cfF/wvrsK37769pO5dHC5XB2/nTm3B3idtXuOhxH/67efnD96dNyhwzEIZGDie92A/z357n/hG9zLvN4h8d47OkxHPHVr68XzvSqZf/58u3ShnutTGmS5nPHftwDv+D1DRLzffzLuWWS7vnW+6nFZLrKYFWVZsbt+20JMo28rKyfPPgqI9yRfLq9LH3r7yZh4APd4u1tTkKzblYVZVvhLt8uKwFnr9kpGjBER9yVp7R7UZKFejG6rahdJK1mRH78O39B6Pv1QkJQeAcpatQ1gA0ZUsdM5dO+ejuEdzZWqNaCrnhdyFRUFUIsAK76KRaYoRfGcX4VneBcYY4i3JOm+wyzLHenU//bx5ufrfwjagUzFdp0kkjnEGyRG6cIFw7hwoVRq9/yuzWVCttpFkJIVedUayLhy+4YkLR8WX1OS3o7hPd6VGQuVA22u+FvXMYtL7X4W917csoDiwpbf5QQpfC17QUzGJ05Ixw8n+i5Le+9FmTs/v3VFZvZ1DwIM3HjlvJXLWe3qFa6QYwcmy9yrQn4YVu8KQMLLbctmsu32EVdO3pAWD2FsuSxJ/xPJh3joWwAEDa+06znr/JXQk+DxuAl5i4rnA2QbhGQAiI8B4kDE5buPxKZ06r3Iu0fRueQuxrwX65DGwoGKIk80fByDoBsYRuAVKeHhAXC0URaEt38gvXJ3Q0dT2nsyki/nF0M8uft4zkK66XADSmRSPhMYVjXMa8YcixDL8PUVafkuBpb1jnSx7942Z1csGDGY4tdz52tEJ6cyBQOU+2XD5xibuse4j4RlJHwCisSBq4sknYvw6l0mF7u5GpP9XL2qsNR0Ax3lbgkQGS+3ipBnOvKVCwXjnc8fdFy5LH36VxHfFifvsmIV8ORiNrrIirIHiLIIRRlELKAZv3fpYKmyKp36yNEw+v4gDL4rj+f8KXjKiE1B7JYtJwxFpxARXjsI4ar06YiPigoGX3v+RVBSSYSbAYnKBZwQGTcFYaHwd9mTOcYH7m37EDafyT1uZ8GbiAj5wgMDRCzuukW5R4RzhUJmDWP+PQ9/a6vN5Pa8H41aKemmyVh0QETmB/DbNuCBZSZcG+jni+yoXb9uswPgTUQscrPgiff1iFBHwqUs9eXUR8LBtyrepzrflosH5Jso4q6xKwLR0ws62NzctfTVZr3zszOhfl3Bd36+yg6MN1lEr+CKZLb1OSQs6JeklK3D4qp0f5yvKG/l7Lvjm+hmXaexr0/48qXFqykdHI0fXdYGz3LrOi/eHd5kPwc6vK/vAyFZ4aa0tJOqf7ko4g/cWmy3Ga+X5EPgmySiX+DM9eU+4cNpUnlN2puP5S9T6qWifBh8EwnnaAiFTBH228mp/EDn1Jl5Uf8o/vjh8U0hpDh0EM/U9YekLyc6+H7Bt6XSbO0w+SYRNnRBWAE809RfupTQHq5GAXhdoby1DpVvMqF40AU+IPzCbCd3FvfC9p7qCtu6kKJvubtULrpB2DkQofnQzNnoauTgKmtbMuvleBYBed+yEMrB60XZbUAqE+BLn5+xrh05eL7NmP8i686nr898zFITKvo2qzhFtp3o5M7mqXDJDJKfsVquy9I6mPO0hBOcbOs2zfg0M3TyC1N7fOHgEOxCm2UKwBTyTWu/TC7CEGzB/NNpgFCihYAExtrZEiSlhycTNjRRDc0jC0eOmL81xcmdzpm+g2H6gTO41IDpXTwxTxTToQ/TFrQj8PXmlxcnZshpdHAdMpjJqlL30/PxKZZeQtuEesGYvaCBLXx4koQ7nVUhoMW8LjjYYqk8zBMt3VyqkmeybbMKEWrfmdB4hU1MPfcZVqozb1IHOAlw9NExIDmlkxc8pjUYJ76Fz02o1uubZ4hvi6mcM6uXhg/0sYetNv4QV3gaCVuazLnKHCHhG9LieATijks9B5MZlVXripwIiJ9rl8UaC61igHkKt+doooZGkw1cSkwzqdccpsqhhG+NR+GmJAQUtc+oJgvIZa8Ko0CIR3yGDyrI1cIAD3ooLjstmSdLaC9w1MYhQm1pZ2ekRu+JXSucDTL/gpwoIJe5BY2Ib/TVKxR0rtigYVDQIzy94MNrdHuEcOKySKOCgEJCbbQWrkn/iZtCuZKKy3/GpDFuTEHTsGy5ZfTxCq92FcUFSK+g963gyDzQAy4nA3KNM1VImNdek4by+AFpH/kMGORgFK5acrKCsgvR15Vrc9H6ylwh4NwpFKqc+zFCW8EZh5vsYyg1DrYAXMuDaZ+VvjFUY/6D+Cy5BuVlcgQOVxPyreEq3I0AIUM4Nwtzus3tAR+QbWMz/3oKQFtTGFSQChJqH5e+Fldw8Se5umHkfGZZrGsoSQJyeZfWR8GfVSMS0Od8F6QruChkBLjLuYvdvF6RkxfnGg7LQ2NIEuaXpJ3YTHhP7KbVGFTz0sQaGAfkctcQy6MeBFzIp9e4J2bgDkKF1uK2aJV1J54okwG9PNZglfjyH4sV66b0LgJikYbxcKWWAAgFxjBEXQGB9AIVPsISwkEsRvNI0+aO6JRNPV5spqzB5m3GME0Q8JsxwHXpJAFWsVT2SmzaOnP07na4Nlp4NcCMoAW0mGMLgO2LX1/nvBICmqbXf4MpgEWngnnM86GPI1uWbojtH5B3ao0ZAMpc7yfGHChEgLrHa+ZcP3Xhf2iiS96OAE1bnqkfVJq8AoRqhfL4Y/1S2Nw5iwKutBHfMxQ2fT+BLMZXcKCK4Pre7lBxQTmJy+OeOTAtLIfT19kbHjK08iKPl/o5cpsAq1jJ3YDJMwHlWGGh1IXImzMHYUcmlBuAUjN/ZCHPZwOyFvmY8lh7bbkfgftGmMNQpg1nNiAUwD4ehJ4JhaYgEncuBgixaUNeVDhv9PGOQLNcmQ1IPmZsgxTUvhWug6xKtygEoQIG4GE+E1CuGgM8NCg0ovTF+QgNsqOl1Nw+3hHs9KgczthLadjMsbFWw4ujlqYpiRDsMd9ifonN3NNyjCE8vVCFQTlKigiPEgI0NWuKF8dDQmfm9h5znmf5FvPotZ8LAdek26jgioPuL/mzAGVvGI/GDcXfVbg/N4Rn6hCcjgYymkEMD82btU3F7LyqRi3NU2IwWZQeNfpFhhveDA9DazDUjJLVFBuEGqIja0HvyrlmxuHI7BmEjFoaGEzCvvoqtao3iM+Cx2cXGSiArxYKhXgMgoQt7PxdfcTDpunijMleEDYEWZtFmKdCU8HXwQR5mTxMObIS4BO7s0IQOs9goFAgzNwGQM90R01zIbMVTwz8fWuA5SuzfFyhQuOYmuuaf0xBCDlCgD4+EfRmhSBPmmXWhCVOQ2cAenkaLuBvHJh/HgLGcsRyWIr9aWXo0+jHJJLxJ5TEDXqGTSHkgumCc/4COmmMwZMUg9BIQI7YMwC5P9GgT634fqNvlcggRyrD9rxDxqd+hMoUyBIo1S5Gj3lJlBkBKHu6XMNUnp4ku6/GUkQfTIv6OdIPUMoMW/Hwx1sjWaw50zWAGqPZKnRdronh/nmoMetSUyQx8yzVw1Se4QC3oI+YiQOuMhhwIXfCqrfQgEoYh4sSZVaOQJTlHdX1WKO/HtwJq4yOp+qqOnY7s+rMOCAMGkqsZemX5QUciLUJgLPqIFaYCpJQF0n7JsshIFUZP5gFCG/sFMbwTGzrg1E8AGzx2gQ8rTWTT2XbDSTZ7gM2pVsGnhGhKuO6MwHhrf25sYqMjUE+jLz4oGZzbwwPHDxrLEZAx6VCSIBPS389DBj4SYDc1MdGNTHkmkN0moYhOIaXz3N5ZghCCXRxXtLCfScAPIF1ehRwJqE3Nuhi5+KZR4ZbAk3DhmsMLz+zVRCAAY25CDj3sPSXgPgEAVKd1p0kQEUWm1ZDBkGoLYw2BfBgfhQv//zMZgs/m9VMrNQ095+7CTF4AhUsIyBYIiAOI+4IX2BiEC6MVjsMwfyo8SQBBSATgNZN6T4A/BQtEjjM3U4FKNsj+h0x8+DNUUAKwVE+e/ZhNAGoq7YrAMsDwAIA6n4EmEDoxCUE1y6AWq1RQArBYTzNSeZD56qeqdpzA8AfYRc/5GI14SxbQ4+XZSh5HgThkEG547VR/RoJzUIESC62EPAZAvz3EFBNDciD4bK8AK1ffhgwb0OOjAiY4OAQsKZTklh6ySo/SID/RoDbVGYqAjCJcGQqhMNuZQgPQ7CVzcGCD1tBKjPlkmUZj0nHpVekrwDgXFgH0wBSraFNq/io0RoaNSgEh/kqSc1gCNgyaQGJAD8J+oWAr4qhzg8BEwhlTptWsalaPwijEXcEUKNljzSATiAALVLwBDQLv0trGDQCNtx0gFBrhrM2CsJBQRkKQUgaLx0fTIuIZNdAwGfBxQQ4N1cIMIu3gwgwkdBZmFVUGrVYCNILEo/jRoC9HpL4BPhDAFyX/hUnuwUdo9PT1VQS4oCSj7s4D0BxwOehTMfwyMGp+CAPqmrJY4FhwejxA5p3/iPNxqE8BirXlXQS4iR+ZGAbqir9EEyznDAkICt5qu6xEh1iboJ+MHH6hwKU7Tmcqyi6nRIQPrD11lBd5o34mCZ4o+e30/LBfM7C2Zti0VnwfZwz3Sf9PbbJBQ8rtdnqAyY6Wa7E6t5IWalhpzDg5ykDEAcSC+t0jfhO0pbifdLDBEiV2q2kBaRaMygsw4W5MmhWk1ZjRgGdElaZjyLgym2auK9JdwiwgU9su0xN72RUaVJdwaozmC+ZTnoHQxJTlfFxLSF3Fq8UgYn7NbEoik/bMM5k0PB5bTwtEDDePJiN5PWEPiDkSBVDLaDLyG7RqdFF6Z9FF38MZ/R6LYuEoFME5QwAtfxgvuS6Ls8iIK5twE+LZpo3xKHRjnSTpmqYPcx1YoDJhHY87EQlFGXbifDMVoYAxCYBZayRgCd/KvbdXxFZoldwGKzkWSYnO/Eg1MLCEoYgrsKZjQx88NF+m1k+q9K+0m282gZsSbojNjeY16AgjBEmr3RVBnHX7wk9xSa8IDCzOBjNqrKgywIArM9fpBzBILwkJpIYhKppZ5OQxzI3Koy4FoJ4AOhlE5AbOF6oVg4vBt2Ldus2pZdoHk+lulHB7xkIw7kbBJ7iRPMlxTEFXyULH3rYwu+2uKL2n6K9uvukpwmwgRrbgdA6PaHYgEbdRG3BReEGrRCbbuJ1J+qQgzH+sArOA+D8/XQxqdhMfEjMgjYGPk5PKEeh5yliaDHhF7G8Z9ppe5hQQL7CCZMOMZ4OQxCPRa1FPoYXVRojgIl9TViUHRAuwMy1Yc4SiD3sLHzCw7hjLQ7hnRocnV+SvkAS0sqcvbDBWBZCWd6OhZ4L03jZQUDdlTM6mBlVwsQzWuDhtdiG8UNiEWMDDzVoDlOzESr5sCkF5SAxFMWnt+NyFv2wRcipNgSYMephqDRrL9EaRotpGvO06DLm1IS2iD2ZYs8T82bdKSpZ+ADQcplxgXniGOh+/PjWkvS3Yj+XHTvGVC1MkwyE5FsIudcpM/BAr+5n04+qC2d2jW2FHo5fmnpV+htcHdUWaDx28iyzhnkTRjWcL+PY4eAKHc/GB4DtLfzJRYqc7heZMAq/bdLCN710IGFqQi6GNQ8PyMi+jhUhKx+fpzMfPfLwT0ZOUy9Lf0LTyCPHSMIGm6DhTESGiWszHugt/KbvsnR4KhsIWMKfG3U65HY2niLk5OWnFmgZKJIwK6HsQ1ow2YWG0obuV87MZ8/XRI2pA5+xvzNyC5Ml6cNiJk4StvIsMyHo5sP7mwpeezFrR20SHw4fbfowgzqtJ0YFlHYW33xKjAeg8gZuy08kVGftU+oBwPUY88vbLBXegA8mSzkONZj54ozWPm0jTpMQmlZb25hCOB2R7YJwNrjZdNVUeHH91LrP6iVot4x4qzok4dU3wmUWduw5Fm5IZUQ0HaYorKZPPzgyhQ9y12DM81hPCHhjfcIVbCChWCR4jpIp/1xmQtyDwXyeuuc8VT6o0ZSWNvFBBK5OOip/9TtPEWCe/uxzeXU64RRG5nB4wkuDN/zmzKAlLVYKI3Bz4kXbX5M+JqZlIkFGnJwOUUnl2xE8lbkG/dIlvpWz027A8IL0TdG+U6lRhzJ5AmFyGzaFbozPydVokBPHY042p12Tsyl9Npzj0h88JmriTET1AHQj3oUxDs/2ggXikOCz069CXZY+LiQE7TyHtTSVJSPOgpz06rG3ZFbAetCpVldo0/CdyRkiSs0LX39NaPgcc0DGSn783SYijnFOfdEEvjbM5EquWE0oG8ajmw9MvyrsG5GT86JONyosC2KiTXq3niEmJCW6KgAcfHnWhXVLoZM1QaZqDjs8xIlvVc3RRA4S2SqXLePBsUF4NAyXXxOEgmxjCmF2xilvUxUVmlUF34/3Owk3YrsqLWli8dYTqRxMI8zEyKbyiY/xgM8CxC8m3yVnGcp1uMIiNDSnE6ZjnPHHI75aGTeWcOurmXyB8ZL0uZAQyuA2tA5mhc20A8Ih34rHXBjkuCX4HkzDh4TfXogIARAIGyzZsqGR+SvgpF6PHSsZxPelf0l3u8LFzb96ysT1vcAVQ4nqumk+L5PROrTI3w3BV7YeTXubgKvSG0AIfGYQDnYNkx82IbdKapzPsr6f/kYLy9K3xAlLMwjBHN05XD7PcEPQiO+RLDeRWpJ+xxQLaGY4v7P1Q3Vzzwj/wjWRH8jXlKSMhOHRMSzzFQhE3T4svJpl4c1IUEjLOhAfEv5Z/+wY5Bv+fR3LPxwRfcPHGgP1Zdvo853IesOZJekhOgKFlwyEM7xjgXUIkQii2X1HH5wPV64felkPz7pF79iydO8uvdvGRUrxq058pQPyoYZvvhwexZvb7runHNTuora4Rj/XHGLDr2tZ429Qbd68GZ5nLFO98axjbKNnBAfMlpqLd+rZsDw65msAW6lUKn/iewe/vxoU9ofxiJJe0i1rG7coMBq5b5Sc7OnibRkuir+Bfz+nhOdikO+ZS3dzO8fFZemOhYeUcKgchN+Gbxm9TJ7mvlX2+6NRLSgL+SzraUm6uzvoLUnXvhSW0rLhDgY8p21YfkpGXi3FNT8GsCUy6xPX7urWb2Ey/9Fj5RDRMPxjotDWxMcarpMwSG/g/f1KVY5jGr1U3Y7wStYzy4dxo0nwwLM/NrDdLYOIZUTkltAO72yZu9CuehMpN2ynBzOhoCqerSGgul0qWyFe6c4h3WVy57j0vU+V6aANTLxWRqKvVm1beIfJdm+364iLxj/qVP2gBHpbQdWOZxPfjfAg6W5eunv3Dq4+lm6cHNwD1NiKAqot1lTU2kcFkTBIz7a769liACqFbYvquVaEV7JevnOoN2NdhPc6e7J/g81czuh5yNj1R9tq8RW3XUcIrZcjPN3Sn/764ckXXhy4Lu2fNXIDxNwFwRiuXlhRtYtG61JpgG1Xg4gO1dMfvnSI9ziN3yt2/wm6a269fz/WrSjG+lxbfVJRNVUOmYJVIIZ3TUp3/6rMfoaOd//dMyP37Da2eo69MXHaUfN2XYjMPh2mBqm3dK/up4w3BD51+kxu7EbZhrXl+lUnzGLPcfweJA1mvSigYWGxXn4a8NYeuJd3G8elsb1zudhN0OthTIINblNr9NkiPBDv5p0X7jGeuDPcIsoYMUZ3w46oygOuAR581595BC9QWnpf7tPfwfYNGCkcjVHAUcJyufSJZ+48iuV0WXq/bH0VXb22d/HcSSPu2mE8/D+A++T3kW557X3+Rw7WV2kau/7TW2dvnzTGDEG/9OAnH/kiNfNrSx/IP8Gw02mGy8mn9m/88NaPPvXYOw+iPfbYY88++8XmfjhOHl/+IP+BiJ3Ny1P/8YfFteNrmzvSb4ItPrB8vNk80TxO1jxx4vh9y5uHo9v/A1CR/Jq3TX1UAAAAAElFTkSuQmCC", "114410599270643"),
            color = Color3.fromRGB(232, 190, 96),
            spots = {
            { name = "Spot 1", pos = Vector3.new(-9165.2, 1250, -6625.9) },
            { name = "Spot 2", pos = Vector3.new(-9090.3, 1317.9, -6600.9) },
            { name = "Spot 3", pos = Vector3.new(-9014.7, 1250, -6575.2) },
            },
        },
        {
            name = "Fish", icon = "🐟",
            assetId = AreaTP.icon("fish", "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", "127234197393484"),
            color = Color3.fromRGB(232, 190, 96),
            spots = {
                { name = "Spot 1", pos = Vector3.new(-8295, 1228, -6312) },
                { name = "Spot 2", pos = Vector3.new(-8381, 1245, -6157) },
                { name = "Spot 3", pos = Vector3.new(-7871, 1236, -6306) },
            },
        },
    }

    -- ══════════════════════════════════════════════
    -- BADGE STATE — sama persis TpPlayer
    -- ══════════════════════════════════════════════
    local function setBadgeState(badge, label, state)
        if not badge or not badge.Parent then return end
        if state == "idle" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = C.Accent, BackgroundTransparency = 0.05}):Play()
            label.Text = "TP"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 10 or 11
        elseif state == "loading" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(255, 190, 70), BackgroundTransparency = 0}):Play()
            label.Text = "..."
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 11 or 12
        elseif state == "success" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(60, 200, 110), BackgroundTransparency = 0}):Play()
            label.Text = "Success"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 9 or 10
            task.delay(1.4, function()
                if badge and badge.Parent and label and label.Parent then
                    setBadgeState(badge, label, "idle")
                end
            end)
        elseif state == "failed" then
            TweenService:Create(badge, TweenInfo.new(0.18),
                {BackgroundColor3 = Color3.fromRGB(230, 70, 70), BackgroundTransparency = 0}):Play()
            label.Text = "Failed"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextSize = IS_MOBILE and 9 or 10
            task.delay(1.4, function()
                if badge and badge.Parent and label and label.Parent then
                    setBadgeState(badge, label, "idle")
                end
            end)
        end
    end

    -- ══════════════════════════════════════════════
    -- HELPER: bikin ImageLabel buat asset icon
    -- ══════════════════════════════════════════════
    local function createIconImage(parent, assetId, size, zIndex)
        local img = Instance.new("ImageLabel")
        img.Name = "IconImage"
        img.Size = UDim2.fromOffset(size, size)
        img.Position = UDim2.new(0.5, 0, 0.5, 0)
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.BackgroundTransparency = 1
        img.Image = tostring(assetId):match("^rbx") and tostring(assetId)
            or "rbxassetid://" .. tostring(assetId)
        img.ScaleType = Enum.ScaleType.Fit
        img.ZIndex = zIndex or 11
        img.Active = false
        img.Selectable = false
        img.Parent = parent
        return img
    end

    -- ══════════════════════════════════════════════
    -- SPOT ROW BUILDER — style TpPlayer
    -- ══════════════════════════════════════════════
    local function createSpotRow(spot, mapData, layoutOrder, parentFrame)
        local rowHeight = IS_MOBILE and 62 or 68
        local pad = 10

        local row = Instance.new("Frame")
        row.Name = mapData.name .. "_" .. spot.name
        row.Size = UDim2.new(1, -4, 0, rowHeight)
        row.BackgroundColor3 = C.Surface2
        row.BackgroundTransparency = 0.05
        row.BorderSizePixel = 0
        row.ClipsDescendants = false
        row.LayoutOrder = layoutOrder
        row.ZIndex = 9
        row.Parent = parentFrame
        registerTheme(row, "Surface2", "BackgroundColor3")

        local rowCorner = Instance.new("UICorner")
        rowCorner.CornerRadius = UDim.new(0, 14)
        rowCorner.Parent = row

        local rowStroke = Instance.new("UIStroke")
        rowStroke.Color = C.Accent
        rowStroke.Thickness = 1
        rowStroke.Transparency = 0.85
        rowStroke.Parent = row
        registerTheme(rowStroke, "Accent", "Color")

        -- ICON RING + BOX bulat
        local iconSize = IS_MOBILE and 46 or 50

        local iconRing = Instance.new("Frame")
        iconRing.Size = UDim2.fromOffset(iconSize + 4, iconSize + 4)
        iconRing.Position = UDim2.new(0, pad - 2, 0.5, -(iconSize + 4) / 2)
        iconRing.BackgroundColor3 = mapData.color
        iconRing.BackgroundTransparency = 0.45
        iconRing.BorderSizePixel = 0
        iconRing.ZIndex = 9
        iconRing.Active = false
        iconRing.Selectable = false
        iconRing.Parent = row

        local ringCorner = Instance.new("UICorner")
        ringCorner.CornerRadius = UDim.new(1, 0)
        ringCorner.Parent = iconRing

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.fromOffset(iconSize, iconSize)
        iconBox.Position = UDim2.new(0, pad, 0.5, -iconSize / 2)
        iconBox.BackgroundColor3 = mapData.color
        iconBox.BackgroundTransparency = 0.85
        iconBox.BorderSizePixel = 0
        iconBox.ZIndex = 10
        iconBox.Active = false
        iconBox.Selectable = false
        iconBox.Parent = row

        local iconBoxCorner = Instance.new("UICorner")
        iconBoxCorner.CornerRadius = UDim.new(1, 0)
        iconBoxCorner.Parent = iconBox

        -- ⭐ pakai asset image (fallback ke emoji kalau assetId gak ada)
        if mapData.assetId then
            iconRing.BackgroundTransparency = 1
            iconBox.BackgroundTransparency = 1
            createIconImage(iconBox, mapData.assetId, iconSize + 4, 11)
        else
            local iconLbl = Instance.new("TextLabel")
            iconLbl.Size = UDim2.fromScale(1, 1)
            iconLbl.BackgroundTransparency = 1
            iconLbl.Text = mapData.icon
            iconLbl.Font = Enum.Font.GothamBold
            iconLbl.TextSize = IS_MOBILE and 22 or 24
            iconLbl.Active = false
            iconLbl.Selectable = false
            iconLbl.ZIndex = 11
            iconLbl.Parent = iconBox
        end

        -- TEXT 2 BARIS
        local textX = pad + iconSize + 12

        local spotName = Instance.new("TextLabel")
        spotName.Size = UDim2.new(1, -(textX + 100), 0, 22)
        spotName.Position = UDim2.fromOffset(textX, IS_MOBILE and 10 or 13)
        spotName.BackgroundTransparency = 1
        spotName.Text = mapData.name .. " • " .. spot.name
        spotName.TextColor3 = C.Text
        spotName.Font = Enum.Font.GothamBold
        spotName.TextSize = IS_MOBILE and 12 or 13
        spotName.TextXAlignment = Enum.TextXAlignment.Left
        spotName.TextTruncate = Enum.TextTruncate.AtEnd
        spotName.Active = false
        spotName.Selectable = false
        spotName.ZIndex = 10
        spotName.Parent = row
        registerTheme(spotName, "Text", "TextColor3")

        local subRow = Instance.new("Frame")
        subRow.Size = UDim2.new(1, -(textX + 100), 0, 16)
        subRow.Position = UDim2.fromOffset(textX, IS_MOBILE and 32 or 37)
        subRow.BackgroundTransparency = 1
        subRow.ZIndex = 10
        subRow.Active = false
        subRow.Selectable = false
        subRow.Parent = row

        local statusDot = Instance.new("Frame")
        statusDot.Size = UDim2.fromOffset(6, 6)
        statusDot.Position = UDim2.new(0, 0, 0.5, -3)
        statusDot.BackgroundColor3 = mapData.color
        statusDot.BorderSizePixel = 0
        statusDot.ZIndex = 10
        statusDot.Active = false
        statusDot.Selectable = false
        statusDot.Parent = subRow

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = statusDot

        local coordLbl = Instance.new("TextLabel")
        coordLbl.Size = UDim2.new(1, -12, 1, 0)
        coordLbl.Position = UDim2.fromOffset(12, 0)
        coordLbl.BackgroundTransparency = 1
        coordLbl.Text = string.format("X:%d  Y:%d  Z:%d",
            math.floor(spot.pos.X), math.floor(spot.pos.Y), math.floor(spot.pos.Z))
        coordLbl.TextColor3 = C.Muted
        coordLbl.Font = Enum.Font.GothamSemibold
        coordLbl.TextSize = IS_MOBILE and 9 or 10
        coordLbl.TextXAlignment = Enum.TextXAlignment.Left
        coordLbl.TextTruncate = Enum.TextTruncate.AtEnd
        coordLbl.Active = false
        coordLbl.Selectable = false
        coordLbl.ZIndex = 10
        coordLbl.Parent = subRow
        registerTheme(coordLbl, "Muted", "TextColor3")

        -- BADGE TP
        local badgeW = IS_MOBILE and 64 or 72
        local badgeH = 30

        local badge = Instance.new("TextButton")
        badge.Text = ""
        badge.AutoButtonColor = false
        badge.Active = true
        badge.Selectable = true
        badge.Size = UDim2.fromOffset(badgeW, badgeH)
        badge.Position = UDim2.new(1, -(badgeW + 12), 0.5, -badgeH / 2)
        badge.BackgroundColor3 = C.Accent
        badge.BackgroundTransparency = 0.05
        badge.BorderSizePixel = 0
        badge.ZIndex = 10
        badge.Parent = row
        registerTheme(badge, "Accent", "BackgroundColor3")

        local badgeCorner = Instance.new("UICorner")
        badgeCorner.CornerRadius = UDim.new(1, 0)
        badgeCorner.Parent = badge

        local badgeGradient = Instance.new("UIGradient")
        badgeGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 220, 220)),
        })
        badgeGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.75),
            NumberSequenceKeypoint.new(1, 1),
        })
        badgeGradient.Rotation = 45
        badgeGradient.Parent = badge

        local badgeLabel = Instance.new("TextLabel")
        badgeLabel.Size = UDim2.fromScale(1, 1)
        badgeLabel.BackgroundTransparency = 1
        badgeLabel.Text = "TP"
        badgeLabel.TextColor3 = Color3.new(1, 1, 1)
        badgeLabel.Font = Enum.Font.GothamBold
        badgeLabel.TextSize = IS_MOBILE and 10 or 11
        badgeLabel.Active = false
        badgeLabel.Selectable = false
        badgeLabel.ZIndex = 11
        badgeLabel.Parent = badge

        badge.MouseButton1Click:Connect(function()
            if not _G.VRILZ_AreaTP then
                notify("AreaTP not ready", "error")
                setBadgeState(badge, badgeLabel, "failed")
                return
            end
            setBadgeState(badge, badgeLabel, "loading")
            notify("TP to " .. mapData.name .. " • " .. spot.name, "info")
            task.spawn(function()
                local ok = _G.VRILZ_AreaTP.TpByStep(spot.pos.X, spot.pos.Y, spot.pos.Z)
                if ok then
                    setBadgeState(badge, badgeLabel, "success")
                    notify("Arrived at " .. spot.name, "success")
                else
                    setBadgeState(badge, badgeLabel, "failed")
                    notify("TP failed", "error")
                end
            end)
        end)

        badge.MouseEnter:Connect(function()
            TweenService:Create(badge, TweenInfo.new(0.12),
                {BackgroundTransparency = -0.1}):Play()
            TweenService:Create(rowStroke, TweenInfo.new(0.12),
                {Transparency = 0.4}):Play()
        end)

        badge.MouseLeave:Connect(function()
            TweenService:Create(badge, TweenInfo.new(0.12),
                {BackgroundTransparency = 0.05}):Play()
            TweenService:Create(rowStroke, TweenInfo.new(0.12),
                {Transparency = 0.85}):Play()
        end)

        return row
    end

    -- ══════════════════════════════════════════════
    -- MAP CARD BUILDER — dropdown expand/collapse
    -- ══════════════════════════════════════════════
    local SPOT_H = IS_MOBILE and 62 or 68
    local SPOT_GAP = 6
    local HEADER_H = IS_MOBILE and 62 or 68

    local function buildMapCard(mapData, order)
        local container = Instance.new("Frame")
        container.Name = "Map_" .. mapData.name
        container.Size = UDim2.new(1, -4, 0, HEADER_H)
        container.BackgroundTransparency = 1
        container.ClipsDescendants = true
        container.LayoutOrder = order
        container.ZIndex = 9
        container.Parent = aList

        local cLayout = Instance.new("UIListLayout")
        cLayout.Padding = UDim.new(0, SPOT_GAP)
        cLayout.SortOrder = Enum.SortOrder.LayoutOrder
        cLayout.Parent = container

        -- ═══ HEADER CARD (klik buat expand) ═══
        local mapCard = Instance.new("Frame")
        mapCard.Size = UDim2.new(1, 0, 0, HEADER_H)
        mapCard.BackgroundColor3 = C.Surface2
        mapCard.BackgroundTransparency = 0.05
        mapCard.BorderSizePixel = 0
        mapCard.LayoutOrder = 1
        mapCard.ZIndex = 9
        mapCard.Parent = container
        registerTheme(mapCard, "Surface2", "BackgroundColor3")

        local mc = Instance.new("UICorner")
        mc.CornerRadius = UDim.new(0, 14)
        mc.Parent = mapCard

        local ms = Instance.new("UIStroke")
        ms.Color = C.Accent
        ms.Thickness = 1
        ms.Transparency = 0.85
        ms.Parent = mapCard
        registerTheme(ms, "Accent", "Color")

        -- icon ring + box bulat (sama style TpPlayer)
        local iSz = IS_MOBILE and 46 or 50

        local iRing = Instance.new("Frame")
        iRing.Size = UDim2.fromOffset(iSz + 4, iSz + 4)
        iRing.Position = UDim2.new(0, 8, 0.5, -(iSz + 4) / 2)
        iRing.BackgroundColor3 = mapData.color
        iRing.BackgroundTransparency = 0.45
        iRing.BorderSizePixel = 0
        iRing.ZIndex = 9
        iRing.Active = false
        iRing.Selectable = false
        iRing.Parent = mapCard

        local irc = Instance.new("UICorner")
        irc.CornerRadius = UDim.new(1, 0)
        irc.Parent = iRing

        local iBox = Instance.new("Frame")
        iBox.Size = UDim2.fromOffset(iSz, iSz)
        iBox.Position = UDim2.new(0, 10, 0.5, -iSz / 2)
        iBox.BackgroundColor3 = mapData.color
        iBox.BackgroundTransparency = 0.85
        iBox.BorderSizePixel = 0
        iBox.ZIndex = 10
        iBox.Active = false
        iBox.Selectable = false
        iBox.Parent = mapCard

        local ibc = Instance.new("UICorner")
        ibc.CornerRadius = UDim.new(1, 0)
        ibc.Parent = iBox

        -- ⭐ pakai asset image
        if mapData.assetId then
            iRing.BackgroundTransparency = 1
            iBox.BackgroundTransparency = 1
            createIconImage(iBox, mapData.assetId, iSz + 4, 11)
        else
            local iLbl = Instance.new("TextLabel")
            iLbl.Size = UDim2.fromScale(1, 1)
            iLbl.BackgroundTransparency = 1
            iLbl.Text = mapData.icon
            iLbl.Font = Enum.Font.GothamBold
            iLbl.TextSize = IS_MOBILE and 22 or 24
            iLbl.Active = false
            iLbl.Selectable = false
            iLbl.ZIndex = 11
            iLbl.Parent = iBox
        end

        -- nama map + jumlah spot
        local textX = 10 + iSz + 12

        local nLbl = Instance.new("TextLabel")
        nLbl.Size = UDim2.new(1, -(textX + 60), 0, 22)
        nLbl.Position = UDim2.fromOffset(textX, IS_MOBILE and 10 or 13)
        nLbl.BackgroundTransparency = 1
        nLbl.Text = mapData.name
        nLbl.TextColor3 = C.Text
        nLbl.Font = Enum.Font.GothamBold
        nLbl.TextSize = IS_MOBILE and 12 or 13
        nLbl.TextXAlignment = Enum.TextXAlignment.Left
        nLbl.Active = false
        nLbl.Selectable = false
        nLbl.ZIndex = 10
        nLbl.Parent = mapCard
        registerTheme(nLbl, "Text", "TextColor3")

        local sLbl = Instance.new("TextLabel")
        sLbl.Size = UDim2.new(1, -(textX + 60), 0, 16)
        sLbl.Position = UDim2.fromOffset(textX, IS_MOBILE and 32 or 37)
        sLbl.BackgroundTransparency = 1
        sLbl.Text = #mapData.spots > 0 and (#mapData.spots .. " spots available") or "Koordinat belum diisi"
        sLbl.TextColor3 = C.Muted
        sLbl.Font = Enum.Font.GothamSemibold
        sLbl.TextSize = IS_MOBILE and 9 or 10
        sLbl.TextXAlignment = Enum.TextXAlignment.Left
        sLbl.Active = false
        sLbl.Selectable = false
        sLbl.ZIndex = 10
        sLbl.Parent = mapCard
        registerTheme(sLbl, "Muted", "TextColor3")

        -- arrow indicator
        local arrow = Instance.new("TextButton")
        arrow.Size = UDim2.fromOffset(32, 32)
        arrow.Position = UDim2.new(1, -42, 0.5, -16)
        arrow.BackgroundColor3 = C.Surface3
        arrow.BackgroundTransparency = 0.3
        arrow.BorderSizePixel = 0
        arrow.Text = "▼"
        arrow.TextColor3 = C.Text
        arrow.Font = Enum.Font.GothamBold
        arrow.TextSize = IS_MOBILE and 12 or 13
        arrow.AutoButtonColor = false
        arrow.Active = true
        arrow.Selectable = true
        arrow.ZIndex = 10
        arrow.Parent = mapCard
        registerTheme(arrow, "Surface3", "BackgroundColor3")
        registerTheme(arrow, "Text", "TextColor3")
        local arc = Instance.new("UICorner")
        arc.CornerRadius = UDim.new(1, 0)
        arc.Parent = arrow

        -- ═══ SPOT LIST (collapsed) ═══
        local spotList = Instance.new("Frame")
        spotList.Size = UDim2.new(1, 0, 0, 0)
        spotList.BackgroundTransparency = 1
        spotList.ClipsDescendants = true
        spotList.LayoutOrder = 2
        spotList.Visible = false
        spotList.ZIndex = 9
        spotList.Parent = container

        local spLayout = Instance.new("UIListLayout")
        spLayout.Padding = UDim.new(0, SPOT_GAP)
        spLayout.SortOrder = Enum.SortOrder.LayoutOrder
        spLayout.Parent = spotList

        for i, spot in ipairs(mapData.spots) do
            createSpotRow(spot, mapData, i, spotList)
        end

        -- ═══ EXPAND / COLLAPSE ═══
        local expanded = false
        local function toggle()
            expanded = not expanded
            arrow.Text = expanded and "▲" or "▼"
            TweenService:Create(ms, TweenInfo.new(0.2),
                {Transparency = expanded and 0.4 or 0.85}):Play()

            local listH = #mapData.spots * SPOT_H + math.max(0, #mapData.spots - 1) * SPOT_GAP
            if expanded then
                spotList.Visible = true
                spotList.Size = UDim2.new(1, 0, 0, listH)
            end
            TweenService:Create(container, TweenInfo.new(0.2), {
                Size = expanded and UDim2.new(1, -4, 0, HEADER_H + SPOT_GAP + listH)
                    or UDim2.new(1, -4, 0, HEADER_H)
            }):Play()
            if not expanded then
                task.delay(0.22, function()
                    if not expanded then
                        spotList.Size = UDim2.new(1, 0, 0, 0)
                        spotList.Visible = false
                    end
                end)
            end
        end

        arrow.MouseButton1Click:Connect(toggle)
        mapCard.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                if input.Position.X < mapCard.AbsolutePosition.X + mapCard.AbsoluteSize.X - 50 then
                    toggle()
                end
            end
        end)

        mapCard.MouseEnter:Connect(function()
            TweenService:Create(ms, TweenInfo.new(0.12), {Transparency = 0.4}):Play()
        end)
        mapCard.MouseLeave:Connect(function()
            if not expanded then
                TweenService:Create(ms, TweenInfo.new(0.12), {Transparency = 0.85}):Play()
            end
        end)
    end

    for i, mapData in ipairs(AREA_DATA) do
        buildMapCard(mapData, i)
    end
end

registerTab("Info", "129516985087314", "Info", true)
registerTab("AutoSummit", "127064137622496", "Auto Summit", true)
registerTab("AutoFish", "118895892824960", "Auto Fish", true)
registerTab("LiveChat", "83047761221446", "Live Chat", true)
registerTab("Shop", "101498199599518", "Shop", true)
registerTab("AutoJoin", "136721873691827", "Auto Join", true)
registerTab("TpPlayer", "82564543475021", "Tp Player", true)
registerTab("AreaTp",   "76481180163232", "Area TP",   true)
registerTab("Webhook", "78129393420657", "Webhook", true)
registerTab("Settings", "97834340359225", "Settings", true)

                -- ⭐ AUTO BUKA TAB INFO PAS PERTAMA LAUNCH
    task.defer(function()
        local tries = 0
        while tries < 30 do
            if type(_G.VRILZ_SwitchTab) == "table"
                and type(_G.VRILZ_SwitchTab.Info) == "function" then
                local ok, err = pcall(_G.VRILZ_SwitchTab.Info)
                if not ok then
                    warn("[TAB] Auto-open Info failed: " .. tostring(err))
                end
                return
            end
            task.wait(0.1)
            tries = tries + 1
        end
        warn("[TAB] _G.VRILZ_SwitchTab.Info not registered after 3s!")
    end)

        -- Drag handler (PC + Mobile) — single source of truth
do
    local dragging = false
    local dragStart = nil
    local startPos = nil
    local dragInput = nil

    local function isPress(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end

    header.InputBegan:Connect(function(input)
        if not isPress(input) then return end

        -- Jangan drag kalau klik area tombol close/min (kanan header)
        local posX = input.Position.X
        if posX > (header.AbsolutePosition.X + header.AbsoluteSize.X - 90) then return end
        if dragging then return end  -- ⭐ FIX: jangan re-trigger

        dragging = true
        dragStart = input.Position
        startPos = main.Position
        dragInput = input
    end)

    -- ⭐ FIX: reset via global InputEnded, gak peduli di mana jari/mouse diangkat
    UserInputService.InputEnded:Connect(function(input)
        if dragInput == input then
            dragging = false
            dragInput = nil
            dragStart = nil
            startPos = nil
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if not dragStart or not startPos then return end

        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end)
end

   return main
end
-- ============================================================
-- KEY SYSTEM GATE
-- Only adds a window before the existing loading screen.
-- Existing main UI/loading code remains unchanged.
-- ============================================================

local function getHttpRequest()
    return (syn and syn.request)
        or (http and http.request)
        or (http_request)
        or (request)
end

local function getKeyStorage()
    local ok, env = pcall(function()
        if getgenv then
            return getgenv()
        end
        return _G
    end)
    if ok and type(env) == "table" then
        return env
    end
    return _G
end

local function loadSavedKey()
    local env = getKeyStorage()
    local saved = env.VRILZ_KEY
    if type(saved) == "string" and saved:gsub("%s+", "") ~= "" then
        return saved
    end

    if readfile and isfile then
        local okFile, exists = pcall(isfile, "vrilz_key.txt")
        if okFile and exists then
            local okRead, content = pcall(readfile, "vrilz_key.txt")
            if okRead and type(content) == "string" and content:gsub("%s+", "") ~= "" then
                return content
            end
        end
    end

    return nil
end

local function saveKey(key)
    key = tostring(key or ""):gsub("^%s+", ""):gsub("%s+$", ""):upper()
    if key == "" then return end

    local env = getKeyStorage()
    env.VRILZ_KEY = key

    if writefile then
        pcall(writefile, "vrilz_key.txt", key)
    end

    -- ⭐ Update _RealKeyType juga — biar transisi OFF pakai key baru
    if Shared then
        Shared._RealKeyType = Shared.KeyType
        Shared._RealKeyExpiresAt = Shared.KeyExpiresAt or 0
    end
end

local function clearSavedKey()
    local env = getKeyStorage()
    env.VRILZ_KEY = nil
    if delfile and isfile then
        local okFile, exists = pcall(isfile, "vrilz_key.txt")
        if okFile and exists then
            pcall(delfile, "vrilz_key.txt")
        end
    end
end

local function applyKeyInfo(data, key)
    if type(data) ~= "table" then return end
    Shared = Shared or {}
    Shared.KeyValue = key
    Shared.KeyType = tostring(data.type or data.key_type or "UNKNOWN"):upper()
    Shared.KeyExpiresAt = tonumber(data.expires_at or data.expiry or 0) or 0
end

-- Stable device ID for Premium device-limit tracking.
-- Persists in executor file storage when available, so the same device
-- is recognized again after rejoining/reloading the script.
local function getStableDeviceId()
    local env = getKeyStorage()
    local cached = env.VRILZ_DEVICE_ID
    if type(cached) == "string" and #cached >= 8 then
        return cached
    end

    local fileName = "vrilz_device_id.txt"

    if readfile and isfile then
        local okFile, exists = pcall(isfile, fileName)
        if okFile and exists then
            local okRead, content = pcall(readfile, fileName)
            if okRead and type(content) == "string" then
                content = content:gsub("^%s+", ""):gsub("%s+$", "")
                if #content >= 8 then
                    env.VRILZ_DEVICE_ID = content
                    return content
                end
            end
        end
    end

    local HttpService = game:GetService("HttpService")
    local generated = nil

    pcall(function()
        generated = HttpService:GenerateGUID(false)
    end)

    if type(generated) ~= "string" or #generated < 8 then
        generated = tostring(LocalPlayer.UserId) .. "-" .. tostring(game.PlaceId)
    end

    env.VRILZ_DEVICE_ID = generated

    if writefile then
        pcall(writefile, fileName, generated)
    end

    return generated
end

local function verifyKeyWithServer(key)
    key = tostring(key or ""):gsub("^%s+", ""):gsub("%s+$", ""):upper()
    if key == "" then
        return false, "Please enter a key first."
    end

    if KEY_SYSTEM_URL:find("YOUR%-KEY%-SYSTEM") then
        return false, "Please set the Key System URL first."
    end

    local HttpService = game:GetService("HttpService")
    local payload = HttpService:JSONEncode({
        username = LocalPlayer.Name,
        key = key,
        device_id = getStableDeviceId(),
    })
    local url = KEY_SYSTEM_URL:gsub("/$", "") .. "/api/redeem"

    local ok, response = pcall(function()
        local req = getHttpRequest()
        if req then
            return req({
                Url = url,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Accept"] = "application/json",
                },
                Body = payload,
            })
        end

        return {
            StatusCode = 200,
            Body = HttpService:PostAsync(
                url,
                payload,
                Enum.HttpContentType.ApplicationJson,
                false,
                { ["Accept"] = "application/json" }
            )
        }
    end)

    if not ok or not response then
        return false, "Cannot connect to Key System."
    end

    local status = tonumber(response.StatusCode or response.Status or 0) or 0
    local body = response.Body or response.body or ""
    local decodedOk, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)

    if decodedOk and type(data) == "table" then
        if data.success == true then
            return true, data.message or "Key valid.", data
        end
        local serverMessage = tostring(data.message or "Invalid key.")
        if status > 0 and status ~= 200 then
            serverMessage = serverMessage .. " [HTTP " .. tostring(status) .. "]"
        end
        return false, serverMessage, data
    end

    if status >= 200 and status < 300 then
        return false, "Invalid Key System response."
    end

    return false, "Key System server error [HTTP " .. tostring(status) .. "]."
end

-- Mengecek key yang SUDAH pernah diredeem tanpa membuat redeem kedua.
-- Return: (valid, message, data, isNetworkError)
local function verifySavedKeyWithServer(key)
    key = tostring(key or ""):gsub("^%s+", ""):gsub("%s+$", ""):upper()
    if key == "" then
        return false, "Saved key is empty.", nil, false
    end

    local HttpService = game:GetService("HttpService")
    local payload = HttpService:JSONEncode({
        username = LocalPlayer.Name,
        key = key,
        device_id = getStableDeviceId(),
    })
    local url = KEY_SYSTEM_URL:gsub("/$", "") .. "/api/verify"

    local ok, response = pcall(function()
        local req = getHttpRequest()
        if req then
            return req({
                Url = url,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Accept"] = "application/json",
                },
                Body = payload,
            })
        end

        return {
            StatusCode = 200,
            Body = HttpService:PostAsync(
                url,
                payload,
                Enum.HttpContentType.ApplicationJson,
                false,
                { ["Accept"] = "application/json" }
            )
        }
    end)

    -- ⭐ Network / request gagal total → bukan invalid key
    if not ok or not response then
        return false, "Cannot verify saved key (network).", nil, true
    end

    local status = tonumber(response.StatusCode or response.Status or 0) or 0
    local body = response.Body or response.body or ""
    local decodedOk, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)

    -- ⭐ Server error 5xx → network/server issue, bukan invalid
    if status >= 500 then
        return false, "Key server error [HTTP " .. tostring(status) .. "]", nil, true
    end

    -- ⭐ Response bukan JSON valid → anggap network error
    if not decodedOk or type(data) ~= "table" then
        if status >= 200 and status < 300 then
            return false, "Invalid Key System response.", nil, true
        end
        return false, "Invalid key.", nil, false
    end

    if data.success == true then
        return true, data.message or "Key is still active.", data, false
    end

    -- ⭐ Cek apakah ini network-ish error dari server
    local msg = tostring(data.message or "")
    local msgLower = msg:lower()
    if msgLower:find("network")
        or msgLower:find("timeout")
        or msgLower:find("connect")
        or msgLower:find("server")
        or msgLower:find("unavailable")
    then
        return false, msg, data, true
    end

    -- ⭐ Invalid key beneran
    return false, msg ~= "" and msg or "Invalid key.", data, false
end

-- ============================================================
-- ACCOUNT LOGIN (username + password website, wajib ada balance)
-- Disimpan di _G supaya tidak menambah local di chunk utama.
-- Yang disimpan di file hanya token, bukan password.
-- ============================================================
_G.VRILZ_Account = {
    FILE = "vrilz_account.txt",

    load = function()
        local env = getKeyStorage()
        if type(env.VRILZ_ACCOUNT_TOKEN) == "string" and env.VRILZ_ACCOUNT_TOKEN ~= "" then
            return env.VRILZ_ACCOUNT_TOKEN
        end
        if readfile and isfile then
            local okFile, exists = pcall(isfile, "vrilz_account.txt")
            if okFile and exists then
                local okRead, content = pcall(readfile, "vrilz_account.txt")
                if okRead and type(content) == "string" then
                    content = content:gsub("%s+", "")
                    if content ~= "" then return content end
                end
            end
        end
        return nil
    end,

    save = function(token)
        getKeyStorage().VRILZ_ACCOUNT_TOKEN = token
        if writefile then pcall(writefile, "vrilz_account.txt", token) end
    end,

    clear = function()
        getKeyStorage().VRILZ_ACCOUNT_TOKEN = nil
        if writefile then pcall(writefile, "vrilz_account.txt", "") end
    end,

    -- Return: (valid, message, data, status)
    request = function(path, body)
        local HttpService = game:GetService("HttpService")
        local url = KEY_SYSTEM_URL:gsub("/$", "") .. path
        local ok, response = pcall(function()
            local payload = HttpService:JSONEncode(body)
            local req = getHttpRequest()
            if req then
                return req({
                    Url = url,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
                    Body = payload,
                })
            end
            return { StatusCode = 200, Body = HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson) }
        end)
        if not ok or not response then
            return false, "Cannot connect to server.", nil, 0
        end
        local status = tonumber(response.StatusCode or response.Status or 0) or 0
        local okDec, data = pcall(function()
            return HttpService:JSONDecode(response.Body or response.body or "")
        end)
        if not okDec or type(data) ~= "table" then
            return false, "Server error [HTTP " .. tostring(status) .. "].", nil, status
        end
        return data.success == true, tostring(data.message or "Login failed."), data, status
    end,

    apply = function(data)
        Shared = Shared or {}
        Shared.LoginMode = "ACCOUNT"
        Shared.AccountName = tostring(data.username or "-")
        Shared.KeyValue = nil
        Shared.KeyType = tostring(data.tier or "FREE"):upper()
        Shared.KeyExpiresAt = tonumber(data.expires_at or 0) or 0
        Shared._RealKeyType = Shared.KeyType
        Shared._RealKeyExpiresAt = Shared.KeyExpiresAt
    end,
}

local function buildLoadingScreen(parent)
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local TextService = game:GetService("TextService")
    local UIS = game:GetService("UserInputService")
    local LocalPlayer = game:GetService("Players").LocalPlayer

    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)

    local W, H = 480, 300
    local scale = math.clamp(math.min(vp.X / (W + 40), vp.Y / (H + 40)), 0.5, 1.15)
    local WHITE = Color3.new(1, 1, 1)
    local LITE = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local P = LITE and 0.5 or 1

    local C = {
        Red = Color3.fromRGB(235, 40, 55),
        Glow = Color3.fromRGB(255, 105, 118),
        Deep = Color3.fromRGB(90, 12, 22),
        Gold = Color3.fromRGB(255, 208, 128),
        Champ = Color3.fromRGB(255, 238, 200),
        Text = Color3.fromRGB(250, 245, 246),
        Dim = Color3.fromRGB(160, 136, 142),
    }

    local rng = Random.new()
    local function rr(a, b) return a + (b - a) * rng:NextNumber() end
    local function pick()
        local x = rng:NextNumber()
        if x < 0.5 then return C.Gold end
        if x < 0.85 then return C.Glow end
        return WHITE
    end

    local function new(class, props, par)
        local o = Instance.new(class)
        for k, v in pairs(props or {}) do o[k] = v end
        o.Parent = par
        return o
    end
    local function corner(p, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
    local function stroke(p, col, th, tr)
        return new("UIStroke", {
            Color = col, Thickness = th, Transparency = tr,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, p)
    end
    local function label(par, props)
        props.BackgroundTransparency = 1
        props.BorderSizePixel = 0
        return new("TextLabel", props, par)
    end
    local function tween(obj, t, goal, style, dir)
        local tw = TweenService:Create(obj,
            TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
        tw:Play()
        return tw
    end
    local function taper(mid)
        return NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, mid or 0),
            NumberSequenceKeypoint.new(1, 1),
        })
    end
    local function diamond(par, size, col, zi, tr)
        return new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            Rotation = 45,
            BackgroundColor3 = col,
            BackgroundTransparency = tr or 0,
            BorderSizePixel = 0,
            ZIndex = zi,
        }, par)
    end
    local function orb(par, size, col, zi, tr)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = col,
            BackgroundTransparency = tr or 0,
            BorderSizePixel = 0,
            ZIndex = zi,
        }, par)
        new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
        return f
    end
    local function ring(par, x, y, col, size, dur, thick, zi)
        local r = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = x and UDim2.fromOffset(x, y) or UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(6, 6),
            Rotation = 45,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = zi or 30,
        }, par)
        local s = new("UIStroke", { Color = col, Thickness = (thick or 2) * 0.5, Transparency = 0 }, r)
        tween(r, dur, { Size = UDim2.fromOffset(size, size) }, Enum.EasingStyle.Quart)
        tween(s, dur, { Transparency = 1 })
        task.delay(dur + 0.05, function() r:Destroy() end)
    end
    local function burst(par, x, y, n, dist, zi)
        for _ = 1, n do
            local ang = rng:NextNumber() * math.pi * 2
            local d = dist * rr(0.5, 1.2)
            local f
            if rng:NextNumber() < 0.5 then
                f = new("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.fromOffset(rr(8, 18), 2),
                    Rotation = math.deg(ang),
                    BackgroundColor3 = pick(),
                    BorderSizePixel = 0, ZIndex = zi or 32,
                }, par)
            else
                f = diamond(par, rr(3, 6), pick(), zi or 32)
            end
            local sx = x and UDim2.fromOffset(x, y) or UDim2.fromScale(0.5, 0.5)
            f.Position = sx
            local dur = rr(0.5, 1.1)
            local goal = { BackgroundTransparency = 1 }
            if x then
                goal.Position = UDim2.fromOffset(x + math.cos(ang) * d, y + math.sin(ang) * d)
            else
                goal.Position = UDim2.new(0.5, math.cos(ang) * d, 0.5, math.sin(ang) * d)
            end
            tween(f, dur, goal, Enum.EasingStyle.Quart)
            task.delay(dur + 0.05, function() f:Destroy() end)
        end
    end

    local alive = true
    local conns = {}
    local shimmers = {}

    local function shimmer(lbl, base, hi, spd, vertical)
        local g = new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, base),
                ColorSequenceKeypoint.new(0.4, base),
                ColorSequenceKeypoint.new(0.5, hi),
                ColorSequenceKeypoint.new(0.6, base),
                ColorSequenceKeypoint.new(1, base),
            }),
            Rotation = vertical and 90 or 0,
        }, lbl)
        shimmers[#shimmers + 1] = { g = g, spd = spd or 0.5, ph = rr(0, 2), v = vertical }
    end

    local kt = tostring((Shared and Shared.KeyType) or "FREE"):upper()
    local isAccount = Shared and Shared.LoginMode == "ACCOUNT"
    local shownUser = (isAccount and Shared.AccountName) or LocalPlayer.Name
    local exp = tonumber(Shared and Shared.KeyExpiresAt or 0) or 0
    local expText, remText
    if exp > 0 then
        local secs = math.floor(exp / 1000 - os.time())
        if secs <= 0 then
            expText, remText = "Expired", "0d 00h"
        else
            expText = os.date("%d/%m/%Y", math.floor(exp / 1000))
            remText = string.format("%dd %02dh", math.floor(secs / 86400), math.floor((secs % 86400) / 3600))
        end
    elseif kt == "FREE" then
        expText, remText = "-", "-"
    else
        expText, remText = "Lifetime", "Unlimited"
    end
    local execName = "Unknown"
    pcall(function()
        local n = identifyexecutor()
        if n and tostring(n) ~= "" then execName = tostring(n) end
    end)

    local dim = new("Frame", {
        Name = "LoadingDim",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(6, 2, 4),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 299,
    }, parent)
    tween(dim, 0.6, { BackgroundTransparency = 0.12 })

    local fx = new("Frame", {
        Name = "LoadingFX",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 299,
    }, parent)

    local auroras = {}
    local aCols = { C.Red, C.Gold, C.Deep }
    for i = 1, 3 do
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(vp.X * 0.35, vp.Y * 1.8),
            BackgroundColor3 = aCols[i],
            BorderSizePixel = 0, ZIndex = 299,
        }, fx)
        new("UIGradient", { Transparency = taper(i == 3 and 0.9 or 0.95) }, f)
        auroras[i] = f
    end

    local streaks = {}
    for i = 1, math.max(12, math.floor(30 * P)) do
        local h = rr(70, 200)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Size = UDim2.fromOffset(rr(0.8, 1.5), h),
            BackgroundColor3 = pick(),
            BackgroundTransparency = rr(0.35, 0.8),
            BorderSizePixel = 0, ZIndex = 299,
        }, fx)
        new("UIGradient", { Rotation = 90, Transparency = taper(0) }, f)
        streaks[i] = { f = f, x = rng:NextNumber(), y = rr(-0.2, 1.2), spd = rr(0.06, 0.24) }
    end

    local holder = new("Frame", {
        Name = "LoadingScreen",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1,
        ZIndex = 300,
    }, parent)
    local uiScale = new("UIScale", { Scale = scale * 0.8 }, holder)

    local card = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 301,
    }, holder)
    corner(card, 20)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 10, 15)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 4, 6)),
        }),
        Rotation = 120,
    }, card)
    local cardStroke = new("UIStroke", {
        Thickness = 1.5, Color = WHITE, Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, card)
    local borderGrad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Red),
            ColorSequenceKeypoint.new(0.25, Color3.fromRGB(40, 12, 18)),
            ColorSequenceKeypoint.new(0.5, C.Gold),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(40, 12, 18)),
            ColorSequenceKeypoint.new(1, C.Red),
        }),
    }, cardStroke)

    local content = new("CanvasGroup", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, card)
    corner(content, 20)

    local cAur = {}
    for i = 1, 2 do
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(170, 520),
            BackgroundColor3 = (i == 1) and C.Red or C.Gold,
            BorderSizePixel = 0, ZIndex = 1,
        }, content)
        new("UIGradient", { Transparency = taper(i == 1 and 0.9 or 0.95) }, f)
        cAur[i] = f
    end

    local innerGlow = new("Frame", {
        Position = UDim2.fromOffset(4, 4),
        Size = UDim2.fromOffset(W - 8, H - 8),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 44,
    }, content)
    corner(innerGlow, 17)
    local innerStroke = new("UIStroke", {
        Color = C.Glow, Thickness = 1, Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, innerGlow)

    local sweep = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(-200, H / 2),
        Size = UDim2.fromOffset(90, 460),
        Rotation = 20,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 40,
    }, content)
    new("UIGradient", { Transparency = taper(0.94) }, sweep)

    local logo = new("CanvasGroup", {
        Position = UDim2.fromOffset(20, 18),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, content)
    corner(logo, 12)
    new("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(130, 18, 34), Color3.fromRGB(26, 5, 10)),
        Rotation = 135,
    }, logo)
    local logoRing = new("Frame", {
        Position = UDim2.fromOffset(20, 18),
        Size = UDim2.fromOffset(46, 46),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 11,
    }, content)
    corner(logoRing, 12)
    local logoStroke = stroke(logoRing, C.Gold, 1, 0.2)
    local vh = label(logo, {
        Size = UDim2.fromScale(1, 1),
        Text = "VH", TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack, TextSize = 19, ZIndex = 8,
    })
    shimmer(vh, WHITE, C.Gold, 0.9)
    local logoImg = new("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = "",
        ScaleType = Enum.ScaleType.Crop,
        Visible = false,
        ZIndex = 9,
    }, logo)
    corner(logoImg, 12)
    local glint = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, -30, 0.5, 0),
        Size = UDim2.fromOffset(10, 70),
        Rotation = 25,
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0, ZIndex = 10,
    }, logo)

    task.spawn(function()
        if type(VH_AVATAR) ~= "string" or VH_AVATAR == "" then return end
        if not (writefile and isfile and getcustomasset) then return end
        local fname = "vh_loading_logo.jpg"
        local okE, exists = pcall(isfile, fname)
        if not (okE and exists) then
            local okG, c = pcall(function() return game:HttpGet(VH_AVATAR) end)
            if not okG or type(c) ~= "string" or #c < 100 then return end
            pcall(writefile, fname, c)
        end
        local okA, asset = pcall(getcustomasset, fname)
        if okA and asset and logoImg.Parent then
            logoImg.Image = asset
            logoImg.Visible = true
            vh.Visible = false
        end
    end)

    local word = "VRILZHUB"
    local letters = {}
    local brand = new("Frame", {
        Position = UDim2.fromOffset(78, 17),
        Size = UDim2.fromOffset(240, 28),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 6,
    }, content)
    local bx = 0
    for i = 1, #word do
        local ch = word:sub(i, i)
        local okW, wch = pcall(function()
            return TextService:GetTextSize(ch, 24, Enum.Font.GothamBlack, Vector2.new(1000, 1000)).X
        end)
        if not okW or not wch then wch = 17 end
        local l = label(brand, {
            Position = UDim2.fromOffset(bx, 0),
            Size = UDim2.fromOffset(wch + 2, 28),
            Text = ch, TextColor3 = WHITE, TextTransparency = 1,
            Font = Enum.Font.GothamBlack, TextSize = 24, ZIndex = 7,
        })
        letters[i] = { l = l, x = bx, t0 = os.clock() + 0.45 + i * 0.07 }
        bx = bx + wch + 2
    end
    local sub = label(content, {
        Position = UDim2.fromOffset(79, 46),
        Size = UDim2.fromOffset(200, 14),
        Text = "Mount Soreya", TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    })
    shimmer(sub, C.Dim, WHITE, 0.45)

    local ver = new("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromOffset(W - 20, 29),
        Size = UDim2.fromOffset(44, 22),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0, ZIndex = 6,
    }, content)
    corner(ver, 7)
    local verStroke = stroke(ver, C.Gold, 1, 0.6)
    local verLbl = label(ver, {
        Size = UDim2.fromScale(1, 1), Text = "v1.4", TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 7,
    })
    shimmer(verLbl, C.Text, C.Gold, 0.8)

    local divider = new("Frame", {
        Position = UDim2.fromOffset(20, 76),
        Size = UDim2.fromOffset(W - 40, 1),
        BackgroundColor3 = C.Gold,
        BorderSizePixel = 0, ZIndex = 5,
    }, content)
    local divGrad = new("UIGradient", { Transparency = taper(0.2) }, divider)

    local AV = 46
    local avGlow = new("Frame", {
        Position = UDim2.fromOffset(16, 88),
        Size = UDim2.fromOffset(AV + 8, AV + 8),
        BackgroundColor3 = C.Red,
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0, ZIndex = 5,
    }, content)
    corner(avGlow, 16)
    local avRing = new("Frame", {
        Position = UDim2.fromOffset(18, 90),
        Size = UDim2.fromOffset(AV + 4, AV + 4),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6,
    }, content)
    corner(avRing, 14)
    local avRingS = new("UIStroke", { Thickness = 2, Color = WHITE, Transparency = 0 }, avRing)
    local avGrad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Red),
            ColorSequenceKeypoint.new(0.5, C.Gold),
            ColorSequenceKeypoint.new(1, C.Red),
        }),
    }, avRingS)
    local av = new("ImageLabel", {
        Position = UDim2.fromOffset(20, 92),
        Size = UDim2.fromOffset(AV, AV),
        BackgroundColor3 = C.Deep,
        BorderSizePixel = 0,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 7,
    }, content)
    corner(av, 12)
    local avClip = new("CanvasGroup", {
        Position = UDim2.fromOffset(20, 92),
        Size = UDim2.fromOffset(AV, AV),
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9,
    }, content)
    corner(avClip, 12)
    local avScan = new("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = WHITE, BackgroundTransparency = 0.3,
        BorderSizePixel = 0, ZIndex = 9,
    }, avClip)

    local nameLbl = label(content, {
        Position = UDim2.fromOffset(78, 98),
        Size = UDim2.fromOffset(W - 98, 20),
        Text = LocalPlayer.DisplayName, TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
    })
    shimmer(nameLbl, C.Text, C.Gold, 0.5)
    label(content, {
        Position = UDim2.fromOffset(78, 119),
        Size = UDim2.fromOffset(W - 98, 14),
        Text = "@" .. shownUser, TextColor3 = C.Dim,
        Font = Enum.Font.GothamMedium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6,
    })

    local chipData = {
        { "KEY", kt, C.Gold },
        { "EXPIRES", expText, (expText == "Expired") and C.Glow or C.Text },
        { "REMAINING", remText, C.Text },
        { "EXECUTOR", execName, C.Text },
    }
    local CW, CG = 104, 8
    for i, d in ipairs(chipData) do
        local x = 20 + (i - 1) * (CW + CG)
        local f = new("Frame", {
            Position = UDim2.fromOffset(x, 160),
            Size = UDim2.fromOffset(CW, 38),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 6,
        }, content)
        corner(f, 10)
        local cs = stroke(f, C.Gold, 1, 1)
        local tl = label(f, {
            Position = UDim2.fromOffset(9, 5), Size = UDim2.new(1, -18, 0, 11),
            Text = d[1], TextColor3 = C.Dim, TextTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 8,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
        })
        local vl = label(f, {
            Position = UDim2.fromOffset(9, 18), Size = UDim2.new(1, -18, 0, 16),
            Text = d[2], TextColor3 = d[3], TextTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7,
        })
        task.delay(0.7 + i * 0.1, function()
            if not f.Parent then return end
            f.Position = UDim2.fromOffset(x, 174)
            tween(f, 0.5, { Position = UDim2.fromOffset(x, 160), BackgroundTransparency = 0.93 }, Enum.EasingStyle.Back)
            tween(cs, 0.5, { Transparency = 0.75 })
            tween(tl, 0.5, { TextTransparency = 0 })
            tween(vl, 0.5, { TextTransparency = 0 })
        end)
    end

    local statusLbl = label(content, {
        Position = UDim2.fromOffset(20, 208),
        Size = UDim2.fromOffset(300, 18),
        Text = "", TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    })
    shimmer(statusLbl, C.Text, C.Gold, 0.8)

    local percentLbl = label(content, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromOffset(W - 20, 204),
        Size = UDim2.fromOffset(110, 28),
        Text = "0%", TextColor3 = WHITE,
        Font = Enum.Font.GothamBold, TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8,
    })
    local pctScale = new("UIScale", { Scale = 1 }, percentLbl)
    shimmer(percentLbl, WHITE, C.Gold, 0.5, true)

    local BX, BY, BW, BH = 20, 240, W - 40, 4
    local track = new("Frame", {
        Position = UDim2.fromOffset(BX, BY),
        Size = UDim2.fromOffset(BW, BH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0, ZIndex = 6,
    }, content)
    corner(track, 2)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 7,
    }, track)
    corner(fill, 2)
    local fillGrad = new("UIGradient", {
        Color = ColorSequence.new(C.Red, C.Gold),
    }, fill)
    local barShine = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, -40, 0.5, 0),
        Size = UDim2.fromOffset(70, BH),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0, ZIndex = 8,
    }, fill)
    new("UIGradient", { Transparency = taper(0.5) }, barShine)
    local tip = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(2, BH + 8),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0, ZIndex = 9,
    }, track)
    local barFlash = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE, BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 10,
    }, track)
    corner(barFlash, 2)

    local phases = {
        { name = "License",   text = "Authenticating license", target = 0.22, dur = 4.0 },
        { name = "Modules",   text = "Loading modules",        target = 0.50, dur = 4.5 },
        { name = "Server",    text = "Syncing server",         target = 0.76, dur = 4.5 },
        { name = "Interface", text = "Preparing interface",    target = 1.00, dur = 4.0 },
    }
    local segs = {}
    local SW, SG = 104, 8
    local prev = 0
    for i, ph in ipairs(phases) do
        ph.start = prev
        prev = ph.target
        local x = 20 + (i - 1) * (SW + SG)
        local bg = new("Frame", {
            Position = UDim2.fromOffset(x, 262),
            Size = UDim2.fromOffset(SW, 4),
            BackgroundColor3 = WHITE, BackgroundTransparency = 0.9,
            BorderSizePixel = 0, ZIndex = 6,
        }, content)
        corner(bg, 2)
        local sf = new("Frame", {
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = C.Gold,
            BorderSizePixel = 0, ZIndex = 7,
        }, bg)
        corner(sf, 2)
        local tl = label(content, {
            Position = UDim2.fromOffset(x, 270),
            Size = UDim2.fromOffset(SW, 14),
            Text = ph.name, TextColor3 = C.Dim,
            Font = Enum.Font.GothamBold, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
        })
        segs[i] = { bg = bg, sf = sf, tl = tl, x = x, done = false }
    end

    local statusToken = 0
    local function setStatus(text, noDots)
        statusToken = statusToken + 1
        local my = statusToken
        task.spawn(function()
            for i = 1, #text do
                if my ~= statusToken or not alive then return end
                statusLbl.Text = text:sub(1, i)
                task.wait(0.03)
            end
            if noDots then return end
            local d = 0
            while my == statusToken and alive do
                d = d % 3 + 1
                statusLbl.Text = text .. string.rep(".", d)
                task.wait(0.35)
            end
        end)
    end

    local sparkles = {}
    for i = 1, math.max(6, math.floor(12 * P)) do
        local f = diamond(content, rr(3, 6), pick(), 4, 1)
        sparkles[i] = { f = f, x = rng:NextNumber(), y = rng:NextNumber(), ph = rr(0, 6.28), spd = rr(0.8, 1.8) }
    end

    task.spawn(function()
        task.wait(1.2)
        while alive do
            ring(content, 43, 41, C.Gold, 110, 1.0, 1.5, 4)
            task.wait(1.3)
        end
    end)

    local targetP, displayP, lastMile = 0, 0, 0
    local shakeT, shakeAmp = 0, 0
    local sparkAcc = 0
    local errWarned = false
    local activeIdx = 0

    local function shake(dur, amp) shakeT, shakeAmp = dur, amp end
    local function popPercent()
        pctScale.Scale = 1.08
        tween(pctScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    end
    local function screenFlash(col, a0, dur)
        local f = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = col, BackgroundTransparency = a0,
            BorderSizePixel = 0, ZIndex = 310,
        }, parent)
        tween(f, dur, { BackgroundTransparency = 1 })
        task.delay(dur + 0.05, function() f:Destroy() end)
    end

    table.insert(conns, RunService.Heartbeat:Connect(function(dt)
        local ok, err = pcall(function()
            local t = os.clock()

            for _, s in ipairs(streaks) do
                s.y = s.y - dt * s.spd * (1 + displayP * 3)
                if s.y < -0.35 then
                    s.y = 1.15
                    s.x = rng:NextNumber()
                end
                s.f.Position = UDim2.new(s.x, 0, s.y, 0)
            end
            for i, f in ipairs(auroras) do
                f.Position = UDim2.fromOffset(
                    vp.X * (0.2 + 0.3 * i) + math.sin(t * (0.2 + i * 0.06) + i) * vp.X * 0.12, vp.Y * 0.5)
                f.Rotation = 16 + i * 10 + math.sin(t * 0.3 + i * 2) * 8
            end
            innerStroke.Transparency = 0.4 + 0.3 * (0.5 + 0.5 * math.sin(t * 2.6))

            borderGrad.Rotation = (t * 100) % 360
            for i, f in ipairs(cAur) do
                f.Position = UDim2.fromOffset(
                    W * (0.25 + 0.5 * (i - 1)) + math.sin(t * (0.4 + i * 0.1)) * 60,
                    H / 2 + math.cos(t * 0.35 + i) * 20)
                f.Rotation = 20 + i * 14 + math.sin(t * 0.5 + i) * 10
            end
            local pb = (t % 4.2) / 4.2
            if pb < 0.5 then
                sweep.Position = UDim2.fromOffset(-120 + (pb / 0.5) * (W + 240), H / 2)
            else
                sweep.Position = UDim2.fromOffset(-300, H / 2)
            end

            if shakeT > 0 then
                shakeT = shakeT - dt
                local a = shakeAmp * math.clamp(shakeT / 0.3, 0, 1)
                holder.Position = UDim2.new(0.5, rr(-a, a), 0.5, rr(-a, a))
            else
                holder.Position = UDim2.fromScale(0.5, 0.5)
            end
            holder.Rotation = math.sin(t * 1.1) * 1.6

            local beat = math.sin(t * 3)
            logoStroke.Transparency = 0.3 + 0.25 * beat
            local pg = ((t + 0.5) % 2.8) / 2.8
            glint.Position = (pg < 0.4) and UDim2.new(0, -20 + (pg / 0.4) * 84, 0.5, 0) or UDim2.new(0, -40, 0.5, 0)
            verStroke.Transparency = 0.45 + 0.3 * math.sin(t * 3)
            divGrad.Offset = Vector2.new(math.sin(t * 0.8) * 0.4, 0)
            avGlow.BackgroundTransparency = 0.88 + 0.04 * math.sin(t * 2)
            avGrad.Offset = Vector2.new(math.sin(t * 1.3) * 0.5, 0)
            avScan.Position = UDim2.new(0, 0, 0.5 + 0.5 * math.sin(t * 2.2), -1)

            for i, lt in ipairs(letters) do
                local a = math.clamp((t - lt.t0) / 0.45, 0, 1)
                local e = 1 - (1 - a) ^ 3
                lt.l.TextTransparency = 1 - e
                local w = math.sin(t * 3 + i * 0.55)
                lt.l.Position = UDim2.fromOffset(lt.x, (1 - e) * -14 + w * 2 * e)
                local k = math.max(0, math.sin(t * 2.4 - i * 0.6))
                lt.l.TextColor3 = WHITE:Lerp(C.Gold, k * k * k)
            end

            for _, s in ipairs(shimmers) do
                local o = ((t * s.spd + s.ph) % 2) - 1
                s.g.Offset = s.v and Vector2.new(0, o) or Vector2.new(o, 0)
            end

            for _, sp in ipairs(sparkles) do
                local a = math.max(0, math.sin(t * sp.spd + sp.ph))
                sp.f.Position = UDim2.fromOffset(sp.x * W, sp.y * H)
                sp.f.BackgroundTransparency = 1 - a * a * 0.8
                sp.f.Rotation = 45 + t * 40
            end

            displayP = displayP + (targetP - displayP) * math.min(1, dt * 3)
            if targetP >= 1 and displayP > 0.995 then displayP = 1 end
            percentLbl.Text = math.floor(displayP * 100 + 0.5) .. "%"
            local mile = math.floor(displayP * 10 + 0.0001)
            if mile > lastMile then
                lastMile = mile
                popPercent()
            end

            fill.Size = UDim2.new(displayP, 0, 1, 0)
            fillGrad.Offset = Vector2.new(math.sin(t * 1.5) * 0.1, 0)
            tip.Position = UDim2.new(displayP, 0, 0.5, 0)
            barShine.Position = UDim2.new(((t % 1.8) / 1.8) * 1.5 - 0.25, 0, 0.5, 0)

            for i, ph in ipairs(phases) do
                local fr = math.clamp((displayP - ph.start) / (ph.target - ph.start), 0, 1)
                local sg = segs[i]
                sg.sf.Size = UDim2.new(fr, 0, 1, 0)
                if fr >= 0.999 then
                    if not sg.done then
                        sg.done = true
                        sg.tl.Text = "✓ " .. ph.name
                        sg.tl.TextColor3 = C.Gold
                        ring(content, sg.x + SW / 2, 264, C.Gold, 54, 0.6, 1.5, 12)
                        burst(content, sg.x + SW / 2, 264, 8, 28, 13)
                    end
                elseif i == activeIdx then
                    sg.tl.TextColor3 = WHITE
                else
                    sg.tl.TextColor3 = C.Dim
                end
            end
        end)
        if not ok and not errWarned then
            errWarned = true
            warn("[LoadingFX] " .. tostring(err))
        end
    end))

    task.spawn(function()
        tween(uiScale, 0.7, { Scale = scale }, Enum.EasingStyle.Back)
        task.wait(0.15)
        tween(content, 0.45, { GroupTransparency = 0 })
        task.wait(0.4)
        ring(content, W / 2, H / 2, C.Gold, 640, 0.9, 2.5, 30)
        ring(content, W / 2, H / 2, C.Red, 440, 0.7, 2, 30)
        screenFlash(WHITE, 0.94, 0.5)
        shake(0.25, 0.8)
        task.wait(0.7)

        for i, ph in ipairs(phases) do
            activeIdx = i
            setStatus(ph.text)
            shake(0.25, 0.8)
            screenFlash(C.Red, 0.94, 0.45)
            ring(content, W / 2, H / 2, C.Glow, 560, 0.8, 2.5, 30)
            burst(content, W / 2, H / 2, 18, 200, 31)
            barFlash.BackgroundTransparency = 0.3
            tween(barFlash, 0.6, { BackgroundTransparency = 1 })
            local t0 = os.clock()
            while true do
                local a = (os.clock() - t0) / ph.dur
                if a >= 1 then break end
                targetP = ph.start + (ph.target - ph.start) * a
                task.wait(0.05)
            end
            targetP = ph.target
        end

        local guard = 0
        while displayP < 1 and guard < 40 do
            task.wait(0.05)
            guard = guard + 1
        end

        activeIdx = 0
        setStatus("Ready", true)
        shake(0.3, 1.2)
        popPercent()
        screenFlash(C.Gold, 0.82, 0.7)
        ring(content, W / 2, H / 2, C.Gold, 620, 0.8, 3, 60)
        ring(content, W / 2, H / 2, WHITE, 440, 0.6, 2, 60)
        task.delay(0.12, function()
            if content.Parent then ring(content, W / 2, H / 2, C.Red, 760, 0.9, 3, 60) end
        end)
        ring(parent, nil, nil, C.Gold, vp.X * 1.3, 1.0, 3, 305)
        burst(parent, nil, nil, math.max(36, math.floor(70 * P)), 420 * scale, 303)
        burst(content, W / 2, H / 2, 36, 220, 61)
        local flash = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = C.Gold, BackgroundTransparency = 0.85,
            BorderSizePixel = 0, ZIndex = 62,
        }, content)
        tween(flash, 0.7, { BackgroundTransparency = 1 })
        task.wait(1.1)

        alive = false
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        if fx then fx:Destroy() end
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Rotation = 0
        tween(content, 0.3, { GroupTransparency = 1 })
        tween(uiScale, 0.45, { Scale = scale * 1.2 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        tween(dim, 0.5, { BackgroundTransparency = 1 })
        task.wait(0.5)

        if holder then holder:Destroy() end
        if dim then dim:Destroy() end

        buildMainWindow(parent)
        notify("Welcome, " .. LocalPlayer.DisplayName, "success")

        task.spawn(function()
            task.wait(0.5)
            local timeout = 0
            while not _G.VRILZ_Features and timeout < 10 do
                task.wait(0.5)
                timeout = timeout + 0.5
            end

            if _G.VRILZ_Features and _G.VRILZ_Features.Init then
                local ok, err = pcall(function()
                    _G.VRILZ_Features.Init(Shared)
                end)
                if not ok then
                    warn("[UI] Features.Init failed: " .. tostring(err))
                end
            else
                warn("[UI] _G.VRILZ_Features not loaded!")
            end
        end)
    end)
end

-- ============================================================
-- 🔑 KEY SYSTEM UI v3 — "ROYAL CRIMSON"
-- Layout split: panel brand (kiri) + panel aktivasi (kanan)
-- Ukuran 520 x 292 (lebar, pendek) — auto-scale HP/Tablet/PC
-- Tanpa garis panjang di atas, semua di DALAM card
-- Gambar (VH, executor, device, awaiting, discord) dari RAW GITHUB
-- Teks executor/device/awaiting = efek ngetik + titik berulang
-- Logic verify/save key TETAP punya VRILZHUB.
-- Entry point TETAP: ArqelUI.ShowKeyWindow(onSuccess)
-- ============================================================

local ArqelUI = {}

function ArqelUI.ShowKeyWindow(onSuccess)
    local hui = (gethui and gethui()) or game:GetService("CoreGui")
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)

    for _, n in ipairs({ "VH_KeySystem", "VH_KeylessSystem" }) do
        local old = hui:FindFirstChild(n)
        if old then old:Destroy() end
    end

    -- ════════════════════════════════════════════
    -- ⭐ GAMBAR DARI RAW GITHUB — ISI DI SINI
    -- Kosong ("") = otomatis pakai emoji/teks cadangan.
    -- ════════════════════════════════════════════
    local ICON_BASE = "https://raw.githubusercontent.com/Cobruhehe/expert-octo-doodle/main/Icons/"
    local IMG = {
        vh       = (type(VH_AVATAR) == "string" and VH_AVATAR) or "",  -- logo VH
        executor = "",   -- <<< raw github icon executor
        phone    = "",   -- <<< raw github icon HP
        tablet   = "",   -- <<< raw github icon tablet
        pc       = "",   -- <<< raw github icon PC
        console  = "",   -- <<< raw github icon console (opsional)
        awaiting = ICON_BASE .. "lucide--user-lock.png",
        key      = ICON_BASE .. "lucide--key.png",
        success  = ICON_BASE .. "prime--check-square.png",
        error    = ICON_BASE .. "mdi--alert-octagon-outline.png",
        discord  = ICON_BASE .. "qlementine-icons--discord-16.png",
    }

    -- LINK (SAMA PERSIS)
    local LINKS = {
        GetKey  = KEY_SYSTEM_URL,
        Discord = "https://discord.gg/psWhrYWbq",
    }

    local T = {
        Panel   = Color3.fromRGB(22, 8, 12),
        Red     = Color3.fromRGB(235, 40, 55),
        RedGlow = Color3.fromRGB(255, 95, 110),
        RedDeep = Color3.fromRGB(95, 10, 20),
        Gold    = Color3.fromRGB(255, 205, 120),
        Text    = Color3.fromRGB(255, 244, 245),
        Dim     = Color3.fromRGB(176, 146, 152),
        Success = Color3.fromRGB(70, 225, 135),
        Error   = Color3.fromRGB(255, 95, 110),
        Warn    = Color3.fromRGB(255, 190, 70),
        Discord = Color3.fromRGB(120, 135, 255),
    }
    local WHITE = Color3.new(1, 1, 1)

    -- ── helper ──
    local function new(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props or {}) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function corner(p, r)
        return new("UICorner", { CornerRadius = UDim.new(0, r) }, p)
    end
    local function stroke(p, col, th, tr)
        return new("UIStroke", {
            Color = col, Thickness = th, Transparency = tr,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, p)
    end
    local function grad(p, c0, c1, rot)
        return new("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 90 }, p)
    end
    local function label(parent, props)
        props.BackgroundTransparency = 1
        props.BorderSizePixel = 0
        return new("TextLabel", props, parent)
    end
    local function tween(obj, t, goal, style, dir)
        local tw = TweenService:Create(obj,
            TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
        tw:Play()
        return tw
    end

    -- ── deteksi executor & device ──
    local function detectExecutor()
        local ok, name = pcall(function() return identifyexecutor() end)
        if ok and name and tostring(name) ~= "" then return tostring(name) end
        return "Unknown"
    end
    local function detectDevice()
        local touch = UserInputService.TouchEnabled
        local kb    = UserInputService.KeyboardEnabled
        local pad   = UserInputService.GamepadEnabled
        local short = math.min(vp.X, vp.Y)
        if pad and not kb and not touch then return "Console", "console", "🎮" end
        if touch and not kb then
            if short >= 600 then return "Tablet", "tablet", "📲" end
            return "Phone", "phone", "📱"
        end
        if touch and kb then return "PC Touch", "pc", "💻" end
        return "PC", "pc", "💻"
    end
    local execName = detectExecutor()
    local devName, devKey, devEmoji = detectDevice()

    -- ════════════════════════════════════════════
    -- LOADER GAMBAR (download sekali → cache file)
    -- ════════════════════════════════════════════
    local assets, waiting = {}, {}
    local function onImage(key, cb)
        if assets[key] then cb(assets[key]) return end
        waiting[key] = waiting[key] or {}
        table.insert(waiting[key], cb)
    end
    local function requestImage(key, url)
        if type(url) ~= "string" or url == "" then return end
        if not (writefile and isfile and getcustomasset) then return end
        task.spawn(function()
            local h = 0
            for i = 1, #url do h = (h * 31 + url:byte(i)) % 1000003 end
            local ext = url:match("%.(%w+)$") or "png"
            local fname = "vh_ks_" .. key .. "_" .. h .. "." .. ext
            local okE, exists = pcall(isfile, fname)
            if not (okE and exists) then
                local okG, content = pcall(function() return game:HttpGet(url) end)
                if not okG or type(content) ~= "string" or #content < 100 then return end
                pcall(writefile, fname, content)
            end
            local okA, asset = pcall(getcustomasset, fname)
            if okA and asset then
                assets[key] = asset
                for _, cb in ipairs(waiting[key] or {}) do pcall(cb, asset) end
                waiting[key] = nil
            end
        end)
    end
    for k, u in pairs(IMG) do
        local isDev = (k == "phone" or k == "tablet" or k == "pc" or k == "console")
        if (not isDev) or k == devKey then requestImage(k, u) end
    end

    -- ── blur ──
    local oldBlur = Lighting:FindFirstChild("VH_KS_Blur")
    if oldBlur then oldBlur:Destroy() end
    local blur = new("BlurEffect", { Name = "VH_KS_Blur", Size = 0 }, Lighting)
    tween(blur, 0.5, { Size = 16 }, Enum.EasingStyle.Quart)
    local function disableBlur()
        if blur and blur.Parent then
            tween(blur, 0.3, { Size = 0 }, Enum.EasingStyle.Quart)
            task.delay(0.35, function()
                if blur and blur.Parent then blur:Destroy() end
            end)
        end
    end

    -- ── ukuran + skala otomatis ──
    local W, H = 520, 292
    local scale = math.clamp(math.min(vp.X / (W + 30), vp.Y / (H + 30)), 0.5, 1.05)

    local alive = true
    local conns = {}
    local stars = {}
    local U = {}   -- referensi elemen yang dipakai loop animasi

    local gui = new("ScreenGui", {
        Name = "VH_KeySystem",
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 1000,
    }, hui)

    local dim = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, gui)
    tween(dim, 0.5, { BackgroundTransparency = 0.5 })

    local holder = new("Frame", {
        Name = "Holder",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, gui)
    local uiScale = new("UIScale", { Scale = 0 }, holder)

    -- ── helper: slot gambar (gambar kalau ada, cadangan teks kalau belum) ──
    local function iconSlot(parent, x, y, size, key, fb, tint, fbSize, round)
        local f = new("Frame", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            ZIndex = 9,
        }, parent)
        local fbl = label(f, {
            Size = UDim2.fromScale(1, 1),
            Text = fb or "",
            TextColor3 = tint or T.Text,
            Font = Enum.Font.GothamBlack,
            TextSize = fbSize or math.floor(size * 0.55),
            ZIndex = 9,
        })
        local img = new("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = "",
            ImageColor3 = tint or WHITE,
            ScaleType = round and Enum.ScaleType.Crop or Enum.ScaleType.Fit,
            Visible = false,
            ZIndex = 10,
        }, f)
        if round then corner(img, size / 2) end
        local token = 0
        local slot = { frame = f }
        function slot.set(k, fbText, tintCol)
            token = token + 1
            local my = token
            if fbText then fbl.Text = fbText end
            if tintCol then
                fbl.TextColor3 = tintCol
                img.ImageColor3 = tintCol
            end
            img.Visible = false
            fbl.Visible = true
            onImage(k, function(asset)
                if my == token and img.Parent then
                    img.Image = asset
                    img.Visible = true
                    fbl.Visible = false
                end
            end)
        end
        slot.set(key, fb, tint)
        return slot
    end

    -- ── helper: efek ngetik  V → Vr → Vri ... lalu  . .. ...  lalu ulang ──
    local function typer(lbl, text)
        local stopped = false
        task.spawn(function()
            while alive and not stopped do
                for i = 1, #text do
                    if stopped or not alive then return end
                    lbl.Text = text:sub(1, i)
                    task.wait(0.09)
                end
                task.wait(0.5)
                for _ = 1, 2 do
                    for d = 1, 3 do
                        if stopped or not alive then return end
                        lbl.Text = text .. string.rep(".", d)
                        task.wait(0.26)
                    end
                end
                for i = #text, 0, -1 do
                    if stopped or not alive then return end
                    lbl.Text = text:sub(1, i)
                    task.wait(0.035)
                end
                task.wait(0.2)
            end
        end)
        return function() stopped = true end
    end

    -- ════════════ CARD ════════════
    local card = new("Frame", {
        Name = "Card",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 3,
    }, holder)
    corner(card, 18)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 9, 14)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(13, 5, 8)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 3, 5)),
        }),
        Rotation = 125,
    }, card)

    -- border berputar (merah + sentuhan emas)
    do
        local border = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 30,
        }, holder)
        corner(border, 18)
        local bs = new("UIStroke", {
            Thickness = 2,
            Transparency = 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = WHITE,
        }, border)
        U.borderGrad = new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 85)),
                ColorSequenceKeypoint.new(0.3, Color3.fromRGB(70, 8, 16)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 205, 120)),
                ColorSequenceKeypoint.new(0.7, Color3.fromRGB(70, 8, 16)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 85)),
            }),
        }, bs)
    end

    -- ember halus di seluruh card
    do
        local emberLayer = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 4,
        }, card)
        for _ = 1, 9 do
            task.spawn(function()
                task.wait(math.random() * 4)
                while alive do
                    local sz = math.random(2, 3)
                    local x = math.random(38, 100) / 100
                    local e = new("Frame", {
                        Size = UDim2.fromOffset(sz, sz),
                        Position = UDim2.new(x, 0, 1, 6),
                        BackgroundColor3 = (math.random() < 0.5) and T.RedGlow or T.Gold,
                        BackgroundTransparency = math.random(35, 65) / 100,
                        BorderSizePixel = 0,
                        ZIndex = 4,
                    }, emberLayer)
                    corner(e, 3)
                    local dur = math.random(40, 75) / 10
                    tween(e, dur, {
                        Position = UDim2.new(math.clamp(x + math.random(-10, 10) / 100, 0, 1), 0, 0, -6),
                        BackgroundTransparency = 1,
                    }, Enum.EasingStyle.Sine)
                    task.wait(dur)
                    e:Destroy()
                end
            end)
        end
    end

    -- ════════════ PANEL KIRI (BRAND) ════════════
    local LW = 188
    local leftPanel = new("Frame", {
        Position = UDim2.fromOffset(8, 8),
        Size = UDim2.fromOffset(LW, H - 16),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = true,
        ZIndex = 5,
    }, card)
    corner(leftPanel, 13)
    stroke(leftPanel, T.Red, 1, 0.78)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(78, 11, 22)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(30, 6, 12)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 3, 6)),
        }),
        Rotation = 150,
    }, leftPanel)

    do
        -- bintang kelap-kelip
        for _ = 1, 14 do
            local sz = math.random(1, 2)
            local s = new("Frame", {
                Position = UDim2.new(math.random(4, 96) / 100, 0, math.random(3, 97) / 100, 0),
                Size = UDim2.fromOffset(sz, sz),
                BackgroundColor3 = (math.random() < 0.5) and WHITE or T.Gold,
                BorderSizePixel = 0,
                ZIndex = 6,
            }, leftPanel)
            corner(s, 2)
            table.insert(stars, { f = s, ph = math.random() * 6.28 })
        end

        -- kilau (sheen) lewat di panel
        U.sheen = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, -100, 0.5, 0),
            Size = UDim2.fromOffset(34, 360),
            Rotation = 20,
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.93,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, leftPanel)

        -- glow + ring + logo
        U.logoGlow = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(LW / 2, 66),
            Size = UDim2.fromOffset(112, 112),
            BackgroundColor3 = T.Red,
            BackgroundTransparency = 0.85,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, leftPanel)
        corner(U.logoGlow, 56)

        local ring = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(LW / 2, 66),
            Size = UDim2.fromOffset(92, 92),
            BackgroundTransparency = 1,
            ZIndex = 8,
        }, leftPanel)
        corner(ring, 46)
        local ringStroke = new("UIStroke", {
            Thickness = 2.5, Transparency = 0, Color = WHITE,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, ring)
        U.ringGrad = new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 85)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 205, 120)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 85)),
            }),
        }, ringStroke)

        iconSlot(leftPanel, LW / 2 - 38, 66 - 38, 76, "vh", "VH", nil, 34, true)

        label(leftPanel, {
            Position = UDim2.fromOffset(0, 118),
            Size = UDim2.new(1, 0, 0, 24),
            Text = "VRILZHUB",
            TextColor3 = T.Text,
            Font = Enum.Font.GothamBlack,
            TextSize = 20,
            ZIndex = 8,
        })
        label(leftPanel, {
            Position = UDim2.fromOffset(0, 142),
            Size = UDim2.new(1, 0, 0, 12),
            Text = "PREMIUM  SCRIPT  HUB",
            TextColor3 = T.Gold,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            ZIndex = 8,
        })

        -- baris info (executor / device) + teks ngetik
        local function infoRow(y, title, key, fb, value)
            local f = new("Frame", {
                Position = UDim2.fromOffset(10, y),
                Size = UDim2.fromOffset(LW - 20, 44),
                BackgroundColor3 = Color3.fromRGB(10, 3, 6),
                BackgroundTransparency = 0.3,
                BorderSizePixel = 0,
                ZIndex = 8,
            }, leftPanel)
            corner(f, 10)
            stroke(f, T.Red, 1, 0.7)

            local ib = new("Frame", {
                Position = UDim2.fromOffset(8, 8),
                Size = UDim2.fromOffset(28, 28),
                BackgroundColor3 = T.RedDeep,
                BorderSizePixel = 0,
                ZIndex = 9,
            }, f)
            corner(ib, 8)
            stroke(ib, T.Red, 1, 0.55)
            iconSlot(ib, 3, 3, 22, key, fb, nil, 12)

            label(f, {
                Position = UDim2.fromOffset(44, 6),
                Size = UDim2.new(1, -50, 0, 10),
                Text = title,
                TextColor3 = T.RedGlow,
                Font = Enum.Font.GothamBold,
                TextSize = 8,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 9,
            })
            local v = label(f, {
                Position = UDim2.fromOffset(44, 18),
                Size = UDim2.new(1, -50, 0, 18),
                Text = "",
                TextColor3 = T.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 9,
            })
            typer(v, value)
        end

        infoRow(164, "EXECUTOR", "executor", "</>", execName)
        infoRow(214, string.format("DEVICE  %dx%d", vp.X, vp.Y), devKey, devEmoji, devName)
    end

    -- ════════════ PANEL KANAN (AKTIVASI) ════════════
    local RX = LW + 22
    local RW = W - RX - 18

    label(card, {
        Position = UDim2.fromOffset(RX, 20),
        Size = UDim2.fromOffset(RW - 30, 24),
        Text = "Activate License",
        TextColor3 = T.Text,
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })
    label(card, {
        Position = UDim2.fromOffset(RX, 44),
        Size = UDim2.fromOffset(RW - 30, 14),
        Name = "ModeHint",
        Text = "Enter your key to unlock VRILZHUB",
        TextColor3 = T.Dim,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    })

    -- drag strip (kanan atas)
    local dragStrip = new("Frame", {
        Position = UDim2.fromOffset(LW + 12, 0),
        Size = UDim2.fromOffset(W - LW - 12, 62),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 5,
    }, card)

    local closeBtn = new("TextButton", {
        Position = UDim2.fromOffset(W - 18 - 24, 14),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = T.Panel,
        Text = "×",
        TextColor3 = T.Dim,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, card)
    corner(closeBtn, 8)
    local closeStroke = stroke(closeBtn, T.Red, 1, 0.75)
    closeBtn.MouseEnter:Connect(function()
        tween(closeBtn, 0.15, { BackgroundColor3 = T.Red, TextColor3 = WHITE })
        tween(closeStroke, 0.15, { Transparency = 0.2 })
    end)
    closeBtn.MouseLeave:Connect(function()
        tween(closeBtn, 0.15, { BackgroundColor3 = T.Panel, TextColor3 = T.Dim })
        tween(closeStroke, 0.15, { Transparency = 0.75 })
    end)

    -- ════════════ STATUS (gambar + teks ngetik) ════════════
    local statusSlot, setStatus, flash
    local busy = false
    do
        local box = new("Frame", {
            Position = UDim2.fromOffset(RX, 70),
            Size = UDim2.fromOffset(RW, 44),
            BackgroundColor3 = T.Panel,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, card)
        corner(box, 11)
        local st = stroke(box, T.Red, 1, 0.65)

        local badge = new("Frame", {
            Position = UDim2.fromOffset(9, 6),
            Size = UDim2.fromOffset(32, 32),
            BackgroundColor3 = T.Red,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, box)
        corner(badge, 16)
        statusSlot = iconSlot(badge, 7, 7, 18, "awaiting", "🔒", T.RedGlow, 13)

        U.spinRing = new("Frame", {
            Position = UDim2.fromOffset(9, 6),
            Size = UDim2.fromOffset(32, 32),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 11,
        }, box)
        corner(U.spinRing, 16)
        local ss = new("UIStroke", {
            Color = T.Red, Thickness = 2.5, Transparency = 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, U.spinRing)
        U.spinGrad = new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.4, 0.15),
                NumberSequenceKeypoint.new(0.5, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, ss)

        local title = label(box, {
            Position = UDim2.fromOffset(52, 6),
            Size = UDim2.new(1, -60, 0, 16),
            Text = "",
            TextColor3 = T.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        })
        local sub = label(box, {
            Position = UDim2.fromOffset(52, 24),
            Size = UDim2.new(1, -60, 0, 13),
            Text = "",
            TextColor3 = T.Dim,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 7,
        })

        local stopTyper = nil
        U.spinning = false

        setStatus = function(state, text, subText)
            U.spinning = (state == "verifying")
            U.spinRing.Visible = U.spinning
            if stopTyper then stopTyper() stopTyper = nil end

            local col, key, fb, titleCol = T.RedGlow, "awaiting", "🔒", T.Text
            if state == "verifying" then
                col, key, fb = T.Red, "key", "🔑"
            elseif state == "success" then
                col, key, fb, titleCol = T.Success, "success", "✓", T.Success
            elseif state == "error" then
                col, key, fb, titleCol = T.Error, "error", "✕", T.Error
            elseif state == "warning" then
                col, key, fb, titleCol = T.Warn, "error", "!", T.Warn
            end

            statusSlot.set(key, fb, col)
            tween(badge, 0.25, { BackgroundColor3 = col })
            tween(st, 0.25, {
                Color = (state == "idle") and T.Red or col,
                Transparency = (state == "idle") and 0.65 or 0.3,
            })
            tween(title, 0.25, { TextColor3 = titleCol })

            if state == "idle" then
                title.Text = ""
                sub.Text = U.accountMode and "Enter your website username and password" or "Paste your key below, then press Redeem"
                stopTyper = typer(title, U.accountMode and "Awaiting login" or "Awaiting key")
            else
                title.Text = text or ""
                sub.Text = subText or ""
            end
        end

        local flashToken = 0
        flash = function(state, text, subText)
            setStatus(state, text, subText)
            flashToken = flashToken + 1
            local my = flashToken
            task.delay(2.5, function()
                if my == flashToken and alive and not busy then
                    setStatus("idle")
                end
            end)
        end
        U.bumpFlash = function() flashToken = flashToken + 1 end
    end

    -- ════════════ INPUT KEY ════════════
    local textBox
    do
        local inputFrame = new("Frame", {
            Position = UDim2.fromOffset(RX, 124),
            Size = UDim2.fromOffset(RW, 42),
            BackgroundColor3 = Color3.fromRGB(12, 4, 7),
            BorderSizePixel = 0,
            ZIndex = 6,
        }, card)
        corner(inputFrame, 11)
        local inputStroke = stroke(inputFrame, T.Red, 1.5, 0.6)

        local keyTag = new("Frame", {
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, inputFrame)
        corner(keyTag, 8)
        grad(keyTag, Color3.fromRGB(255, 70, 85), Color3.fromRGB(140, 10, 24), 90)
        iconSlot(keyTag, 4, 4, 18, "key", "🔑", WHITE, 12)

        textBox = new("TextBox", {
            Position = UDim2.fromOffset(44, 0),
            Size = UDim2.new(1, -54, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "VRILZ-XXXX-XXXX-XXXX",
            PlaceholderColor3 = Color3.fromRGB(120, 92, 98),
            TextColor3 = T.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            ZIndex = 8,
        }, inputFrame)

        textBox:GetPropertyChangedSignal("Text"):Connect(function()
            local t = textBox.Text
            local clean = t:gsub("%s+", ""):upper()
            if clean ~= t then textBox.Text = clean end
        end)
        textBox.Focused:Connect(function() tween(inputStroke, 0.18, { Transparency = 0.05 }) end)
        textBox.FocusLost:Connect(function() tween(inputStroke, 0.18, { Transparency = 0.6 }) end)
        U.keyFrame = inputFrame
    end

    -- ════════════ INPUT AKUN (username + password) ════════════
    do
        local row = new("Frame", {
            Position = UDim2.fromOffset(RX, 124),
            Size = UDim2.fromOffset(RW, 42),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 6,
        }, card)
        U.accountRow = row

        local function field(x, placeholder)
            local f = new("Frame", {
                Position = UDim2.fromOffset(x, 0),
                Size = UDim2.fromOffset((RW - 8) / 2, 42),
                BackgroundColor3 = Color3.fromRGB(12, 4, 7),
                BorderSizePixel = 0,
                ZIndex = 6,
            }, row)
            corner(f, 11)
            local s = stroke(f, T.Red, 1.5, 0.6)
            local box = new("TextBox", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -18, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                PlaceholderText = placeholder,
                PlaceholderColor3 = Color3.fromRGB(120, 92, 98),
                TextColor3 = T.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                ClipsDescendants = true,
                ZIndex = 8,
            }, f)
            box.Focused:Connect(function() tween(s, 0.18, { Transparency = 0.05 }) end)
            box.FocusLost:Connect(function() tween(s, 0.18, { Transparency = 0.6 }) end)
            return box, f
        end

        U.userBox = field(0, "Username")
        local passFrame
        U.passBox, passFrame = field((RW - 8) / 2 + 8, "Password")

-- password: disensor titik, bisa SHOW / HIDE
        local showPass = false
        U.passBox.Size = UDim2.new(1, -58, 1, 0)   -- sisakan tempat untuk tombol

        local mask = label(passFrame, {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -58, 1, 0),
            Text = "",
            TextColor3 = T.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 9,
        })

        local eyeBtn = new("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -5, 0.5, 0),
            Size = UDim2.fromOffset(40, 26),
            BackgroundColor3 = T.Panel,
            Text = "SHOW",
            TextColor3 = T.Gold,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 10,
        }, passFrame)
        corner(eyeBtn, 7)
        stroke(eyeBtn, T.Red, 1, 0.5)

        local function refreshPass()
            local text = U.passBox.Text
            local hide = (not showPass) and text ~= ""
            -- saat kosong teks tetap tampil, supaya tulisan "Password" terlihat
            U.passBox.TextTransparency = hide and 1 or 0
            mask.Text = hide and string.rep("•", #text) or ""
            eyeBtn.Text = showPass and "HIDE" or "SHOW"
        end

        eyeBtn.MouseButton1Click:Connect(function()
            showPass = not showPass
            refreshPass()
        end)
        U.passBox:GetPropertyChangedSignal("Text"):Connect(refreshPass)
        refreshPass()
    end

    -- tombol ganti mode: key <-> akun
    U.modeBtn = new("TextButton", {
        Position = UDim2.fromOffset(W - 18 - 24 - 8 - 92, 14),
        Size = UDim2.fromOffset(92, 24),
        BackgroundColor3 = T.Panel,
        Text = "USE ACCOUNT",
        TextColor3 = T.Gold,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, card)
    corner(U.modeBtn, 8)
    stroke(U.modeBtn, T.Red, 1, 0.5)

    -- ════════════ TOMBOL ════════════
    local function makeBtn(x, y, w, h, text, primary)
        local b = new("TextButton", {
            Position = UDim2.fromOffset(x, y),
            Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = WHITE,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 6,
        }, card)
        corner(b, 11)
        local st = stroke(b, primary and T.RedGlow or T.Red, 1.5, primary and 0.25 or 0.3)
        if primary then
            grad(b, Color3.fromRGB(255, 75, 90), Color3.fromRGB(135, 8, 22), 90)
        else
            grad(b, Color3.fromRGB(52, 15, 22), Color3.fromRGB(22, 7, 11), 90)
        end
        local hl = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, b)
        local lbl = label(b, {
            Size = UDim2.fromScale(1, 1),
            Text = text,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamBlack,
            TextSize = 12,
            ZIndex = 9,
        })
        b.MouseEnter:Connect(function()
            tween(hl, 0.15, { BackgroundTransparency = 0.9 })
            tween(st, 0.15, { Transparency = 0.05 })
        end)
        b.MouseLeave:Connect(function()
            tween(hl, 0.15, { BackgroundTransparency = 1 })
            tween(st, 0.15, { Transparency = primary and 0.25 or 0.3 })
        end)
        b.MouseButton1Down:Connect(function() tween(hl, 0.08, { BackgroundTransparency = 0.8 }) end)
        b.MouseButton1Up:Connect(function() tween(hl, 0.12, { BackgroundTransparency = 0.9 }) end)
        return b, lbl
    end

    local GET_W = 96
    local getBtn, getLbl = makeBtn(RX, 176, GET_W, 42, "GET KEY", false)
    local redeemBtn, redeemLbl = makeBtn(RX + GET_W + 8, 176, RW - GET_W - 8, 42, "REDEEM KEY", true)

    U.redeemW = RW - GET_W - 8
    U.shine = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, -60, 0.5, 0),
        Size = UDim2.fromOffset(28, 90),
        Rotation = 20,
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0.82,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, redeemBtn)

    -- Discord (pakai gambar)
    local dcBtn, dcLbl
    do
        dcBtn = new("TextButton", {
            Position = UDim2.fromOffset(RX, 226),
            Size = UDim2.fromOffset(RW, 36),
            BackgroundColor3 = T.Panel,
            BackgroundTransparency = 0.1,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, card)
        corner(dcBtn, 11)
        local dcStroke = stroke(dcBtn, T.Discord, 1, 0.65)

        local ib = new("Frame", {
            Position = UDim2.fromOffset(8, 6),
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = T.Discord,
            BackgroundTransparency = 0.8,
            BorderSizePixel = 0,
            ZIndex = 7,
        }, dcBtn)
        corner(ib, 7)
        iconSlot(ib, 3, 3, 18, "discord", "D", T.Discord, 12)

        dcLbl = label(dcBtn, {
            Position = UDim2.fromOffset(40, 0),
            Size = UDim2.new(0.5, -40, 1, 0),
            Text = "Join our Discord",
            TextColor3 = T.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8,
        })
        label(dcBtn, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 0),
            Size = UDim2.new(0.5, -16, 1, 0),
            Text = "discord.gg/psWhrYWbq",
            TextColor3 = T.Discord,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 8,
        })
        dcBtn.MouseEnter:Connect(function() tween(dcStroke, 0.15, { Transparency = 0.15 }) end)
        dcBtn.MouseLeave:Connect(function() tween(dcStroke, 0.15, { Transparency = 0.65 }) end)
    end

    label(card, {
        Position = UDim2.fromOffset(RX, 270),
        Size = UDim2.fromOffset(RW, 12),
        Text = "VRILZHUB  •  Mount Soreya  •  v1.4",
        TextColor3 = Color3.fromRGB(120, 92, 98),
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        ZIndex = 6,
    })

    -- ── shake ──
    local function shake()
        task.spawn(function()
            local base = holder.Position
            for i = 1, 6 do
                holder.Position = UDim2.new(base.X.Scale, base.X.Offset + ((i % 2 == 0) and 8 or -8), base.Y.Scale, base.Y.Offset)
                task.wait(0.04)
            end
            holder.Position = base
        end)
    end

    -- ── loop animasi (1 koneksi): border, ring, glow, bintang, kilau, spinner ──
    table.insert(conns, RunService.Heartbeat:Connect(function()
        local t = os.clock()
        U.borderGrad.Rotation = (t * 80) % 360
        U.ringGrad.Rotation = (t * 110) % 360
        U.logoGlow.BackgroundTransparency = 0.84 + 0.07 * math.sin(t * 2)
        if U.spinning then U.spinGrad.Rotation = (t * 420) % 360 end

        for _, s in ipairs(stars) do
            s.f.BackgroundTransparency = 0.25 + 0.65 * (0.5 + 0.5 * math.sin(t * 2.2 + s.ph))
        end

        local p = (t % 3) / 3
        if p < 0.4 then
            U.shine.Position = UDim2.new(0, -40 + (p / 0.4) * (U.redeemW + 80), 0.5, 0)
        else
            U.shine.Position = UDim2.new(0, -80, 0.5, 0)
        end

        local p2 = (t % 6) / 6
        if p2 < 0.35 then
            U.sheen.Position = UDim2.new(0, -60 + (p2 / 0.35) * (LW + 120), 0.5, 0)
        else
            U.sheen.Position = UDim2.new(0, -120, 0.5, 0)
        end
    end))

    -- ── drag (lewat panel kiri / strip atas kanan) ──
    do
        local dragging, dragStart, startPos = false, nil, nil
        local function bind(f)
            f.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1
                    or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    dragStart = i.Position
                    startPos = holder.Position
                end
            end)
        end
        bind(leftPanel)
        bind(dragStrip)
        table.insert(conns, UserInputService.InputChanged:Connect(function(i)
            if not dragging then return end
            if i.UserInputType == Enum.UserInputType.MouseMovement
                or i.UserInputType == Enum.UserInputType.Touch then
                local d = i.Position - dragStart
                holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        table.insert(conns, UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
                or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    -- ── close ──
    local closing = false
    local function closeUI(callback)
        if closing then return end
        closing = true
        alive = false
        U.spinning = false
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        disableBlur()
        tween(uiScale, 0.35, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        tween(dim, 0.35, { BackgroundTransparency = 1 })
        task.wait(0.4)
        gui:Destroy()
        if callback then callback() end
    end
    closeBtn.MouseButton1Click:Connect(function() closeUI() end)

    -- ════════════ GANTI MODE + LOGIN AKUN ════════════
    local function actionText()
        return U.accountMode and "LOGIN" or "REDEEM KEY"
    end

    local function setMode(accountMode)
        U.accountMode = accountMode
        U.keyFrame.Visible = not accountMode
        U.accountRow.Visible = accountMode
        U.modeBtn.Text = accountMode and "USE KEY" or "USE ACCOUNT"
        redeemLbl.Text = actionText()
        getLbl.Text = accountMode and "WEBSITE" or "GET KEY"
        local hint = card:FindFirstChild("ModeHint")
        if hint then
            hint.Text = accountMode and "Login with your account (balance required)" or "Enter your key to unlock VRILZHUB"
        end
        U.bumpFlash()
        setStatus("idle")
    end

    U.modeBtn.MouseButton1Click:Connect(function()
        if busy or closing then return end
        setMode(not U.accountMode)
    end)

    local function handleLogin()
        local user = U.userBox.Text:gsub("%s+", "")
        local pass = U.passBox.Text
        if user == "" or pass == "" then
            flash("warning", "Incomplete", "Enter username and password")
            shake()
            return
        end

        busy = true
        U.bumpFlash()
        redeemLbl.Text = "VERIFYING..."
        setStatus("verifying", "Logging in...", "Contacting server")
        local valid, message, data = _G.VRILZ_Account.request("/api/script/login", { login = user, password = pass })
        busy = false
        redeemLbl.Text = actionText()

        if valid then
            _G.VRILZ_Account.apply(data)
            _G.VRILZ_Account.save(data.token)
            clearSavedKey()
            U.passBox.Text = ""
            setStatus("success", "Access Granted", "Welcome, " .. Shared.AccountName)
            task.wait(1.1)
            closeUI(function()
                if onSuccess then onSuccess() end
            end)
        elseif data and data.expired then
            flash("error", "Balance expired", "Add balance on the website first")
            shake()
        else
            flash("error", message, "Please try again")
            shake()
        end
    end

    U.passBox.FocusLost:Connect(function(enter)
        if enter and U.accountMode and not busy and not closing then handleLogin() end
    end)

    -- ════════════ REDEEM (LOGIC VRILZHUB) ════════════
    local function handleRedeem()
        if busy or closing then return end
        if U.accountMode then return handleLogin() end

        local key = textBox.Text:gsub("%s+", "")
        if key == "" then
            flash("warning", "No key entered", "Please paste your license key first")
            shake()
            return
        end

        busy = true
        U.bumpFlash()
        redeemLbl.Text = "VERIFYING..."
        setStatus("verifying", "Verifying key...", "Contacting key server")
        task.wait(0.3)

        local valid, message, data = verifyKeyWithServer(key)

        busy = false
        redeemLbl.Text = "REDEEM KEY"

        if valid then
            Shared.LoginMode = nil
            Shared.AccountName = nil
            _G.VRILZ_Account.clear()
            applyKeyInfo(data, key)
            saveKey(key)
            setStatus("success", "Access Granted", "Welcome, " .. LocalPlayer.DisplayName)
            task.wait(1.1)
            closeUI(function()
                if onSuccess then onSuccess() end
            end)
        else
            flash("error", tostring(message or "Invalid key"), "Check your key and try again")
            shake()
        end
    end

    redeemBtn.MouseButton1Click:Connect(handleRedeem)
    textBox.FocusLost:Connect(function(enter)
        if enter then handleRedeem() end
    end)

    -- ════════════ GET KEY + DISCORD (LINK SAMA) ════════════
    local getToken = 0
    getBtn.MouseButton1Click:Connect(function()
        if U.accountMode then
            pcall(function() setclipboard(KEY_SYSTEM_URL) end)
            flash("success", "Website link copied", "Open it to add balance or register")
            return
        end
        if LINKS.GetKey and LINKS.GetKey ~= "" then
            pcall(function() setclipboard(LINKS.GetKey) end)
            flash("success", "Key link copied", "Open it in your browser to get a key")
            getToken = getToken + 1
            local my = getToken
            getLbl.Text = "COPIED!"
            task.delay(2, function()
                if my == getToken and getLbl and getLbl.Parent then getLbl.Text = U.accountMode and "WEBSITE" or "GET KEY" end
            end)
        else
            flash("warning", "No key link set", "Ask the owner for the key link")
        end
    end)

    local dcToken = 0
    dcBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(LINKS.Discord) end)
        flash("success", "Discord invite copied", "Paste it in your browser or Discord app")
        dcToken = dcToken + 1
        local my = dcToken
        dcLbl.Text = "Link copied!"
        task.delay(2, function()
            if my == dcToken and dcLbl and dcLbl.Parent then dcLbl.Text = "Join our Discord" end
        end)
    end)

    -- ── animasi masuk ──
    tween(uiScale, 0.55, { Scale = scale }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    setStatus("idle")

    local notice = getKeyStorage().VRILZ_ACCOUNT_NOTICE
    if notice then
        setMode(true)
        flash("error", "Account login", tostring(notice))
    end
end

_G.VRILZ_ArqelUI = ArqelUI

-- ============================================================
-- ⭐ KEY/PREMIUM HELPERS
-- ============================================================
local function isRealPremiumKey(keyType)
    if not keyType then return false end
    local kt = tostring(keyType):upper()
    return kt == "PREMIUM" or kt == "OWNER" or kt == "VIP"
end

local function restoreSavedKeySync()
    Shared.LoginMode = nil
    Shared.AccountName = nil
    getKeyStorage().VRILZ_ACCOUNT_NOTICE = nil

    local token = _G.VRILZ_Account.load()
    if token then
        local valid, message, data, status = _G.VRILZ_Account.request("/api/script/verify", { token = token })
        if valid then
            _G.VRILZ_Account.apply(data)
            return
        end
        -- Token ditolak -> hapus. Balance habis / gangguan jaringan -> token disimpan.
        if status == 401 then _G.VRILZ_Account.clear() end
        getKeyStorage().VRILZ_ACCOUNT_NOTICE = message
        Shared.KeyType = "FREE"
        Shared.KeyExpiresAt = 0
        Shared._RealKeyType = "FREE"
        Shared._RealKeyExpiresAt = 0
        return
    end

    local savedKey = loadSavedKey()

    if not savedKey then
        Shared.KeyType = Shared.KeyType or "FREE"
        Shared.KeyExpiresAt = Shared.KeyExpiresAt or 0
        Shared.KeyValue = nil
        Shared._RealKeyType = Shared.KeyType
        Shared._RealKeyExpiresAt = Shared.KeyExpiresAt
        return
    end

    Shared.KeyValue = savedKey
    local valid, message, data, isNetworkError = verifySavedKeyWithServer(savedKey)

    if valid and data then
        applyKeyInfo(data, savedKey)
        Shared._RealKeyType = Shared.KeyType
        Shared._RealKeyExpiresAt = Shared.KeyExpiresAt or 0
        return
    end

    if data and type(data) == "table" then
        local expiresAt = tonumber(data.expires_at or data.expiry or 0) or 0
        if expiresAt > 0 then
            local nowMs = os.time() * 1000
            if expiresAt <= nowMs then
                clearSavedKey()
                Shared.KeyType = "FREE"
                Shared.KeyExpiresAt = 0
                Shared._RealKeyType = "FREE"
                Shared._RealKeyExpiresAt = 0
                return
            end
        end
    end

    if isNetworkError then
        Shared.KeyType = Shared.KeyType or "PREMIUM"
        Shared.KeyExpiresAt = Shared.KeyExpiresAt or 0
        Shared._RealKeyType = Shared.KeyType
        Shared._RealKeyExpiresAt = Shared.KeyExpiresAt or 0
        return
    end

    clearSavedKey()
    Shared.KeyType = "FREE"
    Shared.KeyExpiresAt = 0
    Shared._RealKeyType = "FREE"
    Shared._RealKeyExpiresAt = 0
end

-- ============================================================
-- UI.INIT
-- ============================================================
function UI.Init(sharedState)
    Shared = sharedState
    Shared.Notify = notify
    _G.VRILZ_UI_Shared = Shared

    Shared.AntiAFK_Enabled = true
    Shared.FPSBoost_Enabled = false
    Shared.LightsEffect_Enabled = true
    Shared.HD4K_Enabled = false
    Shared.ShowTitle = true 
    Shared.AutoFish_Enabled = false
    Shared.AutoSummit_Enabled = false
    Shared.AutoFish_Turbo = false

    -- ⭐ SHOP defaults (OFF + rarity NONE)
    Shared.Shop_AutoSell_Enabled       = false
    Shared.Shop_AutoUpgradeRod_Enabled = false
    Shared.Shop_AutoBuySkin_Enabled    = false
    Shared.Shop_SellRarity = {
        Common = false, Uncommon = false, Rare = false, Epic = false,
        Legendary = false, Mythic = false, SECRET = false, FORGOTTEN = false,
    }

-- Webhook state
Shared.WebhookURL = _G.VRILZ_WebhookURL or ""
Shared.WebhookEnabled = false
Shared.WebhookPingEveryone = false
Shared.WebhookNotifyFish = true
Shared.WebhookShowUser = true
Shared.WebhookSelectedRarities = {}
-- ⭐ Load webhook URL tersimpan
Shared.WebhookURL = loadWebhookURL() or ""

    -- Live Chat state
    Shared.LiveChat_Messages = {}
    Shared.LiveChat_MaxMessages = CFG.CHAT_MAX_MSG
    Shared.LiveChat_PollInterval = 1.5

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "VRILZHUB_RideAPet"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        ScreenGui.Parent = game:GetService("CoreGui")

    -- ⭐ PRELOAD TAB ICONS (biar gak blank pas pertama launch)
task.spawn(function()
    local preloads = {
            "rbxassetid://129516985087314",  -- Info
            "rbxassetid://127064137622496",  -- AutoSummit
            "rbxassetid://118895892824960",  -- AutoFish
            "rbxassetid://101498199599518",  -- Shop
            "rbxassetid://82564543475021",  -- Tp Player
            "rbxassetid://76481180163232",  -- Area TP
            "rbxassetid://83047761221446",   -- Live Chat
            "rbxassetid://78129393420657",   -- Webhook
            "rbxassetid://97834340359225",   -- Settings
        }
        pcall(function()
            game:GetService("ContentProvider"):PreloadAsync(preloads)
        end)
    end)

    setupNotifHolder(ScreenGui)
    setupDropdownLayer(ScreenGui)

    -- ⭐ Start presence tracking
    task.spawn(function()
        task.wait(2)
        pcall(function() _G.VRILZ_Presence.Start() end)
    end)

    -- Auto-start chat polling (biar selalu nyambung)
    task.spawn(function()
        task.wait(2)
        pcall(function()
            if _G.VRILZ_ChatClient and _G.VRILZ_ChatClient.start then
                _G.VRILZ_ChatClient.start()
            end
        end)
    end)

    local function startLoading()
        buildLoadingScreen(ScreenGui)
    end

        local function showKeyWindow()
        ArqelUI.ShowKeyWindow(function()
            startLoading()
        end)
    end

        -- Load custom title dari save file
    task.spawn(function()
        task.wait(1)
        local savedTitle = loadCustomTitle()
        if savedTitle then
        end
        task.wait(1)
        if _G.VRILZ_RefreshTitle then
            _G.VRILZ_RefreshTitle()
        end
    end)

    -- ============================================================
    -- ⭐ STARTUP (RINGKAS — panggil helper di luar)
    -- ============================================================
    restoreSavedKeySync()

-- ⚡ SKIP KEY SYSTEM (tetap seperti sekarang)
if false then
    Shared.KeyType = "FREE"
    Shared.KeyExpiresAt = 0
    startLoading()
else
    local hasRealPremium = isRealPremiumKey(Shared._RealKeyType)
    local savedKeyNow = loadSavedKey()
    local hasValidSavedKey = savedKeyNow ~= nil
        and (Shared.KeyType == "FREE"
            or Shared.KeyType == "PREMIUM"
            or Shared.KeyType == "VIP"
            or Shared.KeyType == "OWNER")

    if hasRealPremium or hasValidSavedKey or Shared.LoginMode == "ACCOUNT" then
        Shared.KeyType = Shared._RealKeyType
        Shared.KeyExpiresAt = Shared._RealKeyExpiresAt or 0
        startLoading()
    else
        Shared.KeyType = "FREE"
        Shared.KeyExpiresAt = 0
        showKeyWindow()
      end
   end
end

-- ============================================================
-- 📢 ANNOUNCEMENT VrilzHub (Ruby Simetris)
-- Ganti blok announcement lama dengan ini, tepat DI ATAS "return UI"
-- ============================================================
task.spawn(function()
    local URL = "https://key-system.vrilzwops.workers.dev/api/announcement"
    local SEEN_FILE = "vrilz_announce_seen.txt"
    local Http = game:GetService("HttpService")
    local TS = game:GetService("TweenService")
    local TextService = game:GetService("TextService")

    -- UKURAN (ubah di sini kalau mau disetel)
    local PANJANG = 410 -- ke samping
    local TINGGI = 104  -- ke bawah

    local env = (getgenv and getgenv()) or _G
    env.VRILZ_AnnToken = (env.VRILZ_AnnToken or 0) + 1 -- matikan loop lama kalau di-execute ulang
    local myToken = env.VRILZ_AnnToken

    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local old = parent:FindFirstChild("VH_Announcement")
    if old then old:Destroy() end

    local seen = 0
    pcall(function()
        if isfile(SEEN_FILE) then seen = tonumber(readfile(SEEN_FILE)) or 0 end
    end)

    local gui, holder, shownId

    local rgb = Color3.fromRGB
    local WHITE = rgb(255, 255, 255)
    local CHAMPAGNE = rgb(255, 228, 190)
    local IVORY = rgb(242, 232, 230)
    local THEMES = {
        info    = { label = "INFO",       main = rgb(255, 42, 61),  light = rgb(255, 143, 153), dark = rgb(92, 8, 24) },
        update  = { label = "UPDATE",     main = rgb(255, 190, 80), light = rgb(255, 226, 164), dark = rgb(96, 62, 10) },
        warning = { label = "WARNING", main = rgb(255, 126, 36), light = rgb(255, 190, 130), dark = rgb(104, 40, 4) },
    }

    local function new(class, props, par)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = par
        return o
    end

    local function corner(o, r)
        new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
    end

    local function gradient(o, colors, rotation)
        local keys = {}
        for i, c in ipairs(colors) do
            keys[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c)
        end
        return new("UIGradient", { Color = ColorSequence.new(keys), Rotation = rotation or 0 }, o)
    end

    local function fade(o, values, rotation)
        local keys = {}
        for i, v in ipairs(values) do
            keys[i] = NumberSequenceKeypoint.new((i - 1) / (#values - 1), v)
        end
        return new("UIGradient", { Transparency = NumberSequence.new(keys), Rotation = rotation or 0 }, o)
    end

    local function tween(o, info, goal)
        local t = TS:Create(o, info, goal)
        t:Play()
        return t
    end

    local function close(markSeen)
        if markSeen and shownId then
            seen = shownId
            pcall(function() writefile(SEEN_FILE, tostring(shownId)) end)
        end
        local g, h = gui, holder
        gui, holder, shownId = nil, nil, nil
        if not g then return end
        tween(h, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 0, 0, -h.Size.Y.Offset - 60),
        })
        task.delay(0.45, function() g:Destroy() end)
    end

    local function clock(s)
        if s >= 3600 then
            return string.format("%d:%02d:%02d", s // 3600, s % 3600 // 60, s % 60)
        end
        return string.format("%02d:%02d", s // 60, s % 60)
    end

    -- logo crest VrilzHub (sama persis dengan website), ditanam sebagai PNG
    local LOGO_B64 = table.concat({
        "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",
    })

    local function decode64(data)
        local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local map, out, buf, bits = {}, {}, 0, 0
        for i = 1, #abc do map[abc:sub(i, i)] = i - 1 end
        for ch in data:gmatch("[%w%+/]") do
            buf, bits = buf * 64 + map[ch], bits + 6
            if bits >= 8 then
                bits -= 8
                local byte = math.floor(buf / 2 ^ bits)
                out[#out + 1] = string.char(byte)
                buf -= byte * 2 ^ bits
            end
        end
        return table.concat(out)
    end

    local logoId
    pcall(function()
        local asset = getcustomasset or getsynasset
        writefile("vrilz_logo_v1.png", decode64(LOGO_B64))
        logoId = asset("vrilz_logo_v1.png")
    end)

    local function show(a)
        close(false)
        shownId = tonumber(a.id)
        local th = THEMES[a.type] or THEMES.info
        local title = tostring(a.title)
        local message = tostring(a.message):gsub("%s+", " ")
        local duration = math.max(1, math.floor(tonumber(a.duration) or 30))

        local cam = workspace.CurrentCamera
        local view = (cam and cam.ViewportSize) or Vector2.new(800, 600)
        local W, H = math.min(PANJANG, view.X - 24), TINGGI
        local areaW = W - 40

        gui = new("ScreenGui", { Name = "VH_Announcement", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, parent)
        holder = new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -H - 60), Size = UDim2.fromOffset(W, H), BackgroundTransparency = 1 }, gui)
        -- layar besar (PC) sedikit diperbesar
        new("UIScale", { Scale = (view.X >= 1100 and view.Y >= 650) and 1.15 or 1 }, holder)

        -- bayangan lembut, sama rata kiri-kanan
        for i = 1, 3 do
            local shadow = new("Frame", { Position = UDim2.fromOffset(-i * 2, -i * 2 + 3), Size = UDim2.new(1, i * 4, 1, i * 4), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.68 + i * 0.08, BorderSizePixel = 0 }, holder)
            corner(shadow, 8 + i * 2)
        end

        local card = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2 }, holder)
        corner(card, 8)
        gradient(card, { rgb(34, 10, 18), rgb(16, 7, 12), rgb(9, 5, 8) }, 90)

        -- bingkai simetris: gelap di tepi, terang di tengah
        local border = new("UIStroke", { Color = WHITE, Thickness = 1.5 }, card)
        gradient(border, { th.dark, th.main, CHAMPAGNE, th.main, th.dark })

        local function frame(x, y, w, h, color, z)
            return new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z or 1 }, card)
        end
        local function label(x, y, w, h, text, font, size, color)
            return new("TextLabel", {
                Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = text,
                Font = font, TextSize = size, TextColor3 = color, ZIndex = 3,
            }, card)
        end

        -- header
        local band = frame(0, 0, W, 40, th.dark)
        fade(band, { 0.85, 0.25, 0.85 })

        local function shimmer(o, colors, time)
            local g = gradient(o, colors)
            g.Offset = Vector2.new(-0.4, 0)
            tween(g, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Offset = Vector2.new(0.4, 0) })
        end

        -- dua kotak kembar: jenis (kiri) dan waktu (kanan)
        local function box(x)
            local f = frame(x, 9, 76, 18, rgb(12, 5, 8), 2)
            corner(f, 4)
            new("UIStroke", { Color = th.main, Thickness = 1, Transparency = 0.35 }, f)
        end
        box(12)
        box(W - 88)
        label(12, 9, 76, 18, th.label, Enum.Font.GothamBold, 9, th.light)
        local timer = label(W - 88, 9, 76, 18, clock(duration), Enum.Font.Code, 12, WHITE)

        -- logo V di tengah atas (di luar kartu supaya tidak terpotong)
        local props = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, -3), Size = UDim2.fromOffset(50, 47), BackgroundTransparency = 1, ZIndex = 5 }
        local logo
        if logoId then
            props.Image = logoId
            logo = new("ImageLabel", props, holder)
        else
            props.Text, props.Font, props.TextSize, props.TextColor3 = "V", Enum.Font.GothamBlack, 40, th.main
            logo = new("TextLabel", props, holder)
        end
        tween(logo, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, 0.8), { Size = UDim2.fromOffset(3, 47) })
        tween(logo, TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = UDim2.fromOffset(W / 2, 1) })

        local brand = label(W / 2 - 50, 23, 100, 15, "VrilzHub", Enum.Font.Merriweather, 13, WHITE)
        shimmer(brand, { WHITE, rgb(255, 179, 186), th.main, rgb(255, 179, 186), WHITE }, 1.8)

        -- garis pemisah bercahaya di tengah, berdenyut pelan
        local divider = frame(0, 40, W, 1, CHAMPAGNE, 2)
        fade(divider, { 1, 0, 1 })
        tween(divider, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.65 })

        -- judul
        local titleLabel = label(20, 45, areaW, 18, "", Enum.Font.GothamBlack, 15, WHITE)
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
        shimmer(titleLabel, { th.light, th.main, WHITE, th.main, th.light }, 1.6)

        -- pesan
        local clip = frame(20, 66, areaW, 30, WHITE, 3)
        clip.BackgroundTransparency, clip.ClipsDescendants = 1, true
        local msg = new("TextLabel", {
            Size = UDim2.fromOffset(areaW, 2000), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 13,
            TextColor3 = WHITE, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3,
        }, clip)
        shimmer(msg, { rgb(255, 214, 120), rgb(255, 170, 178), WHITE, rgb(255, 170, 178), rgb(255, 214, 120) }, 2.4)

        -- garis waktu, menyusut ke tengah
        local fill = frame(0, 0, areaW, 2, WHITE, 2)
        fill.AnchorPoint = Vector2.new(0.5, 0)
        fill.Position = UDim2.fromOffset(W / 2, H - 4)
        gradient(fill, { th.dark, th.main, CHAMPAGNE, th.main, th.dark })
        tween(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromOffset(0, 2) })

        -- muncul: turun halus dari atas
        tween(holder, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 36) })
        local thisGui = gui

        -- efek mengetik huruf per huruf + kursor, lalu diulang
        local function typeInto(o, text, speed)
            local typed = ""
            for _, code in utf8.codes(text) do
                if gui ~= thisGui then return end
                typed = typed .. utf8.char(code)
                o.Text = typed .. "▌"
                if o == msg then o.Position = UDim2.fromOffset(0, -math.max(0, o.TextBounds.Y - 26)) end
                task.wait(speed)
            end
        end
        task.spawn(function()
            task.wait(0.85)
            typeInto(titleLabel, title, 0.05)
            if gui ~= thisGui then return end
            titleLabel.Text = title
            while gui == thisGui do
                typeInto(msg, message, 0.035)
                for i = 1, 8 do
                    if gui ~= thisGui then return end
                    msg.Text = message .. (i % 2 == 0 and "▌" or "")
                    task.wait(0.45)
                end
                if gui ~= thisGui then return end
                msg.Text, msg.Position = "▌", UDim2.fromOffset(0, 0)
                task.wait(0.4)
            end
        end)

        local deadline = os.clock() + duration
        task.spawn(function()
            while gui == thisGui do
                local left = math.ceil(deadline - os.clock())
                if left <= 0 then close(true) break end
                timer.Text = clock(left)
                task.wait(0.25)
            end
        end)
    end

    task.wait(5)
    local wasStarted = false
    while env.VRILZ_AnnToken == myToken do
        -- script ditutup lewat tombol X = berhenti juga
        local started = _G.VRILZ_Presence and _G.VRILZ_Presence.Started
        if started then wasStarted = true elseif wasStarted then break end

        local ok, data = pcall(function()
            return Http:JSONDecode(game:HttpGet(URL .. "?t=" .. os.time()))
        end)
        if ok and type(data) == "table" and data.success then
            local a = data.announcement
            if type(a) == "table" then
                local id = tonumber(a.id) or 0
                if id ~= seen and id ~= shownId then show(a) end
            elseif gui then
                close(false) -- ditarik admin / masa tayang habis
            end
        end
        task.wait(15)
    end
    if env.VRILZ_AnnToken == myToken then close(false) end
end)

return UI
