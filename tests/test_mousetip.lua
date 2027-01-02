-- The game's own function: it gives a tooltip its default place in the
-- corner of the screen. It must exist before the addon loads and hooks it.
function GameTooltip_SetDefaultAnchor(tooltip, parent)
    tooltip:SetOwner(parent, "ANCHOR_NONE")
end

local ns = LoadAddon(ADDON_DIR, "MouseTip")
local function check(cond, what) if not cond then error("CHECK FAILED: " .. what, 2) end; io.write("pass  ", what, "\n") end
local function hover() GameTooltip_SetDefaultAnchor(GameTooltip, UIParent); return GameTooltip.__owner end

check(hover()[2] == "ANCHOR_NONE", "before its settings load, the addon leaves tooltips alone")

Fire("ADDON_LOADED", "SomeOtherAddon")
check(MouseTipDB == nil, "another addon loading does not set it up")
Fire("ADDON_LOADED", "MouseTip")
check(MouseTipDB and ns.db == MouseTipDB and ns.db.enabled and ns.db.inCombat and ns.db.position == "above", "settings start with their defaults")

local owner = hover()
check(owner[1] == UIParent and owner[2] == "ANCHOR_CURSOR", "a world tooltip is moved to the cursor")

SlashCmdList.MOUSETIP("right")
owner = hover()
check(owner[2] == "ANCHOR_CURSOR_RIGHT" and owner[3] == 24, "it can sit to the right of the cursor, nudged clear of the pointer")
SlashCmdList.MOUSETIP("left")
check(hover()[2] == "ANCHOR_CURSOR_LEFT", "or to the left")
SlashCmdList.MOUSETIP("above")

SlashCmdList.MOUSETIP("off")
check(hover()[2] == "ANCHOR_NONE" and not ns.db.enabled, "/mousetip off puts tooltips back in the game's place")
SlashCmdList.MOUSETIP("toggle")
check(hover()[2] == "ANCHOR_CURSOR" and ns.db.enabled, "/mousetip toggle turns it back on")

SlashCmdList.MOUSETIP("combat")
IN_COMBAT = true
check(hover()[2] == "ANCHOR_NONE", "with combat turned off, tooltips stay put during a fight")
IN_COMBAT = false
check(hover()[2] == "ANCHOR_CURSOR", "and follow the mouse again afterwards")
SlashCmdList.MOUSETIP("combat")
IN_COMBAT = true
check(hover()[2] == "ANCHOR_CURSOR", "with combat turned on, they follow the mouse in a fight too")
IN_COMBAT = false

-- a tooltip the client will not let addons touch
local forbidden = { IsForbidden = function() return true end }
function forbidden:SetOwner(...) self.__owner = { ... } end
GameTooltip_SetDefaultAnchor(forbidden, UIParent)
check(forbidden.__owner[2] == "ANCHOR_NONE", "a tooltip the client protects is left alone")

-- a tooltip that errors when moved must not break the game's own call
local fragile = {}
function fragile:SetOwner(_, anchor) if anchor ~= "ANCHOR_NONE" then error("refused") end; self.placed = true end
GameTooltip_SetDefaultAnchor(fragile, UIParent)
check(fragile.placed, "if the client refuses the move, nothing breaks")

-- At a vendor: beside the window.
do
    local function At(frame, left, right) frame.GetLeft = function() return left end; frame.GetRight = function() return right end end
    local oldWidth = rawget(UIParent, "GetWidth")
    UIParent.GetWidth = function() return 1229 end
    MerchantFrame = CreateFrame("Frame")
    MerchantFrame.GetParent = function() return UIParent end
    local item = CreateFrame("Button"); item.GetParent = function() return MerchantFrame end
    local elsewhere = CreateFrame("Button"); elsewhere.GetParent = function() return UIParent end
    local function Over(button) GameTooltip.__point = nil; GameTooltip:SetOwner(button, "ANCHOR_RIGHT"); return GameTooltip.__owner, GameTooltip.__point end
    At(MerchantFrame, 10, 350)
    MerchantFrame:Show()
    local own, point = Over(item)
    check(own[1] == item and own[2] == "ANCHOR_NONE" and point[1] == "TOPLEFT" and point[2] == MerchantFrame and point[3] == "TOPRIGHT", "at a vendor, the tooltip goes to the right of the window")
    own, point = Over(elsewhere)
    check(own[2] == "ANCHOR_RIGHT" and not point, "a button outside the vendor's window is left alone")
    -- Gear: the game moves it over for the "Equipped" tooltips.
    do
        local was = rawget(GameTooltip, "GetOwner")
        GameTooltip.GetOwner = function(self) return self.__owner[1] end
        Over(item); GameTooltip.__point = nil
        GameTooltip:SetAnchorType("ANCHOR_NONE", -200, 0)
        local back = GameTooltip.__point
        check(back and back[1] == "TOPLEFT" and back[2] == MerchantFrame, "gear: moved over by the game, it's back beside the window")
        Over(elsewhere); GameTooltip:SetAnchorType("ANCHOR_RIGHT", -200, 0)
        check(GameTooltip.__point == nil, "a tooltip that isn't the vendor's stays where the game moved it")
        GameTooltip.GetOwner = was
    end
    At(MerchantFrame, 800, 1140)
    own, point = Over(item)
    check(point[1] == "TOPRIGHT" and point[3] == "TOPLEFT", "no room on the right: on the left")
    At(MerchantFrame, 200, 1000)
    own, point = Over(item)
    check(own[2] == "ANCHOR_RIGHT" and not point, "no room on either side: the game's own place")
    At(MerchantFrame, 10, 350)
    SlashCmdList.MOUSETIP("vendor")
    own = Over(item)
    check(own[2] == "ANCHOR_RIGHT" and ns.db.vendorBeside == false, "/mousetip vendor turns it off")
    SlashCmdList.MOUSETIP("vendor")
    ns.db.enabled = false
    check(Over(item)[2] == "ANCHOR_RIGHT", "switched off, MouseTip leaves vendors alone too")
    ns.db.enabled = true
    MerchantFrame:Hide()
    check(Over(item)[2] == "ANCHOR_RIGHT", "nothing once the vendor's window is closed")
    -- Your bags open: a wide tooltip gets a little smaller to fit (numbers
    -- of a Legion Go screenshot, 1 Jan 2027).
    do
        local scaled
        local old = { rawget(GameTooltip, "GetWidth"), rawget(GameTooltip, "GetHeight"), rawget(GameTooltip, "SetScale") }
        GameTooltip.SetScale = function(_, to) scaled = to end
        local function Box(frame, left, right, top, bottom)
            At(frame, left, right)
            frame.GetTop = function() return top end; frame.GetBottom = function() return bottom end
            frame.GetEffectiveScale = function() return 1 end
        end
        local function Size(w, h) GameTooltip.GetWidth = function() return w end; GameTooltip.GetHeight = function() return h end end
        local function Show(w, h, over) Size(w, h); GameTooltip:SetOwner(over or item, "ANCHOR_RIGHT"); ns.FitVendor(GameTooltip) end
        local oldScale = rawget(UIParent, "GetEffectiveScale")
        UIParent.GetEffectiveScale = function() return 1 end
        ns.padActive, ns.db.scalePad = true, 1
        Box(MerchantFrame, 10, 340, 654, 230); MerchantFrame:Show()
        ContainerFrameCombinedBags = CreateFrame("Frame")
        Box(ContainerFrameCombinedBags, 796, 1210, 607, 82); ContainerFrameCombinedBags:Show()
        Show(470, 138)
        check(scaled and 350 + 470 * scaled <= 796 and scaled > 0.9, "bags open: a wide tooltip gets just small enough: " .. tostring(scaled))
        scaled = nil; Show(470, 138)
        check(scaled == nil, "the same again a moment later: nothing changes (no flicker)")
        Show(300, 138)
        check(scaled == 1, "a narrow one is its own size")
        scaled = nil; Show(470, 30)
        check(scaled == nil, "one that ends above the bags is left alone")
        Show(900, 138)
        check(scaled == 0.75, "never too small to read")
        Show(470, 138, elsewhere)
        check(scaled == 1, "anything else gets its own size back")
        ContainerFrameCombinedBags:Hide(); scaled = nil; Show(470, 138)
        check(scaled == nil, "bags closed: its own size")
        ContainerFrame3 = CreateFrame("Frame"); Box(ContainerFrame3, 796, 980, 607, 300); ContainerFrame3:Show()
        Show(470, 138)
        check(scaled and scaled < 1, "separate bag windows count too")
        ns.db.scalePad = 1.5; Show(470, 138)
        check(350 + 470 * scaled <= 796, "a bigger size picked in the options still fits")
        ns.db.scalePad = 1; GameTooltip:SetOwner(elsewhere, "ANCHOR_RIGHT")
        check(scaled == 1, "and back")
        -- The "Equipped" ones: under it, side by side (the rogue's numbers).
        do
            ContainerFrame3:Hide()
            ContainerFrameCombinedBags = CreateFrame("Frame"); Box(ContainerFrameCombinedBags, 796, 1210, 527, 82); ContainerFrameCombinedBags:Show()
            local function Side(w, h)
                local f = CreateFrame("Frame"); f.at = 0.96
                f.GetWidth = function() return w end; f.GetHeight = function() return h end
                f.GetScale = function(self) return self.at end; f.GetEffectiveScale = f.GetScale
                f.SetScale = function(self, to) self.at = to end
                f:Show(); return f
            end
            local one, two = Side(251, 195), Side(252, 211)
            local oldSides, oldEff = rawget(GameTooltip, "shoppingTooltips"), rawget(GameTooltip, "GetEffectiveScale")
            GameTooltip.shoppingTooltips = { one, two }
            GameTooltip.GetEffectiveScale = function() return 1 end
            Show(440, 147)
            ns.VendorEquipped({ tooltip = GameTooltip })
            check(one.__point[2] == GameTooltip and one.__point[3] == "BOTTOMLEFT", "equipped: the first goes under the item's tooltip")
            check(two.__point[2] == one and two.__point[3] == "TOPRIGHT", "equipped: the second beside it, not on it")
            check(350 + 251 * one.at + 252 * two.at <= 796 and one.at > 0.8, "equipped: just small enough to stay off the bags: " .. one.at)
            local was = one.at; ns.VendorEquipped({ tooltip = GameTooltip })
            check(one.at == was, "equipped: the same again, no flicker")
            -- The game's own places come back: put right at the next update.
            one.GetNumPoints = function() return 2 end
            one.GetPoint = function() return "TOP", GameTooltip end
            one.__point = nil; ns.CheckEquipped(GameTooltip)
            check(one.__point and one.__point[3] == "BOTTOMLEFT", "equipped: moved back by the game, they go under it again")
            one.GetNumPoints = function() return 1 end
            one.__point = nil; ns.CheckEquipped(GameTooltip)
            check(one.__point == nil, "equipped: already in place, nothing is done")
            one.__point = nil; ns.VendorEquipped({ tooltip = CreateFrame("Frame") })
            check(one.__point == nil, "equipped: another tooltip's are left alone")
            GameTooltip:SetOwner(elsewhere, "ANCHOR_RIGHT")
            check(one.at == 0.96 and two.at == 0.96, "equipped: their own size back anywhere else")
            Show(440, 600); one.__point = nil; ns.VendorEquipped({ tooltip = GameTooltip })
            check(one.__point == nil and one.at == 0.96, "equipped: no room under it, the game's own place")
            GameTooltip.shoppingTooltips, GameTooltip.GetEffectiveScale = oldSides, oldEff
            GameTooltip:SetOwner(elsewhere, "ANCHOR_RIGHT")
        end
        MerchantFrame:Hide(); ContainerFrame3, ContainerFrameCombinedBags, ns.padActive = nil, nil, false
        UIParent.GetEffectiveScale = oldScale
        GameTooltip.GetWidth, GameTooltip.GetHeight, GameTooltip.SetScale = old[1], old[2], old[3]
    end
    MerchantFrame, UIParent.GetWidth = nil, oldWidth
    check(Over(item)[2] == "ANCHOR_RIGHT", "no vendor's window at all: no error")
end

-- options window
-- "How to use": first, once, for a new player (HowTo.lua).
do
    local page
    local function Heads() local all = {} for _, s in ipairs(page.steps) do local t = s.head:GetText() if t and t ~= "" then all[#all + 1] = t end end return table.concat(all, " / ") end
    local function Text(at) return page.steps[at].text:GetText() end
    local function Close() page:Hide(); page.__scripts.OnHide(page) end      -- the game says so when a window closes
    local function Pad(on, run) local old = ns.PadHints.PadUI; ns.PadHints.PadUI = function() return on end; run(); ns.PadHints.PadUI = old end
    check(ns.db.howToDue == true, "how to use: due for a new install")
    Pad(false, function() SlashCmdList.MOUSETIP("") end)
    page = ns.howToPage
    check(page and page:IsShown() and not ns.OptionsShown() and not ns.db.howToDue, "how to use: first, before the options")
    check(Heads() == "Point at anything / Playing with a controller? / Too small to read? / In the way during a fight?", "how to use: its steps: " .. Heads())
    Close()
    check(MouseTipOptions:IsShown(), "how to use: Got it goes on to the options")
    local how = MouseTipOptions.how
    local function Press() how.__scripts.OnClick(how) end
    Pad(true, function() Press(); check(Text(3):find("Size with a controller", 1, true), "how to use: with a controller, its own size") end)
    Close()
    ns.db.enabled = false
    Press()
    check(Heads() == "It's switched off now", "how to use: switched off, it says so")
    ns.db.enabled = true
    Close()
    SlashCmdList.MOUSETIP("")
    check(not ns.OptionsShown() and not page:IsShown(), "how to use: closed, both")
end
SlashCmdList.MOUSETIP("")
check(MouseTipOptions:IsShown(), "/mousetip opens the options")
local before = { ns.db.enabled, ns.db.inCombat, ns.db.position }
local rows = {}
for _, f in ipairs(Frames()) do
    if rawget(f, "Refresh") and f.__scripts.OnClick then rows[#rows + 1] = f end
end
check(#rows == 7, "the options have seven controls")
rows[1].__scripts.OnClick(rows[1]); check(ns.db.enabled ~= before[1], "the first switches the addon off and on")
rows[1].__scripts.OnClick(rows[1])
rows[2].__scripts.OnClick(rows[2]); check(ns.db.inCombat ~= before[2], "the second switches combat")
rows[2].__scripts.OnClick(rows[2])
rows[3].__scripts.OnClick(rows[3]); check(ns.db.padCorner == false, "the third switches the controller corner")
rows[3].__scripts.OnClick(rows[3])
rows[4].__scripts.OnClick(rows[4]); check(ns.db.vendorBeside == false, "the fourth switches the vendor's tooltips")
rows[4].__scripts.OnClick(rows[4]); check(ns.db.vendorBeside == true, "and back")
rows[5].__scripts.OnClick(rows[5]); check(ns.db.position == "right", "the fifth steps to the next position")
rows[5].__scripts.OnClick(rows[5]); rows[5].__scripts.OnClick(rows[5])
check(ns.db.position == "above", "and comes back round to the first")
MouseTip_OnAddonCompartmentClick()
check(not MouseTipOptions:IsShown(), "the minimap addon list entry toggles the options")
SlashCmdList.MOUSETIP("help")

-- saved settings are kept, and missing ones filled in
MouseTipDB = nil
local ns2 = LoadAddon(ADDON_DIR, "MouseTip")
MouseTipDB = { enabled = false }
Fire("ADDON_LOADED", "MouseTip")
check(ns2.db.enabled == false and ns2.db.position == "above", "saved choices are kept and new settings get defaults")

-- The controller's B button closes the addon's windows while they are shown.
do
    local bound = {}
    SetOverrideBinding = function(owner, _, key, command) bound[owner] = { key = key, command = command } end
    ClearOverrideBindings = function(owner) bound[owner] = nil end
    local w = CreateFrame("Frame", "PadCloseTestWindow", UIParent)
    w.HookScript = function(self, event, fn)
        local previous = self.__scripts[event]
        self.__scripts[event] = previous and function(...) previous(...); fn(...) end or fn
    end
    w:Hide()
    ns.CloseWithPadB(w, "PadCloseTestWindow")
    w:Show(); w.__scripts.OnShow(w)
    check(bound[w] and bound[w].key == "PAD2" and bound[w].command == "CLICK PadCloseTestWindowPadClose:LeftButton",
        "while a window is shown, the controller's B button is set to close it")
    w.padClose.__scripts.OnClick(w.padClose)
    check(not w:IsShown(), "pressing B closes it")
    w.__scripts.OnHide(w)
    check(bound[w] == nil, "and B gets its usual job back once it is closed")
end

-- When a fight starts, B is handed back at once, even with the window open.
do
    local bound = {}
    SetOverrideBinding = function(owner, _, key) bound[owner] = key end
    ClearOverrideBindings = function(owner) bound[owner] = nil end
    local w = CreateFrame("Frame", "PadFightTestWindow", UIParent)
    w.HookScript = function(self, event, fn)
        local previous = self.__scripts[event]
        self.__scripts[event] = previous and function(...) previous(...); fn(...) end or fn
    end
    w.GetName = function() return "PadFightTestWindow" end
    w:Hide()
    ns.CloseWithPadB(w, "PadFightTestWindow")
    w:Show(); w.__scripts.OnShow(w)
    check(bound[w] == "PAD2", "with the window open, B closes it")
    Fire("PLAYER_REGEN_DISABLED")
    check(bound[w] == nil, "when a fight starts, B is handed back at once")
    Fire("PLAYER_REGEN_ENABLED")
    check(bound[w] == "PAD2", "and borrowed again once the fight is over")
    w:Hide(); w.__scripts.OnHide(w)
end

-- With a controller, tooltips go to the lower right corner by default.
do
    local ns3 = ns2
    check(ns3.db.padCorner == true, "the controller corner is on by default")
    ns3.db.enabled = true
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    local placed
    local tip = { SetOwner = function(self, ...) self.__owner = { ... } end, ClearAllPoints = function() end,
        SetPoint = function(_, ...) placed = { ... } end }
    GameTooltip_SetDefaultAnchor(tip, UIParent)
    check(tip.__owner[2] == "ANCHOR_NONE" and placed and placed[1] == "BOTTOMRIGHT" and placed[3] == "BOTTOMRIGHT",
        "using a controller puts world tooltips in the lower right corner")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    GameTooltip_SetDefaultAnchor(tip, UIParent)
    check(tip.__owner[2] == "ANCHOR_CURSOR", "back on the mouse, they follow the cursor again")
    SlashCmdList.MOUSETIP("pad")
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    GameTooltip_SetDefaultAnchor(tip, UIParent)
    check(ns3.db.padCorner == false and tip.__owner[2] == "ANCHOR_CURSOR", "/mousetip pad turns the corner off: the cursor even with a controller")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
end

-- 0.3.0: the input last used, tooltip size, another tooltip addon.
do
    local ns3 = ns2
    -- The controller was the last input: remembered for the next login.
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    check(MouseTipDB.lastPad == true, "the input in use is remembered")
    local again = LoadAddon(ADDON_DIR, "MouseTip")
    Fire("ADDON_LOADED", "MouseTip")
    check(again.padActive == true, "after a new login it starts on the controller, before any switch")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    check(again.padActive == false and MouseTipDB.lastPad == false, "and still follows a switch to the mouse")
    -- Tooltip size.
    local ns = again
    local scaled
    rawset(GameTooltip, "SetScale", function(_, s) scaled = s end)
    ns.ApplyScale(GameTooltip)
    check(scaled == nil, "at 100% the tooltip's size is left alone")
    SlashCmdList.MOUSETIP("size")
    check(ns.db.scaleMouse == 1.15, "/mousetip size steps the mouse size up")
    ns.ApplyScale(GameTooltip)
    check(scaled == 1.15, "and the tooltip takes it")
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    ns.ApplyScale(GameTooltip)
    check(scaled == 1, "the controller has its own size (still 100%, so set back)")
    SlashCmdList.MOUSETIP("size")
    ns.ApplyScale(GameTooltip)
    check(ns.db.scalePad == 1.15 and scaled == 1.15, "/mousetip size with a controller sets the controller size")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    -- Another addon that places tooltips.
    C_AddOns = C_AddOns or {}
    C_AddOns.IsAddOnLoaded = function(name) return name == "TipTac" end
    MouseTipDB.warnedOther = nil
    local said = #PRINTED
    Fire("PLAYER_LOGIN")
    local found = false
    for i = said + 1, #PRINTED do if PRINTED[i]:find("TipTac also places tooltips", 1, true) then found = true end end
    check(found, "another tooltip addon is mentioned once")
    said = #PRINTED
    Fire("PLAYER_LOGIN")
    local repeated = false
    for i = said + 1, #PRINTED do if PRINTED[i]:find("also places tooltips", 1, true) then repeated = true end end
    check(not repeated, "and not again")
    check(type(MouseTip_ToggleOptions) == "function" and type(MouseTip_Toggle) == "function", "key bindings for the options and on/off")
end


-- 0.6.0: Off leaves tooltips fully alone; "Using now"; row tips; one corner function.
do
    local ns = LoadAddon(ADDON_DIR, "MouseTip")
    MouseTipDB = { enabled = true, scaleMouse = 1.3, scalePad = 1 }
    Fire("ADDON_LOADED", "MouseTip")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    local calls = {}
    local tip = setmetatable({}, { __index = function() return function() end end })
    rawset(tip, "SetScale", function(_, s) calls[#calls + 1] = s end)
    ns.ApplyScale(tip)
    check(calls[#calls] == 1.3, "on: the mouse size is used")
    SlashCmdList.MOUSETIP("off")
    ns.ApplyScale(tip)
    check(calls[#calls] == 1, "turned off: the size it set is put back to the game's own")
    local n = #calls
    ns.ApplyScale(tip); ns.ApplyScale(tip)
    check(#calls == n, "and after that, off leaves the tooltip's size alone")
    SlashCmdList.MOUSETIP("on")
    ns.ApplyScale(tip)
    check(calls[#calls] == 1.3, "back on, the size returns")

    -- The corner placement goes through one function made once, not a new
    -- closure each time a tooltip shows.
    local made = 0
    local realPcall = pcall
    pcall = function(fn, ...) if type(fn) == "function" then made = made + 1; rawset(_G, "LAST_PCALLED", fn) end return realPcall(fn, ...) end
    Fire("GAME_PAD_ACTIVE_CHANGED", true)
    local t = { SetOwner = function() end, ClearAllPoints = function() end, SetPoint = function() end }
    GameTooltip_SetDefaultAnchor(t, UIParent); local first = LAST_PCALLED
    GameTooltip_SetDefaultAnchor(t, UIParent)
    pcall = realPcall
    check(first and LAST_PCALLED == first, "the controller corner uses the same function every time")

    -- Options: the "Using now" line and the row tips.
    local mark = #Frames()
    SlashCmdList.MOUSETIP("")
    local statusLine
    for _, f in ipairs(Frames()) do
        local text = rawget(f, "__text")
        if type(text) == "string" and text:find("^Using now:") then statusLine = f end
    end
    check(statusLine and statusLine.__text:find("Using now: controller", 1, true), "the options say a controller is in use now")
    Fire("GAME_PAD_ACTIVE_CHANGED", false)
    check(statusLine.__text == "Using now: mouse", "and switch to the mouse as the game does")
    local rows = {}
    for i = mark + 1, #Frames() do
        local f = Frames()[i]
        if rawget(f, "Refresh") and rawget(f, "tip") then rows[#rows + 1] = f end
    end
    check(#rows == 7, "every option row has a tip")
    local lines = {}
    rawset(GameTooltip, "AddLine", function(_, text) lines[#lines + 1] = text end)
    rawset(GameTooltip, "IsOwned", function(_, who) return GameTooltip.__owner and GameTooltip.__owner[1] == who end)
    rows[1].__scripts.OnEnter(rows[1])
    check(GameTooltip.__owner[1] == rows[1] and lines[2] and lines[2]:find("leaves every tooltip alone", 1, true),
        "hovering a row shows its tip")
    rows[1].__scripts.OnLeave(rows[1])
    check(not GameTooltip:IsShown(), "and leaving hides it")
    lines = {}
    MouseTipOptions.SmartNavigationOnSelect(MouseTipOptions, rows[2])
    check(GameTooltip.__owner[1] == rows[2] and GameTooltip:IsShown() and lines[2] and lines[2]:find("fight", 1, true),
        "the controller's cursor arriving on a row shows its tip too")
    MouseTipOptions.SmartNavigationOnSelect(MouseTipOptions, rows[3])
    check(GameTooltip.__owner[1] == rows[3], "moving on shows the next row's tip")
    MouseTipOptions:Hide(); MouseTipOptions.__scripts.OnHide(MouseTipOptions)
    check(not GameTooltip:IsShown(), "closing the window takes the tip away")
    check(type(ns.FitOptions) == "function" and ns.FitOptions() >= 300, "the window widens to fit its longest line")
end
