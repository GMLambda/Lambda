if SERVER then
    AddCSLuaFile()
end

local MAPSCRIPT = {}
MAPSCRIPT.PlayersLocked = false

MAPSCRIPT.DefaultLoadout = {
    Weapons = {"weapon_lambda_medkit", "weapon_crowbar", "weapon_pistol", "weapon_smg1", "weapon_357", "weapon_physcannon", "weapon_frag", "weapon_shotgun", "weapon_ar2", "weapon_rpg", "weapon_crossbow", "weapon_bugbait"},
    Ammo = {
        ["Pistol"] = 20,
        ["SMG1"] = 45,
        ["357"] = 6,
        ["Grenade"] = 3,
        ["Buckshot"] = 12,
        ["AR2"] = 50,
        ["RPG_Round"] = 8,
        ["SMG1_Grenade"] = 3,
        ["XBowBolt"] = 4
    },
    Armor = 60,
    HEV = true
}

MAPSCRIPT.InputFilters = {
    ["alyx_briefingroom_exitdoor"] = {"Close", "Lock"}
}

MAPSCRIPT.EntityFilterByClass = {}

MAPSCRIPT.EntityFilterByName = {
    ["player_items_template"] = true,
    ["turretroom_playerclipbrush"] = true,
    ["pclip_gate1"] = true,
    ["bldgsoldiers4_makers"] = true,
    ["southfront_soldier_template_maker"] = true,
    ["northfront_soldier_template_maker"] = true,
}

local WAVE_FRONTS = {
    {
        Spawner = "southfront_soldier_template_maker",
        Counter = "southfront_soldiers_respawn_counter",
        Standoff = "southfront_standoff",
        FirstWaveRelay = "southfront_wave1_relay",
        Offset = Vector(0, 16, 0),
        Soldiers = { "southfront_soldier1", "southfront_soldier2", "southfront_soldier3", "southfront_soldier4" },
    },
    {
        Spawner = "northfront_soldier_template_maker",
        Counter = "northfront_soldiers_respawn_counter",
        Standoff = "northfront_standoff",
        FirstWaveRelay = "northfront_wave1_relay",
        Offset = Vector(0, 0, 0),
        Soldiers = { "northfront_soldier1", "northfront_soldier2", "northfront_soldier3" },
    },
}

local function CreateWaveFrontMakers(front)
    for index, soldier in ipairs(front.Soldiers) do
        local data = game.FindEntityInMapData(soldier)
        if data == nil then continue end
        local maker = ents.Create("npc_template_maker")
        maker:SetName(front.Spawner)
        maker:SetPos(util.StringToType(data["origin"], "Vector") + front.Offset + Vector(0, 0, 36))
        maker:SetKeyValue("TemplateName", soldier)
        maker:SetKeyValue("MaxNPCCount", "1")
        maker:SetKeyValue("MaxLiveChildren", "1")
        maker:SetKeyValue("Radius", "96")
        maker:SetKeyValue("spawnflags", tostring(bit.bor(SF_NPCMAKER_INF_CHILD, SF_NPCMAKER_ALWAYSUSERADIUS)))
        maker:SetKeyValue("StartDisabled", "1")
        maker:SetKeyValue("EnableScaling", "1")
        maker:Spawn()
        maker:RemoveTemplateData("OnDeath")
        maker:Fire("AddOutput", "OnAllLiveChildrenDead " .. front.Counter .. ",Add,1,0,-1")
        maker:Fire("AddOutput", "OnSpawnNPC " .. soldier .. "_sched,StartSchedule,,0.1,-1")
        if index == 1 then
            maker:Fire("AddOutput", "OnSpawnNPC " .. front.Standoff .. ",Activate,,0,-1")
            maker:Fire("AddOutput", "OnSpawnNPC " .. front.FirstWaveRelay .. ",Trigger,,0,1")
        end
    end
end

function MAPSCRIPT:PostInit()
    if SERVER then
        -- Default starts have no master flag set.
        ents.RemoveByClass("info_player_start")
        local spawn = ents.Create("info_player_start")
        spawn:SetKeyValue("spawnflags", "1")
        spawn:SetPos(Vector(4423.918945, 1210.088379, 280.031250))
        spawn:SetAngles(Angle(0, 0, 0))
        spawn:Spawn()

        -- Prevent infinite npc spawning.
        for k, v in pairs(ents.FindByName("alyxfight_soldier_makers")) do
            v:SetKeyValue("spawnflags", "16")
            v:SetKeyValue("MaxNPCCount", "3")
            v:SetKeyValue("EnableScaling", "1")
        end

        ents.WaitForEntityByName("northfront_pressuresoldiers_maker", function(ent)
            ent:SetKeyValue("EnableScaling", "1")
        end)

        ents.WaitForEntityByName("southfront_pressuresoldiers_maker", function(ent)
            ent:SetKeyValue("EnableScaling", "1")
        end)

        for _, front in ipairs(WAVE_FRONTS) do
            CreateWaveFrontMakers(front)
        end

        for x = 4790, 5070, 80 do
            for y = 1125, 1505, 80 do
                local dest = ents.Create("info_npc_spawn_destination")
                dest:SetName("bldgsoldiers4_spawnpoints")
                dest:SetPos(Vector(x, y, 1))
                dest:Spawn()
            end
        end

        local bldgMaker = ents.Create("npc_template_maker")
        bldgMaker:SetName("bldgsoldiers4_makers")
        bldgMaker:SetPos(Vector(4936.547363, 1288.031250, 100))
        bldgMaker:SetKeyValue("TemplateName", "bldgsoldiers4")
        bldgMaker:SetKeyValue("MaxNPCCount", "3")
        bldgMaker:SetKeyValue("MaxLiveChildren", "3")
        bldgMaker:SetKeyValue("SpawnFrequency", "0.2")
        bldgMaker:SetKeyValue("DestinationGroup", "bldgsoldiers4_spawnpoints")
        bldgMaker:SetKeyValue("CriterionVisibility", "2")
        bldgMaker:SetKeyValue("CriterionDistance", "2")
        bldgMaker:SetKeyValue("StartDisabled", "1")
        bldgMaker:SetKeyValue("EnableScaling", "1")
        bldgMaker:Spawn()
        bldgMaker:RemoveTemplateData("OnDeath")
        bldgMaker:Fire("AddOutput", "OnAllSpawnedDead alyx_opening_seq,BeginSequence,,0.5,-1")
        bldgMaker:Fire("AddOutput", "OnAllSpawnedDead alyx_briefingroom_assault,Deactivate,,0.4,-1")

        local crateSmg = ents.Create("item_ammo_crate")
        crateSmg:SetKeyValue("AmmoType", "1")
        crateSmg:SetPos(Vector(6148.031250, 1285.131470, 16.5))
        crateSmg:SetAngles(Angle(0, 0, 0))
        crateSmg:Spawn()

        local crateAr2 = ents.Create("item_ammo_crate")
        crateAr2:SetKeyValue("AmmoType", "2")
        crateAr2:SetPos(Vector(6148.031250, 1355.934326, 16.5))
        crateAr2:SetAngles(Angle(0, 0, 0))
        crateAr2:Spawn()

        -- 5487.663574 1408.772949 0.031250 10.626 -1.579 0.000
        local checkpoint1 = GAMEMODE:CreateCheckpoint(Vector(5329.144043, 1568.602905, 0.031250), Angle(0, 0, 0))
        checkpoint1:SetVisiblePos(Vector(6280.843262, 1534.321655, 167.015106))
        local checkpointTrigger1 = ents.Create("trigger_once")
        checkpointTrigger1:SetupTrigger(Vector(6535.159668, 1535.497437, 50.049042), Angle(0, 0, 0), Vector(-500, -500, 0), Vector(500, 500, 150))

        checkpointTrigger1.OnTrigger = function(_, activator)
            GAMEMODE:SetPlayerCheckpoint(checkpoint1, activator)
        end

        -- 4817.152344 1203.166138 0.031250
        local checkpoint2 = GAMEMODE:CreateCheckpoint(Vector(4817.152344, 1203.166138, 0.031250), Angle(0, -90, 0))
        checkpoint2:SetVisiblePos(Vector(4862.501465, 1245.898315, 0.031254))

        ents.WaitForEntityByName("lcs_pregate01_trigger", function(ent)
            ent:ResizeTriggerBox(Vector(-180, -100, -40), Vector(180, 400, 60))
            ent:SetKeyValue("teamwait", "1")

            ent.OnTrigger = function(_, activator)
                GAMEMODE:SetPlayerCheckpoint(checkpoint2, activator)
            end
        end)

        ents.WaitForEntityByName("gate_close_trigger", function(ent)
            ent:Remove()
        end)

        -- New trigger to close the gate.
        local checkpoint3 = GAMEMODE:CreateCheckpoint(Vector(7399.153809, 1336.154907, 0.031250), Angle(0, 0, 0))
        checkpoint3:SetVisiblePos(Vector(7426.479004, 1531.018311, -3.968750))
        local checkpointTrigger2 = ents.Create("trigger_once")
        checkpointTrigger2:SetupTrigger(Vector(8031.499512, 1544.012939, -3.968811), Angle(0, 0, 0), Vector(-680, -1000, -600), Vector(2600, 1600, 200))
        checkpointTrigger2:SetKeyValue("teamwait", "1")

        checkpointTrigger2.OnTrigger = function(ent)
            TriggerOutputs({{"gate_close_counter", "Add", 0, "1"}})
            GAMEMODE:SetPlayerCheckpoint(checkpoint3)
        end
    end
end

function MAPSCRIPT:PostPlayerSpawn(ply)
    --DbgPrint("PostPlayerSpawn")
end

return MAPSCRIPT