-- Run in a client Lua/Luau runtime that provides Roblox API, HTTP and a compiler.
local repository = "https://raw.githubusercontent.com/kozlodergit/mylibend/main/"
local compiler = loadstring
assert(type(compiler) == "function", "This runtime needs a Luau compiler")
local function httpGet(url)
    return game:HttpGet(url, true)
end

local downloaded, source = pcall(httpGet, repository .. "Library.lua")
assert(downloaded, "VLG download failed: " .. tostring(source))
assert(type(source) == "string" and #source > 0 and #source <= 2_000_000, "Invalid VLG response size")
assert(not source:match("^%s*<[!%a]"), "Expected the Raw Lua file, received HTML")
local compiled, chunk, reason = pcall(compiler, source, "@VLG/Library.lua")
assert(compiled and type(chunk) == "function", tostring(reason or chunk))
local executed, Library = pcall(chunk)
assert(executed and type(Library) == "table", tostring(Library))
Library:SetRuntime({ Compiler = compiler, HttpGet = httpGet })

local window = Library:CreateWindow({ Id = "VLGScript", Title = "Моё меню" })
local group = window:AddTab("Главная"):AddLeftGroupbox("Функции")
group:AddToggle("Enabled", {
    Text = "Включить функцию", Default = false,
    Callback = function(enabled) print("Enabled:", enabled) end,
})
group:AddSlider("Strength", {
    Text = "Значение", Min = 0, Max = 100, Default = 50,
    Callback = function(value) print("Strength:", value) end,
})
group:AddButton("TestNotification", {
    Text = "Проверить уведомление",
    Callback = function() window:Notify("Скрипт подключён", "Success", 3) end,
})

-- Optional addons use the same runtime adapters:
-- local ok, themes = Library:LoadModule(repository .. "addons/ThemeManager.lua")
-- assert(ok, themes)
-- themes:SetLibrary(Library):SetWindow(window)
-- themes:ApplyToTab(window:AddTab("Темы"))
