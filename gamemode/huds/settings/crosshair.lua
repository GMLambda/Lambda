local PANEL_CROSSHAIR = {}
local CROSSHAIR_STYLE_LAMBDA = 2
local CROSSHAIR_STYLES = {
    [0] = "Garry's Mod Default",
    [1] = "Half-Life 2",
    [2] = "Lambda"
}
local PREVIEW_SIZE = 128
local colWHITE = Color(255, 255, 255)
local bgColor = Color(0, 0, 0, 255)

function PANEL_CROSSHAIR:Init()
    self:BuildContents(GetConVar("lambda_crosshair"):GetInt())
end

function PANEL_CROSSHAIR:BuildContents(chVar)
    self:ClearItems()

    self:AddHeader("Style")
    self:AddRow("Crosshair style", nil, function(row)
        local chSelect = row:Add("DComboBox")
        chSelect:Dock(RIGHT)
        chSelect:SetWide(150)
        chSelect:SetTextColor(colWHITE)
        chSelect:SetSortItems(false)
        for k = 0, #CROSSHAIR_STYLES do
            chSelect:AddChoice(CROSSHAIR_STYLES[k], k, chVar == k)
        end

        chSelect.OnSelect = function(_, index, text, data)
            lambda_crosshair:SetInt(data)
            timer.Simple(0, function()
                if IsValid(self) then
                    self:BuildContents(data)
                end
            end)
        end

        return chSelect
    end)

    if chVar ~= CROSSHAIR_STYLE_LAMBDA then return end

    local chPreview

    local function UpdateCrosshairPreview()
        if IsValid(chPreview) then
            chPreview:SetMaterial(GAMEMODE:GetCrosshairMaterial(PREVIEW_SIZE, PREVIEW_SIZE, bgColor), true)
        end
    end

    self:AddHeader("Appearance")
    self:AddSliderRow("Size", 0, 128, lambda_crosshair_size, UpdateCrosshairPreview)
    self:AddSliderRow("Width", 0, 64, lambda_crosshair_width, UpdateCrosshairPreview)
    self:AddSliderRow("Space", 0, 24, lambda_crosshair_space, UpdateCrosshairPreview)
    self:AddRow("Color", nil, function(row)
        local crosshairColor = GAMEMODE:GetCrosshairColor()
        for _, channel in ipairs({"b", "g", "r"}) do
            local numChannel = row:Add("DNumberWang")
            numChannel:Dock(RIGHT)
            numChannel:SetWide(40)
            numChannel:SetMin(0)
            numChannel:SetMax(255)
            numChannel:SetDecimals(0)
            numChannel:SetValue(crosshairColor[channel])

            numChannel.OnValueChanged = function(_, val)
                local color = GAMEMODE:GetCrosshairColor()
                color[channel] = math.Clamp(tonumber(val) or 0, 0, 255)
                GAMEMODE:SetCrosshairColor(color)
                UpdateCrosshairPreview()
            end

            local labelChannel = row:Add("DLabel")
            labelChannel:Dock(RIGHT)
            labelChannel:DockMargin(8, 0, 4, 0)
            labelChannel:SetWide(8)
            labelChannel:SetText(string.upper(channel))
            labelChannel:SetContentAlignment(6)
        end
    end)
    self:AddCheckBoxRow("Adaptive colors", "lambda_crosshair_adaptive")
    self:AddCheckBoxRow("Dynamic", "lambda_crosshair_dynamic")

    self:AddHeader("Preview")
    local previewContainer = self:Add("DPanel")
    previewContainer:SetPaintBackground(false)
    self:AddLayoutPanel(previewContainer, PREVIEW_SIZE + 8, 0, 0)

    chPreview = previewContainer:Add("DImage")
    chPreview:SetSize(PREVIEW_SIZE, PREVIEW_SIZE)
    chPreview:SetMaterial(GAMEMODE:GetCrosshairMaterial(PREVIEW_SIZE, PREVIEW_SIZE, bgColor), true)
    chPreview:SetPaintBorderEnabled(true)
    local actualPaint = chPreview.Paint

    chPreview.Paint = function()
        chPreview:SetMaterial(GAMEMODE:GetCrosshairMaterial(PREVIEW_SIZE, PREVIEW_SIZE, bgColor), true)
        actualPaint(chPreview)
    end

    previewContainer.PerformLayout = function(pnl, w, h)
        chPreview:SetPos((w - PREVIEW_SIZE) / 2, 4)
    end
end

vgui.Register("LambdaCrosshairPanel", PANEL_CROSSHAIR, "LambdaSettingsList")
