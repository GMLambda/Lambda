include("huds/hud_numeric.lua")
include("huds/hud_suit.lua")
include("huds/hud_pickup.lua")
include("huds/hud_roundinfo.lua")
include("huds/settings/menu.lua")
include("huds/settings/info.lua")
include("huds/settings/player.lua")
include("huds/hud_lambda_vote.lua")
include("huds/settings/list.lua")
include("huds/settings/settings.lua")
include("huds/settings/crosshair.lua")
include("huds/settings/effects.lua")
include("huds/settings/colors.lua")
include("huds/settings/server.lua")
include("huds/hud_hint.lua")
include("huds/hud_crosshair.lua")
include("huds/hud_vote.lua")
include("huds/hud_deathnotice.lua")
include("huds/hud_scoreboard.lua")
include("huds/hud_credits.lua")
include("huds/hud_quickinfo.lua")
include("huds/hud_weaponselection.lua")
--local DbgPrint = GetLogging("HUD")
DEFINE_BASECLASS("gamemode_base")
local IsValid = IsValid

local function AskWeapon(ply, hud, wep)
    if IsValid(wep) and wep.HUDShouldDraw ~= nil then return wep.HUDShouldDraw(wep, name) end
end

local hidehud = GetConVar("hidehud") or CreateConVar("hidehud", "0", 0, "Hides the HUD")

local function IsHUDHidden(ply)
    return hidehud:GetBool() == true or ply:GetNW2Bool("LambdaHideHUD", false) == true
end
local MenuCookieStr = "LambdaMenuOpened"
local NextMenuHint = SysTime()
local MenuHintInitialDelay = 5
local MenuHintDelay = 120

function GM:HUDInit(reloaded)
    if reloaded == true and IsValid(self.HUDSuit) then
        self.HUDSuit:Remove()
    end

    if reloaded == true and IsValid(self.HUDRoundInfo) then
        self.HUDRoundInfo:Remove()
    end

    if reloaded == true and IsValid(self.HUDQuickInfo) then
        self.HUDQuickInfo:Remove()
    end

    if not IsValid(self.HUDSuit) then
        self.HUDSuit = vgui.Create("HudSuit")
    end

    if not IsValid(self.HUDRoundInfo) then
        self.HUDRoundInfo = vgui.Create("HUDRoundInfo")
    end

    if lambda_crosshair:GetInt() == 1 and not IsValid(self.HUDQuickInfo) then
        self.HUDQuickInfo = vgui.Create("LQuickInfo")
    end

    -- We call this due to resolution changes.
    self:DeathNoticeHUDInit(reloaded)

    -- Setup a cookie for F1 menu notification if the player has not yet opened it
    local function MenuNotify()
        if cookie.GetNumber(MenuCookieStr, 0) ~= 0 then return end
        if SysTime() < NextMenuHint then return end
        local ply = LocalPlayer()

        if not IsValid(ply) or ply:Alive() == false then
            -- When clients initially spawn use a smaller delay.
            NextMenuHint = SysTime() + MenuHintInitialDelay

            return
        end

        local keyBind = input.LookupBinding("gm_showhelp")
        if keyBind == nil or keyBind == "no value" then
            keyBind = "UNBOUND:gm_showhelp"
        end

        self:AddHint("Press <" .. keyBind .. "> to open gamemode settings menu", 10, LocalPlayer())
        NextMenuHint = SysTime() + MenuHintDelay
    end

    timer.Create("LambdaMenuNotify", 1, 0, MenuNotify)
end

function GM:HUDTick()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- FIXME: Show the hud only when in color customization.
    local hideHud = false
    local wep = ply:GetActiveWeapon()
    local CHudHealth = (not wep:IsValid() or AskWeapon(ply, "CHudHealth", wep) ~= false) and hook.Call("HUDShouldDraw", nil, "CHudHealth") ~= false and not hideHud
    local CHudBattery = (not wep:IsValid() or AskWeapon(ply, "CHudBattery", wep) ~= false) and hook.Call("HUDShouldDraw", nil, "CHudBattery") ~= false and not hideHud
    local CHudSecondaryAmmo = (wep:IsValid() and AskWeapon(ply, "CHudSecondaryAmmo", wep) ~= false) and hook.Call("HUDShouldDraw", nil, "CHudSecondaryAmmo") ~= false and not hideHud
    local drawHud = ply:IsSuitEquipped() and ply:Alive() and IsHUDHidden(ply) == false and ply:GetViewEntity() == ply

    if IsValid(self.HUDSuit) then
        local vehicle = ply:GetVehicle()
        local suit = self.HUDSuit
        suit.HUDHealth:SetVisible(CHudHealth and drawHud)
        suit.HUDArmor:SetVisible(CHudBattery and drawHud)
        suit.HUDAux:SetVisible(CHudBattery and drawHud)
        suit.HUDAmmo:SetVisible(CHudSecondaryAmmo and IsValid(wep) or IsValid(vehicle) and drawHud)
        suit:SetVisible(drawHud)
    end
end

function GM:HUDShouldDraw(hudName)
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if IsHUDHidden(ply) then return false end

    if hudName == "CHudCrosshair" then
        local wep = ply:GetActiveWeapon()
        if lambda_crosshair:GetInt() == 2 then return false end
        if self:ShouldDrawCrosshair() == false or not wep and wep.DoDrawCrosshair == nil then return false end
    elseif hudName == "CHudGeiger" then
        if not ply:IsSuitEquipped() then return false end
    elseif hudName == "CHudBattery" then
        return false
    elseif hudName == "CHudHealth" or hudName == "CHudAmmo" or hudName == "CHudSecondaryAmmo" then
        return false
    elseif hudName == "CHudDamageIndicator" then
        -- We include the lifetime because theres some weird thing going with the damage indicator.
        if ply:Alive() == false or ply:GetLifeTime() < 1.0 then return false end
    elseif hudName == "CHudHistoryResource" then
        return false
    elseif hudName == "CHudSquadStatus" then
        -- TODO: Reimplement me.
        return false
    elseif hudName == "CHUDQuickInfo" then
        -- We make our own.
        return false
    elseif hudName == "CHudSuitPower" then
        -- We have our own AUX power display.
        return false
    elseif hudName == "CHudWeaponSelection" then
        return false
    end

    return true
end

local cl_drawhud = GetConVar("cl_drawhud")

function GM:HUDPaint()
    if cl_drawhud:GetBool() == false then return end
    local localPly = LocalPlayer()
    if IsValid(localPly) and localPly:GetNW2Bool("LambdaHideHUD", false) == true then return end
    hook.Run("HUDDrawPickupHistory")
    hook.Run("HUDDrawHintHistory")
    hook.Run("DrawDeathNotice", 0.85, 0.04)
    hook.Run("DrawTauntsMenu")
    hook.Run("DrawMetrics")
    hook.Run("DrawWeaponSelectionMenu")

    local chcVar = lambda_crosshair:GetInt()

    if chcVar == 2 and self:ShouldDrawCrosshair() == true then
        if IsValid(self.HUDQuickInfo) then self.HUDQuickInfo:Remove() end
        hook.Run("DrawDynamicCrosshair")
    elseif chcVar == 1 and self:ShouldDrawCrosshair() == true then
        if not IsValid(self.HUDQuickInfo) then
            self.HUDQuickInfo = vgui.Create("LQuickInfo")
        end
    else
        if IsValid(self.HUDQuickInfo) then self.HUDQuickInfo:Remove() end
    end
end

function GM:SetRoundDisplayInfo(infoType, params)
    if not IsValid(self.HUDRoundInfo) then
        self.HUDRoundInfo = vgui.Create("HUDRoundInfo")
    end

    self.HUDRoundInfo:SetVisible(true)
    self.HUDRoundInfo:SetDisplayInfo(infoType, params)
end