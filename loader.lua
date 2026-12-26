-- Phantom Hub (Loader)
-- Resolve the current Git commit to avoid stale branch responses.
local HttpService = game:GetService("HttpService")
local repo = "lfZeld/Phantom-Hub-Mushyo"
local raw = "https://raw.githubusercontent.com/" .. repo .. "/"
local file = "/Mushyo%20-%20Phantom%20Hub"
local fallback = "9951334dacab035dc1da63faf696a144df1eb503"

local function nonce()
    return HttpService:GenerateGUID(false)
end

local function resolveHead()
    local ok, data = pcall(function()
        local response = game:HttpGet("https://api.github.com/repos/" .. repo .. "/git/ref/heads/main?v=" .. nonce(), true)
        return HttpService:JSONDecode(response)
    end)
    if ok and type(data) == "table" and type(data.object) == "table" then
        local sha = data.object.sha
        if type(sha) == "string" and #sha == 40 and sha:match("^[0-9a-fA-F]+$") then
            return sha
        end
    end
    return nil
end

-- Fast path: fetch the current branch directly; query the Git API only on failure.
local lastError
local resolved
for attempt = 1, 6 do
    local ref
    if attempt<=2 then
        ref="main"
    elseif attempt==3 then
        resolved=resolveHead()
        ref=resolved or fallback
    else
        ref=fallback
    end
    local link = raw .. ref .. file
    local ok, chunk = pcall(function()
        local source = game:HttpGet(link .. "?v=" .. nonce(), true)
        local run, err = loadstring(source)
        if not run then error(err or "invalid source") end
        return run
    end)
    if ok then
        local ran, err = pcall(chunk)
        if not ran then warn("[Phantom Hub] Falha de inicializacao: " .. tostring(err)) end
        return
    end
    lastError = chunk
    if attempt<6 then task.wait(.4) end
end
warn("[Phantom Hub] Nao foi possivel carregar: " .. tostring(lastError))
