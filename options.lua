local panel = CreateFrame("Frame", "StonedInRetreatOptions", InterfaceOptionsFramePanelContainer)
panel.name = "Stoned in Retreat"

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("Stoned in Retreat")


local checkbox1 = CreateFrame("CheckButton", "StonedInRetreatHideUndiscovered", panel, "InterfaceOptionsCheckButtonTemplate")
checkbox1:SetPoint("TOPLEFT", subText, "BOTTOMLEFT", 0, -12)
checkbox1.text = _G[checkbox1:GetName().."Text"]
checkbox1.text:SetText("Hide uncompleted teleports")

checkbox1:SetScript("OnClick", function(self)
    StonedInRetreatDB.hideUndiscovered = self:GetChecked()
    if UpdatePins then
        UpdatePins()
    end
end)

local checkbox2 = CreateFrame("CheckButton", "StonedInRetreatHideBonusObjectives", panel, "InterfaceOptionsCheckButtonTemplate")
checkbox2:SetPoint("TOPLEFT", checkbox1, "BOTTOMLEFT", 0, -8)
checkbox2.text = _G[checkbox2:GetName().."Text"]
checkbox2.text:SetText("Hide world quests")

checkbox2:SetScript("OnClick", function(self)
    StonedInRetreatDB.hideBonusObjectives = self:GetChecked()
    if UpdatePins then
        UpdatePins()
    end
end)

panel:SetScript("OnShow", function()
    checkbox1:SetChecked(StonedInRetreatDB.hideUndiscovered)
    checkbox2:SetChecked(StonedInRetreatDB.hideBonusObjectives)
end)

InterfaceOptions_AddCategory(panel)
	