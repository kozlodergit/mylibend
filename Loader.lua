-- Optional GitHub bootstrap. Library.lua also works on its own.
-- Usage: local package = loadstring(game:HttpGet(repo .. "Loader.lua"))()({ Repository = repo })
return function(config)
    assert(type(config) == "table", "Loader expects { Repository = rawGitHubBaseUrl }")
    local repository = config.Repository
    assert(type(repository) == "string" and repository:match("^https://raw%.githubusercontent%.com/[^/]+/[^/]+/.+/"),
        "Repository must be an HTTPS raw.githubusercontent.com URL ending in /")
    assert(repository:sub(-1) == "/" and not repository:find("[?#%s]"), "Use a raw repository URL ending in /")
    local compiler = config.Compiler or loadstring
    assert(type(compiler) == "function", "Runtime has no compiler; use the Studio ModuleScript installation")
    local get = config.HttpGet or function(url) return game:HttpGet(url, true) end
    assert(type(get) == "function", "HttpGet must return response text or raise an error")
    local loaded = {}
    local function module(path)
        if loaded[path] ~= nil then return loaded[path] end
        local ok, source = pcall(get, repository .. path)
        assert(ok, "[VLG] Download failed for " .. path .. ": " .. tostring(source))
        assert(type(source) == "string" and #source > 0 and #source <= 2_000_000, "[VLG] Invalid response size: " .. path)
        assert(not source:match("^%s*<[!%a]"), "[VLG] Received HTML instead of Lua: " .. path)
        local compiled, chunk, compileError = pcall(compiler, source, "@VLG/" .. path)
        assert(compiled and type(chunk) == "function", "[VLG] Compile failed for " .. path .. ": " .. tostring(compileError or chunk))
        local executed, value = pcall(chunk)
        assert(executed, "[VLG] Module failed: " .. path .. ": " .. tostring(value))
        assert(type(value) == "table", "[VLG] Module must return a table: " .. path)
        loaded[path] = value
        return value
    end
    local package = { Repository = repository, Library = module("Library.lua") }
    if config.Addons ~= false then
        package.ThemeManager = module("addons/ThemeManager.lua")
        package.SaveManager = module("addons/SaveManager.lua")
        package.RemoteData = module("addons/RemoteData.lua")
        package.ThemeManager:SetLibrary(package.Library)
        package.SaveManager:SetLibrary(package.Library)
        package.RemoteData:SetLibrary(package.Library)
        package.RemoteData:SetRepository(repository)
    end
    if package.Library.SetRuntime then
        package.Library:SetRuntime({ Compiler = compiler, HttpGet = get })
    elseif package.Library.SetHttpTransport then
        package.Library:SetHttpTransport(get)
    end
    return package
end
