local COLOR_PANEL_W = 280
local COLOR_PANEL_H = 206
local PANEL_COLOR = {}

local function vecStringToColor(str)
    local color = string.Explode(" ", str)
    local r = tonumber(color[1] or 0)
    local g = tonumber(color[2] or 0)
    local b = tonumber(color[3] or 0)
    return Color(r * 255, g * 255, b * 255)
end

function PANEL_COLOR:Init()
    local colOptions = {
        ["ply"] = "Player",
        ["wep"] = "Weapon",
        ["hudBG"] = "HUD Background",
        ["hudTXT"] = "HUD Text"
    }
    local colOrder = {
        "ply",
        "wep",
        "hudBG",
        "hudTXT"
    }

    local colTabs = {}
    local colMixers = {}
    local revertBts = {}

    local function strColorToVector(str)
        local color = string.Explode(" ", str)

        return Color(color[1], color[2], color[3])
    end

    local function retrieveColor(k)
        if k == "hudBG" then
            return strColorToVector(lambda_hud_bg_color:GetString())
        else
            return strColorToVector(lambda_hud_text_color:GetString())
        end
    end

    local function retrieveVec(k)
        if k == "ply" then
            return LocalPlayer():GetPlayerColor()
        else
            return LocalPlayer():GetWeaponColor()
        end
    end

    local colSheet = self:Add("DPropertySheet")
    colSheet:Dock(FILL)

    for _, colName in pairs(colOrder) do
        local k = colName
        local v = colOptions[k]

        local colTab = vgui.Create("DPanel", colSheet)
        colTab:SetPaintBackground(false)
        colTabs[k] = colTab

        local colMixer = vgui.Create("DColorMixer", colTab)
        colMixer:SetPos(0, 0)
        colMixer:SetSize(COLOR_PANEL_W, COLOR_PANEL_H)
        colMixer:SetAlphaBar(false)
        colMixer:SetPalette(false)
        colMixers[k] = colMixer

        local colReset = vgui.Create("DImageButton", colTab)
        colReset:SetPos(COLOR_PANEL_W - 50, 72)
        colReset:SetSize(16, 16)
        colReset:SetImage("icon16/arrow_undo.png")
        colReset:SetTooltip("Revert color to default")
        revertBts[k] = colReset

        colSheet:AddSheet(string.upper(v), colTab)
    end

    for k, v in pairs(colMixers) do
        if k == "hudTXT" or k == "hudBG" then
            v:SetColor(retrieveColor(k))
        else
            v:SetVector(retrieveVec(k))
        end

        v.ValueChanged = function()
            if k == "hudTXT" or k == "hudBG" then
                self:UpdateSettings(k, v:GetColor())
            else
                self:UpdateSettings(k, v:GetVector())
            end
        end
    end

    for k, v in pairs(revertBts) do
        v.DoClick = function()
            local col
            if k == "hudTXT" then
                lambda_hud_text_color:Revert()
                col = strColorToVector(lambda_hud_text_color:GetString())
            elseif k == "hudBG" then
                lambda_hud_bg_color:Revert()
                col = strColorToVector(lambda_hud_bg_color:GetString())
            elseif k == "wep" then
                lambda_weapon_color:Revert()
                col = vecStringToColor(lambda_weapon_color:GetString())
            elseif k == "ply" then
                lambda_player_color:Revert()
                col = vecStringToColor(lambda_player_color:GetString())
            end
            colMixers[k]:SetColor(col)
            if k == "ply" or k == "wep" then
                col = Vector(col.r / 255, col.g / 255, col.b / 255)
            end
            self:UpdateSettings(k, col)
        end
    end
end

function PANEL_COLOR:UpdateSettings(val, color)
    if val == "ply" then
        LocalPlayer():SetPlayerColor(color)
        lambda_player_color:SetString(util.TypeToString(color))
    elseif val == "wep" then
        LocalPlayer():SetWeaponColor(color)
        lambda_weapon_color:SetString(util.TypeToString(color))
    elseif val == "hudBG" then
        lambda_hud_bg_color:SetString(string.FromColor(color))
    elseif val == "hudTXT" then
        lambda_hud_text_color:SetString(string.FromColor(color))
    end

    net.Start("LambdaPlayerSettingsChanged")
    net.SendToServer()
end

vgui.Register("LambdaColorPanel", PANEL_COLOR, "DPanel")
