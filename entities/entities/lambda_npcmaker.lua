local DbgPrint = GetLogging("NPCMaker")
local CurTime = CurTime
local Vector = Vector
local util = util
local math = math
local ents = ents
local player = player
local IsValid = IsValid

-- Turn this off when we are sure it is all correct.
local WARN_ON_FRIENDLY_SCALING = true
local lambda_simulate_high_playercount = GetConVar("lambda_simulate_high_playercount") or CreateConVar("lambda_simulate_high_playercount", "0", FCVAR_REPLICATED, "Simulate a high player count for NPC maker scaling")

DEFINE_BASECLASS("lambda_entity")
ENT.Base = "lambda_entity"
ENT.Type = "point"
--ENT.Outputs = table.Merge(BaseClass.Outputs, { "OnAllSpawned", "OnAllSpawnedDead", "OnAllLiveChildrenDead", "OnSpawnNPC" })
SF_NPCMAKER_START_ON = 1 -- start active ( if has targetname )
SF_NPCMAKER_NPCCLIP = 8 -- Children are blocked by NPCclip
SF_NPCMAKER_FADE = 16 -- Children's corpses fade
SF_NPCMAKER_INF_CHILD = 32 -- Infinite number of children
SF_NPCMAKER_NO_DROP = 64 -- Do not adjust for the ground's position when checking for spawn
SF_NPCMAKER_HIDEFROMPLAYER = 128 -- Don't spawn if the player's looking at me
SF_NPCMAKER_ALWAYSUSERADIUS = 256 -- Use radius spawn whenever spawning
SF_NPCMAKER_NOPRELOADMODELS = 512 -- Suppress preloading into the cache of all referenced .mdl files
local SCALED_SQUAD_SIZE = 6

local ScaledSquadMembers = {}
local SCALED_CLASS_LIVE_LIMITS = {
    ["npc_combine_s"] = 40,
    ["npc_metropolice"] = 40,
    ["npc_zombie"] = 40,
    ["npc_fastzombie"] = 40,
    ["npc_poisonzombie"] = 40,
    ["npc_zombine"] = 40,
    ["npc_headcrab"] = 30,
    ["npc_headcrab_fast"] = 30,
    ["npc_headcrab_black"] = 30,
    ["npc_manhack"] = 40,
    ["npc_antlion"] = 40
}
local SCALED_CLASS_LIVE_LIMIT_DEFAULT = 32
local CLASS_SCALE_FACTORS = {
    ["npc_hunter"] = 0.3,
    ["npc_antlionguard"] = 0.2,
    ["npc_poisonzombie"] = 0.5,
    ["npc_zombine"] = 0.7,
    ["npc_headcrab"] = 1.2,
    ["npc_headcrab_fast"] = 1.2,
    ["npc_headcrab_black"] = 1.2
}
local MakerChildrenPerClass = {}

hook.Add("PostCleanupMap", "LambdaNPCMakerCounters", function()
    ScaledSquadMembers = {}
    MakerChildrenPerClass = {}
end)

local HULL_HUMAN_MINS = Vector(-13, -13, 0)
local HULL_HUMAN_MAXS = Vector(13, 13, 72)

function ENT:PreInitialize()
    DbgPrint(self, "ENT:PreInitialize")
    BaseClass.PreInitialize(self)
    self:SetupOutput("OnAllSpawned")
    self:SetupOutput("OnAllSpawnedDead")
    self:SetupOutput("OnAllLiveChildrenDead")
    self:SetupOutput("OnSpawnNPC")
    self:SetInputFunction("Enable", self.Enable)
    self:SetInputFunction("Disable", self.Disable)
    self:SetInputFunction("Toggle", self.Toggle)
    self:SetInputFunction("Spawn", self.InputSpawnNPC)
    self:SetInputFunction("SetMaxChildren", self.SetMaxChildren)
    self:SetInputFunction("SetScaledMaxChildren", self.SetMaxScaledChildren)
    self:SetInputFunction("AddMaxChildren", self.AddMaxChildren)
    self:SetInputFunction("SetMaxLiveChildren", self.SetMaxLiveChildren)
    self:SetInputFunction("SetScaledMaxLiveChildren", self.SetMaxScaledLiveChildren)
    self:SetInputFunction("SetSpawnFrequency", self.SetSpawnFrequency)
    self:SetupNWVar("Disabled", "bool", {
        Default = false,
        KeyValue = "StartDisabled"
    })

    self:SetupNWVar("MaxNPCCount", "int", {
        Default = 0,
        KeyValue = "MaxNPCCount",
        OnChange = self.OnChangedMaxValues
    })

    self:SetupNWVar("MaxScaledNPCCount", "int", {
        Default = 0,
        KeyValue = "MaxScaledNPCCount",
        OnChange = self.OnChangedMaxValues
    })

    self:SetupNWVar("MaxLiveChildren", "int", {
        Default = 0,
        KeyValue = "MaxLiveChildren",
        OnChange = self.OnChangedMaxValues
    })

    self:SetupNWVar("MaxScaledLiveChildren", "int", {
        Default = 0,
        KeyValue = "MaxScaledLiveChildren",
        OnChange = self.OnChangedMaxValues
    })

    self:SetupNWVar("EnableScaling", "bool", {
        Default = false,
        KeyValue = "EnableScaling",
        OnChange = self.OnEnableScaling
    })

    self:SetupNWVar("SpawnFrequency", "float", {
        Default = 0,
        KeyValue = "SpawnFrequency"
    })

    self:SetupNWVar("LiveChildren", "int", {
        Default = 0
    })

    self:SetupNWVar("CreatedCount", "int", {
        Default = 0
    })
end

function ENT:OnChangedMaxValues()
    DbgPrint(self, "ENT:OnChangedMaxValues")
    self.CachedMaxNPCCount = nil
    self.CachedMaxLiveChildren = nil
    self.CachedPlayerCount = player.GetCount()
end

function ENT:OnEnableScaling()
    DbgPrint(self, "ENT:OnEnableScaling")
    self.CachedMaxNPCCount = nil
    self.CachedMaxLiveChildren = nil
    self.CachedPlayerCount = player.GetCount()
end

function ENT:KeyValue(key, val)
    return BaseClass.KeyValue(self, key, val)
end

function ENT:Initialize()
    DbgPrint(self, "ENT:Initialize")
    BaseClass.Initialize(self)
    self:SetSolid(SOLID_NONE)
    if self:GetNWVar("Disabled") == false then
        self:Enable()
    else
        self:Disable()
    end
end

function ENT:SetMaxChildren(data)
    self:SetNWVar("MaxNPCCount", tonumber(data or 0))
end

function ENT:SetMaxScaledChildren(data)
    self:SetNWVar("MaxScaledNPCCount", tonumber(data or 0))
end

function ENT:AddMaxChildren(data)
    self:SetNWVar("MaxNPCCount", self:GetNWVar("MaxNPCCount", 0) + tonumber(data or 0))
end

function ENT:SetMaxLiveChildren(data)
    self:SetNWVar("MaxLiveChildren", tonumber(data or 0))
end

function ENT:SetMaxScaledLiveChildren(data)
    self:SetNWVar("MaxScaledLiveChildren", tonumber(data or 0))
end

function ENT:SetDisableScaling(scaling)
    self:SetNWVar("DisableScaling", tobool(scaling))
end

function ENT:SetSpawnFrequency(data)
    self:SetNWVar("SpawnFrequency", tonumber(data))
end

function ENT:InputSpawnNPC()
    DbgPrint(self, "ENT:InputSpawnNPC")
    if not self:IsDepleted() then self:MakeNPC() end
end

function ENT:HumanHullFits(pos)
    -- ai_hull_t  Human_Hull            (bits_HUMAN_HULL,           "HUMAN_HULL",           Vector(-13,-13,   0),   Vector(13, 13, 72),     Vector(-8,-8,   0),     Vector( 8,  8, 72) );
    local tr = util.TraceHull({
        start = pos,
        endpos = pos + Vector(0, 0, 1),
        mins = HULL_HUMAN_MINS,
        maxs = HULL_HUMAN_MAXS,
        mask = MASK_NPCSOLID
    })
    return tr.Fraction == 1.0
end

function ENT:AcceptInput(name, activator, caller, data)
    return BaseClass.AcceptInput(self, name, activator, caller, data)
end

function ENT:ShouldScale()
    if self:GetNWVar("EnableScaling") == false then
        return false
    end
    if self.PrecacheData ~= nil then
        local class = self.PrecacheData["classname"]
        if WARN_ON_FRIENDLY_SCALING and IsFriendEntityName(class) then
            ErrorNoHalt(util.EntityName(self), "Warning: Scaling friendly NPCs")
        end
    end
    return true
end

local function GetPlayerCount()
    if lambda_simulate_high_playercount:GetBool() then
        return 35 -- Simulate
    end
    local actual = player.GetCount()
    return actual
end

-- The officially recommended supported maximum player count for scaling.
local SOFT_CAP_PLAYERS = 24
local SOFT_CAP_MULT   = 6.0
local TAIL_BASE       = 1.0

function ScaleCount(original, tightness)
    if original == 0 then
        return 0
    end
    tightness = tightness or 1.0
    local pc = GetPlayerCount()
    if pc == 0 then
        return 0
    end
    local soft = math.min(pc, SOFT_CAP_PLAYERS)
    local tail = math.max(pc - SOFT_CAP_PLAYERS, 0)
    local targetMult = 1 + (SOFT_CAP_MULT - 1) * tightness
    local linear = 1 + (soft - 1) * ((targetMult - 1) / (SOFT_CAP_PLAYERS - 1))
    local extra  = math.sqrt(tail) * TAIL_BASE * tightness
    return math.max(1, math.ceil(original * (linear + extra)))
end

function ENT:GetScaleTightness()
    return GAMEMODE:GetNPCSpawningScale() * (CLASS_SCALE_FACTORS[self:GetNPCClass()] or 1.0)
end

function ENT:GetScaledMaxLiveChildren()
    if self.CachedMaxLiveChildren ~= nil then return self.CachedMaxLiveChildren end
    if self:ShouldScale() == false then
        DbgPrint(self, "Scaling disabled, returning real max live children")
        self.CachedMaxLiveChildren = self:GetNWVar("MaxLiveChildren")
        return self.CachedMaxLiveChildren
    end
    local realMaxLiveChildren = self:GetNWVar("MaxLiveChildren")
    local maxScaledLiveChildren = self:GetNWVar("MaxScaledLiveChildren")
    if maxScaledLiveChildren == 0 then
        maxScaledLiveChildren = realMaxLiveChildren
    end
    local maxLiveChildren = math.min(realMaxLiveChildren, maxScaledLiveChildren)
    local res = math.max(maxScaledLiveChildren, ScaleCount(maxLiveChildren, self:GetScaleTightness()))
    DbgPrint(self, "Scaled max live children: " .. tostring(res), realMaxLiveChildren, maxScaledLiveChildren)
    self.CachedMaxLiveChildren = res
    return res
end

function ENT:GetScaledMaxNPCs()
    if self.CachedMaxNPCCount ~= nil then return self.CachedMaxNPCCount end
    if self:ShouldScale() == false then
        DbgPrint(self, "Scaling disabled, returning real max npc count")
        self.CachedMaxNPCCount = self:GetNWVar("MaxNPCCount")
        return self.CachedMaxNPCCount
    end
    local realMaxNPCCount = self:GetNWVar("MaxNPCCount")
    local maxScaledNPCCount = self:GetNWVar("MaxScaledNPCCount")
    if maxScaledNPCCount == 0 then
        maxScaledNPCCount = realMaxNPCCount
    end
    local maxNPCCount = math.min(realMaxNPCCount, maxScaledNPCCount)
    local res = math.max(maxScaledNPCCount, ScaleCount(maxNPCCount, self:GetScaleTightness()))
    DbgPrint(self, "Scaled max NPC count: " .. tostring(res), realMaxNPCCount, maxScaledNPCCount)
    self.CachedMaxNPCCount = res
    return res
end

-- To prevent spawning NPCs if players just turn their backs for a brief moment
-- This will check various conditions to see if we should consider distance.
function ENT:ShouldUseDistance()
    local multiSpawn = false
    if self:HasSpawnFlags(SF_NPCMAKER_INF_CHILD) == true then
        multiSpawn = true
    elseif self:GetNWVar("MaxNPCCount") == 1 and self:GetScaledMaxNPCs() > self:GetNWVar("MaxNPCCount") then
        multiSpawn = true
    end

    if self:HasSpawnFlags(SF_NPCMAKER_HIDEFROMPLAYER) == true and multiSpawn == true and self:GetNWVar("CreatedCount") > 0 then return true end
    return false
end

function ENT:IsDepleted()
    if self:HasSpawnFlags(SF_NPCMAKER_INF_CHILD) or self:GetNWVar("CreatedCount") < self:GetScaledMaxNPCs() then return false end
    return true
end

function ENT:Toggle()
    if self:GetNWVar("Disabled") == true then
        self:Enable()
    else
        self:Disable()
    end
end

function ENT:Enable()
    self:SetNWVar("Disabled", false)
    self.Think = self.MakerThink
    local curTime = CurTime()
    self.NextSpawnTime = curTime
    self:NextThink(curTime)
end

function ENT:Disable()
    --self.Disabled = true
    self:SetNWVar("Disabled", true)
    self.Think = self.StubThink
end

local ForcedNPCS = {
    ["npc_rollermine"] = true,
    ["npc_breen"] = true
}

function ENT:CanMakeNPC(ignoreSolidEnts)
    ignoreSolidEnts = ignoreSolidEnts or false
    if self:IsDepleted() then
        DbgPrint(self, "Depleted")
        return false
    end

    local maxLiveChildren = self:GetScaledMaxLiveChildren()
    local liveChildren = self:GetNWVar("LiveChildren")
    if maxLiveChildren > 0 and liveChildren >= maxLiveChildren then
        DbgPrint(self, "Too many live children, live: " .. tostring(liveChildren) .. ", max scaled: " .. tostring(maxLiveChildren))
        return false
    end

    if liveChildren >= self:GetNWVar("MaxLiveChildren") and self:ShouldScale() == true then
        local class = self:GetNPCClass()
        local classLimit = SCALED_CLASS_LIVE_LIMITS[class] or SCALED_CLASS_LIVE_LIMIT_DEFAULT
        if (MakerChildrenPerClass[class] or 0) >= classLimit then
            DbgPrint(self, "Class live limit reached for " .. tostring(class))
            return false
        end
    end

    local pos = self:GetPos()
    local mins = pos - Vector(34, 34, 0)
    local maxs = pos + Vector(34, 34, pos.z)
    if ignoreSolidEnts == false then
        for _, ent in pairs(ents.FindInBox(mins, maxs)) do
            if not ent:IsPlayer() and not ent:IsNPC() then continue end
            if bit.band(ent:GetSolidFlags(), FSOLID_NOT_SOLID) == 0 then
                -- This is used for striders because of the big bounding box,
                -- NOTE: This is all based on monstermaker.cpp from the Source SDK
                local tr = util.TraceHull({
                    start = self:GetPos() + Vector(0, 0, 2),
                    endpos = self:GetPos() - Vector(0, 0, 8192),
                    mins = HULL_HUMAN_MINS,
                    maxs = HULL_HUMAN_MAXS,
                    mask = MASK_NPCSOLID
                })

                if not self:HumanHullFits(tr.HitPos + Vector(0, 0, 1)) then return false end
            end
        end
    end

    if self:HasSpawnFlags(SF_NPCMAKER_HIDEFROMPLAYER) then
        local class = self:GetNPCClass()
        -- Make sure we spawn friendlies and enforced npcs.
        if ForcedNPCS[class] == nil and IsFriendEntityName(class) == false and util.IsPosVisibleToPlayers(pos) == true then
            DbgPrint("Can not make NPC, maker is visible to player")
            return false
        end

        local closestDist = 999999
        if self:ShouldUseDistance() == true then
            for _, v in pairs(util.GetAllPlayers()) do
                if v:IsFlagSet(FL_NOTARGET) then continue end
                local dist = v:GetPos():Distance(pos)
                if dist < closestDist then closestDist = dist end
            end

            -- Seems to be optimal for now.
            if closestDist < 750 then
                DbgPrint(self, "Maker is too close to player, distance: " .. tostring(closestDist))
                return false
            end
        end
    end
    return true
end

function ENT:StubThink()
    self:NextThink(CurTime() + 1)
    return true
end

function ENT:MakerThink()
    --DbgPrint(self, "ENT:MakerThink", ent)
    local playerCount = GetPlayerCount()
    if self.CachedPlayerCount ~= playerCount then
        self.CachedMaxNPCCount = nil
        self.CachedMaxLiveChildren = nil
        self.CachedPlayerCount = playerCount
    end

    local curTime = CurTime()
    if self.NextSpawnTime == -1 or self.NextSpawnTime > curTime then
        self:NextThink(curTime + 0.1)
        return true
    end

    -- Spawn the next NPC.
    self:MakeNPC()
    local spawnFrequency = math.max(self:GetNWVar("SpawnFrequency"), 0)
    self.NextSpawnTime = curTime + spawnFrequency
    self:NextThink(self.NextSpawnTime)
    return true
end

function ENT:DeathNotice(ent)
    if self:GetNWVar("LiveChildren", 0) <= 0 then DbgError(self, "No live children but death notice! Investigate me") end
    self:SetNWVar("LiveChildren", self:GetNWVar("LiveChildren") - 1)
    if self:GetNWVar("SpawnFrequency") == -1 then
        -- Allow it to spawn again.
        self.NextSpawnTime = CurTime()
        self:NextThink(self.NextSpawnTime)
    end

    if self:GetNWVar("LiveChildren") <= 0 then
        self:FireOutputs("OnAllLiveChildrenDead", nil, self)
        if self:HasSpawnFlags(SF_NPCMAKER_INF_CHILD) == false and self:IsDepleted() == true then
            DbgPrint("All spawned NPCs are dead.")
            self:FireOutputs("OnAllSpawnedDead", nil, self)
            if self.OnAllSpawnedDead ~= nil then self:OnAllSpawnedDead() end
        end
    end
end

function ENT:DispatchSpawn(ent)
    DbgPrint(self, "ENT:DispatchSpawn", ent)
    if not IsValid(ent) then return end
    ent:Spawn()
    -- Check again, spawn can remove the ent.
    if not IsValid(ent) then return end
end

function ENT:DispatchActivate(ent)
    DbgPrint(self, "ENT:DispatchActivate", ent)
    if not IsValid(ent) then return end
    ent:Activate()
end

function ENT:GetChildSquadName()
    return ""
end

function ENT:AssignScaledSquad(ent)
    local baseName = self:GetChildSquadName()
    if baseName == nil or baseName == "" then return end
    local index = 1
    local squadName = baseName
    while (ScaledSquadMembers[squadName] or 0) >= SCALED_SQUAD_SIZE do
        index = index + 1
        squadName = baseName .. "_" .. index
    end

    ScaledSquadMembers[squadName] = (ScaledSquadMembers[squadName] or 0) + 1
    ent:SetKeyValue("squadname", squadName)
    ent:CallOnRemove("LambdaScaledSquad", function()
        local count = ScaledSquadMembers[squadName]
        if count ~= nil then
            ScaledSquadMembers[squadName] = math.max(count - 1, 0)
        end
    end)
end

function ENT:TrackClassChild(ent)
    local class = ent:GetClass()
    MakerChildrenPerClass[class] = (MakerChildrenPerClass[class] or 0) + 1
    ent:CallOnRemove("LambdaMakerClassCount", function()
        local count = MakerChildrenPerClass[class]
        if count ~= nil then
            MakerChildrenPerClass[class] = math.max(count - 1, 0)
        end
    end)
end

function ENT:ChildPreSpawn(ent)
    self:TrackClassChild(ent)
    if self:ShouldScale() == false then return end
    self:AssignScaledSquad(ent)
end

function ENT:ChildPostSpawn(ent)
    -- TODO: Check if ent is stuck and remove it.
    local maker = self
    -- Usually the entities would do that based on npc_template_maker but we are not C++ the object where it could call it.
    ent:CallOnRemove(self, function(npc)
        if IsValid(maker) then
            DbgPrint("NPC (" .. tostring(npc) .. ") dead, notifying npc_maker: " .. tostring(maker))
            self:DeathNotice(npc)
        end
    end)

    -- HACKHACK: Some of the weapons appear to have EF_NODRAW set, that shouldn't be the case.
    local wep = ent:GetActiveWeapon()
    if IsValid(wep) then wep:RemoveEffects(EF_NODRAW) end
    DbgPrint(self, "Created new NPC: " .. tostring(ent))
end

function ENT:UpdateScaling()
    DbgPrint(self, "ENT:UpdateScaling", ent)
    local maxCount = self:GetNWVar("MaxNPCCount")
    if self:HasSpawnFlags(SF_NPCMAKER_INF_CHILD) == false and maxCount == 1 and self:GetNWVar("CreatedCount") == maxCount then
        -- From this point on only spawn when not visible.
        DbgPrint(self, "Adjusted flags, hiding from player, CreatedCount == 1 and MaxNPCCount == 1")
        self:AddSpawnFlags(SF_NPCMAKER_HIDEFROMPLAYER)
    end

    self.CachedMaxNPCCount = nil
    self.CachedMaxLiveChildren = nil
end

function ENT:MakeNPC()
    -- Override me.
    DbgPrint(self, "ENT:MakeNPC", ent)
end

function ENT:GetNPCClass()
    DbgPrint(self, "ENT:GetNPCClass", ent)
    return ""
end

function ENT:UpdateTransmitState()
    return TRANSMIT_NEVER
end
