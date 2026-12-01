if SERVER then
    AddCSLuaFile()
end

local DbgPrint = GetLogging("Player")
local CurTime = CurTime
local IsValid = IsValid
local bit_band = bit.band

function GM:WeaponHasAmmo(ply, wep)
    local primaryType = wep:GetPrimaryAmmoType()
    local secondaryType = wep:GetSecondaryAmmoType()
    if primaryType == -1 and secondaryType == -1 then return true end
    if wep:Clip1() > 0 or wep:Clip2() > 0 then return true end
    if primaryType ~= -1 and ply:GetAmmoCount(primaryType) > 0 then return true end
    if secondaryType ~= -1 and ply:GetAmmoCount(secondaryType) > 0 then return true end
    if wep:GetClass() == "weapon_slam" and wep:GetInternalVariable("m_bDetonatorArmed") == true then return true end
    return false
end

if SERVER then
    local function GetDamageValue(dmg)
        if isnumber(dmg) then return dmg end
        local cvar = GetConVar(dmg)
        if cvar == nil then return 0 end
        return cvar:GetFloat()
    end

    local WEAPON_PRIORITY_PENALTY =
    {
        ["weapon_frag"] = 100,
        ["weapon_bugbait"] = 100,
        ["weapon_crowbar"] = 100,
    }

    local DEFAULT_AMMO_DATA = {
        npcdmg = 0,
        plydmg = 0,
        dmgtype = 0,
    }

    function GM:GetWeaponScore(ply, wep)
        local primaryType = wep:GetPrimaryAmmoType()
        local secondaryType = wep:GetSecondaryAmmoType()
        local ammoDataPrimary = game.GetAmmoData(primaryType) or DEFAULT_AMMO_DATA
        local ammoDataSecondary = game.GetAmmoData(secondaryType) or DEFAULT_AMMO_DATA
        local dmgPrimary = GetDamageValue(ammoDataPrimary.npcdmg) + GetDamageValue(ammoDataPrimary.plydmg)
        if bit_band(ammoDataPrimary.dmgtype, DMG_BUCKSHOT) ~= 0 then dmgPrimary = dmgPrimary * 4 end
        local dmgSecondary = GetDamageValue(ammoDataSecondary.npcdmg) + GetDamageValue(ammoDataSecondary.plydmg)
        local bonusDual = (primaryType ~= -1 and secondaryType ~= -1) and 1 or 0
        local score = wep:GetWeight() * 3
        score = score + ((ply:GetAmmoCount(primaryType) * dmgPrimary) * 0.1) + ((ply:GetAmmoCount(secondaryType) * dmgSecondary) * 0.5) + bonusDual
        return score - (WEAPON_PRIORITY_PENALTY[wep:GetClass()] or 0)
    end

    local function IsDetonatorOnly(ply, wep)
        return wep:GetClass() == "weapon_slam" and ply:GetAmmoCount(wep:GetSecondaryAmmoType()) <= 0
    end

    function GM:GetNextBestWeapon(ply, exclude)
        local bestWep = nil
        local bestScore = nil
        for _, wep in ipairs(ply:GetWeapons()) do
            if wep ~= exclude and self:WeaponHasAmmo(ply, wep) == true and IsDetonatorOnly(ply, wep) == false then
                local score = self:GetWeaponScore(ply, wep)
                if bestScore == nil or score > bestScore then
                    bestWep = wep
                    bestScore = score
                end
            end
        end

        return bestWep
    end

    function GM:ShouldSwitchToWeapon(ply, wep)
        local activeWep = ply:GetActiveWeapon()
        if not IsValid(activeWep) then return true end
        if activeWep == wep then return false end
        if ply:GetInfoNum("cl_autowepswitch", 1) == 0 then return false end
        if self:WeaponHasAmmo(ply, wep) == false then return false end
        return wep:GetWeight() > activeWep:GetWeight()
    end

    function GM:SelectBestWeapon(ply, exclude)
        local betterWep = self:GetNextBestWeapon(ply, exclude)
        if IsValid(betterWep) then
            ply:SelectWeapon(betterWep:GetClass())
            return
        end

        ply:SwitchToDefaultWeapon()
    end

    local AMMO_DEPLETED_SOUND_AMMO = {
        ["Pistol"] = true,
        ["SMG1"] = true,
        ["AR2"] = true,
        ["357"] = true,
        ["Buckshot"] = true,
        ["XBowBolt"] = true,
    }

    local function UpdateAmmoDepletedSound(ply, plyTab, wep)
        if plyTab.PrimaryAmmoWeapon ~= wep then
            plyTab.PrimaryAmmoWeapon = wep
            plyTab.PrimaryAmmoTracked = IsValid(wep) and AMMO_DEPLETED_SOUND_AMMO[game.GetAmmoName(wep:GetPrimaryAmmoType()) or ""] == true
            plyTab.PrimaryAmmoCount = nil
        end

        if plyTab.PrimaryAmmoTracked ~= true then return end
        local primaryAmmo = math.max(wep:Clip1(), 0) + ply:GetAmmoCount(wep:GetPrimaryAmmoType())
        if primaryAmmo <= 0 and plyTab.PrimaryAmmoCount ~= nil and plyTab.PrimaryAmmoCount > 0 then
            local filter = RecipientFilter()
            filter:AddPlayer(ply)
            ply:EmitSound("hl1/fvox/ammo_depleted.wav", 75, 100, 0.5, CHAN_AUTO, 0, 0, filter)
        end

        plyTab.PrimaryAmmoCount = primaryAmmo
    end

    function GM:WeaponSwitchTick(ply)
        local plyTab = ply:GetTable()
        local wep = ply:GetActiveWeapon()
        UpdateAmmoDepletedSound(ply, plyTab, wep)
        if not IsValid(wep) or self:WeaponHasAmmo(ply, wep) == true then
            plyTab.AmmoDepletedWeapon = nil
            return
        end

        if plyTab.AmmoDepletedWeapon == wep then return end
        plyTab.AmmoDepletedWeapon = wep
        local primaryType = wep:GetPrimaryAmmoType()
        if primaryType == -1 or bit_band(game.GetAmmoDamageType(primaryType), DMG_BULLET) == 0 then return end
        self:OnPlayerAmmoDepleted(ply, wep)
    end

    function GM:OnPlayerAmmoDepleted(ply, wep)
        DbgPrint("Ammo Depleted: " .. tostring(ply) .. " - " .. tostring(wep))
        util.RunDelayed(function()
            -- Only switch if we are still holding the empty weapon.
            if ply:GetActiveWeapon() == wep then self:SelectBestWeapon(ply, wep) end
        end, CurTime() + 1.5)
    end
end
