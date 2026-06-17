--- ModernMapMarkersRu_UI.lua - UI extension for ModernMapMarkersRu

local MMMRU_DEFAULT_USE_ENGLISH_NAMES = false
local MMMRU_PFQUEST_DROPDOWN_WIDTH = 120
local MMMRU_PFQUEST_DROPDOWN_BUTTON_WIDTH = 125
local MMMRU_FIND_PANEL_WIDTH = 220
local MMMRU_FIND_PANEL_PADDING = 8
local MMMRU_FIND_BUTTON_HEIGHT = 20
local MMMRU_FIND_BUTTON_SPACING = 2
local MMMRU_FIND_ROW_HEIGHT = 16
local MMMRU_FIND_MAX_VISIBLE_ROWS = 12
local MMMRU_FindPanelHooked = false
local MMMRU_GUIHooked = false

local MMMRU_LOCALE_DISPLAY_NAMES = {
    ruRU = "Русский",
    deDE = "Deutsch",
    esES = "Español",
    ptBR = "Português",
    zhCN = "简体中文",
}

local function MMMRU_EnsureDB()
    if type(ModernMapMakers_Ru) ~= "table" then
        ModernMapMakers_Ru = {}
    end

    if ModernMapMakers_Ru.useEnglishNames == nil then
        ModernMapMakers_Ru.useEnglishNames = MMMRU_DEFAULT_USE_ENGLISH_NAMES
    end
end

local function MMMRU_UseEnglishNames()
    return type(ModernMapMakers_Ru) == "table" and ModernMapMakers_Ru.useEnglishNames == true
end

local function MMMRU_ShouldShowLanguageButtons()
    return (GetLocale() or "enUS") ~= "enUS"
end

local function MMMRU_GetRuUIParam(key, defaultValue)
    if GetLocale() == "ruRU"
       and type(ModernMapMarkersRu_UI_PARAMS) == "table"
       and ModernMapMarkersRu_UI_PARAMS[key] ~= nil then
        return ModernMapMarkersRu_UI_PARAMS[key]
    end

    return defaultValue
end

local function MMMRU_GetFindPanelWidth()
    return MMMRU_GetRuUIParam("findPanelWidth", MMMRU_FIND_PANEL_WIDTH)
end

local function MMMRU_GetFindPanelPadding()
    return MMMRU_GetRuUIParam("findPanelPadding", MMMRU_FIND_PANEL_PADDING)
end

local function MMMRU_GetFindButtonHeight()
    return MMMRU_GetRuUIParam("findButtonHeight", MMMRU_FIND_BUTTON_HEIGHT)
end

local function MMMRU_GetFindButtonSpacing()
    return MMMRU_GetRuUIParam("findButtonSpacing", MMMRU_FIND_BUTTON_SPACING)
end

local function MMMRU_GetFindRowHeight()
    return MMMRU_GetRuUIParam("findRowHeight", MMMRU_FIND_ROW_HEIGHT)
end

local function MMMRU_GetFindMaxVisibleRows()
    return MMMRU_GetRuUIParam("findMaxVisibleRows", MMMRU_FIND_MAX_VISIBLE_ROWS)
end

local function MMMRU_GetFindLanguageOffset()
    if not MMMRU_ShouldShowLanguageButtons() then
        return 0
    end

    return MMMRU_GetFindButtonHeight() + MMMRU_GetFindButtonSpacing()
end

local function MMMRU_GetLocaleDisplayName()
    local locale = ModernMapMarkers_Locale:GetLocale() or GetLocale() or "Locale"
    return MMMRU_LOCALE_DISPLAY_NAMES[locale] or locale
end

local MMMRU_OriginalGetLocalizedMarkerName = ModernMapMarkers_Locale.GetLocalizedMarkerName
function ModernMapMarkers_Locale:GetLocalizedMarkerName(englishName)
    if MMMRU_UseEnglishNames() then
        return englishName
    end

    return MMMRU_OriginalGetLocalizedMarkerName(self, englishName)
end

local function MMMRU_GetDisplayMarkerName(englishName)
    return ModernMapMarkers_Locale:GetLocalizedMarkerName(englishName)
end

local function MMMRU_GetDisplayZoneName(englishName)
    if MMMRU_UseEnglishNames() then
        return englishName
    end

    return ModernMapMarkers_Locale:GetLocalizedZoneName(englishName)
end

local function MMMRU_UpdateFindPanelLabels()
    local btnEnglish = getglobal("MMMRUFind_English")
    if btnEnglish and btnEnglish.label then
        btnEnglish.label:SetText("English")
    end

    local btnLocale = getglobal("MMMRUFind_Locale")
    if btnLocale and btnLocale.label then
        btnLocale.label:SetText(MMMRU_GetLocaleDisplayName())
    end

    local btnKalimdor = getglobal("MMMFind_Kalimdor")
    if btnKalimdor and btnKalimdor.label then
        btnKalimdor.label:SetText(MMMRU_GetDisplayZoneName("Kalimdor"))
    end

    local btnEK = getglobal("MMMFind_EK")
    if btnEK and btnEK.label then
        btnEK.label:SetText(MMMRU_GetDisplayZoneName("Eastern Kingdoms"))
    end

    local btnDungeon = getglobal("MMMFind_Dungeon")
    if btnDungeon and btnDungeon.label then
        btnDungeon.label:SetText(MMMRU_GetDisplayMarkerName("Dungeons"))
    end

    local btnRaid = getglobal("MMMFind_Raid")
    if btnRaid and btnRaid.label then
        btnRaid.label:SetText(MMMRU_GetDisplayMarkerName("Raids"))
    end

    local btnWorldBoss = getglobal("MMMFind_WorldBoss")
    if btnWorldBoss and btnWorldBoss.label then
        btnWorldBoss.label:SetText(MMMRU_GetDisplayMarkerName("World Bosses"))
    end

    if UpdateFindPanel then
        UpdateFindPanel()
    end
end

local function MMMRU_UpdateDropdownLabels()
    local filterFrame = getglobal("ModernMapMarkersFilter_Blizz")
    if filterFrame then
        UIDropDownMenu_SetWidth(MMMRU_PFQUEST_DROPDOWN_WIDTH, filterFrame)
        UIDropDownMenu_SetButtonWidth(MMMRU_PFQUEST_DROPDOWN_BUTTON_WIDTH, filterFrame)
        UIDropDownMenu_SetText(MMMRU_GetDisplayMarkerName("Filter Markers"), filterFrame)
    end

    local findFrame = getglobal("ModernMapMarkersFind_Blizz")
    if findFrame then
        UIDropDownMenu_SetWidth(MMMRU_PFQUEST_DROPDOWN_WIDTH, findFrame)
        UIDropDownMenu_SetButtonWidth(MMMRU_PFQUEST_DROPDOWN_BUTTON_WIDTH, findFrame)
        UIDropDownMenu_SetText(MMMRU_GetDisplayMarkerName("Find Marker"), findFrame)
    end

    return filterFrame and findFrame
end

local function MMMRU_RefreshMarkers()
    local core = getglobal("ModernMapMarkersCore")
    if core and core.InvalidateCache and core.RefreshMarkers then
        core:InvalidateCache()
        core:RefreshMarkers()
    end
end

local function MMMRU_ApplyDisplayLanguage()
    MMMRU_UpdateDropdownLabels()
    MMMRU_UpdateFindPanelLabels()
    MMMRU_RefreshMarkers()
end

local function MMMRU_SetButtonActive(btn, active)
    if not btn then return end

    btn.isActive = active
    if active then
        btn:SetBackdropColor(0.2, 0.4, 0.7, 1)
        btn:SetBackdropBorderColor(0.4, 0.6, 1.0, 1)
        if btn.label then btn.label:SetTextColor(1, 1, 1) end
    else
        btn:SetBackdropColor(0.15, 0.15, 0.15, 1)
        btn:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
        if btn.label then btn.label:SetTextColor(0.8, 0.8, 0.8) end
    end
end

local function MMMRU_UpdateLanguageButtonStates()
    MMMRU_SetButtonActive(getglobal("MMMRUFind_English"), MMMRU_UseEnglishNames())
    MMMRU_SetButtonActive(getglobal("MMMRUFind_Locale"), not MMMRU_UseEnglishNames())
end

local function MMMRU_CreateLanguageButton(name, parent, width, text)
    local btn = CreateFrame("Button", name, parent)
    btn:SetWidth(width)
    btn:SetHeight(MMMRU_GetFindButtonHeight())
    btn:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
        insets = { left = 2, right = 2, top = 2, bottom = 2 },
    })

    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER", 0, 0)
    label:SetText(text)
    btn.label = label

    btn:SetScript("OnEnter", function()
        if not this.isActive then
            this:SetBackdropColor(0.3, 0.3, 0.3, 1)
        end
    end)
    btn:SetScript("OnLeave", function()
        if not this.isActive then
            this:SetBackdropColor(0.15, 0.15, 0.15, 1)
        end
    end)

    MMMRU_SetButtonActive(btn, false)
    return btn
end

local function MMMRU_RepositionFindPanel()
    local findPanel = getglobal("ModernMapMarkersFind_Panel")
    if not findPanel then return end

    local panelWidth = MMMRU_GetFindPanelWidth()
    local panelPadding = MMMRU_GetFindPanelPadding()
    local buttonSpacing = MMMRU_GetFindButtonSpacing()
    local buttonHeight = MMMRU_GetFindButtonHeight()
    local rowHeight = MMMRU_GetFindRowHeight()
    local maxVisibleRows = MMMRU_GetFindMaxVisibleRows()
    local languageOffset = MMMRU_GetFindLanguageOffset()
    local listAreaTop = panelPadding + buttonHeight * 2 + buttonSpacing * 2 + 4
    findPanel:SetWidth(panelWidth)

    local halfWidth = (panelWidth - panelPadding * 2 - buttonSpacing) / 2
    local thirdWidth = (panelWidth - panelPadding * 2 - buttonSpacing * 2) / 3

    local btnEnglish = getglobal("MMMRUFind_English")
    local btnLocale = getglobal("MMMRUFind_Locale")
    local btnKalimdor = getglobal("MMMFind_Kalimdor")
    local btnEK = getglobal("MMMFind_EK")
    local btnDungeon = getglobal("MMMFind_Dungeon")
    local btnRaid = getglobal("MMMFind_Raid")
    local btnWorldBoss = getglobal("MMMFind_WorldBoss")
    local scrollFrame = getglobal("MMMFind_Scroll")

    if btnEnglish and MMMRU_ShouldShowLanguageButtons() then
        btnEnglish:SetWidth(halfWidth)
        btnEnglish:SetHeight(buttonHeight)
        btnEnglish:ClearAllPoints()
        btnEnglish:SetPoint("TOPLEFT", findPanel, "TOPLEFT", panelPadding, -panelPadding)
        btnEnglish:Show()
    elseif btnEnglish then
        btnEnglish:Hide()
    end

    if btnLocale and btnEnglish and MMMRU_ShouldShowLanguageButtons() then
        btnLocale:SetWidth(halfWidth)
        btnLocale:SetHeight(buttonHeight)
        btnLocale:ClearAllPoints()
        btnLocale:SetPoint("TOPLEFT", btnEnglish, "TOPRIGHT", buttonSpacing, 0)
        btnLocale:Show()
    elseif btnLocale then
        btnLocale:Hide()
    end

    if btnKalimdor then
        btnKalimdor:SetWidth(halfWidth)
        btnKalimdor:SetHeight(buttonHeight)
        btnKalimdor:ClearAllPoints()
        btnKalimdor:SetPoint("TOPLEFT", findPanel, "TOPLEFT", panelPadding, -panelPadding - languageOffset)
    end

    if btnEK and btnKalimdor then
        btnEK:SetWidth(halfWidth)
        btnEK:SetHeight(buttonHeight)
        btnEK:ClearAllPoints()
        btnEK:SetPoint("TOPLEFT", btnKalimdor, "TOPRIGHT", buttonSpacing, 0)
    end

    if btnDungeon and btnKalimdor then
        btnDungeon:SetWidth(thirdWidth)
        btnDungeon:SetHeight(buttonHeight)
        btnDungeon:ClearAllPoints()
        btnDungeon:SetPoint("TOPLEFT", btnKalimdor, "BOTTOMLEFT", 0, -buttonSpacing)
    end

    if btnRaid and btnDungeon then
        btnRaid:SetWidth(thirdWidth)
        btnRaid:SetHeight(buttonHeight)
        btnRaid:ClearAllPoints()
        btnRaid:SetPoint("TOPLEFT", btnDungeon, "TOPRIGHT", buttonSpacing, 0)
    end

    if btnWorldBoss and btnRaid then
        btnWorldBoss:SetWidth(thirdWidth)
        btnWorldBoss:SetHeight(buttonHeight)
        btnWorldBoss:ClearAllPoints()
        btnWorldBoss:SetPoint("TOPLEFT", btnRaid, "TOPRIGHT", buttonSpacing, 0)
    end

    if scrollFrame then
        scrollFrame:ClearAllPoints()
        scrollFrame:SetPoint("TOPLEFT", findPanel, "TOPLEFT", panelPadding, -listAreaTop - languageOffset)
        scrollFrame:SetPoint("BOTTOMRIGHT", findPanel, "BOTTOMRIGHT", -panelPadding - 22, panelPadding)
    end

    local visibleRows = 0
    for i = 1, maxVisibleRows do
        local row = getglobal("MMMFind_Row" .. i)
        if row and row.dataID then
            visibleRows = visibleRows + 1
        end
    end

    local panelHeight = listAreaTop + languageOffset + (visibleRows * rowHeight) + panelPadding + 4
    findPanel:SetHeight(panelHeight)

    MMMRU_UpdateLanguageButtonStates()
end

local function MMMRU_HookFindSelectorButton(name)
    local btn = getglobal(name)
    if not btn or btn.MMMRU_OnClickHooked then return end

    local originalOnClick = btn:GetScript("OnClick")
    btn:SetScript("OnClick", function()
        if originalOnClick then originalOnClick() end
        MMMRU_RepositionFindPanel()
    end)

    btn.MMMRU_OnClickHooked = true
end

local function MMMRU_HookFindSelectorButtons()
    MMMRU_HookFindSelectorButton("MMMFind_Kalimdor")
    MMMRU_HookFindSelectorButton("MMMFind_EK")
    MMMRU_HookFindSelectorButton("MMMFind_Dungeon")
    MMMRU_HookFindSelectorButton("MMMFind_Raid")
    MMMRU_HookFindSelectorButton("MMMFind_WorldBoss")
end

local function MMMRU_HookFindScrollFrame()
    local scrollFrame = getglobal("MMMFind_Scroll")
    if not scrollFrame or scrollFrame.MMMRU_OnVerticalScrollHooked then return end

    local originalOnVerticalScroll = scrollFrame:GetScript("OnVerticalScroll")
    scrollFrame:SetScript("OnVerticalScroll", function()
        if originalOnVerticalScroll then originalOnVerticalScroll() end
        MMMRU_RepositionFindPanel()
    end)

    scrollFrame.MMMRU_OnVerticalScrollHooked = true
end

local function MMMRU_HookFindPanelUpdate()
    if MMMRU_FindPanelHooked or not UpdateFindPanel then return end

    local originalUpdateFindPanel = UpdateFindPanel
    UpdateFindPanel = function()
        originalUpdateFindPanel()
        MMMRU_RepositionFindPanel()
    end

    MMMRU_FindPanelHooked = true
end

local function MMMRU_CreateLanguageButtons()
    local findPanel = getglobal("ModernMapMarkersFind_Panel")
    if not findPanel then return false end

    if not MMMRU_ShouldShowLanguageButtons() then
        MMMRU_HookFindPanelUpdate()
        MMMRU_HookFindSelectorButtons()
        MMMRU_HookFindScrollFrame()
        MMMRU_RepositionFindPanel()
        return true
    end

    if getglobal("MMMRUFind_English") and getglobal("MMMRUFind_Locale") then
        MMMRU_HookFindPanelUpdate()
        MMMRU_HookFindSelectorButtons()
        MMMRU_HookFindScrollFrame()
        MMMRU_RepositionFindPanel()
        return true
    end

    local panelWidth = MMMRU_GetFindPanelWidth()
    local halfWidth = (panelWidth - MMMRU_GetFindPanelPadding() * 2 - MMMRU_GetFindButtonSpacing()) / 2

    local btnEnglish = MMMRU_CreateLanguageButton("MMMRUFind_English", findPanel, halfWidth, "English")
    local btnLocale = MMMRU_CreateLanguageButton("MMMRUFind_Locale", findPanel, halfWidth, MMMRU_GetLocaleDisplayName())

    btnEnglish:SetScript("OnClick", function()
        MMMRU_EnsureDB()
        ModernMapMakers_Ru.useEnglishNames = true
        MMMRU_ApplyDisplayLanguage()
    end)

    btnLocale:SetScript("OnClick", function()
        MMMRU_EnsureDB()
        ModernMapMakers_Ru.useEnglishNames = false
        MMMRU_ApplyDisplayLanguage()
    end)

    MMMRU_HookFindPanelUpdate()
    MMMRU_HookFindSelectorButtons()
    MMMRU_HookFindScrollFrame()
    MMMRU_RepositionFindPanel()
    return true
end

local function MMMRU_TryInitializeUI()
    MMMRU_EnsureDB()
    local dropdownsReady = MMMRU_UpdateDropdownLabels()

    if MMMRU_CreateLanguageButtons() then
        MMMRU_UpdateFindPanelLabels()
    end

    return dropdownsReady
end

local function MMMRU_HookModernMapMarkersGUI()
    if MMMRU_GUIHooked then return end
    if not ModernMapMarkers_GUI or not ModernMapMarkers_GUI.InitializeWorldMapControls then return end

    local originalInitializeWorldMapControls = ModernMapMarkers_GUI.InitializeWorldMapControls
    ModernMapMarkers_GUI.InitializeWorldMapControls = function()
        originalInitializeWorldMapControls()
        MMMRU_TryInitializeUI()
    end

    MMMRU_GUIHooked = true
end

MMMRU_HookModernMapMarkersGUI()

local MMMRU_InitFrame = CreateFrame("Frame")
MMMRU_InitFrame:RegisterEvent("VARIABLES_LOADED")
MMMRU_InitFrame:SetScript("OnEvent", function()
    MMMRU_HookModernMapMarkersGUI()
    MMMRU_TryInitializeUI()
    this:UnregisterEvent("VARIABLES_LOADED")
end)
