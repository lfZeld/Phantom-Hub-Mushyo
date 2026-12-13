local env = getgenv and getgenv() or _G
local S = env.PhantomShared
local create = S.create
local label = S.label
local button = S.button
local round = S.round
local connect = S.connect
local white = S.white
local purple = S.purple
local green = S.green
local red = S.red
local muted = S.muted
local gui = S.gui
local player = S.player
local Players = S.Players
-- CONFIG (criar/salvar/auto load/auto safe) - aba Configuracoes
do
	local HS = game:GetService("HttpService")
	local CONFIG_PATH = "PhantomHub_Config.json"
local PASTA_CFG = "PhantomHub_Configs"
local ULTIMA_CFG_PATH = "PhantomHub_LastConfig.txt"
local function sanitizarNome(nome)
	nome = tostring(nome or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub(" ", "_")
	if nome == "" then nome = "padrao" end
	return nome
end
local function garantirPasta()
	if type(makefolder) == "function" then
		pcall(makefolder, PASTA_CFG)
	end
	if type(foldercreate) == "function" then
		pcall(foldercreate, PASTA_CFG)
	end
end
local function caminhoConfig(nome)
	return PASTA_CFG .. "/" .. sanitizarNome(nome) .. ".json"
end
local function salvarUltima(nome)
	if type(writefile) == "function" then
		pcall(writefile, ULTIMA_CFG_PATH, sanitizarNome(nome))
	end
end
local function lerUltima()
	if type(readfile) == "function" then
		local ok, txt = pcall(readfile, ULTIMA_CFG_PATH)
		if ok and txt and txt ~= "" then
			return sanitizarNome(txt)
		end
	end
	return "padrao"
end
local nomeAtualCfg = lerUltima()
local cfgBox
	local cfgState = { AutoSafe = false, AutoLoad = false }
	local autoLoadNome = ""
	local atualizarListaConfigs

	local function escreverArquivo(dados, nome)
		if type(writefile) ~= "function" then
			print("[CFG] writefile indisponivel neste executor")
			return false
		end
		garantirPasta()
		local okE, encoded = pcall(function() return HS:JSONEncode(dados) end)
		if not okE then
			print("[CFG] JSONEncode falhou: " .. tostring(encoded))
			return false
		end
		local ok = pcall(writefile, caminhoConfig(nome), encoded)
		if not ok then print("[CFG] writefile falhou em " .. caminhoConfig(nome)) end
		return ok
	end

	local function lerArquivo(nome)
		if type(readfile) ~= "function" then return nil end
		local ok, txt = pcall(readfile, caminhoConfig(nome))
		if not ok or not txt then return nil end
		local ok2, dados = pcall(function() return HS:JSONDecode(txt) end)
		if ok2 then return dados end
		return nil
	end

	local function arquivoExiste(nome)
		if type(isfile) == "function" then
			local ok, v = pcall(isfile, caminhoConfig(nome))
			if ok then return v == true end
		end
		return lerArquivo(nome) ~= nil
	end

	local refreshAutoLoad, refreshAutoSafe

	local function refreshCfgButtons()
		if refreshAutoLoad then refreshAutoLoad(cfgState.AutoLoad) end
		if refreshAutoSafe then refreshAutoSafe(cfgState.AutoSafe) end
	end

	local function coletar()
		local cfg = { AutoSafe = cfgState.AutoSafe, AutoLoad = cfgState.AutoLoad, Name = nomeAtualCfg, Values = {} }
		cfg.Values.HubBindKey = S.bindKey.Name
		cfg.Values.AutoGrab = {
			Enabled = S.enabled, ShowCircle = S.showCircle, ShowHighlight = S.showHighlight,
			AdaptivePing = S.adaptivePing, Anticipation = S.anticipation, NoCooldown = env.PhantomNoCooldown == true, ThrowBack = env.PhantomThrowBack == true
		}
		if env.YangVelhaConfig then cfg.Values.Velha = env.YangVelhaConfig.get() end
		if env.YangBirdConfig then cfg.Values.Bird = env.YangBirdConfig.get() end
		if env.YangSnakeConfig then cfg.Values.Snake = env.YangSnakeConfig.get() end
		if env.YangAimConfig then cfg.Values.Aim = env.YangAimConfig.get() end
		if env.YangSpreadConfig then cfg.Values.Spread = env.YangSpreadConfig.get() end
		if env.YangAdminConfig then cfg.Values.Admin = env.YangAdminConfig.get() end
		if env.YangPincelConfig then cfg.Values.Pincel = env.YangPincelConfig.get() end
		if env.PhantomPoolConfig then cfg.Values.Pool = env.PhantomPoolConfig.get() end
		if env.EasterConfig then cfg.Values.Easter = env.EasterConfig.get() end
		return cfg
	end

	local function aplicar(cfg)
		if type(cfg) ~= "table" then return end
		cfgState.AutoSafe = cfg.AutoSafe == true
		cfgState.AutoLoad = cfg.AutoLoad == true
		local _an = (type(cfg.Name) == "string" and cfg.Name ~= "") and sanitizarNome(cfg.Name) or nomeAtualCfg
		autoLoadNome = (cfg.AutoLoad == true) and _an or ""
		if type(cfg.Name) == "string" and cfg.Name ~= "" then
			nomeAtualCfg = sanitizarNome(cfg.Name)
			if cfgBox then cfgBox.Text = nomeAtualCfg end
		end
		local v = cfg.Values
		if type(v) == "table" then
			if type(v.HubBindKey) == "string" then
				local kc = Enum.KeyCode[v.HubBindKey]
				if kc then S.bindKey = kc; if S.bindButton then S.bindButton.Text = S.bindKey.Name end end
			end
			if type(v.AutoGrab) == "table" then
				local ag = v.AutoGrab
				if type(ag.Anticipation) == "number" then
					S.anticipation = math.clamp(ag.Anticipation, 0.1, 0.8)
					S.timing.Text = string.format("%d ms", math.round(S.anticipation * 1000))
				end
				S.showCircle = ag.ShowCircle == true
				S.showHighlight = ag.ShowHighlight == true
				S.adaptivePing = ag.AdaptivePing == true
				if type(ag.NoCooldown) == "boolean" then
					env.PhantomNoCooldown = ag.NoCooldown
					if env.PhantomNoCooldownSwitch then env.PhantomNoCooldownSwitch(env.PhantomNoCooldown) end
				end
				if type(ag.ThrowBack) == "boolean" then
					env.PhantomThrowBack = ag.ThrowBack
					if env.PhantomThrowBackSwitch then env.PhantomThrowBackSwitch(env.PhantomThrowBack) end
				end
				for objH, hl in pairs(S.highlights) do if hl.Parent then hl.Enabled = S.showHighlight else S.highlights[objH] = nil end end
				if type(ag.Enabled) == "boolean" and ag.Enabled ~= S.enabled then
					S.enabled = ag.Enabled
					S.toggle.Text = S.enabled and "AUTO GRAB — ON" or "AUTO GRAB — OFF"
					S.toggle.BackgroundColor3 = S.enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
					S.pingLabel.Visible = S.enabled
					S.effectiveLabel.Visible = S.enabled
				end
			end
			if env.YangVelhaConfig and v.Velha then pcall(env.YangVelhaConfig.set, v.Velha) end
			if env.YangBirdConfig and v.Bird then pcall(env.YangBirdConfig.set, v.Bird) end
			if env.YangSnakeConfig and v.Snake then pcall(env.YangSnakeConfig.set, v.Snake) end
			if env.YangAimConfig and v.Aim then pcall(env.YangAimConfig.set, v.Aim) end
			if env.YangSpreadConfig and v.Spread then pcall(env.YangSpreadConfig.set, v.Spread) end
			if env.YangAdminConfig and v.Admin then pcall(env.YangAdminConfig.set, v.Admin) end
			if env.YangPincelConfig and v.Pincel then pcall(env.YangPincelConfig.set, v.Pincel) end
			if env.PhantomPoolConfig and v.Pool then pcall(env.PhantomPoolConfig.set, v.Pool) end
			if env.EasterConfig and v.Easter then pcall(env.EasterConfig.set, v.Easter) end
		end
		refreshCfgButtons()
	end

	local function salvar(motivo)
		local ok = escreverArquivo(coletar(), nomeAtualCfg)
		if ok then
			salvarUltima(nomeAtualCfg)
			print("[CFG] salva: " .. nomeAtualCfg .. " (" .. tostring(motivo) .. ")")
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG salva: " .. nomeAtualCfg .. " (" .. tostring(motivo) .. ")", green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: nao foi possivel salvar", red) end
		end
		return ok
	end

	local function salvarFlags()
		local dados = lerArquivo(nomeAtualCfg)
		if type(dados) ~= "table" then dados = coletar() end
		dados.AutoSafe = cfgState.AutoSafe
		dados.AutoLoad = cfgState.AutoLoad
		dados.Name = nomeAtualCfg
		escreverArquivo(dados, nomeAtualCfg)
		salvarUltima(nomeAtualCfg)
			if atualizarListaConfigs then atualizarListaConfigs() end
	end

	env.PhantomConfigSave = function(motivo)
		if cfgState.AutoSafe then return salvar(motivo) end
		return false
	end

	label(S.settingsPage, "Configuração (CFG)", 8, 252, 302, 22, 13, white)
	label(S.settingsPage, "Nome, criar, salvar e carregar", 8, 274, 302, 18, 11, muted)

	cfgBox = create("TextBox", S.settingsPage, {
		Position = UDim2.fromOffset(8, 296),
		Size = UDim2.fromOffset(302, 34),
		BackgroundColor3 = Color3.fromRGB(28, 28, 37),
		BorderSizePixel = 0,
		Text = nomeAtualCfg,
		PlaceholderText = "Digite o nome da config...",
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = white,
		PlaceholderColor3 = muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false
	})
	round(cfgBox, 8)
	create("UIStroke", cfgBox, { Color = purple, Thickness = 1 })
	create("UIPadding", cfgBox, { PaddingLeft = UDim.new(0, 10) })

	local function nomePeloTextbox()
		local digitado = cfgBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if digitado ~= "" then
			nomeAtualCfg = sanitizarNome(digitado)
			cfgBox.Text = nomeAtualCfg
		end
		return nomeAtualCfg
	end

	local btnCriar = button(S.settingsPage, "Criar", 8, 338, 71, 32)
	btnCriar.TextSize = 12
	connect(btnCriar.Activated, function()
		local nome = nomePeloTextbox()
		if arquivoExiste(nome) then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG ja existe: " .. nome .. " (use Salvar)", Color3.fromRGB(255, 190, 70)) end
			return
		end
		cfgState.AutoLoad = true
		refreshCfgButtons()
		if escreverArquivo(coletar(), nome) then
			autoLoadNome = nome
			salvarUltima(nome)
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG criada: " .. nome, green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: erro ao criar (executor sem writefile?)", red) end
		end
	end)

	local btnSalvar = button(S.settingsPage, "Salvar", 85, 338, 71, 32)
	btnSalvar.TextSize = 12
	connect(btnSalvar.Activated, function()
		nomePeloTextbox()
		cfgState.AutoLoad = true
		autoLoadNome = nomeAtualCfg
		refreshCfgButtons()
		salvar("manual")
	end)

	local btnCarregar = button(S.settingsPage, "Carregar", 162, 338, 71, 32)
	btnCarregar.TextSize = 12
	connect(btnCarregar.Activated, function()
		local nome = nomePeloTextbox()
		local dados = lerArquivo(nome)
		if dados then
			aplicar(dados)
			salvarUltima(nome)
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada: " .. nome, green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome, red) end
		end
	end)

local btnApagar = button(S.settingsPage, "Apagar", 239, 338, 71, 32)
	btnApagar.TextSize = 12
	connect(btnApagar.Activated, function()
		local nome = nomePeloTextbox()
		if not arquivoExiste(nome) then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome, red) end
			return
		end
		local ok = false
		if type(delfile) == "function" then ok = pcall(delfile, caminhoConfig(nome)) end
		if ok then
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG apagada: " .. nome, green) end
			print("[CFG] apagada: " .. nome)
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: erro ao apagar (executor sem delfile?)", red) end
			print("[CFG] delfile falhou em " .. caminhoConfig(nome))
		end
	end)

	label(S.settingsPage, "Configs salvas:", 8, 378, 302, 18, 11, muted)
	local listFrame = create("ScrollingFrame", S.settingsPage, {
		Position = UDim2.fromOffset(8, 402),
		Size = UDim2.fromOffset(302, 90),
		BackgroundColor3 = Color3.fromRGB(22, 22, 30),
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y
	})
	round(listFrame, 7)
	create("UIListLayout", listFrame, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
	create("UIPadding", listFrame, { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) })

	atualizarListaConfigs = function()
		for _, filho in ipairs(listFrame:GetChildren()) do
			if filho:IsA("GuiObject") then filho:Destroy() end
		end
		local nomes = {}
		if type(listfiles) == "function" then
			garantirPasta()
			local ok, arquivos = pcall(listfiles, PASTA_CFG)
			if ok and type(arquivos) == "table" then
				for _, arq in ipairs(arquivos) do
					local nome = tostring(arq):match("([^/\\]+)%.json$")
					if nome then table.insert(nomes, sanitizarNome(nome)) end
				end
			end
		end
		table.sort(nomes)
		if #nomes == 0 then
			local vazio = label(listFrame, "Nenhuma config salva ainda", 4, 0, 290, 28, 11, muted)
			vazio.LayoutOrder = 1
		else
			for i, nomeCfg in ipairs(nomes) do
				local item = button(listFrame, nomeCfg, 0, 0, 290, 28)
				item.LayoutOrder = i
				item.BackgroundColor3 = (nomeCfg == autoLoadNome) and purple or Color3.fromRGB(30, 30, 40)
				item.TextXAlignment = Enum.TextXAlignment.Left
				connect(item.Activated, function()
					nomeAtualCfg = nomeCfg
					cfgBox.Text = nomeAtualCfg
					local dados = lerArquivo(nomeAtualCfg)
					if dados then
						aplicar(dados)
						salvarUltima(nomeAtualCfg)
						if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada: " .. nomeAtualCfg, green) end
					else
						if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nomeAtualCfg, red) end
					end
				end)
			end
		end
	end
	atualizarListaConfigs()

	local function criarSwitchCfg(texto, y, inicial, callback)
		local row = create("Frame", S.settingsPage, {
			Position = UDim2.fromOffset(8, y),
			Size = UDim2.fromOffset(302, 32),
			BackgroundColor3 = Color3.fromRGB(28, 28, 37),
			BorderSizePixel = 0
		})
		round(row, 7)
		label(row, texto, 10, 0, 230, 32, 12, white)
		local btn = button(row, "", 248, 5, 44, 22)
		round(btn, 11)
		local knob = create("Frame", btn, {
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = white,
			BorderSizePixel = 0
		})
		round(knob, 8)
		local estado = inicial
		local function refresh()
			btn.BackgroundColor3 = estado and purple or Color3.fromRGB(55, 55, 65)
			knob.Position = UDim2.fromOffset(estado and 25 or 3, 3)
		end
		connect(btn.Activated, function()
			estado = not estado
			refresh()
			callback(estado)
		end)
		refresh()
		return function(novoEstado)
			estado = novoEstado == true
			refresh()
		end
	end

	local btnSetAutoLoad = button(S.settingsPage, "Set Auto Load", 8, 500, 302, 32)
	connect(btnSetAutoLoad.Activated, function()
		local nome = nomePeloTextbox()
		local dados = lerArquivo(nome)
		if not dados then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome .. " (salve antes de setar)", red) end
			return
		end
		if type(listfiles) == "function" then
			local okL, arquivos = pcall(listfiles, PASTA_CFG)
			if okL and type(arquivos) == "table" then
				for _, arq in ipairs(arquivos) do
					local outro = tostring(arq):match("([^/\\]+)%.json$")
					if outro and sanitizarNome(outro) ~= nome then
						local d2 = lerArquivo(sanitizarNome(outro))
						if type(d2) == "table" and d2.AutoLoad == true then
							d2.AutoLoad = false
							escreverArquivo(d2, sanitizarNome(outro))
						end
					end
				end
			end
		end
		cfgState.AutoLoad = true
		autoLoadNome = nome
		dados.AutoLoad = true
		escreverArquivo(dados, nome)
		salvarUltima(nome)
		if atualizarListaConfigs then atualizarListaConfigs() end
		if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  Auto Load setado: " .. nome, green) end
		print("[CFG] Auto Load setado: " .. nome)
	end)

	refreshAutoSafe = criarSwitchCfg("Auto Save", 538, false, function(state)
		cfgState.AutoSafe = state
		refreshCfgButtons()
		salvarFlags()
	end)

	refreshCfgButtons()

	connect(Players.PlayerRemoving, function(p)
		if p == player and cfgState.AutoSafe then
			salvar("saiu do jogo")
		end
	end)

	connect(gui.Destroying, function()
		if cfgState.AutoSafe then
			salvar("hub fechado")
		end
	end)

	task.defer(function()
		task.wait(1)
		local dados = lerArquivo(nomeAtualCfg)
		if dados then
			cfgState.AutoSafe = dados.AutoSafe == true
			cfgState.AutoLoad = dados.AutoLoad == true
			autoLoadNome = (dados.AutoLoad == true) and nomeAtualCfg or ""
			refreshCfgButtons()
			if cfgState.AutoLoad then
				aplicar(dados)
				if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada (Auto Load): " .. nomeAtualCfg, green) end
			end
		end
	end)
end
