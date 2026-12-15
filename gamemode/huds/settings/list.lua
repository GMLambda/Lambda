DEFINE_BASECLASS("DScrollPanel")
local PANEL = {}
local colLABEL = Color(255, 255, 255, 255)
local colHEADER = Color(255, 255, 255, 220)
local colHEADERLINE = Color(255, 147, 30, 190)
local ROW_HEIGHT = 24

local TOOLTIP = {}

function TOOLTIP:PositionTooltip()
    if not IsValid(self.TargetPanel) then
        self:Close()
        return
    end

    self:InvalidateLayout(true)
    local x, y = input.GetCursorPos()
    local w, h = self:GetSize()
    self:SetPos(math.Clamp(x + 12, 0, ScrW() - w), math.Clamp(y + 20, 0, ScrH() - h))
end

vgui.Register("LambdaSettingTooltip", TOOLTIP, "DTooltip")

function PANEL:Init()
    self:Dock(FILL)
    self.LayoutItems = {}
    self.NextY = 0
end

function PANEL:ClearItems()
    self:Clear()
    self.LayoutItems = {}
    self.NextY = 0
end

function PANEL:AddLayoutPanel(pnl, height, margin, top)
    pnl:SetPos(margin, self.NextY + top)
    pnl:SetTall(height)
    self.NextY = self.NextY + top + height
    table.insert(self.LayoutItems, {
        Panel = pnl,
        Margin = margin
    })
    self:InvalidateLayout()

    return pnl
end

function PANEL:AddHeader(name)
    local header = self:Add("DLabel")
    header:SetFont("DermaDefaultBold")
    header:SetTextColor(colHEADER)
    header:SetText(string.upper(name))
    header.Paint = function(pnl, w, h)
        surface.SetDrawColor(colHEADERLINE)
        surface.DrawLine(0, h - 1, w, h - 1)
    end
    self:AddLayoutPanel(header, 20, 4, 8)
    self.NextY = self.NextY + 2

    return header
end

function PANEL:AddRow(text, tooltip, buildControls)
    local row = self:Add("DPanel")
    row:SetPaintBackground(false)
    row:DockPadding(4, 2, 4, 2)
    self:AddLayoutPanel(row, ROW_HEIGHT, 0, 0)

    if tooltip ~= nil then
        row:SetTooltip(tooltip)
        row:SetTooltipPanelOverride("LambdaSettingTooltip")
    end

    local control = buildControls(row)

    local lbl = row:Add("DLabel")
    lbl:Dock(FILL)
    lbl:SetFont("DermaDefault")
    lbl:SetTextColor(colLABEL)
    lbl:SetText(text)
    lbl:SetContentAlignment(4)
    lbl:SetMouseInputEnabled(true)

    if tooltip ~= nil then
        lbl:SetTooltip(tooltip)
        lbl:SetTooltipPanelOverride("LambdaSettingTooltip")
    end

    return row, control
end

function PANEL:AddCheckBoxRow(text, cvarName, tooltip)
    return self:AddRow(text, tooltip, function(row)
        local check = row:Add("DCheckBox")
        check:Dock(RIGHT)
        check:DockMargin(0, 3, 0, 3)
        check:SetWide(15)
        check:SetConVar(cvarName)
        check:SetValue(cvars.Number(cvarName))

        return check
    end)
end

function PANEL:AddSliderRow(text, min, max, cvar, onChange, tooltip)
    return self:AddRow(text, tooltip, function(row)
        local number = row:Add("DNumberWang")
        number:Dock(RIGHT)
        number:SetWide(40)
        number:SetMinMax(min, max)
        number:SetDecimals(0)
        number:SetValue(cvar:GetInt())

        local slider = row:Add("DNumSlider")
        slider:Dock(RIGHT)
        slider:DockMargin(0, 0, 4, 0)
        slider:SetWide(150)
        slider.Label:SetVisible(false)
        slider.TextArea:SetVisible(false)
        slider:SetMin(min)
        slider:SetMax(max)
        slider:SetDecimals(0)
        slider:SetValue(cvar:GetInt())

        slider.OnValueChanged = function(_, val)
            val = math.Round(tonumber(val) or 0)
            cvar:SetInt(val)
            number:SetValue(val)
            if onChange ~= nil then
                onChange()
            end
        end

        number.OnValueChanged = function(_, val)
            slider:SetValue(tonumber(val) or 0)
        end

        return slider
    end)
end

function PANEL:PerformLayout(w, h)
    BaseClass.PerformLayout(self, w, h)
    local wide = self:GetCanvas():GetWide()
    for _, item in ipairs(self.LayoutItems or {}) do
        item.Panel:SetWide(wide - item.Margin * 2)
    end
end

vgui.Register("LambdaSettingsList", PANEL, "DScrollPanel")
