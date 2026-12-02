-- VLG theme editor. Storage is supplied by SaveManager or an application adapter.
local ThemeManager = { Library = nil, Window = nil, DefaultTheme = "Dark", Folder = "ExoraConfigs",
    Themes = { Dark = { Base = "Dark" }, Light = { Base = "Light" } }, _ui = {}, _memory = {} }
local tokens = { Background = true, Surface = true, Input = true, Border = true,
    Text = true, Muted = true, Accent = true, OnAccent = true }
local fields = { {"BackgroundColor","Background","Background color"}, {"MainColor","Surface","Main color"},
    {"AccentColor","Accent","Accent color"}, {"OutlineColor","Border","Outline color"}, {"FontColor","Text","Font color"} }
local function validName(name)
    return type(name) == "string" and #name > 0 and #name <= 64 and name:match("^[%w_%- ]+$") ~= nil and name:find("%S") ~= nil
end
local function fontValue(name)
    local ok, value = pcall(function() return Enum.Font[name] end)
    return ok and value or nil
end
function ThemeManager:SetLibrary(library)
    assert(type(library) == "table" and type(library.CreateWindow) == "function", "Expected VLG")
    self.Library = library; return self
end
function ThemeManager:SetWindow(window) self.Window = window; return self end
function ThemeManager:SetFolder(folder)
    assert(type(folder) == "string" and #folder > 0 and #folder <= 160 and folder:match("^[%w_%-/]+$")
        and folder:sub(1,1) ~= "/" and not folder:find("//",1,true), "Use a relative folder path")
    self.Folder = folder; return self
end
function ThemeManager:SetStorage(storage)
    for _, method in ipairs({"Read","Write","List","Delete"}) do assert(type(storage[method]) == "function", "Missing storage."..method) end
    self._storage = storage; return self
end
function ThemeManager:_Storage()
    if self._storage then return self._storage end
    local memory = self._memory
    self._storage = { Kind = "memory", Read = function(_,p) return memory[p] end,
        Write = function(_,p,t) memory[p]=t; return true end, Delete = function(_,p) memory[p]=nil; return true end,
        List = function(_,folder) local list={} for p in pairs(memory) do if p:sub(1,#folder+1)==folder.."/" then table.insert(list,p) end end return list end }
    return self._storage
end
function ThemeManager:_Window()
    local w = self.Window or (self.Library and self.Library.Window)
    assert(w and not w.Destroyed, "Create a window before using ThemeManager"); return w
end
function ThemeManager:_Path(name)
    assert(validName(name), "Use a theme name with letters, digits, spaces, _ or -")
    return self.Folder .. "/themes/" .. name .. ".json"
end
function ThemeManager:RegisterTheme(name, theme)
    assert(validName(name), "Invalid theme name")
    assert(type(theme) == "table" and (theme.Base == "Dark" or theme.Base == "Light"), "Theme Base must be Dark or Light")
    local colors = {}
    for token,value in pairs(theme.Colors or {}) do
        assert(tokens[token], "Unknown palette token: "..tostring(token))
        if typeof(value)=="Color3" then value=value:ToHex() end
        assert(type(value)=="string" and value:match("^%x%x%x%x%x%x$"), "Use six hex digits for "..token)
        colors[token]=value
    end
    assert(theme.Font == nil or (type(theme.Font)=="string" and fontValue(theme.Font)), "Invalid theme font")
    self.Themes[name]={Base=theme.Base, Colors=colors, Font=theme.Font}; return self
end
function ThemeManager:_Sync()
    local w=self:_Window()
    for _,ui in ipairs(self._ui) do
        if not ui.Theme.Destroyed then
            if self.CurrentTheme and table.find(ui.Theme.Config.Options,self.CurrentTheme) then ui.Theme:SetValue(self.CurrentTheme,true) end
            for _,field in ipairs(fields) do ui.Colors[field[1]]:SetValue(w.Palette[field[2]],true) end
            ui.Font:SetValue((w.Config.Font or Enum.Font.Gotham).Name,true)
            ui.ReducedMotion:SetValue(w.ReducedMotion,true)
        end
    end
end
function ThemeManager:ApplyTheme(name)
    local theme=self.Themes[name]
    if not theme or self._customNames and self._customNames[name] then
        local data,reason=self:GetCustomTheme(name)
        if not data then return false,reason end
        local valid,err=pcall(function() self:RegisterTheme(name,data) end)
        if not valid then return false,tostring(err) end
        self._customNames=self._customNames or {}; self._customNames[name]=true
        theme=self.Themes[name]
    end
    local w=self:_Window()
    w:SetTheme(theme.Base)
    local colors={} for token,value in pairs(theme.Colors or {}) do colors[token]=Color3.fromHex(value) end
    w:SetPalette(colors)
    if theme.Font then w:SetFont(theme.Font) end
    self.CurrentTheme=name; self:_Sync(); return true
end
function ThemeManager:SetDefaultTheme(theme)
    if type(theme)=="table" then
        local colors={}
        for _,field in ipairs(fields) do
            local value=theme[field[1]]
            if typeof(value)=="Color3" then value=value:ToHex() end
            if type(value)=="string" then colors[field[2]]=value:gsub("^#", "") end
        end
        local font=typeof(theme.FontFace)=="EnumItem" and theme.FontFace.Name or theme.FontFace
        self:RegisterTheme("Default",{Base="Dark",Colors=colors,Font=font})
        theme="Default"
    end
    assert(self.Themes[theme], "Register the theme first"); self.DefaultTheme=theme; self._defaultConfigured=true; return self
end
function ThemeManager:GetThemes()
    local names={} for name in pairs(self.Themes) do table.insert(names,name) end table.sort(names); return names
end
function ThemeManager:ExportTheme()
    local w=self:_Window(); local colors={}
    for token in pairs(tokens) do colors[token]=w.Palette[token]:ToHex() end
    return game:GetService("HttpService"):JSONEncode({SchemaVersion=1,Base=w.Theme,Colors=colors,Font=(w.Config.Font or Enum.Font.Gotham).Name})
end
function ThemeManager:ImportTheme(name,json)
    if type(json)~="string" or #json>16384 then return false,"Theme must be JSON up to 16 KB" end
    local ok,data=pcall(function() return game:GetService("HttpService"):JSONDecode(json) end)
    if not ok or type(data)~="table" or data.SchemaVersion~=1 then return false,"Invalid theme JSON" end
    local valid,err=pcall(function() self:RegisterTheme(name,data) end)
    if not valid then return false,tostring(err) end
    return self:ApplyTheme(name)
end
function ThemeManager:GetCustomTheme(name)
    if not validName(name) then return nil,"Select a theme" end
    local ok,data=pcall(function()
        local text=self:_Storage():Read(self:_Path(name))
        assert(type(text)=="string" and #text<=16384,"Theme missing or exceeds 16 KB")
        local decoded=game:GetService("HttpService"):JSONDecode(text)
        assert(type(decoded)=="table" and decoded.SchemaVersion==1,"Invalid theme data")
        return decoded
    end)
    if not ok then return nil,tostring(data) end
    return data
end
function ThemeManager:SaveCustomTheme(name)
    if not validName(name) or name=="_default" then return false,"Use a valid custom theme name" end
    -- Built-ins cannot be overwritten; saved custom themes can.
    if self.Themes[name] and not (self._customNames and self._customNames[name]) then return false,"Choose a name different from a built-in theme" end
    local ok,err=pcall(function()
        local written,reason=self:_Storage():Write(self:_Path(name),self:ExportTheme())
        if written==false then error(reason or "Storage rejected the write") end
    end)
    if ok then self._customNames=self._customNames or {}; self._customNames[name]=true; self.Themes[name]=nil end
    return ok,ok and nil or tostring(err)
end
function ThemeManager:ReloadCustomThemes()
    local ok,paths=pcall(function() return self:_Storage():List(self.Folder.."/themes") end)
    if not ok or type(paths)~="table" then return {},"Cannot list themes" end
    local names,seen={},{}
    self._customNames=self._customNames or {}
    local prefix=self.Folder.."/themes/"
    for _,path in ipairs(paths) do
        local normalized=tostring(path):gsub("\\","/")
        local relative=normalized:sub(1,#prefix)==prefix and normalized:sub(#prefix+1) or ""
        local name=relative:match("^([^/]+)%.json$")
        if validName(name) and name~="_default" and not seen[name] then
            seen[name]=true; self._customNames[name]=true; table.insert(names,name)
        end
    end
    table.sort(names); return names
end
function ThemeManager:Delete(name)
    if not validName(name) then return false,"Select a custom theme" end
    local exists=self:GetCustomTheme(name); if not exists then return false,"Theme not found" end
    local ok,result,reason=pcall(function() return self:_Storage():Delete(self:_Path(name)) end)
    if not ok or result==false then return false,tostring(reason or result) end
    if self._customNames and self._customNames[name] then self.Themes[name]=nil; self._customNames[name]=nil end
    return true
end
function ThemeManager:SaveDefault(name)
    if not self.Themes[name] then local ok,err=self:GetCustomTheme(name); if not ok then return false,err end end
    local ok,result,reason=pcall(function() return self:_Storage():Write(self.Folder.."/themes/default.txt",name) end)
    return ok and result~=false,not ok and tostring(result) or reason
end
function ThemeManager:ResetDefault()
    local ok,result,reason=pcall(function() return self:_Storage():Delete(self.Folder.."/themes/default.txt") end)
    return ok and result~=false,not ok and tostring(result) or reason
end
function ThemeManager:LoadDefault()
    local ok,name=pcall(function() return self:_Storage():Read(self.Folder.."/themes/default.txt") end)
    if not ok then return false,tostring(name) end
    if name==nil and not self._defaultConfigured then self:_Sync(); return true end
    return self:ApplyTheme(name or self.DefaultTheme)
end
function ThemeManager:ApplyToGroupbox(group)
    local w=self:_Window(); local index=#self._ui+1
    local function id(name) return index==1 and name or name..tostring(index) end
    local function add(control) control.Config.IgnoreConfig=true; return control end
    local function notify(ok,reason) self.Library:Notify({Title=ok and "Themes" or "Theme error",Type=ok and "Success" or "Error",Description=ok and "Done" or tostring(reason)}) end
    local ui={Colors={}}
    ui.Theme=add(group:AddDropdown(id("ThemeManager_ThemeList"),{Text="Theme",Values=self:GetThemes(),Default=self.CurrentTheme or w.Theme,
        Callback=function(name) notify(self:ApplyTheme(name)) end}))
    for _,field in ipairs(fields) do
        ui.Colors[field[1]]=add(group:AddColorPicker(id(field[1]),{Text=field[3],Default=w.Palette[field[2]],
            Callback=function(color) w:SetPalette({[field[2]]=color}) end}))
    end
    ui.Font=add(group:AddDropdown(id("FontFace"),{Text="Font",Values={"BuilderSans","Code","Fantasy","Gotham","Jura","Roboto","RobotoMono","SourceSans"},
        Default=(w.Config.Font or Enum.Font.Gotham).Name,Callback=function(name) w:SetFont(name) end}))
    ui.ReducedMotion=add(group:AddToggle(id("ExoraReducedMotion"),{Text="Reduce motion",Default=w.ReducedMotion,Callback=function(v) w:SetReducedMotion(v) end}))
    table.insert(self._ui,ui)
    group:AddButton(id("ThemeSetDefault"),{Text="Use selected theme on launch",Func=function() notify(self:SaveDefault(ui.Theme.Value)) end})
    self:LoadDefault()
    return group
end
function ThemeManager:ApplyToTab(tab)
    local group=self:ApplyToGroupbox(tab:AddLeftGroupbox("Theme editor"))
    local custom=tab:AddRightGroupbox("Custom themes")
    local function notify(ok,reason) self.Library:Notify({Title=ok and "Themes" or "Theme error",Type=ok and "Success" or "Error",Description=ok and "Done" or tostring(reason)}) end
    local name=custom:AddInput("ThemeManager_CustomThemeName",{Text="Theme name",Default="My theme",Finished=true})
    local list=custom:AddDropdown("ThemeManager_CustomThemeList",{Text="Saved themes",Values=self:ReloadCustomThemes()})
    name.Config.IgnoreConfig,list.Config.IgnoreConfig=true,true
    local function refresh(selected) list:SetValues(self:ReloadCustomThemes()); if selected then list:SetValue(selected,true) end end
    custom:AddLabel("Storage: "..(self:_Storage().Kind or "custom"))
    custom:AddButton("ThemeCreate",{Text="Create theme",Func=function()
        if table.find(self:ReloadCustomThemes(),name.Value) then notify(false,"Theme exists; use Overwrite selected theme"); return end
        local ok,err=self:SaveCustomTheme(name.Value); refresh(ok and name.Value); notify(ok,err)
    end})
    custom:AddButton("ThemeLoad",{Text="Load theme",Func=function() notify(self:ApplyTheme(list.Value)) end})
    custom:AddButton("ThemeOverwrite",{Text="Overwrite selected theme",Func=function() local ok,err=self:SaveCustomTheme(list.Value); refresh(list.Value); notify(ok,err) end})
    custom:AddButton("ThemeDelete",{Text="Delete theme",Func=function() local ok,err=self:Delete(list.Value); refresh(); notify(ok,err) end})
    custom:AddButton("ThemeRefresh",{Text="Refresh themes",Func=function() refresh() end})
    custom:AddButton("ThemeCustomDefault",{Text="Use custom theme on launch",Func=function() notify(self:SaveDefault(list.Value)) end})
    custom:AddButton("ThemeResetDefault",{Text="Reset default theme",Func=function() notify(self:ResetDefault()) end})
    return group
end

-- Palette values from the supplied Obsidian ThemeManager (MIT, deividcomsono).
local presets={
    {"Default","ffffff","191919","7d55ff","0f0f0f","282828"},
    {"BBot","ffffff","1e1e1e","7e48a3","232323","141414"},
    {"Fatality","ffffff","1e1842","c50754","191335","3c355d"},
    {"Jester","ffffff","242424","db4467","1c1c1c","373737"},
    {"Mint","ffffff","242424","3db488","1c1c1c","373737"},
    {"Tokyo Night","ffffff","191925","6759b3","16161f","323232"},
    {"Ubuntu","ffffff","3e3e3e","e2581e","323232","191919"},
    {"Quartz","ffffff","232330","426e87","1d1b26","27232f"},
    {"Nord","eceff4","3b4252","88c0d0","2e3440","4c566a"},
    {"Dracula","f8f8f2","44475a","ff79c6","282a36","6272a4"},
    {"Monokai","f8f8f2","272822","f92672","1e1f1c","49483e"},
    {"Gruvbox","ebdbb2","3c3836","fb4934","282828","504945"},
    {"Solarized","839496","073642","cb4b16","002b36","586e75"},
    {"Catppuccin","d9e0ee","302d41","f5c2e7","1e1e2e","575268"},
    {"One Dark","abb2bf","282c34","c678dd","21252b","5c6370"},
    {"Cyberpunk","f9f9f9","262335","00ff9f","1a1a2e","413c5e"},
    {"Oceanic Next","d8dee9","1b2b34","6699cc","16232a","343d46"},
    {"Material","eeffff","212121","82aaff","151515","424242"},
}
for _,p in ipairs(presets) do
    ThemeManager:RegisterTheme(p[1],{Base="Dark",Colors={Text=p[2],Surface=p[3],Input=p[3],Accent=p[4],Background=p[5],Border=p[6]}})
end
return ThemeManager
