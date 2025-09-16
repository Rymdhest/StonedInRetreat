local name = ...
local Astrolabe = DongleStub("Astrolabe-0.4")

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("WORLD_MAP_UPDATE")
f:RegisterEvent("ACHIEVEMENT_EARNED")
f:RegisterEvent("ADDON_LOADED")

StonedInRetreatDB = StonedInRetreatDB or {}
local pins = {}

local lastHoveredPin
local tooltipIsMine = false

local function UpdatePinAppearance(pin)
    local id = pin.achievementID
    if not id then return end

    local _, _, _, completed = GetAchievementInfo(id)
    local tex = pin:GetNormalTexture()


    local size = 28
    if completed then
        size = 32
    end
    if GetCurrentMapZone() == 0 then
        size = completed and 16 or 14
    end
    pin:SetSize(size, size)

    if not pin.overlay then
        local overlay = pin:CreateTexture(nil, "OVERLAY")
        overlay:SetPoint("CENTER", pin, "CENTER")
        overlay:SetTexture("Interface\\ChatFrame\\ChatFrameBackground") 
        overlay:SetVertexColor(0.07, 0.07, 0.07, 0.57) 
        overlay:SetBlendMode("ALPHAKEY")
        pin.overlay = overlay
    end

    if completed then
        pin.overlay:Hide()
		tex:SetDesaturated(false)
    else
        pin.overlay:SetSize(size, size)
        pin.overlay:Show()
		tex:SetDesaturated(true)
    end
end


local function CreatePins()
    for i, t in ipairs(teleports) do
        local pin = CreateFrame("Button", nil, WorldMapButton, "SecureActionButtonTemplate")
        pin:SetSize(14,14)

        local name, _, icon = GetSpellInfo(t.spellID)
        if t.icon then
            pin:SetNormalTexture(t.icon)
        else
            pin:SetNormalTexture(icon)
        end

        pin:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        pin:EnableMouse(true)
        pin:SetAttribute("type", "spell")
        pin:SetAttribute("spell", name)
        pin.coords = {t.cont, t.zone, t.x, t.y}
        pin.achievementID = t.achievementID
        pins[#pins+1] = pin
    end
end

local function HideMapQuestFrames(parent)
    parent = parent or WorldMapButton
    for _, frame in ipairs({parent:GetChildren()}) do
        if frame:GetWidth() == 32 and frame:GetHeight() == 32 then
            local regions = {frame:GetRegions()}
            if #regions >= 1 then
                frame:Hide()
            end
        end
    end
end

local function UpdatePins()
    if StonedInRetreatDB.hideBonusObjectives then 
        worldObjectiveTrackerFrame:Hide()
        HideMapQuestFrames()
    else 
        worldObjectiveTrackerFrame:Show()
    end

    for _, pin in ipairs(pins) do
        local cont, zone, x, y = unpack(pin.coords)
        local _, _, _, completed = GetAchievementInfo(pin.achievementID)
        if completed or not StonedInRetreatDB.hideUndiscovered then
            Astrolabe:PlaceIconOnWorldMap(WorldMapButton, pin, cont, zone, x, y)
            UpdatePinAppearance(pin)
        end
    end
end

f:SetScript("OnUpdate", function(self, elapsed)
    if not WorldMapFrame:IsVisible() then
        if tooltipIsMine then
            GameTooltip:Hide()
            tooltipIsMine = false
        end
        lastHoveredPin = nil
        return
    end

    local hovered
    for _, pin in ipairs(pins) do
        if pin:IsVisible() and pin:IsMouseOver() then
            hovered = pin
            break
        end
    end

    if hovered ~= lastHoveredPin then
        lastHoveredPin = hovered
        if hovered then
            GameTooltip:SetOwner(hovered,"ANCHOR_RIGHT")
            tooltipIsMine = true

            local id = hovered.achievementID
            if id then
                local _, name, _, completed = GetAchievementInfo(id)
                if completed then
                    GameTooltip:SetText(hovered:GetAttribute("spell"),1,1,1)
                    GameTooltip:AddLine("Click to teleport",0,1,0)
                else
                    GameTooltip:SetText(name or "Achievement",1,0.82,0)
                    local num = GetAchievementNumCriteria(id)
                    if num and num>0 then
                        for j=1,num do
                            local desc, _, done, qty, req = GetAchievementCriteriaInfo(id,j)
							local color = "|cffffffff"
                            GameTooltip:AddLine(color..desc.." ("..qty.."/"..req..")")
                        end
                    end
                end
            end
            GameTooltip:Show()
        else
            if tooltipIsMine then
                GameTooltip:Hide()
                tooltipIsMine = false
            end
        end
    end
end)

WorldMapFrame:HookScript("OnHide", function()
    if tooltipIsMine then
        GameTooltip:Hide()
        tooltipIsMine = false
    end
    lastHoveredPin = nil
end)

f:SetScript("OnEvent", function(self, event, arg1, ...)
    if event == "ADDON_LOADED" and arg1 == name then
        StonedInRetreatDB = StonedInRetreatDB or {}
        if StonedInRetreatDB.hideUndiscovered == nil then
            StonedInRetreatDB.hideUndiscovered = false
        end
        if StonedInRetreatDB.hideBonusObjectives == nil then
            StonedInRetreatDB.hideBonusObjectives = false
        end
    end

    if event == "PLAYER_LOGIN" then
        CreatePins()
        UpdatePins()
    elseif event == "WORLD_MAP_UPDATE" or event == "ACHIEVEMENT_EARNED" then
        UpdatePins()
    end
end)
