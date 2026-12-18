if SERVER then
    AddCSLuaFile()
end

local DbgPrint = GetLogging("Difficulty")
local player = player
local IsValid = IsValid
DMG_SCALE_PVN = 1
DMG_SCALE_NVP = 2
DMG_SCALE_PVP = 3
DMG_SCALE_NVN = 4

local PROFICIENCY_NAME = {
    [WEAPON_PROFICIENCY_POOR] = "Poor",
    [WEAPON_PROFICIENCY_AVERAGE] = "Average",
    [WEAPON_PROFICIENCY_GOOD] = "Good",
    [WEAPON_PROFICIENCY_VERY_GOOD] = "Very Good",
    [WEAPON_PROFICIENCY_PERFECT] = "Perfect"
}

cvars.AddChangeCallback("lambda_difficulty", function(cvar, oldVal, newVal)
    GAMEMODE:ResetMetrics()
    GAMEMODE:AdjustDifficulty()
end, "LambdaDifficulty")

function GM:InitializeDifficulty()
    DbgPrint("GM:InitializeDifficulty")
    self.RoundNumber = 0
    self.PlayerDeaths = 1
    self.PlayerKills = 1
    self.PlayerBulletsFired = 0
    self.PlayerFitness = 1
    self.PlayerFitnessScale = 0.2
    self.NPCDeaths = 1
    self.NPCKills = 1
    self.NPCFitness = 1
    self.NPCBulletsFired = 0
    self.NPCAwareness = 0
    self.NPCDamage = 1
    self.PlayerDamage = 1
    self.RoundsLost = 1
    self.RoundsWon = 1
    self:InitDifficultySettings()
end

function GM:InitDifficultySettings()
    local difficulties = {}

    for k, v in pairs(self:GetDifficultyData()) do
        difficulties[k] = v.Name
    end

    self:AddSetting("difficulty", {
        Category = "SERVER",
        Group = "Game",
        NiceName = "#GM_DIFFICULTY",
        Description = "#GM_DIFFICULTY_DESC",
        Type = "int",
        Default = 2, -- Normal, TODO: Allow the game type to specify the default.
        Flags = bit.bor(0, FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED),
        Extra = {
            Type = "combo",
            Choices = difficulties
        }
    })
end

function GM:SaveTransitionDifficulty(data)
end

function GM:LoadTransitionDifficulty(data)
end

function GM:RegisterRoundLost()
    self.RoundsLost = self.RoundsLost + 1
end

function GM:RegisterRoundWon()
    self.RoundsWon = self.RoundsWon + 1
end

function GM:GetDifficulty()
    return self:GetSetting("difficulty")
end

function GM:GetDifficultyData()
    return self:CallGameTypeFunc("GetDifficultyData")
end

function GM:GetDifficultyText(d)
    if d == nil then
        d = self:GetDifficulty()
    end

    local entries = self:GetDifficultyData()
    local entry = entries[d]

    if entry == nil then
        error("Invalid difficulty parameter: " .. tostring(d))
    end

    return entry.Name
end

function GM:GetCurrentDifficultyData()
    local difficulty = self:GetSetting("difficulty")
    local entries = self:GetDifficultyData()
    local entry = entries[difficulty]

    return entry
end

function GM:GetDifficultyDamageScale(type)
    local data = self:GetCurrentDifficultyData()
    if data == nil then return 1 end

    return data.DamageScale[type]
end

function GM:GetDifficultyNPCHitgroupDamageScale(group)
    local data = self:GetCurrentDifficultyData()
    if data == nil then return 1 end

    return data.HitgroupNPCDamageScale[group]
end

function GM:GetDifficultyWeaponProficiency()
    local data = self:GetCurrentDifficultyData()
    if data == nil then return WEAPON_PROFICIENCY_GOOD end

    return data.Proficiency
end

function GM:GetDifficultyWeaponProficiencyText()
    local proficiency = self:GetDifficultyWeaponProficiency()

    return PROFICIENCY_NAME[proficiency]
end

function GM:GetDifficultyPlayerHitgroupDamageScale(group)
    local data = self:GetCurrentDifficultyData()
    if data == nil then return 1.0 end --error("Invalid difficulty selected")

    return data.HitgroupPlayerDamageScale[group]
end

-- Returns the scale the game should base on player count.
function GM:GetNPCSpawningScale()
    local data = self:GetCurrentDifficultyData()
    if data == nil then return 0 end

    return data.NPCSpawningScale
end

local lambda_simulate_high_playercount = GetConVar("lambda_simulate_high_playercount") or CreateConVar("lambda_simulate_high_playercount", "0", FCVAR_REPLICATED, "Simulate a high player count for NPC maker scaling")
local SIMULATED_PLAYER_COUNT = 35
local SOFT_CAP_PLAYERS = 24
local SOFT_CAP_MULT = 6.0
local TAIL_BASE = 1.0

function GM:GetScalingPlayerCount()
    if lambda_simulate_high_playercount:GetBool() then
        return SIMULATED_PLAYER_COUNT
    end
    return player.GetCount()
end

function GM:GetNPCScaleMultiplier(tightness)
    tightness = tightness or 1.0
    local pc = math.max(self:GetScalingPlayerCount(), 1)
    local soft = math.min(pc, SOFT_CAP_PLAYERS)
    local tail = math.max(pc - SOFT_CAP_PLAYERS, 0)
    local targetMult = 1 + (SOFT_CAP_MULT - 1) * tightness
    local linear = 1 + (soft - 1) * ((targetMult - 1) / (SOFT_CAP_PLAYERS - 1))
    local extra = math.sqrt(tail) * TAIL_BASE * tightness
    return linear + extra
end

if SERVER then
    LAMBDA_BOSS_HIT_BASE = LAMBDA_BOSS_HIT_BASE or {}

    function GM:GetBossDamageScale()
        return 1 / self:GetNPCScaleMultiplier(self:GetNPCSpawningScale())
    end

    function GM:ScaleBossDamage(npc, dmginfo)
        local bosses = self:GetGameTypeData("BossNPCClasses")
        if bosses == nil then return end
        local boss = bosses[npc:GetClass()]
        if boss == nil or boss.DamageType == nil then return end
        if boss.DamageType ~= 0 and dmginfo:IsDamageType(boss.DamageType) == false then return end
        dmginfo:ScaleDamage(self:GetBossDamageScale())
    end

    function GM:UpdateBossDurability()
        local multiplier = self:GetNPCScaleMultiplier(self:GetNPCSpawningScale())
        if LAMBDA_BOSS_HIT_MULTIPLIER == multiplier then return end
        LAMBDA_BOSS_HIT_MULTIPLIER = multiplier
        local bosses = self:GetGameTypeData("BossNPCClasses")
        if bosses == nil then return end
        for _, boss in pairs(bosses) do
            for _, name in ipairs(boss.HitConVars or {}) do
                local cvar = GetConVar(name)
                if cvar == nil then continue end
                local base = LAMBDA_BOSS_HIT_BASE[name]
                if base == nil then
                    base = cvar:GetFloat()
                    LAMBDA_BOSS_HIT_BASE[name] = base
                end

                local value = math.ceil(base * multiplier)
                if cvar:GetInt() ~= value then
                    RunConsoleCommand(name, tostring(value))
                end
            end
        end
    end
end

function GM:AdjustDifficulty()
    if player.GetCount() == 0 then return end -- calling game.SetSkilLLevel can crash if gamesrules is nullptr, so we just use it once players are around.
    local difficulty = self:GetDifficulty()
    if difficulty == nil then return end
    DbgPrint("Difficulty Adjustment: " .. difficulty)
    local data = self:GetCurrentDifficultyData()
    if data == nil then return end

    if SERVER then
        game.SetSkillLevel(data.Skill)
        self:UpdateBossDurability()
        for k, v in pairs(self.EnemyNPCs or {}) do
            if IsValid(v) then
                self:AdjustNPCDifficulty(v, data)
            end
        end
    end
end

function GM:AdjustNPCDifficulty(npc, data)
    if data == nil then
        data = self:GetCurrentDifficultyData()
        if data == nil then return end
    end

    DbgPrint("Adjusting NPC difficulty: " .. tostring(npc) .. ", Prof: " .. data.Proficiency)
    npc:SetCurrentWeaponProficiency(data.Proficiency)
end