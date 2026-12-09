if SERVER then
    AddCSLuaFile()
end

local DbgPrint = GetLogging("Util")
local ents = ents
local IsValid = IsValid
local table = table
local CurTime = CurTime
local math_Clamp = math.Clamp
local math_Round = math.Round
local math_random = math.random
local bit_bxor = bit.bxor
local bit_lshift = bit.lshift
local bit_rshift = bit.rshift
local bit_band = bit.band

-- Any utility function should go in here.
if SERVER then
    function TriggerOutputs(outputs)
        DbgPrint("Firing outputs")

        for _, out in pairs(outputs) do
            local entname = out[1] or ""
            local cmd = out[2] or ""
            local delay = out[3] or 0
            local param = out[4] or ""
            local targetents = ents.FindByName(entname) or {}
            local times = -1

            for k, v in pairs(targetents) do
                DbgPrint("Firing " .. tostring(v) .. "(" .. tostring(entname) .. ") -> Cmd: " .. tostring(cmd) .. ", Delay: " .. tostring(delay) .. ", Param: " .. tostring(param) .. ", Times: " .. tostring(times) .. ")")
                v:Fire(cmd, param, delay)
            end
        end
    end

    function util.TriggerOutputs(outputs, activator, caller, parameter, this)
        local count = table.Count(outputs)

        if count > 0 then
            DbgPrint("Firing " .. tostring(count) .. " outputs")
        end

        local removedOutput = false

        for k, data in pairs(outputs) do
            local out = string.Split(data[1], ",")
            local entname = out[1] or ""
            local cmd = out[2] or ""
            local param = parameter

            if out[3] and out[3] ~= "" then
                param = string.Trim(out[3])
            end

            if IsEntity(param) and IsValid(param) then
                param = param:GetName()
            end

            param = param or ""
            local delay = tonumber(out[4] or 0)
            local times = tonumber(out[5] or "-1")
            local called = data[2] + 1
            outputs[k][2] = called
            local callerName = ""

            if IsValid(caller) then
                callerName = caller:GetName()
            end

            DbgPrint("Output: (Caller: " .. tostring(caller) .. ", " .. callerName .. ") -> (Target: " .. tostring(entname) .. ", Cmd: " .. tostring(cmd) .. ", Delay:" .. tostring(delay) .. ", Param:" .. tostring(param) .. ", Times: " .. tostring(times) .. ")")

            local triggerOutput = function()
                local targetents

                if entname == "!activator" then
                    targetents = {activator}
                elseif entname == "!caller" then
                    targetents = {caller}
                elseif entname == "!self" then
                    targetents = {this}
                elseif entname == "!player" or entname == "player" then
                    targetents = util.GetAllPlayers()
                elseif entname == "!pvsplayer" then
                    ErrorNoHalt("Unhandled output targetname: " .. entname)
                    targetents = {}
                else
                    targetents = ents.FindByName(entname)
                end

                if #targetents == 0 then
                    DbgPrint("Unable to find target entity: " .. entname)
                end

                for _, ent in pairs(targetents) do
                    if IsValid(ent) then
                        DbgPrint("Firing " .. tostring(ent) .. "(" .. tostring(entname) .. ") -> Cmd: " .. tostring(cmd) .. ", Delay: " .. tostring(delay) .. ", Param: " .. tostring(param) .. ", Times: " .. tostring(times) .. ")")
                        ent:Input(cmd, activator, caller, param)
                    else
                        DbgPrint("Firing Output: Ent (" .. tostring(entname) .. ") is invalid, can not trigger output!")
                    end
                end
            end

            util.EnqueueOutput(triggerOutput, CurTime() + delay, data[1])

            if times > 0 and called >= times then
                --DbgPrint("Removing output")
                outputs[k] = nil
                removedOutput = true
            end
        end

        return outputs, removedOutput
    end

    function util.SimpleTriggerOutputs(outputs, activator, caller, parameter, myself)
        --DbgPrint("Firing " .. tostring(table.Count(outputs)) .. " outputs")
        for k, data in pairs(outputs) do
            local out = string.Split(data, ",")
            local entname = out[1] or ""
            local cmd = out[2] or ""
            local param = parameter

            if out[3] and out[3] ~= "" then
                param = string.Trim(out[3])
            end

            if IsEntity(param) and IsValid(param) then
                param = param:GetName()
            end

            param = param or ""
            local delay = tonumber(out[4] or 0)
            local times = tonumber(out[5] or "-1")
            local called = 1

            --[k].Times = outputs[k].Times or times
            --times = outputs[k].Times
            --DbgPrint("Output: (Caller: " .. tostring(caller) .. ", " .. caller:GetName() .. ") -> (Target: " .. tostring(entname) .. ", Cmd: " .. cmd .. ", Delay:" .. tostring(delay) .. ", Param:" .. param .. ", Times: " .. tostring(times) .. ")")
            util.EnqueueOutput(function()
                local targetents

                if entname == "!activator" then
                    targetents = {activator}
                elseif entname == "!caller" then
                    targetents = {caller}
                elseif entname == "!self" then
                    targetents = {myself}
                elseif entname == "!player" or entname == "player" then
                    targetents = util.GetAllPlayers()
                elseif entname == "!pvsplayer" then
                    ErrorNoHalt("Unhandled output targetname: " .. entname)
                    targetents = {}
                else
                    targetents = ents.FindByName(entname)
                end

                for _, ent in pairs(targetents) do
                    if IsValid(ent) then
                        DbgPrint("Firing " .. tostring(ent) .. "(" .. entname .. ") -> Cmd: " .. cmd .. ", Delay: " .. tostring(delay) .. ", Param: " .. param .. ", Times: " .. tostring(times) .. ")")
                        ent:Input(cmd, activator, caller, param)
                    else
                        if false then
                            DbgPrint("Firing Output: Ent (" .. tostring(entname) .. ") is invalid, can not trigger output!")
                        end
                    end
                end
            end, CurTime() + delay)

            if times > 0 and called >= times then
                --DbgPrint("Removing output")
                outputs[k] = nil
            end
        end

        return outputs
    end

    local ENTITY_OUTPUTS = {
        ["OnAnimationBegun"] = true,
        ["OnAnimationDone"] = true,
        ["OnIgnite"] = true,
        ["OnBreak"] = true,
        ["OnTakeDamage"] = true,
        ["OnHealthChanged"] = true,
        ["OnPhysCannonDetach"] = true,
        ["OnPhysCannonAnimatePreStarted"] = true,
        ["OnPhysCannonAnimatePullStarted"] = true,
        ["OnPhysCannonAnimatePostStarted"] = true,
        ["OnPhysCannonPullAnimFinished"] = true,
        ["OnUser1"] = true,
        ["OnUser2"] = true,
        ["OnUser3"] = true,
        ["OnUser4"] = true,
        ["OnKilled"] = true,
        ["OnDeploy"] = true,
        ["OnTipped"] = true,
        ["OnMotionEnabled"] = true,
        ["OnAwakened"] = true,
        ["OnPhysGunOnlyPickup"] = true,
        ["OnPhysGunPickup"] = true,
        ["OnPlayerPickup"] = true,
        ["OnPlayerTouch"] = true,
        ["OnPhysGunDrop"] = true,
        ["OnPlayerUse"] = true,
        ["OnHitByTank"] = true,
        ["OnFinishInteractWithObject"] = true,
        ["OnDamaged"] = true,
        ["OnDeath"] = true,
        ["OnHalfHealth"] = true,
        ["OnHalfEmpty"] = true,
        ["OnEmpty"] = true,
        ["OnFull"] = true,
        ["OnHearWorld"] = true,
        ["OnCacheInteraction"] = true,
        ["OnNPCPickup"] = true,
        ["OnHearPlayer"] = true,
        ["OnHearCombat"] = true,
        ["OnFoundEnemy"] = true,
        ["OnLostEnemyLOS"] = true,
        ["OnLostEnemy"] = true,
        ["OnFoundPlayer"] = true,
        ["OnLostPlayerLOS"] = true,
        ["OnLostPlayer"] = true,
        ["OnDamagedByPlayer"] = true,
        ["OnDamagedByPlayerSquad"] = true,
        ["OnDenyCommanderUse"] = true,
        ["OnWake"] = true,
        ["OnSpawnNPC"] = true,
        ["OnSpawn"] = true,
        ["OnAllSpawned"] = true,
        ["OnAllLiveChildrenDead"] = true,
        ["ImpactForce"] = true,
        ["OnStartTouch"] = true,
        ["OnTrigger"] = true,
        ["OnTrigger1"] = true,
        ["OnTrigger2"] = true,
        ["OnTrigger3"] = true,
        ["OnTrigger4"] = true,
        ["OnTrigger5"] = true,
        ["OnTrigger6"] = true,
        ["OnTrigger7"] = true,
        ["OnTrigger8"] = true,
        ["OnTrigger9"] = true,
        ["OnTrigger10"] = true,
        ["OnTrigger11"] = true,
        ["OnTrigger12"] = true,
        ["OnTrigger13"] = true,
        ["OnTrigger14"] = true,
        ["OnTrigger15"] = true,
        ["OnTrigger16"] = true,
        ["OnStartTouchAll"] = true,
        ["OnEndTouch"] = true,
        ["OnEndTouchAll"] = true,
        ["OnEqualTo"] = true,
        ["OnGreaterThan"] = true,
        ["OnLessThan"] = true,
        ["OnNotEqualTo"] = true,
        ["NoValidActor"] = true,
        ["OnConditionsSatisfied"] = true,
        ["OnConditionsTimeout"] = true,
        ["OnIn"] = true,
        ["OnPressed"] = true,
        ["OnOut"] = true,
        ["OnUseLocked"] = true,
        ["OnBackgroundMap"] = true,
        ["OnLoadGame"] = true,
        ["OnMapSpawn"] = true,
        ["OnMapTransition"] = true,
        ["OnMultiNewMap"] = true,
        ["OnMultiNewRound"] = true,
        ["OnNewGame"] = true,
        ["OnGetValue"] = true,
        ["OnHitMax"] = true,
        ["OnHitMin"] = true,
        ["PlayerOff"] = true,
        ["PlayerOn"] = true,
        ["OnCompanionEnteredVehicle"] = true,
        ["OnCompanionExitedVehicle"] = true,
        ["OnHostileEnteredVehicle"] = true,
        ["OnHostileExitedVehicle"] = true,
        ["PressedAttack"] = true,
        ["PressedAttack2"] = true,
        ["AttackAxis"] = true,
        ["Attack2Axis"] = true,
        ["OnPass"] = true,
        ["OnChangeLevel"] = true,
    }

    function util.IsOutputValue(key)
        for k, v in pairs(ENTITY_OUTPUTS) do
            if k:iequals(key) then return true end
        end

        return false
    end

    function util.TracePlayerHull(ply, origin)
        local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
        local pos = origin or ply:GetPos()

        local tr = util.TraceHull({
            start = pos,
            endpos = pos + Vector(0, 0, 1),
            filter = function(ent) return not ent:IsPlayer() end,
            mins = mins,
            maxs = maxs,
            mask = MASK_PLAYERSOLID
        })

        return tr
    end

    -- NOTE: If we still get stuck we should perhaps decrease this.
    local STEP_SIZE = 1
    local STEP_ITERATIONS = 100

    local function GetPlayerLineTrace(ply, dir, space, useCenter, swap)
        local pos = ply:GetPos()

        if useCenter == true or useCenter == nil then
            pos = pos + ply:OBBCenter()
        end

        local startPos = pos + (dir * space)
        local endPos = pos

        if swap == true then
            --DbgPrint("Swapped")
            local tmp = startPos
            startPos = endPos
            endPos = tmp
        end

        local tr = util.TraceLine({
            start = startPos,
            endpos = endPos,
            filter = function(ent) return ent:IsPlayer() end,
            mask = MASK_DEADSOLID
        })

        tr.TotalFraction = tr.Fraction

        if tr.FractionLeftSolid > 0 then
            tr.TotalFraction = tr.TotalFraction + (1 - tr.FractionLeftSolid)
        end

        debugoverlay.Line(startPos, endPos, 5, Color(255, 0, 0), true)

        return tr
    end

    function util.PlayerUnstuck(ply)
        local mins, maxs = ply:OBBMins(), ply:OBBMaxs()
        local vecUp = Vector(0, 0, 1) --ply:GetUp()
        local vecRight = Vector(0, 1, 0) --ply:GetRight()
        local vecFwd = Vector(1, 0, 0) --ply:GetForward()
        local height = (maxs.z - mins.z) * 3
        local width = (maxs.y - mins.y) * 2
        local plyPos = ply:GetPos()
        local offset = Vector(0, 0, 0)
        --local i = 1
        local iterations = 0

        for i = 0, STEP_ITERATIONS do
            local tr = util.TracePlayerHull(ply)
            if tr.Fraction == 1 then break end

            local traces = {
                Up = GetPlayerLineTrace(ply, vecUp, height, true, true), -- z
                Down = GetPlayerLineTrace(ply, vecUp, -height, true, true), -- z
                Forward = GetPlayerLineTrace(ply, -vecFwd, width, true, true), -- x
                Back = GetPlayerLineTrace(ply, vecFwd, width, true, true), -- x
                Right = GetPlayerLineTrace(ply, vecRight, width, true, true), -- y
                Left = GetPlayerLineTrace(ply, -vecRight, width, true, true) -- y
            }

            if fractions == 6 then break end --DbgPrint("No more solving required")

            --DbgPrint("Left: " .. traces.Left.Fraction)
            --DbgPrint("Right: " .. traces.Right.Fraction)
            if traces.Left.TotalFraction > traces.Right.TotalFraction then
                offset.y = offset.y - (STEP_SIZE + traces.Left.TotalFraction)
                --DbgPrint("Moving to left")
            end

            if traces.Right.TotalFraction > traces.Left.TotalFraction then
                offset.y = offset.y + (STEP_SIZE + traces.Right.TotalFraction)
                --DbgPrint("Moving to right")
            end

            if traces.Forward.TotalFraction > traces.Back.TotalFraction then
                offset.x = offset.x - (STEP_SIZE + traces.Forward.TotalFraction)
                --DbgPrint("Moving forward")
            end

            if traces.Back.TotalFraction > traces.Forward.TotalFraction then
                offset.x = offset.x + (STEP_SIZE + traces.Back.TotalFraction)
                --DbgPrint("Moving back")
            end

            if traces.Up.TotalFraction > traces.Down.TotalFraction then
                offset.z = offset.z + (STEP_SIZE + traces.Up.TotalFraction)
                --DbgPrint("Moving Up")
            end

            if traces.Down.TotalFraction > traces.Up.TotalFraction then
                offset.z = offset.z - (STEP_SIZE + traces.Down.TotalFraction)
                --DbgPrint("Moving down")
            end

            ply:SetPos(plyPos + offset)
            iterations = iterations + 1
        end

        DbgPrint("Solved within " .. iterations .. " iterations")
    end

    function util.IsEntVisibleToPlayers(ent)
        for _, v in pairs(util.GetAllPlayers()) do
            if v:IsFlagSet(FL_NOTARGET) then continue end
            if v:Visible(ent) == true then return true end
        end

        return false
    end

    function util.IsPosVisibleToPlayers(pos)
        for _, v in pairs(util.GetAllPlayers()) do
            if v:IsFlagSet(FL_NOTARGET) then continue end
            if v:InsideViewCone(pos) == true and v:VisibleVec(pos) == true then return true end
        end

        return false
    end
else -- CLIENT
    function util.ScreenScaleH(n)
        return n * (ScrH() / 480)
    end

    function util.ScreenScaleW(n)
        return ScreenScale(n)
    end
end

local LAMBDA_CURRENT_TICK = 0
local LAMBDA_FUNCTION_QUEUE = {}
local LAMBDA_OUTPUT_QUEUE = {}

local function InsertFunctionDataToQueue(data)
    table.insert(LAMBDA_FUNCTION_QUEUE, data)
end

-- Output has to be sorted to have correct results.
local function InsertOutputDataToQueue(data)
    table.insert(LAMBDA_OUTPUT_QUEUE, data)
    table.SortByMember(LAMBDA_OUTPUT_QUEUE, "timestamp", true)
end

function util.RunNextFrame(func)
    InsertFunctionDataToQueue({
        func = func,
        thinkId = LAMBDA_CURRENT_TICK,
        timestamp = CurTime(),
        output = false
    })
end

function util.RunDelayed(func, ts)
    InsertFunctionDataToQueue({
        func = func,
        thinkId = LAMBDA_CURRENT_TICK,
        timestamp = ts or CurTime(),
        output = false
    })
end

function util.EnqueueOutput(func, ts, outputInfo)
    InsertOutputDataToQueue({
        func = func,
        thinkId = LAMBDA_CURRENT_TICK,
        timestamp = ts or CurTime(),
        output = true,
        outputInfo = outputInfo,
    })
end

function util.ResetFunctionQueue()
    LAMBDA_CURRENT_TICK = 0
    LAMBDA_FUNCTION_QUEUE = {}
end

function util.ResetOutputQueue()
    LAMBDA_OUTPUT_QUEUE = {}
end

local function ProcessQueue(queue)
    local k = 1

    while k <= #queue do
        local v = queue[k]

        if v.thinkId == LAMBDA_CURRENT_TICK then
            -- In case it was added before Think was called.
            k = k + 1
            continue
        end

        if CurTime() < v.timestamp then
            k = k + 1
            continue
        end

        table.remove(queue, k)
        v.func()
    end
end

hook.Add("Think", "LambdaRunNextFrame", function()
    ProcessQueue(LAMBDA_FUNCTION_QUEUE)
    ProcessQueue(LAMBDA_OUTPUT_QUEUE)
    LAMBDA_CURRENT_TICK = LAMBDA_CURRENT_TICK + 1
end)

function util.RandomFloat(min, max)
    return min + (math_random() * (max - min))
end

function util.RandomInt(min, max)
    -- This sucks, who cares tho.
    return math_Clamp(math_Round(math_random(min, max)), min, max)
end

local PLAYER_LIST_CACHE_TICK = 0
local PLAYER_LIST_CACHE = {}

function util.GetAllPlayers()
    local curTick = engine.TickCount()

    if PLAYER_LIST_CACHE_TICK ~= curTick then
        PLAYER_LIST_CACHE = player.GetAll()
        PLAYER_LIST_CACHE_TICK = curTick
    else
        local curCount = player.GetCount()

        if #PLAYER_LIST_CACHE ~= curCount then
            -- Ensure the cache is up to date at all times, this should rarerly
            -- to never happen.
            PLAYER_LIST_CACHE = player.GetAll()
        end
    end

    return PLAYER_LIST_CACHE
end

local function IsPlayerNearby(pos, ply, radius)
    if ply:Alive() == false then
        return false
    end
    if ply:GetPos():Distance(pos) <= radius then
        return true
    end
    return false
end

function util.IsPlayerNearby(entOrPos, radius)
    local pos = entOrPos

    if IsEntity(entOrPos) then
        pos = entOrPos:GetPos()
    end

    for _, ply in pairs(util.GetAllPlayers()) do
        if IsPlayerNearby(pos, ply, radius) then
            return true
        end
    end

    return false
end

local random_state = os.time()

function util.SetRandomSeed(seed)
    random_state = seed
end

-- Fast 32 bit random number generator.
function util.FastRandom(min, max)
    random_state = bit_bxor(random_state, bit_lshift(random_state, 13))
    random_state = bit_bxor(random_state, bit_rshift(random_state, 17))
    random_state = bit_bxor(random_state, bit_lshift(random_state, 5))

    local range = max - min + 1
    return (bit_band(random_state, 0x7fffffff) % range) + min
end

function util.EntityName(ent)
    local name = ent.GetName ~= nil and ent:GetName() or ""
    local entClass = ent.GetClass ~= nil and ent:GetClass() or ""
    local entIndex = ent:EntIndex()
    if name ~= "" then
        return "Entity [" .. tostring(entIndex) .. "][" .. entClass .. ", " .. name .. "]"
    else
        return "Entity [" .. tostring(entIndex) .. "][" .. entClass .. "]"
    end
end

local soundScriptCache = {}

local function GetSoundScript(name)
    local props = soundScriptCache[name]
    if props == nil then
        props = sound.GetProperties(name) or false
        soundScriptCache[name] = props
    end
    return props
end

function util.EmitSoundScript(ent, name, channel)
    local props = GetSoundScript(name)
    if props == false then return end

    local snd = props.sound
    if istable(snd) then snd = snd[math.random(#snd)] end

    local pitch = props.pitch
    if istable(pitch) then pitch = math.random(pitch[1], pitch[2]) end

    local volume = props.volume
    if istable(volume) then volume = math.Rand(volume[1], volume[2]) end

    ent:EmitSound(snd, props.level, pitch, volume, channel)
end

function util.StopSoundScript(ent, name)
    local props = GetSoundScript(name)
    if props == false then return end

    local snd = props.sound
    if istable(snd) then
        for _, v in ipairs(snd) do
            ent:StopSound(v)
        end
    else
        ent:StopSound(snd)
    end
end

local TRIGGER_PLANE_EPSILON = 0.01

local function GetTriggerPlanes(trigger)
    local mdl = trigger:GetModel() or ""
    if trigger.LambdaTriggerPlanesModel == mdl then return trigger.LambdaTriggerPlanes end
    local planes = false
    if string.sub(mdl, 1, 1) == "*" and trigger.GetBrushPlaneCount ~= nil then
        local count = trigger:GetBrushPlaneCount()
        if count > 0 then
            planes = {}
            local normals = {}
            for i = 0, count - 1 do
                local _, normal, dist = trigger:GetBrushPlane(i)
                local key = string.format("%.3f %.3f %.3f", normal.x, normal.y, normal.z)
                if normals[key] == true then
                    planes = false
                    break
                end

                normals[key] = true
                planes[#planes + 1] = {
                    Normal = normal,
                    Dist = dist
                }
            end
        end
    end

    trigger.LambdaTriggerPlanesModel = mdl
    trigger.LambdaTriggerPlanes = planes

    return planes
end

local TRIGGER_CONVEX_CACHE = {}

local function BuildTriggerConvex(verts)
    local mins = Vector(verts[1].pos)
    local maxs = Vector(verts[1].pos)
    local center = Vector(0, 0, 0)

    for _, v in ipairs(verts) do
        local p = v.pos
        mins.x = math.min(mins.x, p.x)
        mins.y = math.min(mins.y, p.y)
        mins.z = math.min(mins.z, p.z)
        maxs.x = math.max(maxs.x, p.x)
        maxs.y = math.max(maxs.y, p.y)
        maxs.z = math.max(maxs.z, p.z)
        center:Add(p)
    end

    center:Div(#verts)
    local planes = {}
    local seen = {}
    local edgeMap = {}

    local function AddEdge(p, q, planeKey)
        local ka = string.format("%.2f %.2f %.2f", p.x, p.y, p.z)
        local kb = string.format("%.2f %.2f %.2f", q.x, q.y, q.z)
        local key = ka < kb and (ka .. "|" .. kb) or (kb .. "|" .. ka)
        local edge = edgeMap[key]

        if edge == nil then
            edgeMap[key] = {
                A = p,
                B = q,
                Planes = {
                    [planeKey] = true
                },
                PlaneCount = 1,
                Count = 1
            }
        else
            if edge.Planes[planeKey] == nil then
                edge.Planes[planeKey] = true
                edge.PlaneCount = edge.PlaneCount + 1
            end

            edge.Count = edge.Count + 1
        end
    end

    for i = 1, #verts - 2, 3 do
        local a = verts[i].pos
        local b = verts[i + 1].pos
        local c = verts[i + 2].pos
        local normal = (b - a):Cross(c - a)

        if normal:LengthSqr() > 0.000001 then
            normal:Normalize()
            local dist = normal:Dot(a)

            if normal:Dot(center) > dist then
                normal:Mul(-1)
                dist = -dist
            end

            local key = string.format("%.3f %.3f %.3f %.1f", normal.x, normal.y, normal.z, dist)

            if seen[key] == nil then
                seen[key] = true
                planes[#planes + 1] = {
                    Normal = normal,
                    Dist = dist
                }
            end

            AddEdge(a, b, key)
            AddEdge(b, c, key)
            AddEdge(c, a, key)
        end
    end

    local edges = {}

    for _, edge in pairs(edgeMap) do
        if edge.PlaneCount > 1 or edge.Count == 1 then
            edges[#edges + 1] = {edge.A, edge.B}
        end
    end

    return {
        Mins = mins,
        Maxs = maxs,
        Planes = planes,
        Edges = edges
    }
end

local function GetTriggerConvexes(trigger)
    local mdl = trigger:GetModel() or ""
    local cached = TRIGGER_CONVEX_CACHE[mdl]
    if cached ~= nil then return cached end
    local convexes = false

    if SERVER and string.sub(mdl, 1, 1) == "*" then
        local probe = ents.Create("base_brush")

        if IsValid(probe) then
            probe:SetModel(mdl)
            probe:PhysicsInit(SOLID_VPHYSICS)
            local phys = probe:GetPhysicsObject()

            if IsValid(phys) then
                phys:EnableCollisions(false)
                local meshes = phys:GetMeshConvexes()

                if meshes ~= nil and #meshes > 0 then
                    convexes = {}

                    for _, verts in ipairs(meshes) do
                        if #verts >= 3 then
                            convexes[#convexes + 1] = BuildTriggerConvex(verts)
                        end
                    end
                end
            end

            probe:PhysicsDestroy()
            probe:Remove()
        end
    end

    TRIGGER_CONVEX_CACHE[mdl] = convexes

    return convexes
end

function util.GetTriggerConvexes(trigger)
    return GetTriggerConvexes(trigger)
end

local function IsBoxBehindPlanes(planes, localMins, localMaxs)
    for _, plane in ipairs(planes) do
        local n = plane.Normal
        local minDot = n.x * (n.x > 0 and localMins.x or localMaxs.x) + n.y * (n.y > 0 and localMins.y or localMaxs.y) + n.z * (n.z > 0 and localMins.z or localMaxs.z)
        if minDot > plane.Dist + TRIGGER_PLANE_EPSILON then return false end
    end

    return true
end

local function IsBoxInConvex(convex, localMins, localMaxs)
    if localMins.x > convex.Maxs.x or localMaxs.x < convex.Mins.x then return false end
    if localMins.y > convex.Maxs.y or localMaxs.y < convex.Mins.y then return false end
    if localMins.z > convex.Maxs.z or localMaxs.z < convex.Mins.z then return false end

    return IsBoxBehindPlanes(convex.Planes, localMins, localMaxs)
end

local function IsTouchingTrigger(trigger, ent)
    local entMins, entMaxs = ent:WorldSpaceAABB()
    local localMins = nil
    local localMaxs = nil
    for i = 0, 7 do
        local corner = Vector(bit.band(i, 1) ~= 0 and entMaxs.x or entMins.x, bit.band(i, 2) ~= 0 and entMaxs.y or entMins.y, bit.band(i, 4) ~= 0 and entMaxs.z or entMins.z)
        local localPos = trigger:WorldToLocal(corner)
        if localMins == nil then
            localMins = Vector(localPos)
            localMaxs = Vector(localPos)
        else
            localMins.x = math.min(localMins.x, localPos.x)
            localMins.y = math.min(localMins.y, localPos.y)
            localMins.z = math.min(localMins.z, localPos.z)
            localMaxs.x = math.max(localMaxs.x, localPos.x)
            localMaxs.y = math.max(localMaxs.y, localPos.y)
            localMaxs.z = math.max(localMaxs.z, localPos.z)
        end
    end

    local obbMins = trigger:OBBMins()
    local obbMaxs = trigger:OBBMaxs()
    if localMins.x > obbMaxs.x or localMaxs.x < obbMins.x then return false end
    if localMins.y > obbMaxs.y or localMaxs.y < obbMins.y then return false end
    if localMins.z > obbMaxs.z or localMaxs.z < obbMins.z then return false end

    local convexes = GetTriggerConvexes(trigger)

    if convexes ~= false then
        for _, convex in ipairs(convexes) do
            if IsBoxInConvex(convex, localMins, localMaxs) then return true end
        end

        return false
    end

    local planes = GetTriggerPlanes(trigger)
    if planes == false then return true end

    return IsBoxBehindPlanes(planes, localMins, localMaxs)
end

function util.TraceTriggerTouching(trigger, allEntities)
    local res = {}
    local candidates
    if allEntities == true then
        candidates = ents.GetAll()
    else
        local mins, maxs = trigger:WorldSpaceAABB()
        candidates = ents.FindInBox(mins, maxs)
    end

    for _, ent in ipairs(candidates) do
        if ent ~= trigger and IsTouchingTrigger(trigger, ent) then
            res[#res + 1] = ent
        end
    end

    return res
end
