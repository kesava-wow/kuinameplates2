-- listen for health events and dispatch to nameplates
local addon = KuiNameplates
local kui = LibStub('Kui-1.1')
local ele = addon:NewElement('HealthBar')

local function GetClassColourRGBForUnit(unit)
    local class = select(2, UnitClass(unit))
    local colour = C_ClassColor.GetClassColor(class)
    return colour.r, colour.g, colour.b
end

-- prototype additions #########################################################
function addon.Nameplate.UpdateHealthColour(f, show)
    f = f.parent

    local r, g, b
    local react = UnitReaction(f.unit, 'player') or 4

    if UnitIsTapDenied(f.unit) then
        r, g, b = unpack(ele.colours.tapped)
    elseif UnitIsPlayer(f.unit) then
        if f.state.personal then
            -- personal nameplate
            if ele.colours.self then
                r, g, b = unpack(ele.colours.self)
            else
                r, g, b = GetClassColourRGBForUnit(f.unit)
            end
        elseif UnitCanAttack('player', f.unit) then
            -- hostile players
            if ele.colours.enemy_player then
                r, g, b = unpack(ele.colours.enemy_player)
            else
                r, g, b = GetClassColourRGBForUnit(f.unit)
            end
        else
            -- friendly players
            if ele.colours.player then
                r, g, b = unpack(ele.colours.player)
            else
                r, g, b = GetClassColourRGBForUnit(f.unit)
            end
        end
    else
        if react == 4 then
            -- neutral NPCs
            r, g, b = unpack(ele.colours.neutral)
        elseif react > 4 then
            -- friendly NPCs
            if UnitPlayerControlled(f.unit) and ele.colours.friendly_pet then
                -- friendly pet
                r, g, b = unpack(ele.colours.friendly_pet)
            else
                r, g, b = unpack(ele.colours.friendly)
            end
        else
            -- hostile NPCs
            if UnitPlayerControlled(f.unit) and ele.colours.enemy_pet then
                -- hostile player pet
                r, g, b = unpack(ele.colours.enemy_pet)
            else
                r, g, b = unpack(ele.colours.hated)
            end
        end
    end

    f.state.healthColour = { r, g, b }
    f.state.reaction = react

    if f.elements.HealthBar then
        f.HealthBar:SetStatusBarColor(r, g, b)
    end

    if not show then
        addon:DispatchMessage('HealthColourChange', f)
    end
end

function addon.Nameplate.UpdateHealth(f, show)
    f = f.parent

    if f.elements.HealthBar then
        f.HealthBar:SetMinMaxValues(0, UnitHealthMax(f.unit))
        f.HealthBar:SetValue(UnitHealth(f.unit))
    end

    if not show then
        addon:DispatchMessage('HealthUpdate', f)
    end
end

-- messages ####################################################################
function ele:Show(f)
    f.handler:UpdateHealth(true)
    f.handler:UpdateHealthColour(true)
end

function ele:FactionUpdate(f)
    f.handler:UpdateHealthColour()
end

-- events ######################################################################
function ele:UNIT_HEALTH(_, f)
    f.handler:UpdateHealth()
end

-- register ####################################################################
function ele:OnEnable()
    self:RegisterMessage('Show')
    self:RegisterMessage('FactionUpdate')
    self:RegisterUnitEvent('UNIT_HEALTH')
end

function ele:Initialise()
    self.colours = {
        hated    = { .7, .2, .1 },
        neutral  = { 1, .8, 0 },
        friendly = { .2, .6, .1 },
        tapped   = { .5, .5, .5 },
        player   = { .2, .5, .9 }
    }
end
