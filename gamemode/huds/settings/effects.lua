local PANEL_FX = {}

local GLOW_CHOICES = {
    [0] = "None",
    [1] = "Projected Texture + Dynamic Light (Highest performance cost)",
    [2] = "Projected Texture (High performance cost)",
    [3] = "Dynamic Light (Low performance cost)",
}

function PANEL_FX:Init()
    self:AddHeader("Effects")
    self:AddCheckBoxRow("Post Processing (Custom effects)", "lambda_postprocess")
    self:AddCheckBoxRow("Gore", "lambda_gore")
    self:AddRow("Physcannon Light", nil, function(row)
        local physcannon_glow = row:Add("DComboBox")
        physcannon_glow:Dock(RIGHT)
        physcannon_glow:SetWide(170)
        physcannon_glow:SetSortItems(false)
        physcannon_glow:SetTextColor(Color(255, 255, 255))
        local selectedGlow = cvars.Number("lambda_physcannon_glow")
        for k = 0, #GLOW_CHOICES do
            physcannon_glow:AddChoice(GLOW_CHOICES[k], k, selectedGlow == k)
        end
        physcannon_glow.OnSelect = function(_, index, value, data)
            physcannon_glow:SetValue(value)
            -- TODO: Refactor me, we have to do this because the cvar might not exist earlier on.
            local physcannon_glow_cvar = GetConVar("lambda_physcannon_glow")
            physcannon_glow_cvar:SetInt(data)
        end

        return physcannon_glow
    end)

    self:AddHeader("Players")
    self:AddCheckBoxRow("Track players", "lambda_track_players", "Show other players through walls when the server allows it")

    self:AddHeader("Vehicle")
    -- Draw player
    self:AddCheckBoxRow("Draw local player", "lambda_vehicle_drawplayer")
end

vgui.Register("LambdaFXPanel", PANEL_FX, "LambdaSettingsList")
