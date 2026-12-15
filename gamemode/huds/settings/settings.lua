local PANEL = {}

function PANEL:Init()
    local sheetSettings = self:Add("DPropertySheet")
    sheetSettings:Dock(FILL)
    sheetSettings:SetSize(375 - 10, H)

    local PanelCrosshair = sheetSettings:Add("LambdaCrosshairPanel")
    sheetSettings:AddSheet("CROSSHAIR", PanelCrosshair)
    local PanelPostFx = sheetSettings:Add("LambdaFXPanel")
    sheetSettings:AddSheet("RENDERING", PanelPostFx)
    local PanelColor = sheetSettings:Add("LambdaColorPanel")
    PanelColor:SetPaintBackground(false)
    sheetSettings:AddSheet("COLORS", PanelColor)

    if LocalPlayer():IsAdmin() or LocalPlayer():IsSuperAdmin() then
        local PanelAdmin = sheetSettings:Add("LambdaAdminPanel")
        local adminSheet = sheetSettings:AddSheet("SERVER", PanelAdmin)
        adminSheet.Tab:SetTextColor(Color(245, 10, 0, 200))
    end
end

vgui.Register("LambdaSettingsPanel", PANEL, "DPanel")
