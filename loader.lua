-- Phantom Hub - loader FIXO (sempre carrega a versao mais recente da main)
-- Nao precisa trocar este link nunca: ele busca a principal atualizada.
local url = "https://raw.githubusercontent.com/lfZeld/Phantom-Hub-Mushyo/main/Mushyo%20-%20Phantom%20Hub"
task.spawn(function()
    local ok, err
    for tentativa = 1, 10 do
        ok, err = pcall(function() loadstring(game:HttpGet(url, true))() end)
        if ok then break end
        task.wait(2)
    end
    if not ok then warn("[Phantom Hub] nao conseguiu carregar apos 10 tentativas: ", err) end
end)
