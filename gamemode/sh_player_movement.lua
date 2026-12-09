if SERVER then
    AddCSLuaFile()
end

local DbgPrint = GetLogging("Player")
local CurTime = CurTime
local Vector = Vector
local IsValid = IsValid
local bit_band = bit.band
local bit_bnot = bit.bnot
local math_Clamp = math.Clamp
local SUIT_DEVICE_SPRINT = 2

MOVEMENT_STYLE_HL2 = 0
MOVEMENT_STYLE_GMOD = 1

local JUMP_POWER = {
    [MOVEMENT_STYLE_HL2] = 160,
    [MOVEMENT_STYLE_GMOD] = 200
}

local HL2_DUCK_JUMP_TIME = 0.51
local HL2_UNDUCK_JUMP_EPSILON = 0.1

local function SimpleSpline(value)
    local valueSquared = value * value
    return (3 * valueSquared) - (2 * valueSquared * value)
end

local function IsHullClear(ply, pos, mins, maxs)
    local tr = util.TraceHull({
        start = pos,
        endpos = pos,
        mins = mins,
        maxs = maxs,
        mask = MASK_PLAYERSOLID,
        collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
        filter = ply
    })

    return tr.StartSolid ~= true
end

local function GetDuckHullDelta(ply)
    local mins, maxs = ply:GetHull()
    local duckMins, duckMaxs = ply:GetHullDuck()

    return (maxs.z - mins.z) - (duckMaxs.z - duckMins.z)
end

local function GetUnDuckJumpRaise(ply, origin)
    local mins, maxs = ply:GetHull()
    local duckMins, duckMaxs = ply:GetHullDuck()
    local delta = GetDuckHullDelta(ply)
    local floorTrace = util.TraceHull({
        start = origin,
        endpos = origin - Vector(0, 0, delta),
        mins = duckMins,
        maxs = duckMaxs,
        mask = MASK_PLAYERSOLID,
        collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
        filter = ply
    })

    if floorTrace.StartSolid or floorTrace.Fraction >= 1 then return nil end
    local raise = (delta * (1 - floorTrace.Fraction)) + HL2_UNDUCK_JUMP_EPSILON
    local raisedOrigin = origin + Vector(0, 0, raise)
    local standTrace = util.TraceHull({
        start = raisedOrigin,
        endpos = raisedOrigin - Vector(0, 0, delta),
        mins = mins,
        maxs = maxs,
        mask = MASK_PLAYERSOLID,
        collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
        filter = ply
    })

    if standTrace.StartSolid or standTrace.Fraction < 1 then return nil end
    if IsHullClear(ply, raisedOrigin, duckMins, duckMaxs) == false then return nil end
    if IsHullClear(ply, raisedOrigin - Vector(0, 0, delta), mins, maxs) == false then return nil end
    return raise
end

function GM:GetMovementStyle()
    return self:GetSetting("movement_style", MOVEMENT_STYLE_HL2)
end

function GM:OnPlayerJump(ply, speed)
    if self:GetMovementStyle() ~= MOVEMENT_STYLE_HL2 then return end
    local plyTab = ply:GetTable()
    local curTime = CurTime()
    plyTab.DuckJumpStart = curTime
    plyTab.DuckJumpEnd = curTime + HL2_DUCK_JUMP_TIME
end

function GM:PlayerMovementSetupMove(ply, mv, cmd)
    local plyTab = ply:GetTable()
    local style = self:GetMovementStyle()
    if plyTab.AppliedMovementStyle ~= style then
        plyTab.AppliedMovementStyle = style
        ply:SetJumpPower(JUMP_POWER[style] or JUMP_POWER[MOVEMENT_STYLE_HL2])
    end

    if style ~= MOVEMENT_STYLE_HL2 then return end
    if cmd:KeyDown(IN_DUCK) then return end
    if ply:OnGround() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return end

    if ply:Crouching() then
        local origin = mv:GetOrigin()
        local raise
        if mv:GetVelocity().z <= 0 then
            raise = GetUnDuckJumpRaise(ply, origin)
        end

        if raise == nil then
            mv:AddKey(IN_DUCK)
            return
        end

        mv:SetOrigin(origin + Vector(0, 0, raise))
        plyTab.DuckJumpEyeTime = CurTime()
        plyTab.DuckJumpEyeDelta = raise
        return
    end

    local duckJumpStart = plyTab.DuckJumpStart
    if duckJumpStart == nil then return end
    local curTime = CurTime()
    if curTime >= duckJumpStart and curTime < plyTab.DuckJumpEnd then
        local duckMins, duckMaxs = ply:GetHullDuck()
        local tuckedOrigin = mv:GetOrigin() + Vector(0, 0, GetDuckHullDelta(ply))
        if IsHullClear(ply, tuckedOrigin, duckMins, duckMaxs) then
            mv:AddKey(IN_DUCK)
        end
    end
end

function GM:PlayerMovementFinishMove(ply, mv)
    local plyTab = ply:GetTable()
    local eyeTime = plyTab.DuckJumpEyeTime
    if eyeTime == nil then return end
    local fraction = (CurTime() - eyeTime) / math.max(ply:GetUnDuckSpeed(), 0.01)
    if fraction >= 1 or ply:Crouching() then
        plyTab.DuckJumpEyeTime = nil
        return
    end

    local viewOffset = ply:GetViewOffset()
    viewOffset.z = viewOffset.z - (plyTab.DuckJumpEyeDelta * SimpleSpline(1 - fraction))
    ply:SetCurrentViewOffset(viewOffset)
end

local function PlayerHasSuitEnergy(ply)
    return ply:GetLambdaSuitPower() > 0
end

local function PlayerAllowSprinting(ply)
    if ply:IsSuitEquipped() == false then return false end
    if ply:WaterLevel() > 1 then return false end
    if ply:InVehicle() == true then return false end
    if ply:KeyDown(IN_DUCK) then return false end
    return true
end

local function CanPlaySound(ply)
    if not CLIENT and game.MaxPlayers() > 1 then return false end
    if IsFirstTimePredicted() then return true end
    return false
end

function GM:PlayerRejectSprinting(ply, mv)
    if CanPlaySound(ply) then util.EmitSoundScript(ply, "HL2Player.SprintNoPower", CHAN_ITEM) end
end

function GM:PlayerStartSprinting(ply, mv)
    --DbgPrint("PlayerStartSprinting: " .. tostring(ply))
    ply:AddSuitDevice(SUIT_DEVICE_SPRINT)
    ply:SetRunSpeed(self:GetSetting("sprintspeed")) -- TODO: Put this in a convar.
    ply:SetWalkSpeed(self:GetSetting("normspeed"))
    ply:SetMaxSpeed(self:GetSetting("sprintspeed"))
    ply:SetLambdaSprinting(true)
    local suitPower = ply:GetLambdaSuitPower()
    if CanPlaySound(ply) and suitPower > 0 then util.EmitSoundScript(ply, "HL2Player.SprintStart", CHAN_ITEM) end
    --DbgPrint("Sprint State: " .. tostring(ply:GetLambdaSprinting()))
end

function GM:PlayerEndSprinting(ply, mv)
    --DbgPrint("PlayerEndSprinting: " .. tostring(ply) )
    ply:RemoveSuitDevice(SUIT_DEVICE_SPRINT)
    ply:SetRunSpeed(self:GetSetting("normspeed")) -- TODO: Put this in a convar.
    ply:SetWalkSpeed(self:GetSetting("normspeed"))
    ply:SetMaxSpeed(self:GetSetting("normspeed"))
    ply:SetLambdaSprinting(false)
end

function GM:StartCommand(ply, cmd)
    self:CalculateMovementAccuracy(ply)

    local disabledButtons = ply:GetNW2Int("LambdaDisabledButtons", 0)
    if disabledButtons ~= 0 then
        cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(disabledButtons)))
    end
    -- TODO: Make this a new setting so bots do random things.
    if false and ply:IsBot() then
        local rnd = math.random(0, 200)
        if rnd < 1 then cmd:AddKey(IN_JUMP) end
        rnd = math.random(0, 100)
        if rnd < 1 then cmd:AddKey(IN_USE) end
        rnd = math.random(0, 200)
        if rnd < 1 then cmd:AddKey(IN_ATTACK) end
        rnd = math.random(0, 10)
        if rnd < 1 then cmd:AddKey(IN_DUCK) end
    end

    if ply:IsPositionLocked() == true then
        local vel = ply:GetVelocity()
        vel.x = 0
        vel.y = 0
        vel.z = math_Clamp(vel.z, -2, 0)
        ply:SetVelocity(vel)
        cmd:ClearButtons()
        cmd:ClearMovement()
        local viewlock = ply:GetViewLock()
        if viewlock == VIEWLOCK_SETTINGS_ON or viewlock == VIEWLOCK_SETTINGS_RELEASE then
            cmd:SetMouseX(0)
            cmd:SetMouseY(0)
            cmd:SetViewAngles(ply:GetAngles())
        end

        ply.LastUserCmdButtons = cmd:GetButtons()
        return
    end

    -- Fixes a prediction error when starting noclip in water and flying out.
    if ply:GetMoveType() == MOVETYPE_NOCLIP and ply:WaterLevel() == 0 then ply:RemoveFlags(FL_INWATER) end
    if CLIENT then
        if cmd:KeyDown(IN_SCORE) then
            cmd:SetButtons(bit_band(cmd:GetButtons(), bit_bnot(IN_ATTACK)))
            cmd:SetButtons(bit_band(cmd:GetButtons(), bit_bnot(IN_ATTACK2)))
        end

        if self:GetSetting("allow_auto_jump") == true and lambda_auto_jump:GetBool() == true then
            if ply:GetMoveType() == MOVETYPE_WALK and not ply:IsOnGround() and ply:WaterLevel() < 2 then
                cmd:SetButtons(bit_band(cmd:GetButtons(), bit_bnot(IN_JUMP)))
            end
        end
    end

    if cmd:KeyDown(IN_SPEED) == true and (ply:IsSuitEquipped() ~= true or ply:WaterLevel() > 1) and ply:InVehicle() == false then
        cmd:SetButtons(bit_band(cmd:GetButtons(), bit_bnot(IN_SPEED)))
    end

    -- HACKHACK: When the player is crouched and releases IN_DUCK but can't stand up it would
    -- offset the player for a short moment when pressing IN_DUCK again. We suppress this.
    if ply:Crouching() == true and ply:KeyDown(IN_DUCK) == false and cmd:KeyDown(IN_DUCK) == true and (ply:OnGround() or self:GetMovementStyle() ~= MOVEMENT_STYLE_HL2) then
        cmd:SetButtons(bit_band(cmd:GetButtons(), bit_bnot(IN_DUCK)))
    end
    ply.LastUserCmdButtons = cmd:GetButtons()

    -- Handle the vehicle take-over mechanic.
    local vehicle = ply:GetVehicle()
    if IsValid(vehicle) then
        self:VehicleStartCommand(ply, vehicle, cmd)
    end
end

function GM:SetupMove(ply, mv, cmd)
    if ply:Alive() == false then return end
    self:PlayerMovementSetupMove(ply, mv, cmd)
    local isSprinting = false
    if ply.GetLambdaSprinting ~= nil then isSprinting = ply:GetLambdaSprinting() end
    if bit_band(mv:GetButtons(), IN_JUMP) ~= 0 and bit_band(mv:GetOldButtons(), IN_JUMP) == 0 and ply:OnGround() then
        ply:SetIsJumping(true)
    end

    if mv:KeyDown(IN_DUCK) and ply:IsOnGround() and isSprinting == true then
        self:PlayerEndSprinting(ply, mv)
        ply:SetLambdaStateSprinting(false)
    end

    if mv:KeyDown(IN_SPEED) == true then
        local canSprint = PlayerAllowSprinting(ply)
        local hasEnergy = PlayerHasSuitEnergy(ply)
        local sprintState = ply:GetLambdaStateSprinting()
        if canSprint == true and isSprinting == false and sprintState == false and hasEnergy == true then
            self:PlayerStartSprinting(ply, mv)
        elseif sprintState == false and hasEnergy == false then
            self:PlayerRejectSprinting(ply, mv)
        end

        ply:SetLambdaStateSprinting(true)
    else
        if isSprinting == true then
            --DbgPrint("IN_SPEED missing, stopped sprinting " .. tostring(isSprinting))
            self:PlayerEndSprinting(ply, mv, cmd)
        end

        ply:SetLambdaStateSprinting(false)
    end
end

function GM:Move(ply, mv)
    -- Whoever stumbles upon this code might ask what this is all about.
    --
    -- Its best shown by going to d1_town_01 to the part where you have to lift up the
    -- vehicles, you have to walk on them and them and jump off which is close to impossible
    -- without the code below, feel free to comment it in order to see the difference.
    local groundEnt = ply:GetGroundEntity()
    if mv:KeyDown(IN_JUMP) and groundEnt ~= NULL and IsValid(groundEnt) then
        local class = groundEnt:GetClass()
        if class == "prop_physics" or class == "func_physbox" then
            local phys = groundEnt:GetPhysicsObject()
            if IsValid(phys) and phys:IsMotionEnabled() == true then ply:SetPos(ply:GetPos() + Vector(0, 0, 1)) end
        end
    end
end

function GM:FinishMove(ply, mv)
    self:PlayerMovementFinishMove(ply, mv)
    if SERVER then
        -- Network velocity to every client to properly sync animations.
        --ply:SetNetworkAbsVelocity(mv:GetVelocity())
        -- Teleport queue.
        local modifiedPlayer = false
        if ply.TeleportQueue ~= nil and #ply.TeleportQueue > 0 then
            local data = ply.TeleportQueue[1]
            -- Compensate for issue https://github.com/Facepunch/garrysmod-issues/issues/6658
            local teleportPos = data.pos
            if true then
                teleportPos = teleportPos + (VectorRand() * Vector(0.1, 0.1, 0.0))
            end
            ply:SetPos(teleportPos)
            ply:SetAngles(data.ang)
            ply:SetVelocity(data.vel)
            ply:SetEyeAngles(data.ang)
            table.remove(ply.TeleportQueue, 1)
            modifiedPlayer = true
            DbgPrint("Teleported player: " .. tostring(ply) .. " to " .. tostring(data.pos))
        end

        if (mv:GetButtons() ~= 0 or ply:IsBot()) and ply:GetLifeTime() > 0.1 and ply:IsInactive() == true then
            DbgPrint(ply, "Player now active")
            ply:SetInactive(false)
        end

        local curPos = mv:GetOrigin()
        if ply.LastPlayerPos ~= nil then
            local distance = ply.LastPlayerPos:Distance(curPos)
            if distance >= 100 then
                -- Player probably teleported
                DbgPrint("Teleport detected, disabling player collisions temporarily.")
                ply:DisablePlayerCollide(true)
            end
        end

        ply.LastPlayerPos = curPos
        if modifiedPlayer == true then return modifiedPlayer end
    end

    if self:GetSetting("abh") == true then
        if ply:GetIsJumping() then
            local forward = ply:EyeAngles()
            forward.y, forward.r = math.Round(forward.y), math.Round(forward.r) -- Prediction is better if math.Round is used on angles
            forward.p = 0
            forward = forward:Forward()
            local speedBoostPerc = ((not ply:Crouching()) and 0.5) or 0.1
            local speedAddition = math.abs(mv:GetForwardSpeed() * speedBoostPerc)
            local maxSpeed = mv:GetMaxSpeed() * (1 + speedBoostPerc)
            local newSpeed = speedAddition + mv:GetVelocity():Length2D()
            if newSpeed > maxSpeed then speedAddition = speedAddition - (newSpeed - maxSpeed) end
            if mv:GetForwardSpeed() < 0 then speedAddition = -speedAddition end
            mv:SetVelocity(forward * speedAddition + mv:GetVelocity())
        end

        ply:SetIsJumping(false)
    end
end
