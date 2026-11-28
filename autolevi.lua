--[[
    CipherHub — main.lua
    Entry point / standalone build.
    Language defaults to English.
]]

-- ═══════════════════════════════════════════════════════════════
-- 1. DOUBLE-LOAD GUARD
-- ═══════════════════════════════════════════════════════════════
if _G.__CIPHERHUB_LOADED then
    warn("[CipherHub] Already loaded — skipping duplicate instance.")
    return
end
_G.__CIPHERHUB_LOADED = true

-- ═══════════════════════════════════════════════════════════════
-- 2. LANGUAGE — forced to English
-- ═══════════════════════════════════════════════════════════════
_G.Language = "English"
if getgenv then getgenv().language = "English" end

-- ═══════════════════════════════════════════════════════════════
-- 3. SERVICES
-- ═══════════════════════════════════════════════════════════════
local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local LocalPlayer  = Players.LocalPlayer

-- ═══════════════════════════════════════════════════════════════
-- 4. DEPENDENCY STUBS
--    ⚠️ REPLACE these with your real implementations.
--    They are the functions the rest of the file calls.
-- ═══════════════════════════════════════════════════════════════

-- ── Fluent UI library ──
-- Replace with the real Fluent source or a require().
local Fluent = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/dharmann/Fluent/main/Fluent.lua"
))() or error("[CipherHub] Fluent failed to load")

-- ── Translation table (English only) ──
local TRANSLATIONS = {
    ["language"]                 = "Language",
    ["language.desc"]            = "Choose the interface language.",
    ["tab.config"]               = "Config",
    ["notify.title"]             = "CipherHub",
    ["notify.ready"]             = "CipherHub loaded.",
    ["notify.lang.changed"]      = "Language changed.",
    ["status.current"]           = "Status",
    ["notstarted"]               = "Not started",
    ["bribe.unknown"]            = "Unknown",
    ["bribe.cd"]                 = "Cooldown",
    ["bribe.done"]               = "Done",
    ["wh.bribe"]                 = "Bribe",
    ["wh.material"]              = "Materials",
    ["wh.scroll"]                = "Scroll",
    ["wh.none"]                  = "None",
    ["wh.crafted"]               = "Crafted",
    ["webhook.url"]              = "Webhook URL",
    ["webhook.url.desc"]         = "Paste your Discord webhook link here.",
    ["webhook.username"]         = "Webhook Username",
    ["webhook.username.desc"]    = "Display name used on webhook messages.",
    ["webhook.interval"]         = "Interval (seconds)",
    ["webhook.sending"]          = "Sending…",
    ["webhook.send.now"]         = "Send Now",
    ["webhook.auto"]             = "Auto Webhook",
    ["webhook.auto.desc"]        = "Send progress automatically on a timer.",
    ["webhook.send.progress"]    = "Send Progress Reports",
    ["webhook.send.progress.desc"] = "Periodic progress summaries.",
    ["webhook.send.bribe"]       = "Bribe Ready",
    ["webhook.send.bribe.desc"]  = "Alert when the bribe is ready.",
    ["webhook.send.leviathan"]   = "Leviathan Spawn",
    ["webhook.send.heartspawn"]  = "Frozen Heart Spawn",
    ["webhook.send.heartgot"]    = "Frozen Heart Harpooned",
    ["webhook.send.heartgain"]   = "Heart Gained",
    ["webhook.send.scrollgain"]  = "Scroll Gained",
    ["webhook.send.enchant"]     = "Enchant Result",
    ["wh.lowplayers"]            = "Low Player Count Alert",
    ["wh.lowplayers.desc"]       = "Alert when fewer than 5 players are in the server.",
    ["wh.lowplayers.msg"]        = "Low players: ",
    ["wh.title.manual"]          = "Manual Summary",
    ["wh.title.progress"]        = "Progress Report",
    ["wh.title.bribe"]           = "Bribe Ready",
    ["wh.title.leviathan"]       = "Leviathan Spawn",
    ["wh.title.heartspawn"]      = "Heart Spawn",
    ["wh.title.heartgot"]        = "Heart Harpooned",
    ["wh.title.heartgain"]       = "Heart Gained",
    ["wh.title.scrollgain"]      = "Scroll Gained",
    ["wh.title.enchant"]         = "Enchant Result",
    ["wh.title.lowplayers"]      = "Low Players",
    ["wh.msg.bribe.ready"]       = "Bribe ready ({n}/5)",
    ["wh.msg.leviathan"]         = "Leviathan segments detected.",
    ["wh.msg.heartspawn"]        = "Frozen Heart spawned.",
    ["wh.msg.heartgot"]          = "Frozen Heart harpooned.",
    ["wh.msg.heartgain"]         = "Leviathan Heart gained.",
    ["wh.msg.scrollgain"]        = "Scroll gained.",
    ["wh.enchant.weapon"]        = "Weapon",
    ["wh.enchant.scroll"]        = "Scroll",
    ["wh.enchant.result"]        = "Result",
    ["wh.enchant.hit"]           = "Wanted",
    ["wh.enchant.yes"]           = "Yes",
    ["wh.enchant.no"]            = "No",
}
local function T(key) return TRANSLATIONS[key] or key end

-- ── Language helpers (English only for now) ──
local LANGUAGE_LABELS = { "English" }
local function NormalizeLanguage(lang)
    if lang == "English" then return "English" end
    return "English"
end

-- ── UI bookkeeping ──
local TabKeys, SectionKeys, ParagraphKeys, ButtonKeys = {}, {}, {}, {}
local function SetTabTitle(tab, key)      pcall(function() tab:SetTitle(T(key)) end) end
local function SetSectionTitle(sec, key)  pcall(function() sec:SetTitle(T(key)) end) end

-- ── Status / data stubs ──
-- ⚠️ Replace these with your real game-data functions.
local StatusText, CraftStatus = "", ""
local function GetCraftData()              return {} end
local function GetMaterialCounts()          return 0, 0, "" end
local function GetBribeStatus()             return nil end
local function IsFrozenHeartHarpooned()     return false end
local function SaveConfig() end
local function SendNotify(title, msg)       pcall(function() Fluent:Notify({ Title = title, Content = msg }) end) end
local function SendWebhookUI(body, title, ping) end
local function _tp(...) end
local function UpdateModeLocks() end
local function RefreshPlayerList() end
local function DoRemoveFog() end
local function CreateInfoUI() end

local SeaAPI = {
    Leviathan_SegmentsExist = function() return false end,
    StartDragonAttack = function() end,
    InitDragon = function() end,
}
local CraftQualityList = {
    GetCount = function(prog, etc, key) return 0 end,
}
local PerformanceAPI = {
    ApplyAutoFastMode = function() end,
    ApplyFPSBoost = function() end,
}
local NavigationOwner = nil
local EnchantHandoff = {
    requested = false,
    Release = function() end,
}

-- ── Globals with defaults ──
_G.WebhookURL            = _G.WebhookURL or ""
_G.WebhookUsername       = _G.WebhookUsername or "CipherHub"
_G.WebhookInterval       = _G.WebhookInterval or 60
_G.AutoWebhook           = _G.AutoWebhook or false
_G.WebhookSendProgress   = _G.WebhookSendProgress or false
_G.WebhookSendBribeReady = _G.WebhookSendBribeReady or false
_G.WebhookSendLeviathan  = _G.WebhookSendLeviathan or false
_G.WebhookSendHeartSpawn = _G.WebhookSendHeartSpawn or false
_G.WebhookSendHeartGot   = _G.WebhookSendHeartGot or false
_G.WebhookSendHeartGain  = _G.WebhookSendHeartGain or false
_G.WebhookSendScrollGain = _G.WebhookSendScrollGain or false
_G.WebhookSendEnchantResult = _G.WebhookSendEnchantResult or false
_G.WebhookSendLowPlayers = _G.WebhookSendLowPlayers or false
_G.AutoEnchantOnHeart    = _G.AutoEnchantOnHeart or false
_G.EnchantWeaponName     = _G.EnchantWeaponName or ""
_G.EnchantWanted         = _G.EnchantWanted or {}
_G.UITween               = 0.18

-- ═══════════════════════════════════════════════════════════════
-- 5. WINDOW + TABS
-- ═══════════════════════════════════════════════════════════════
local Window = Fluent:CreateWindow({
    Title = "CipherHub",
    SubTitle = "Blox Fruits Utility",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl,
})

local Tabs = {
    Main    = Window:AddTab({ Title = "⚔️ Main",    Icon = "" }),
    Sea     = Window:AddTab({ Title = "🌊 Sea",     Icon = "" }),
    Webhook = Window:AddTab({ Title = "🔔 Webhook", Icon = "" }),
    Config  = Window:AddTab({ Title = "⚙️ Config",  Icon = "" }),
}

-- Tween speed (150–220 ms, default 180 ms)
local function ApplyUITween(seconds)
    local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    if Fluent.SetTween then pcall(function() Fluent:SetTween(info) end) end
    if Fluent.Tween then pcall(function() Fluent.Tween = info end) end
end
ApplyUITween(_G.UITween)

-- ═══════════════════════════════════════════════════════════════
-- 6. HELPERS
-- ═══════════════════════════════════════════════════════════════
local function GetHeartCount()
    local Etc = GetCraftData()
    if type(Etc) ~= "table" then return nil end
    local Count = 0
    for k, v in pairs(Etc) do
        if type(v) == "number" then
            local key = tostring(k)
            if key:find("Leviathan", 1, true) and key:find("Heart", 1, true) then
                Count = Count + v
            end
        end
    end
    return Count
end

local function GetScrollTotalCount()
    local Etc = GetCraftData()
    if type(Etc) ~= "table" then return nil end
    local Count = 0
    for k, v in pairs(Etc) do
        if type(v) == "number" and tostring(k):find("Scroll", 1, true) then
            Count = Count + v
        end
    end
    return Count
end

local function BuildProgressSummary()
    local scaleT, heartT, scrollT = GetMaterialCounts()
    local bribeS = GetBribeStatus()
    local bribeStr = T("bribe.unknown")
    if bribeS == -1 then bribeStr = T("bribe.cd")
    elseif bribeS == 5 then bribeStr = T("bribe.done")
    elseif bribeS ~= nil then bribeStr = tostring(bribeS) .. "/5" end
    local lines = {
        T("status.current") .. ": " .. (StatusText ~= "" and StatusText or T("notstarted")),
        T("wh.bribe") .. ": " .. bribeStr,
        T("wh.material") .. ": Scales " .. scaleT .. " | Hearts " .. heartT,
        T("wh.scroll") .. ": " .. (scrollT ~= "" and scrollT or T("wh.none")),
        T("wh.crafted") .. ": " .. (CraftStatus ~= "" and CraftStatus or T("wh.none")),
    }
    return table.concat(lines, "\n")
end

-- ═══════════════════════════════════════════════════════════════
-- 7. WEBHOOK TAB (sectioned)
-- ═══════════════════════════════════════════════════════════════
local WebhookTab = Tabs.Webhook

local ConnSection = WebhookTab:AddSection("🔗 Connection")
SectionKeys[#SectionKeys + 1] = { element = ConnSection, key = "webhook.section.connection" }

WebhookTab:AddInput("webhook.url", {
    Title = T("webhook.url"),
    Description = T("webhook.url.desc"),
    Default = _G.WebhookURL,
    Placeholder = "https://discord.com/api/webhooks/...",
    Numeric = false,
    Finished = true,
    Callback = function(Value)
        _G.WebhookURL = tostring(Value or ""):match("^%s*(.-)%s*$")
        SaveConfig()
    end,
})

WebhookTab:AddInput("webhook.username", {
    Title = T("webhook.username"),
    Description = T("webhook.username.desc"),
    Default = _G.WebhookUsername,
    Placeholder = "CipherHub",
    Numeric = false,
    Finished = true,
    Callback = function(Value)
        local clean = tostring(Value or ""):match("^%s*(.-)%s*$")
        _G.WebhookUsername = (clean ~= "") and clean or "CipherHub"
        SaveConfig()
    end,
})

WebhookTab:AddInput("webhook.interval", {
    Title = T("webhook.interval"),
    Description = "Seconds between automatic progress reports (10–3600).",
    Default = tostring(_G.WebhookInterval),
    Placeholder = "60",
    Numeric = true,
    Finished = false,
    Callback = function(Value)
        local sec = tonumber(Value)
        if sec then
            _G.WebhookInterval = math.clamp(sec, 10, 3600)
            SaveConfig()
        end
    end,
})

WebhookTab:AddSection("⚙️ Automation")
WebhookTab:AddToggle("webhook.auto", {
    Title = T("webhook.auto"),
    Description = T("webhook.auto.desc"),
    Default = _G.AutoWebhook,
    Callback = function(State) _G.AutoWebhook = State; SaveConfig() end,
})

WebhookTab:AddSection("📊 Progress Reports")
WebhookTab:AddToggle("webhook.send.progress", {
    Title = T("webhook.send.progress"),
    Description = T("webhook.send.progress.desc"),
    Default = _G.WebhookSendProgress,
    Callback = function(State) _G.WebhookSendProgress = State; SaveConfig() end,
})

WebhookTab:AddSection("🔔 Event Alerts")
WebhookTab:AddToggle("webhook.send.bribe", {
    Title = T("webhook.send.bribe"),
    Description = T("webhook.send.bribe.desc"),
    Default = _G.WebhookSendBribeReady,
    Callback = function(State) _G.WebhookSendBribeReady = State; SaveConfig() end,
})
WebhookTab:AddToggle("webhook.send.leviathan", {
    Title = T("webhook.send.leviathan"),
    Description = "Alert when Leviathan segments appear.",
    Default = _G.WebhookSendLeviathan,
    Callback = function(State) _G.WebhookSendLeviathan = State; SaveConfig() end,
})
WebhookTab:AddToggle("webhook.send.heartspawn", {
    Title = T("webhook.send.heartspawn"),
    Description = "Alert when the Frozen Heart spawns.",
    Default = _G.WebhookSendHeartSpawn,
    Callback = function(State) _G.WebhookSendHeartSpawn = State; SaveConfig() end,
})
WebhookTab:AddToggle("webhook.send.heartgot", {
    Title = T("webhook.send.heartgot"),
    Description = "Alert when the Frozen Heart is harpooned.",
    Default = _G.WebhookSendHeartGot,
    Callback = function(State) _G.WebhookSendHeartGot = State; SaveConfig() end,
})

WebhookTab:AddSection("📈 Material Tracking")
WebhookTab:AddToggle("webhook.send.heartgain", {
    Title = T("webhook.send.heartgain"),
    Description = "Alert when you gain Leviathan Hearts.",
    Default = _G.WebhookSendHeartGain,
    Callback = function(State) _G.WebhookSendHeartGain = State; SaveConfig() end,
})
WebhookTab:AddToggle("webhook.send.scrollgain", {
    Title = T("webhook.send.scrollgain"),
    Description = "Alert when you gain scrolls.",
    Default = _G.WebhookSendScrollGain,
    Callback = function(State) _G.WebhookSendScrollGain = State; SaveConfig() end,
})
WebhookTab:AddToggle("webhook.send.enchant", {
    Title = T("webhook.send.enchant"),
    Description = "Alert with enchant results.",
    Default = _G.WebhookSendEnchantResult,
    Callback = function(State) _G.WebhookSendEnchantResult = State; SaveConfig() end,
})

WebhookTab:AddSection("🖥️ Server Monitoring")
WebhookTab:AddToggle("wh.lowplayers", {
    Title = T("wh.lowplayers"),
    Description = T("wh.lowplayers.desc"),
    Default = _G.WebhookSendLowPlayers,
    Callback = function(State) _G.WebhookSendLowPlayers = State; SaveConfig() end,
})

WebhookTab:AddSection("📤 Manual Send")
local SendNowButton = WebhookTab:AddButton({
    Title = T("webhook.send.now"),
    Description = "Send a progress summary to your webhook right now.",
    Callback = function()
        SendWebhookUI(BuildProgressSummary(), T("wh.title.manual"), false)
    end,
})
ButtonKeys[#ButtonKeys + 1] = { element = SendNowButton, key = "webhook.send.now" }

-- ═══════════════════════════════════════════════════════════════
-- 8. PERIODIC MONITOR LOOP
-- ═══════════════════════════════════════════════════════════════
task.spawn(function()
    local lastPeriodicAt = 0
    local lastBribeReadySent, lastLeviathanSent = false, false
    local lastHeartSpawnSent, lastHeartGotSent = false, false
    local lastLowPlayerSent = false
    local prevHearts  = GetHeartCount()
    local prevScrolls = GetScrollTotalCount()

    while true do
        task.wait(2)
        local hasUrl   = _G.WebhookURL and _G.WebhookURL ~= ""
        local interval = math.clamp(tonumber(_G.WebhookInterval) or 60, 10, 3600)

        if hasUrl and (_G.AutoWebhook or _G.WebhookSendProgress) then
            if os.clock() - lastPeriodicAt >= interval then
                lastPeriodicAt = os.clock()
                SendWebhookUI(BuildProgressSummary(), T("wh.title.progress"), false)
            end
        end

        if hasUrl and _G.WebhookSendBribeReady then
            local b = GetBribeStatus()
            if b and b >= 0 and b < 5 then
                if not lastBribeReadySent then
                    lastBribeReadySent = true
                    local msg = T("wh.msg.bribe.ready"):gsub("{n}", tostring(b))
                    SendWebhookUI(msg .. "\n" .. BuildProgressSummary(), T("wh.title.bribe"), false)
                end
            else lastBribeReadySent = false end
        end

        if hasUrl and _G.WebhookSendLeviathan then
            if SeaAPI.Leviathan_SegmentsExist() then
                if not lastLeviathanSent then
                    lastLeviathanSent = true
                    SendWebhookUI(T("wh.msg.leviathan") .. "\n" .. BuildProgressSummary(), T("wh.title.leviathan"), false)
                end
            else lastLeviathanSent = false end
        end

        local map   = workspace:FindFirstChild("Map")
        local heart = map and map:FindFirstChild("FrozenHeart")

        if hasUrl and _G.WebhookSendHeartSpawn then
            if heart then
                if not lastHeartSpawnSent then
                    lastHeartSpawnSent = true
                    SendWebhookUI(T("wh.msg.heartspawn") .. "\n" .. BuildProgressSummary(), T("wh.title.heartspawn"), false)
                end
            else lastHeartSpawnSent = false end
        end

        if hasUrl and _G.WebhookSendHeartGot then
            if heart and IsFrozenHeartHarpooned() then
                if not lastHeartGotSent then
                    lastHeartGotSent = true
                    SendWebhookUI(T("wh.msg.heartgot") .. "\n" .. BuildProgressSummary(), T("wh.title.heartgot"), false)
                end
            else lastHeartGotSent = false end
        end

        if hasUrl and _G.WebhookSendLowPlayers then
            local count = #Players:GetPlayers()
            if count < 5 then
                if not lastLowPlayerSent then
                    lastLowPlayerSent = true
                    SendWebhookUI(T("wh.lowplayers.msg") .. tostring(count), T("wh.title.lowplayers"), true)
                end
            else lastLowPlayerSent = false end
        end

        if hasUrl and (_G.WebhookSendHeartGain or _G.WebhookSendScrollGain or _G.AutoEnchantOnHeart) then
            local curHearts = GetHeartCount()
            if curHearts ~= nil then
                if prevHearts ~= nil and curHearts > prevHearts then
                    if hasUrl and _G.WebhookSendHeartGain then
                        SendWebhookUI(T("wh.msg.heartgain") .. "\n" .. BuildProgressSummary(), T("wh.title.heartgain"), false)
                    end
                    if _G.AutoEnchantOnHeart and _G.RJR_TriggerAutoEnchant then
                        task.spawn(_G.RJR_TriggerAutoEnchant)
                    end
                end
                prevHearts = curHearts
            end

            local curScrolls = GetScrollTotalCount()
            if curScrolls ~= nil then
                if prevScrolls ~= nil and curScrolls > prevScrolls and hasUrl and _G.WebhookSendScrollGain then
                    SendWebhookUI(T("wh.msg.scrollgain") .. "\n" .. BuildProgressSummary(), T("wh.title.scrollgain"), false)
                end
                prevScrolls = curScrolls
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- 9. AUTO-ENCHANT HANDLER
-- ═══════════════════════════════════════════════════════════════
_G.RJR_TriggerAutoEnchant = function()
    if not _G.AutoEnchantOnHeart or _G.EnchantWeaponName == "" then return end
    local Etc, Prog = GetCraftData()
    if CraftQualityList.GetCount(Prog, Etc, "MythicalScroll") < 10 then return end
    if NavigationOwner and NavigationOwner ~= "enchant" then return end

    NavigationOwner = "enchant"
    EnchantHandoff.requested = true

    local ok, err = pcall(function()
        local enchantPos = Vector3.new(-15906.6494, 483.391998, 945.215027)
        pcall(function() LocalPlayer:RequestStreamAroundAsync(enchantPos, 3) end)
        _tp(enchantPos, function() return not _G.AutoEnchantOnHeart end, true)

        local rfEnchant = RS:FindFirstChild("Modules")
            and RS.Modules:FindFirstChild("Net")
            and RS.Modules.Net:FindFirstChild("RF/EnchantWeapon")
        if not rfEnchant then return end

        while _G.AutoEnchantOnHeart do
            local curEtc, curProg = GetCraftData()
            if CraftQualityList.GetCount(curProg, curEtc, "MythicalScroll") <= 0 then break end

            local resOk, res = pcall(function()
                return rfEnchant:InvokeServer(_G.EnchantWeaponName, "MythicalScroll")
            end)
            local resultName = tostring(res or "Unknown")
            local hitWanted = false
            for _, wanted in ipairs(_G.EnchantWanted or {}) do
                if string.find(resultName:lower(), tostring(wanted):lower(), 1, true) then
                    hitWanted = true; break
                end
            end

            if _G.WebhookSendEnchantResult then
                local summary = table.concat({
                    T("wh.enchant.weapon") .. ": " .. _G.EnchantWeaponName,
                    T("wh.enchant.scroll") .. ": Mythical Scroll",
                    T("wh.enchant.result") .. ": " .. resultName,
                    T("wh.enchant.hit") .. ": " .. (hitWanted and T("wh.enchant.yes") or T("wh.enchant.no")),
                }, "\n")
                SendWebhookUI(summary, T("wh.title.enchant"), false)
            end

            if hitWanted or not resOk then break end
            task.wait(1.2)
        end
    end)

    if not ok then warn("[CipherHub] AutoEnchant error:", err) end
    EnchantHandoff.Release()
    if NavigationOwner == "enchant" then NavigationOwner = nil end
end

-- ═══════════════════════════════════════════════════════════════
-- 10. CONFIG TAB
-- ═══════════════════════════════════════════════════════════════
do
    local ConfigSection = Tabs.Config:AddSection(T("tab.config"))
    SectionKeys[#SectionKeys + 1] = { element = ConfigSection, key = "tab.config" }

    ApplyLanguage = function(newLang)
        _G.Language = NormalizeLanguage(newLang) or "English"
        if getgenv then getgenv().language = _G.Language end
        SaveConfig()
        for _, item in ipairs(TabKeys) do SetTabTitle(item.tab, item.key) end
        for _, item in ipairs(SectionKeys) do SetSectionTitle(item.element, item.key) end
        for _, item in ipairs(ParagraphKeys) do
            pcall(function() item.element:SetTitle(T(item.title)) end)
        end
        for _, item in ipairs(ButtonKeys) do
            pcall(function() item.element:SetTitle(T(item.key)) end)
        end
    end

    Tabs.Config:AddSection("🌐 Language")
    Tabs.Config:AddDropdown("language", {
        Title = T("language"),
        Description = T("language.desc"),
        Values = LANGUAGE_LABELS,
        Default = "English",
        Multi = false,
        Callback = function(Value)
            if Value and Value ~= _G.Language then
                ApplyLanguage(Value)
                SendNotify(T("notify.title"), T("notify.lang.changed"))
            end
        end,
    })

    Tabs.Config:AddSection("✨ Interface")
    Tabs.Config:AddSlider("ui.tween", {
        Title = "UI Tween Speed",
        Description = "Animation duration for UI transitions (150–220 ms).",
        Default = _G.UITween,
        Min = 0.15, Max = 0.22, Rounding = 2,
        Callback = function(v)
            _G.UITween = v
            ApplyUITween(v)
            SaveConfig()
        end,
    })

    -- SaveManager / InterfaceManager: replace with real implementations if you have them.
    -- pcall(SaveManager.SetLibrary, SaveManager, Fluent)
    -- pcall(InterfaceManager.SetLibrary, InterfaceManager, Fluent)
    -- SaveManager:IgnoreThemeSettings()
    -- InterfaceManager:SetFolder("CipherHub")
    -- SaveManager:SetFolder("CipherHub/BloxFruits")
    -- InterfaceManager:BuildInterfaceSection(Tabs.Config)
    -- SaveManager:BuildConfigSection(Tabs.Config)
end

-- ═══════════════════════════════════════════════════════════════
-- 11. STARTUP
-- ═══════════════════════════════════════════════════════════════
UpdateModeLocks()
RefreshPlayerList()
if _G.RemoveFog then DoRemoveFog() end
if _G.AutoFastMode then PerformanceAPI.ApplyAutoFastMode() end
if _G.FPSBoost then PerformanceAPI.ApplyFPSBoost() end
if _G.DragonGunFarm then SeaAPI.StartDragonAttack() end
if _G.DragonGunLeviathan then SeaAPI.InitDragon() end
if _G.ShowInfoUI then CreateInfoUI() end

Window:SelectTab(1)
SendNotify("CipherHub", T("notify.ready"))

print("[CipherHub] Loaded successfully (English).")
