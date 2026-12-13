local Util = require("Core.Util")

local Assets = {}
Assets.__index = Assets

function Assets.new(configuration)
    return setmetatable({
        Configuration = configuration or {},
        Root = "CosmosAssets",
        Cache = {},
        Requests = {},
        Destroyed = false,
        UseRemote = true,
    }, Assets)
end

function Assets:_EnsureFolder(path)
    if type(makefolder) ~= "function" then return false end
    local ok, exists = pcall(function()
        return type(isfolder) == "function" and isfolder(path)
    end)
    if ok and exists then return true end
    return pcall(makefolder, path)
end

function Assets:_Fetch(url)
    if type(request) == "function" then
        local ok, response = pcall(request, {
            Url = url,
            Method = "GET",
            Headers = {["User-Agent"] = "CosmosUI/1.0"},
        })
        if ok and type(response) == "table" then
            local status = tonumber(response.StatusCode or response.Status or 200)
            if status and status >= 200 and status < 300 then
                return response.Body or response.body
            end
        end
    end

    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    return ok and body or nil
end

function Assets:Download(name, url, extension)
    if self.Destroyed or not self.UseRemote then return nil end
    if self.Cache[name] then return self.Cache[name] end
    if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then return nil end

    local suffix = extension or "png"
    local folder = self.Root
    local filePath = folder .. "/" .. tostring(name) .. "." .. suffix
    self:_EnsureFolder(folder)

    local exists = false
    if type(isfile) == "function" then
        local ok, value = pcall(isfile, filePath)
        exists = ok and value == true
    end

    if not exists then
        local content = self:_Fetch(url)
        if type(content) ~= "string" or #content == 0 then return nil end
        local okWrite = pcall(writefile, filePath, content)
        if not okWrite then return nil end
    end

    local okAsset, assetId = pcall(getcustomasset, filePath)
    if okAsset and type(assetId) == "string" then
        self.Cache[name] = assetId
        return assetId
    end
    return nil
end

function Assets:LoadImage(parent, name, url, properties)
    local assetId = self:Download(name, url, "png")
    if not assetId then return nil end

    local settings = {
        BackgroundTransparency = 1,
        Image = assetId,
        ScaleType = Enum.ScaleType.Fit,
    }
    for key, value in pairs(properties or {}) do settings[key] = value end
    return Util.Create("ImageLabel", settings, parent)
end

function Assets:LoadFromCache(name, extension)
    local path = self.Root .. "/" .. tostring(name) .. "." .. (extension or "png")
    if type(isfile) ~= "function" or type(getcustomasset) ~= "function" then return nil end
    local okFile, exists = pcall(isfile, path)
    if not okFile or not exists then return nil end
    local okAsset, assetId = pcall(getcustomasset, path)
    if okAsset then self.Cache[name] = assetId return assetId end
    return nil
end

function Assets:SetRemoteEnabled(enabled)
    self.UseRemote = enabled == true
end

function Assets:ClearMemory()
    table.clear(self.Cache)
    table.clear(self.Requests)
end

function Assets:Destroy()
    self.Destroyed = true
    self:ClearMemory()
end

return Assets
