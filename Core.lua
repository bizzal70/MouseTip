local addonName, ns = ...

-- The game puts tooltips for things in the world (creatures, players,
-- objects) in the bottom-right corner of the screen. This moves them to the
-- mouse cursor. Tooltips for buttons and items already sit beside what they
-- describe, and are left alone, except at a vendor: there they go beside
-- the vendor's window, not over the things for sale.

-- Where the tooltip sits relative to the cursor. x and y nudge it clear of
-- the pointer; the "above" anchor is centred by the game and takes none.
ns.POSITIONS = {
    { key = "above", label = "Above the cursor", anchor = "ANCHOR_CURSOR" },
    { key = "right", label = "To the right of the cursor", anchor = "ANCHOR_CURSOR_RIGHT", x = 24, y = 0 },
    { key = "left", label = "To the left of the cursor", anchor = "ANCHOR_CURSOR_LEFT", x = -24, y = 0 },
}

local defaults = {
    enabled = true,
    -- Whether tooltips also follow the mouse during combat.
    inCombat = true,
    position = "above",
    -- While a controller is what is being used: the lower right corner.
    padCorner = true,
    -- At a vendor, beside the window.
    vendorBeside = true,
    -- Tooltip size, separately for the mouse and for a controller (1 = the
    -- game's own size, which is never touched then).
    scaleMouse = 1,
    scalePad = 1,
}

-- The sizes the size settings step through.
ns.SCALES = { 0.9, 1, 1.15, 1.3, 1.5 }

-- Whether a controller is the input being used right now. The game says
-- so (GAME_PAD_ACTIVE_CHANGED) whenever it switches between the controller
-- and the mouse and keyboard, but not at login. Each computer keeps its own
-- saved settings, so the input last used on this one is where it starts
-- (a handheld starts on the controller, a desk PC on the mouse).
ns.padActive = false

function ns.Print(msg)
    print("|cffd9a066MouseTip|r: " .. tostring(msg))
end

function ns.Position()
    for _, position in ipairs(ns.POSITIONS) do
        if position.key == ns.db.position then return position end
    end
    return ns.POSITIONS[1]
end

-- Playing with a controller: there is no mouse pointer to follow, so the
-- lower right corner of the screen, out of the way. One function made once
-- and handed to pcall with its arguments (not a new closure per tooltip:
-- world tooltips show many times a second while the camera moves).
local function PlaceInCorner(tooltip, parent)
    tooltip:SetOwner(parent or UIParent, "ANCHOR_NONE")
    tooltip:ClearAllPoints()
    tooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -(CONTAINER_OFFSET_X or 0) - 13, CONTAINER_OFFSET_Y or 0)
end

-- Runs after the game has given a tooltip its default place, and gives it a
-- place at the cursor instead.
local function MoveToCursor(tooltip, parent)
    local db = ns.db
    if not db or not db.enabled then return end
    if not db.inCombat and InCombatLockdown() then return end
    if tooltip.IsForbidden and tooltip:IsForbidden() then return end
    if db.padCorner and ns.padActive then
        pcall(PlaceInCorner, tooltip, parent)
        return
    end
    local position = ns.Position()
    -- If the client refuses (it restricts some things in combat), the
    -- tooltip simply stays where the game put it.
    pcall(tooltip.SetOwner, tooltip, parent or UIParent, position.anchor, position.x or 0, position.y or 0)
end

hooksecurefunc("GameTooltip_SetDefaultAnchor", MoveToCursor)

-- At a vendor the game puts an item's tooltip over its button, growing up;
-- a tall one is pushed down by the top of the screen and covers the names
-- and prices. It asks for that place again several times a second
-- (UpdateTooltip), so the place is changed right as the game sets it, before
-- the tooltip has any lines: no flicker.
local VENDOR_ROOM, VENDOR_GAP = 300, 10

local function InVendorWindow(owner)
    local at = owner
    for _ = 1, 8 do
        if at == MerchantFrame then return true end
        if type(at) ~= "table" or not at.GetParent then return false end
        at = at:GetParent()
    end
    return false
end

local placing = false
local vendorOwner          -- whose tooltip is beside the vendor's window
-- The side of the vendor's window the tooltip is on now ("right" or
-- "left"), nil for any other tooltip; and how much smaller it is, to fit.
local vendorSide, shrink = nil, 1
local function AnchorBesideVendor(tooltip)
    tooltip:ClearAllPoints()
    if vendorSide == "right" then
        tooltip:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", VENDOR_GAP, 0)
    else
        tooltip:SetPoint("TOPRIGHT", MerchantFrame, "TOPLEFT", -VENDOR_GAP, 0)
    end
end
local function PlaceBesideVendor(tooltip, owner)
    local scale = MerchantFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, right = MerchantFrame:GetLeft() * scale, MerchantFrame:GetRight() * scale
    local onRight = UIParent:GetWidth() - right >= VENDOR_ROOM
    -- No room on either side: the game's own place.
    if not onRight and left < VENDOR_ROOM then return end
    tooltip:SetOwner(owner, "ANCHOR_NONE")
    vendorSide, vendorOwner = onRight and "right" or "left", owner
    AnchorBesideVendor(tooltip)
end

function ns.VendorTooltip(tooltip, owner)
    local db = ns.db
    if placing then return end
    vendorSide = nil
    ns.VendorPlace(tooltip, owner, db)
    -- Not a vendor's tooltip any more: its own size again.
    if not vendorSide and shrink ~= 1 then shrink = 1; ns.ApplyScale(tooltip) end
    if not vendorSide then ns.EquippedOwnSize() end
end

function ns.VendorPlace(tooltip, owner, db)
    if not db or not db.enabled or not db.vendorBeside then return end
    if not MerchantFrame or not MerchantFrame:IsShown() then return end
    if tooltip.IsForbidden and tooltip:IsForbidden() then return end
    placing = true
    pcall(function() if InVendorWindow(owner) then PlaceBesideVendor(tooltip, owner) end end)
    placing = false
end
hooksecurefunc(GameTooltip, "SetOwner", ns.VendorTooltip)

-- Gear: the game moves the tooltip over to make room for the "Equipped" ones
-- (TooltipComparisonManager, SetAnchorType), which leaves one placed by hand
-- without a place. Put it back; the "Equipped" ones follow it.
function ns.KeepBesideVendor(tooltip)
    if placing or not vendorSide or not MerchantFrame or not MerchantFrame:IsShown() then return end
    placing = true
    pcall(function() if tooltip:GetOwner() == vendorOwner then AnchorBesideVendor(tooltip) end end)
    placing = false
end
if GameTooltip.SetAnchorType then hooksecurefunc(GameTooltip, "SetAnchorType", ns.KeepBesideVendor) end

local VENDOR_SMALLEST, BAGS_GAP = 0.75, 4
-- The open bags (one window, or one for each bag), left to right edge. Only
-- those the tooltip would reach: between `top` and `bottom` on the screen.
local function EachBag(top, bottom, run)
    local function Look(bag)
        if not bag or not bag:IsShown() then return end
        local scale = bag:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local left, right = bag:GetLeft(), bag:GetRight()
        if not left or not right then return end
        if bag:GetBottom() * scale < top and bag:GetTop() * scale > bottom then run(left * scale, right * scale) end
    end
    Look(ContainerFrameCombinedBags)
    for index = 1, 13 do Look(_G["ContainerFrame" .. index]) end
end

-- The room between the vendor's window and what is next on that side: your
-- bags (where they reach between `top` and `bottom`) or the screen's edge.
local function RoomBesideVendor(top, bottom)
    local scale = MerchantFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local left, right = MerchantFrame:GetLeft() * scale - VENDOR_GAP, MerchantFrame:GetRight() * scale + VENDOR_GAP
    local room = vendorSide == "right" and UIParent:GetWidth() - right or left
    EachBag(top, bottom, function(bagLeft, bagRight)
        if vendorSide == "right" and bagLeft >= right then room = math.min(room, bagLeft - right - BAGS_GAP)
        elseif vendorSide == "left" and bagRight <= left then room = math.min(room, left - bagRight - BAGS_GAP) end
    end)
    return room
end

-- Once the tooltip has its lines: too wide for the room between the vendor
-- and your bags (or the edge of the screen), it gets a little smaller. Never
-- so small that it can't be read: then it lies on the bags, as before.
local function FitVendor(tooltip)
    if not vendorSide or not MerchantFrame then return end
    local width, height = tooltip:GetWidth(), tooltip:GetHeight()
    if issecretvalue and (issecretvalue(width) or issecretvalue(height)) then return end
    if width <= 0 then return end
    local base = ns.padActive and ns.db.scalePad or ns.db.scaleMouse
    local top = MerchantFrame:GetTop() * MerchantFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local room = RoomBesideVendor(top, top - height * base)
    local fit = room / (width * base)
    if fit >= 1 then fit = 1
    elseif fit * base < VENDOR_SMALLEST then fit = math.min(1, VENDOR_SMALLEST / base) end
    if math.abs(fit - shrink) < 0.001 then return end
    shrink = fit
    ns.ApplyScale(tooltip)
end
function ns.FitVendor(tooltip) pcall(FitVendor, tooltip) end
GameTooltip:HookScript("OnShow", ns.FitVendor)
-- Other addons' lines (prices) come later and make it wider.
GameTooltip:HookScript("OnSizeChanged", ns.FitVendor)

-- The "Equipped" tooltips go under the item's own, side by side. The game puts
-- them next to it, where there's no room for two: they lay on each other and
-- on your bags, or on the vendor's list (seen 1 Jan 2027).
local EQUIPPED_GAP = 24      -- room for the "Equipped" tab on top of them
local ownScale = {}          -- their own sizes, to give back
local function EquippedOwnSize()
    for side, scale in pairs(ownScale) do side:SetScale(scale); ownScale[side] = nil end
end
ns.EquippedOwnSize = EquippedOwnSize
local function PlaceEquipped(tooltip)
    local shown, wide, tall = {}, 0, 0
    for _, side in ipairs(tooltip.shoppingTooltips) do
        if side:IsShown() then
            shown[#shown + 1] = side
            ownScale[side] = ownScale[side] or side:GetScale()
            -- As big as it would be at its own size.
            local full = side:GetEffectiveScale() / side:GetScale() * ownScale[side] / UIParent:GetEffectiveScale()
            wide, tall = wide + side:GetWidth() * full, math.max(tall, side:GetHeight() * full)
        end
    end
    if #shown == 0 or wide <= 0 then return end
    local top = MerchantFrame:GetTop() * MerchantFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        - tooltip:GetHeight() * tooltip:GetEffectiveScale() / UIParent:GetEffectiveScale() - EQUIPPED_GAP
    local fit = math.max(VENDOR_SMALLEST, math.min(1, RoomBesideVendor(top, top - tall) / wide))
    -- No room under it: where the game put them.
    if top - tall * fit < 0 then EquippedOwnSize(); return end
    local near, far = "LEFT", "RIGHT"
    if vendorSide == "left" then near, far = far, near end
    for index, side in ipairs(shown) do
        local scale = ownScale[side] * fit
        if math.abs(side:GetScale() - scale) > 0.001 then side:SetScale(scale) end
        side:ClearAllPoints()
        if index == 1 then side:SetPoint("TOP" .. near, tooltip, "BOTTOM" .. near, 0, -EQUIPPED_GAP)
        else side:SetPoint("TOP" .. near, shown[index - 1], "TOP" .. far, 0, 0) end
    end
end
function ns.VendorEquipped(manager)
    if not vendorSide or not MerchantFrame or not MerchantFrame:IsShown() or manager.tooltip ~= GameTooltip then return end
    ns.Try("VendorEquipped", PlaceEquipped, GameTooltip)
end
if type(TooltipComparisonManager) == "table" and TooltipComparisonManager.AnchorShoppingTooltips then
    hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", ns.VendorEquipped)
end

-- Something puts them back where the game had them (seen 1 Jan 2027), so look
-- again right after the tooltip's own update, before it's drawn: no flicker.
function ns.CheckEquipped(tooltip)
    if not vendorSide or not MerchantFrame or not MerchantFrame:IsShown() then return end
    for _, side in ipairs(tooltip.shoppingTooltips or {}) do
        if side:IsShown() then
            local _, to = side:GetPoint(1)
            if side:GetNumPoints() ~= 1 or to ~= tooltip then ns.Try("VendorEquipped", PlaceEquipped, tooltip) end
            return
        end
    end
end
GameTooltip:HookScript("OnUpdate", function(self) pcall(ns.CheckEquipped, self) end)

-- The tooltip's size for the input in use. At the game's own size (100%)
-- it is left alone, so other tooltip addons' sizes aren't fought over.
-- Turned off, MouseTip leaves tooltips fully alone: no size either (a size
-- it set before being turned off is put back to the game's own once).
local sized = false
function ns.ApplyScale(tooltip)
    local db = ns.db
    if not db or (tooltip.IsForbidden and tooltip:IsForbidden()) then return end
    local scale = 1
    if db.enabled then scale = ns.padActive and db.scalePad or db.scaleMouse end
    scale = scale * shrink
    if scale == 1 and not sized then return end
    sized = scale ~= 1
    pcall(tooltip.SetScale, tooltip, scale)
end
GameTooltip:HookScript("OnShow", ns.ApplyScale)

function ns.ScaleLabel(scale)
    return ("%d%%"):format(math.floor((scale or 1) * 100 + 0.5))
end

function ns.NextScale(key)
    local current = ns.db[key] or 1
    for index, scale in ipairs(ns.SCALES) do
        if math.abs(scale - current) < 0.001 then
            ns.db[key] = ns.SCALES[index % #ns.SCALES + 1]
            return
        end
    end
    ns.db[key] = 1
end

local function Describe()
    if not ns.db.enabled then
        return "Tooltips are in the game's usual place."
    end
    return ("Tooltips appear %s%s%s."):format(ns.Position().label:lower(),
        ns.db.inCombat and "" or ", except in combat",
        ns.db.padCorner and "; with a controller, in the lower right corner" or "")
end

SLASH_MOUSETIP1 = "/mousetip"
SLASH_MOUSETIP2 = "/mtip"
SlashCmdList.MOUSETIP = function(msg)
    local command = (msg or ""):lower():match("^%s*(%S*)")
    if command == "" or command == "options" then
        ns.ToggleOptions()
        return
    elseif command == "how" or command == "howto" then
        ns.ShowHowTo(ns.OptionsShown() and MouseTipOptions or nil)
        return
    elseif command == "on" then
        ns.db.enabled = true
    elseif command == "off" then
        ns.db.enabled = false
    elseif command == "toggle" then
        ns.db.enabled = not ns.db.enabled
    elseif command == "combat" then
        ns.db.inCombat = not ns.db.inCombat
    elseif command == "pad" or command == "controller" or command == "gamepad" then
        ns.db.padCorner = not ns.db.padCorner
    elseif command == "vendor" then
        ns.db.vendorBeside = not ns.db.vendorBeside
        ns.Print(ns.db.vendorBeside and "At a vendor, tooltips go beside the window."
            or "At a vendor, tooltips are in the game's own place.")
        ns.RefreshOptions()
        return
    elseif command == "above" or command == "right" or command == "left" then
        ns.db.position = command
    elseif command == "size" then
        local key = ns.padActive and "scalePad" or "scaleMouse"
        ns.NextScale(key)
        ns.Print(("Tooltip size with %s: %s."):format(ns.padActive and "a controller" or "the mouse", ns.ScaleLabel(ns.db[key])))
        ns.RefreshOptions()
        return
    elseif command == "debug" then
        local version = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version") or "?"
        ns.Print(("version %s; %s; controller in use: %s; size %s (mouse) / %s (controller).")
            :format(tostring(version), Describe(), tostring(ns.padActive), ns.ScaleLabel(ns.db.scaleMouse), ns.ScaleLabel(ns.db.scalePad)))
        return
    else
        ns.Print("/mousetip - open the options")
        ns.Print("/mousetip on, off or toggle - tooltips at the mouse, or left alone (the game's usual place and size)")
        ns.Print("/mousetip above, right or left - where the tooltip sits beside the cursor")
        ns.Print("/mousetip combat - whether tooltips also follow the mouse in combat")
        ns.Print("/mousetip pad - with a controller, tooltips in the lower right corner (on) or at the cursor")
        ns.Print("/mousetip vendor - at a vendor, tooltips beside the window (on) or in the game's own place")
        ns.Print("/mousetip size - tooltip size for the input you're using now (mouse and controller are set apart)")
        ns.Print("/mousetip debug - version and settings, for a bug report")
        return
    end
    ns.Print(Describe())
    ns.RefreshOptions()
end

-- Entry in the minimap's addon list.
function MouseTip_OnAddonCompartmentClick()
    ns.ToggleOptions()
end

-- Other addons that move tooltips themselves: MouseTip says so once, since
-- the two would pull the tooltip in different directions.
local OTHER_TOOLTIP_ADDONS = { "ElvUI", "TipTac", "TipTop", "TinyTooltip", "Leatrix_Plus" }

-- Key bindings (Key Bindings > AddOns > MouseTip).
BINDING_HEADER_MOUSETIP = "MouseTip"
BINDING_NAME_MOUSETIP_OPTIONS = "Open MouseTip's options"
BINDING_NAME_MOUSETIP_TOGGLE = "Tooltips at the mouse on or off"
function MouseTip_ToggleOptions() ns.ToggleOptions() end
function MouseTip_Toggle() SlashCmdList.MOUSETIP("toggle") end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
pcall(frame.RegisterEvent, frame, "GAME_PAD_ACTIVE_CHANGED")
frame:SetScript("OnEvent", function(self, event, loaded)
    if event == "GAME_PAD_ACTIVE_CHANGED" then
        ns.padActive = loaded and true or false
        if ns.db then ns.db.lastPad = ns.padActive end
        -- The options' "Using now" line follows the switch.
        if ns.OptionsShown and ns.OptionsShown() then ns.RefreshOptions() end
        return
    end
    if event == "PLAYER_LOGIN" then
        if not ns.db then return end
        if not ns.db.welcomed then
            ns.db.welcomed = true
            ns.Print("On: tooltips for things in the world show at the mouse (with a controller, in the lower right corner). /mousetip for options.")
        end
        if not ns.db.warnedOther and C_AddOns and C_AddOns.IsAddOnLoaded then
            for _, name in ipairs(OTHER_TOOLTIP_ADDONS) do
                local ok, loadedOther = pcall(C_AddOns.IsAddOnLoaded, name)
                if ok and loadedOther then
                    ns.db.warnedOther = true
                    ns.Print(("%s also places tooltips. If they jump about, turn tooltip placement off in one of the two (/mousetip off here)."):format(name))
                    break
                end
            end
        end
        return
    end
    if loaded ~= addonName then return end
    if MouseTipDB == nil then MouseTipDB = { howToDue = true } end    -- "How to use", once (HowTo.lua)
    for key, value in pairs(defaults) do
        if MouseTipDB[key] == nil then
            MouseTipDB[key] = value
        end
    end
    ns.db = MouseTipDB
    -- Start on the input last used on this computer.
    ns.padActive = MouseTipDB.lastPad and true or false
    self:UnregisterEvent("ADDON_LOADED")
end)
