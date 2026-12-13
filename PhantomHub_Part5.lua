local env = getgenv and getgenv() or _G
local S = env.PhantomShared
local frame = S.frame
local create = S.create
local label = S.label
local button = S.button
local round = S.round
local connect = S.connect
local white = S.white
local purple = S.purple
local green = S.green
local muted = S.muted
local red = S.red
-- AUTO PINCEL - TOOL (aba nova, acima do Aim Lock) - v27 busca rapida de local valido
;(function()
local pincelPage = frame:FindFirstChild("AutoPincelPage")
if env.YangPincelCleanup then pcall(env.YangPincelCleanup) end
    if env.PhantomPoolCleanup then pcall(env.PhantomPoolCleanup) end
-- Auto Brush v26 (Executor) - bind configuravel (padrao V) + Hold/Toggle
-- Auto-detect: aprende a menor distancia que o servidor aceita
-- (sucesso abaixa o teto, falha levanta o piso) e pinta no limite.
-- Seu boneco nao mexe: fica onde voce deixou.
--  - circulo roxo = range de deteccao ao redor de voce
--  - circulo verde = ponto previsto de pouso do alvo
--  - previsao recalculada TODO frame: se mudar de direcao no ar,
--    o marcador acompanha e o buraco vai para onde ele vai cair
--  - pinta sozinho quando o alvo pula dentro do range, sem clique
--  - so pinta se o ponto estiver perto de voce (alcance do pincel)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local DefnetFunction = nil
do
	local rsMod = game:GetService("ReplicatedStorage"):WaitForChild("Modules", 10)
	local defnetMod = rsMod and rsMod:WaitForChild("Defnet", 10)
	DefnetFunction = defnetMod and defnetMod:WaitForChild("DefnetFunction", 10)
	if not DefnetFunction then
		DefnetFunction = game:GetService("ReplicatedStorage"):FindFirstChild("DefnetFunction", true)
	end
end

local autoLigado = false
local pincelEscondido = false
local friendDetectLigado = false -- comeca DESLIGADO, liga no botao
local mostrarRange = true
local mostrarMarker = true
local predicaoLigada = true
local rangeValue = 25
local heightValue = 6 -- FIXO em 6 (sem slider)
local ALCANCE_MAX = 22 -- maximo voce->ponto que a ferramenta alcanca (testado por voce)
local HOLE_RADIUS = 3 -- raio do buraco em studs (diametro 6) - ajusta aqui se o buraco for maior

-- AUTO-DETECT do limite (distancia XZ ponto->alvo que o servidor aceita)
local limiteMin = 0 -- maior distancia que FALHOU (limite fica acima)
local limiteMax = 999 -- menor distancia que PASSOU
local predictExtra = 0 -- studs extras apos recusa na distancia padrao (+0.1 por falha, teto +6; acertou/trocou de alvo, volta a 0)
local predictRetryDist = 0 -- distancia XZ da ultima tentativa recusada; proxima forcada parte dai +0.1
local function distanciaParaTentar()
	if limiteMax < 999 then
		if limiteMin > 0 then
			if limiteMax - limiteMin > 1.5 then
				return (limiteMin + limiteMax) / 2
			end
			return limiteMax
		end
		-- ainda nenhum erro registrado: tenta 2 studs mais perto que o ultimo acerto
		return math.max(6, limiteMax - 0.5)
	end
	if limiteMin == 0 then return 10 end -- sem nada aprendido: comeca no padrao 10, nao em 6
	return limiteMin + 2
end

-- Predict manual (slider): distancia na frente do alvo, 4 a 30 studs
local predictManualMode = true
local predictManual = 10
local function distanciaEscolhida()
	if predictManualMode then return predictManual end
	return distanciaParaTentar()
end

-- Nunca usa distancia abaixo da maior que ja falhou: se o slider estiver
-- em 10 mas 10 ja foi recusado, sobe para limiteMin+1 (ou o meio entre
-- a maior falha e o menor acerto) ate o servidor aceitar.
local function distanciaEfetiva()
	local base = distanciaEscolhida()
	if limiteMin > 0 then
		local minimoSeguro
		if limiteMax < 999 then
			if limiteMax - limiteMin <= 1.5 then
				minimoSeguro = limiteMax
			else
				minimoSeguro = (limiteMin + limiteMax) / 2
			end
		else
			minimoSeguro = limiteMin + 1
		end
		base = math.max(base, minimoSeguro)
	end
	return math.clamp(base + predictExtra, 4, 30) -- recalcula um pouco mais a frente se a padrao foi recusada
end

local cooldowns = { 0.5, 1, 1.5, 2, 3 }
local cooldownIdx = 1 -- 0.5s (padrao rapido; botao Cooldown alterna)

local ultimoPaint = -999
local ultimoPaintPos = nil
local jaPintou = false
local jaPintouVoo = false
local ultimoFitCheck = -999
local fitCache = true
local ultimoFitPos = nil
local ultimoBuscaTempo = -999
local ultimoAlvoNome = ""
local tempoArInicio = nil

local function str(v)
	if type(v) ~= "table" then return tostring(v) end
	local partes = {}
	for k, val in pairs(v) do
		table.insert(partes, tostring(k) .. "=" .. tostring(val))
	end
	return "{" .. table.concat(partes, ", ") .. "}"
end

local function getRoot(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end

local queryPartPincel = nil
local function getGroundAt(excluirChar, origem)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filtro = {}
	if excluirChar then table.insert(filtro, excluirChar) end
	local meuChar = player.Character
	if meuChar and meuChar ~= excluirChar then table.insert(filtro, meuChar) end
	params.FilterDescendantsInstances = filtro
	local origemBusca = origem
	local hit = nil
	for _ = 1, 6 do
		hit = workspace:Raycast(origemBusca, Vector3.new(0, -100, 0), params)
		if not hit then break end
		if hit.Instance == workspace.Terrain or (hit.Instance:IsA("BasePart") and hit.Instance.CanCollide) then
			return hit.Position, hit.Normal, hit.Instance
		end
		origemBusca = hit.Position - Vector3.new(0, 0.1, 0)
	end
	-- Fallback p/ estruturas CanQuery=false (raycast nao enxerga): overlap query nas colidiveis
	local okOverlap, partes = pcall(function()
		if not queryPartPincel then
			queryPartPincel = Instance.new("Part")
			queryPartPincel.Name = "PincelQueryPart"
			queryPartPincel.Size = Vector3.new(1, 100, 1)
			queryPartPincel.Anchored = true
			queryPartPincel.CanCollide = false
			queryPartPincel.CanQuery = false
			queryPartPincel.CanTouch = false
			queryPartPincel.CastShadow = false
			queryPartPincel.Transparency = 1
			queryPartPincel.Parent = workspace
		end
		queryPartPincel.CFrame = CFrame.new(origem.X, origem.Y - 50, origem.Z)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = filtro
		op.RespectCanCollide = true
		op.MaxParts = 64
		return workspace:GetPartsInPart(queryPartPincel, op)
	end)
	if okOverlap and partes then
		local melhorY, melhorNormal, melhorInst = nil, nil, nil
		for _, part in ipairs(partes) do
			if part ~= queryPartPincel and part ~= workspace.Terrain then
				local up = part.CFrame.UpVector
				if math.abs(up.Y) > 0.55 then
					local topo = part.Position.Y + part.Size.Y / 2
					if topo <= origem.Y + 0.1 and (not melhorY or topo > melhorY) then
						local n = up
						if n.Y < 0 then n = -n end
						melhorY, melhorNormal, melhorInst = topo, n, part
					end
				end
			end
		end
		if melhorY then
			return Vector3.new(origem.X, melhorY, origem.Z), melhorNormal, melhorInst
		end
	end
	return origem - Vector3.new(0, 3, 0), Vector3.new(0, 1, 0), nil
end

local function podeColocarBuraco(pos, normal, inst, yRef, modo)
	if not pos or not normal then return false, "sem chao" end
	if normal.Y < 0.55 then return false, "superficie inclinada" end
	if inst and inst ~= workspace.Terrain then
		if inst:IsA("BasePart") then
			if not inst.CanCollide then return false, "estrutura sem colisao" end
			if inst.Transparency > 0.9 then return false, "estrutura invisivel" end
			if inst.Material == Enum.Material.Water then return false, "agua" end
		else
			return false, "superficie invalida"
		end
	end
	if yRef then
		local dy = pos.Y - yRef
		local maxAlta = (modo == "pulo") and 9 or 2.5
		local maxBaixa = (modo == "pulo") and -30 or -8
		if dy > maxAlta then return false, "estrutura alta" end
		if dy < maxBaixa then return false, "chao muito abaixo" end
	end
	return true, "ok"
end

-- O buraco inteiro cabe no local? Amostra as bordas do circulo do buraco:
-- se alguma borda cair em parede, buraco/cliff, inclinada ou altura diferente, nao cabe.
local function cabeBuracoBase(char, pos, normal, inst, yRef, modo)
	local okC, motivoC = podeColocarBuraco(pos, normal, inst, yRef, modo)
	if not okC then return false, motivoC end
	for i = 1, 4 do
		local a = (i - 1) * math.pi / 2
		local sx = pos.X + math.cos(a) * HOLE_RADIUS
		local sz = pos.Z + math.sin(a) * HOLE_RADIUS
		local sPos, sNormal, sInst = getGroundAt(char, Vector3.new(sx, pos.Y + 5, sz))
		if not sPos then return false, "buraco nao cabe (borda)" end
		if math.abs(sPos.Y - pos.Y) > 1.5 then return false, "buraco nao cabe (borda)" end
		local okS = podeColocarBuraco(sPos, sNormal, sInst, pos.Y, modo)
		if not okS then return false, "buraco nao cabe (borda)" end
	end
	return true, "ok"
end

local cabeCache = {}
local cabeCacheQtd = 0
local function cabeBuraco(char, pos, normal, inst, yRef, modo)
	local chave = math.floor(pos.X) .. "," .. math.floor(pos.Z) .. "," .. math.floor(pos.Y) .. "," .. tostring(modo)
	local c = cabeCache[chave]
	if c and os.clock() - c.tempo < 0.3 then return c.ok, c.motivo end
	local ok, motivo = cabeBuracoBase(char, pos, normal, inst, yRef, modo)
	cabeCacheQtd = cabeCacheQtd + 1
	if cabeCacheQtd > 400 then
		table.clear(cabeCache)
		cabeCacheQtd = 0
	end
	cabeCache[chave] = { tempo = os.clock(), ok = ok, motivo = motivo }
	return ok, motivo
end

-- Procura um ponto proximo ao pretendido onde o buraco pode ser colocado:
-- testa em volta (frente, atras, lados) ate achar chao valido, longe o
-- bastante do alvo e dentro do seu alcance. Retorna nil se nao achar.
local function buscarLocalValido(char, root, basePos, dirPref, distMinAlvo, yRef, modo)
	if not basePos or not root then return nil end
	local dir = dirPref
	if not dir or dir.Magnitude < 0.01 then
		local look = root.CFrame.LookVector
		dir = Vector3.new(look.X, 0, look.Z)
	end
	if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, -1) end
	dir = dir.Unit
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local candidatos = {
		Vector3.new(0, 0, 0),
		dir * 2, dir * 4, dir * -2, dir * -4,
		perp * 3, perp * -3,
		dir * 2 + perp * 3, dir * 2 - perp * 3, dir * -2 + perp * 3, dir * -2 - perp * 3,
		perp * 6, perp * -6,
		dir * 4 + perp * 6, dir * 4 - perp * 6, dir * -4 + perp * 6, dir * -4 - perp * 6,
		dir * 6, dir * -6, dir * 8, dir * -8, perp * 9, perp * -9, dir * 8 + perp * 6, dir * 8 - perp * 6,
	}
	local meuRoot = getRoot(player.Character)
	for _, off in ipairs(candidatos) do
		local origem = Vector3.new(basePos.X + off.X, math.max(basePos.Y, root.Position.Y) + 5, basePos.Z + off.Z)
		local candPos, candNormal, candInst = getGroundAt(char, origem)
		if candPos then
			local ok = cabeBuraco(char, candPos, candNormal, candInst, yRef, modo)
			local dAlvo = distXZ(candPos, root.Position)
			local dVoce = meuRoot and (candPos - meuRoot.Position).Magnitude or 9999
			if ok and dAlvo >= distMinAlvo and dVoce <= ALCANCE_MAX then
				return candPos, candNormal, candInst
			end
		end
	end
	return nil
end

local function distXZ(a, b)
	local d = a - b
	return Vector3.new(d.X, 0, d.Z).Magnitude
end

local function pintarPosicao(pos, normal, rotulo, alvoRoot, modo)
	if normal.Y < 0.3 then
		return false
	end
	local meuRoot = getRoot(player.Character)
	local distVoce = nil
	if meuRoot then
		distVoce = (pos - meuRoot.Position).Magnitude
	end
	if alvoRoot then
		local dif = pos - alvoRoot.Position
		local difXZ = Vector3.new(dif.X, 0, dif.Z)
	end
	-- Equipa o pincel so p/ pintar e DESEQUIPA logo depois (ninguem ve na mao).
	-- Se voce ja estava com ele (ou outra tool) na mao, restaura exatamente isso.
	local charEq = player.Character
	local humEq = charEq and charEq:FindFirstChildOfClass("Humanoid")
	local brushTool = nil
	local toolAnterior = nil
	local equipouPorNos = false
	if humEq and charEq then
		for _, t in ipairs(charEq:GetChildren()) do
			if t:IsA("Tool") then toolAnterior = t end
		end
		local backpack = player:FindFirstChildOfClass("Backpack")
		local procurando = { backpack, charEq }
		for _, pasta in ipairs(procurando) do
			if pasta and not brushTool then
				for _, t in ipairs(pasta:GetChildren()) do
					if t:IsA("Tool") then
						local nomeT = string.lower(t.Name)
						if string.find(nomeT, "brush") or string.find(nomeT, "paint") or string.find(nomeT, "pincel") then
							brushTool = t
							break
						end
					end
				end
			end
		end
		if brushTool and backpack and brushTool.Parent == backpack then
			humEq:EquipTool(brushTool)
			equipouPorNos = true
		end
	end
	local ok, resultado = pcall(function()
		return DefnetFunction:InvokeServer("Brush.PaintHole", {
			Position = pos,
			Normal = normal,
		})
	end)
	if equipouPorNos and humEq then
		if toolAnterior and toolAnterior.Parent == charEq then
			humEq:EquipTool(toolAnterior)
		else
			humEq:UnequipTools()
		end
	end
	if resultado == false and distVoce and distVoce > ALCANCE_MAX then
	end
	-- Aprende o limite so com pintadas no chao (modo andar), com voce perto do ponto
	if alvoRoot and modo == "andar" and distVoce and distVoce <= ALCANCE_MAX then
		local difL = pos - alvoRoot.Position
		local dXZ = Vector3.new(difL.X, 0, difL.Z).Magnitude
		if resultado == true then
			if dXZ < limiteMax then limiteMax = dXZ end
		elseif resultado == false then
			if dXZ > limiteMin then limiteMin = dXZ end
		end
	end
	-- Nao deu na distancia padrao: proxima predicao recalcula um pouco mais
	-- a frente (+0.1 stud por recusa, teto +6). Acertou: volta ao padrao.
	if resultado == true then
		predictExtra = 0
		predictRetryDist = 0
	elseif alvoRoot and distVoce and distVoce <= ALCANCE_MAX then
		predictExtra = math.min(predictExtra + 0.1, 6)
		predictRetryDist = distXZ(pos, alvoRoot.Position)
		print("[Pincel] recusou (" .. tostring(rotulo) .. ") distAlvo=" .. string.format("%.1f", predictRetryDist) .. " distVoce=" .. string.format("%.1f", distVoce) .. " resultado=" .. tostring(resultado) .. " proxima=" .. string.format("%.1f", math.max(distanciaEfetiva(), predictRetryDist + 0.1)))
	end
	return resultado == true
end

local function preverAterrissagem(char, root, velUsada, offsetPe)
	local vel = velUsada or root.AssemblyLinearVelocity
	local destinoOffset = offsetPe or 3
	local posChao, normalChao, instChao = getGroundAt(char, root.Position)
	local alturaRoot = root.Position.Y - posChao.Y
	if not predicaoLigada then
		return posChao, normalChao, 0, alturaRoot, instChao
	end
	local g = workspace.Gravity
	local function tempoAte(yDestino)
		local dy = root.Position.Y - yDestino
		local disc = vel.Y * vel.Y + 2 * g * math.max(dy, 0)
		return (vel.Y + math.sqrt(disc)) / g
	end
	local t = tempoAte(posChao.Y + destinoOffset)
	local predXZ = Vector3.new(root.Position.X + vel.X * t, root.Position.Y, root.Position.Z + vel.Z * t)
	local pos2 = getGroundAt(char, predXZ + Vector3.new(0, 3, 0))
	local t2 = tempoAte(pos2.Y + destinoOffset)
	local predXZ2 = Vector3.new(root.Position.X + vel.X * t2, root.Position.Y, root.Position.Z + vel.Z * t2)
	local posFinal, normalFinal, instFinal = getGroundAt(char, predXZ2 + Vector3.new(0, 3, 0))
	return posFinal, normalFinal, t2, alturaRoot, instFinal
end

local function criarDisco(nome, cor, transparencia, diametro)
	local p = Instance.new("Part")
	p.Name = nome
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.Neon
	p.Color = cor
	p.Transparency = transparencia
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = Vector3.new(0.2, diametro, diametro)
	p.CFrame = CFrame.Angles(0, 0, math.pi / 2)
	p.Parent = workspace
	return p
end

local antigoRange = workspace:FindFirstChild("RangeCircle")
if antigoRange then antigoRange:Destroy() end
local antigoMarker = workspace:FindFirstChild("LandingMarker")
if antigoMarker then antigoMarker:Destroy() end

local markerPart = criarDisco("LandingMarker", Color3.fromRGB(0, 255, 140), 1, HOLE_RADIUS * 2)
markerPart.Material = Enum.Material.SmoothPlastic

-- Anel vazado do range (so a borda, nao tampa o chao)
for i = 1, 32 do
	local antigoSeg = workspace:FindFirstChild("RangeRing_" .. i)
	if antigoSeg then antigoSeg:Destroy() end
end
local rangeSegs = {}
for i = 1, 32 do
	local seg = Instance.new("Part")
	seg.Name = "RangeRing_" .. i
	seg.Material = Enum.Material.Neon
	seg.Color = Color3.fromRGB(150, 100, 255)
	seg.Transparency = 0.25
	seg.Anchored = true
	seg.CanCollide = false
	seg.CanTouch = false
	seg.CanQuery = false
	seg.CastShadow = false
	seg.Size = Vector3.new(2, 0.2, 0.5)
	seg.Parent = workspace
	table.insert(rangeSegs, seg)
end
-- Sem circulo no topo: a altura so limita a deteccao, nao e mostrada.
for i = 1, 32 do
	local antigoTopo = workspace:FindFirstChild("RangeTopRing_" .. i)
	if antigoTopo then antigoTopo:Destroy() end
end
local topSegs = {}

local function atualizarTamanhoAnel()
	local comp = math.max(1, (2 * math.pi * rangeValue) / 32 * 0.65)
	for _, seg in ipairs(rangeSegs) do
		seg.Size = Vector3.new(comp, 0.2, 0.5)
	end
	for _, seg in ipairs(topSegs) do
		seg.Size = Vector3.new(comp, 0.2, 0.5)
	end
end
atualizarTamanhoAnel()


-- INTERFACE DENTRO DA ABA
label(pincelPage, "Auto Pincel - Tool", 8, 0, 302, 25, 19, purple).TextXAlignment=Enum.TextXAlignment.Center
label(pincelPage, "Auto Brush predicao de pouso", 8, 26, 302, 20, 11, muted).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", pincelPage, {Position = UDim2.fromOffset(48, 46), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})

local statusAtual = ""
local function setStatus(txt)
	if txt ~= statusAtual then
		statusAtual = txt
	end
end

local autoBrushBotao
local function atualizarTextoAutoBrush()
	if autoBrushBotao then
		autoBrushBotao.Text = autoLigado and "AUTO PINCEL - ON" or "AUTO PINCEL - OFF"
		autoBrushBotao.BackgroundColor3 = autoLigado and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
	end
end

local function setAutoBrush(estado)
	if autoLigado == estado then return end
	autoLigado = estado
	if autoLigado then
		jaPintou = false
		jaPintouVoo = false
		pincelEscondido = false
	end
	atualizarTextoAutoBrush()
	if not autoLigado then
		for _, seg in ipairs(rangeSegs) do seg.Transparency = 1 end
		if markerPart then markerPart.Transparency = 1 end
		pincelEscondido = true
	end
end

local cardControle = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 48), Size = UDim2.fromOffset(302, 80), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardControle, 8)
create("UIStroke", cardControle, {Color = purple, Thickness = 1})
autoBrushBotao = button(pincelPage, "AUTO PINCEL - OFF", 8, 52, 302, 32)
autoBrushBotao.BackgroundColor3 = Color3.fromRGB(70, 30, 42)
create("UIStroke", autoBrushBotao, {Color = purple, Thickness = 1})
connect(autoBrushBotao.Activated, function()
	setAutoBrush(not autoLigado)
end)

local bindKey = Enum.KeyCode.V
local bindModeToggle = true
local ouvindoBind = false

local bindBotao = button(pincelPage, "Bind: V", 8, 92, 148, 32)
create("UIStroke", bindBotao, {Color = purple, Thickness = 1})
connect(bindBotao.Activated, function()
	ouvindoBind = true
	bindBotao.Text = "Press a key..."
end)

local bindModeBotao = button(pincelPage, "Bind Mode: Toggle", 162, 92, 148, 32)
create("UIStroke", bindModeBotao, {Color = purple, Thickness = 1})
connect(bindModeBotao.Activated, function()
	bindModeToggle = not bindModeToggle
	bindModeBotao.Text = bindModeToggle and "Bind Mode: Toggle" or "Bind Mode: Hold"
	if not bindModeToggle then
		setAutoBrush(false)
	end
end)

connect(UIS.InputBegan, function(input, processado)
	if ouvindoBind then
		if input.KeyCode == Enum.KeyCode.Escape then
			ouvindoBind = false
			bindBotao.Text = "Bind: " .. bindKey.Name
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			bindKey = input.KeyCode
			ouvindoBind = false
			bindBotao.Text = "Bind: " .. bindKey.Name
		end
		return
	end
	if processado then return end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
		if bindModeToggle then
			setAutoBrush(not autoLigado)
		else
			setAutoBrush(true)
		end
	end
end)

connect(UIS.InputEnded, function(input)
	if ouvindoBind then return end
	if not bindModeToggle and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
		setAutoBrush(false)
	end
end)

local function switchPincel(texto, y, inicial, callback)
	local row = create("Frame", pincelPage, {
		Position = UDim2.fromOffset(8, y),
		Size = UDim2.fromOffset(302, 32),
		BackgroundColor3 = Color3.fromRGB(28, 28, 37),
		BorderSizePixel = 0
	})
	round(row, 7)
	create("UIStroke", row, {Color = Color3.fromRGB(55, 55, 65), Thickness = 1})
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
end

local cardVisual = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 128), Size = UDim2.fromOffset(302, 140), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardVisual, 8)
create("UIStroke", cardVisual, {Color = purple, Thickness = 1})
switchPincel("Show Range", 132, true, function(state) mostrarRange = state end)
switchPincel("Marker", 166, true, function(state) mostrarMarker = state end)
switchPincel("Landing Prediction", 200, true, function(state) predicaoLigada = state end)
switchPincel("Friend Detect", 234, false, function(state) friendDetectLigado = state end)

local cardPredict = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 268), Size = UDim2.fromOffset(302, 142), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardPredict, 8)
create("UIStroke", cardPredict, {Color = purple, Thickness = 1})
local predictModeBotao = button(pincelPage, "Predict Mode: Manual", 8, 272, 302, 32)
create("UIStroke", predictModeBotao, {Color = purple, Thickness = 1})
connect(predictModeBotao.Activated, function()
	predictManualMode = not predictManualMode
	predictModeBotao.Text = predictManualMode and "Predict Mode: Manual" or "Predict Mode: Auto-detect"
end)

local function criarSliderPincel(texto, y, minV, maxV, inicial, sufixo, cor, callback)
	local lbl = label(pincelPage, texto .. ": " .. inicial .. sufixo, 8, y, 302, 20, 12, muted)
	local fr = create("Frame", pincelPage, {
		Position = UDim2.fromOffset(8, y + 24),
		Size = UDim2.fromOffset(302, 18),
		BackgroundColor3 = Color3.fromRGB(60, 60, 60),
		BorderSizePixel = 0,
		Active = true
	})
	round(fr, 5)
	create("UIStroke", fr, {Color = purple, Thickness = 1})
	local escalaIni = (inicial - minV) / (maxV - minV)
	local fill = create("Frame", fr, {
		Size = UDim2.fromScale(escalaIni, 1),
		BackgroundColor3 = cor,
		BorderSizePixel = 0
	})
	round(fill, 5)
	local knob = create("Frame", fr, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(escalaIni, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 5
	})
	round(knob, 20)
	local hitbox = create("TextButton", fr, {
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6
	})
	local arrastando = false
	local ultimoPointerX = nil
	local pointerTouch = false
	local function atualizar(mouseX)
		local escala = math.clamp((mouseX - fr.AbsolutePosition.X) / fr.AbsoluteSize.X, 0, 1)
		local valor = math.floor(minV + escala * (maxV - minV) + 0.5)
		fill.Size = UDim2.fromScale(escala, 1)
		knob.Position = UDim2.fromScale(escala, 0.5)
		lbl.Text = texto .. ": " .. valor .. sufixo
		callback(valor)
	end
	connect(hitbox.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			arrastando = true
			pointerTouch = input.UserInputType == Enum.UserInputType.Touch
			ultimoPointerX = input.Position.X
			atualizar(input.Position.X)
		end
	end)
	connect(UIS.InputChanged, function(input)
		if arrastando and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			if input.UserInputType == Enum.UserInputType.MouseMovement and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				arrastando = false
				return
			end
			ultimoPointerX = input.Position.X
			atualizar(input.Position.X)
		end
	end)
	connect(RunService.RenderStepped, function()
		if not arrastando then return end
		local mx = pointerTouch and ultimoPointerX or UIS:GetMouseLocation().X
		if mx then atualizar(mx) end
	end)
	connect(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if arrastando then atualizar(input.Position.X) end
			arrastando = false
		end
	end)
	callback(inicial)
	return function(valor)
		local escalaU = math.clamp((valor - minV) / (maxV - minV), 0, 1)
		fill.Size = UDim2.fromScale(escalaU, 1)
		knob.Position = UDim2.fromScale(escalaU, 0.5)
		lbl.Text = texto .. ": " .. valor .. sufixo
	end
end

local atualizarSliderRange = criarSliderPincel("Range", 312, 10, 50, 25, "", purple, function(v)
	rangeValue = v
	atualizarTamanhoAnel()
end)
local atualizarSliderPredict = criarSliderPincel("Predict", 364, 4, 30, 10, " studs", green, function(v)
	predictManual = v
	if not predictManualMode then
		predictManualMode = true
		predictModeBotao.Text = "Predict Mode: Manual"
	end
end)
-- Height Range fixo em 6: sem slider, sem opcao de mudar

local cardCooldown = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 412), Size = UDim2.fromOffset(302, 40), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardCooldown, 8)
create("UIStroke", cardCooldown, {Color = purple, Thickness = 1})
local cooldownBtn = button(pincelPage, "Cooldown: 0.5s", 49, 416, 220, 28)
create("UIStroke", cooldownBtn, {Color = purple, Thickness = 1})
label(pincelPage, "Dica: o Marker mostra onde o buraco vai sair.", 8, 460, 302, 20, 11, muted).TextXAlignment=Enum.TextXAlignment.Center
local function ciclarCooldown(passo)
	cooldownIdx = cooldownIdx + passo
	if cooldownIdx > #cooldowns then cooldownIdx = 1 end
	if cooldownIdx < 1 then cooldownIdx = #cooldowns end
	cooldownBtn.Text = "Cooldown: " .. tostring(cooldowns[cooldownIdx]) .. "s"
end
connect(button(pincelPage, "-", 8, 416, 35, 28).Activated, function() ciclarCooldown(-1) end)
connect(cooldownBtn.Activated, function() ciclarCooldown(1) end)
connect(button(pincelPage, "+", 275, 416, 35, 28).Activated, function() ciclarCooldown(1) end)

local amigoCache = {}
local function ehAmigo(p)
	if not friendDetectLigado then return false end
	if amigoCache[p.UserId] ~= nil then return amigoCache[p.UserId] end
	local ok, amigo = pcall(function() return player:IsFriendsWith(p.UserId) end)
	if ok then amigoCache[p.UserId] = (amigo == true) end
	return amigoCache[p.UserId] == true
end

local MOVIMENTO_MINIMO = 3
local alvoAtual = nil

-- Velocidade REAL pelo deslocamento da posicao (funciona andando de lado,
-- independente da direcao que ela esta olhando ou da AssemblyLinearVelocity)
local registroMovimento = {}
local function velocidadeReal(p, root)
	local agora = os.clock()
	local reg = registroMovimento[p.UserId]
	if not reg then
		registroMovimento[p.UserId] = { pos = root.Position, tempo = agora, vel = root.AssemblyLinearVelocity }
		return root.AssemblyLinearVelocity
	end
	local dt = agora - reg.tempo
	if dt >= 0.03 then
		local v = (root.Position - reg.pos) / dt
		if v.Magnitude > 200 then v = root.AssemblyLinearVelocity end
		if reg.vel then reg.vel = reg.vel:Lerp(v, 0.65) else reg.vel = v end
		reg.pos = root.Position
		reg.tempo = agora
	end
	return reg.vel
end

-- Altura do root em pe conforme a skin (HipHeight + RigType), igual ao ring do Auto Grab.
-- Sem isso, skin grande (root alto) sempre parece estar no ar e o predict fica embaixo do boneco.
local offsetCache = {}
local function alturaEmPe(p, char, root)
	local c = offsetCache[p.UserId]
	if c and c.char == char then return c.offset end
	local h = 3
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and root then
		h = hum.HipHeight + root.Size.Y / 2
		if hum.RigType == Enum.HumanoidRigType.R6 then
			local leg = char:FindFirstChild("Left Leg")
			if leg then h = h + leg.Size.Y end
		end
	end
	offsetCache[p.UserId] = { char = char, offset = h }
	return h
end

local function estaSeMovendo(p, char, root, dy, alturaChao)
	local velReal = velocidadeReal(p, root)
	local velAsm = root.AssemblyLinearVelocity
	local velXZReal = Vector3.new(velReal.X, 0, velReal.Z).Magnitude
	local velXZA = Vector3.new(velAsm.X, 0, velAsm.Z).Magnitude
	local hum = char:FindFirstChildOfClass("Humanoid")
	local paradoAr = alturaChao ~= nil and alturaChao > 0.6 and velXZReal <= 4 and velXZA <= 4 and math.abs(velReal.Y) <= 4 and math.abs(velAsm.Y) <= 4
	-- Em veiculo/skate: sentado com o conjunto se movendo ja conta
	if hum and hum.SeatPart and (velXZReal > 2 or velXZA > 2) then
		return true, paradoAr
	end
	if velXZReal > MOVIMENTO_MINIMO or velXZA > MOVIMENTO_MINIMO or math.abs(velReal.Y) > MOVIMENTO_MINIMO or math.abs(velAsm.Y) > MOVIMENTO_MINIMO then
		return true, paradoAr
	end
	-- Voando parado tambem conta: pes acima do chao abaixo dele (qualquer
	-- estado/velocidade - voando parado pode nao estar em Jumping/Freefall)
	if alturaChao and alturaChao > 0.6 then
		return true, paradoAr
	end
	if dy and dy > 3 then
		return true, paradoAr
	end
	if hum then
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall then
			return true, paradoAr
		end
	end
	return false, paradoAr
end

-- So foca quem esta se movimentando: parado e ignorado, mesmo se for o mais perto.
-- Mantem o foco atual enquanto ele se mexer (so troca se outro que se move
-- estiver pelo menos 30% mais perto).
local function alvoEmMovimento()
	local meuRoot = getRoot(player.Character)
	if not meuRoot then
		alvoAtual = nil
		return nil
	end
	local melhorEntry = nil
	local atualEntry = nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character and not ehAmigo(p) then
			local r = getRoot(p.Character)
			if r then
				local d = distXZ(meuRoot.Position, r.Position)
				local alturaChao = 0
				if d <= rangeValue then
					local chaoPos = getGroundAt(p.Character, r.Position)
					alturaChao = (r.Position.Y - alturaEmPe(p, p.Character, r)) - chaoPos.Y
				end
				local dy = (r.Position.Y - alturaEmPe(p, p.Character, r)) - (meuRoot.Position.Y - alturaEmPe(player, player.Character, meuRoot))
				local movendo, paradoAr = estaSeMovendo(p, p.Character, r, dy, alturaChao)
				local alturaOk = dy >= -10 and (dy <= heightValue or not paradoAr) -- teto +6 so vale p/ parado no ar; pulando/movendo passa
				if movendo and d <= rangeValue and alturaOk then
					local entry = { p = p, char = p.Character, root = r, dist = d }
					if p == alvoAtual then atualEntry = entry end
					if not melhorEntry or d < melhorEntry.dist then melhorEntry = entry end
				end
			end
		end
	end
	if not melhorEntry then
		alvoAtual = nil
		return nil
	end
	local escolhido = melhorEntry
	if atualEntry and melhorEntry.p ~= alvoAtual and melhorEntry.dist > atualEntry.dist * 0.7 then
		escolhido = atualEntry
	end
	alvoAtual = escolhido.p
	return escolhido.p, escolhido.char, escolhido.root, escolhido.dist
end

connect(RunService.RenderStepped, function()
	local meuChar = player.Character
	local meuRoot = getRoot(meuChar)
	if not autoLigado then
		if not pincelEscondido then
			if markerPart then markerPart.Transparency = 1 end
			for _, seg in ipairs(rangeSegs) do seg.Transparency = 1 end
			pincelEscondido = true
		end
		return
	end
	if meuRoot and #rangeSegs > 0 then
		local gp = getGroundAt(meuChar, meuRoot.Position)
		local centro = Vector3.new(meuRoot.Position.X, gp.Y + 0.2, meuRoot.Position.Z)
		for i, seg in ipairs(rangeSegs) do
			local a = 2 * math.pi * (i - 1) / 32
			local posSeg = centro + Vector3.new(math.cos(a) * rangeValue, 0, math.sin(a) * rangeValue)
			seg.CFrame = CFrame.new(posSeg) * CFrame.Angles(0, -(a + math.pi / 2), 0)
			seg.Transparency = (mostrarRange and autoLigado) and 0.25 or 1
		end
		local centroTopo = centro + Vector3.new(0, heightValue, 0)
		for i, seg in ipairs(topSegs) do
			local a = 2 * math.pi * (i - 1) / 32
			local posSeg = centroTopo + Vector3.new(math.cos(a) * rangeValue, 0, math.sin(a) * rangeValue)
			seg.CFrame = CFrame.new(posSeg) * CFrame.Angles(0, -(a + math.pi / 2), 0)
			seg.Transparency = (mostrarRange and heightValue >= 1) and 0.35 or 1
		end
	end

	local alvo, char, root = alvoEmMovimento()
	if not root then
		if markerPart then markerPart.Transparency = 1 end
		setStatus("Sem alvo se movendo | limite ~" .. string.format("%.1f", distanciaEfetiva()) .. " studs")
		jaPintou = false
		predictExtra = 0
		predictRetryDist = 0
		ultimoAlvoNome = ""
		return
	end

	if alvo.Name ~= ultimoAlvoNome then
		ultimoAlvoNome = alvo.Name
		jaPintou = false
		jaPintouVoo = false
		predictExtra = 0
		predictRetryDist = 0
	end

	local velAsm = root.AssemblyLinearVelocity
	local vel = velocidadeReal(alvo, root)
	local velXZ = Vector3.new(vel.X, 0, vel.Z)
	if velXZ.Magnitude < 1 then
		local velXZA = Vector3.new(velAsm.X, 0, velAsm.Z)
		if velXZA.Magnitude >= 1 then
			vel = velAsm
			velXZ = velXZA
		end
	end
	local velocidadeXZ = velXZ.Magnitude
	local hum = char:FindFirstChildOfClass("Humanoid")
	local estado = hum and hum:GetState()
	local emVeiculo = hum ~= nil and hum.SeatPart ~= nil
	local offsetAlvo = alturaEmPe(alvo, char, root)
	local offsetPouso = offsetAlvo + (emVeiculo and 1 or 0)
	local predPos, predNormal, tempo, alturaRoot, predInst = preverAterrissagem(char, root, vel, offsetPouso)
	-- No skate/veiculo o root fica mais alto sem estar no ar: so e "no ar"
	-- pulando/caindo de verdade, ou subindo alto com velocidade vertical.
	local noAr = estado == Enum.HumanoidStateType.Jumping or estado == Enum.HumanoidStateType.Freefall or (not emVeiculo and alturaRoot > offsetAlvo + 1.0) -- parado no ar tambem conta, pela geometria
	if noAr then
		if not tempoArInicio then tempoArInicio = os.clock() end
	else
		jaPintou = false
		tempoArInicio = nil
	end
	local tempoNoAr = tempoArInicio and (os.clock() - tempoArInicio) or 0
	local velBaixaVoo = velocidadeXZ <= 4 and math.abs(vel.Y) <= 4
	local voando = (noAr and tempoNoAr > 1.0 and alturaRoot > offsetAlvo + 3) or (noAr and velBaixaVoo and alturaRoot > offsetAlvo + 0.6)
	if not voando then
		jaPintouVoo = false
	end

	local andando = (not noAr) and velocidadeXZ > 3
	local aheadPos, aheadNormal, aheadInst = nil, nil, nil
	if andando then
		local lead = math.clamp(math.max(distanciaEfetiva(), predictRetryDist + 0.1), 4, 30) -- padrao; recusou: parte da distancia que falhou +0.1
		aheadPos, aheadNormal, aheadInst = getGroundAt(char, root.Position + velXZ.Unit * lead + Vector3.new(0, offsetAlvo + 2, 0))
	end

	local flyPos, flyNormal, flyInst = nil, nil, nil
	if voando then
		local dirFly = velXZ
		if dirFly.Magnitude < 1 then
			local look = root.CFrame.LookVector
			dirFly = Vector3.new(look.X, 0, look.Z)
		end
		if dirFly.Magnitude < 0.01 then dirFly = Vector3.new(0, 0, -1) end
		local offsetFly = velocidadeXZ > 4 and math.max(distanciaEfetiva(), predictRetryDist + 0.1) or predictExtra -- parado: so anda pra frente se o ponto anterior foi recusado
		flyPos, flyNormal, flyInst = getGroundAt(char, root.Position + dirFly.Unit * offsetFly + Vector3.new(0, offsetAlvo + 2, 0))
	end

	local predForcedPos, predForcedNormal, predForcedInst = nil, nil, nil
	if noAr and not voando and predicaoLigada and predictRetryDist > 0 then
		local dirD = velXZ
		if dirD.Magnitude < 1 then
			local lookD = root.CFrame.LookVector
			dirD = Vector3.new(lookD.X, 0, lookD.Z)
		end
		if dirD.Magnitude < 0.01 then dirD = Vector3.new(0, 0, -1) end
		predForcedPos, predForcedNormal, predForcedInst = getGroundAt(char, root.Position + dirD.Unit * math.max(distanciaEfetiva(), predictRetryDist + 0.1) + Vector3.new(0, offsetAlvo + 2, 0))
	end
	local pontoMostrar = flyPos or predForcedPos or (noAr and predPos or (aheadPos or predPos))
	local pontoNormal = flyPos and flyNormal or predForcedNormal or (noAr and predNormal or (aheadNormal or predNormal))
	local pontoInst = flyPos and flyInst or predForcedInst or (noAr and predInst or (aheadInst or predInst))
	if markerPart then
		local destinoMarker = pontoMostrar + Vector3.new(0, 0.2, 0)
		if (markerPart.Position - destinoMarker).Magnitude > 6 then
			markerPart.Position = destinoMarker
		else
			markerPart.Position = markerPart.Position:Lerp(destinoMarker, 0.4)
		end
		local precisaChecar = autoLigado and (os.clock() - ultimoFitCheck >= 0.08 or not ultimoFitPos or (pontoMostrar - ultimoFitPos).Magnitude > 1)
		if precisaChecar then
			fitCache = cabeBuraco(char, pontoMostrar, pontoNormal, pontoInst, root.Position.Y - alturaRoot, noAr and "pulo" or "andar")
			ultimoFitPos = pontoMostrar
			ultimoFitCheck = os.clock()
		end
		markerPart.Color = fitCache and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(255, 60, 60)
		markerPart.Transparency = (mostrarMarker and autoLigado) and (fitCache and 0.82 or 0.78) or 1
	end

	if autoLigado and voando and flyPos and not jaPintouVoo then
		local distVoceFly = (flyPos - meuRoot.Position).Magnitude
		local okFly, motivoFly = cabeBuraco(char, flyPos, flyNormal, flyInst, root.Position.Y - alturaRoot, "pulo")
		if distVoceFly > ALCANCE_MAX then
			setStatus("Voo longe de voce (" .. math.floor(distVoceFly) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) then
			setStatus("Cooldown... (" .. alvo.Name .. " voando)")
		elseif not okFly then
			local fPosF, fNormalF = nil, nil
			if os.clock() - ultimoBuscaTempo >= 0.15 then
				ultimoBuscaTempo = os.clock()
				fPosF, fNormalF = buscarLocalValido(char, root, flyPos, velXZ, 0, root.Position.Y - alturaRoot, "pulo")
			end
			if fPosF then
				ultimoPaint = os.clock()
				if markerPart then markerPart.Position = fPosF + Vector3.new(0, 0.2, 0) end
				setStatus("Voo ajustado p/ local valido!")
				task.spawn(function()
					if pintarPosicao(fPosF, fNormalF, "Voo ajustado de " .. alvo.Name, root, "pulo") then jaPintouVoo = true end
				end)
			else
				setStatus("Chao do voo invalido: " .. motivoFly)
			end
		else
			ultimoPaint = os.clock()
			setStatus("Pintando embaixo do voo de " .. alvo.Name .. "!")
			task.spawn(function()
				if pintarPosicao(flyPos, flyNormal, "Embaixo do voo de " .. alvo.Name, root, "pulo") then jaPintouVoo = true end
				end)
		end
	elseif autoLigado and noAr and not voando and not jaPintou then
		local distPontoAlvo = distXZ(predPos, root.Position)
		local dist3DPonto = (predPos - root.Position).Magnitude
		local distVocePonto = meuRoot and (predPos - meuRoot.Position).Magnitude or 9999
		local okPred, motivoPred = cabeBuraco(char, predPos, predNormal, predInst, root.Position.Y - alturaRoot, "pulo")
		if distVocePonto > ALCANCE_MAX then
			setStatus("Pouso longe de voce (" .. math.floor(distVocePonto) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) then
			setStatus("Cooldown... (" .. alvo.Name .. " no ar)")
		elseif not okPred then
			local fPosP, fNormalP = nil, nil
			if os.clock() - ultimoBuscaTempo >= 0.15 then
				ultimoBuscaTempo = os.clock()
				fPosP, fNormalP = buscarLocalValido(char, root, predPos, velXZ, (predictRetryDist > 0) and math.max(distPontoAlvo, distanciaEfetiva(), predictRetryDist + 0.1) or math.min(distPontoAlvo, distanciaEfetiva()), root.Position.Y - alturaRoot, "pulo")
			end
			if fPosP then
				ultimoPaint = os.clock()
				if markerPart then markerPart.Position = fPosP + Vector3.new(0, 0.2, 0) end
				setStatus("Pouso ajustado p/ local valido!")
				task.spawn(function()
					if pintarPosicao(fPosP, fNormalP, "Pouso ajustado de " .. alvo.Name, root, "pulo") then jaPintou = true end
				end)
			else
				setStatus("Pouso em estrutura invalida: " .. motivoPred)
			end
		elseif predicaoLigada and (predictRetryDist > 0 or (distPontoAlvo < distanciaEfetiva() and dist3DPonto < 12)) then
			-- Recusa anterior ou pouso perto: recalcula a partir da distancia que
			-- falhou, +0.1 a cada recusa, ate o servidor aceitar.
			local dirVel = velXZ
			if dirVel.Magnitude < 1 then
				local look = root.CFrame.LookVector
				dirVel = Vector3.new(look.X, 0, look.Z)
			end
			if dirVel.Magnitude < 0.01 then dirVel = Vector3.new(0, 0, -1) end
			dirVel = dirVel.Unit
			local distLimite = math.max(distanciaEfetiva(), predictRetryDist + 0.1)
			local limitePos, limiteNormal, limiteInst = getGroundAt(char, root.Position + dirVel * distLimite + Vector3.new(0, offsetAlvo + 2, 0))
			local distVoceLimite = meuRoot and (limitePos - meuRoot.Position).Magnitude or 9999
			local okLim, motivoLim = cabeBuraco(char, limitePos, limiteNormal, limiteInst, root.Position.Y - alturaRoot, "pulo")
			if distVoceLimite <= ALCANCE_MAX and okLim then
				ultimoPaint = os.clock()
				setStatus("Pintando no limite de " .. alvo.Name .. "!")
				task.spawn(function()
					if pintarPosicao(limitePos, limiteNormal, "No limite de " .. alvo.Name, root, "andar") then jaPintou = true end
				end)
			else
				local fPosL, fNormalL = buscarLocalValido(char, root, limitePos, dirVel, (predictRetryDist > 0) and distLimite or math.max(4, distanciaEfetiva() - 2), root.Position.Y - alturaRoot, "pulo")
				if fPosL then
					ultimoPaint = os.clock()
					if markerPart then markerPart.Position = fPosL + Vector3.new(0, 0.2, 0) end
					setStatus("Limite ajustado p/ local valido!")
					task.spawn(function()
						if pintarPosicao(fPosL, fNormalL, "Limite ajustado de " .. alvo.Name, root, "andar") then jaPintou = true end
					end)
				else
					setStatus("Limite invalido: " .. tostring(motivoLim))
				end
			end
		else
			ultimoPaint = os.clock()
			setStatus("Pintando no pouso de " .. alvo.Name .. "!")
			task.spawn(function()
				if pintarPosicao(predPos, predNormal, "Pouso previsto de " .. alvo.Name, root, "pulo") then jaPintou = true end
				end)
		end
	elseif autoLigado and andando and aheadPos then
		local okAhead, motivoAhead = cabeBuraco(char, aheadPos, aheadNormal, aheadInst, root.Position.Y - alturaRoot, "andar")
		local paintPos, paintNormal = aheadPos, aheadNormal
		if not okAhead and os.clock() - ultimoBuscaTempo >= 0.1 then
			ultimoBuscaTempo = os.clock()
			local fPosW, fNormalW = buscarLocalValido(char, root, aheadPos, velXZ.Unit, (predictRetryDist > 0) and lead or math.max(4, distanciaEfetiva() - 2), root.Position.Y - alturaRoot, "andar")
			if fPosW then
				paintPos, paintNormal = fPosW, fNormalW
				okAhead = true
				if markerPart then markerPart.Position = fPosW + Vector3.new(0, 0.2, 0) end
			end
		end
		local distVocePonto = (paintPos - meuRoot.Position).Magnitude
		if distVocePonto > ALCANCE_MAX then
			setStatus("Frente longe de voce (" .. math.floor(distVocePonto) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) then
			setStatus("Cooldown... (" .. alvo.Name .. " andando)")
		elseif not okAhead then
			setStatus("Frente em estrutura invalida: " .. motivoAhead)
		elseif ultimoPaintPos and (paintPos - ultimoPaintPos).Magnitude <= 6 then
			setStatus(alvo.Name .. " andando - buraco ja na frente")
		else
			ultimoPaint = os.clock()
			setStatus("Pintando na frente de " .. alvo.Name .. "!")
			task.spawn(function()
				local sucesso = pintarPosicao(paintPos, paintNormal, "Na frente de " .. alvo.Name, root, "andar")
				if sucesso then
					ultimoPaintPos = paintPos
				end
			end)
		end
	elseif noAr then
		setStatus(alvo.Name .. " no ar - pouso em " .. string.format("%.2f", tempo) .. "s")
	elseif andando then
		setStatus(alvo.Name .. " andando pra frente")
	else
		setStatus(alvo.Name .. " no chao - aguardando pulo")
	end
end)




env.YangPincelConfig = {
	get = function()
		return {
			Friend = friendDetectLigado, ShowRange = mostrarRange, Marker = mostrarMarker,
			Landing = predicaoLigada, Range = rangeValue, Height = heightValue,
			CooldownIdx = cooldownIdx, PredictManualMode = predictManualMode,
			PredictManual = predictManual, BindKey = bindKey.Name, BindToggle = bindModeToggle,
			LimiteMin = limiteMin, LimiteMax = limiteMax
		}
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.Friend) == "boolean" then friendDetectLigado = cfg.Friend end
		if type(cfg.ShowRange) == "boolean" then mostrarRange = cfg.ShowRange end
		if type(cfg.Marker) == "boolean" then mostrarMarker = cfg.Marker end
		if type(cfg.Landing) == "boolean" then predicaoLigada = cfg.Landing end
		if type(cfg.Range) == "number" then rangeValue = math.clamp(cfg.Range, 10, 50); if atualizarSliderRange then atualizarSliderRange(rangeValue) end; atualizarTamanhoAnel() end
		if type(cfg.Height) == "number" then heightValue = math.clamp(cfg.Height, 0, 40) end
		if type(cfg.CooldownIdx) == "number" then
			cooldownIdx = math.clamp(math.floor(cfg.CooldownIdx), 1, #cooldowns)
			cooldownBtn.Text = "Cooldown: " .. tostring(cooldowns[cooldownIdx]) .. "s"
		end
		if type(cfg.PredictManualMode) == "boolean" then
			predictManualMode = cfg.PredictManualMode
			predictModeBotao.Text = predictManualMode and "Predict Mode: Manual" or "Predict Mode: Auto-detect"
		end
		if type(cfg.PredictManual) == "number" then predictManual = math.clamp(cfg.PredictManual, 4, 30); if atualizarSliderPredict then atualizarSliderPredict(predictManual) end end
		if type(cfg.BindToggle) == "boolean" then
			bindModeToggle = cfg.BindToggle
			bindModeBotao.Text = bindModeToggle and "Bind Mode: Toggle" or "Bind Mode: Hold"
		end
		if type(cfg.BindKey) == "string" then
			local kc = Enum.KeyCode[cfg.BindKey]
			if kc then bindKey = kc; bindBotao.Text = "Bind: " .. bindKey.Name end
		end
		if type(cfg.LimiteMin) == "number" then limiteMin = cfg.LimiteMin end
		if type(cfg.LimiteMax) == "number" then limiteMax = cfg.LimiteMax end
		autoLigado = false
		atualizarTextoAutoBrush()
	end
}
env.YangPincelCleanup = function()
	autoLigado = false
	for _, seg in ipairs(rangeSegs) do
		if seg then seg:Destroy() end
	end
	table.clear(rangeSegs)
	if markerPart then markerPart:Destroy() end
	table.clear(registroMovimento)
	table.clear(amigoCache)
	env.YangPincelCleanup = nil
end
end)()


