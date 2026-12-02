-- Configs are local to the supplied storage adapter. GitHub is read-only distribution.
local SaveManager = { Library = nil, Window = nil, Folder = "ExoraConfigs", SubFolder = "",
    Ignore = {}, IgnoreTheme = false, _storage = nil, _memory = {} }

local function validName(name)
    return type(name) == "string" and #name > 0 and #name <= 64 and name:match("^[%w_%-]+$") ~= nil
end

local function validFolder(folder)
    return type(folder) == "string" and #folder <= 160 and folder:match("^[%w_%-/]*$") ~= nil
        and folder:sub(1,1) ~= "/" and not folder:find("//",1,true)
end

function SaveManager:SetLibrary(library) assert(type(library) == "table", "Expected VLG"); self.Library = library; return self end
function SaveManager:SetWindow(window) self.Window = window; return self end
function SaveManager:SetFolder(folder) assert(validFolder(folder) and #folder > 0, "Use a relative folder path"); self.Folder = folder; return self end
function SaveManager:SetSubFolder(folder) assert(validFolder(folder), "Use a relative subfolder path"); self.SubFolder = folder; return self end
function SaveManager:SetIgnoreIndexes(ids) for _, id in ipairs(ids) do self.Ignore[id] = true end; return self end
function SaveManager:IgnoreThemeSettings() self.IgnoreTheme = true; return self end

function SaveManager:SetStorage(storage)
    assert(type(storage) == "table", "Storage must implement Read, Write, List and Delete")
    for _, method in ipairs({ "Read", "Write", "List", "Delete" }) do assert(type(storage[method]) == "function", "Missing storage." .. method) end
    self._storage = storage
    return self
end

function SaveManager:_Storage()
    if self._storage then return self._storage end
    -- Optional filesystem functions belong to the calling environment; no capability is added here.
    if type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function"
        and type(listfiles) == "function" and type(delfile) == "function"
        and type(isfolder) == "function" and type(makefolder) == "function" then
        self._storage = { Kind = "filesystem" }
        function self._storage:Read(path) if not isfile(path) then return nil end; return readfile(path) end
        function self._storage:Write(path, text)
            local current = ""
            for part in path:match("^(.*)/[^/]+$"):gmatch("[^/]+") do
                current = current == "" and part or current .. "/" .. part
                if not isfolder(current) then makefolder(current) end
            end
            writefile(path, text)
            return true
        end
        function self._storage:List(folder) return isfolder(folder) and listfiles(folder) or {} end
        function self._storage:Delete(path) if isfile(path) then delfile(path) end; return true end
    else
        local memory = self._memory
        self._storage = { Kind = "memory" }
        function self._storage:Read(path) return memory[path] end
        function self._storage:Write(path, text) memory[path] = text; return true end
        function self._storage:Delete(path) memory[path] = nil; return true end
        function self._storage:List(folder)
            local paths = {}
            for path in pairs(memory) do if path:sub(1,#folder+1) == folder .. "/" then table.insert(paths,path) end end
            return paths
        end
    end
    return self._storage
end

function SaveManager:GetStorageKind() return self:_Storage().Kind or "custom" end
function SaveManager:_Folder() return self.Folder .. (self.SubFolder ~= "" and "/" .. self.SubFolder or "") end
function SaveManager:_Path(name) assert(validName(name), "Use a profile name with letters, digits, _ or -"); return self:_Folder() .. "/" .. name .. ".json" end
function SaveManager:_Window()
    local window = self.Window or (self.Library and self.Library.Window)
    assert(window and not window.Destroyed, "Create a window before saving or loading")
    return window
end

function SaveManager:Save(name)
    if not validName(name) or name == "_autoload" then return false, "Use a profile name with letters, digits, _ or -" end
    local ok, result = pcall(function()
        local service = game:GetService("HttpService")
        local data = service:JSONDecode(self:_Window():ExportConfig())
        for id in pairs(data.Values) do
            if self.Ignore[id] or self:_Window().Controls[id].Config.IgnoreConfig or id:match("^ExoraTheme") or id:match("^ExoraAccent") or id:match("^ExoraConfig")
                or id:match("^ExoraReducedMotion") then data.Values[id] = nil end
        end
        local written, reason = self:_Storage():Write(self:_Path(name), service:JSONEncode(data))
        if written == false then error(reason or "Storage rejected the write") end
    end)
    return ok, ok and self:GetStorageKind() or tostring(result)
end

function SaveManager:Load(name)
    if not validName(name) or name == "_autoload" then return false, "Invalid profile name" end
    local ok, loaded, reason = pcall(function()
        local text = self:_Storage():Read(self:_Path(name))
        if text == nil then return false, "Profile not found: " .. name end
        if type(text) ~= "string" or #text > 65536 then return false, "Profile exceeds 64 KB or is not text" end
        local service = game:GetService("HttpService")
        local data = service:JSONDecode(text)
        if type(data) ~= "table" or type(data.Values) ~= "table" then return false, "Invalid profile data" end
        local window = self:_Window()
        for id in pairs(data.Values) do
            if self.Ignore[id] or (window.Controls[id] and window.Controls[id].Config.IgnoreConfig) then data.Values[id] = nil end
        end
        return window:ImportConfig(service:JSONEncode(data), { PreserveTheme = self.IgnoreTheme })
    end)
    if not ok then return false, tostring(loaded) end
    return loaded, reason
end

function SaveManager:Delete(name)
    if not validName(name) or name == "_autoload" then return false, "Invalid profile name" end
    local ok, result, reason = pcall(function() return self:_Storage():Delete(self:_Path(name)) end)
    if not ok or result == false then return false, tostring(reason or result) end
    if self:GetAutoloadConfig() == name then self:DeleteAutoLoadConfig() end
    if self.AutoloadLabel then self.AutoloadLabel:SetText("Current autoload config: " .. self:GetAutoloadConfig()) end
    return true
end

function SaveManager:RefreshConfigList()
    local ok, paths = pcall(function() return self:_Storage():List(self:_Folder()) end)
    if not ok or type(paths) ~= "table" then return {}, "Cannot read config folder: " .. tostring(paths) end
    local names, seen = {}, {}
    local prefix = self:_Folder() .. "/"
    for _, path in ipairs(paths) do
        local normalized = tostring(path):gsub("\\", "/")
        local relative = normalized:sub(1,#prefix) == prefix and normalized:sub(#prefix+1) or ""
        local name = relative:match("^([^/]+)%.json$")
        if validName(name) and name ~= "_autoload" and not seen[name] then seen[name] = true; table.insert(names,name) end
    end
    table.sort(names)
    return names
end

function SaveManager:SetAutoload(name)
    if not validName(name) or name == "_autoload" then return false, "Invalid autoload profile" end
    local ok, result = pcall(function()
        assert(self:_Storage():Read(self:_Path(name)) ~= nil, "Save the profile before selecting autoload")
        local written, reason = self:_Storage():Write(self:_Path("_autoload"), game:GetService("HttpService"):JSONEncode({ Profile = name }))
        if written == false then error(reason or "Storage rejected the write") end
    end)
    if ok and self.AutoloadLabel then self.AutoloadLabel:SetText("Current autoload config: " .. name) end
    return ok, ok and nil or tostring(result)
end
SaveManager.SaveAutoloadConfig = SaveManager.SetAutoload

function SaveManager:GetAutoloadConfig()
    local ok, data = pcall(function()
        local text = self:_Storage():Read(self:_Path("_autoload"))
        if text == nil then return nil end
        assert(type(text) == "string" and #text <= 2048, "Invalid autoload record")
        return game:GetService("HttpService"):JSONDecode(text)
    end)
    if not ok then return "none", tostring(data) end
    if type(data) == "table" and validName(data.Profile) and data.Profile ~= "_autoload" then return data.Profile end
    return "none"
end

function SaveManager:DeleteAutoLoadConfig()
    local ok, result, reason = pcall(function() return self:_Storage():Delete(self:_Path("_autoload")) end)
    if not ok or result == false then return false, tostring(reason or result) end
    if self.AutoloadLabel then self.AutoloadLabel:SetText("Current autoload config: none") end
    return true
end

function SaveManager:LoadAutoloadConfig()
    local ok, data = pcall(function()
        local text = self:_Storage():Read(self:_Path("_autoload"))
        if text == nil then return nil end
        assert(type(text) == "string" and #text <= 2048, "Invalid autoload record")
        return game:GetService("HttpService"):JSONDecode(text)
    end)
    if not ok then return false, tostring(data) end
    if data == nil then return false, "No autoload profile selected" end
    if type(data) ~= "table" or not validName(data.Profile) or data.Profile == "_autoload" then return false, "Invalid autoload record" end
    return self:Load(data.Profile)
end

function SaveManager:BuildConfigSection(tab)
    local group = tab:AddRightGroupbox("Configurations")
    local name = group:AddInput("ExoraConfigName", { Text = "Profile name", Default = "default", Finished = true })
    local list = group:AddDropdown("ExoraConfigList", { Text = "Saved profiles", Values = self:RefreshConfigList() })
    local function notify(ok, reason)
        self.Library:Notify({ Title = ok and "Configurations" or "Config error", Type = ok and "Success" or "Error",
            Description = ok and (self:GetStorageKind() == "memory" and "Saved in memory for this session" or "Done") or tostring(reason) })
    end
    local info = tab:AddLeftGroupbox("Configuration storage")
    info:AddLabel("Storage: " .. self:GetStorageKind())
    info:AddLabel(self:GetStorageKind() == "memory" and "Profiles last for this session. Connect a storage adapter for persistence."
        or "Profiles are saved using your configured storage.")
    info:AddLabel("Themes and the menu keybind stay separate from feature profiles.")
    self.AutoloadLabel = info:AddLabel("Current autoload config: " .. self:GetAutoloadConfig())
    group:AddButton("ExoraConfigSave", { Text = "Save profile", Func = function()
        local names = self:RefreshConfigList()
        if table.find(names, name.Value) then notify(false, "Profile exists; use Overwrite selected profile"); return end
        local ok, reason = self:Save(name.Value); list:SetValues(self:RefreshConfigList()); if ok then list:SetValue(name.Value, true) end; notify(ok, reason)
    end })
    group:AddButton("ExoraConfigLoad", { Text = "Load profile", Func = function() notify(self:Load(list.Value)) end })
    group:AddButton("ExoraConfigOverwrite", { Text = "Overwrite selected profile", Func = function() notify(self:Save(list.Value)) end })
    group:AddButton("ExoraConfigAutoload", { Text = "Use profile on launch", Func = function() notify(self:SetAutoload(list.Value or name.Value)) end })
    group:AddButton("ExoraConfigRefresh", { Text = "Refresh profiles", Func = function() list:SetValues(self:RefreshConfigList()) end })
    group:AddButton("ExoraConfigResetAutoload", { Text = "Reset autoload", Func = function() notify(self:DeleteAutoLoadConfig()) end })
    group:AddButton("ExoraConfigDelete", { Text = "Delete profile", Func = function()
        local ok, reason = self:Delete(list.Value or name.Value); list:SetValues(self:RefreshConfigList()); notify(ok, reason)
    end })
    name.Config.IgnoreConfig, list.Config.IgnoreConfig = true, true
    return group
end

return SaveManager
