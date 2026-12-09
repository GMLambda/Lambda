--https://developer.valvesoftware.com/wiki/Player_speedmod
local DbgPrint = GetLogging("Trigger")
ENT.Base = "base_point"
ENT.Type = "point"

local SF_SPEED_MOD_SUPPRESS_WEAPONS = 1
local SF_SPEED_MOD_SUPPRESS_HUD = 2
local SF_SPEED_MOD_SUPPRESS_JUMP = 4
local SF_SPEED_MOD_SUPPRESS_DUCK = 8
local SF_SPEED_MOD_SUPPRESS_USE = 16
local SF_SPEED_MOD_SUPPRESS_SPEED = 32
local SF_SPEED_MOD_SUPPRESS_ATTACK = 64
local SF_SPEED_MOD_SUPPRESS_ZOOM = 128

function ENT:Initialize()
    DbgPrint("player_speedmod:Initialize")
end

function ENT:KeyValue(key, val)
    if key:iequals("multiplayer") then
        self.Multiplayer = tobool(val)
    end
end

function ENT:GetDisabledButtonMask()
    local mask = 0

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_JUMP) then
        mask = bit.bor(mask, IN_JUMP)
    end

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_DUCK) then
        mask = bit.bor(mask, IN_DUCK)
    end

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_USE) then
        mask = bit.bor(mask, IN_USE)
    end

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_SPEED) then
        mask = bit.bor(mask, IN_SPEED)
    end

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_ATTACK) then
        mask = bit.bor(mask, IN_ATTACK, IN_ATTACK2)
    end

    if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_ZOOM) then
        mask = bit.bor(mask, IN_ZOOM)
    end

    return mask
end

function ENT:GetTargetPlayers(activator)
    if self.Multiplayer == true then return util.GetAllPlayers() end
    if IsValid(activator) and activator:IsPlayer() then return {activator} end

    if game.SinglePlayer() then
        local ply = Entity(1)
        if IsValid(ply) then return {ply} end
    end

    return {}
end

function ENT:ModifyPlayerSpeed(ply, speed)
    local mask = self:GetDisabledButtonMask()
    local disabled = ply:GetNW2Int("LambdaDisabledButtons", 0)

    if speed ~= 1 then
        if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_WEAPONS) then
            local wep = ply:GetActiveWeapon()

            if IsValid(wep) then
                ply.LambdaSpeedModLastWeapon = wep

                if wep.Holster ~= nil then
                    wep:Holster(NULL)
                end

                ply:SetActiveWeapon(NULL)
            end

            ply:DrawViewModel(false)
        end

        if ply:FlashlightIsOn() then
            ply:Flashlight(false)
        end

        ply:AllowFlashlight(false)
        ply:SetNW2Int("LambdaDisabledButtons", bit.bor(disabled, mask))

        if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_HUD) then
            ply:SetNW2Bool("LambdaHideHUD", true)
        end
    else
        if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_WEAPONS) then
            local wep = ply.LambdaSpeedModLastWeapon

            if not IsValid(ply:GetActiveWeapon()) and IsValid(wep) and wep:GetOwner() == ply then
                ply:SelectWeapon(wep:GetClass())
            end

            ply.LambdaSpeedModLastWeapon = nil
            ply:DrawViewModel(true)
        end

        ply:AllowFlashlight(true)
        ply:SetNW2Int("LambdaDisabledButtons", bit.band(disabled, bit.bnot(mask)))

        if self:HasSpawnFlags(SF_SPEED_MOD_SUPPRESS_HUD) then
            ply:SetNW2Bool("LambdaHideHUD", false)
        end
    end

    ply:SetLaggedMovementValue(speed)
end

function ENT:AcceptInput(inputName, activator, called, data)
    DbgPrint("player_speedmod:AcceptInput(" .. tostring(inputName) .. ", " .. tostring(activator) .. ", " .. tostring(called) .. ", " .. tostring(data) .. ")")

    if inputName == "ModifySpeed" then
        local speed = tonumber(data) or 1

        for _, ply in ipairs(self:GetTargetPlayers(activator)) do
            self:ModifyPlayerSpeed(ply, speed)
        end

        return true
    else
        DbgPrint("Unhandled input: " .. tostring(inputName))
    end

    return false
end
