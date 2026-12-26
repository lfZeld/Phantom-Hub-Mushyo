-- Phantom Hub (Loader)
-- Resolve the current Git commit to avoid stale branch responses.
local HttpService = game:GetService("HttpService")
local repo = "lfZeld/Phantom-Hub-Mushyo"
local raw = "https://raw.githubusercontent.com/" .. repo .. "/"
local file = "/Mushyo%20-%20Phantom%20Hub"
local fallback = "5cf1af5d005c9794cf4f8d72011b3315e70b0d54"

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

local head = resolveHead()
local refs = {}
local seen = {}
local function addRef(ref)
    if ref and not seen[ref] then
        seen[ref] = true
        table.insert(refs, ref)
    end
end
addRef(head)
addRef(fallback)
addRef("main")

local lastError
for attempt = 1, 10 do
    local index = math.min(math.floor((attempt - 1) / 3) + 1, #refs)
    local link = raw .. refs[index] .. file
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
    task.wait(1)
end
warn("[Phantom Hub] Nao foi possivel carregar: " .. tostring(lastError))
