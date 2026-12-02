-- Use default.project.json with Rojo, or copy the named ModuleScripts manually.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("VLGPackage", 15)
assert(root, "Install VLGPackage in ReplicatedStorage first; see README.md")
local package = {
    Library = require(root:WaitForChild("Library")),
    ThemeManager = require(root.addons.ThemeManager),
    SaveManager = require(root.addons.SaveManager),
    RemoteData = require(root.addons.RemoteData),
}
package.ThemeManager:SetLibrary(package.Library)
package.SaveManager:SetLibrary(package.Library)
package.RemoteData:SetLibrary(package.Library)
-- For a game you develop, fetch GitHub JSON on your server and send validated data
-- through your own RemoteFunction. Pass that function to Library:SetHttpTransport().
require(root.Example)(package, { LoadRemote = false })
