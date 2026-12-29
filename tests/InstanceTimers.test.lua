--# old timer kept, expires after an hour
local db = SV.InstanceTimersDB
eq(db.db[1][2], "Onyxia's Lair") eq(db.enabled, true)
API.InstanceTimersMinimapButton:Click() eq(#SV.InstanceTimersDB.db, 1) eq(option("Onyxia's Lair").shown, true)
wait(900) eq(#SV.InstanceTimersDB.db, 0, "expired")
--# expired timer purged on opening
clockTime = 1798500000 API.InstanceTimersMinimapButton:Click() eq(#SV.InstanceTimersDB.db, 0)
--# recording: reload, entry, corpse run, resurrection outside, battleground, switch
local function n() return #SV.InstanceTimersDB.db end
local out_, dm, bg = {"World","none"}, {"Dire Maul","party"}, {"Warsong Gulch","pvp"}
SV.InstanceTimersDB.db = {}
state.zone = dm fire("PLAYER_ENTERING_WORLD", false, true) eq(n(), 0, "reload inside")
state.zone = out_ fire("PLAYER_ENTERING_WORLD", false, false)
state.zone = dm fire("PLAYER_ENTERING_WORLD", false, false) eq(n(), 1, "entered") eq(SV.InstanceTimersDB.db[1][1], "Dorn") eq(SV.InstanceTimersDB.db[1][2], "Dire Maul")
wait(6) eq(said("4 instance lockouts remain, oldest expires in: 59m5"), true, "announce")
state.zone, state.ghost = out_, true fire("PLAYER_ENTERING_WORLD", false, false)
state.ghost = false fire("PLAYER_UNGHOST") state.zone = dm fire("PLAYER_ENTERING_WORLD", false, false) wait(5) eq(n(), 1, "corpse run")
state.zone, state.ghost = out_, true fire("PLAYER_ENTERING_WORLD", false, false)
state.ghost = false fire("PLAYER_UNGHOST") wait(5)
state.zone = dm fire("PLAYER_ENTERING_WORLD", false, false) eq(n(), 2, "after resurrecting outside")
state.zone = out_ fire("PLAYER_ENTERING_WORLD", false, false) state.zone = bg fire("PLAYER_ENTERING_WORLD", false, false) eq(n(), 2, "battleground")
state.zone = out_ fire("PLAYER_ENTERING_WORLD", false, false)
API.InstanceTimersMinimapButton:Click() option("Record instances").shown = true option("Record instances").checked = true option("Record instances"):Click() eq(SV.InstanceTimersDB.enabled, false)
state.zone = dm fire("PLAYER_ENTERING_WORLD", false, false) eq(n(), 2, "disabled")
local row = option("Dire Maul") for _, f in ipairs(frames) do if f.parent == row and f.scripts.OnClick then f:Click() break end end eq(n(), 1, "removed one")
API.SlashCmdList.INSTANCETIMERS()
--# list in chat and tooltip
for _, f in ipairs(frames) do if f.text == "List in chat" then f:Click() end end API.InstanceTimersMinimapButton:Click()
for _, f in ipairs(frames) do if f.text == "List in chat" then f:Click() end end eq(said("1: Dorn's Onyxia's Lair @"), true)
local b = API.InstanceTimersMinimapButton b.scripts.OnEnter(b) eq(API.GameTooltip.text:find("Onyxia") ~= nil, true, "at once")
--# first run without settings @nosv
eq(SV.InstanceTimersDB.announce, true) API.InstanceTimersMinimapButton:Click()
