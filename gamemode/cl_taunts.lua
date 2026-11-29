include("sh_taunts.lua")

local math_abs = math.abs
local math_cos = math.cos
local math_sin = math.sin
local math_rad = math.rad
local math_deg = math.deg
local math_min = math.min
local math_max = math.max
local math_sqrt = math.sqrt
local math_atan2 = math.atan2

--local DbgPrint = GetLogging("Taunts")
local TauntSelection = false
local DirX, DirY = 0, 0
local OpenCategory = nil
local SelectedCategory = nil
local SelectedTaunt = nil
local BackSelected = false
local OpenTime = 0
local LastAnimTime = 0
local SubAnim = 0
local AnimCategory = nil
local CategoryHover = { 0, 0, 0, 0 }
local LineHover = {}
local LineHoverCategory = nil
local BackHover = 0

local MENU_ANIM_TIME = 0.12
local SUB_ANIM_TIME = 0.15
local HOVER_ANIM_TIME = 0.08
local HOVER_OFFSET = 8
local FILL_FADE = 16

local INNER_MIN = 50
local INNER_MAX = 150
local OUTER_MIN = 160
local OUTER_MAX = 270
local LABEL_OFFSET = 12
local LABEL_MARGIN = 8
local CATEGORY_FONT_SIZE = 20
local LINE_FONT_SIZE = 18
local MOUSE_SCALE = 0.5
local DIR_DEADZONE = 12
local OPEN_RADIUS = 90
local OPEN_THRESHOLD = 80
local CATEGORY_ANGLES = { -90, 0, 90, 180 }
local CATEGORY_HALF_SPAN = 45
local LINE_STEP_MAX = 40
local LINE_ARC_MAX = 240
local BACK_HALF_SPAN = 45
local ARC_SEGMENT = 5

local COLOR_BG = Color(0, 0, 0, 160)
local COLOR_SELECTED = Color(255, 160, 0, 190)
local COLOR_FILL = Color(255, 210, 90, 110)
local COLOR_TEXT = Color(255, 255, 255, 255)
local COLOR_TEXT_SELECTED = Color(255, 200, 80, 255)
local EMPTY_ALPHA = 0.4
local INACTIVE_ALPHA = 0.35

local function CreateTauntFonts(scale)
    surface.CreateFont("TauntFont", {
        font = "Arial",
        size = math_max(12, math.floor(LINE_FONT_SIZE * scale)),
        weight = 600,
        blursize = 0,
        antialias = true,
        shadow = true,
        outline = false
    })

    surface.CreateFont("TauntFont2", {
        font = "Arial",
        size = math_max(12, math.floor(CATEGORY_FONT_SIZE * scale)),
        weight = 700,
        blursize = 0,
        antialias = true,
        shadow = true,
        outline = false
    })
end

local Layout = nil

local function NormalizeAngle(a)
    a = a % 360
    if a > 180 then a = a - 360 end
    return a
end

local function BuildSector(cx, cy, r1, r2, a1, a2)
    local polys = {}
    local a = a1
    while a < a2 do
        local b = math_min(a + ARC_SEGMENT, a2)
        local ra, rb = math_rad(a), math_rad(b)
        local ca, sa, cb, sb = math_cos(ra), math_sin(ra), math_cos(rb), math_sin(rb)
        table.insert(polys, {
            { x = cx + ca * r1, y = cy + sa * r1 },
            { x = cx + ca * r2, y = cy + sa * r2 },
            { x = cx + cb * r2, y = cy + sb * r2 },
            { x = cx + cb * r1, y = cy + sb * r1 },
        })
        a = b
    end
    return polys
end

local function DrawSector(polys, r, g, b, a)
    surface.SetDrawColor(r, g, b, a)
    for i = 1, #polys do
        surface.DrawPoly(polys[i])
    end
end

local function Mix(a, b, t)
    return a + (b - a) * t
end

local function Approach(cur, target, step)
    if cur < target then return math_min(cur + step, target) end
    return math_max(cur - step, target)
end

local function EaseOut(t)
    local inv = 1 - t
    return 1 - inv * inv * inv
end

local function DrawBlendedSector(polys, t)
    DrawSector(polys, Mix(COLOR_BG.r, COLOR_SELECTED.r, t), Mix(COLOR_BG.g, COLOR_SELECTED.g, t), Mix(COLOR_BG.b, COLOR_SELECTED.b, t), Mix(COLOR_BG.a, COLOR_SELECTED.a, t))
end

local function DrawCenteredText(text, font, x, y, t)
    surface.SetFont(font)
    local w, h = surface.GetTextSize(text)
    surface.SetTextColor(Mix(COLOR_TEXT.r, COLOR_TEXT_SELECTED.r, t), Mix(COLOR_TEXT.g, COLOR_TEXT_SELECTED.g, t), Mix(COLOR_TEXT.b, COLOR_TEXT_SELECTED.b, t), 255)
    surface.SetTextPos(x - w * 0.5, y - h * 0.5)
    surface.DrawText(text)
end

local function PushOffset(angle, amount)
    local rad = math_rad(angle)
    local m = Matrix()
    m:Translate(Vector(math_cos(rad) * amount, math_sin(rad) * amount, 0))
    cam.PushModelMatrix(m, true)
end

local function PushScale(cx, cy, s)
    local m = Matrix()
    m:Translate(Vector(cx, cy, 0))
    m:Scale(Vector(s, s, 1))
    m:Translate(Vector(-cx, -cy, 0))
    cam.PushModelMatrix(m, true)
end

local function GetLineStep(count)
    return math_min(LINE_STEP_MAX, LINE_ARC_MAX / count)
end

local function GetLineAngle(categoryId, index, count)
    local step = GetLineStep(count)
    return CATEGORY_ANGLES[categoryId] - (step * (count - 1) * 0.5) + (step * (index - 1))
end

local function GetLayout()
    local w, h = ScrW(), ScrH()
    if Layout ~= nil and Layout.W == w and Layout.H == h then return Layout end
    local scale = h / 1080
    local cx, cy = w * 0.5, h * 0.5
    CreateTauntFonts(scale)
    Layout = {
        W = w,
        H = h,
        Scale = scale,
        CX = cx,
        CY = cy,
        Categories = {},
        Back = {},
        Lines = {},
    }
    local mid = (INNER_MIN + INNER_MAX) * 0.5 * scale
    local outerMid = (OUTER_MIN + OUTER_MAX) * 0.5 * scale
    for id, base in ipairs(CATEGORY_ANGLES) do
        local rad = math_rad(base)
        Layout.Categories[id] = {
            Polys = BuildSector(cx, cy, INNER_MIN * scale, INNER_MAX * scale, base - CATEGORY_HALF_SPAN + 1, base + CATEGORY_HALF_SPAN - 1),
            LabelX = cx + math_cos(rad) * mid,
            LabelY = cy + math_sin(rad) * mid,
            Angle = base,
            A1 = base - CATEGORY_HALF_SPAN + 1,
            A2 = base + CATEGORY_HALF_SPAN - 1,
            R1 = INNER_MIN * scale,
            R2 = INNER_MAX * scale,
        }
        local back = base + 180
        local backRad = math_rad(back)
        Layout.Back[id] = {
            Polys = BuildSector(cx, cy, OUTER_MIN * scale, OUTER_MAX * scale, back - BACK_HALF_SPAN + 1, back + BACK_HALF_SPAN - 1),
            LabelX = cx + math_cos(backRad) * outerMid,
            LabelY = cy + math_sin(backRad) * outerMid,
            Angle = back,
            A1 = back - BACK_HALF_SPAN + 1,
            A2 = back + BACK_HALF_SPAN - 1,
            R1 = OUTER_MIN * scale,
            R2 = OUTER_MAX * scale,
        }
    end
    return Layout
end

local function GetLabelCenter(dx, dy, halfW, halfH, t)
    local ax, ay = dx * t, dy * t
    if math_abs(dx) + 0.001 >= math_abs(dy) then
        return ax + (dx > 0 and halfW or -halfW), ay
    end
    return ax, ay + (dy > 0 and halfH or -halfH)
end

local function GetBoxDistance(x, y, halfW, halfH)
    local nx = math_max(math_abs(x) - halfW, 0)
    local ny = math_max(math_abs(y) - halfH, 0)
    return math_sqrt(nx * nx + ny * ny)
end

local function GetLabelDistance(dx, dy, halfW, halfH, radius)
    local lo, hi = radius, radius + (halfW + halfH) * 2
    for _ = 1, 16 do
        local mid = (lo + hi) * 0.5
        local x, y = GetLabelCenter(dx, dy, halfW, halfH, mid)
        if GetBoxDistance(x, y, halfW, halfH) >= radius then
            hi = mid
        else
            lo = mid
        end
    end
    return hi
end

local function GetLineLayout(layout, mdlCategory, categoryId, taunts)
    local count = #taunts
    layout.Lines[mdlCategory] = layout.Lines[mdlCategory] or {}
    local cached = layout.Lines[mdlCategory][categoryId]
    if cached ~= nil and #cached == count then return cached end
    local scale = layout.Scale
    local cx, cy = layout.CX, layout.CY
    local halfStep = GetLineStep(count) * 0.5
    local labelRadius = (OUTER_MAX + LABEL_OFFSET) * scale
    local margin = LABEL_MARGIN * scale
    local lines = {}
    surface.SetFont("TauntFont")
    for i = 1, count do
        local a = GetLineAngle(categoryId, i, count)
        local rad = math_rad(a)
        local dx, dy = math_cos(rad), math_sin(rad)
        local textW, textH = surface.GetTextSize(taunts[i].Name)
        local t = GetLabelDistance(dx, dy, textW * 0.5, textH * 0.5, labelRadius)
        local labelX, labelY = GetLabelCenter(dx, dy, textW * 0.5, textH * 0.5, t)
        labelX = cx + labelX
        labelY = cy + labelY
        labelX = math.Clamp(labelX, margin + textW * 0.5, layout.W - margin - textW * 0.5)
        labelY = math.Clamp(labelY, margin + textH * 0.5, layout.H - margin - textH * 0.5)
        local gap = count > 1 and 1 or 0
        lines[i] = {
            Polys = BuildSector(cx, cy, OUTER_MIN * scale, OUTER_MAX * scale, a - halfStep + gap, a + halfStep - gap),
            LabelX = labelX,
            LabelY = labelY,
            Angle = a,
        }
    end
    layout.Lines[mdlCategory][categoryId] = lines
    return lines
end

local function GetCategoryFromAngle(angle)
    for id, base in ipairs(CATEGORY_ANGLES) do
        if math_abs(NormalizeAngle(angle - base)) <= CATEGORY_HALF_SPAN then return id end
    end
    return nil
end

local function ResetDirection()
    DirX, DirY = 0, 0
end

function GM:UpdateTauntSelection()
    local len = math_sqrt(DirX * DirX + DirY * DirY)
    SelectedTaunt = nil
    BackSelected = false
    if len < DIR_DEADZONE then
        if OpenCategory == nil then
            SelectedCategory = nil
        end
        return
    end

    local angle = math_deg(math_atan2(DirY, DirX))
    if OpenCategory == nil then
        SelectedCategory = GetCategoryFromAngle(angle)
        if len >= OPEN_THRESHOLD then
            self:OpenTauntCategory()
        end
        return
    end

    if math_abs(NormalizeAngle(angle - CATEGORY_ANGLES[OpenCategory] - 180)) <= BACK_HALF_SPAN then
        BackSelected = true
        if len >= OPEN_THRESHOLD then
            self:CloseTauntCategory()
        end
        return
    end

    local taunts = self:GetPlayerTaunts(LocalPlayer(), OpenCategory)
    if taunts == nil then return end
    local count = #taunts
    if count == 0 then return end
    local bestDiff = GetLineStep(count) * 0.5 + 10
    for i = 1, count do
        local diff = math_abs(NormalizeAngle(angle - GetLineAngle(OpenCategory, i, count)))
        if diff <= bestDiff then
            bestDiff = diff
            SelectedTaunt = i
        end
    end
end

function GM:OpenTauntCategory()
    if OpenCategory ~= nil or SelectedCategory == nil then return end
    local taunts = self:GetPlayerTaunts(LocalPlayer(), SelectedCategory)
    if taunts == nil or #taunts == 0 then return end
    OpenCategory = SelectedCategory
    SelectedTaunt = nil
    BackSelected = false
    ResetDirection()
end

function GM:CloseTauntCategory()
    if OpenCategory == nil then return end
    SelectedCategory = OpenCategory
    OpenCategory = nil
    SelectedTaunt = nil
    BackSelected = false
    ResetDirection()
end

function GM:InputMouseApply(cmd, x, y, ang)
    if TauntSelection ~= true then return end
    DirX = DirX + x * MOUSE_SCALE
    DirY = DirY + y * MOUSE_SCALE
    local len = math_sqrt(DirX * DirX + DirY * DirY)
    if len > OPEN_RADIUS then
        DirX = DirX / len * OPEN_RADIUS
        DirY = DirY / len * OPEN_RADIUS
    end
    self:UpdateTauntSelection()
    return true
end

local FillVertex = Vector()

local function FillVertexAt(cx, cy, c, s, radius, alpha)
    FillVertex:SetUnpacked(cx + c * radius, cy + s * radius, 0)
    mesh.Position(FillVertex)
    mesh.Color(COLOR_FILL.r, COLOR_FILL.g, COLOR_FILL.b, alpha)
    mesh.AdvanceVertex()
end

local function DrawPushFill(layout, entry, progress, alpha)
    if progress <= 0 then return end
    local cx, cy = layout.CX, layout.CY
    local r1 = entry.R1
    local r2 = Mix(entry.R1, entry.R2, progress)
    local rSolid = math_max(r1, r2 - FILL_FADE * layout.Scale)
    local a1, a2 = entry.A1, entry.A2
    local segments = math.ceil((a2 - a1) / ARC_SEGMENT)
    local innerAlpha = COLOR_FILL.a * alpha
    render.SetColorMaterial()
    mesh.Begin(MATERIAL_QUADS, segments * 2)
    local a = a1
    for _ = 1, segments do
        local b = math_min(a + ARC_SEGMENT, a2)
        local ra, rb = math_rad(a), math_rad(b)
        local ca, sa, cb, sb = math_cos(ra), math_sin(ra), math_cos(rb), math_sin(rb)
        FillVertexAt(cx, cy, ca, sa, r1, innerAlpha)
        FillVertexAt(cx, cy, ca, sa, rSolid, innerAlpha)
        FillVertexAt(cx, cy, cb, sb, rSolid, innerAlpha)
        FillVertexAt(cx, cy, cb, sb, r1, innerAlpha)
        FillVertexAt(cx, cy, ca, sa, rSolid, innerAlpha)
        FillVertexAt(cx, cy, ca, sa, r2, 0)
        FillVertexAt(cx, cy, cb, sb, r2, 0)
        FillVertexAt(cx, cy, cb, sb, rSolid, innerAlpha)
        a = b
    end
    mesh.End()
end

function GM:UpdateTauntAnimations()
    local now = RealTime()
    local dt = math_min(now - LastAnimTime, 0.1)
    LastAnimTime = now

    SubAnim = Approach(SubAnim, OpenCategory ~= nil and 1 or 0, dt / SUB_ANIM_TIME)
    if OpenCategory ~= nil then
        AnimCategory = OpenCategory
    elseif SubAnim <= 0 then
        AnimCategory = nil
    end

    local hoverStep = dt / HOVER_ANIM_TIME
    for id = 1, #CATEGORY_ANGLES do
        local target = (OpenCategory == nil and SelectedCategory == id) and 1 or 0
        CategoryHover[id] = Approach(CategoryHover[id], target, hoverStep)
    end

    if LineHoverCategory ~= AnimCategory then
        LineHover = {}
        LineHoverCategory = AnimCategory
    end
    for i = 1, 8 do
        LineHover[i] = Approach(LineHover[i] or 0, SelectedTaunt == i and 1 or 0, hoverStep)
    end
    BackHover = Approach(BackHover, BackSelected and 1 or 0, hoverStep)

    return EaseOut(math.Clamp((now - OpenTime) / MENU_ANIM_TIME, 0, 1))
end

function GM:DrawTauntsMenu()
    if TauntSelection == false then return end
    local ply = LocalPlayer()
    local layout = GetLayout()
    local mdlCategory = ply:GetModelCategory()
    local menuAnim = self:UpdateTauntAnimations()
    local subAnim = EaseOut(SubAnim)
    local offset = HOVER_OFFSET * layout.Scale
    local len = math_sqrt(DirX * DirX + DirY * DirY)
    local progress = math.Clamp((len - DIR_DEADZONE) / (OPEN_THRESHOLD - DIR_DEADZONE), 0, 1)
    local cx, cy = layout.CX, layout.CY

    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    PushScale(cx, cy, Mix(0.85, 1, menuAnim))

    for _, category in ipairs(self:GetTauntCategories()) do
        local id = category.Id
        local taunts = self:GetPlayerTaunts(ply, id)
        local empty = taunts == nil or #taunts == 0
        local entry = layout.Categories[id]
        local hover = CategoryHover[id]
        local alpha = menuAnim
        if empty then
            alpha = alpha * EMPTY_ALPHA
        elseif id ~= AnimCategory then
            alpha = alpha * Mix(1, INACTIVE_ALPHA, subAnim)
        end
        local highlight = hover
        if id == AnimCategory then
            highlight = math_max(highlight, 0.6 * subAnim)
        end
        surface.SetAlphaMultiplier(alpha)
        PushOffset(entry.Angle, offset * hover)
        draw.NoTexture()
        DrawBlendedSector(entry.Polys, highlight)
        if OpenCategory == nil and SelectedCategory == id and not empty then
            DrawPushFill(layout, entry, progress, alpha)
            draw.NoTexture()
        end
        DrawCenteredText(category.Name, "TauntFont2", entry.LabelX, entry.LabelY, hover)
        cam.PopModelMatrix()
    end

    if AnimCategory ~= nil and subAnim > 0 then
        surface.SetAlphaMultiplier(menuAnim * subAnim)
        PushScale(cx, cy, Mix(0.7, 1, subAnim))
        local taunts = self:GetPlayerTaunts(ply, AnimCategory)
        if taunts ~= nil and #taunts > 0 then
            local lines = GetLineLayout(layout, mdlCategory, AnimCategory, taunts)
            for i, taunt in ipairs(taunts) do
                local entry = lines[i]
                local hover = LineHover[i] or 0
                PushOffset(entry.Angle, offset * hover)
                draw.NoTexture()
                DrawBlendedSector(entry.Polys, hover)
                DrawCenteredText(taunt.Name, "TauntFont", entry.LabelX, entry.LabelY, hover)
                cam.PopModelMatrix()
            end
        end
        local back = layout.Back[AnimCategory]
        PushOffset(back.Angle, offset * BackHover)
        draw.NoTexture()
        DrawBlendedSector(back.Polys, BackHover)
        if BackSelected then
            DrawPushFill(layout, back, progress, menuAnim * subAnim)
            draw.NoTexture()
        end
        DrawCenteredText("Back", "TauntFont2", back.LabelX, back.LabelY, BackHover)
        cam.PopModelMatrix()
        cam.PopModelMatrix()
    end

    if len >= DIR_DEADZONE then
        surface.SetAlphaMultiplier(menuAnim)
        draw.NoTexture()
        surface.SetDrawColor(255, 255, 255, 220)
        local r = (INNER_MIN - 6) * layout.Scale * progress
        local px = cx + (DirX / len) * r
        local py = cy + (DirY / len) * r
        surface.DrawRect(px - 3, py - 3, 6, 6)
    end

    cam.PopModelMatrix()
    surface.SetAlphaMultiplier(1)
    render.PopFilterMin()
    render.PopFilterMag()
end

function GM:SendSelectedTaunt()
    local ply = LocalPlayer()
    if OpenCategory == nil or SelectedTaunt == nil then return false end
    local taunts = self:GetPlayerTaunts(ply, OpenCategory)
    if taunts == nil or taunts[SelectedTaunt] == nil then return false end
    ply.LastTaunt = ply.LastTaunt or (RealTime() - 5)
    if RealTime() - ply.LastTaunt < 3 then return false end
    ply.LastTaunt = RealTime()
    net.Start("PlayerStartTaunt")
    net.WriteUInt(OpenCategory, 3)
    net.WriteUInt(SelectedTaunt, 4)
    net.SendToServer()
    return true
end

function GM:ShowTauntSelection(state)
    if TauntSelection == true and state == false then
        self:SendSelectedTaunt()
    end

    if state == true and TauntSelection == false then
        ResetDirection()
        OpenCategory = nil
        SelectedCategory = nil
        SelectedTaunt = nil
        BackSelected = false
        OpenTime = RealTime()
        LastAnimTime = OpenTime
        SubAnim = 0
        AnimCategory = nil
        CategoryHover = { 0, 0, 0, 0 }
        LineHover = {}
        LineHoverCategory = nil
        BackHover = 0
    end

    TauntSelection = state
end

function GM:IsTauntSelectionOpen()
    return TauntSelection
end

local BLOCKED_BINDS = {
    ["invnext"] = true,
    ["invprev"] = true,
    ["+attack"] = true,
    ["+attack2"] = true,
}

function GM:TauntSelectionInput(ply, bind, pressed)
    if TauntSelection ~= true then return end
    if BLOCKED_BINDS[bind] == true then return true end
end
