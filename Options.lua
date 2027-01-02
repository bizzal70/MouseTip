local addonName, ns = ...

-- A button on the game's Settings page that closes the Settings window and
-- then does `after`. It presses the Settings window's own Close button as a
-- secure click, so the close is the player's own, as if they had pressed it.
-- Closing it from addon code (HideUIPanel) can leave the controller stuck.
local function CloseSettingsThen(button, after)
    button:RegisterForClicks("AnyUp", "AnyDown")
    local function Arm()
        if InCombatLockdown and InCombatLockdown() then return end
        local close = SettingsPanel and SettingsPanel.CloseButton
        button:SetAttribute("type", close and "click" or nil)
        button:SetAttribute("clickbutton", close)
    end
    Arm()
    button:HookScript("OnShow", Arm)
    local last = -1
    button:SetScript("PostClick", function(...)
        local now = GetTime and GetTime() or 0
        if now - last < 0.3 then return end
        last = now
        after(...)
    end)
end

-- A small options window, drawn from plain colours so it needs no texture
-- files. Everything here can also be set with /mousetip.

local ACCENT_R, ACCENT_G, ACCENT_B = 0.85, 0.63, 0.40

local window, status
local controls = {}

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Outline(frame, alpha)
    local function Edge(point1, point2, isVertical)
        local edge = frame:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, alpha)
        edge:SetPoint(point1)
        edge:SetPoint(point2)
        if isVertical then edge:SetWidth(1) else edge:SetHeight(1) end
    end
    Edge("TOPLEFT", "TOPRIGHT", false)
    Edge("BOTTOMLEFT", "BOTTOMRIGHT", false)
    Edge("TOPLEFT", "BOTTOMLEFT", true)
    Edge("TOPRIGHT", "BOTTOMRIGHT", true)
end

-- The one-line tip a row shows under the mouse, or as the controller's
-- cursor arrives on it. One function for every row (each keeps its words
-- in row.tip).
local function ShowRowTip(row)
    if not row.tip then return end
    if not ns.PadHints.Own(row, "ANCHOR_RIGHT") then return end
    GameTooltip:AddLine(row.tipTitle or "MouseTip")
    GameTooltip:AddLine(row.tip, 1, 1, 1, true)
    GameTooltip:Show()
end
local function HideRowTip(row)
    if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
end

-- A row that reads its text and tick from the saved settings each time it
-- is refreshed, and changes them when clicked. `tip` is its hover line.
local function CreateRow(parent, y, isCheckbox, getText, isTicked, onClick, tipTitle, tip)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(300, 24)
    row.isCheckbox = isCheckbox
    row.tipTitle, row.tip = tipTitle, tip
    row:SetScript("OnEnter", ShowRowTip)
    row:SetScript("OnLeave", HideRowTip)
    row:SetPoint("TOPLEFT", 14, y)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.07)

    local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.label = label
    local tick
    if isCheckbox then
        local box = CreateFrame("Frame", nil, row)
        box:SetSize(14, 14)
        box:SetPoint("LEFT", 2, 0)
        Fill(box, 0, 0, 0, 0.5)
        Outline(box, 0.7)
        tick = box:CreateTexture(nil, "ARTWORK")
        tick:SetPoint("TOPLEFT", 3, -3)
        tick:SetPoint("BOTTOMRIGHT", -3, 3)
        tick:SetColorTexture(ACCENT_R, ACCENT_G, ACCENT_B, 1)
        label:SetPoint("LEFT", box, "RIGHT", 8, 0)
    else
        Fill(row, 1, 1, 1, 0.06)
        Outline(row, 0.35)
        label:SetPoint("CENTER")
    end

    function row.Refresh()
        label:SetText(getText())
        if tick then
            tick:SetShown(isTicked() and true or false)
        end
    end
    row:SetScript("OnClick", function()
        onClick()
        ns.RefreshOptions()
    end)
    controls[#controls + 1] = row
    return row
end

local function CreateWindow()
    window = CreateFrame("Frame", addonName .. "Options", UIParent)
    window:SetSize(328, 286)
    -- Where you last put it, or the middle.
    local saved = ns.db.optionsPoint
    if type(saved) == "table" and saved[1] then
        window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
    else
        window:SetPoint("CENTER")
    end
    window:SetFrameStrata("HIGH")
    window:SetToplevel(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint()
        ns.db.optionsPoint = { point, relativePoint, x, y }
    end)
    window:Hide()
    Fill(window, 0.05, 0.05, 0.06, 1)
    Outline(window, 0.55)
    -- Lets Escape close the window.
    tinsert(UISpecialFrames, addonName .. "Options")

    ns.CloseWithPadB(_G[addonName .. "Options"], addonName .. "Options")
    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("MouseTip")
    window.title = title

    local close = CreateFrame("Button", nil, window)
    close:SetSize(30, 30)
    close:SetPoint("TOPRIGHT", -2, -2)
    local closeHover = close:CreateTexture(nil, "HIGHLIGHT")
    closeHover:SetAllPoints()
    closeHover:SetColorTexture(0.9, 0.2, 0.2, 0.45)
    local closeLabel = close:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    closeLabel:SetPoint("CENTER")
    closeLabel:SetText("x")
    close:SetScript("OnClick", function() window:Hide() end)
    window.how = ns.HowToButton(window, "How to use", 92, 24)
    window.how:SetPoint("RIGHT", close, "LEFT", -4, 0)
    window.how:SetScript("OnClick", function() ns.ShowHowTo(window) end)

    CreateRow(window, -46, true,
        function() return "Show tooltips at the mouse" end,
        function() return ns.db.enabled end,
        function() ns.db.enabled = not ns.db.enabled end,
        "Show tooltips at the mouse",
        "Ticked: tooltips for creatures, players and objects show at the mouse. Not ticked: MouseTip leaves every tooltip alone (place and size).")
    CreateRow(window, -74, true,
        function() return "In combat too" end,
        function() return ns.db.inCombat end,
        function() ns.db.inCombat = not ns.db.inCombat end,
        "In combat too",
        "Not ticked: during a fight, tooltips stay in the game's usual corner.")
    CreateRow(window, -102, true,
        function() return "With a controller: lower right corner" end,
        function() return ns.db.padCorner end,
        function() ns.db.padCorner = not ns.db.padCorner end,
        "With a controller: lower right corner",
        "A controller has no mouse pointer to follow, so tooltips go to the lower right corner. Not ticked: at the cursor, as with the mouse.")
    CreateRow(window, -130, true,
        function() return "At a vendor: beside the window" end,
        function() return ns.db.vendorBeside end,
        function() ns.db.vendorBeside = not ns.db.vendorBeside end,
        "At a vendor: beside the window",
        "Ticked: tooltips at a vendor show beside the window, so they don't cover what's for sale. Not ticked: the game's own place.")
    -- Cycles through the positions.
    CreateRow(window, -166, false,
        function() return "Position: " .. ns.Position().label end,
        nil,
        function()
            for index, position in ipairs(ns.POSITIONS) do
                if position.key == ns.Position().key then
                    ns.db.position = ns.POSITIONS[index % #ns.POSITIONS + 1].key
                    return
                end
            end
        end,
        "Position",
        "Where the tooltip sits beside the mouse pointer. Press to try the next place.")
    -- Tooltip size, cycled, separately for the mouse and a controller.
    CreateRow(window, -198, false,
        function() return "Size with the mouse: " .. ns.ScaleLabel(ns.db.scaleMouse) end,
        nil,
        function() ns.NextScale("scaleMouse") end,
        "Size with the mouse",
        "How big tooltips are while you use the mouse. Press for the next size; 100% is the game's own size.")
    CreateRow(window, -228, false,
        function() return "Size with a controller: " .. ns.ScaleLabel(ns.db.scalePad) end,
        nil,
        function() ns.NextScale("scalePad") end,
        "Size with a controller",
        "How big tooltips are while you use a controller (bigger reads better on a handheld). Press for the next size.")

    -- Which input the game says is in use now, so it's clear which of the
    -- two sizes (and the corner) applies at the moment.
    status = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOPLEFT", 16, -262)
    status:SetJustifyH("LEFT")

    -- The controller's cursor doesn't hover: a row's tip comes up as the
    -- cursor arrives on it, and goes as it moves on or the window closes.
    local follow = window.SmartNavigationOnSelect
    local focused
    window.SmartNavigationOnSelect = function(self, button)
        if follow then follow(self, button) end
        if focused and focused ~= button then HideRowTip(focused) end
        focused = button
        if button and button.tip then ns.Try("pad tip", ShowRowTip, button) end
    end
    window:HookScript("OnHide", function()
        if focused then HideRowTip(focused) end
        focused = nil
    end)
end

-- As wide as the longest line needs (a bigger text size, or a handheld's
-- scaling, makes the text wider than the window was made for).
local ROW_WIDTH, WINDOW_WIDTH = 300, 328
function ns.FitOptions()
    if not window then return end
    local widest = ROW_WIDTH
    for _, control in ipairs(controls) do
        local width = tonumber((control.label:GetStringWidth())) or 0
        -- A tick box and its gap come before a checkbox's text; a button's text is centred.
        local needed = control.isCheckbox and (2 + 14 + 8 + width + 10) or (width + 24)
        if needed > widest then widest = math.ceil(needed) end
    end
    if status then
        local width = tonumber((status:GetStringWidth())) or 0
        if width + 4 > widest then widest = math.ceil(width + 4) end
    end
    for _, control in ipairs(controls) do control:SetWidth(widest) end
    -- Wide enough for the title beside How to use as well.
    local titleWidth = tonumber((window.title:GetStringWidth())) or 0
    window:SetWidth(math.ceil(math.max(WINDOW_WIDTH, widest + 28, titleWidth + (tonumber((window.how:GetWidth())) or 92) + 66)))
    return widest
end

function ns.StatusText()
    if ns.padActive then
        return "Using now: controller" .. (ns.db.padCorner and " (tooltips in the lower right corner)" or "")
    end
    return "Using now: mouse"
end

function ns.OptionsShown()
    return window and window:IsShown() or false
end

function ns.RefreshOptions()
    for _, control in ipairs(controls) do
        control.Refresh()
    end
    if status then status:SetText(ns.StatusText()) end
    ns.FitOptions()
end

-- The steps "How to use" shows (HowTo.lua): they follow the settings, and
-- whether a controller is used.
ns.HOWTO = {
    title = "How to use MouseTip",
    back = "To open MouseTip's options: the game's Options > AddOns > MouseTip, or type /mousetip. How to use is at the top.",
    steps = function()
        local steps, db, pad = {}, ns.db, ns.PadHints.PadUI()
        local function Step(icon, head, text)
            steps[#steps + 1] = { icon = "Interface\\Icons\\" .. icon, head = head, text = text }
        end
        if not db.enabled then
            Step("INV_Misc_Spyglass_02", "It's switched off now",
                "Tick Show tooltips at the mouse in MouseTip's options to turn it on.")
            return steps
        end
        Step("INV_Misc_Spyglass_02", "Point at anything",
            "A creature, a player or a mailbox: its tooltip shows at your mouse, not in the corner of the screen.")
        Step("INV_Misc_Gear_01", "Playing with a controller?", db.padCorner
            and "Tooltips go to the lower right corner by themselves. Use the mouse, and they follow it again."
            or "Tick With a controller: lower right corner, and tooltips go there while you use one.")
        Step("INV_Misc_Book_09", "Too small to read?",
            "Press Size with " .. (pad and "a controller" or "the mouse") .. " in MouseTip's options until it reads well.")
        if db.inCombat then
            Step("INV_Sword_04", "In the way during a fight?",
                "Untick In combat too. In fights, tooltips then stay in the game's usual corner.")
        end
        return steps
    end,
}

function ns.ToggleOptions()
    if not window then CreateWindow() end
    if window:IsShown() then
        window:Hide()
    elseif not ns.HowToFirst(window) then
        ns.RefreshOptions()
        window:Show()
        -- Again once the text has been drawn and measured.
        if C_Timer and C_Timer.After then C_Timer.After(0, function() ns.Try("FitOptions", ns.FitOptions) end) end
    end
end

-- Listed in the game's own Options > AddOns, with a button that opens this
-- window: that's where many players look first.
local function RegisterSettings()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("MouseTip")
    local text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
    text:SetWidth(520)
    text:SetJustifyH("LEFT")
    text:SetText("Shows tooltips for things in the world at the mouse instead of the corner of the screen; with a controller, in the lower right corner.")
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate,SecureActionButtonTemplate")
    open:SetSize(220, 26)
    -- A secure button can't be anchored to a line of text (the game refuses
    -- and the page is never listed): to the page, just below the text.
    open:SetPoint("TOPLEFT", text:GetParent(), "TOPLEFT", 16, -58 - math.max(15, text.GetStringHeight and tonumber((text:GetStringHeight())) or 30))
    open:SetText("Open MouseTip's options")
    CloseSettingsThen(open, function()
        ns.ToggleOptions()
    end)
    local category = Settings.RegisterCanvasLayoutCategory(panel, "MouseTip")
    Settings.RegisterAddOnCategory(category)
end
ns.Try("RegisterSettings", RegisterSettings)
