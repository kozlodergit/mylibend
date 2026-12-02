-- JSON data from the same GitHub repository; fetched data is never executed.
local RemoteData = { Library = nil, Repository = nil }

function RemoteData:SetLibrary(library)
    assert(type(library) == "table" and type(library.LoadData) == "function", "RemoteData needs VLG 1.6+")
    self.Library = library
    return self
end

function RemoteData:SetRepository(repository)
    assert(type(repository) == "string" and repository:match("^https://raw%.githubusercontent%.com/[^/]+/[^/]+/.+/$"),
        "Use the raw GitHub repository URL, including branch or commit and a trailing /")
    assert(not repository:find("[?#%s]"), "Invalid repository URL")
    self.Repository = repository
    return self
end

function RemoteData:Get(path, options)
    assert(self.Library and self.Repository, "SetLibrary and SetRepository before Get")
    assert(type(path) == "string" and path:match("^[%w_%-/%.]+%.json$")
        and not path:find("..",1,true) and path:sub(1,1) ~= "/", "Expected a relative .json file path")
    return self.Library:LoadData(self.Repository .. path, options)
end

function RemoteData.ValidateMenu(data)
    if type(data) ~= "table" or data.SchemaVersion ~= 1 then return false, "Expected menu SchemaVersion 1" end
    if type(data.Title) ~= "string" or #data.Title == 0 or #data.Title > 80 then return false, "Invalid menu title" end
    if type(data.Message) ~= "string" or #data.Message > 1000 then return false, "Invalid menu message" end
    if type(data.Accent) ~= "string" or not data.Accent:match("^%x%x%x%x%x%x$") then return false, "Accent needs six hex digits" end
    if type(data.Choices) ~= "table" or #data.Choices == 0 or #data.Choices > 50 then return false, "Expected 1–50 choices" end
    local seen = {}
    for _, choice in ipairs(data.Choices) do
        if type(choice) ~= "string" or #choice == 0 or #choice > 80 or seen[choice] then return false, "Invalid or duplicate choice" end
        seen[choice] = true
    end
    return true
end

return RemoteData
