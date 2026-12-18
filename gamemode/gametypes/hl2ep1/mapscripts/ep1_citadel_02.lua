if SERVER then
    AddCSLuaFile()
end

local MAPSCRIPT = {}
MAPSCRIPT.DefaultLoadout = {
    Weapons = {"weapon_lambda_medkit", "weapon_physcannon"},
    Ammo = {},
    Armor = 0,
    HEV = true
}

MAPSCRIPT.InputFilters = {}
MAPSCRIPT.EntityFilterByClass = {}
MAPSCRIPT.EntityFilterByName = {
    ["global_newgame_spawner_suit"] = true,
    ["global_newgame_spawner_physcannon"] = true
}

MAPSCRIPT.GlobalStates = {
    ["super_phys_gun"] = GLOBAL_ON
}

MAPSCRIPT.Checkpoints = {
    {
        Pos = Vector(-1657, 947, 821),
        Ang = Angle(0, 0, 0),
        Trigger = {
            Pos = Vector(-2008, 960, 852),
            Mins = Vector(-128, -40, -52),
            Maxs = Vector(128, 40, 52)
        }
    }
}

function MAPSCRIPT:PostInit()
    if SERVER then
        for _, ent in pairs(ents.FindByName("npc_elite_bridge_1a")) do
            ent:Remove()
        end

        for _, ent in pairs(ents.FindByName("npc_elite_bridge_0a")) do
            ent:Remove()
        end

        local bridgeAssaultPoint = ents.Create("assault_assaultpoint")
        bridgeAssaultPoint:SetName("npc_elite_bridge_1a_assaultpoint")
        bridgeAssaultPoint:SetPos(Vector(-5980.222168, 955.327209, 800.031250))
        bridgeAssaultPoint:SetKeyValue("assaulttimeout", "3.0")
        bridgeAssaultPoint:SetKeyValue("assaulttolerance", "36")
        bridgeAssaultPoint:SetKeyValue("spawnflags", "1")
        bridgeAssaultPoint:Spawn()

        local bridgeRallyPoint = ents.Create("assault_rallypoint")
        bridgeRallyPoint:SetName("npc_elite_bridge_1a_rally")
        bridgeRallyPoint:SetPos(Vector(-5911.430664, 2120.284180, 800.031250))
        bridgeRallyPoint:SetKeyValue("assaultpoint", "npc_elite_bridge_1a_assaultpoint")
        bridgeRallyPoint:SetKeyValue("assaultdelay", "0")
        bridgeRallyPoint:SetKeyValue("priority", "1")
        bridgeRallyPoint:Spawn()

        local bridgeAssault = ents.Create("ai_goal_assault")
        bridgeAssault:SetName("npc_elite_bridge_1a_assault")
        bridgeAssault:SetPos(Vector(-5911.430664, 2120.284180, 800.031250))
        bridgeAssault:SetKeyValue("actor", "npc_elite_bridge_1a")
        bridgeAssault:SetKeyValue("rallypoint", "npc_elite_bridge_1a_rally")
        bridgeAssault:SetKeyValue("AssaultCue", "3")
        bridgeAssault:SetKeyValue("StartActive", "0")
        bridgeAssault:Spawn()

        local bridgeMaker = ents.Create("npc_template_maker")
        bridgeMaker:SetName("npc_elite_bridge_1a_maker")
        bridgeMaker:SetPos(Vector(-5911.430664, 2120.284180, 800.031250))
        bridgeMaker:SetKeyValue("TemplateName", "npc_elite_bridge_1a")
        bridgeMaker:SetKeyValue("MaxNPCCount", "5")
        bridgeMaker:SetKeyValue("MaxLiveChildren", "2")
        bridgeMaker:SetKeyValue("StartDisabled", "1")
        bridgeMaker:SetKeyValue("EnableScaling", "1")
        bridgeMaker:Spawn()
        bridgeMaker:RemoveTemplateData("OnDeath")
        bridgeMaker:RemoveTemplateData("sleepstate")
        bridgeMaker:Fire("AddOutput", "OnSpawnNPC npc_elite_bridge_1a_assault,Activate,,0.1,-1")
        bridgeMaker:Fire("AddOutput", "OnAllSpawnedDead counter_firstbridgecombine,Add,1,0,1")

        local bridge0aRallyPoint = ents.Create("assault_rallypoint")
        bridge0aRallyPoint:SetName("npc_elite_bridge_0a_rally")
        bridge0aRallyPoint:SetPos(Vector(-7360.716797, 1986.349243, 820.031250))
        bridge0aRallyPoint:SetKeyValue("assaultpoint", "npc_elite_bridge_1a_assaultpoint")
        bridge0aRallyPoint:SetKeyValue("assaultdelay", "0")
        bridge0aRallyPoint:SetKeyValue("priority", "1")
        bridge0aRallyPoint:Spawn()

        local bridge0aAssault = ents.Create("ai_goal_assault")
        bridge0aAssault:SetName("npc_elite_bridge_0a_assault")
        bridge0aAssault:SetPos(Vector(-7360.716797, 1986.349243, 820.031250))
        bridge0aAssault:SetKeyValue("actor", "npc_elite_bridge_0a")
        bridge0aAssault:SetKeyValue("rallypoint", "npc_elite_bridge_0a_rally")
        bridge0aAssault:SetKeyValue("AssaultCue", "3")
        bridge0aAssault:SetKeyValue("StartActive", "0")
        bridge0aAssault:Spawn()

        local bridge0aMaker = ents.Create("npc_template_maker")
        bridge0aMaker:SetName("npc_elite_bridge_0a_maker")
        bridge0aMaker:SetPos(Vector(-7360.716797, 1986.349243, 820.031250))
        bridge0aMaker:SetKeyValue("TemplateName", "npc_elite_bridge_0a")
        bridge0aMaker:SetKeyValue("MaxNPCCount", "5")
        bridge0aMaker:SetKeyValue("MaxLiveChildren", "2")
        bridge0aMaker:SetKeyValue("StartDisabled", "1")
        bridge0aMaker:SetKeyValue("EnableScaling", "1")
        bridge0aMaker:Spawn()
        bridge0aMaker:RemoveTemplateData("OnDeath")
        bridge0aMaker:RemoveTemplateData("sleepstate")
        bridge0aMaker:Fire("AddOutput", "OnSpawnNPC npc_elite_bridge_0a_assault,Activate,,0.1,-1")
        bridge0aMaker:Fire("AddOutput", "OnAllSpawnedDead counter_firstbridgecombine,Add,1,0,1")

        local bridgeMakerTrigger = ents.Create("trigger_once")
        bridgeMakerTrigger:SetName("npc_elite_bridge_1a_maker_trigger")
        bridgeMakerTrigger:SetupTrigger(Vector(-6152.9375, 957.510742, 864.030151), Angle(0, 0, 0), Vector(-32, -192, -64), Vector(32, 192, 64))
        bridgeMakerTrigger:Fire("AddOutput", "OnTrigger npc_elite_bridge_1a_maker,Enable,,0,-1")
        bridgeMakerTrigger:Fire("AddOutput", "OnTrigger npc_elite_bridge_0a_maker,Enable,,0,-1")

        local squadSoldiers = {
            { Name = "lambda_bridge_squad_shotgun_maker", Pos = Vector(-7458.52, 1921.32, 821) },
            { Name = "lambda_bridge_squad_ar2_maker", Pos = Vector(-7361, 1929, 821) },
        }

        for _, soldier in ipairs(squadSoldiers) do
            for _, data in pairs(game.GetMapData().Entities) do
                if data["targetname"] == "npc_elite_bridge" and data["classname"] == "npc_combine_s" and util.StringToType(data["origin"], "Vector"):Distance(soldier.Pos) < 1 then
                    soldier.Data = table.Copy(data)
                end
            end

            local squadMaker = ents.Create("npc_template_maker")
            squadMaker:SetName(soldier.Name)
            squadMaker:SetPos(soldier.Pos)
            squadMaker:SetKeyValue("TemplateName", "npc_elite_bridge")
            squadMaker:SetKeyValue("MaxNPCCount", "1")
            squadMaker:SetKeyValue("MaxLiveChildren", "1")
            squadMaker:SetKeyValue("StartDisabled", "1")
            squadMaker:SetKeyValue("EnableScaling", "1")
            squadMaker:Spawn()
            squadMaker.PrecacheData = soldier.Data
            util.PrecacheModel(soldier.Data["model"])
            squadMaker:RemoveTemplateData("OnDeath")
            squadMaker:Fire("AddOutput", "OnAllSpawnedDead counter_firstbridgecombine,Add,1,0,1")
        end

        GAMEMODE:WaitForInput("template_bridge_squad", "ForceSpawn", function()
            util.RunNextFrame(function()
                for _, soldier in ipairs(squadSoldiers) do
                    for _, ent in pairs(ents.FindInSphere(soldier.Pos, 32)) do
                        if ent:GetClass() == "npc_combine_s" and ent:GetName() == "npc_elite_bridge" then
                            ent:Remove()
                        end
                    end

                    for _, squadMaker in pairs(ents.FindByName(soldier.Name)) do
                        squadMaker:Fire("Enable")
                    end
                end
            end)
        end)

        for _, name in ipairs({"npc_elite_bridge2f", "npc_elite_bridge2d", "npc_elite_bridge2", "npc_elite_bridge2i"}) do
            for _, ent in pairs(ents.FindByName(name)) do
                if ent:GetClass() == "npc_combine_s" then
                    ent:Remove()
                end
            end
        end

        local bridge2AssaultPoint = ents.Create("assault_assaultpoint")
        bridge2AssaultPoint:SetName("lambda_bridge2_assaultpoint")
        bridge2AssaultPoint:SetPos(Vector(-3587.833984, 1487.415405, 820.03125))
        bridge2AssaultPoint:SetKeyValue("assaulttimeout", "3.0")
        bridge2AssaultPoint:SetKeyValue("assaulttolerance", "36")
        bridge2AssaultPoint:SetKeyValue("spawnflags", "1")
        bridge2AssaultPoint:Spawn()

        local bridge2RallyPoint = ents.Create("assault_rallypoint")
        bridge2RallyPoint:SetName("lambda_bridge2_rally")
        bridge2RallyPoint:SetPos(Vector(-2854.875977, 1963.909790, 820.031250))
        bridge2RallyPoint:SetKeyValue("assaultpoint", "lambda_bridge2_assaultpoint")
        bridge2RallyPoint:SetKeyValue("assaultdelay", "0")
        bridge2RallyPoint:SetKeyValue("priority", "1")
        bridge2RallyPoint:Spawn()

        local bridge2Assault = ents.Create("ai_goal_assault")
        bridge2Assault:SetName("lambda_bridge2_assault")
        bridge2Assault:SetPos(Vector(-2854.875977, 1963.909790, 820.031250))
        bridge2Assault:SetKeyValue("actor", "npc_elite_bridge2f")
        bridge2Assault:SetKeyValue("rallypoint", "lambda_bridge2_rally")
        bridge2Assault:SetKeyValue("AssaultCue", "3")
        bridge2Assault:SetKeyValue("StartActive", "0")
        bridge2Assault:Spawn()

        local bridge2Maker = ents.Create("npc_template_maker")
        bridge2Maker:SetName("lambda_bridge2_maker")
        bridge2Maker:SetPos(Vector(-2854.875977, 1963.909790, 820.031250))
        bridge2Maker:SetKeyValue("TemplateName", "npc_elite_bridge2f")
        bridge2Maker:SetKeyValue("MaxNPCCount", "4")
        bridge2Maker:SetKeyValue("StartDisabled", "1")
        bridge2Maker:SetKeyValue("EnableScaling", "1")
        bridge2Maker:Spawn()
        bridge2Maker:RemoveTemplateData("sleepstate")
        bridge2Maker:Fire("AddOutput", "OnSpawnNPC lambda_bridge2_assault,Activate,,0.1,-1")
        bridge2Maker:Fire("AddOutput", "OnAllSpawnedDead npc_elite_bridge_3d,Wake,,0,-1")

        GAMEMODE:WaitForInput("npc_elite_bridge2", "Wake", function()
            bridge2Maker:Fire("Enable")
        end)
    end
end

function MAPSCRIPT:PostPlayerSpawn(ply)
end

return MAPSCRIPT
