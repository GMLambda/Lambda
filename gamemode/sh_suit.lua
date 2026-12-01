if SERVER then
    AddCSLuaFile()
end

local SUIT_DEVICE_BREATHER = 1 -- 1 << 0
local SUIT_DEVICE_SPRINT = 2 -- 1 << 1

local sv_infinite_aux_power = GetConVar("sv_infinite_aux_power")

local SUIT_SPRINT_DRAIN = 20.0
local SUIT_BREATH_DRAIN = 6.7
local SUIT_CHARGE_RATE = 12.5
local SUIT_CHARGE_DELAY = 1.5
local function DrainSuit(ply, amount)
    local current = ply:GetLambdaSuitPower()
    local res = true
    if ply:GetMoveType() == MOVETYPE_NOCLIP then -- Dont do anything in this case
        return true
    end

    if sv_infinite_aux_power:GetBool() == true then amount = 0 end
    current = current - amount
    if current < 0 then
        current = 0
        res = false
    end

    ply:SetLambdaSuitPower(current)
    return res
end

local function ChargeSuitPower(ply, amount)
    local current = ply:GetLambdaSuitPower() + amount
    if current > 100.0 then current = 100.0 end
    ply:SetLambdaSuitPower(current)
    ply:RemoveSuitDevice(SUIT_DEVICE_BREATHER)
    ply:RemoveSuitDevice(SUIT_DEVICE_SPRINT)
end

local function ShouldChargeSuitPower(ply)
    local sprinting = ply:GetLambdaSprinting()
    local inWater = ply:WaterLevel() >= 3
    local powerDrain = sprinting or inWater --[[ or flashlightOn ]]
    if powerDrain == true then -- Something is draning power.
        return false
    end

    local power = ply:GetLambdaSuitPower()
    if power >= 100.0 then -- Full
        return false
    end

    local curTime = CurTime()
    ply.NextSuitCharge = ply.NextSuitCharge or curTime
    if curTime < ply.NextSuitCharge then return false end
    --DbgPrint("Should Charge")
    return true
end

function GM:UpdateSuit(ply, mv)
    if ply:IsSuitEquipped() == false then return end
    local frameTime = FrameTime()
    -- Check if we should recharge.
    if ShouldChargeSuitPower(ply) == true then
        local amount = SUIT_CHARGE_RATE * frameTime
        ChargeSuitPower(ply, amount)
    else
        local powerLoad = 0
        if ply:GetLambdaSprinting() then
            local pos = ply:GetAbsVelocity()
            if math.abs(pos.x) > 0 or math.abs(pos.y) > 0 then powerLoad = powerLoad + SUIT_SPRINT_DRAIN end
        end

        if ply:IsHeadUnderwater() then
            powerLoad = powerLoad + SUIT_BREATH_DRAIN
            ply:AddSuitDevice(SUIT_DEVICE_BREATHER)
        else
            ply:RemoveSuitDevice(SUIT_DEVICE_BREATHER)
        end

        if powerLoad > 0 then
            ply.NextSuitCharge = CurTime() + SUIT_CHARGE_DELAY
            if DrainSuit(ply, powerLoad * frameTime) == false then
                ply.NextSuitCharge = CurTime() + SUIT_CHARGE_DELAY
                if ply:GetLambdaSprinting() == true then self:PlayerEndSprinting(ply, mv) end
            end
        end
    end
end
