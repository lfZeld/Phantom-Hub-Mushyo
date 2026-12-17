-- Phantom Hub
-- Carrega o script automaticamente.
local link = "https://raw.githubusercontent.com/lfZeld/Phantom-Hub-Mushyo/main/Mushyo%20-%20Phantom%20Hub"

task.spawn(function()
    local carregou = false
    for tentativa = 1, 10 do
        local ok = pcall(function()
            loadstring(game:HttpGet(link .. "?v=" .. tostring(os.time()) .. tostring(tentativa), true))()
        end)
        if ok then
            carregou = true
            break
        end
        task.wait(2)
    end
    if not carregou then
        warn("Phantom Hub: não foi possível carregar. Tente executar novamente em alguns segundos.")
    end
end)
