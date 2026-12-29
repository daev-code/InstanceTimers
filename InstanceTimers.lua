-- Instance Timers by ehawne: the 5 instances per hour, remembered for you.
-- Forever version. The saved format is the 1.12 one: db = { { character, instance, time entered }, ... }
local ADDON = ...
local HOUR, LIMIT, ROWS = 3600, 5, 8

InstanceTimers = CreateFrame("Frame")
local window, seen, wasDead

local function say(message)
	DEFAULT_CHAT_FRAME:AddMessage(message)
end

local function left(entry)
	return HOUR - (time() - entry[3])
end

local function clock(seconds)
	return string.format("%02dm%02ds", math.floor(seconds / 60), seconds % 60)
end

-- The list without the entries older than an hour, oldest first.
local function timers()
	local kept = {}
	for _, entry in ipairs(InstanceTimersDB.db) do
		if left(entry) > 0 then table.insert(kept, entry) end
	end
	table.sort(kept, function(a, b) return a[3] < b[3] end)
	InstanceTimersDB.db = kept
	return kept
end

local function summary(list)
	if #list == 0 then return "You have no instance lockout timers." end
	return math.max(0, LIMIT - #list) .. " instance lockouts remain, oldest expires in: " .. clock(left(list[1]))
end

local function printTimers()
	local list = timers()
	if #list == 0 then return say(summary(list)) end
	say("Instance lockout timers:")
	for i, entry in ipairs(list) do
		say(i .. ": " .. entry[1] .. "'s " .. entry[2] .. " @ " .. date("%H:%M:%S", entry[3]) .. ", wait: " .. clock(left(entry)))
	end
end

-- Recording --------------------------------------------------------------------------------------
-- Entering is counted when the character was seen outside or elsewhere before (so a /reload or a login
-- inside does not count) and is not running back to its body.
local function entered()
	local name, kind = GetInstanceInfo()
	local inside = kind == "party" or kind == "raid"
	if inside and seen and not wasDead then
		if not InstanceTimersDB.enabled then return end
		local entry = { UnitName("player"), name, time() }
		table.insert(InstanceTimersDB.db, entry)
		C_Timer.After(5, function()
			if InstanceTimersDB.announce then say(summary(timers())) end
		end)
	else
		seen = true
		if not inside and wasDead and not UnitIsDead("player") and not UnitIsGhost("player") then
			wasDead = false
		else
			wasDead = UnitIsGhost("player")
		end
	end
	if window and window:IsShown() then window:Refresh() end
end

-- Back to life. Walking into the instance also does this, so look again once any loading screen is over.
local function alive()
	C_Timer.After(3, function()
		local _, kind = GetInstanceInfo()
		if kind ~= "party" and kind ~= "raid" and not UnitIsGhost("player") then wasDead = false end
	end)
end

-- Window -----------------------------------------------------------------------------------------
local pending
-- instant: without the wait, for the minimap button
local function tooltip(widget, build, instant)
	widget:SetScript("OnEnter", function(self)
		if not InstanceTimersDB.tooltips then return end
		pending = self
		local function show()
			if pending ~= self or not self:IsVisible() then return end
			GameTooltip:SetOwner(self, "ANCHOR_LEFT")
			build(GameTooltip)
			GameTooltip:Show()
		end
		if instant then show() else C_Timer.After(0.5, show) end
	end)
	widget:SetScript("OnLeave", function()
		pending = nil
		GameTooltip:Hide()
	end)
end

local function label(parent, x, y, width, text)
	local fs = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	fs:SetPoint("TOPLEFT", x, y)
	fs:SetWidth(width)
	fs:SetJustifyH("LEFT")
	fs:SetText(text or "")
	return fs
end

local HELP = {
	enabled = { "Record instances", "Adds a timer each time you enter a dungeon or raid." },
	announce = { "Announce what is left", "Says in your own chat window how many instances remain, 5 seconds after you enter one." },
	tooltips = { "Explanations under the mouse", "These small texts." },
}

local function createWindow()
	window = CreateFrame("Frame", "InstanceTimersFrame", UIParent, "BackdropTemplate")
	window:Hide()
	window:SetSize(400, 366)
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetClampedToScreen(true)
	window:SetMovable(true)
	window:EnableMouse(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	window:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
	window:SetBackdropColor(0.06, 0.06, 0.06, 0.94)
	window:SetBackdropBorderColor(0.25, 0.25, 0.25, 1)
	table.insert(UISpecialFrames, "InstanceTimersFrame")

	label(window, 12, -10, 200, "|cffffd100Instance Timers|r")
	local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", -2, -2)
	local status = label(window, 12, -32, 370)

	local rows = {}
	for i = 1, ROWS do
		local row = CreateFrame("Frame", nil, window)
		row:SetSize(376, 20)
		row:SetPoint("TOPLEFT", 12, -34 - i * 20)
		row.who = label(row, 0, -4, 90)
		row.where = label(row, 92, -4, 130)
		row.at = label(row, 226, -4, 56)
		row.wait = label(row, 284, -4, 60)
		local remove = CreateFrame("Button", nil, row, "UIPanelCloseButton")
		remove:SetSize(18, 18)
		remove:SetPoint("RIGHT")
		remove:SetScript("OnClick", function()
			for index, entry in ipairs(InstanceTimersDB.db) do
				if entry == row.entry then table.remove(InstanceTimersDB.db, index) break end
			end
			window:Refresh()
		end)
		tooltip(remove, function(tip)
			tip:SetText("Remove this timer")
			tip:AddLine("For when you went back into the same instance, which the game does not tell apart from a new one.", 1, 1, 1, true)
		end)
		rows[i] = row
	end

	local y = -222
	for _, key in ipairs({ "enabled", "announce", "tooltips" }) do
		local box = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
		box:SetSize(22, 22)
		box:SetPoint("TOPLEFT", 10, y)
		label(box, 26, -5, 220, HELP[key][1])
		box:SetScript("OnShow", function() box:SetChecked(InstanceTimersDB[key]) end)
		box:SetScript("OnClick", function() InstanceTimersDB[key] = box:GetChecked() and true or false end)
		tooltip(box, function(tip)
			tip:SetText(HELP[key][1])
			tip:AddLine(HELP[key][2], 1, 1, 1, true)
		end)
		y = y - 22
	end
	label(window, 12, -294, 376, "A dungeon or raid you enter counts for one hour. Going back into the same one adds a second timer: "
		.. "remove it with its cross. Running back after a death adds nothing. Timers of all your characters are listed.")
	local chat = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
	chat:SetSize(120, 20)
	chat:SetPoint("BOTTOMRIGHT", -10, 10)
	chat:SetText("List in chat")
	chat:SetScript("OnClick", printTimers)

	function window:Refresh()
		local list = timers()
		status:SetText(summary(list))
		for i, row in ipairs(rows) do
			local entry = list[i]
			row.entry = entry
			row:SetShown(entry ~= nil)
			if entry then
				row.who:SetText(entry[1])
				row.where:SetText(entry[2])
				row.at:SetText(date("%H:%M:%S", entry[3]))
				row.wait:SetText(clock(left(entry)))
			end
		end
	end
	local passed = 0
	window:SetScript("OnUpdate", function(self, elapsed)
		passed = passed + elapsed
		if passed >= 1 then passed = 0 self:Refresh() end
	end)
	window:SetScript("OnShow", window.Refresh)
end

local function toggle()
	if not window then createWindow() end
	window:SetShown(not window:IsShown())
end

local function createMinimapButton()
	local button = CreateFrame("Button", "InstanceTimersMinimapButton", Minimap)
	button:SetSize(24, 24)
	button:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", -4, 4)
	button:SetFrameLevel(Minimap:GetFrameLevel() + 10)
	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetAllPoints()
	icon:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
	icon:SetTexCoord(.08, .92, .08, .92)
	button:SetScript("OnClick", toggle)
	tooltip(button, function(tip)
		tip:SetText("Instance Timers")
		local list = timers()
		tip:AddLine(summary(list), 1, 1, 1, true)
		for _, entry in ipairs(list) do tip:AddDoubleLine(entry[1] .. ": " .. entry[2], clock(left(entry))) end
	end, true)
end

-- Start ------------------------------------------------------------------------------------------
InstanceTimers:RegisterEvent("ADDON_LOADED")
InstanceTimers:SetScript("OnEvent", function(self, event, arg1)
	if event == "PLAYER_ENTERING_WORLD" then
		entered()
	elseif event == "PLAYER_UNGHOST" then
		alive()
	elseif event == "ADDON_LOADED" and arg1 == ADDON then
		self:UnregisterEvent("ADDON_LOADED")
		InstanceTimersDB = type(InstanceTimersDB) == "table" and InstanceTimersDB or {}
		for key, value in pairs({ enabled = true, announce = true, tooltips = true, db = {} }) do
			if InstanceTimersDB[key] == nil then InstanceTimersDB[key] = value end
		end
		self:RegisterEvent("PLAYER_ENTERING_WORLD")
		self:RegisterEvent("PLAYER_UNGHOST")
		createMinimapButton()
	end
end)

SLASH_INSTANCETIMERS1, SLASH_INSTANCETIMERS2 = "/instancetimers", "/its"
SlashCmdList.INSTANCETIMERS = toggle
