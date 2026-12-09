if SERVER then
    AddCSLuaFile()
end

ENT.Base = "lambda_entity"
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true
DEFINE_BASECLASS("lambda_entity")

local CLOSE_DELAY = 1.5

local CRATE_TYPES = {
    [0] = {
        Model = "models/items/ammocrate_pistol.mdl",
        Ammo = "Pistol",
        Amount = 300
    },
    [1] = {
        Model = "models/items/ammocrate_smg1.mdl",
        Ammo = "SMG1",
        Amount = 300
    },
    [2] = {
        Model = "models/items/ammocrate_ar2.mdl",
        Ammo = "AR2",
        Amount = 300
    },
    [3] = {
        Model = "models/items/ammocrate_rockets.mdl",
        Ammo = "RPG_Round",
        Amount = 3
    },
    [4] = {
        Model = "models/items/ammocrate_buckshot.mdl",
        Ammo = "Buckshot",
        Amount = 120
    },
    [5] = {
        Model = "models/items/ammocrate_grenade.mdl",
        Ammo = "Grenade",
        Amount = 5,
        Weapon = "weapon_frag"
    },
    [6] = {
        Model = "models/items/ammocrate_smg1.mdl",
        Ammo = "357",
        Amount = 50
    },
    [7] = {
        Model = "models/items/ammocrate_smg1.mdl",
        Ammo = "XBowBolt",
        Amount = 50
    },
    [8] = {
        Model = "models/items/ammocrate_ar2.mdl",
        Ammo = "AR2AltFire",
        Amount = 3
    },
    [9] = {
        Model = "models/items/ammocrate_smg2.mdl",
        Ammo = "SMG1_Grenade",
        Amount = 5
    }
}

function ENT:PreInitialize()
    BaseClass.PreInitialize(self)
    self:SetupOutput("OnUsed")

    self:SetupNWVar("AmmoType", "int", {
        Default = 0,
        KeyValue = "AmmoType"
    })
end

function ENT:GetCrateData()
    return CRATE_TYPES[self:GetNWVar("AmmoType", 0)] or CRATE_TYPES[0]
end

function ENT:Initialize()
    BaseClass.Initialize(self)
    if CLIENT then return end
    self:SetModel(self:GetCrateData().Model)
    self:SetMoveType(MOVETYPE_NONE)
    self:PhysicsInitStatic(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    self.IdleSequence = self:LookupSequence("idle")
    self.OpenSequence = self:LookupSequence("Open")
    self.CloseSequence = self:LookupSequence("Close")
    self:ResetSequence(self.IdleSequence)
    self:SetBodygroup(1, 1)
    self:SetPlaybackRate(0)
    self:SetCycle(0)
    self.CloseTime = CurTime()
    self.PickupFired = false
    self.Pending = {}
    self.Served = {}
end

if CLIENT then
    function ENT:Draw(flags)
        self:DrawModel(flags)
    end
end

if SERVER then
    local function GetAmmoMax(ammoName)
        if GAMEMODE:GetSetting("limit_default_ammo") == true then
            local maxConVar = GAMEMODE.MAX_AMMO_DEF[ammoName]
            if maxConVar ~= nil then return maxConVar:GetInt() end
        end

        return game.GetAmmoMax(game.GetAmmoID(ammoName))
    end

    function ENT:CanGiveTo(ply)
        local data = self:GetCrateData()
        if data.Weapon ~= nil and ply:HasWeapon(data.Weapon) == false then return true end

        return ply:GetAmmoCount(data.Ammo) < GetAmmoMax(data.Ammo)
    end

    function ENT:GiveTo(ply)
        local data = self:GetCrateData()
        self.Served[ply] = true

        if data.Weapon ~= nil and ply:HasWeapon(data.Weapon) == false and IsValid(ply:Give(data.Weapon, true)) then
            self:SetBodygroup(1, 0)
        end

        if ply:GiveAmmo(data.Amount, data.Ammo) ~= 0 then
            self:SetBodygroup(1, 0)
        end
    end

    function ENT:IsBlocked()
        local pos = self:GetPos()
        local mins, maxs = self:WorldSpaceAABB()
        local start = Vector(pos.x, pos.y, pos.z + (maxs.z - mins.z))
        local hullMins = (mins - pos) * 0.2
        local hullMaxs = (maxs - pos) * 0.2
        hullMins.z = pos.z - start.z

        local tr = util.TraceHull({
            start = start,
            endpos = start,
            mins = hullMins,
            maxs = hullMaxs,
            mask = MASK_SOLID,
            filter = self
        })

        return tr.StartSolid or tr.AllSolid
    end

    function ENT:PlaySequence(seq)
        self:ResetSequence(seq)
        self:SetCycle(0)
        self:SetPlaybackRate(1)
    end

    function ENT:Use(activator, caller, useType, value)
        if not IsValid(activator) or not activator:IsPlayer() then return end
        self:FireOutputs("OnUsed", nil, activator)
        if self.Pending[activator] == true then return end

        if self.Served[activator] == true or self:CanGiveTo(activator) == false then
            activator:EmitSound("HL2Player.UseDeny")

            return
        end

        if self:GetSequence() ~= self.OpenSequence then
            if self:IsBlocked() then
                activator:EmitSound("HL2Player.UseDeny")

                return
            end
            self:PlaySequence(self.OpenSequence)
            self:EmitSound("AmmoCrate.Open")
            self.PickupFired = false
            self:NextThink(CurTime())
        end

        if self.PickupFired == true then
            self:GiveTo(activator)
        else
            self.Pending[activator] = true
        end

        self.CloseTime = CurTime() + CLOSE_DELAY
    end

    function ENT:HandleAnimEvent(event, eventTime, cycle, type, options)
        if util.GetAnimEventNameByID(event) ~= "AE_AMMOCRATE_PICKUP_AMMO" then return end
        self.PickupFired = true

        for ply in pairs(self.Pending) do
            if IsValid(ply) then
                self:GiveTo(ply)
            end
        end

        self.Pending = {}

        return true
    end

    function ENT:Think()
        local curTime = CurTime()
        local seq = self:GetSequence()

        if seq == self.OpenSequence then
            if self.CloseTime <= curTime then
                self.Pending = {}
                self.Served = {}
                self:PlaySequence(self.CloseSequence)
            end
        elseif seq == self.CloseSequence then
            if self:GetCycle() >= 1 then
                self:EmitSound("AmmoCrate.Close")
                self:ResetSequence(self.IdleSequence)
                self:SetBodygroup(1, 1)
                self:NextThink(curTime + 10)

                return true
            end
        else
            self:NextThink(curTime + 10)

            return true
        end

        self:NextThink(curTime + 0.1)

        return true
    end

    function ENT:OnTakeDamage(dmginfo)
        local attacker = dmginfo:GetAttacker()
        if not IsValid(attacker) or not attacker:IsPlayer() then return 0 end
        local weapon = attacker:GetActiveWeapon()

        if IsValid(weapon) and weapon:GetClass() == "weapon_crowbar" then
            attacker:EmitSound("HL2Player.Use")
            self:Use(attacker, attacker, USE_TOGGLE, 0)
        end

        return 0
    end
end
