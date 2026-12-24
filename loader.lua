-- Phantom Monitor: registro voluntario, sem envio automatico.
local function mostrarMonitor()
    local jogador = game:GetService("Players").LocalPlayer
    if not jogador then return end
    local pg = jogador:WaitForChild("PlayerGui", 10)
    if not pg or pg:FindFirstChild("PhantomMonitorConsent") then return end
    local http = game:GetService("HttpService")
    local gui = Instance.new("ScreenGui")
    gui.Name = "PhantomMonitorConsent"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 100
    gui.Parent = pg
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromScale(0.5, 0.5)
    f.Size = UDim2.new(0.92, 0, 0, 320)
    f.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
    f.Parent = gui
    local max = Instance.new("UISizeConstraint", f)
    max.MaxSize = Vector2.new(390, 320)
    local corner = Instance.new("UICorner", f)
    corner.CornerRadius = UDim.new(0, 12)
    local function label(text, y, h, size)
        local l = Instance.new("TextLabel")
        l.Position = UDim2.new(0, 16, 0, y)
        l.Size = UDim2.new(1, -32, 0, h)
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextWrapped = true
        l.TextSize = size
        l.TextColor3 = Color3.fromRGB(238,238,240)
        l.Font = Enum.Font.Gotham
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = f
        return l
    end
    local function button(text, x, y, w, h, color)
        local b = Instance.new("TextButton")
        b.Position = UDim2.new(x, 8, 0, y)
        b.Size = UDim2.new(w, -16, 0, h)
        b.Text = text
        b.TextSize = 13
        b.Font = Enum.Font.GothamSemibold
        b.TextColor3 = Color3.fromRGB(255,255,255)
        b.BackgroundColor3 = color
        b.Parent = f
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end
    label("Phantom Monitor | Registro opcional", 10, 36, 17)
    label("Enviar para Discord Cafofo, canal #detect (administrador e amiga): nickname, ID, versao Loader e horario do registro. A identidade nao sera verificada.", 48, 70, 13)
    label("Usuario: " .. jogador.Name .. " | ID: " .. tostring(jogador.UserId), 119, 34, 12)
    local input = Instance.new("TextBox")
    input.Position = UDim2.new(0, 16, 0, 158)
    input.Size = UDim2.new(1, -32, 0, 35)
    input.BackgroundColor3 = Color3.fromRGB(34,34,42)
    input.TextColor3 = Color3.new(1,1,1)
    input.PlaceholderText = "Codigo de convite"
    input.Text = ""
    input.TextSize = 14
    input.ClearTextOnFocus = false
    input.Parent = f
    Instance.new("UICorner", input)
    local adulto, enviando = false, false
    local check = button("[ ] Tenho 18 anos ou mais", 0, 200, 1, 34, Color3.fromRGB(44,44,55))
    check.Activated:Connect(function()
        if enviando then return end
        adulto = not adulto
        check.Text = (adulto and "[x]" or "[ ]") .. " Tenho 18 anos ou mais"
    end)
    local status = label("Nada sera enviado sem sua escolha.", 236, 30, 12)
    local nao = button("Agora nao", 0, 274, 0.5, 36, Color3.fromRGB(44,44,55))
    local sim = button("Enviar registro", 0.5, 274, 0.5, 36, Color3.fromRGB(111,71,180))
    nao.Activated:Connect(function() if not enviando then gui:Destroy() end end)
    sim.Activated:Connect(function()
        if enviando then return end
        if not adulto then status.Text = "Disponivel apenas para testadores adultos."; return end
        local code = input.Text:match("^%s*(.-)%s*$")
        if not code or not code:match("^PH%-%x+$") or #code ~= 27 then
            status.Text = "Informe um codigo de convite valido."; return
        end
        local req = (syn and syn.request) or http_request or request
        if type(req) ~= "function" then status.Text = "Envio indisponivel neste ambiente."; return end
        enviando = true
        input.TextEditable = false
        sim.Text = "Enviando..."
        local ok, res = pcall(function()
            return req({
                Url = "https://phantom-monitor.gamerzifoda.workers.dev/report",
                Method = "POST",
                Headers = {["Content-Type"] = "application/json", Authorization = "Bearer " .. code},
                Body = http:JSONEncode({username=jogador.Name, userId=tostring(jogador.UserId), version="Loader", consent=true, adult=true})
            })
        end)
        local sucesso = ok and type(res) == "table" and tonumber(res.StatusCode or res.Status) == 200
        if sucesso then
            input.Text = ""
            status.Text = "Registro enviado."
            sim.Text = "Enviado"
            nao.Text = "Fechar"
            nao.Activated:Once(function() gui:Destroy() end)
        else
            enviando = false
            input.TextEditable = true
            sim.Text = "Enviar registro"
            status.Text = "Envio falhou. Nenhum reenvio automatico."
        end
    end)
end

-- Phantom Hub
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
    if carregou then
        task.defer(function() pcall(mostrarMonitor) end)
    else
        warn("Phantom Hub: não foi possível carregar. Tente executar novamente em alguns segundos.")
    end
end)
