-- Returns a reusable demo builder. Importing the library itself creates no window.
return function(package, options)
    options = options or {}
    local Library = package.Library
    assert(Library and Library.Version, "Expected a package with Library")
    local data = { Title = "VLG", Message = "Local demo. Set Repository to load data/menu.json from GitHub.",
        Accent = "46AEFF", Choices = { "Default", "Quiet", "Compact" } }
    local remoteError
    if package.RemoteData and package.Repository and options.LoadRemote ~= false then
        local ok, result = package.RemoteData:Get("data/menu.json", { Validate = package.RemoteData.ValidateMenu })
        if ok then data = result else remoteError = result end
    end
    local window = Library:CreateWindow({ Id = "VLG", Title = data.Title, Theme = "Dark",
        Size = Vector2.new(860,640), Opacity = .88, ReducedMotion = options.ReducedMotion,
        Animations = { ButtonClick = true, TabTransition = true } })
    window:SetAccent(Color3.fromHex(data.Accent))
    local main = window:AddTab({ Name = "Main", Icon = "overview" })
    local controls = main:AddLeftGroupbox("Your controls")
    local enabled = controls:AddToggle("Enabled", { Text = "Enable feature", Default = false,
        Tooltip = "Replace this callback with your own application function.",
        Callback = options.OnToggle or function(value) print("[VLG] Enabled:", value) end })
    controls:AddSlider("Strength", { Text = "Strength", Min = 0, Max = 100, Default = 50,
        Rounding = 0, Suffix = "%", Callback = options.OnStrength or function(value) print("[VLG] Strength:",value) end })
    local choices = controls:AddDropdown("Preset", { Text = "Preset", Values = data.Choices, Default = 1 })
    controls:AddInput("DisplayName", { Text = "Display name", Default = "My menu", Finished = true })
    controls:AddButton({ Text = "Run your function", Func = options.OnRun or function()
        Library:Notify({ Title = "VLG", Description = "Button callback executed", Type = "Success", Time = 3 })
    end })
    local info = main:AddRightGroupbox("GitHub data")
    local message = info:AddLabel(data.Message)
    info:AddButton("ReloadRemoteData", { Text = "Reload GitHub data", Disabled = package.Repository == nil,
        Func = function()
            local ok, result = package.RemoteData:Get("data/menu.json", { Force = true, Validate = package.RemoteData.ValidateMenu })
            if not ok then Library:Notify({ Title = "Download failed", Description = tostring(result), Type = "Error" }); return end
            message:SetText(result.Message)
            choices:SetValues(result.Choices)
            window:SetAccent(Color3.fromHex(result.Accent))
            Library:Notify("Data refreshed from GitHub", 3)
        end })
    local actions = main:AddRightGroupbox("2D / 3D")
    actions:AddButton("PinFacePlayer", { Text = "Pin here and face player", Func = function() window:Pin({ Mode = "FacePlayer" }) end })
    actions:AddButton("Unpin", { Text = "Return to 2D", Func = function() window:Unpin() end })
    local other = window:AddTab({ Name = "Controls", Icon = "settings" })
    local tabbox = other:AddLeftTabbox("Grouped controls")
    tabbox:AddTab("General"):AddToggle("Compact", { Text = "Compact option", Default = false })
    tabbox:AddTab("Advanced"):AddInput("Notes", { Text = "Notes", Default = "" })
    local shortcuts = other:AddRightGroupbox("Shortcuts")
    shortcuts:AddLabel("Press F6 to show a notification.")
    shortcuts:AddKeyPicker("NotifyKey", { Text = "Notification", Default = "F6", Mode = "Press",
        Callback = function() Library:Notify("VLG shortcut", 2) end })
    -- Share the same storage adapter; themes and profiles use separate paths.
    if package.ThemeManager and package.SaveManager then package.ThemeManager:SetStorage(package.SaveManager:_Storage()) end
    local settings = window:AddSettingsTab({ ThemeManager = package.ThemeManager, SaveManager = package.SaveManager })
    if package.SaveManager then
        package.SaveManager:SetWindow(window)
        package.SaveManager:SetIgnoreIndexes({ "DisplayName", "Notes" })
        package.SaveManager:LoadAutoloadConfig()
    end
    if remoteError then Library:Notify({ Title = "Using local demo data", Description = tostring(remoteError), Type = "Warning", Time = 6 }) end
    return window, { Enabled = enabled, Choices = choices, Message = message, Tabbox = tabbox, Settings = settings }
end
