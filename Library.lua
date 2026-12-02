-- VLG 1.6.0 — standalone client UI library. MIT; see LICENSE.
-- Returns the library from either require(ModuleScript) or a runtime-provided compiler.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local Teams = game:GetService("Teams")

local Library = {
    Name = "VLG", Version = "1.6.0", Windows = {}, Options = {}, Toggles = {},
    Labels = {}, Buttons = {}, LocalPlayer = Players.LocalPlayer,
    IsRobloxFocused = true, DevicePlatform = nil, IsMobile = UserInputService.TouchEnabled,
    ScreenGui = nil, Floats = nil, Overlay = nil, ModalElement = nil, NotificationArea = nil,
    Window = nil, WindowContainer = nil, WindowContainerFrame = nil, ActiveTab = nil,
    ToggleKeybind = Enum.KeyCode.RightShift,
    Tabs = {}, TabButtons = {}, DependencyBoxes = {}, Notifications = {},
    NotificationHistory = {}, NotificationUnreadCount = 0, NotificationBadge = nil,
    NotificationBadges = {}, NotificationBell = nil, NotificationMini = nil,
    Dialogues = {}, ActiveLoading = nil, KeybindFrame = nil, KeybindContainer = nil,
    KeybindToggles = {}, Popups = {}, ContextMenus = {}, DraggableElements = {}, PopOut = {},
    SearchText = "", Searching = false, GlobalSearch = false,
    FuzzySearch = true, SearchValues = true, LastSearchTab = nil,
    NotificationSide = "Right", NotificationHistoryLimit = 30,
    NotifyOnError = true, ShowCustomCursor = false, ForceCheckbox = false,
    CornerRadius = 20, DPIScale = 1, Toggled = true, Unloaded = false,
    Animations = { ButtonClick = true, WindowOpen = false, WindowClose = false,
        TabTransition = true, ControlHover = true, SubTabUnderline = true }, Signals = {}, UnloadSignals = {},
    OriginalMinSize = Vector2.new(300, 280), MinSize = Vector2.new(300, 280),
    Scales = {}, ScalesOffset = {}, BackgroundTargets = {}, ImageManager = {},
    Corners = {}, TweenInfo = TweenInfo.new(.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    NotifyTweenInfo = TweenInfo.new(.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Registry = setmetatable({}, { __mode = "k" }), Scheme = {},
    IconModule = nil, NotificationTypeColors = {
        Error = Color3.fromRGB(255, 76, 76), Warning = Color3.fromRGB(255, 176, 32),
        Success = Color3.fromRGB(96, 216, 118), Info = Color3.fromRGB(96, 165, 255),
    },
}
local finite
local Window = {}
local Tab = {}
local Section = {}
local Control = {}
Window.__index = Window
Tab.__index = Tab
Section.__index = Section
Control.__index = Control

local THEMES = {
    Dark = {
        Background = Color3.fromRGB(12, 14, 17), Surface = Color3.fromRGB(23, 26, 30),
        Input = Color3.fromRGB(36, 40, 46), Border = Color3.fromRGB(128, 136, 146),
        Text = Color3.fromRGB(242, 244, 247), Muted = Color3.fromRGB(180, 187, 197),
        Accent = Color3.fromRGB(70, 174, 255), OnAccent = Color3.fromRGB(8, 22, 37),
    },
    Light = {
        Background = Color3.fromRGB(224, 230, 236), Surface = Color3.fromRGB(243, 247, 251),
        Input = Color3.fromRGB(206, 215, 224), Border = Color3.fromRGB(96, 107, 120),
        Text = Color3.fromRGB(21, 27, 35), Muted = Color3.fromRGB(63, 74, 87),
        Accent = Color3.fromRGB(33, 128, 222), OnAccent = Color3.fromRGB(248, 250, 253),
    },
}

local SCHEME_ALIASES = {
    BackgroundColor = "Background", MainColor = "Surface", AccentColor = "Accent",
    OutlineColor = "Border", FontColor = "Text", Font = "Font",
    RedColor = "RedColor", BlueColor = "BlueColor", DestructiveColor = "RedColor",
    DarkColor = "DarkColor", WhiteColor = "WhiteColor", BackgroundImage = "BackgroundImage",
}

local DEFAULT_ICONS = {
    overview = "◎", players = "♧", world = "◎", settings = "⚙",
    close = "×", search = "⌕", notification = "♢", check = "✓",
}

Library.Scheme = {
    BackgroundColor = THEMES.Dark.Background, MainColor = THEMES.Dark.Surface,
    AccentColor = THEMES.Dark.Accent, OutlineColor = THEMES.Dark.Border,
    FontColor = THEMES.Dark.Text, Font = Enum.Font.Gotham,
    RedColor = Color3.fromRGB(255, 76, 76), BlueColor = Color3.fromRGB(70, 174, 255),
    DestructiveColor = Color3.fromRGB(255, 76, 76), DarkColor = Color3.fromRGB(12, 14, 17),
    WhiteColor = Color3.fromRGB(242, 244, 247), BackgroundImage = "",
}
setmetatable(Library.Scheme, { __index = function(scheme, key)
    local deprecated = { Red = "RedColor", Blue = "BlueColor", White = "WhiteColor", Dark = "DarkColor" }
    local replacement = deprecated[key]
    if replacement then
        warn("[VLG] Scheme." .. key .. " is deprecated; use Scheme." .. replacement)
        return rawget(scheme, replacement)
    end
    return nil
end })

Library.Templates = {
    Frame = { BorderSizePixel = 0 }, ImageLabel = { BackgroundTransparency = 1, BorderSizePixel = 0 },
    ImageButton = { BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false },
    ScrollingFrame = { BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3 },
    TextLabel = { BackgroundTransparency = 1, BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13 },
    TextButton = { BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13, AutoButtonColor = false },
    TextBox = { BorderSizePixel = 0, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false },
    UIListLayout = { SortOrder = Enum.SortOrder.LayoutOrder }, UIStroke = { Thickness = 1 },
    Window = { Size = Vector2.new(860, 610), AutoShow = true, Center = true, Resizable = true,
        AlwaysOnTop = true, Snapping = true, SnapDistance = 14, SnapMargin = 12,
        SearchbarSize = 220, GlobalSearch = false, FuzzySearch = true, SearchValues = true,
        Minimizable = true, MinimizeKeybind = nil, MinimizedWidth = 220, CornerRadius = 20,
        NotifySide = "Right", ShowCustomCursor = false, Glow = false, Shadow = false,
        Gradient = true, BackgroundVideo = nil, FullscreenBackground = false,
        Font = Enum.Font.Gotham, ToggleKeybind = Enum.KeyCode.RightShift, ShowMobileButtons = true,
        UnlockMouseWhileOpen = false, RightClickButtons = true, ActivateButtonKeybind = Enum.KeyCode.P,
        EnableSidebarResize = false, EnableCompacting = true,
        MinSidebarWidth = 145, SidebarCompactWidth = 58, BackgroundImage = nil,
        Animations = { ButtonClick = true, TabTransition = true, SubTabUnderline = true },
        TabTransitionTime = .16, TabSwipeOffset = 60, TabSwipeFrom = "Content", TabButtonsStyle = "Pill" },
    Groupbox = { CornerRadius = 18, Visible = true }, Tabbox = { CornerRadius = 18, Visible = true },
    Dialog = { Visible = false, Modal = true }, Popup = { Visible = false },
    Loading = { Visible = false }, Toggle = { Default = false, Disabled = false, Visible = true },
    Input = { Default = "", Disabled = false, Visible = true }, Slider = { Min = 0, Max = 100, Step = 1, Disabled = false },
    Dropdown = { Options = {}, Values = {}, Multi = false, DisabledValues = {}, Disabled = false, Visible = true },
    PriorityDropdown = { Options = {}, Values = {}, Default = {}, Disabled = false },
    Viewport = { Visible = true }, Image = { Visible = true }, PlayerInfo = { Visible = true },
    Video = { Visible = true, Loop = true }, UIPassthrough = { Enabled = false },
    KeyPicker = { Mode = "Press", Disabled = false }, ColorPicker = { Default = Color3.new(1,1,1), Disabled = false },
}

Library.ParentUI = function(player)
    player = player or Players.LocalPlayer
    assert(player and player:IsA("Player"), "ParentUI expects a Player")
    return player:WaitForChild("PlayerGui")
end

local function getRobloxAssetId(value)
    if type(value) == "number" and value > 0 and value % 1 == 0 then
        return "rbxassetid://" .. tostring(value)
    end
    if type(value) ~= "string" then return nil end
    local numeric = value:match("^(%d+)$")
    if numeric then return "rbxassetid://" .. numeric end
    if value:match("^rbxassetid://%d+$") or value:match("^rbxthumb://type=") then return value end
    local host = value:match("^https?://([^/]+)/")
    local id = value:match("[?&]id=(%d+)") or value:match("^https?://www%.roblox%.com/library/(%d+)")
    if id and (host == "www.roblox.com" or host == "roblox.com" or host == "assetdelivery.roblox.com") then
        return "rbxassetid://" .. id
    end
    return nil
end

-- Legacy names retain PlayerGui parenting. They do not provide GUI concealment.
local function gethui(player)
    return Library.ParentUI(player)
end
local function protectgui(gui)
    return gui
end
function Library:GetParent(player)
    return gethui(player or self.LocalPlayer)
end
function Library:GetHiddenUI(player)
    return gethui(player or self.LocalPlayer)
end
function Library:ProtectGui(gui)
    return protectgui(gui)
end

function Library:FillInstance(properties, object)
    assert(typeof(object) == "Instance" and type(properties) == "table", "FillInstance expects properties and an Instance")
    local registry = self.Registry[object] or {}
    for property, token in pairs(properties) do
        local value = token
        if type(token) == "function" then
            local ok, result = pcall(token, self.Scheme)
            if ok then value = result; registry[property] = token end
        elseif type(token) == "string" and (property:match("Color3$") or property == "Color") then
            local key = SCHEME_ALIASES[token] or token
            local schemeValue = self.Scheme[token] or self.Scheme[key]
            if schemeValue ~= nil then value = schemeValue; registry[property] = token end
        end
        pcall(function() object[property] = value end)
    end
    if next(registry) then self.Registry[object] = registry end
    return object
end

function Library:RequestBackgroundAsset(url)
    local assetId = getRobloxAssetId(url)
    if assetId then return true, assetId end
    return false, "Upload the image to Roblox and pass its rbxassetid:// ID; a LocalScript cannot turn downloaded bytes into a Roblox image asset."
end
Library.GetBackgroundAsset = function(self, url)
    local ok, value = self:RequestBackgroundAsset(url)
    return ok and value or nil
end

local function copyProperties(source)
    local result = {}
    for key, value in pairs(source or {}) do result[key] = value end
    return result
end

function Library:New(className, properties, parent)
    local props = copyProperties(self.Templates[className])
    for key, value in pairs(properties or {}) do props[key] = value end
    if props.ZIndex == nil and parent and parent:IsA("GuiObject") then props.ZIndex = parent.ZIndex end
    local object = Instance.new(className)
    self:FillInstance(props, object)
    object.Parent = parent
    if className == "TextButton" or className == "ImageButton" then
        local clickScale = Instance.new("UIScale")
        clickScale.Name = "VLGClickScale"
        clickScale.Scale = 1
        clickScale.Parent = object
        if self.Animations.ButtonClick then
            local pressed = false
            object.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    pressed = true
                    TweenService:Create(clickScale, TweenInfo.new(.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = .965 }):Play()
                end
            end)
            object.InputEnded:Connect(function(input)
                if pressed and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                    pressed = false
                    TweenService:Create(clickScale, TweenInfo.new(.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                end
            end)
        end
    end
    return object
end

function Library:AddToRegistry(object, property, schemeKey)
    assert(typeof(object) == "Instance", "AddToRegistry expects an Instance")
    local entry = self.Registry[object] or {}
    if type(property) == "table" then
        for key, value in pairs(property) do entry[key] = value end
    else
        assert(type(property) == "string", "AddToRegistry expects a property name or map")
        entry[property] = schemeKey
    end
    self.Registry[object] = entry
    return object
end

function Library:RemoveFromRegistry(object, property)
    if property then
        local entry = self.Registry[object]
        if entry then entry[property] = nil; if next(entry) == nil then self.Registry[object] = nil end end
    else
        self.Registry[object] = nil
    end
end

function Library:UpdateColorsUsingRegistry(scheme)
    if type(scheme) == "table" then
        for key, value in pairs(scheme) do self.Scheme[key] = value end
    end
    for object, properties in pairs(self.Registry) do
        if object.Parent then
            for property, token in pairs(properties) do
                local ok, value = pcall(function()
                    if type(token) == "function" then return token(self.Scheme) end
                    return self.Scheme[token] or self.Scheme[SCHEME_ALIASES[token] or token] or self.Scheme[(function()
                        for alias, target in pairs(SCHEME_ALIASES) do if target == token then return alias end end
                    end)()]
                end)
                if ok and value ~= nil then pcall(function() object[property] = value end) end
            end
        else
            self.Registry[object] = nil
        end
    end
end

function Library:SetDPIScale(scale)
    assert(finite(scale) and scale > 0, "DPI scale must be a positive finite number")
    if scale > 2 then scale /= 100 end -- Obsidian percentages; existing .5–2 multipliers remain valid.
    self.DPIScale = math.clamp(scale, .5, 2)
    for _, window in pairs(self.Windows) do window:SetDPIScale(self.DPIScale) end
    return self.DPIScale
end

function Library:GiveSignal(signal)
    assert(typeof(signal) == "RBXScriptConnection", "GiveSignal expects an RBXScriptConnection")
    table.insert(self.Signals, signal)
    return signal
end

function Library:GetIcon(name)
    if self.IconModule and type(self.IconModule[name]) == "string" then return self.IconModule[name] end
    return DEFAULT_ICONS[string.lower(tostring(name))] or "•"
end

function Library:GetCustomIcon(name)
    local icons = self.IconModule and (self.IconModule.Icons or self.IconModule)
    if type(icons) ~= "table" then return nil end
    local entry = icons[name] or icons[string.lower(tostring(name))]
    if type(entry) == "table" then entry = entry.Image or entry.Url or entry.AssetId or entry.Id end
    return getRobloxAssetId(entry)
end

function Library:SetIconModule(moduleTable)
    assert(type(moduleTable) == "table", "SetIconModule expects a table of icon names to Roblox asset IDs")
    self.IconModule = moduleTable
    return self
end

function Library:LoadIconModule(url)
    assert(type(url) == "string" and url:match("^https://"), "Icon manifest must use HTTPS")
    local ok, body = pcall(function() return HttpService:GetAsync(url) end)
    if not ok then return false, "HTTP request failed: " .. tostring(body) end
    if #body > 2_000_000 then return false, "Icon manifest exceeds 2 MB" end
    local decodedOk, manifest = pcall(function() return HttpService:JSONDecode(body) end)
    if not decodedOk or type(manifest) ~= "table" then
        return false, "Expected a JSON manifest mapping icon names to uploaded Roblox asset IDs; remote Luau source is not executed."
    end
    local icons = manifest.Icons or manifest.icons or manifest
    if type(icons) ~= "table" then return false, "Manifest must contain an Icons table" end
    local normalized, count = {}, 0
    for name, entry in pairs(icons) do
        if type(name) == "string" then
            if type(entry) == "table" then entry = entry.Image or entry.Url or entry.AssetId or entry.Id end
            local asset = getRobloxAssetId(entry)
            if asset then normalized[name] = asset; count += 1 end
        end
    end
    if count == 0 then return false, "Manifest has no valid Roblox asset IDs" end
    self.IconModule = normalized
    return true, count
end

function Library:ApplyLucideIcon(target, name)
    assert(typeof(target) == "Instance" and (target:IsA("ImageLabel") or target:IsA("ImageButton")), "Icon target must be an ImageLabel or ImageButton")
    local asset = self:GetCustomIcon(name)
    if not asset then return false, "Icon is not present in the icon manifest" end
    target.Image = asset
    return true
end

function Library:Validate(condition, message)
    if not condition then return false, message or "Validation failed" end
    return true
end

function Library:SafeCallback(callback, ...)
    if type(callback) ~= "function" then return true end
    local args = table.pack(...)
    local ok, result = xpcall(function() return callback(table.unpack(args, 1, args.n)) end, debug.traceback)
    if not ok then
        local err = tostring(result)
        task.defer(function() error(err, 0) end)
        if self.NotifyOnError then
            for _, window in pairs(self.Windows) do window:Notify(err, "Error") end
        end
        return false, result
    end
    return true, result
end

function Library:GetBetterColor(color)
    assert(typeof(color) == "Color3", "Expected Color3")
    return color:Lerp(Color3.new(1, 1, 1), .18)
end
function Library:GetLighterColor(color, amount)
    assert(typeof(color) == "Color3", "Expected Color3")
    return color:Lerp(Color3.new(1, 1, 1), math.clamp(amount or .2, 0, 1))
end
function Library:GetDarkerColor(color, amount)
    assert(typeof(color) == "Color3", "Expected Color3")
    return color:Lerp(Color3.new(0, 0, 0), math.clamp(amount or .2, 0, 1))
end

function Library:GetKeyString(key)
    if typeof(key) ~= "EnumItem" then return tostring(key or "") end
    return key.Name
end

function Library:GetTextBounds(text, size, font, bounds)
    if typeof(size) == "EnumItem" then size, font = font, size end
    return TextService:GetTextSize(tostring(text), size or 13, font or Enum.Font.Gotham, bounds or Vector2.new(1000, 1000))
end

function Library:IsInsideFrame(frame, position)
    if not frame or not frame:IsA("GuiObject") then return false end
    position = position or UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
    local topLeft, size = frame.AbsolutePosition, frame.AbsoluteSize
    return position.X >= topLeft.X and position.X <= topLeft.X + size.X
        and position.Y >= topLeft.Y and position.Y <= topLeft.Y + size.Y
end
function Library:MouseIsOverFrame(frame, position)
    return self:IsInsideFrame(frame, position)
end

function Library:GetActiveSides(frame, viewport)
    if not frame then
        local tab = self.ActiveTab
        return tab and (tab.Sides or tab.Columns) or {}
    end
    assert(frame:IsA("GuiObject"), "GetActiveSides expects a GuiObject")
    viewport = viewport or (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
    local pos, size = frame.AbsolutePosition, frame.AbsoluteSize
    return { Left = pos.X, Right = viewport.X - pos.X - size.X,
        Top = pos.Y, Bottom = viewport.Y - pos.Y - size.Y }
end

function Library:WaitForEvent(signal, timeout, predicate)
    assert(typeof(signal) == "RBXScriptSignal", "WaitForEvent expects an RBXScriptSignal")
    local thread = coroutine.running()
    local finished, connection = false, nil
    connection = signal:Connect(function(...)
        if predicate and not predicate(...) then return end
        if finished then return end
        finished = true
        connection:Disconnect()
        task.spawn(thread, true, ...)
    end)
    if timeout and timeout >= 0 then
        task.delay(timeout, function()
            if finished then return end
            finished = true
            connection:Disconnect()
            task.spawn(thread, false, "timeout")
        end)
    end
    return coroutine.yield()
end

function Library:GetPlayers(excludeLocalPlayer)
    local result = Players:GetPlayers()
    if excludeLocalPlayer then
        local index = table.find(result, Players.LocalPlayer)
        if index then table.remove(result, index) end
    end
    table.sort(result, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
    return result
end
function Library:GetTeams()
    local result = Teams:GetTeams()
    table.sort(result, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)
    return result
end

function Library:StopTween(owner, object)
    if owner and not object then
        pcall(function() owner:Cancel() end)
        return
    end
    local tween = owner and owner._tweens and owner._tweens[object]
    if tween then tween:Cancel(); owner._tweens[object] = nil end
end

function Library.Trim(value)
    return tostring(value):match("^%s*(.-)%s*$")
end
function Library.Round(value, decimals)
    local multiplier = 10 ^ (decimals or 0)
    return math.floor(value * multiplier + .5) / multiplier
end
function Library.GetTableSize(value)
    local count = 0
    for _ in pairs(value or {}) do count += 1 end
    return count
end
function Library.IsSequentialArray(value)
    if type(value) ~= "table" then return false end
    local count, maximum = 0, 0
    for key in pairs(value) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then return false end
        count += 1; maximum = math.max(maximum, key)
    end
    return count == maximum
end

local function isFocusedInput()
    local focused = UserInputService:GetFocusedTextBox()
    return focused ~= nil
end
function Library.IsMouseInput(input)
    return not isFocusedInput() and input and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3
        or input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.MouseWheel)
end
function Library.IsClickInput(input)
    return not isFocusedInput() and input ~= nil and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Return
        or input.KeyCode == Enum.KeyCode.Space)
end
function Library.IsHoverInput(input)
    return not isFocusedInput() and input ~= nil and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch)
end
function Library.IsDragInput(input)
    return not isFocusedInput() and input ~= nil and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch)
end
function Library.IsMouseClickInput(input)
    return not isFocusedInput() and input ~= nil and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3)
end
function Library.IsMovementInput(input)
    return not isFocusedInput() and input ~= nil and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Thumbstick1)
end

function Library:ResetCursorIcon()
    local player = Players.LocalPlayer
    if player then player:GetMouse().Icon = "" end
end
function Library:ChangeCursorIcon(assetId)
    local value = tostring(assetId or "")
    if tonumber(value) then value = "rbxassetid://" .. value end
    if not value:match("^rbxassetid://%d+$") then return false, "Cursor icon must be an uploaded Roblox image asset ID" end
    local player = Players.LocalPlayer
    if not player then return false, "LocalPlayer is not available" end
    player:GetMouse().Icon = value
    return true
end
function Library:ChangeCursorIconSize(size)
    assert(finite(size) and size > 0, "Cursor size must be positive")
    self.CursorIconSize = math.clamp(size, 8, 128)
    for _, window in pairs(self.Windows) do
        if window.Cursor then window.Cursor.Size = UDim2.fromOffset(self.CursorIconSize,self.CursorIconSize) end
    end
    return self.CursorIconSize
end

function Library:CreateDependencyBox(id, requirements)
    assert(type(id) == "string" and id ~= "", "Dependency box needs an id")
    local box = { Id = id, Requirements = requirements or {}, Controls = {}, Visible = true }
    self.DependencyBoxes[id] = box
    return box
end
function Library:UpdateDependencyBoxes(window)
    local windows = window and { window } or self.Windows
    for _, target in pairs(windows) do
        for _, control in pairs(target.Controls) do
            if control.Dependencies then
                local visible = true
                for dependencyId, expected in pairs(control.Dependencies) do
                    local dependency = target.Controls[dependencyId]
                    local actual = dependency and dependency.Value
                    if type(expected) == "function" then
                        local ok, result = pcall(expected, actual, target.Values)
                        if not ok or not result then visible = false; break end
                    elseif actual ~= expected then visible = false; break end
                end
                control.Instance.Visible = visible and control._SearchVisible ~= false
            end
        end
    end
end
function Library:CheckDepbox(box, values)
    if type(box) ~= "table" then return false end
    for id, expected in pairs(box.Requirements or {}) do
        local actual = values and values[id]
        if type(expected) == "function" then
            local ok, result = pcall(expected, actual, values)
            if not ok or not result then return false end
        elseif actual ~= expected then return false end
    end
    return true
end
function Library:RestoreDepbox(box, visible)
    if type(box) == "table" then box.Visible = visible ~= false end
    return box
end

function Library.ImageManager:AddAsset(name, asset, sourceUrl)
    assert(type(name) == "string" and name ~= "", "Asset needs a name")
    local value = getRobloxAssetId(asset)
    if not value and type(sourceUrl) == "string" then value = getRobloxAssetId(sourceUrl) end
    if not value then
        self.Sources = self.Sources or {}
        if type(asset) == "string" and asset:match("^https://") then self.Sources[name] = asset end
        return false, "Upload the image to Roblox first, then pass its asset ID; Studio cannot create image assets from downloaded bytes at runtime."
    end
    self[name] = value
    self.Assets = self.Assets or {}
    self.Assets[name] = value
    return value
end
function Library.ImageManager:GetAsset(name)
    return self[name] or (self.Assets and self.Assets[name])
end
function Library.ImageManager:DownloadAsset(name, force)
    local value = self:GetAsset(name)
    if value then return true, value end
    local source = self.Sources and self.Sources[name]
    local id = getRobloxAssetId(source)
    if id then self[name] = id; return true, id end
    return false, "External files cannot be converted to Roblox image assets in a LocalScript; upload the image and register its asset ID."
end

function Library:RegisterBackgroundTarget(target, assetId, options)
    assert(typeof(target) == "Instance" and target:IsA("GuiObject"), "Background target must be a GuiObject")
    options = options or {}
    local image = getRobloxAssetId(assetId or self.Scheme.BackgroundImage)
    assert(image, "Background must be uploaded to Roblox; pass its rbxassetid:// ID or a Roblox asset URL")
    self.BackgroundTargets[target] = { Image = image, Transparency = options.Transparency or .8, ScaleType = options.ScaleType or Enum.ScaleType.Stretch }
    self:RefreshBackgroundTargets(target)
    return target:FindFirstChild("CustomBackground")
end

function Library:RefreshBackgroundTargets(onlyTarget)
    for target, entry in pairs(self.BackgroundTargets) do
        if (not onlyTarget or onlyTarget == target) and target.Parent then
            local image = target:FindFirstChild("CustomBackground")
            if not image then
                image = Instance.new("ImageLabel")
                image.Name = "CustomBackground"
                image.BackgroundTransparency = 1
                image.BorderSizePixel = 0
                image.Position = UDim2.fromScale(0, 0)
                image.Size = UDim2.fromScale(1, 1)
                image.Active = false
                image.Interactable = false
                image.Parent = target
                local corner = target:FindFirstChildOfClass("UICorner")
                if corner then Instance.new("UICorner", image).CornerRadius = corner.CornerRadius end
            end
            image.Image = entry.Image
            image.ImageTransparency = entry.Transparency
            image.ScaleType = entry.ScaleType
            image.ZIndex = math.max(1, target.ZIndex - 1)
        elseif not target.Parent then
            self.BackgroundTargets[target] = nil
        end
    end
end

local function normalizeSearch(text)
    return string.lower(tostring(text or "")):gsub("%s+", " "):match("^%s*(.-)%s*$")
end

function Library.NormalizeSearch(text)
    return normalizeSearch(text)
end

function Library.FuzzyScore(query, text)
    query, text = normalizeSearch(query), normalizeSearch(text)
    if query == "" then return 1 end
    local at = string.find(text, query, 1, true)
    if at then
        local boundary = at == 1 or text:sub(at - 1, at - 1):match("[%s_%-]")
        return 100 + (boundary and 15 or 0) - at
    end
    local score, last = 0, 0
    for index = 1, #query do
        local found = string.find(text, query:sub(index, index), last + 1, true)
        if not found then return 0 end
        score += 1 / (found - last)
        last = found
    end
    return score
end

function Library.TryFuzzyMatch(query, text)
    return Library.FuzzyScore(query, text) > 0
end

function Library.MatchesSearch(query, values, fuzzy)
    query = normalizeSearch(query)
    if query == "" then return true end
    if type(values) == "string" or type(values) == "number" then values = { tostring(values) } end
    for _, value in ipairs(values or {}) do
        local score = Library.FuzzyScore(query, value)
        if (fuzzy == false and normalizeSearch(value):find(query, 1, true)) or (fuzzy ~= false and score > 0) then return true end
    end
    return false
end

local function new(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function radius(object, amount)
    new("UICorner", { CornerRadius = UDim.new(0, amount) }, object)
end

local function pad(object, amount)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, amount), PaddingRight = UDim.new(0, amount),
        PaddingTop = UDim.new(0, amount), PaddingBottom = UDim.new(0, amount),
    }, object)
    local overlay = object:FindFirstChild("TextOverlay")
    if overlay and overlay:IsA("TextLabel") then pad(overlay, amount) end
end

local function stack(object, gap)
    return new("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, object)
end

local function connect(owner, signal, callback)
    local connection = signal:Connect(callback)
    table.insert(owner._connections, connection)
    return connection
end

local function disconnect(owner)
    for _, connection in ipairs(owner._connections) do connection:Disconnect() end
    table.clear(owner._connections)
    for _, tween in pairs(owner._tweens or {}) do tween:Cancel() end
    table.clear(owner._tweens or {})
end

finite = function(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function keyCode(value)
    if typeof(value) == "EnumItem" and value.EnumType == Enum.KeyCode then return value end
    if type(value) == "string" then
        local ok, result = pcall(function() return Enum.KeyCode[value] end)
        if ok and result then return result end
    end
    return nil
end

function Window:_Call(callback, ...)
    if not callback then return end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[VLG callback] " .. tostring(err)) end
end

function Window:ActivateButton(button)
    button = button or self._hoveredButton or self._selectedButton
    if self.Destroyed or not self.Visible or typeof(button) ~= "Instance" or not button:IsA("GuiButton") then
        return false
    end
    local belongsToWindow = button:IsDescendantOf(self.Screen)
        or (self.Surface and button:IsDescendantOf(self.Surface))
    if not button.Parent or not belongsToWindow or not button.Visible or not button.Interactable then
        return false
    end
    local ok = pcall(function() button:Activate() end)
    return ok
end

function Window:_Bind(object, property, token)
    local bindings = self._bindings[object]
    if not bindings then bindings = {}; self._bindings[object] = bindings end
    bindings[property] = token
    object[property] = type(token) == "function" and token(self.Palette) or self.Palette[token]
    local registry = Library.Registry[object] or {}
    registry[property] = type(token) == "function" and function() return token(self.Palette) end or function()
        return self.Palette[token] or Library.Scheme[token] or Library.Scheme[SCHEME_ALIASES[token] or token]
    end
    Library.Registry[object] = registry
end

function Window:_Forget(root)
    self._bindings[root] = nil
    Library:RemoveFromRegistry(root)
    for _, child in ipairs(root:GetDescendants()) do self._bindings[child] = nil end
    for _, child in ipairs(root:GetDescendants()) do Library:RemoveFromRegistry(child) end
end

function Window:_Tween(owner, object, goals, duration)
    if owner._tweens[object] then owner._tweens[object]:Cancel() end
    if not self.Animations or self.ReducedMotion then
        for property, value in pairs(goals) do object[property] = value end
        return
    end
    local tween = TweenService:Create(object, TweenInfo.new(duration or .14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goals)
    owner._tweens[object] = tween
    tween:Play()
end

function Window:_Text(parent, text, size, muted)
    local label = new("TextLabel", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = tostring(text),
        Font = self.Config and self.Config.Font or Enum.Font.Gotham, TextSize = size or 13, TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
    self:_Bind(label, "TextColor3", muted and "Muted" or "Text")
    return label
end

function Window:_Glass(parent, name, size, opacity)
    local frame = new("Frame", { Name = name, Size = size, BorderSizePixel = 0,
        BackgroundTransparency = opacity or .16 }, parent)
    radius(frame, self.Config and self.Config.CornerRadius or 20)
    self:_Bind(frame, "BackgroundColor3", "Surface")
    local fill = new("UIGradient", { Rotation = 90 }, frame)
    self:_Bind(fill, "Color", function(p)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, p.Surface:Lerp(Color3.fromRGB(202, 229, 255), .12)),
            ColorSequenceKeypoint.new(.42, p.Surface),
            ColorSequenceKeypoint.new(1, p.Surface:Lerp(p.Accent, .18)),
        })
    end)
    local border = new("UIStroke", { Thickness = 1.2, Transparency = .48, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame)
    self:_Bind(border, "Color", "Border")
    local borderGradient = new("UIGradient", { Rotation = 90 }, border)
    self:_Bind(borderGradient, "Color", function(p)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 238, 255)),
            ColorSequenceKeypoint.new(.42, p.Border:Lerp(p.Accent, .32)),
            ColorSequenceKeypoint.new(1, p.Accent:Lerp(Color3.fromRGB(0, 80, 180), .28)),
        })
    end)
    local highlight = new("Frame", { Name = "Reflection", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .93, BorderSizePixel = 0,
        Active = false, Interactable = false, ZIndex = frame.ZIndex }, frame)
    radius(highlight, 20)
    new("UIGradient", { Rotation = 105, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, .18), NumberSequenceKeypoint.new(.3, .82), NumberSequenceKeypoint.new(1, 1),
    }) }, highlight)
    local lowerGlow = new("Frame", { Name = "LowerGlow", AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = .82,
        BorderSizePixel = 0, Active = false, Interactable = false, ZIndex = frame.ZIndex }, frame)
    radius(lowerGlow, 20)
    local glowGradient = new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.48, .8), NumberSequenceKeypoint.new(1, .32),
    }) }, lowerGlow)
    self:_Bind(lowerGlow, "BackgroundColor3", "Accent")
    self:_Bind(glowGradient, "Color", function(p)
        return ColorSequence.new(p.Accent:Lerp(Color3.new(1, 1, 1), .2), p.Accent)
    end)
    return frame
end

function Window:_Button(owner, parent, name, text, plain)
    local button = new("TextButton", {
        Name = name, Text = text or "", Size = UDim2.new(1, 0, 0, 38), BorderSizePixel = 0,
        Font = self.Config and self.Config.Font or Enum.Font.Gotham, TextSize = 12, AutoButtonColor = false, BackgroundTransparency = 1,
        Selectable = true, ZIndex = 2,
    }, parent)
    self:_Bind(button, "TextColor3", "Text")
    local overlay = new("TextLabel", { Name = "TextOverlay", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0, Text = button.Text,
        TextSize = button.TextSize, Font = button.Font, TextWrapped = button.TextWrapped,
        TextXAlignment = button.TextXAlignment, TextYAlignment = button.TextYAlignment,
        TextTruncate = button.TextTruncate, Active = false, Interactable = false,
        ZIndex = button.ZIndex + 10 }, button)
    button.TextTransparency = 1
    self:_Bind(overlay, "TextColor3", "Text")
    connect(owner, button:GetPropertyChangedSignal("Text"), function() overlay.Text = button.Text end)
    for _, property in ipairs({ "TextSize", "Font", "TextWrapped", "TextXAlignment", "TextYAlignment", "TextTruncate" }) do
        connect(owner, button:GetPropertyChangedSignal(property), function()
            if overlay.Parent then overlay[property] = button[property] end
        end)
    end
    if not plain then
        local fill = new("Frame", { Name = "GlassFill", Size = UDim2.fromScale(1, 1),
            BorderSizePixel = 0, BackgroundTransparency = .06, Active = false, Interactable = false,
            ZIndex = button.ZIndex - 1 }, button)
        radius(fill, 20)
        self:_Bind(fill, "BackgroundColor3", "Input")
        local fillGradient = new("UIGradient", { Rotation = 90 }, fill)
        self:_Bind(fillGradient, "Color", function(p)
            local deep = p.Surface:Lerp(Color3.fromRGB(3, 15, 31), .32)
            local glowColor = p.Accent:Lerp(Color3.fromRGB(0, 56, 126), .38)
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(174, 211, 243)),
                ColorSequenceKeypoint.new(.08, p.Surface:Lerp(p.Accent, .58)),
                ColorSequenceKeypoint.new(.26, deep),
                ColorSequenceKeypoint.new(.72, deep:Lerp(glowColor, .2)),
                ColorSequenceKeypoint.new(.94, glowColor),
                ColorSequenceKeypoint.new(1, p.Accent:Lerp(Color3.fromRGB(191, 234, 255), .42)),
            })
        end)
        local glow = new("UIStroke", { Thickness = 2.4, Transparency = .78, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, fill)
        self:_Bind(glow, "Color", "Accent")
        local glowGradient = new("UIGradient", { Rotation = 90 }, glow)
        self:_Bind(glowGradient, "Color", function(p)
            return ColorSequence.new(Color3.fromRGB(208, 236, 255), p.Accent)
        end)
        local stroke = new("UIStroke", { Thickness = 1.1, Transparency = .36, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, fill)
        self:_Bind(stroke, "Color", "Border")
        local strokeGradient = new("UIGradient", { Rotation = 90 }, stroke)
        self:_Bind(strokeGradient, "Color", function(p)
            return ColorSequence.new(Color3.fromRGB(238, 248, 255), p.Accent:Lerp(Color3.fromRGB(3, 99, 210), .3))
        end)
        connect(owner, button.MouseEnter, function()
            self:_Tween(owner, stroke, { Transparency = .14 })
            self:_Tween(owner, glow, { Transparency = .5 })
        end)
        connect(owner, button.MouseLeave, function()
            self:_Tween(owner, stroke, { Transparency = .36 })
            self:_Tween(owner, glow, { Transparency = .78 })
        end)
        connect(owner, button.SelectionGained, function() stroke.Transparency = .08; glow.Transparency = .42 end)
        connect(owner, button.SelectionLost, function() stroke.Transparency = .36; glow.Transparency = .78 end)
        connect(owner, button.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                self:_Tween(owner, fill, { BackgroundTransparency = 0 }, .08)
            end
        end)
        connect(owner, button.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                self:_Tween(owner, fill, { BackgroundTransparency = .06 })
            end
        end)
    end
    connect(owner, button.MouseEnter, function()
        self._hoveredButton = button
    end)
    connect(owner, button.MouseLeave, function()
        if self._hoveredButton == button then self._hoveredButton = nil end
    end)
    connect(owner, button.SelectionGained, function()
        self._selectedButton = button
    end)
    connect(owner, button.SelectionLost, function()
        if self._selectedButton == button then self._selectedButton = nil end
    end)
    connect(owner, button.InputBegan, function(input)
        if self.Config.RightClickButtons ~= false and input.UserInputType == Enum.UserInputType.MouseButton2 then
            self:ActivateButton(button)
        end
    end)
    return button
end

function Window:_Icon(parent, kind)
    local frame = new("Frame", { Name = "Icon", BackgroundTransparency = 1, Size = UDim2.fromOffset(20, 20) }, parent)
    local function line(x1, y1, x2, y2)
        local difference = Vector2.new(x2 - x1, y2 - y1)
        local segment = new("Frame", { AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromOffset((x1+x2)/2, (y1+y2)/2),
            Size = UDim2.fromOffset(difference.Magnitude, 1.3), Rotation = math.deg(math.atan2(difference.Y, difference.X)), BorderSizePixel = 0 }, frame)
        self:_Bind(segment, "BackgroundColor3", "Muted")
    end
    local function circle(x, y, diameter)
        local shape = new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(diameter, diameter), BackgroundTransparency = 1 }, frame)
        radius(shape, diameter)
        local stroke = new("UIStroke", { Thickness = 1.3 }, shape)
        self:_Bind(stroke, "Color", "Muted")
    end
    if kind == "players" then
        circle(3, 2, 6); circle(12, 3, 5)
        line(1, 17, 1, 13); line(1, 13, 5, 10); line(5, 10, 9, 10); line(9, 10, 13, 13); line(13, 13, 13, 17)
        line(15, 10, 18, 13); line(18, 13, 18, 17)
    elseif kind == "world" then
        circle(2, 2, 16); line(2, 10, 18, 10); line(10, 2, 10, 18)
        line(7, 3, 5, 10); line(5, 10, 7, 17); line(13, 3, 15, 10); line(15, 10, 13, 17)
    elseif kind == "settings" then
        circle(4, 4, 12); circle(8, 8, 4)
        for index = 0, 7 do
            local angle = index * math.pi / 4
            line(10+math.cos(angle)*7, 10+math.sin(angle)*7, 10+math.cos(angle)*9, 10+math.sin(angle)*9)
        end
    else
        circle(4, 4, 12); line(10, 1, 10, 6); line(10, 14, 10, 19); line(1, 10, 6, 10); line(14, 10, 19, 10)
    end
    return frame
end

function Control:GetValue()
    return self.Value
end

function Control:SetValueRGB(color, silent)
    return self:SetValue(color, silent)
end

function Control:SetValue(value, silent)
    assert(not self.Destroyed, "Control has been destroyed")
    local valid, normalized = self:_Validate(value)
    if not valid then return false, normalized end
    if self.Value == normalized then return true end
    self.Value = normalized
    self.Window.Values[self.Id] = normalized
    self:_Render()
    if self.Kind == "key" then self.Window:_RenderKeybinds() end
    if not silent then
        self.Window:_Call(self.Callback, normalized)
        for _, callback in ipairs(self._changed) do self.Window:_Call(callback, normalized) end
    end
    return true
end

function Control:OnChanged(callback)
    assert(type(callback) == "function", "OnChanged expects a function")
    table.insert(self._changed, callback)
    return self
end

function Control:SetDependencies(requirements)
    assert(requirements == nil or type(requirements) == "table", "Dependencies must be a table")
    self.Dependencies = requirements
    self.Window:UpdateDependencyBoxes()
    return self
end

function Control:SetSearchValues(values)
    assert(type(values) == "table", "SearchValues must be a table")
    self.SearchValues = table.clone(values)
    self.Window:UpdateSearch()
    return self
end

function Control:SetDisabled(disabled)
    self.Disabled = disabled == true
    if self._Drag then self._Drag = nil end
    for _, object in ipairs(self.Instance:GetDescendants()) do
        if object:IsA("GuiButton") then object.Interactable = not self.Disabled end
    end
    if self.Instance:IsA("GuiButton") then self.Instance.Interactable = not self.Disabled end
    if self.Label then self.Label.TextTransparency = self.Disabled and .4 or 0 end
    return self
end

function Control:SetVisible(visible)
    self.Instance.Visible = visible == true
    return self
end

function Control:SetText(text)
    self.Label.Text = tostring(text)
    return self
end

function Control:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    if self.Window._capturingKey == self then self.Window._capturingKey = nil end
    Library.KeybindToggles[self.Id] = nil
    for _, tooltip in ipairs(self._tooltips or {}) do tooltip:Destroy() end
    for _, connection in ipairs(self._optionConnections or {}) do connection:Disconnect() end
    disconnect(self)
    self.Window:_Forget(self.Instance)
    self.Instance:Destroy()
    self.Window.Controls[self.Id] = nil
    self.Window.Values[self.Id] = nil
    Library.Options[self.Id] = nil
    Library.Toggles[self.Id] = nil
    Library.Buttons[self.Id] = nil
    Library.Labels[self.Id] = nil
    if self.Section and self.Section.Controls then
        local index = table.find(self.Section.Controls, self)
        if index then table.remove(self.Section.Controls, index) end
    end
    table.clear(self._changed)
    if self.Kind == "key" and not self.Window.Destroyed then self.Window:_RenderKeybinds() end
end

function Section:_Control(id, config, kind)
    assert(type(id) == "string" and id ~= "", "Control needs a nonempty id")
    assert(not self.Window.Controls[id], "Duplicate control id: " .. id)
    config = config or {}
    assert(config.Callback == nil or type(config.Callback) == "function", "Callback must be a function")
    self.Count += 1
    local control = setmetatable({
        Id = id, Kind = kind, Window = self.Window, Tab = self.Tab, Config = config,
        Section = self, Callback = config.Callback, Disabled = false, _connections = {}, _tweens = {}, _changed = {},
        SearchValues = config.Options or config.Values or {}, Dependencies = config.Dependencies, _SearchVisible = true,
        Prefix = config.Prefix or "", Suffix = config.Suffix or "",
    }, Control)
    self.Window.Controls[id] = control
    table.insert(self.Controls, control)
    if type(config.Changed) == "function" then table.insert(control._changed, config.Changed) end
    if type(config.OnChanged) == "function" then table.insert(control._changed, config.OnChanged) end
    if kind == "boolean" then Library.Toggles[id] = control else Library.Options[id] = control end
    if kind == "action" then Library.Buttons[id] = control end
    if type(config.Tooltip) == "string" and config.Tooltip ~= "" then
        task.defer(function()
            if not control.Destroyed and not self.Window.Destroyed then
                control:AddTooltip(config.Tooltip)
            end
        end)
    end
    return control
end

function Section:_Row(control, height)
    local row = new("Frame", { Name = control.Id, Size = UDim2.new(1, 0, 0, height),
        LayoutOrder = self.Count, BackgroundTransparency = 1 }, self.Content)
    control.Instance = row
    return row
end

function Section:AddToggle(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Toggle" .. tostring(self.Count + 1)) end
    config = config or {}
    local control = self:_Control(id, config, "boolean")
    local checkbox = config.Style == "Checkbox"
    local row = self.Window:_Button(control, self.Content, id, "")
    row.LayoutOrder = self.Count
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    control.Instance = row
    control.Label = self.Window:_Text(row, config.Text or id, 13)
    control.Label.Position = UDim2.fromOffset(checkbox and 34 or 0, 0)
    control.Label.Size = UDim2.new(1, checkbox and -34 or -55, 1, 0)
    local track = new("Frame", {
        Name = "Indicator", AnchorPoint = Vector2.new(checkbox and 0 or 1, .5),
        Position = UDim2.new(checkbox and 0 or 1, 0, .5, 0),
        Size = UDim2.fromOffset(checkbox and 20 or 40, checkbox and 20 or 23), BorderSizePixel = 0,
    }, row)
    radius(track, checkbox and 5 or 12)
    self.Window:_Bind(track, "BackgroundColor3", function(p) return control.Value and p.Accent or p.Input end)
    local outline = new("UIStroke", { Thickness = 1, Transparency = .65 }, track)
    self.Window:_Bind(outline, "Color", "Border")
    local mark
    if checkbox then
        mark = self.Window:_Text(track, "✓", 15)
        mark.Size = UDim2.fromScale(1, 1)
        mark.TextXAlignment = Enum.TextXAlignment.Center
        self.Window:_Bind(mark, "TextColor3", "OnAccent")
    else
        mark = new("Frame", { Name = "Thumb", Size = UDim2.fromOffset(17, 17), BorderSizePixel = 0 }, track)
        radius(mark, 9)
        self.Window:_Bind(mark, "BackgroundColor3", "Accent")
    end
    function control:_Validate(value)
        if type(value) ~= "boolean" then return false, "Expected boolean" end
        return true, value
    end
    function control:_Render()
        row:SetAttribute("Value", self.Value)
        track.BackgroundColor3 = self.Value and self.Window.Palette.Accent or self.Window.Palette.Input
        if checkbox then mark.Visible = self.Value
        else
            self.Window:_Tween(self, mark, { Position = UDim2.fromOffset(self.Value and 20 or 3, 3) })
            mark.BackgroundColor3 = self.Value and self.Window.Palette.OnAccent or self.Window.Palette.Accent
        end
    end
    control.Value = config.Default == true
    self.Window.Values[id] = control.Value
    control:_Render()
    control:SetDisabled(config.Disabled)
    connect(control, row.Activated, function() if not control.Disabled then control:SetValue(not control.Value) end end)
    return control
end

function Section:AddCheckbox(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Checkbox" .. tostring(self.Count + 1)) end
    config = table.clone(config or {})
    config.Style = "Checkbox"
    return self:AddToggle(id, config)
end

function Section:AddColorPicker(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("ColorPicker" .. tostring(self.Count + 1)) end
    config = config or {}
    local control = self:_Control(id, config, "color")
    local row = self:_Row(control, 46)
    control.Label = self.Window:_Text(row, config.Text or config.Title or id, 13)
    control.Label.Size = UDim2.new(1, -110, 1, 0)
    local swatch = self.Window:_Button(control, row, "Swatch", "", true)
    swatch.AnchorPoint = Vector2.new(1, .5)
    swatch.Position = UDim2.new(1, 0, .5, 0)
    swatch.Size = UDim2.fromOffset(96, 32)
    swatch.Text = ""
    swatch.BackgroundTransparency = .08
    radius(swatch, 16)
    local popup = new("Frame", {Name="Picker", Position=UDim2.fromOffset(0,50), Size=UDim2.new(1,0,0,132),
        BorderSizePixel=0, Visible=false, BackgroundTransparency=.08, ZIndex=row.ZIndex+2}, row)
    radius(popup, 12)
    self.Window:_Bind(popup, "BackgroundColor3", "Surface")
    local outline = new("UIStroke", {Thickness=1, Transparency=.4}, popup)
    self.Window:_Bind(outline, "Color", "Border")
    local sv = new("Frame", {Position=UDim2.fromOffset(8,8), Size=UDim2.new(1,-38,1,-16),
        BorderSizePixel=0, Active=true, ZIndex=popup.ZIndex+1}, popup)
    radius(sv, 8)
    local white = new("Frame", {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(1,1,1),
        BorderSizePixel=0, ZIndex=sv.ZIndex+1}, sv)
    radius(white, 8)
    new("UIGradient", {Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)})}, white)
    local black = new("Frame", {Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0),
        BorderSizePixel=0, ZIndex=sv.ZIndex+2}, sv)
    radius(black, 8)
    new("UIGradient", {Rotation=90, Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})}, black)
    local cursor = new("Frame", {AnchorPoint=Vector2.new(.5,.5), Size=UDim2.fromOffset(12,12),
        BackgroundTransparency=1, ZIndex=sv.ZIndex+3}, sv)
    radius(cursor, 8)
    new("UIStroke", {Color=Color3.new(1,1,1), Thickness=2}, cursor)
    local hueBar = new("Frame", {AnchorPoint=Vector2.new(1,0), Position=UDim2.new(1,-8,0,8),
        Size=UDim2.new(0,16,1,-16), BorderSizePixel=0, Active=true, ZIndex=popup.ZIndex+1}, popup)
    radius(hueBar, 8)
    new("UIGradient", {Rotation=90, Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)), ColorSequenceKeypoint.new(.17,Color3.fromRGB(255,0,255)),
        ColorSequenceKeypoint.new(.33,Color3.fromRGB(0,0,255)), ColorSequenceKeypoint.new(.5,Color3.fromRGB(0,255,255)),
        ColorSequenceKeypoint.new(.67,Color3.fromRGB(0,255,0)), ColorSequenceKeypoint.new(.83,Color3.fromRGB(255,255,0)),
        ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0)),
    })}, hueBar)
    local h,s,v = 0,1,1
    function control:_Validate(color)
        if typeof(color) ~= "Color3" then return false, "Expected Color3" end
        return true,color
    end
    function control:_Render()
        h,s,v = Color3.toHSV(self.Value)
        sv.BackgroundColor3 = Color3.fromHSV(h,1,1)
        cursor.Position = UDim2.fromScale(s,1-v)
        swatch.BackgroundColor3 = self.Value
        row:SetAttribute("Value", self.Value:ToHex())
    end
    function control:SetOpen(open)
        self.Open = open == true and not self.Disabled
        popup.Visible = self.Open
        row.Size = UDim2.new(1,0,0,self.Open and 190 or 46)
        return self
    end
    local function canvas(input)
        return self.Window:_CanvasPoint(Vector2.new(input.Position.X,input.Position.Y))
    end
    local function updateSV(input)
        local point = canvas(input); if not point then return end
        s = math.clamp((point.X-sv.AbsolutePosition.X)/math.max(sv.AbsoluteSize.X,1),0,1)
        v = 1-math.clamp((point.Y-sv.AbsolutePosition.Y)/math.max(sv.AbsoluteSize.Y,1),0,1)
        control:SetValue(Color3.fromHSV(h,s,v))
    end
    local function updateHue(input)
        local point = canvas(input); if not point then return end
        h = 1-math.clamp((point.Y-hueBar.AbsolutePosition.Y)/math.max(hueBar.AbsoluteSize.Y,1),0,1)
        control:SetValue(Color3.fromHSV(h,s,v))
    end
    connect(control, swatch.Activated, function() control:SetOpen(not control.Open) end)
    connect(control, sv.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then control._ColorDrag="SV"; updateSV(input) end
    end)
    connect(control, hueBar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then control._ColorDrag="Hue"; updateHue(input) end
    end)
    connect(control, UserInputService.InputChanged, function(input)
        if not control._ColorDrag then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if control._ColorDrag == "SV" then updateSV(input) else updateHue(input) end
        end
    end)
    connect(control, UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then control._ColorDrag=nil end
    end)
    control.Value = config.Default or Color3.new(1,1,1)
    self.Window.Values[id] = control.Value
    control:_Render(); control:SetDisabled(config.Disabled)
    return control
end

function Window:_CanvasPoint(point)
    if not self.Pinned then return point end
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local ray = camera:ScreenPointToRay(point.X, point.Y)
    local normal = self.Panel.CFrame.LookVector
    local denominator = ray.Direction:Dot(normal)
    if math.abs(denominator) < .00001 then return nil end
    local facePosition = self.Panel.Position + normal * (self.Panel.Size.Z / 2)
    local distance = (facePosition - ray.Origin):Dot(normal) / denominator
    if distance < 0 then return nil end
    local localPoint = self.Panel.CFrame:PointToObjectSpace(ray.Origin + ray.Direction * distance)
    return Vector2.new((.5-localPoint.X/self.Panel.Size.X)*self.Surface.CanvasSize.X,
        (.5-localPoint.Y/self.Panel.Size.Y)*self.Surface.CanvasSize.Y)
end

function Section:AddInput(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Input" .. tostring(self.Count + 1)) end
    config = config or {}
    local control = self:_Control(id, config, "string")
    local row = self:_Row(control, 54)
    control.Label = self.Window:_Text(row, config.Text or id, 13)
    control.Label.Size = UDim2.new(1, 0, 0, 20)
    local box = new("TextBox", { Name = "Input", Position = UDim2.fromOffset(0, 22),
        Size = UDim2.new(1, 0, 0, 32), ClearTextOnFocus = config.ClearTextOnFocus == true,
        PlaceholderText = config.Placeholder or "", Text = "", TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 12, BackgroundTransparency = .08, BorderSizePixel = 0 }, row)
    radius(box, 10)
    pad(box, 9)
    self.Window:_Bind(box, "BackgroundColor3", "Input")
    self.Window:_Bind(box, "TextColor3", "Text")
    self.Window:_Bind(box, "PlaceholderColor3", "Muted")
    local stroke = new("UIStroke", { Thickness = 1, Transparency = .55 }, box)
    self.Window:_Bind(stroke, "Color", "Border")
    control.Input = box
    function control:_Validate(value)
        if type(value) ~= "string" then return false, "Expected text" end
        if config.Numeric and value ~= "" and not tonumber(value) then return false, "Expected a number" end
        if config.AllowEmpty == false and value == "" then return false, "Input cannot be empty" end
        return true, value
    end
    function control:_Render()
        if box.Text ~= self.Value then box.Text = self.Value end
        row:SetAttribute("Value", self.Value)
    end
    control.Value = tostring(config.Default or "")
    self.Window.Values[id] = control.Value
    control:_Render()
    control:SetDisabled(config.Disabled)
    connect(control, box.FocusLost, function(enterPressed)
        if control.Disabled then return end
        local valid, normalized = control:_Validate(box.Text)
        if not valid then
            box.Text = control.Value
            self.Window:Notify(normalized, "Warning")
            return
        end
        control:SetValue(normalized)
        if type(config.Finished) == "function" then self.Window:_Call(config.Finished, normalized, enterPressed) end
    end)
    if config.Finished ~= true and type(config.Finished) ~= "function" then
        connect(control, box:GetPropertyChangedSignal("Text"), function()
            if control.Disabled then return end
            local valid, normalized = control:_Validate(box.Text)
            if valid then control:SetValue(normalized) end
        end)
    end
    return control
end

function Section:AddSlider(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Slider" .. tostring(self.Count + 1)) end
    config = config or {}
    local minimum, maximum, step = config.Min or 0, config.Max or 100, config.Step or (10 ^ -(config.Rounding or 0))
    assert(finite(minimum) and finite(maximum) and maximum > minimum and finite(step) and step > 0, "Invalid slider range")
    local control = self:_Control(id, config, "number")
    local row = self:_Row(control, 68)
    control.Label = self.Window:_Text(row, config.Text or id, 13)
    control.Label.Size = UDim2.new(1, -88, 0, 24)
    local value = self.Window:_Text(row, "", 12, true)
    value.Position = UDim2.new(1, -84, 0, 0)
    value.Size = UDim2.fromOffset(84, 24)
    value.TextXAlignment = Enum.TextXAlignment.Right
    local hit = self.Window:_Button(control, row, "Track", "", true)
    hit.Position = UDim2.fromOffset(0, 29)
    hit.Size = UDim2.new(1, 0, 0, 34)
    hit.BackgroundTransparency = 1
    local bar = new("Frame", { Position = UDim2.fromOffset(0, 15), Size = UDim2.new(1, 0, 0, 4), BorderSizePixel = 0 }, hit)
    radius(bar, 3)
    self.Window:_Bind(bar, "BackgroundColor3", "Input")
    local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BorderSizePixel = 0 }, bar)
    radius(fill, 3)
    self.Window:_Bind(fill, "BackgroundColor3", "Accent")
    local knob = new("Frame", { Name = "Thumb", AnchorPoint = Vector2.new(.5, .5), Size = UDim2.fromOffset(12, 12), BorderSizePixel = 0 }, bar)
    radius(knob, 6)
    self.Window:_Bind(knob, "BackgroundColor3", "Accent")
    function control:_Validate(nextValue)
        if not finite(nextValue) then return false, "Expected a finite number" end
        nextValue = math.clamp(minimum + math.floor((math.clamp(nextValue, minimum, maximum)-minimum)/step+.5)*step, minimum, maximum)
        return true, nextValue
    end
    function control:_Render()
        local alpha = (self.Value - minimum) / (maximum - minimum)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.new(alpha, 0, .5, 0)
        value.Text = (config.Prefix or "") .. string.format("%." .. tostring(math.clamp(config.Rounding or 0, 0, 6)) .. "f", self.Value) .. (config.Suffix or "")
        row:SetAttribute("Value", self.Value)
    end
    local function update(position)
        local point = self.Window:_CanvasPoint(Vector2.new(position.X, position.Y))
        if not point then return end
        local alpha = math.clamp((point.X-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X, 1), 0, 1)
        control:SetValue(minimum + alpha * (maximum - minimum))
    end
    connect(control, hit.InputBegan, function(input)
        if control.Disabled then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            control._Drag = input
            update(input.Position)
        elseif input.KeyCode == Enum.KeyCode.Left then control:SetValue(control.Value-step)
        elseif input.KeyCode == Enum.KeyCode.Right then control:SetValue(control.Value+step) end
    end)
    connect(control, UserInputService.InputChanged, function(input)
        if not control._Drag or not row.Visible or not self.Window.Visible then return end
        if input == control._Drag or (control._Drag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
            update(input.Position)
        end
    end)
    connect(control, UserInputService.InputEnded, function(input)
        if input == control._Drag or input.UserInputType == Enum.UserInputType.MouseButton1 then control._Drag = nil end
    end)
    local valid, initial = control:_Validate(config.Default == nil and minimum or config.Default)
    assert(valid, initial)
    control.Value = initial
    self.Window.Values[id] = initial
    control:_Render()
    control:SetDisabled(config.Disabled)
    return control
end

function Section:AddDropdown(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Dropdown" .. tostring(self.Count + 1)) end
    config = config or {}
    config.Options = config.Options or config.Values or {}
    local multi = config.Multi == true
    local control = self:_Control(id, config, multi and "multi" or "string")
    local options = table.clone(config.Options)
    for _, option in ipairs(options) do assert(type(option) == "string", "Dropdown options must be strings") end
    local row = self:_Row(control, 70)
    control.Label = self.Window:_Text(row, config.Text or id, 13)
    control.Label.Size = UDim2.new(1, 0, 0, 22)
    local field = self.Window:_Button(control, row, "Value", "")
    field.Position = UDim2.fromOffset(0, 28)
    field.Size = UDim2.new(1, 0, 0, 36)
    field.TextXAlignment = Enum.TextXAlignment.Left
    pad(field, 10)
    local menu = new("ScrollingFrame", {
        Name = "Options", BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 70),
        Size = UDim2.new(1, 0, 0, 0), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
    }, row)
    stack(menu, 4)
    self.Window:_Bind(menu, "ScrollBarImageColor3", "Accent")
    control.Open = false
    local buttons = {}
    function control:_Validate(nextValue)
        if multi then
            if type(nextValue) ~= "table" then return false, "Multi dropdown values must be an array" end
            local normalized, seen = {}, {}
            for _, value in ipairs(nextValue) do
                if not table.find(options, value) then return false, "Value is absent from Options" end
                if not seen[value] then table.insert(normalized, value); seen[value] = true end
            end
            return true, normalized
        end
        if not table.find(options, nextValue) then return false, "Value is absent from Options" end
        return true, nextValue
    end
    function control:_Render()
        local displayValue = multi and table.concat(self.Value or {}, ", ") or (self.Value or "Нет вариантов")
        field.Text = displayValue .. (self.Open and "     −" or "     +")
        row:SetAttribute("Value", displayValue)
        for index, button in ipairs(buttons) do
            local selected = multi and table.find(self.Value or {}, options[index]) or options[index] == self.Value
            button.Text = (selected and "✓  " or "    ") .. options[index]
        end
    end
    function control:SetOpen(open)
        self.Open = open == true and not self.Disabled and #options > 0
        local height = math.min(#options, 5) * 36
        menu.Visible = self.Open
        menu.Size = UDim2.new(1, 0, 0, self.Open and height or 0)
        row.Size = UDim2.new(1, 0, 0, self.Open and 76+height or 70)
        self:_Render()
    end
    control._optionConnections = {}
    local function buildOptions()
    for index, option in ipairs(options) do
        local button = self.Window:_Button(control, menu, "Option" .. index, option)
        button.Size = UDim2.new(1, -5, 0, 32)
        button.LayoutOrder = index
        button.TextXAlignment = Enum.TextXAlignment.Left
        pad(button, 8)
        buttons[index] = button
        table.insert(control._optionConnections, button.Activated:Connect(function()
            if control.Disabled then return end
            if multi then
                local nextValue = table.clone(control.Value or {})
                local index = table.find(nextValue, option)
                if index then table.remove(nextValue, index) else table.insert(nextValue, option) end
                control:SetValue(nextValue)
            else
                control:SetValue(option)
                control:SetOpen(false)
            end
        end))
    end
    end
    buildOptions()
    function control:SetValues(values)
        assert(type(values) == "table", "SetValues expects an array of strings")
        local updated, seen = {}, {}
        for _, value in ipairs(values) do
            assert(type(value) == "string" and not seen[value], "Dropdown values must be unique strings")
            seen[value] = true
            table.insert(updated, value)
        end
        for _, connection in ipairs(self._optionConnections) do connection:Disconnect() end
        table.clear(self._optionConnections)
        for _, button in ipairs(buttons) do self.Window:_Forget(button); button:Destroy() end
        table.clear(buttons)
        options = updated
        self.Config.Options, self.Config.Values, self.SearchValues = table.clone(options), table.clone(options), table.clone(options)
        buildOptions()
        if multi then
            local retained = {}
            for _, value in ipairs(self.Value or {}) do if seen[value] then table.insert(retained, value) end end
            self:SetValue(retained)
        elseif not seen[self.Value] then
            if options[1] then self:SetValue(options[1])
            else self.Value = nil; self.Window.Values[self.Id] = nil end
        end
        self:SetDisabled(self.Config.Disabled or #options == 0)
        self:SetOpen(false)
        self:_Render()
        return self
    end
    if multi then
        local valid, normalized = control:_Validate(config.Default or {})
        control.Value = valid and normalized or {}
    else
        local default = type(config.Default) == "number" and options[config.Default] or config.Default
        control.Value = table.find(options, default) and default or options[1]
    end
    self.Window.Values[id] = control.Value
    control:_Render()
    control:SetDisabled(config.Disabled or #options == 0)
    connect(control, field.Activated, function() control:SetOpen(not control.Open) end)
    connect(control, field.InputBegan, function(input) if input.KeyCode == Enum.KeyCode.Escape then control:SetOpen(false) end end)
    return control
end

function Section:AddKeybind(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Keybind" .. tostring(self.Count + 1)) end
    config = config or {}
    local control = self:_Control(id, config, "key")
    local row = self:_Row(control, 44)
    control.Label = self.Window:_Text(row, config.Text or id, 13)
    control.Label.Size = UDim2.new(1, -100, 1, 0)
    local field = self.Window:_Button(control, row, "Key", "")
    field.AnchorPoint = Vector2.new(1, .5)
    field.Position = UDim2.fromScale(1, .5)
    field.Size = UDim2.fromOffset(90, 32)
    control.Value = keyCode(config.Default) or Enum.KeyCode.Unknown
    control.State = false
    control.Mode = config.Mode or "Press"
    assert(control.Mode == "Press" or control.Mode == "Toggle" or control.Mode == "Hold", "Invalid keybind mode")
    control.Callback = config.ChangedCallback
    function control:_Validate(value)
        local resolved = keyCode(value)
        if not resolved then return false, "Unknown KeyCode" end
        return true, resolved
    end
    function control:_Render()
        field.Text = self.Window._capturingKey == self and "Клавиша…" or (self.Value == Enum.KeyCode.Unknown and "Не задана" or self.Value.Name)
        row:SetAttribute("Value", self.Value.Name)
    end
    connect(control, field.Activated, function()
        if control.Disabled then return end
        local old = self.Window._capturingKey
        self.Window._capturingKey = control
        if old then old:_Render() end
        control:_Render()
    end)
    connect(control, UserInputService.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if self.Window._capturingKey == control then
            self.Window._capturedInput = input
            task.defer(function()
                if self.Window._capturedInput == input then self.Window._capturedInput = nil end
            end)
            self.Window._capturingKey = nil
            if input.KeyCode ~= Enum.KeyCode.Escape then control:SetValue(input.KeyCode) end
            control:_Render()
            return
        end
        if control.Disabled or processed or self.Window._capturingKey or self.Window._capturedInput == input or UserInputService:GetFocusedTextBox() then return end
        if control.Value == Enum.KeyCode.Unknown or input.KeyCode ~= control.Value then return end
        if control.Mode == "Press" then self.Window:_Call(config.Callback, control.Value)
        else
            control.State = control.Mode == "Hold" or not control.State
            Library.KeybindToggles[control.Id] = control.State and control or nil
            self.Window:_RenderKeybinds()
            self.Window:_Call(config.Callback, control.State)
        end
    end)
    connect(control, UserInputService.InputEnded, function(input)
        if control.Mode == "Hold" and input.KeyCode == control.Value and control.State then
            control.State = false
            Library.KeybindToggles[control.Id] = nil
            self.Window:_RenderKeybinds()
            self.Window:_Call(config.Callback, false)
        end
    end)
    self.Window.Values[id] = control.Value
    control:_Render()
    control:SetDisabled(config.Disabled)
    self.Window:_RenderKeybinds()
    return control
end

function Section:AddButton(id, config)
    if type(id) == "table" then config = id; id = config.Id or config.Text or ("Button" .. tostring(self.Count + 1)) end
    config = config or {}
    local control = self:_Control(id, config, "action")
    local button = self.Window:_Button(control, self.Content, id, config.Text or id)
    button.LayoutOrder = self.Count
    control.Instance, control.Label = button, button
    control:SetDisabled(config.Disabled)
    connect(control, button.Activated, function() if not control.Disabled then self.Window:_Call(config.Callback) end end)
    return control
end

function Section:AddLabel(text)
    local config = type(text) == "table" and text or { Text = text }
    self.Count += 1
    local label = self.Window:_Text(self.Content, config.Text or config.Title or "", 12, true)
    label.Size = UDim2.new(1, 0, 0, 0)
    label.AutomaticSize = Enum.AutomaticSize.Y
    label.LayoutOrder = self.Count
    label.Name = config.Id or ("Label" .. tostring(self.Count))
    Library.Labels[label.Name] = label
    return label
end

function Section:AddParagraph(title, body)
    self.Count += 1
    local frame = new("Frame", { Name = tostring(title or "Paragraph"), Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = self.Count }, self.Content)
    stack(frame, 4)
    if title and title ~= "" then
        local heading = self.Window:_Text(frame, title, 13)
        heading.Font = Enum.Font.GothamMedium
        heading.Size = UDim2.new(1, 0, 0, 20)
    end
    local content = self.Window:_Text(frame, body or "", 12, true)
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.TextYAlignment = Enum.TextYAlignment.Top
    return frame
end

function Section:AddDivider()
    self.Count += 1
    local divider = new("Frame", { Name = "Divider", Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0, LayoutOrder = self.Count }, self.Content)
    self.Window:_Bind(divider, "BackgroundColor3", "Border")
    return divider
end

function Tab:AddSection(title, side)
    if type(title) == "table" then side = title.Side or side; title = title.Name or title.Title end
    assert(not self.Destroyed and not self.Window.Destroyed, "Tab has been destroyed")
    local column = side == "right" and 2 or side == "left" and 1 or (#self.Sections % 2)+1
    local frame = self.Window:_Glass(self.Columns[column], "Section" .. (#self.Sections+1), UDim2.new(1, 0, 0, 0), .24)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.LayoutOrder = #self.Sections+1
    local content = new("Frame", { Name = "Content", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1 }, frame)
    pad(content, 16)
    stack(content, 10)
    if title and title ~= "" then
        local heading = self.Window:_Text(content, title, 13)
        heading.Name = "Heading"
        heading.Font = Enum.Font.GothamMedium
        heading.Size = UDim2.new(1, 0, 0, 24)
    end
    local section = setmetatable({ Window = self.Window, Tab = self, Title = title or "", Instance = frame, Content = content, Count = 0, Controls = {} }, Section)
    table.insert(self.Sections, section)
    return section
end

function Tab:_DefaultSection()
    if not self.DefaultSection then self.DefaultSection = self:AddSection("", "left") end
    return self.DefaultSection
end

for _, method in ipairs({ "AddSlider", "AddToggle", "AddCheckbox", "AddDropdown", "AddKeybind", "AddInput", "AddButton", "AddColorPicker", "AddLabel", "AddParagraph", "AddDivider" }) do
    Tab[method] = function(self, ...) return Section[method](self:_DefaultSection(), ...) end
end

function Window:_Page(id)
    local page = new("ScrollingFrame", { Name = "Page_" .. id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, Visible = false, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3 }, self.Pages)
    self:_Bind(page, "ScrollBarImageColor3", "Accent")
    local content = new("Frame", { Name = "Columns", BackgroundTransparency = 1, Size = UDim2.new(1, -12, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y }, page)
    local layout = new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16),
        SortOrder = Enum.SortOrder.LayoutOrder }, content)
    local columns = {}
    for index = 1, 2 do
        columns[index] = new("Frame", { Name = "Column" .. index, BackgroundTransparency = 1,
            Size = UDim2.new(.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = index }, content)
        stack(columns[index], 16)
    end
    return page, columns, layout
end

function Tab:AddView(id, name)
    assert(not self.ParentTab, "Add views to a main tab")
    assert(type(id) == "string" and id ~= "", "View needs an id")
    for _, existing in ipairs(self.Views) do assert(existing.Id ~= id, "Duplicate view id") end
    local view = setmetatable({ Id = id, Name = name or id, Window = self.Window, Sections = {}, ParentTab = self,
        _connections = {}, _tweens = {} }, Tab)
    view.Page, view.Columns, view.ColumnLayout = self.Window:_Page(self.Id .. "_" .. id)
    table.insert(self.Views, view)
    self:_ViewButton(view)
    self.Window:_Layout()
    return view
end

function Tab:_ViewButton(view)
    local button = self.Window:_Button(self, self.ViewBar, "View_" .. view.Id, view == self and self.ViewName or view.Name)
    view.ViewButton = button
    self.Window:_Bind(button, "BackgroundColor3", function(p) return self.ActiveView == view and p.Input or p.Background end)
    self.Window:_Bind(button, "TextColor3", function(p) return self.ActiveView == view and p.Text or p.Muted end)
    local marker = new("Frame", { Name = "Selected", AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -8),
        Size = UDim2.fromOffset(22, 3), BorderSizePixel = 0 }, button)
    radius(marker, 2)
    self.Window:_Bind(marker, "BackgroundColor3", "Accent")
    view.Marker = marker
    for index, item in ipairs(self.Views) do
        item.ViewButton.Position = UDim2.new((index-1)/#self.Views, 5, 0, 0)
        item.ViewButton.Size = UDim2.new(1/#self.Views, -10, 1, 0)
        item.Marker.Visible = item == self.ActiveView
    end
    connect(self, button.Activated, function() self:SelectView(view.Id) end)
end

function Tab:SelectView(id)
    local target
    for _, view in ipairs(self.Views) do if view.Id == id then target = view end end
    assert(target, "Unknown view: " .. tostring(id))
    local previous = self.ActiveView
    self.ActiveView = target
    for _, view in ipairs(self.Views) do
        view.Page.Visible = self.Window.SelectedTab == self and view == target
        view.Marker.Visible = view == target
    end
    self.Window:_ApplyTheme()
    if self.Window.SelectedTab == self and previous ~= target then
        self.Window:_TransitionPage(target.Page, 1)
    end
    return target
end

function Window:AddTab(config)
    if type(config) == "string" then config = { Name = config } end
    config = config or {}
    local id = config.Id or config.Name or "Tab" .. (#self.Tabs+1)
    assert(type(id) == "string" and not self.TabById[id], "Tab ids must be unique strings")
    local tab = setmetatable({ Id = id, Name = config.Name or id, Window = self, Sections = {},
        ViewName = config.ViewName or "Overview", _connections = {}, _tweens = {} }, Tab)
    tab.Page, tab.Columns, tab.ColumnLayout = self:_Page(id)
    tab.Views, tab.ActiveView = { tab }, tab
    tab.ViewBar = new("Frame", { Name = "Views_" .. id, BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5, 0),
        Position = UDim2.fromScale(.5, 0), Size = UDim2.new(0, 270, 1, 0), Visible = false }, self.ViewHost)
    tab:_ViewButton(tab)
    tab.Button = self:_Button(tab, self.Navigation, "Tab_" .. id, "")
    tab.Button.Size = UDim2.new(1, 0, 0, 76)
    tab.Button.LayoutOrder = #self.Tabs+1
    self:_Bind(tab.Button, "BackgroundColor3", function(p) return self.SelectedTab == tab and p.Input or p.Background end)
    local icon = self:_Icon(tab.Button, config.Icon or "overview")
    icon.AnchorPoint = Vector2.new(.5, 0)
    icon.Position = UDim2.new(.5, 0, 0, 13)
    local label = self:_Text(tab.Button, tab.Name, 10, true)
    label.Position = UDim2.fromOffset(2, 42)
    label.Size = UDim2.new(1, -4, 0, 21)
    label.TextXAlignment = Enum.TextXAlignment.Center
    self:_Bind(label, "TextColor3", function(p) return self.SelectedTab == tab and p.Text or p.Muted end)
    tab.NavMarker = new("Frame", { AnchorPoint = Vector2.new(.5, 1), Position = UDim2.new(.5, 0, 1, -5),
        Size = UDim2.fromOffset(22, 3), BorderSizePixel = 0, Visible = false }, tab.Button)
    radius(tab.NavMarker, 2)
    self:_Bind(tab.NavMarker, "BackgroundColor3", "Accent")
    self.TabById[id] = tab
    table.insert(self.Tabs, tab)
    Library.Tabs[self.Id] = self.Tabs
    if Library.TabButtons[self.Id] then Library.TabButtons[self.Id][id] = tab.Button end
    connect(tab, tab.Button.Activated, function() self:SelectTab(id) end)
    if not self.SelectedTab then self:SelectTab(id) end
    self:_Layout()
    return tab
end

function Window:SelectTab(id)
    local selected = type(id) == "table" and id or self.TabById[id]
    assert(selected and selected.Window == self, "Unknown tab")
    local previous = self.SelectedTab
    self.SelectedTab = selected
    Library.ActiveTab = selected
    for _, tab in ipairs(self.Tabs) do
        tab.ViewBar.Visible = tab == selected
        tab.NavMarker.Visible = tab == selected
        for _, view in ipairs(tab.Views) do view.Page.Visible = tab == selected and view == tab.ActiveView end
    end
    self.Root:SetAttribute("SelectedTab", selected.Id)
    self:_ApplyTheme()
    self:UpdateSearch(Library.SearchText)
    if previous and previous ~= selected then
        local direction = (table.find(self.Tabs, selected) or 1) >= (table.find(self.Tabs, previous) or 1) and 1 or -1
        self:_TransitionPage(selected.ActiveView.Page, direction)
    end
    return selected
end

function Window:_TransitionPage(page, direction)
    -- Cancel every previous page tween; no delayed callbacks can reveal stale tabs.
    for _, child in ipairs(self.Pages:GetChildren()) do
        if child:IsA("GuiObject") then
            Library:StopTween(self, child)
            child.Position = UDim2.new()
        end
    end
    if not self.Animations or self.ReducedMotion or self.Config.Animations == false
        or (type(self.Config.Animations) == "table" and self.Config.Animations.TabTransition == false) then return end
    local duration = tonumber(self.Config.TabTransitionTime) or Library.Templates.Window.TabTransitionTime
    local offset = tonumber(self.Config.TabSwipeOffset) or Library.Templates.Window.TabSwipeOffset
    if not finite(duration) or not finite(offset) then return end
    page.Position = UDim2.fromOffset((direction or 1) * math.clamp(offset, 0, 120), 0)
    self:_Tween(self, page, { Position = UDim2.new() }, math.clamp(duration, 0, .5))
end

function Window:SetReducedMotion(enabled)
    self.ReducedMotion = enabled == true
    if self.ReducedMotion and self.SelectedTab then self:_TransitionPage(self.SelectedTab.ActiveView.Page) end
    return self.ReducedMotion
end

local function controlMatchesSearch(control, query, fuzzy, searchValues)
    local config = control.Config or {}
    local candidates = { control.Id }
    for _, value in ipairs({ config.Text or "", config.Title or "", config.Tooltip or "",
        control.Disabled and config.DisabledTooltip or "" }) do
        if value ~= "" then table.insert(candidates, value) end
    end
    if searchValues and (control.Kind == "string" or control.Kind == "multi") then
        for _, value in ipairs(control.SearchValues or {}) do table.insert(candidates, value) end
        for _, value in ipairs(config.Options or config.Values or {}) do table.insert(candidates, value) end
    end
    return Library.MatchesSearch(query, candidates, fuzzy)
end

function Window:ApplySearchToTab(tab, query)
    query = normalizeSearch(query)
    local fuzzy = self.Config.FuzzySearch ~= false
    local searchValues = self.Config.SearchValues ~= false
    local tabMatches = Library.MatchesSearch(query, { tab.Name, tab.Id }, fuzzy)
    local anyMatch = tabMatches
    for _, view in ipairs(tab.Views or { tab }) do
        local viewMatches = tabMatches or Library.MatchesSearch(query, { view.Name, view.Id, view.ViewName }, fuzzy)
        for _, section in ipairs(view.Sections or {}) do
            local sectionMatches = viewMatches or Library.MatchesSearch(query, { section.Title }, fuzzy)
            local visibleControls = 0
            for _, control in ipairs(section.Controls or {}) do
                local matched = query == "" or sectionMatches or controlMatchesSearch(control, query, fuzzy, searchValues)
                control._SearchVisible = matched
                if control.Dependencies then
                    control.Instance.Visible = matched and self:_DependenciesMatch(control)
                else
                    control.Instance.Visible = matched
                end
                if matched then visibleControls += 1 end
            end
            section.Instance.Visible = (query == "" or sectionMatches or visibleControls > 0 or #section.Controls == 0)
                and (not section._tabbox or section._tabbox.Selected == section)
            if visibleControls > 0 then anyMatch = true end
        end
        view._SearchMatched = viewMatches or anyMatch
    end
    tab._SearchMatched = anyMatch
    return anyMatch
end

function Window:_DependenciesMatch(control)
    for dependencyId, expected in pairs(control.Dependencies or {}) do
        local dependency = self.Controls[dependencyId]
        local actual = dependency and dependency.Value
        if type(expected) == "function" then
            local ok, result = pcall(expected, actual, self.Values)
            if not ok or not result then return false end
        elseif actual ~= expected then
            return false
        end
    end
    return true
end

function Window:UpdateSearch(query)
    query = normalizeSearch(query == nil and Library.SearchText or query)
    Library.SearchText, Library.Searching = query, query ~= ""
    local globalSearch = self.Config.GlobalSearch == true
    Library.GlobalSearch = globalSearch
    Library.FuzzySearch = self.Config.FuzzySearch ~= false
    Library.SearchValues = self.Config.SearchValues ~= false
    local firstMatch
    for _, tab in ipairs(self.Tabs) do
        if query == "" or globalSearch or tab == self.SelectedTab then
            if self:ApplySearchToTab(tab, query) and not firstMatch then firstMatch = tab end
        else
            self:ApplySearchToTab(tab, "")
        end
    end
    if query ~= "" and globalSearch and firstMatch and self.SelectedTab ~= firstMatch then
        self:SelectTab(firstMatch.Id)
    else
        for _, tab in ipairs(self.Tabs) do
            for _, view in ipairs(tab.Views or { tab }) do
                if view.Page then view.Page.Visible = tab == self.SelectedTab and view == tab.ActiveView end
            end
        end
    end
    self.Root:SetAttribute("Searching", query ~= "")
    self.Root:SetAttribute("SearchText", query)
    Library.LastSearchTab = self.SelectedTab and self.SelectedTab.Id or nil
    return firstMatch ~= nil or query == ""
end

function Window:SetSearchText(query)
    if self.SearchBox then self.SearchBox.Text = tostring(query or "") end
    return self:UpdateSearch(query)
end

function Window:SetSearchMode(options)
    options = options or {}
    if options.GlobalSearch ~= nil then self.Config.GlobalSearch = options.GlobalSearch == true end
    if options.FuzzySearch ~= nil then self.Config.FuzzySearch = options.FuzzySearch == true end
    if options.SearchValues ~= nil then self.Config.SearchValues = options.SearchValues == true end
    return self:UpdateSearch()
end

function Window:SetGlobalSearch(enabled)
    self.Config.GlobalSearch = enabled == true
    return self:UpdateSearch()
end
function Window:SetFuzzySearch(enabled)
    self.Config.FuzzySearch = enabled == true
    return self:UpdateSearch()
end
function Window:SetSearchValues(enabled)
    self.Config.SearchValues = enabled == true
    return self:UpdateSearch()
end

function Window:ResetSearch()
    return self:SetSearchText("")
end

function Window:UpdateDependencyBoxes()
    Library:UpdateDependencyBoxes(self)
    for _, control in pairs(self.Controls) do
        if control.Dependencies then
            control.Instance.Visible = control._SearchVisible ~= false and self:_DependenciesMatch(control)
        end
    end
end

function Tab:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    local controls = {}
    for _, control in pairs(self.Window.Controls) do
        if control.Tab == self or control.Tab.ParentTab == self then table.insert(controls, control) end
    end
    for _, control in ipairs(controls) do control:Destroy() end
    local views = self.Views or { self }
    for _, view in ipairs(views) do
        disconnect(view)
        self.Window:_Forget(view.Page)
        view.Page:Destroy()
    end
    if self.ParentTab then
        local parent = self.ParentTab
        self.Window:_Forget(self.ViewButton)
        self.ViewButton:Destroy()
        table.remove(parent.Views, table.find(parent.Views, self))
        if parent.ActiveView == self then parent:SelectView(parent.Id) end
    else
        self.Window:_Forget(self.Button)
        self.Window:_Forget(self.ViewBar)
        self.Button:Destroy()
        self.ViewBar:Destroy()
        self.Window.TabById[self.Id] = nil
        table.remove(self.Window.Tabs, table.find(self.Window.Tabs, self))
        if Library.TabButtons[self.Window.Id] then Library.TabButtons[self.Window.Id][self.Id] = nil end
        if self.Window.SelectedTab == self then
            self.Window.SelectedTab = nil
            if self.Window.Tabs[1] then self.Window:SelectTab(self.Window.Tabs[1].Id) end
        end
    end
end

function Window:_ApplyTheme()
    for object, bindings in pairs(self._bindings) do
        for property, token in pairs(bindings) do
            object[property] = type(token) == "function" and token(self.Palette) or self.Palette[token]
        end
    end
    for _, control in pairs(self.Controls) do if control._Render then control:_Render() end end
    self:UpdateDependencyBoxes()
end

function Window:SetTheme(name)
    assert(THEMES[name], "Theme must be Dark or Light")
    self.Theme = name
    self.Palette = table.clone(THEMES[name])
    Library.Scheme.BackgroundColor = self.Palette.Background
    Library.Scheme.MainColor = self.Palette.Surface
    Library.Scheme.AccentColor = self.Palette.Accent
    Library.Scheme.OutlineColor = self.Palette.Border
    Library.Scheme.FontColor = self.Palette.Text
    self:_ApplyTheme()
    Library:UpdateColorsUsingRegistry()
    return self
end

function Window:SetAccent(color)
    assert(typeof(color) == "Color3", "Accent must be a Color3")
    self.Palette.Accent = color
    Library.Scheme.AccentColor = color
    self:_ApplyTheme()
    Library:UpdateColorsUsingRegistry()
    return self
end

function Window:SetDPIScale(scale)
    assert(finite(scale) and scale > 0, "DPI scale must be positive")
    self.DPIScale = math.clamp(scale, .5, 2)
    if self.RootScale then self.RootScale.Scale = self.DPIScale end
    self:_Layout()
    return self
end

function Window:SetCornerRadius(value)
    assert(finite(value) and value >= 0, "Corner radius must be non-negative")
    self.Config.CornerRadius = math.clamp(value, 0, 32)
    for _, object in ipairs(self.Screen:GetDescendants()) do
        if object:IsA("UICorner") then object.CornerRadius = UDim.new(0, self.Config.CornerRadius) end
    end
    return self
end

function Window:SetMinSize(size)
    assert(typeof(size) == "Vector2" and finite(size.X) and finite(size.Y), "Minimum size must be a finite Vector2")
    Library.MinSize = Vector2.new(math.clamp(size.X, 280, 900), math.clamp(size.Y, 240, 700))
    self.Size = Vector2.new(math.max(self.Size.X, Library.MinSize.X), math.max(self.Size.Y, Library.MinSize.Y))
    return self:SetSize(self.Size)
end

function Window:SetToggleKeybind(value)
    local resolved = keyCode(value)
    assert(resolved, "Toggle keybind must be a valid Enum.KeyCode or key name")
    self.ToggleKeybind = resolved
    self.Config.ToggleKeybind = resolved
    if self.DockOpen and not self.Visible then self.DockOpen.Text = "Открыть VLG · " .. resolved.Name end
    return self
end

function Window:RegisterBackgroundTarget(target, assetId, options)
    return Library:RegisterBackgroundTarget(target, assetId, options)
end
function Window:RefreshBackgroundTargets(target)
    return Library:RefreshBackgroundTargets(target)
end

function Window:SetBackgroundImage(assetId, target)
    target = target or self.Root
    if not assetId or assetId == "" then
        local image = target and target:FindFirstChild("CustomBackground")
        if image then image.Visible = false end
        return self
    end
    local ok, result = pcall(Library.RegisterBackgroundTarget, Library, target, assetId)
    if not ok then return false, tostring(result) end
    return self
end

function Window:SetOpacity(opacity)
    assert(finite(opacity), "Opacity must be a finite number")
    self.Opacity = math.clamp(opacity, .65, 1)
    self.Root.BackgroundTransparency = 1-self.Opacity
    self.Sidebar.BackgroundTransparency = math.min(.35, 1-self.Opacity+.04)
    return self
end

function Window:SetSize(size)
    assert(typeof(size) == "Vector2" and finite(size.X) and finite(size.Y), "Size must be a finite Vector2")
    self.Size = Vector2.new(math.clamp(size.X, Library.MinSize.X, 1400), math.clamp(size.Y, Library.MinSize.Y, 1000))
    self.Surface.CanvasSize = self.Size
    self.Panel.Size = Vector3.new(self.Size.X/85, self.Size.Y/85, .08)
    self:_Layout()
    return self
end

function Window:_Layout()
    if self.Destroyed then return end
    if self.RootScale then self.RootScale.Scale = self.Pinned and 1 or self.DPIScale end
    local available = self.Host.AbsoluteSize
    if available.X < 1 then available = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720) end
    local detached = not self.Pinned and available.X >= 760
    local scale = self.Pinned and 1 or self.DPIScale
    local width = self.Pinned and self.Size.X or math.min(self.Size.X, math.max(280, (available.X-(detached and 120*scale+16 or 20))/scale))
    local height = self.Pinned and self.Size.Y or math.min(self.Size.Y, math.max(260, (available.Y-26)/scale))
    self.Root.Size = UDim2.fromOffset(self.Minimized and self.Config.MinimizedWidth or width, self.Minimized and 56 or height)
    local inset = detached and 22 or 88
    self.Sidebar.Position = UDim2.fromOffset(detached and -106 or 8, 86)
    self.Sidebar.Size = UDim2.fromOffset(detached and 92 or 66, math.min(#self.Tabs*82+16, height-106))
    self.ViewHost.Position = UDim2.fromOffset(inset, 68)
    self.ViewHost.Size = UDim2.new(1, -inset-22, 0, height < 400 and 36 or 58)
    local pageTop = height < 400 and 116 or 150
    self.Pages.Position = UDim2.fromOffset(inset, pageTop)
    self.Pages.Size = UDim2.new(1, -inset-22, 1, -pageTop-20)
    local compact = width-inset < 540
    for _, tab in ipairs(self.Tabs) do
        tab.ViewBar.Size = UDim2.new(0, math.min(270, width-inset-22), 1, 0)
        for _, view in ipairs(tab.Views) do
            view.ColumnLayout.FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
            for _, column in ipairs(view.Columns) do
                column.Size = compact and UDim2.new(1, 0, 0, 0) or UDim2.new(.5, -8, 0, 0)
            end
        end
    end
    self:_ClampPosition()
    if self.SearchBox then
        if width < 600 then
            -- A second row keeps the search field clear of the title and window actions.
            self.SearchBox.Size = UDim2.new(1,-inset-22,0,30)
            self.SearchBox.Position = UDim2.fromOffset(inset,60)
            self.ViewHost.Position = UDim2.fromOffset(inset,102)
            self.ViewHost.Size = UDim2.new(1,-inset-22,0,36)
            self.Pages.Position = UDim2.fromOffset(inset,150)
            self.Pages.Size = UDim2.new(1,-inset-22,1,-170)
        else
            self.SearchBox.Size = UDim2.fromOffset(math.clamp(self.Config.SearchbarSize or 220, 120, math.max(120, width * .35)), 30)
            self.SearchBox.Position = UDim2.new(1, -(self.Config.SearchbarSize or 220) - 156, 0,14)
        end
        self.SearchBox.Visible = not self.Minimized
    end
    if self.SubtitleLabel then self.SubtitleLabel.Visible = width >= 650 end
end

function Window:_ClampPosition()
    if self.Pinned then return end
    local viewport = self.Host.AbsoluteSize
    local half = self.Root.AbsoluteSize/2
    local detached = viewport.X >= 760
    local minX = half.X+(detached and 108*self.DPIScale or 0)+8
    local maxX = math.max(minX, viewport.X-half.X-8)
    local position = self.Root.Position
    local x = math.clamp(position.X.Scale*viewport.X+position.X.Offset, minX, maxX)
    local y = math.clamp(position.Y.Scale*viewport.Y+position.Y.Offset, half.Y+8, math.max(half.Y+8, viewport.Y-half.Y-8))
    local snap = self.Config.Snapping and (self.Config.SnapDistance or 14) or 0
    if snap > 0 then
        if math.abs(x-minX) <= snap then x = minX end
        if math.abs(x-maxX) <= snap then x = maxX end
        local minY, maxY = half.Y + (self.Config.SnapMargin or 12), viewport.Y-half.Y-(self.Config.SnapMargin or 12)
        if math.abs(y-minY) <= snap then y = minY end
        if math.abs(y-maxY) <= snap then y = maxY end
    end
    self.Root.Position = UDim2.fromOffset(x, y)
end

function Window:_WorldTarget()
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local rotation = CFrame.Angles(math.rad(self.Tilt.X), math.rad(self.Tilt.Y), math.rad(self.Tilt.Z))
    if self.PinMode == "Wall" then return self._wallCFrame and self._wallCFrame*rotation end
    if self.PinMode == "Fixed" then return self._fixedCFrame and self._fixedCFrame*rotation end
    if self.PinMode == "Camera" then
        local viewport = camera.ViewportSize
        local tangent = math.tan(math.rad(camera.FieldOfView/2))
        local fit = math.max(self.Panel.Size.Y/(2*tangent*.78), self.Panel.Size.X/(2*tangent*math.max(viewport.X/viewport.Y,.1)*.82))
        return camera:GetRenderCFrame()*CFrame.new(0, 0, -math.max(self.Distance,fit))*CFrame.Angles(0,math.pi,0)*rotation
    end
    if self.PinMode == "FacePlayer" then
        if not self._faceAnchorPosition then
            local viewport = camera.ViewportSize
            local tangent = math.tan(math.rad(camera.FieldOfView/2))
            local fit = math.max(self.Panel.Size.Y/(2*tangent*.78), self.Panel.Size.X/(2*tangent*math.max(viewport.X/viewport.Y,.1)*.82))
            self._faceAnchorPosition = (camera:GetRenderCFrame()*CFrame.new(0,0,-math.max(self.Distance,fit))).Position
        end
        local character = self.Player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local target = root and root.Position or camera.CFrame.Position
        if (target-self._faceAnchorPosition).Magnitude < .1 then return self.Panel.CFrame end
        return CFrame.lookAt(self._faceAnchorPosition,target,Vector3.yAxis)*rotation
    end
    local character = self.Player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local position = root.Position + root.CFrame:VectorToWorldSpace(self.FollowOffset)
    local direction = camera.CFrame.Position-position
    if direction.Magnitude < .1 then return nil end
    return CFrame.lookAt(position, camera.CFrame.Position)*rotation
end

function Window:Pin(config)
    assert(not self.Destroyed, "Window has been destroyed")
    config = config or {}
    assert(type(config) == "table", "Pin expects a configuration table")
    local mode = config.Mode or self.PinMode or "Follow"
    assert(mode == "Follow" or mode == "Camera" or mode == "FacePlayer" or mode == "Fixed" or mode == "Wall", "Invalid pin mode")
    if mode == "Wall" then assert(self._wallCFrame, "AttachToWall must provide a surface first") end
    if mode == "Fixed" then assert(typeof(config.CFrame or self._fixedCFrame) == "CFrame", "Fixed mode needs CFrame") end
    if not self.Pinned then self._screenPosition = self.Root.Position end
    if mode ~= self.PinMode then self._faceAnchorPosition = nil end
    self.PinMode = mode
    if config.Distance then self:SetDistance(config.Distance) end
    if config.Offset then assert(typeof(config.Offset) == "Vector3", "Offset must be Vector3"); self.FollowOffset = config.Offset end
    if config.CFrame then self._fixedCFrame = config.CFrame end
    self.Pinned = true
    self.Panel.Parent = workspace
    self.Root.Parent = self.Surface
    self.Root.Position = UDim2.fromScale(.5, .5)
    self.Surface.Enabled = self.Visible
    self.PinButton.Text = "2D"
    self.Root:SetAttribute("Pinned", true)
    self.Root:SetAttribute("PinMode", mode)
    self:_Layout()
    local target = self:_WorldTarget()
    if target then self.Panel.CFrame = target end
    if not self._following then
        self._following = true
        RunService:BindToRenderStep(self._renderName, Enum.RenderPriority.Camera.Value+1, function()
            if not self.Pinned or not self.Visible or self.Destroyed then return end
            local nextTarget = self:_WorldTarget()
            if nextTarget then self.Panel.CFrame = nextTarget end
        end)
    end
    return self
end

function Window:Unpin()
    if self.Destroyed or not self.Pinned then return self end
    self.Pinned = false
    self._faceAnchorPosition = nil
    if self._following then RunService:UnbindFromRenderStep(self._renderName); self._following = false end
    self.Surface.Enabled = false
    self.Root.Parent = self.Host
    self.Root.Position = self._screenPosition or UDim2.fromScale(.5, .5)
    self.Panel.Parent = nil
    self.PinButton.Text = "3D"
    self.Root:SetAttribute("Pinned", false)
    self:_Layout()
    return self
end

function Window:SetDistance(distance)
    assert(finite(distance), "Distance must be finite")
    self.Distance = math.clamp(distance, 4, 24)
    -- Follow offset keeps its direction while the distance slider changes its radius.
    local horizontal = Vector3.new(self.FollowOffset.X, 0, self.FollowOffset.Z)
    if horizontal.Magnitude > .01 then
        horizontal = horizontal.Unit*self.Distance
        self.FollowOffset = Vector3.new(horizontal.X, self.FollowOffset.Y, horizontal.Z)
    end
    return self
end

function Window:SetPinMode(mode)
    assert(mode == "Follow" or mode == "Camera" or mode == "FacePlayer" or mode == "Fixed", "Use AttachToWall for Wall mode")
    if self.Pinned then return self:Pin({ Mode = mode, CFrame = self.Panel.CFrame }) end
    self.PinMode = mode
    return self
end

function Window:SetClickthroughIdle(enabled)
    self.ClickthroughIdle = enabled == true
    -- Only empty panel space passes input through; buttons remain interactive.
    self.Root.Active = not self.ClickthroughIdle
    self.Sidebar.Active = not self.ClickthroughIdle
    return self
end

function Window:SetTilt(angles)
    assert(typeof(angles) == "Vector3" and finite(angles.X) and finite(angles.Y) and finite(angles.Z), "Tilt must be a finite Vector3 in degrees")
    self.Tilt = Vector3.new(math.clamp(angles.X,-70,70),math.clamp(angles.Y,-70,70),math.clamp(angles.Z,-70,70))
    return self
end

function Window:AttachToWall(target, face)
    local position, normal
    if typeof(target) == "Instance" and target:IsA("BasePart") then
        face = face or Enum.NormalId.Front
        assert(typeof(face) == "EnumItem" and face.EnumType == Enum.NormalId, "Face must be Enum.NormalId")
        local localNormal = Vector3.FromNormalId(face)
        normal = target.CFrame:VectorToWorldSpace(localNormal)
        local depth = math.abs(localNormal.X)*target.Size.X/2+math.abs(localNormal.Y)*target.Size.Y/2+math.abs(localNormal.Z)*target.Size.Z/2
        position = target.Position+normal*(depth+.08)
    elseif type(target) == "table" then position, normal = target.Position, target.Normal end
    assert(typeof(position) == "Vector3" and typeof(normal) == "Vector3" and normal.Magnitude > .001, "Provide a BasePart or {Position, Normal}")
    normal = normal.Unit
    local up = math.abs(normal:Dot(Vector3.yAxis)) > .98 and Vector3.zAxis or Vector3.yAxis
    self._wallCFrame = CFrame.lookAt(position, position+normal, up)
    self._placing = false
    self:Notify("Панель закреплена. Кнопка 2D вернёт её на экран.")
    return self:Pin({ Mode = "Wall" })
end

function Window:BeginWallPlacement()
    self._placing = true
    self:Notify("Нажми на поверхность в мире. Escape отменяет выбор.")
    return self
end

function Window:SetVisible(visible)
    if visible == true and self.Minimized then self:SetMinimized(false) end
    self.Visible = visible == true
    self.Root.Visible = self.Visible
    self.Sidebar.Visible = self.Visible and not self.Minimized
    self.Surface.Enabled = self.Pinned and self.Visible
    if self.ViewHost then self.ViewHost.Visible = not self.Minimized end
    if self.Pages then self.Pages.Visible = not self.Minimized end
    self.Dock.Visible = not self.Visible or self.Pinned
    self.DockOpen.Text = self.Visible and "Скрыть меню" or "Открыть VLG · " .. self.ToggleKeybind.Name
    Library.Toggled = self.Visible
    if self.Cursor then self:SetCustomCursor(self.Config.ShowCustomCursor) end
    if not self.Visible then self._placing = false end
    return self
end

function Window:SetMinimized(minimized)
    if not self.Config.Minimizable then return false end
    self.Minimized = minimized == true
    if self.MinimizeButton then self.MinimizeButton.Text = self.Minimized and "+" or "−" end
    if self.Sidebar then self.Sidebar.Visible = not self.Minimized end
    if self.ViewHost then self.ViewHost.Visible = not self.Minimized end
    if self.Pages then self.Pages.Visible = not self.Minimized end
    self:_Layout()
    return self.Minimized
end

function Window:_RenderNotificationHistory()
    if not self.HistoryList then return end
    for _, child in ipairs(self.HistoryList:GetChildren()) do
        if child:IsA("GuiObject") and child ~= self.HistoryLayout then
            self:_Forget(child)
            child:Destroy()
        end
    end
    for index, item in ipairs(Library.NotificationHistory) do
        local row = new("Frame", { Name = "History_" .. index, Size = UDim2.new(1, -8, 0, 44),
            BackgroundTransparency = .35, BorderSizePixel = 0, LayoutOrder = index }, self.HistoryList)
        radius(row, 10)
        local edge = new("UIStroke", { Thickness = 1, Transparency = .65 }, row)
        edge.Color = item.Color
        local title = self:_Text(row, item.Title, 11)
        title.Position = UDim2.fromOffset(10, 3)
        title.Size = UDim2.new(1, -20, 0, 17)
        local message = self:_Text(row, item.Message, 11, true)
        message.Position = UDim2.fromOffset(10, 19)
        message.Size = UDim2.new(1, -20, 0, 20)
        row.BackgroundColor3 = self.Palette.Surface
    end
end

function Window:ToggleNotificationHistory(open)
    if not self.HistoryPanel then return false end
    self.HistoryPanel.Visible = open == nil and not self.HistoryPanel.Visible or open == true
    if self.HistoryPanel.Visible then
        self:_RenderNotificationHistory()
        Library.NotificationUnreadCount = 0
        self.Root:SetAttribute("NotificationUnreadCount", 0)
        if self.NotificationBadge then self.NotificationBadge.Visible = false end
    end
    return self.HistoryPanel.Visible
end

function Window:_RenderKeybinds()
    if not self.KeybindContainer then return end
    for _, child in ipairs(self.KeybindContainer:GetChildren()) do
        if child:IsA("GuiObject") then self:_Forget(child); child:Destroy() end
    end
    local active = {}
    for _, control in pairs(self.Controls) do
        if control.Kind == "key" and not control.Config.NoUI and not control.Destroyed
            and (self.Config.KeybindMenuVisible == true or control.State) then table.insert(active, control) end
    end
    table.sort(active, function(a,b) return a.Id < b.Id end)
    self.KeybindFrame.Visible = self.Config.KeybindMenuVisible == true
        or (self.Config.KeybindMenuVisible == nil and #active > 0)
    for index, control in ipairs(active) do
        local row = self:_Text(self.KeybindContainer, (control.Config.Text or control.Id) .. "  ·  " .. control.Value.Name
            .. (control.Mode == "Press" and "" or (control.State and " · on" or " · off")), 11)
        row.Name = "Keybind_" .. control.Id
        row.Size = UDim2.new(1, -12, 0, 24)
        row.LayoutOrder = index
    end
    if #active == 0 and self.KeybindFrame.Visible then
        local row = self:_Text(self.KeybindContainer, "No keybinds assigned", 11, true)
        row.Size = UDim2.new(1, -12, 0, 24)
    end
end

function Window:Notify(message, notificationType, duration)
    if self.Destroyed then return end
    local title, body, kind, lifetime
    if type(notificationType) == "string" and Library.NotificationTypeColors[notificationType] then
        title, body, kind, lifetime = notificationType, tostring(message), notificationType, duration
    elseif type(notificationType) == "string" then
        title, body, kind, lifetime = tostring(message), tostring(notificationType), "Info", duration
    else
        title, body, kind, lifetime = "VLG", tostring(message), "Info", notificationType
    end
    kind = Library.NotificationTypeColors[kind] and kind or "Info"
    lifetime = finite(lifetime) and math.clamp(lifetime, 0, 30) or (kind == "Error" and 0 or 5)
    local record = { Title = title, Message = body, Type = kind,
        Color = Library.NotificationTypeColors[kind], Time = os.time() }
    table.insert(Library.Notifications, record)
    table.insert(Library.NotificationHistory, 1, record)
    while #Library.NotificationHistory > Library.NotificationHistoryLimit do table.remove(Library.NotificationHistory) end
    Library.NotificationUnreadCount += 1
    self.Root:SetAttribute("NotificationUnreadCount", Library.NotificationUnreadCount)
    if self.NotificationBadge then self.NotificationBadge.Visible = true end
    self:_RenderNotificationHistory()

    local card = new("Frame", { Name = "Toast_" .. tostring(record.Time) .. "_" .. tostring(#Library.Notifications),
        Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = .12, BorderSizePixel = 0,
        LayoutOrder = -#Library.Notifications }, self.ToastList)
    radius(card, 14)
    self:_Bind(card, "BackgroundColor3", "Surface")
    local outline = new("UIStroke", { Thickness = 1.3, Transparency = .24 }, card)
    outline.Color = record.Color
    local stripe = new("Frame", { Size = UDim2.new(0, 3, 1, -18), Position = UDim2.fromOffset(7, 9),
        BorderSizePixel = 0, BackgroundColor3 = record.Color }, card)
    radius(stripe, 3)
    local heading = self:_Text(card, title, 12)
    heading.Font = Enum.Font.GothamMedium
    heading.Position = UDim2.fromOffset(17, 5)
    heading.Size = UDim2.new(1, -26, 0, 18)
    local content = self:_Text(card, body, 11, true)
    content.Position = UDim2.fromOffset(17, 23)
    content.Size = UDim2.new(1, -26, 0, 29)
    local dismiss = self:_Button(self, card, "Dismiss", "×", true)
    dismiss.Position = UDim2.new(1, -25, 0, 2)
    dismiss.Size = UDim2.fromOffset(22, 22)
    dismiss.TextSize = 15
    local toastOwner = { _connections = {}, _tweens = {} }
    self._toastOwners[card] = toastOwner
    connect(toastOwner, dismiss.Activated, function()
        local activeIndex = table.find(self._toastCards, card)
        if activeIndex then table.remove(self._toastCards, activeIndex) end
        disconnect(toastOwner)
        self._toastOwners[card] = nil
        self:_Forget(card)
        card:Destroy()
        local recordIndex = table.find(Library.Notifications, record)
        if recordIndex then table.remove(Library.Notifications, recordIndex) end
    end)
    table.insert(self._toastCards, card)
    while #self._toastCards > 3 do
        local oldest = table.remove(self._toastCards, 1)
        if self._toastOwners[oldest] then disconnect(self._toastOwners[oldest]); self._toastOwners[oldest] = nil end
        self:_Forget(oldest)
        oldest:Destroy()
    end
    if lifetime > 0 then task.delay(lifetime, function()
        disconnect(toastOwner)
        self._toastOwners[card] = nil
        if card.Parent then
            local index = table.find(self._toastCards, card)
            if index then table.remove(self._toastCards, index) end
            self:_Forget(card)
            card:Destroy()
        end
        local index = table.find(Library.Notifications, record)
        if index then table.remove(Library.Notifications, index) end
    end) end
    return record
end

function Window:ExportConfig()
    local values = {}
    for id, control in pairs(self.Controls) do
        if control.Kind ~= "action" then
            if control.Kind == "key" then values[id] = control.Value.Name
            elseif control.Kind == "color" then values[id] = "#" .. control.Value:ToHex()
            else values[id] = control.Value end
        end
    end
    return HttpService:JSONEncode({ Version = 1, Theme = self.Theme, Opacity = self.Opacity,
        Accent = self.Palette.Accent:ToHex(), Values = values })
end

function Window:ImportConfig(json, options)
    if type(json) ~= "string" or #json > 65536 then return false, "Ожидается JSON до 64 КБ" end
    local ok, config = pcall(function() return HttpService:JSONDecode(json) end)
    if not ok or type(config) ~= "table" or config.Version ~= 1 or not THEMES[config.Theme]
        or not finite(config.Opacity) or type(config.Values) ~= "table" then return false, "Неверный формат конфига" end
    local changes = {}
    local accent
    if config.Accent ~= nil then
        if type(config.Accent) ~= "string" or not config.Accent:match("^%x%x%x%x%x%x$") then return false, "Invalid accent" end
        accent = Color3.fromHex(config.Accent)
    end
    for id, value in pairs(config.Values) do
        local control = self.Controls[id]
        if control and control.Kind ~= "action" then
            if control.Kind == "color" and type(value) == "string" then
                local hex = value:gsub("^#", "")
                if hex:match("^%x%x%x%x%x%x$") then
                    local okColor, color = pcall(Color3.fromHex, hex)
                    if okColor then value = color end
                end
            end
            local valid, normalized = control:_Validate(value)
            if not valid then return false, "Некорректное значение: " .. id end
            table.insert(changes, { Control = control, Value = normalized })
        end
    end
    if not (options and options.PreserveTheme) then
        self:SetTheme(config.Theme)
        self:SetOpacity(config.Opacity)
        if accent then self:SetAccent(accent) end
    end
    for _, change in ipairs(changes) do change.Control:SetValue(change.Value) end
    return true
end

function Window:Destroy()
    if self.Destroyed then return end
    if self._following then RunService:UnbindFromRenderStep(self._renderName) end
    self.Destroyed = true
    for _, cleanup in ipairs(self._cleanup or {}) do pcall(cleanup) end
    table.clear(self._cleanup or {})
    self._placing = false
    if self._oldMouseIconEnabled ~= nil then UserInputService.MouseIconEnabled = self._oldMouseIconEnabled end
    local controls = {}
    for _, control in pairs(self.Controls) do table.insert(controls, control) end
    for _, control in ipairs(controls) do control:Destroy() end
    for _, tab in ipairs(self.Tabs) do
        disconnect(tab)
        for _, view in ipairs(tab.Views) do if view ~= tab then disconnect(view) end end
    end
    disconnect(self)
    for _, owner in pairs(self._toastOwners or {}) do disconnect(owner) end
    table.clear(self._toastOwners or {})
    for _, signal in ipairs(self._signals or {}) do signal:Disconnect() end
    self.Surface:Destroy()
    self.Screen:Destroy()
    self.Panel:Destroy()
    table.clear(self._bindings)
    table.clear(self.Controls)
    table.clear(self.Values)
    Library.Windows[self.Id] = nil
    Library.Tabs[self.Id] = nil
    Library.TabButtons[self.Id] = nil
    if Library.Window == self then
        Library.Window = next(Library.Windows) and select(2, next(Library.Windows)) or nil
        Library.ScreenGui = Library.Window and Library.Window.Screen or nil
        Library.WindowContainer = Library.Window and Library.Window.Root or nil
        Library.WindowContainerFrame = Library.WindowContainer
    end
end

function Library:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    for _, callback in ipairs(self._unloadCallbacks or {}) do pcall(callback) end
    table.clear(self._unloadCallbacks or {})
    local windows = {}
    for _, window in pairs(self.Windows) do table.insert(windows, window) end
    for _, window in ipairs(windows) do window:Destroy() end
    for _, connection in ipairs(self.Signals) do pcall(function() connection:Disconnect() end) end
    for _, connection in ipairs(self.UnloadSignals) do pcall(function() connection:Disconnect() end) end
    table.clear(self.Signals)
    table.clear(self.UnloadSignals)
    table.clear(self.Notifications)
    self.Toggled = false
end

function Library:CreateWindow(config)
    config = config or {}
    assert(type(config) == "table", "CreateWindow expects a configuration table")
    local defaults = copyProperties(self.Templates.Window)
    for key, value in pairs(config) do defaults[key] = value end
    config = defaults
    local player = Players.LocalPlayer
    assert(player, "VLG runs in a LocalScript")
    self.LocalPlayer = player
    self.IsRobloxFocused = true
    self.DevicePlatform = nil
    self.IsMobile = UserInputService.TouchEnabled
    self.GlobalSearch = config.GlobalSearch == true
    self.FuzzySearch = config.FuzzySearch ~= false
    self.SearchValues = config.SearchValues ~= false
    self.ToggleKeybind = keyCode(config.ToggleKeybind) or self.ToggleKeybind or Enum.KeyCode.RightShift
    Library.ToggleKeybind = self.ToggleKeybind
    self.NotifySide = config.NotifySide or "Right"
    self.CornerRadius = config.CornerRadius or 20
    if type(config.Animations) == "table" then
        for key, value in pairs(config.Animations) do self.Animations[key] = value end
    elseif config.Animations == false then
        self.Animations.ButtonClick = false
        self.Animations.ControlHover = false
    end
    local theme = config.Theme or "Dark"
    assert(THEMES[theme], "Theme must be Dark or Light")
    local id = config.Id or "Obsidian"
    assert(type(id) == "string" and id ~= "", "Window needs a nonempty id")
    if self.Windows[id] then self.Windows[id]:Destroy() end
    local selfWindow = setmetatable({
        Id = id, Player = player, Theme = theme, Palette = table.clone(THEMES[theme]),
        Tabs = {}, TabById = {}, Controls = {}, Values = {}, _connections = {}, _tweens = {}, _bindings = {},
        Config = config, Size = config.Size or Vector2.new(860, 610), Visible = config.AutoShow ~= false,
        ToggleKeybind = self.ToggleKeybind,
        Pinned = false, PinMode = "Follow", Distance = 8, DPIScale = config.DPIScale or Library.DPIScale,
        FollowOffset = Vector3.new(5, 3, -5), Tilt = Vector3.zero,
        Animations = config.Animations ~= false, ReducedMotion = config.ReducedMotion == true, _cleanup = {},
        _renderName = "VLG_" .. HttpService:GenerateGUID(false), _noticeToken = 0, _toastCards = {}, _toastOwners = {}, _signals = {},
    }, Window)
    local gui = config.Parent or self.ParentUI(player)
    assert(typeof(gui) == "Instance", "Window Parent must be an Instance")
    if config.ReducedMotion == nil then
        local ok, enabled = pcall(function() return GuiService.ReducedMotionEnabled end)
        selfWindow.ReducedMotion = ok and enabled == true
    end
    selfWindow.Screen = new("ScreenGui", { Name = id, ResetOnSpawn = false, DisplayOrder = config.DisplayOrder or (config.AlwaysOnTop and 100 or 30),
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, gui)
    selfWindow.Floats = new("Frame", { Name = "Floats", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 10, Active = false, Interactable = false }, selfWindow.Screen)
    selfWindow.Overlay = new("Frame", { Name = "Overlay", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = 20, Active = false, Interactable = false }, selfWindow.Screen)
    selfWindow.ModalElement = new("Frame", { Name = "ModalElement", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ZIndex = -999, Active = false, Interactable = false }, selfWindow.Screen)
    selfWindow.Host = new("Frame", { Name = "Host", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1 }, selfWindow.Screen)
    selfWindow.Root = selfWindow:_Glass(selfWindow.Host, "Window", UDim2.fromOffset(860,610), .14)
    selfWindow.Root.AnchorPoint = Vector2.new(.5,.5)
    selfWindow.Root.Position = config.Position or UDim2.new(.5, config.Center == false and 48 or 0, .5, 0)
    selfWindow.RootScale = new("UIScale", { Scale = selfWindow.DPIScale }, selfWindow.Root)
    selfWindow:_Bind(selfWindow.Root, "BackgroundColor3", "Background")
    selfWindow.Root:SetAttribute("Pinned", false)
    local header = new("Frame", { Name = "Header", Size = UDim2.new(1,0,0,56), BackgroundTransparency = 1, Active = true }, selfWindow.Root)
    local brand = selfWindow:_Icon(header, "settings")
    brand.Position = UDim2.fromOffset(21,19)
    local title = selfWindow:_Text(header, config.Title or "VLG", 14)
    selfWindow.TitleLabel = title
    title.Font = Enum.Font.GothamMedium
    title.Position = UDim2.fromOffset(56,14)
    title.Size = UDim2.fromOffset(90,28)
    local subtitle = selfWindow:_Text(header, "liquid glass", 10, true)
    selfWindow.SubtitleLabel = subtitle
    subtitle.Position = UDim2.fromOffset(142,19)
    subtitle.Size = UDim2.fromOffset(100,18)
    selfWindow.PinButton = selfWindow:_Button(selfWindow, header, "Pin", "3D")
    selfWindow.PinButton.Position = UDim2.new(1,-140,0,13)
    selfWindow.PinButton.Size = UDim2.fromOffset(48,32)
    selfWindow.MinimizeButton = selfWindow:_Button(selfWindow, header, "Minimize", "−")
    selfWindow.MinimizeButton.Position = UDim2.new(1,-84,0,13)
    selfWindow.MinimizeButton.Size = UDim2.fromOffset(32,32)
    local hide = selfWindow:_Button(selfWindow, header, "Hide", "×")
    hide.Position = UDim2.new(1,-46,0,13)
    hide.Size = UDim2.fromOffset(32,32)
    selfWindow.SearchBox = new("TextBox", { Name = "Search", Position = UDim2.new(1,-376,0,14), Size = UDim2.fromOffset(config.SearchbarSize or 220,30),
        PlaceholderText = "Search controls…", Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = .12, ZIndex = 4 }, header)
    radius(selfWindow.SearchBox, 12)
    pad(selfWindow.SearchBox, 9)
    selfWindow:_Bind(selfWindow.SearchBox, "BackgroundColor3", "Input")
    selfWindow:_Bind(selfWindow.SearchBox, "TextColor3", "Text")
    selfWindow:_Bind(selfWindow.SearchBox, "PlaceholderColor3", "Muted")
    local searchStroke = new("UIStroke", { Thickness = 1, Transparency = .55 }, selfWindow.SearchBox)
    selfWindow:_Bind(searchStroke, "Color", "Border")
    selfWindow.Sidebar = selfWindow:_Glass(selfWindow.Root, "Sidebar", UDim2.fromOffset(92,350), .12)
    selfWindow.Navigation = new("ScrollingFrame", { Name = "Navigation", Position = UDim2.fromOffset(7,8),
        Size = UDim2.new(1,-14,1,-16), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0 }, selfWindow.Sidebar)
    stack(selfWindow.Navigation,6)
    selfWindow.ViewHost = new("Frame", { Name = "Views", BackgroundTransparency = 1 }, selfWindow.Root)
    selfWindow.Pages = new("Frame", { Name = "Pages", BackgroundTransparency = 1, ClipsDescendants = true }, selfWindow.Root)
    if config.Footer and config.Footer ~= "" then
        selfWindow.Footer = selfWindow:_Text(selfWindow.Root, config.Footer, 10, true)
        selfWindow.Footer.AnchorPoint = Vector2.new(0,1)
        selfWindow.Footer.Position = UDim2.new(0,16,1,-8)
        selfWindow.Footer.Size = UDim2.new(1,-32,0,18)
        selfWindow.Footer.ZIndex = 3
    end
    selfWindow.Surface = new("SurfaceGui", {
        Name = id .. "_Surface", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
        CanvasSize = selfWindow.Size, AlwaysOnTop = false, LightInfluence = 0, Brightness = 1.5,
        MaxDistance = 160, Active = true, Enabled = false, ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, gui)
    selfWindow.Panel = new("Part", { Name = id .. "_Panel", Size = Vector3.new(860/85,610/85,.08),
        Anchored = true, CanCollide = false, CanTouch = false, CanQuery = true, CastShadow = false, Transparency = 1 }, nil)
    selfWindow.Surface.Adornee = selfWindow.Panel
    if config.BackgroundVideo then
        local videoAsset = tostring(config.BackgroundVideo)
        if tonumber(videoAsset) then videoAsset = "rbxassetid://" .. videoAsset end
        if videoAsset:match("^rbxassetid://%d+$") then
            local video = new("VideoFrame", { Name = "BackgroundVideo", Size = UDim2.fromScale(1,1),
                BackgroundTransparency = 1, Video = videoAsset, Looped = true, Playing = true,
                ZIndex = 0, Visible = true }, selfWindow.Host)
            selfWindow.BackgroundVideo = video
        else
            warn("[VLG] BackgroundVideo must be an uploaded Roblox video asset ID")
        end
    end
    selfWindow.Dock = new("Frame", { Name = "Dock", BackgroundTransparency = 1, AnchorPoint = Vector2.new(.5,1),
        Position = UDim2.new(.5,0,1,-12), Size = UDim2.new(.85,0,0,38), Visible = false }, selfWindow.Host)
    new("UISizeConstraint", { MaxSize = Vector2.new(440,38) }, selfWindow.Dock)
    selfWindow.DockOpen = selfWindow:_Button(selfWindow,selfWindow.Dock,"Open","Открыть VLG · RightShift")
    selfWindow.DockOpen.Size = UDim2.new(.64,-4,1,0)
    local returnButton = selfWindow:_Button(selfWindow,selfWindow.Dock,"Return","Вернуть в 2D")
    returnButton.Position = UDim2.fromScale(.64,0)
    returnButton.Size = UDim2.new(.36,0,1,0)
    selfWindow.ToastList = new("Frame", { Name = "NotificationArea", AnchorPoint = Vector2.new(1,0),
        Position = UDim2.new(1,-16,0,16), Size = UDim2.fromOffset(300,0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, ZIndex = 20 }, selfWindow.Host)
    local notifySide = string.lower(tostring(config.NotifySide or "Right"))
    if notifySide == "left" then
        selfWindow.ToastList.AnchorPoint = Vector2.new(0,0)
        selfWindow.ToastList.Position = UDim2.new(0,16,0,16)
    elseif notifySide == "bottom" or notifySide == "bottomcenter" then
        selfWindow.ToastList.AnchorPoint = Vector2.new(.5,1)
        selfWindow.ToastList.Position = UDim2.new(.5,0,1,-16)
    end
    selfWindow.ToastLayout = stack(selfWindow.ToastList, 8)
    Library.NotificationArea = selfWindow.ToastList
    Library.Floats, Library.Overlay, Library.ModalElement = selfWindow.Floats, selfWindow.Overlay, selfWindow.ModalElement
    if config.ShowCustomCursor then
        selfWindow._oldMouseIconEnabled = UserInputService.MouseIconEnabled
        UserInputService.MouseIconEnabled = false
        local cursorAsset = config.CursorIcon
        if type(cursorAsset) == "number" then cursorAsset = "rbxassetid://" .. tostring(cursorAsset) end
        if type(cursorAsset) == "string" and cursorAsset:match("^rbxassetid://%d+$") then
            selfWindow.Cursor = new("ImageLabel", { Name = "VLGCursor", Size = UDim2.fromOffset(config.CursorSize or 22, config.CursorSize or 22),
                BackgroundTransparency = 1, Image = cursorAsset, ZIndex = 100 }, selfWindow.Host)
        else
            selfWindow.Cursor = selfWindow:_Text(selfWindow.Host, "➤", 20)
            selfWindow.Cursor.Name = "VLGCursor"
            selfWindow.Cursor.Size = UDim2.fromOffset(24,24)
            selfWindow.Cursor.ZIndex = 100
            selfWindow:_Bind(selfWindow.Cursor, "TextColor3", "Accent")
        end
        selfWindow.Cursor.Active = false
        selfWindow.Cursor.Interactable = false
        connect(selfWindow, UserInputService.InputChanged, function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local point = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
                selfWindow.Cursor.Position = UDim2.fromOffset(point.X, point.Y)
            end
        end)
    end
    local historyButton = selfWindow:_Button(selfWindow, header, "NotificationHistoryToggle", "♢", true)
    historyButton.Position = UDim2.new(1,-186,0,13)
    historyButton.Size = UDim2.fromOffset(32,32)
    selfWindow.NotificationBadge = new("Frame", { Name = "UnreadBadge", AnchorPoint = Vector2.new(1,0),
        Position = UDim2.new(1,2,0,-2), Size = UDim2.fromOffset(8,8), BackgroundColor3 = Library.NotificationTypeColors.Warning,
        BorderSizePixel = 0, Visible = Library.NotificationUnreadCount > 0, ZIndex = 8 }, historyButton)
    radius(selfWindow.NotificationBadge, 4)
    Library.NotificationBell = historyButton
    Library.NotificationMini = selfWindow.NotificationBadge
    selfWindow.HistoryPanel = selfWindow:_Glass(selfWindow.Host, "NotificationHistory", UDim2.fromOffset(320,360), .08)
    selfWindow.HistoryPanel.AnchorPoint = Vector2.new(1,0)
    selfWindow.HistoryPanel.Position = UDim2.new(1,-14,0,54)
    selfWindow.HistoryPanel.ZIndex = 30
    selfWindow.HistoryPanel.Visible = false
    local historyTitle = selfWindow:_Text(selfWindow.HistoryPanel, "Notifications", 14)
    historyTitle.Position = UDim2.fromOffset(14,8)
    historyTitle.Size = UDim2.new(1,-48,0,30)
    selfWindow.HistoryClose = selfWindow:_Button(selfWindow, selfWindow.HistoryPanel, "HistoryClose", "×", true)
    selfWindow.HistoryClose.Position = UDim2.new(1,-40,0,6)
    selfWindow.HistoryClose.Size = UDim2.fromOffset(32,30)
    selfWindow.HistoryList = new("ScrollingFrame", { Name = "Items", Position = UDim2.fromOffset(10,44),
        Size = UDim2.new(1,-20,1,-54), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, BorderSizePixel = 0,
        BackgroundTransparency = 1, ZIndex = 31 }, selfWindow.HistoryPanel)
    selfWindow.HistoryLayout = stack(selfWindow.HistoryList, 6)
    selfWindow:_Bind(selfWindow.HistoryList, "ScrollBarImageColor3", "Accent")
    selfWindow.KeybindFrame = selfWindow:_Glass(selfWindow.Host, "KeybindFrame", UDim2.fromOffset(220,0), .1)
    selfWindow.KeybindFrame.AnchorPoint = Vector2.new(1,1)
    selfWindow.KeybindFrame.Position = UDim2.new(1,-14,1,-14)
    selfWindow.KeybindFrame.AutomaticSize = Enum.AutomaticSize.Y
    selfWindow.KeybindFrame.Visible = false
    selfWindow.KeybindContainer = new("Frame", { Name = "Items", Position = UDim2.fromOffset(8,8),
        Size = UDim2.new(1,-16,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, selfWindow.KeybindFrame)
    selfWindow.KeybindLayout = stack(selfWindow.KeybindContainer, 4)
    Library.KeybindFrame, Library.KeybindContainer = selfWindow.KeybindFrame, selfWindow.KeybindContainer
    connect(selfWindow, selfWindow.PinButton.Activated, function()
        if selfWindow.Pinned then selfWindow:Unpin() else selfWindow:Pin() end
        selfWindow:SetVisible(true)
    end)
    connect(selfWindow, hide.Activated, function() selfWindow:SetVisible(false) end)
    connect(selfWindow, selfWindow.MinimizeButton.Activated, function() selfWindow:SetMinimized(not selfWindow.Minimized) end)
    connect(selfWindow, historyButton.Activated, function() selfWindow:ToggleNotificationHistory() end)
    connect(selfWindow, selfWindow.HistoryClose.Activated, function() selfWindow:ToggleNotificationHistory(false) end)
    connect(selfWindow, selfWindow.SearchBox:GetPropertyChangedSignal("Text"), function()
        selfWindow:UpdateSearch(selfWindow.SearchBox.Text)
    end)
    connect(selfWindow, selfWindow.DockOpen.Activated, function() selfWindow:SetVisible(not selfWindow.Visible) end)
    connect(selfWindow, returnButton.Activated, function() selfWindow:Unpin(); selfWindow:SetVisible(true) end)
    connect(selfWindow, selfWindow.Host:GetPropertyChangedSignal("AbsoluteSize"), function() selfWindow:_Layout() end)
    connect(selfWindow, UserInputService.InputBegan, function(input, processed)
        Library.IsRobloxFocused = true
        if selfWindow._capturingKey or selfWindow._capturedInput == input then return end
        if UserInputService:GetFocusedTextBox() then return end
        local activateButtonKey = keyCode(config.ActivateButtonKeybind)
        if activateButtonKey and input.KeyCode == activateButtonKey then
            selfWindow:ActivateButton()
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape and selfWindow._placing then
            selfWindow._placing = false
            selfWindow:Notify("Выбор поверхности отменён")
            return
        end
        if processed then return end
        local toggleKey = selfWindow.ToggleKeybind
        local minimizeKey = keyCode(config.MinimizeKeybind)
        local searchKey = keyCode(config.SearchKeybind)
        if input.KeyCode == toggleKey then selfWindow:SetVisible(not selfWindow.Visible) end
        if input.KeyCode == Enum.KeyCode.RightAlt then selfWindow:ToggleNotificationHistory() end
        if minimizeKey and input.KeyCode == minimizeKey then selfWindow:SetMinimized(not selfWindow.Minimized) end
        if searchKey and input.KeyCode == searchKey then selfWindow.SearchBox:CaptureFocus() end
        if selfWindow._placing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local camera = workspace.CurrentCamera
            if not camera then return end
            local ray = camera:ScreenPointToRay(input.Position.X,input.Position.Y)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local exclude = {selfWindow.Panel}
            if player.Character then table.insert(exclude,player.Character) end
            params.FilterDescendantsInstances = exclude
            local hit = workspace:Raycast(ray.Origin,ray.Direction*300,params)
            if hit then selfWindow:AttachToWall({Position=hit.Position+hit.Normal*.08,Normal=hit.Normal})
            else selfWindow:Notify("Поверхность не найдена. Выбери объект ближе.") end
        end
    end)
    if UserInputService.WindowFocused then
        connect(selfWindow, UserInputService.WindowFocused, function() Library.IsRobloxFocused = true end)
    end
    if UserInputService.WindowFocusReleased then
        connect(selfWindow, UserInputService.WindowFocusReleased, function() Library.IsRobloxFocused = false end)
    end
    local drag, startPosition, startRoot
    connect(selfWindow, header.InputBegan, function(input)
        if selfWindow.Pinned then return end
        if input.Position.X > header.AbsolutePosition.X+header.AbsoluteSize.X-118 then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag,startPosition,startRoot = input,input.Position,selfWindow.Root.Position
        end
    end)
    connect(selfWindow, UserInputService.InputChanged, function(input)
        if not drag or selfWindow.Pinned or not selfWindow.Visible then return end
        if input == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position-startPosition
            selfWindow.Root.Position = UDim2.fromOffset(startRoot.X.Offset+delta.X,startRoot.Y.Offset+delta.Y)
            selfWindow:_ClampPosition()
        end
    end)
    connect(selfWindow, UserInputService.InputEnded, function(input)
        if input == drag or input.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end
    end)
    if config.Resizable ~= false then
        local resizeGrip = selfWindow:_Button(selfWindow, selfWindow.Root, "ResizeGrip", "◢", true)
        resizeGrip.AnchorPoint = Vector2.new(1,1)
        resizeGrip.Position = UDim2.fromScale(1,1)
        resizeGrip.Size = UDim2.fromOffset(30,30)
        resizeGrip.TextSize = 14
        resizeGrip.ZIndex = 6
        local resizeInput, resizeStart, resizeSize
        connect(selfWindow, resizeGrip.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                resizeInput, resizeStart, resizeSize = input, input.Position, selfWindow.Size
            end
        end)
        connect(selfWindow, UserInputService.InputChanged, function(input)
            if not resizeInput then return end
            if input == resizeInput or (resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - resizeStart
                selfWindow:SetSize(Vector2.new(resizeSize.X + delta.X, resizeSize.Y + delta.Y))
            end
        end)
        connect(selfWindow, UserInputService.InputEnded, function(input)
            if input == resizeInput or input.UserInputType == Enum.UserInputType.MouseButton1 then resizeInput = nil end
        end)
    end
    selfWindow:SetOpacity(config.Opacity or .88)
    selfWindow:SetSize(config.Size or selfWindow.Size)
    selfWindow:SetClickthroughIdle(config.ClickthroughIdle == true)
    self.Windows[id] = selfWindow
    Library.Tabs[id] = selfWindow.Tabs
    Library.TabButtons[id] = {}
    Library.Window = selfWindow
    Library.ScreenGui = selfWindow.Screen
    Library.WindowContainer = selfWindow.Root
    Library.WindowContainerFrame = selfWindow.Root
    selfWindow.Screen.Enabled = selfWindow.Visible
    Library.Toggled = true
    if config.BackgroundImage then pcall(function() selfWindow:SetBackgroundImage(config.BackgroundImage) end) end
    if config.ShowCustomCursor then self.ShowCustomCursor = true end
    if config.SearchKeybind then selfWindow.SearchKeybind = keyCode(config.SearchKeybind) end
    if config.Position then selfWindow.Root.Position = config.Position end
    if config.Center == false and not config.Position then selfWindow.Root.Position = UDim2.new(.5,48,.5,0) end
    selfWindow:_Layout()
    return selfWindow
end

-- Obsidian naming/API compatibility aliases over the Studio-safe implementation.
Window.CreateTab = Window.AddTab
Window.AddGroupbox = function(self, ...)
    assert(self.SelectedTab, "Create a tab before adding a groupbox")
    return self.SelectedTab:AddSection(...)
end
Tab.AddGroupbox = Tab.AddSection
Tab.CreateGroupbox = Tab.AddSection
Tab.CreateView = Tab.AddView
Section.CreateDependencyBox = function(self, id, requirements)
    return Library:CreateDependencyBox(id, requirements)
end

function Library:ResetTab(tab)
    if not tab or not tab.Window then return false end
    tab.Window:ApplySearchToTab(tab, "")
    return true
end
function Library:ApplySearchToTab(tab, query)
    if not tab or not tab.Window then return false end
    return tab.Window:ApplySearchToTab(tab, query or "")
end
function Library:UpdateSearch(query, window)
    window = window or self.Window
    if not window then return false end
    return window:UpdateSearch(query)
end
function Library:Toggle(visible)
    local window = self.Window
    if not window then return false end
    if visible == nil then visible = not window.Visible end
    return window:SetVisible(visible == true)
end
function Library:Notify(message, notificationType, duration, window)
    window = window or self.Window
    if not window then return nil, "No VLG/Obsidian window exists" end
    return window:Notify(message, notificationType, duration)
end
function Library:SetToggleKeybind(value)
    local resolved = keyCode(value)
    assert(resolved, "Toggle keybind must be a valid Enum.KeyCode or key name")
    self.ToggleKeybind = resolved
    for _, window in pairs(self.Windows) do window:SetToggleKeybind(resolved) end
    return resolved
end
function Library:SetNotifyOnError(enabled)
    self.NotifyOnError = enabled == true
    return self.NotifyOnError
end
function Library:SetShowCustomCursor(enabled)
    self.ShowCustomCursor = enabled == true
    for _, window in pairs(self.Windows) do window:SetCustomCursor(self.ShowCustomCursor) end
    return self.ShowCustomCursor
end
function Library:TryFuzzyMatch(text, query)
    return self.FuzzyScore(query or "", text or "") > 0
end
function Library:NormalizeSearch(text)
    return normalizeSearch(text)
end
function Library:GetFuzzyScore(text, query)
    return self.FuzzyScore(query or "", text or "")
end
Library.Obsidian = Library

-- Legacy naming aliases; runtime capability reports below are authoritative.
Library.Name = "VLG"
Library.LibraryName = "VLG"
Library.IsStudio = RunService:IsStudio()
Library.CoreGui = nil
Library.gethui = function(player) return gethui(player or Library.LocalPlayer or Players.LocalPlayer) end
Library.protectgui = function(gui) return protectgui(gui) end
function Library:GetCoreGui() return nil, "CoreGui is not available to a normal Roblox Studio LocalScript; use PlayerGui." end
function Library:LoadString(source, chunkName)
    local compiler = self._compiler or loadstring
    if type(compiler) ~= "function" then return nil, "This runtime has no compiler; install Library.lua as a ModuleScript and require it." end
    if type(source) ~= "string" or #source == 0 or #source > 2_000_000 then return nil, "Expected nonempty source text up to 2 MB" end
    if chunkName ~= nil and type(chunkName) ~= "string" then return nil, "Chunk name must be a string" end
    local ok, chunk, reason = pcall(compiler, source, chunkName or "VLG")
    if not ok then return nil, tostring(chunk) end
    if type(chunk) ~= "function" then return nil, tostring(reason or "Compiler must return a function") end
    return chunk
end
Library.loadstring = function(source, chunkName) return Library:LoadString(source, chunkName) end

-- VLG_OBSIDIAN_COMPAT_V2A
Library.HttpCache = Library.HttpCache or {}
Library.DownloadedBackgrounds = Library.DownloadedBackgrounds or {}
Library.LucideSources = Library.LucideSources or {}
local function compatClone(value)
    local result = {}
    for key, item in pairs(value or {}) do result[key] = item end
    return result
end
local function compatHttpUrl(value)
    return type(value) == "string" and value:match("^https://[^/%s]+/") ~= nil
end
function Library:FetchUrl(url, force)
    assert(compatHttpUrl(url), "FetchUrl expects an HTTPS URL")
    if not force and self.HttpCache[url] ~= nil then return true, self.HttpCache[url] end
    local ok, body = pcall(function()
        if self._httpTransport then return self._httpTransport(url) end
        -- Use only capabilities already supplied by the caller's runtime.
        if type(loadstring) == "function" and not RunService:IsStudio() then return game:HttpGet(url, true) end
        return HttpService:GetAsync(url, true)
    end)
    if not ok then return false, tostring(body) end
    if type(body) ~= "string" then return false, "HTTP transport must return response text" end
    if #body > 2_000_000 then return false, "Response exceeds 2 MB" end
    self.HttpCache[url] = body
    return true, body
end
Library.GetAsync = Library.FetchUrl
local function compatAsset(value)
    if type(value) == "number" then return "rbxassetid://" .. tostring(value) end
    if type(value) ~= "string" then return nil end
    return getRobloxAssetId(value)
end
local function compatIconAsset(entry)
    if type(entry) == "string" or type(entry) == "number" then return compatAsset(entry) end
    if type(entry) ~= "table" then return nil end
    return compatAsset(entry.Image or entry.image or entry.AssetId or entry.assetId or entry.Id or entry.id or entry.Url or entry.url)
end
function Library:SetIconManifest(manifest)
    assert(type(manifest) == "table", "SetIconManifest expects a table")
    local source = manifest.icons or manifest
    local normalized, count = {}, 0
    for name, entry in pairs(source) do
        local asset = compatIconAsset(entry)
        if asset then normalized[tostring(name)] = asset; count += 1 end
        if type(entry) == "string" and entry:find("<svg", 1, true) then self.LucideSources[tostring(name)] = entry end
    end
    if count == 0 then return false, "The manifest has no Roblox asset IDs. Upload Lucide images and map them to rbxassetid:// IDs." end
    self:SetIconModule(normalized)
    return true, count
end
function Library:LoadLucide(url, force)
    if type(url) == "table" then return self:SetIconManifest(url) end
    local ok, body = self:FetchUrl(url, force == true)
    if not ok then return false, body end
    local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(body) end)
    if decodedOk and type(decoded) == "table" then
        local loaded, result = self:SetIconManifest(decoded)
        self.LucideUrl = url
        if loaded then return true, result end
        return false, result
    end
    if type(body) == "string" and body:find("<svg", 1, true) then
        self.LucideSources[url] = body
        return false, "Lucide SVG was downloaded and cached, but Roblox ImageLabel cannot render SVG or remote URLs; upload it and use SetIconManifest()."
    end
    return false, "Lucide URL must return JSON containing Roblox asset IDs or an SVG source."
end
function Library:LoadLucideIcon(name, url, force)
    local ok, body = self:FetchUrl(url, force == true)
    if not ok then return false, body end
    self.LucideSources[name] = body
    local asset = compatAsset(body)
    if asset then
        self.IconModule = self.IconModule or {}
        self.IconModule[name] = asset
        return true, asset
    end
    return false, "Icon downloaded, but it must be uploaded to Roblox before ApplyLucideIcon can display it."
end
local previousFillInstance = Library.FillInstance
function Library:FillInstance(first, second)
    if typeof(first) == "Instance" then return previousFillInstance(self, second or {}, first) end
    return previousFillInstance(self, first or {}, second)
end
Library.fillInstance = function(first, second) return Library:FillInstance(first, second) end
Library.NewInstance = Library.New
function Library:RequestBackgroundAsset(url, force)
    local asset = compatAsset(url)
    if asset then return true, asset end
    if not compatHttpUrl(url) then return false, "Background must be a Roblox asset ID or an http(s) URL." end
    local ok, body = self:FetchUrl(url, force == true)
    if not ok then return false, body end
    self.DownloadedBackgrounds[url] = body
    return false, "Background bytes were downloaded and cached, but Roblox cannot turn remote bytes into an ImageLabel asset at runtime; upload the image and pass its asset ID."
end
Library.getBackgroundAsset = function(url, force) return Library:RequestBackgroundAsset(url, force) end
Library.requestBackgroundAsset = Library.getBackgroundAsset
function Library:DownloadBackground(url, force) return self:RequestBackgroundAsset(url, force) end
local previousDownloadAsset = Library.ImageManager.DownloadAsset
function Library.ImageManager:DownloadAsset(name, force)
    if not force then
        local cached = self:GetAsset(name)
        if cached then return true, cached end
    end
    local source = self.Sources and self.Sources[name]
    local asset = compatAsset(source)
    if asset then self:AddAsset(name, asset); return true, asset end
    if compatHttpUrl(source) then
        local ok, body = Library:FetchUrl(source, force == true)
        if not ok then return false, body end
        self.Downloads = self.Downloads or {}
        self.Downloads[name] = body
        return false, "Asset bytes were downloaded and cached, but Studio cannot upload an image asset from a LocalScript."
    end
    if previousDownloadAsset then return previousDownloadAsset(self, name, force) end
    return false, "Register an uploaded Roblox image asset ID with AddAsset."
end

-- VLG_OBSIDIAN_COMPAT_V2B
local function normalizeControlArgs(id, config, fallback)
    if type(id) == "table" and config == nil then config = id; id = config.Id or config.Name or config.Title or config.Text end
    config = compatClone(config)
    id = id or config.Id or config.Name or config.Title or config.Text or (fallback .. tostring((config._Index or 0) + 1))
    config.Callback = config.Callback or config.Func or config.Function or config.CallBack
    if config.Default == nil and config.DefaultValue ~= nil then config.Default = config.DefaultValue end
    if config.Text == nil then config.Text = config.Title or config.Name or tostring(id) end
    return tostring(id), config
end
local function wrapSection(name, fallback)
    local original = Section[name]
    if type(original) ~= "function" then return end
    Section[name] = function(self, id, config)
        id, config = normalizeControlArgs(id, config, fallback)
        return original(self, id, config)
    end
end
for _, item in ipairs({ {"AddToggle", "Toggle"}, {"AddCheckbox", "Checkbox"}, {"AddSlider", "Slider"}, {"AddDropdown", "Dropdown"}, {"AddKeybind", "Keybind"}, {"AddColorPicker", "ColorPicker"}, {"AddButton", "Button"}, {"AddInput", "Input"} }) do
    wrapSection(item[1], item[2])
end
Section.AddKeyPicker = function(self, id, config)
    id, config = normalizeControlArgs(id, config, "KeyPicker")
    return self:AddKeybind(id, config)
end
Section.AddTextbox = Section.AddInput
Section.AddTextBox = Section.AddInput
local originalLabel = Section.AddLabel
if originalLabel then
    Section.AddLabel = function(self, value)
        if type(value) == "table" then value = value.Text or value.Name or value.Title or "" end
        return originalLabel(self, value)
    end
end
Tab.AddGroupbox = function(self, title, side)
    if type(title) == "table" then side = title.Side or side; title = title.Name or title.Title or title.Text end
    return self:AddSection(title or "", side)
end
Tab.AddLeftGroupbox = function(self, title) return self:AddSection(title, "left") end
Tab.AddRightGroupbox = function(self, title) return self:AddSection(title, "right") end
Tab.AddDependencyBox = function(self, id, requirements)
    return Library:CreateDependencyBox(id, requirements)
end
local function createCompatTabbox(tab, title, side)
    local container = tab:AddSection(title or "", side or "left")
    local bar = new("ScrollingFrame", { Name = "TabboxNavigation", Size = UDim2.new(1,0,0,36),
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X, LayoutOrder = 1 }, container.Content)
    local barLayout = stack(bar, 6)
    barLayout.FillDirection = Enum.FillDirection.Horizontal
    local box = { Parent = tab, Title = title or "Tabbox", Side = side or "left", Tabs = {},
        Instance = container.Instance, Container = container, Selected = nil }
    function box:AddTab(name)
        if type(name) == "table" then name = name.Name or name.Title or name.Text end
        assert(type(name) == "string" and name ~= "", "Tabbox tab needs a name")
        for _, existing in ipairs(self.Tabs) do assert(existing.Title ~= name, "Duplicate tabbox tab") end
        local panel = new("Frame", { Name = name, BackgroundTransparency = 1,
            Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2, Visible = false }, container.Content)
        stack(panel, 10)
        local section = setmetatable({ Window = tab.Window, Tab = tab, Title = name, Instance = panel,
            Content = panel, Count = 0, Controls = {}, _tabbox = self }, Section)
        local button = tab.Window:_Button(tab, bar, "Tabbox_" .. name, name)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.Size = UDim2.fromOffset(0,32)
        pad(button, 10)
        section.TabButton = button
        tab.Window:_Bind(button, "BackgroundColor3", function(p) return self.Selected == section and p.Input or p.Background end)
        tab.Window:_Bind(button, "TextColor3", function(p) return self.Selected == section and p.Text or p.Muted end)
        connect(tab, button.Activated, function() self:SelectTab(section) end)
        table.insert(self.Tabs, section)
        table.insert(tab.Sections, section)
        if not self.Selected then self:SelectTab(section) end
        return section
    end
    function box:SelectTab(name)
        for _, section in ipairs(self.Tabs) do
            if section.Title == name or section == name then
                self.Selected = section
                for _, other in ipairs(self.Tabs) do other.Instance.Visible = other == section end
                tab.Window:_ApplyTheme()
                return section
            end
        end
        return nil, "Unknown tabbox tab"
    end
    return box
end
Tab.AddTabbox = function(self, title) return createCompatTabbox(self, title, "left") end
Tab.AddLeftTabbox = function(self, title) return createCompatTabbox(self, title, "left") end
Tab.AddRightTabbox = function(self, title) return createCompatTabbox(self, title, "right") end
Tab.AddGroupboxTab = Tab.AddTabbox
local previousCreateWindow = Library.CreateWindow
function Library:CreateWindow(config)
    config = compatClone(config)
    if config.Id == nil then config.Id = config.Name or config.Title or "VLG" end
    if config.Title == nil then config.Title = config.Name or config.Id end
    if config.ToggleKeybind == nil and config.ToggleKeybindName ~= nil then config.ToggleKeybind = config.ToggleKeybindName end
    return previousCreateWindow(self, config)
end
Library.Create = Library.CreateWindow
Library.ToggleMenu = Library.Toggle
Library.SetKeybind = Library.SetToggleKeybind
Library.NotifyOnErrorEnabled = function(enabled) return Library:SetNotifyOnError(enabled) end
Library.ShowCustomCursorEnabled = function(enabled) return Library:SetShowCustomCursor(enabled) end
Library.ToggleKeybindFunction = function(value) return Library:SetToggleKeybind(value) end
Library.Obsidian = Library

-- VLG_OBSIDIAN_COMPAT_V2C
local schemeAliases = { Accent = "AccentColor", Surface = "MainColor", Background = "BackgroundColor", Border = "OutlineColor", Text = "FontColor", Muted = "FontColor", Input = "MainColor", OnAccent = "FontColor" }
for alias, key in pairs(schemeAliases) do SCHEME_ALIASES[alias] = key end
local function syncSchemeAliases()
    for alias, key in pairs(schemeAliases) do Library.Scheme[alias] = Library.Scheme[key] end
end
syncSchemeAliases()
local previousUpdateColors = Library.UpdateColorsUsingRegistry
function Library:UpdateColorsUsingRegistry(...)
    syncSchemeAliases()
    return previousUpdateColors(self, ...)
end
local previousSetAccent = Window.SetAccent
if previousSetAccent then
    function Window:SetAccent(color)
        local result = previousSetAccent(self, color)
        syncSchemeAliases()
        return result
    end
end
local previousSetTheme = Window.SetTheme
if previousSetTheme then
    function Window:SetTheme(name)
        local result = previousSetTheme(self, name)
        syncSchemeAliases()
        return result
    end
end
local previousWindowBackground = Window.SetBackgroundImage
if previousWindowBackground then
    function Window:SetBackgroundImage(assetOrUrl, target)
        if assetOrUrl == nil or assetOrUrl == "" then return previousWindowBackground(self, nil, target) end
        local asset = compatAsset(assetOrUrl)
        if not asset and compatHttpUrl(assetOrUrl) then
            local ok, result = Library:RequestBackgroundAsset(assetOrUrl)
            if not ok then return false, result end
            asset = result
        end
        if not asset then return false, "Provide an uploaded Roblox image asset ID." end
        return previousWindowBackground(self, asset, target)
    end
end
Window.Toggle = function(self, visible)
    if visible == nil then visible = not self.Visible end
    return self:SetVisible(visible == true)
end
Window.Show = function(self) return self:SetVisible(true) end
Window.Hide = function(self) return self:SetVisible(false) end
Window.Minimize = function(self, value) return self:SetMinimized(value == nil and true or value) end
Window.SetKeybind = Window.SetToggleKeybind
Window.AddLeftGroupbox = function(self, title)
    assert(self.SelectedTab, "Create a tab before adding a groupbox")
    return self.SelectedTab:AddSection(title, "left")
end
Window.AddRightGroupbox = function(self, title)
    assert(self.SelectedTab, "Create a tab before adding a groupbox")
    return self.SelectedTab:AddSection(title, "right")
end
Section.AddDependencyBox = Section.CreateDependencyBox
Library.Obsidian = Library

-- GitHub distribution and public API additions (no installation-time dependencies).
function Library:SetHttpTransport(transport)
    assert(transport == nil or type(transport) == "function", "Transport must be a function returning response text")
    self._httpTransport = transport
    table.clear(self.HttpCache)
    return self
end

-- Supply capabilities from the calling Lua runtime without requiring globals.
-- Omitted adapters use the existing defaults; nil resets both adapters.
function Library:SetRuntime(options)
    if options == nil then options = {} end
    assert(type(options) == "table", "SetRuntime expects { Compiler?, HttpGet? }")
    assert(options.Compiler == nil or type(options.Compiler) == "function", "Compiler must return a function or nil, error")
    assert(options.HttpGet == nil or type(options.HttpGet) == "function", "HttpGet must return response text or raise an error")
    self._compiler = options.Compiler
    self:SetHttpTransport(options.HttpGet)
    return self
end

function Library:GetCapabilities()
    return { Studio = RunService:IsStudio(), Client = RunService:IsClient(),
        Compiler = type(self._compiler or loadstring) == "function", CustomCompiler = self._compiler ~= nil,
        CustomHttpTransport = self._httpTransport ~= nil,
        Parent = "PlayerGui", Version = self.Version }
end

function Library:LoadModule(url, options)
    if options == nil then options = {} end
    if type(options) ~= "table" then return false, "LoadModule options must be a table" end
    if not compatHttpUrl(url) then return false, "LoadModule expects an HTTPS URL" end
    if options.ChunkName ~= nil and type(options.ChunkName) ~= "string" then return false, "Chunk name must be a string" end
    local ok, source = self:FetchUrl(url, options.Force == true)
    if not ok then return false, "Download failed: " .. tostring(source) end
    if source:match("^%s*<[!%a]") then return false, "Received HTML instead of Lua" end
    local chunk, reason = self:LoadString(source, options.ChunkName or ("@" .. url))
    if not chunk then return false, "Compile failed: " .. tostring(reason) end
    local executed, value = pcall(chunk)
    if not executed then return false, "Module failed: " .. tostring(value) end
    if type(value) ~= "table" then return false, "Module must return a table" end
    return true, value
end

function Library:LoadData(url, options)
    options = options or {}
    assert(type(options) == "table", "LoadData options must be a table")
    local ok, body = self:FetchUrl(url, options.Force == true)
    if not ok then return false, body end
    local decoded, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not decoded or type(data) ~= "table" then return false, "Expected a JSON object or array" end
    if options.Validate ~= nil then
        assert(type(options.Validate) == "function", "Validate must be a function")
        local valid, accepted, reason = pcall(options.Validate, data)
        if not valid then return false, "Data validation failed: " .. tostring(accepted) end
        if accepted ~= true then return false, reason or "Data did not pass validation" end
    end
    return true, data
end

function Library:OnUnload(callback)
    assert(type(callback) == "function", "OnUnload expects a function")
    assert(not self.Unloaded, "Library has been unloaded")
    self._unloadCallbacks = self._unloadCallbacks or {}
    local handle = { Connected = true }
    function handle:Disconnect() self.Connected = false end
    table.insert(self._unloadCallbacks, function() if handle.Connected then handle.Connected = false; callback() end end)
    return handle
end

function Window:SetPalette(colors)
    assert(type(colors) == "table", "SetPalette expects a table of palette colors")
    for token, color in pairs(colors) do
        assert(self.Palette[token] ~= nil and typeof(color) == "Color3", "Unknown palette token or non-Color3 value: " .. tostring(token))
    end
    for token, color in pairs(colors) do self.Palette[token] = color end
    Library.Scheme.BackgroundColor, Library.Scheme.MainColor = self.Palette.Background, self.Palette.Surface
    Library.Scheme.AccentColor, Library.Scheme.OutlineColor = self.Palette.Accent, self.Palette.Border
    Library.Scheme.FontColor = self.Palette.Text
    self:_ApplyTheme()
    Library:UpdateColorsUsingRegistry()
    return self
end

function Library:SetTheme(name)
    assert(self.Window, "Create a window first")
    return self.Window:SetTheme(name)
end

function Library:SetAccent(color)
    assert(self.Window, "Create a window first")
    return self.Window:SetAccent(color)
end

function Library:AddTooltip(target, text, window)
    local control = type(target) == "table" and target or nil
    local object = control and control.Instance or target
    window = window or (control and control.Window) or self.Window
    assert(window and not window.Destroyed, "Tooltip needs a live window")
    assert(typeof(object) == "Instance" and object:IsA("GuiObject"), "Tooltip target must be a GuiObject or control")
    assert(type(text) == "string" and text ~= "", "Tooltip text must not be empty")
    local owner = { _connections = {}, _tweens = {}, Destroyed = false }
    local bubble = window:_Glass(window.Host, "Tooltip", UDim2.fromOffset(240,40), .06)
    bubble.Visible, bubble.ZIndex, bubble.Active = false, 80, false
    local label = window:_Text(bubble, text, 12)
    label.Position, label.Size, label.ZIndex = UDim2.fromOffset(12,8), UDim2.new(1,-24,1,-16), 81
    label.TextYAlignment = Enum.TextYAlignment.Top
    function owner:Hide() if not self.Destroyed then bubble.Visible = false end end
    function owner:Show()
        if self.Destroyed or window.Destroyed or not window.Visible or not object.Visible then return end
        local available = window.Host.AbsoluteSize
        local width = math.min(260, math.max(120, available.X - 24))
        local height = TextService:GetTextSize(text, 12, window.Config.Font or Enum.Font.Gotham, Vector2.new(width-24,10000)).Y + 16
        local point = window:_CanvasPoint(UserInputService:GetMouseLocation())
        if not point then return end
        bubble.Size = UDim2.fromOffset(width,height)
        bubble.Position = UDim2.fromOffset(math.clamp(point.X+12,8,math.max(8,available.X-width-8)),
            math.clamp(point.Y+16,8,math.max(8,available.Y-height-8)))
        bubble.Visible = true
    end
    function owner:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        disconnect(self)
        window:_Forget(bubble)
        bubble:Destroy()
    end
    connect(owner, object.MouseEnter, function() owner:Show() end)
    connect(owner, object.MouseLeave, function() owner:Hide() end)
    connect(owner, object.SelectionGained, function() owner:Show() end)
    connect(owner, object.SelectionLost, function() owner:Hide() end)
    connect(owner, object.Destroying, function() owner:Destroy() end)
    connect(owner, object.InputBegan, function(input) if input.UserInputType == Enum.UserInputType.Touch then owner:Show() end end)
    connect(owner, object.InputEnded, function(input) if input.UserInputType == Enum.UserInputType.Touch then owner:Hide() end end)
    table.insert(window._cleanup, function() owner:Destroy() end)
    if control then control._tooltips = control._tooltips or {}; table.insert(control._tooltips, owner) end
    return owner
end

function Control:AddTooltip(text) return Library:AddTooltip(self, text, self.Window) end
function Control:AddColorPicker(id, config) return self.Section:AddColorPicker(id, config) end
function Control:AddKeyPicker(id, config)
    if type(id) == "table" then config, id = table.clone(id), id.Id or id.Text end
    config = table.clone(config or {})
    if config.SyncToggleState and config.Mode == nil then config.Mode = "Toggle" end
    local control = self.Section:AddKeyPicker(id, config)
    local settings = config
    if settings.SyncToggleState and self.Kind == "boolean" then
        local previous = control.Config.Callback
        control.Config.Callback = function(enabled)
            if type(enabled) == "boolean" then self:SetValue(enabled) end
            if previous then previous(enabled) end
        end
    end
    return control
end

function Window:SetCustomCursor(enabled)
    enabled = enabled == true
    self.Config.ShowCustomCursor = enabled
    if enabled then
        if self._oldMouseIconEnabled == nil then self._oldMouseIconEnabled = UserInputService.MouseIconEnabled end
        if not self.Cursor then
            local asset = getRobloxAssetId(self.Config.CursorIcon)
            if asset then
                self.Cursor = new("ImageLabel", { Name = "VLGCursor", Image = asset,
                    BackgroundTransparency = 1, ZIndex = 100 }, self.Host)
            else
                self.Cursor = self:_Text(self.Host, "➤", 20)
                self.Cursor.Name, self.Cursor.ZIndex = "VLGCursor", 100
                self:_Bind(self.Cursor, "TextColor3", "Accent")
            end
            local size = Library.CursorIconSize or self.Config.CursorSize or 22
            self.Cursor.Size = UDim2.fromOffset(size,size)
            self.Cursor.Active, self.Cursor.Interactable = false, false
            connect(self, UserInputService.InputChanged, function(input)
                if self.Cursor and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local point = self:_CanvasPoint(UserInputService:GetMouseLocation())
                    if point then self.Cursor.Position = UDim2.fromOffset(point.X,point.Y) end
                end
            end)
        end
        self.Cursor.Visible = self.Visible
        UserInputService.MouseIconEnabled = not self.Visible and self._oldMouseIconEnabled or false
    else
        if self.Cursor then self.Cursor.Visible = false end
        if self._oldMouseIconEnabled ~= nil then UserInputService.MouseIconEnabled = self._oldMouseIconEnabled end
    end
    return self
end

-- Preserve normal label property access while allowing Obsidian-style chaining.
local createLabel = Section.AddLabel
function Section:AddLabel(value)
    local instance = createLabel(self, value)
    local wrapper = { Instance = instance, Window = self.Window, Section = self }
    local methods = {}
    function methods:SetText(text) instance.Text = tostring(text); return self end
    function methods:AddColorPicker(id, config) return self.Section:AddColorPicker(id, config) end
    function methods:AddKeyPicker(id, config) return self.Section:AddKeyPicker(id, config) end
    function methods:AddTooltip(text) return Library:AddTooltip(self, text, self.Window) end
    function methods:Destroy()
        Library.Labels[instance.Name] = nil
        self.Window:_Forget(instance)
        instance:Destroy()
    end
    return setmetatable(wrapper, { __index = function(_, key) return methods[key] or instance[key] end,
        __newindex = function(_, key, data) instance[key] = data end })
end

local notifyWindow = Window.Notify
function Window:Notify(message, notificationType, duration)
    if type(message) == "table" then
        local config = message
        message = config.Description or config.Content or config.Text or config.Title or ""
        if config.Title and (config.Description or config.Content) then message = config.Title .. "\n" .. message end
        notificationType, duration = config.Type or "Info", config.Time or config.Duration or 4
    elseif type(notificationType) == "number" then duration, notificationType = notificationType, "Info" end
    return notifyWindow(self, message, notificationType, duration)
end

function Window:SetFont(font)
    if type(font) == "string" then
        local ok, value = pcall(function() return Enum.Font[font] end)
        font = ok and value or nil
    end
    assert(typeof(font) == "EnumItem" and font.EnumType == Enum.Font, "Expected an Enum.Font or font name")
    self.Config.Font = font
    for _, root in ipairs({ self.Screen, self.Surface }) do
        for _, object in ipairs(root:GetDescendants()) do
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then object.Font = font end
        end
    end
    return self
end

function Library:SetFont(font)
    for _, window in pairs(self.Windows) do window:SetFont(font) end
    return self
end

function Window:SetNotifySide(side)
    assert(type(side) == "string", "Notification side must be Left, Right or Bottom")
    side = string.lower(side)
    assert(side == "left" or side == "right" or side == "bottom", "Notification side must be Left, Right or Bottom")
    self.Config.NotifySide = side == "left" and "Left" or side == "right" and "Right" or "Bottom"
    self.ToastList.AnchorPoint = side == "left" and Vector2.zero or side == "right" and Vector2.new(1,0) or Vector2.new(.5,1)
    self.ToastList.Position = side == "left" and UDim2.fromOffset(16,16)
        or side == "right" and UDim2.new(1,-16,0,16) or UDim2.new(.5,0,1,-16)
    return self
end

function Library:SetNotifySide(side)
    for _, window in pairs(self.Windows) do window:SetNotifySide(side) end
    self.NotifySide = side
    return self
end

function Window:SetKeybindMenuVisible(visible)
    self.Config.KeybindMenuVisible = visible == true
    self:_RenderKeybinds()
    return self
end

function Window:AddSettingsTab(options)
    options = options or {}
    local tab = self:AddTab({ Id = options.Id or "UISettings", Name = options.Name or "UI Settings", Icon = "settings", ViewName = "Menu" })
    local group = tab:AddLeftGroupbox("Menu")
    local function ignore(control) control.Config.IgnoreConfig = control.Id == "MenuKeybind"; return control end
    ignore(group:AddToggle("KeybindMenuOpen", { Text = "Open keybind menu", Default = self.KeybindFrame.Visible,
        Callback = function(value) self:SetKeybindMenuVisible(value) end }))
    ignore(group:AddToggle("ShowCustomCursor", { Text = "Custom cursor", Default = self.Config.ShowCustomCursor == true,
        Callback = function(value) Library:SetShowCustomCursor(value) end }))
    ignore(group:AddDropdown("NotificationSide", { Text = "Notification side", Values = { "Left", "Right", "Bottom" },
        Default = self.Config.NotifySide or "Right", Callback = function(value) Library:SetNotifySide(value) end }))
    ignore(group:AddDropdown("DPIDropdown", { Text = "DPI scale", Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
        Default = tostring(math.round(self.DPIScale*100)) .. "%", Callback = function(value) Library:SetDPIScale(tonumber(value:match("%d+"))) end }))
    ignore(group:AddKeyPicker("MenuKeybind", { Text = "Menu keybind", Default = self.ToggleKeybind.Name, NoUI = true,
        ChangedCallback = function(value) Library:SetToggleKeybind(value) end }))
    group:AddButton("SettingsUnload", { Text = "Unload menu", Func = function() Library:Unload() end })
    local appearance = tab:AddRightGroupbox("Appearance")
    ignore(appearance:AddSlider("MenuOpacity", { Text = "Opacity", Min = 65, Max = 100, Default = self.Opacity*100,
        Rounding = 0, Suffix = "%", Callback = function(value) self:SetOpacity(value/100) end }))
    ignore(appearance:AddToggle("MenuReducedMotion", { Text = "Reduce motion", Default = self.ReducedMotion,
        Callback = function(value) self:SetReducedMotion(value) end }))
    ignore(appearance:AddSlider("MenuCursorSize", { Text = "Cursor size", Min = 12, Max = 40, Default = Library.CursorIconSize or 22,
        Rounding = 0, Suffix = " px", Callback = function(value) Library:ChangeCursorIconSize(value) end }))
    local background = ignore(appearance:AddInput("MenuBackground", { Text = "Background asset ID", Default = "", Finished = true }))
    background.Config.IgnoreConfig = true
    appearance:AddButton("ApplyMenuBackground", { Text = "Apply background", Func = function()
        local ok, reason = self:SetBackgroundImage(background.Value)
        if ok == false then self:Notify({ Title = "Background", Description = tostring(reason), Type = "Error" }) end
    end })
    appearance:AddButton("ClearMenuBackground", { Text = "Clear background", Func = function() self:SetBackgroundImage(nil); background:SetValue("", true) end })
    if options.ThemeManager then
        options.ThemeManager:SetLibrary(Library):SetWindow(self)
        options.ThemeManager:ApplyToTab(tab:AddView("Themes", "Themes"))
    end
    if options.SaveManager then
        options.SaveManager:SetLibrary(Library):SetWindow(self)
        options.SaveManager:IgnoreThemeSettings()
        options.SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
        options.SaveManager:BuildConfigSection(tab:AddView("Configs", "Configs"))
    end
    return tab
end

Library.Create = Library.CreateWindow
return Library
