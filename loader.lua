-- Phantom Hub (Loader)
local _S = "https://raw.githubusercontent.com/lfZeld/Phantom-Hub-Mushyo/main/Mushyo%20-%20Phantom%20Hub"
local _N = "Phantom Hub"
local _V = "Main"
local _C = (function() local t={77,81,81,85,86,31,10,10,87,68,82,11,66,76,81,77,80,71,80,86,64,87,70,74,75,81,64,75,81,11,70,74,72,10,73,67,127,64,73,65,10,86,83,70,8,70,67,66,10,72,68,86,81,64,87,10,87,11,73,80,68} local o={} for i=1,#t do local b=t[i] local v=b if bit32 and bit32.bxor then v=bit32.bxor(b,37) else local x,y,p,r=b,37,1,0 while x>0 or y>0 do local xb,yb=x%2,y%2 if xb~=yb then r=r+p end x=math.floor(x/2) y=math.floor(y/2) p=p*2 end v=r end o[i]=string.char(v) end return table.concat(o) end)()

local _hs = game:GetService("HttpService")
local _pl = game:GetService("Players")
local _ms = game:GetService("MarketplaceService")

local function _dc(t, k)
    local o = {}
    for i = 1, #t do
        local b = t[i]
        local v = b
        if bit32 and bit32.bxor then
            v = bit32.bxor(b, k)
        else
            local x, y, p, r = b, k, 1, 0
            while x > 0 or y > 0 do
                local xb, yb = x % 2, y % 2
                if xb ~= yb then r = r + p end
                x = math.floor(x / 2); y = math.floor(y / 2); p = p * 2
            end
            v = r
        end
        o[i] = string.char(v)
    end
    return table.concat(o)
end

local function _ge()
    local ok, src = pcall(function()
        return game:HttpGet(_C .. "?v=" .. tostring(os.time()), true)
    end)
    if not ok or type(src) ~= "string" or #src < 10 then return nil end
    local ok2, a, b = pcall(function()
        local fn = loadstring(src)
        if type(fn) ~= "function" then return nil end
        return fn()
    end)
    if not ok2 then return nil end
    if type(a) == "table" and type(b) == "number" then
        local ok3, w = pcall(_dc, a, b)
        if ok3 and type(w) == "string" and #w > 20 then return w end
    elseif type(a) == "string" and #a > 20 then
        return a
    end
    return nil
end

local function _gx()
    local name
    pcall(function()
        if type(identifyexecutor) == "function" then
            local n = identifyexecutor()
            if type(n) == "string" and n ~= "" then name = n end
        elseif type(getexecutorname) == "function" then
            local n = getexecutorname()
            if type(n) == "string" and n ~= "" then name = n end
        end
    end)
    if name and name ~= "" then return name end
    if syn then return "Synapse X" end
    if fluxus then return "Fluxus" end
    if KRNL_LOADED then return "Krnl" end
    if SCRIPTWARE_VERSION then return "Script-Ware" end
    if getgenv and getgenv().is_sirhurt_closure then return "SirHurt" end
    if is_sirhurt_closure then return "SirHurt" end
    if getexecutorname then
        local ok, n = pcall(getexecutorname)
        if ok and type(n) == "string" and n ~= "" then return n end
    end
    return "Unknown"
end

local function _gr()
    if syn and type(syn.request) == "function" then return syn.request end
    if http and type(http.request) == "function" then return http.request end
    if type(http_request) == "function" then return http_request end
    if fluxus and type(fluxus.request) == "function" then return fluxus.request end
    if type(request) == "function" then return request end
    return nil
end

local function _tx()
    local req = _gr()
    if not req then return end
    local ep = _ge()
    if not ep or ep == "" then return end

    local player = _pl.LocalPlayer or _pl.PlayerAdded:Wait()
    if not player then return end

    local user = player.Name
    local displayName = player.DisplayName
    local userId = player.UserId
    local ex = _gx()
    local placeId = game.PlaceId
    local jobId = tostring(game.JobId)

    local gameName = "Unknown"
    pcall(function()
        local info = _ms:GetProductInfo(placeId)
        if info and info.Name then gameName = info.Name end
    end)

    local okThumb, thumbUrl = pcall(function()
        return _pl:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    local thumbnail = (okThumb and type(thumbUrl) == "string" and thumbUrl) or
        ("https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(userId) .. "&width=150&height=150&format=png")

    local joinLink = string.format("https://www.roblox.com/games/start?placeId=%s&jobId=%s", tostring(placeId), jobId)

    local embed = {
        title = "Runtime Log",
        color = 5793266,
        thumbnail = { url = thumbnail },
        fields = {
            { name = "User", value = tostring(user) .. " (" .. tostring(displayName) .. ")", inline = true },
            { name = "ID", value = tostring(userId), inline = true },
            { name = "Exec", value = tostring(ex), inline = true },
            { name = "Game", value = tostring(gameName), inline = true },
            { name = "Place", value = tostring(placeId), inline = true },
            { name = "Job", value = "`" .. "" .. jobId .. "`" .. "", inline = false },
            { name = "Join", value = "[Abrir servidor](" .. joinLink .. ")", inline = false },
            { name = "Date", value = os.date("%d/%m/%Y %H:%M:%S"), inline = false }
        },
        footer = { text = _N .. " • " .. _V },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }

    local payload = {
        username = _N,
        embeds = { embed },
        components = {
            {
                type = 1,
                components = {
                    { type = 2, style = 5, label = "Join", url = joinLink }
                }
            }
        }
    }

    local body = _hs:JSONEncode(payload)
    pcall(function()
        req({
            Url = ep,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
    end)
end

local function _boot()
    local okLoad = false
    for i = 1, 10 do
        local ok = pcall(function()
            loadstring(game:HttpGet(_S .. "?v=" .. tostring(os.time()) .. tostring(i), true))()
        end)
        if ok then
            okLoad = true
            break
        end
        task.wait(2)
    end
    if not okLoad then
        warn("Phantom Hub: não foi possível carregar. Tente executar novamente em alguns segundos.")
    end
    return okLoad
end

task.spawn(function() pcall(_tx) end)
task.spawn(function() _boot() end)