if SERVER then
    AddCSLuaFile()
end

local MAPSCRIPT = {}
MAPSCRIPT.DefaultLoadout = {
    Weapons = {},
    Ammo = {},
    Armor = 0,
    HEV = true
}

MAPSCRIPT.InputFilters = {}
MAPSCRIPT.EntityFilterByClass = {}
MAPSCRIPT.EntityFilterByName = {
    ["clip_player"] = true,
    ["clip_player_train"] = true,
    ["mine_pit_clip_brush"] = true,
}

MAPSCRIPT.GlobalStates = {
}

MAPSCRIPT.Checkpoints = {
    {
        Pos = Vector(232, -775, 9),
        Ang = Angle(0, 0, 0),
        Trigger = {
            Pos = Vector(329, -770, 68),
            Mins = Vector(-76, -82, -76),
            Maxs = Vector(76, 82, 76)
        }
    },
    {
        Pos = Vector(-2848, -784, 256),
        Ang = Angle(0, 0, 0),
        Trigger = {
            Pos = Vector(-2848, -784, 256),
            Mins = Vector(-224, -144, -16),
            Maxs = Vector(224, 144, 16)
        }
    },
    {
        Pos = Vector(-3777, 1764, 141),
        Ang = Angle(0, 90, 0),
        Trigger = {
            Pos = Vector(-3777, 1764, 141),
            Mins = Vector(-224, -144, -16),
            Maxs = Vector(224, 144, 16)
        }
    },
}

function MAPSCRIPT:PostInit()
    ents.WaitForEntityByName("speedmod", function(ent)
        ent:SetKeyValue("multiplayer", "1")
    end)

    ents.WaitForEntityByName("startcar_speedmod", function(ent)
        ent:SetKeyValue("multiplayer", "1")
    end)

    -- Don't make the train fall.
    ents.WaitForEntityByName("prop.phys.train.04", function(ent)
        ent:SetName("lambda_prop.phys.train.04")
    end)

    ents.WaitForEntityByName("prop.train.02", function(ent)
        ent:SetName("lambda_prop.train.02")
    end)

    -- Create the physcannon
    local createPhyscannon = ents.Create("lambda_clientcommand")
    createPhyscannon:Spawn()
    createPhyscannon.Command = function(s, data, activator, caller)
        local pos = Vector(1051, -316, -2)
        local ang = Angle(0, 0, 0)

        local wep = ents.CreateSimple("weapon_physcannon", {
            Pos = pos,
            Ang = ang
        })

        local phys = wep:GetPhysicsObject()

        if IsValid(phys) then
            phys:SetMass(1000) -- Somewhat prevents players trying to hide the gun or moving it too far as its rather important.
        end

        table.insert(GAMEMODE:GetMapScript().DefaultLoadout.Weapons, "weapon_physcannon")
        s:Remove()

        return true
    end

    -- Remove the old clientcommand
    ents.WaitForEntityByName("command_physcannon", function(ent)
        createPhyscannon:SetName("command_physcannon")
        ent:Remove()
    end)

    -- Rename the door and add a new trigger to EnableMotion
    ents.WaitForEntityByName("physbox_floor_door", function(ent)
        ent:SetName("lambda_physbox_floor_door")
    end)

    -- Remove all triggers when dropping into building and do it our way
    local roomtrig1 = ents.FindByPos(Vector(-5486.51, 4505.71, -12), "trigger_once")
    local roomtrig2 = ents.FindByPos(Vector(-5634, 4428, -72), "trigger_once")

    local roomCP = GAMEMODE:CreateCheckpoint(Vector(-5689, 4510, -128), Angle(0, 0, 0))

    local newRoomTrigger = ents.Create("trigger_once")
    newRoomTrigger:SetupTrigger(Vector(-5624, 4508, -76), Angle(0, 0, 0), Vector(-168, -108, -42), Vector(168, 108, 42))
    newRoomTrigger:SetName("AYAYAYAY")
    newRoomTrigger:SetKeyValue("teamwait", "1")
    newRoomTrigger:SetKeyValue("timeoutteleport", "0")
    newRoomTrigger:CloneOutputs(roomtrig1[1])
    newRoomTrigger:Fire("AddOutput", "OnTrigger lcs.alyx.window,Start,,0,-1")
    newRoomTrigger:Fire("AddOutput", "OnTrigger gate_control_lever,Unlock,,0,-1")
    newRoomTrigger.OnTrigger = function(_, activator)
        GAMEMODE:SetPlayerCheckpoint(roomCP, activator)
    end

    ents.WaitForEntityByName("gate_control_lever", function(ent)
        ent:SetKeyValue("unlocked_sound", "13")
    end)

    roomtrig1[1]:Remove()
    roomtrig2[1]:Remove()

    local openDoorTrigger = ents.Create("trigger_once")
    openDoorTrigger:SetName("lambda_trigger_open_door")
    openDoorTrigger:SetKeyValue("teamwait", "1")
    openDoorTrigger:SetKeyValue("timeoutteleport", "0")
    openDoorTrigger:SetKeyValue("StartDisabled", "1")
    openDoorTrigger:SetupTrigger(
        Vector(-5613.831543, 4506.608398, -135.968750),
        Angle(0, 0, 0),
        Vector(-150, -100, 0),
        Vector(150, 120, 128)
    )
    openDoorTrigger:Fire("AddOutput", "OnTrigger lambda_physbox_floor_door,EnableMotion,,0,-1", "0.0")

    ents.WaitForEntityByName("gate_control_lever", function(ent)
        ent:Fire("AddOutput", "OnPressed lambda_trigger_open_door,Enable,,0,-1", "0.0")
    end)

    local shaftTriggers = ents.FindByPos(Vector(-5642, 4579, -164), "trigger_once", "trigger.alyx.death")
    if shaftTriggers[1] ~= nil then
        local shaftTrigger = ents.Create("trigger_once")
        shaftTrigger:SetKeyValue("StartDisabled", "1")
        shaftTrigger:SetupTrigger(Vector(-5532, 4546, -164), Angle(0, 0, 0), Vector(-172, -78, -20), Vector(172, 78, 20))
        shaftTrigger:SetName("trigger.alyx.death")
        shaftTrigger:SetKeyValue("teamwait", "1")
        shaftTrigger:CloneOutputs(shaftTriggers[1])
        shaftTrigger:Fire("AddOutput", "OnTrigger lambda_trigger_alyx_tackle,Enable,,0,-1")
        shaftTriggers[1]:Remove()
    end

    for _, ent in pairs(ents.FindByPos(Vector(-5404, 4539, -136), "trigger_once", "trigger.alyx.death")) do
        ent:SetName("lambda_trigger_alyx_tackle")
    end

    local killTrigger = ents.Create("trigger_hurt")
    killTrigger:SetupTrigger(
        Vector(536, -3563, -684),
        Angle(0, 0, 0),
        Vector(-624, -1531, -64),
        Vector(624, 1531, 64)
    )
    killTrigger:SetKeyValue("damagetype", "32")
    killTrigger:SetKeyValue("damage", "999999")
    killTrigger:SetName("lambda_fall_trigger")

    for _, ent in pairs(ents.FindByPos(Vector(-262.94, -4256.21, -968.09), "trigger_once")) do
        ent:Remove()
    end

    ents.WaitForEntityByName("relay_elev_fall_speed", function(ent)
        ent:SetName("lambda_relay_elev_fall_speed")
    end)

    ents.WaitForEntityByName("relay_elev_fall", function(ent)
        ent:Fire("AddOutput", "OnTrigger lambda_elevator_fall_trigger,Enable,,0.2,-1")
    end)

    local elevatorFallTrigger = ents.Create("trigger_once")
    elevatorFallTrigger:SetKeyValue("StartDisabled", "1")
    elevatorFallTrigger:SetupTrigger(Vector(-6288, 3806, -288), Angle(0, 0, 0), Vector(-48, -42, -36), Vector(48, 42, 36))
    elevatorFallTrigger:SetName("lambda_elevator_fall_trigger")
    elevatorFallTrigger:SetKeyValue("teamwait", "1")
    elevatorFallTrigger:Fire("AddOutput", "OnTrigger lambda_relay_elev_fall_speed,Trigger,,0,-1")

    ents.WaitForEntityByName("relay_crowbar_grabbed", function(ent)
        ent.OnTrigger = function(_,activator)
            local loadout = GAMEMODE:GetMapScript().DefaultLoadout
            table.insert(loadout.Weapons, "weapon_crowbar")
        end
    end)

    ents.WaitForEntityByName("coreo_vehicle_01", function(ent)
        ent:Fire("AddOutput", "PlayerOff !activator,EnableDraw,,0,-1")
    end)

    local function CreateTrappedVehicle()
        local vehicleData = game.FindEntityInMapData("coreo_vehicle_01")
        if vehicleData == nil then return nil end
        local vehicle = ents.CreateFromData(vehicleData)
        vehicle:Spawn()
        vehicle:Activate()
        vehicle:Fire("AddOutput", "PlayerOff !activator,EnableDraw,,0,-1")

        return vehicle
    end

    local function EnterTrappedVehicle(ply, vehicle)
        if not IsValid(ply) or not IsValid(vehicle) or ply:Alive() == false or ply:InVehicle() == true then return end
        ply:SetNoDraw(true)
        ply:EnterVehicle(vehicle)
    end

    GAMEMODE:WaitForInput("relay_fadeout", "Trigger", function(ent)
        local needed = 0

        for _, ply in pairs(util.GetAllPlayers()) do
            if ply:Alive() == true then
                needed = needed + 1
            end
        end

        for _ = #ents.FindByName("coreo_vehicle_01") + 1, needed do
            CreateTrappedVehicle()
        end
    end)

    GAMEMODE:WaitForInput("coreo_vehicle_01", "EnterVehicleImmediate", function(ent)
        local vehicles = ents.FindByName("coreo_vehicle_01")

        for _, ply in pairs(util.GetAllPlayers()) do
            if ply:Alive() == false or ply:InVehicle() == true then continue end
            local vehicle = table.remove(vehicles, 1)

            if IsValid(vehicle) then
                EnterTrappedVehicle(ply, vehicle)
            else
                local newVehicle = CreateTrappedVehicle()

                util.RunNextFrame(function()
                    EnterTrappedVehicle(ply, newVehicle)
                end)
            end
        end

        return true
    end)
end

return MAPSCRIPT
