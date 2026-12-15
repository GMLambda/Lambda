local PANEL = {}
local colWHITE = Color(255, 255, 255, 195)
local DEFAULT_GROUP = "Misc"
local GROUP_ORDER = {"Game", "Movement", "Players", "Vehicles", "Respawn & Checkpoints", "Map & Round", "Items & Weapons", "Deathmatch", "Misc"}
Derma_Install_Convar_Functions(PANEL)

local function IsDefaultValue(setting, value)
    local default = setting.CVar:GetDefault()
    if setting.Type == "bool" then return tobool(value) == tobool(default) end
    if setting.Type == "int" or setting.Type == "float" then return tonumber(value) == tonumber(default) end

    return tostring(value) == default
end

local function GetSortedChoiceKeys(choices)
    local keys = table.GetKeys(choices)
    table.sort(keys, function(a, b) return tonumber(a) < tonumber(b) end)

    return keys
end

-- This is in dire need of a rewrite but we'll leave it for now
function PANEL:Init()
    self.Settings = {}
    local availableSettings = GAMEMODE:GetSettingsTable() or {}
    local groups = {}
    local groupOrder = table.Copy(GROUP_ORDER)

    for id, setting in pairs(availableSettings) do
        if setting.Category ~= "SERVER" then continue end
        local groupName = setting.Group or DEFAULT_GROUP
        if groups[groupName] == nil then
            groups[groupName] = {}
            if not table.HasValue(groupOrder, groupName) then
                table.insert(groupOrder, groupName)
            end
        end
        table.insert(groups[groupName], {
            Id = id,
            Setting = setting,
            Name = language.GetPhrase(setting.NiceName or id)
        })
    end

    for _, groupName in ipairs(groupOrder) do
        local entries = groups[groupName]
        if entries == nil then continue end
        table.sort(entries, function(a, b) return a.Name < b.Name end)
        self:AddHeader(groupName)

        for _, entry in ipairs(entries) do
            self:AddSettingRow(entry.Id, entry.Setting)
        end
    end
end

function PANEL:OnClose()
    self.Settings = {}
end

function PANEL:AddSettingRow(id, setting)
    local _, control = self:AddRow(setting.NiceName or id, setting.Description, function(row)
        local pnl
        if setting.Extra ~= nil and setting.Extra.Type == "combo" then
            pnl = self:AddComboOption(row, id, setting)
        elseif setting.Type == "bool" then
            pnl = self:AddCheckOption(row, id, setting)
        else
            pnl = self:AddNumberOption(row, id, setting)
        end

        local revert = row:Add("DImageButton")
        revert:Dock(RIGHT)
        revert:DockMargin(0, 2, 6, 2)
        revert:SetWide(16)
        revert:SetImage("icon16/arrow_undo.png")
        revert:SetTooltip("Revert setting")
        revert:SetTooltipPanelOverride("LambdaSettingTooltip")
        revert:SetVisible(not IsDefaultValue(setting, setting:GetValue()))
        revert.DoClick = function()
            pnl:RevertToDefault()
        end
        pnl.Revert = revert

        return pnl
    end)

    self.Settings[id] = control
end

function PANEL:OnSettingChanged(control, id, setting, value)
    GAMEMODE:ChangeAdminConfiguration(id, tostring(value))
    if IsValid(control.Revert) then
        control.Revert:SetVisible(not IsDefaultValue(setting, value))
        control.Revert:GetParent():InvalidateLayout()
    end
end

function PANEL:AddNumberOption(row, id, setting)
    local pnl = row:Add("DNumberWang")
    pnl:Dock(RIGHT)
    pnl:SetWide(60)
    pnl:SetCursorColor(colWHITE)
    local minVal = 0
    local maxValue = 0xFFFFFFFF

    if setting.Clamp ~= nil then
        if setting.Clamp.Min ~= nil then
            minVal = setting.Clamp.Min
        end

        if setting.Clamp.Max ~= nil then
            maxValue = setting.Clamp.Max
        end
    end

    pnl:SetMinMax(minVal, maxValue)
    if setting.Type == "float" then
        pnl:SetDecimals(2)
    end
    pnl:SetValue(setting:GetValue())

    pnl.OnValueChanged = function(this, v)
        self:OnSettingChanged(this, id, setting, v)
    end

    pnl.RevertToDefault = function(this)
        this:SetValue(tonumber(setting.CVar:GetDefault()))
    end

    return pnl
end

function PANEL:AddComboOption(row, id, setting)
    local pnl = row:Add("DComboBox")
    pnl:Dock(RIGHT)
    pnl:SetWide(120)
    pnl:SetTextColor(colWHITE)
    pnl:SetSortItems(false)
    local keys = GetSortedChoiceKeys(setting.Extra.Choices)
    local current = tostring(setting:GetValue())

    for _, k in ipairs(keys) do
        pnl:AddChoice(setting.Extra.Choices[k], k, current == tostring(k))
    end

    pnl.OnSelect = function(this, index, value, data)
        self:OnSettingChanged(this, id, setting, data)
    end

    pnl.RevertToDefault = function(this)
        local default = setting.CVar:GetDefault()
        for index, k in ipairs(keys) do
            if tostring(k) == default then
                this:ChooseOptionID(index)
                break
            end
        end
    end

    return pnl
end

function PANEL:AddCheckOption(row, id, setting)
    local pnl = row:Add("DCheckBox")
    pnl:Dock(RIGHT)
    pnl:DockMargin(0, 3, 0, 3)
    pnl:SetWide(15)
    pnl:SetValue(setting:GetValue())

    pnl.OnChange = function(this, val)
        self:OnSettingChanged(this, id, setting, val and "1" or "0")
    end

    pnl.RevertToDefault = function(this)
        this:SetValue(tobool(setting.CVar:GetDefault()))
    end

    return pnl
end

vgui.Register("LambdaAdminPanel", PANEL, "LambdaSettingsList")
