local env = getgenv and getgenv() or _G
local S = env.PhantomShared
local frame = S.frame
local gui = S.gui
local sidebar = S.sidebar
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
local TweenService = S.TweenService
local player = S.player
-- POOL TRAJECTORY (aba nova, indice 9) - guia real do jogo estendido, so na mira
;(function()
-- Pool Trajectory v2 (do zero, so objetos identificados no Dex/dump)
-- Branca: model Balls.White (PrimaryPart Color). Feltro: Model.Table.Cube.295.
-- Mira: workspace.SnookerGuide.Part (LookVector == cue->guia, verificado em dump).
-- Vez: atributo ShooterId do Snooker == meu UserId (fallback texto Timer.Turn).
-- Cores: AMARELO = minha bola. BRANCO = bola atingida.
-- Linha unica: a do jogo (SnookerGuide) estendida ate a cacapa. So na mira; rolando esconde tudo.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local poolPage = frame:FindFirstChild("PoolPage")
if env.PhantomPoolCleanup then pcall(env.PhantomPoolCleanup) end

local CONFIG = {
	Enabled = true,
	ShowObject = true,
	PocketExtra = 0.32,
	CueStubLen = 1.2, -- pedaco curto da branca apos o contato (tamanho do desenho)
	CueStubLen = 1.2, -- pedaco curto da branca apos o contato (tamanho do desenho)
	MaxBounces = 4,
}

local BALL_R = 0.18
local XMIN, XMAX, ZMIN, ZMAX = 0, 0, 0, 0
local bolasLocais = {}
local pocketsLocais = {}
local limitesCache = {}

-- SEGMENTOS (pool reutilizavel, sem criar/destruir parts por frame)
if workspace:FindFirstChild("PoolTrajectoryParts") then
	workspace.PoolTrajectoryParts:Destroy()
end
local pastaSeg = Instance.new("Folder")
pastaSeg.Name = "PoolTrajectoryParts"
pastaSeg.Parent = workspace
local segmentos = {}
for i = 1, 96 do
	local p = Instance.new("Part")
	p.Name = "Seg" .. i
	p.Size = Vector3.new(0.09, 0.09, 1)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 255, 255)
	p.Transparency = 1
	p.Parent = pastaSeg
	table.insert(segmentos, p)
end
local cursorSeg = 1
local tudoEscondido = true
local function esconderTudo()
	if tudoEscondido then return end
	for _, s in ipairs(segmentos) do s.Transparency = 1 end
	cursorSeg = 1
	tudoEscondido = true
end
local function desenhar(pontos, cor)
	for i = 1, #pontos - 1 do
		local seg = segmentos[cursorSeg]
		cursorSeg = cursorSeg + 1
		if not seg then return end
		local a, b = pontos[i], pontos[i + 1]
		local tam = (b - a).Magnitude
		if tam < 0.05 then
			seg.Transparency = 1
		else
			seg.Size = Vector3.new(0.09, 0.09, tam)
			seg.CFrame = CFrame.new((a + b) / 2, b)
			seg.Color = cor
			seg.Transparency = 0.25
			tudoEscondido = false
		end
	end
end
local function flatten(v) return Vector3.new(v.X, 0, v.Z) end

-- MESAS: Snookers > Snooker x2. Feltro = Model.Table.Cube.295 (verde).
local mesasCache = {}
local mesaAtual = nil
local guiaPart = nil
local ultimaColeta = -999

local function montarEntrada(snooker)
	local ballsF = snooker:FindFirstChild("Balls")
	local felt = nil
	local model = snooker:FindFirstChild("Model")
	local tableF = model and model:FindFirstChild("Table")
	if tableF then felt = tableF:FindFirstChild("Cube.295") end
	if not felt then felt = snooker:FindFirstChild("Cube.295", true) end
	return { snooker = snooker, ballsF = ballsF, felt = felt, mushh = snooker:FindFirstChild("Mushh"), bolas = {} }
end

local function coletarMesas()
	local mesas = {}
	local pasta = workspace:FindFirstChild("Snookers", true)
	if pasta then
		for _, filho in ipairs(pasta:GetChildren()) do
			if filho:IsA("Model") then table.insert(mesas, montarEntrada(filho)) end
		end
	end
	return mesas
end

local function souParticipante(entry)
	local parts = entry.snooker:GetAttribute("SnookerParticipants")
	if type(parts) == "string" then
		return parts:find(tostring(player.UserId), 1, true) ~= nil
	end
	return entry.snooker:GetAttribute("ShooterId") == player.UserId
end

local function selecionarMesa()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if mesaAtual and souParticipante(mesaAtual) then return mesaAtual end
	for i, m in ipairs(mesasCache) do
		m.indice = i
		if souParticipante(m) then mesaAtual = m; return mesaAtual end
	end
	local melhor, melhorDist = nil, math.huge
	for i, m in ipairs(mesasCache) do
		m.indice = i
		local ref = m.mushh or m.felt
		if root and ref then
			local d = (ref.Position - root.Position).Magnitude
			if d < melhorDist then melhorDist = d; melhor = m end
		end
	end
	mesaAtual = melhor or mesasCache[1]
	return mesaAtual
end

-- BOLAS da mesa selecionada. Branca = model chamado White (filho "White" das
-- listradas NAO conta: olhamos o NOME DO MODEL, nunca descendentes).
local function coletarBolas(entry)
	local bolas = {}
	if not entry.ballsF then return bolas end
	for _, modelo in ipairs(entry.ballsF:GetChildren()) do
		if modelo:IsA("Model") then
			local pp = modelo.PrimaryPart or modelo:FindFirstChild("Color", true)
			if pp and pp:IsA("BasePart") then
				table.insert(bolas, {
					model = modelo,
					part = pp,
					ehBranca = (string.lower(modelo.Name):find("white") ~= nil),
				})
			end
		end
	end
	return bolas
end

local function encontrarGuia()
	local m = workspace:FindFirstChild("SnookerGuide")
	if not m then return nil end
	return m:FindFirstChild("Part", true) or m:FindFirstChildWhichIsA("BasePart", true)
end

-- VEZ: atributo ShooterId (identificado no dump). Fallback: texto Timer.Turn.
local ultimaVezCheck = -999
local minhaVezCache = false
local function detectarMinhaVez(entry)
	local agora = os.clock()
	if agora - ultimaVezCheck < 0.25 then return minhaVezCache end
	ultimaVezCheck = agora
	local sid = entry.snooker:GetAttribute("ShooterId")
	if sid ~= nil then
		minhaVezCache = (sid == player.UserId)
		return minhaVezCache
	end
	local sname = entry.snooker:GetAttribute("ShooterName")
	if sname ~= nil then
		minhaVezCache = (sname == player.Name)
		return minhaVezCache
	end
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local sg = gui and gui:FindFirstChild("Snooker")
	local timer = sg and sg:FindFirstChild("Turn", true)
	if timer and timer:IsA("TextLabel") then
		local txt = timer.Text or ""
		if txt ~= "" then
			minhaVezCache = (txt:find(player.Name, 1, true) ~= nil)
			return minhaVezCache
		end
	end
	minhaVezCache = false
	return minhaVezCache
end

-- LIMITES: raios do centro do Cube.295 ate as tabelas (Cube.297/298), na altura
-- da bola. Nunca usa Mushh (logo) nem Barrier (caixa gigante).
-- FASE DE COLOCAR A BOLA (ball-in-hand apos encaçapar a branca): nao desenha.
local ultimaColocScan = -999
local colocScanCache = false
local function detectandoColocacao(entry, cuePart)
	local agora = os.clock()
	if agora - ultimaColocScan >= 0.25 then
		ultimaColocScan = agora
		colocScanCache = false
		if entry.snooker:GetAttribute("SnookerBusy") == true then
			colocScanCache = true
		else
			for k, v in pairs(entry.snooker:GetAttributes()) do
				local lk = string.lower(tostring(k))
				if lk:find("place") or lk:find("ballin") or lk:find("hand") or lk:find("scratch") or lk:find("respot") then
					if v == true or (type(v) == "string" and v ~= "") or (type(v) == "number" and v ~= 0) then
						colocScanCache = true
						break
					end
				end
			end
			if not colocScanCache then
				local gui = player:FindFirstChildOfClass("PlayerGui")
				local sg = gui and gui:FindFirstChild("Snooker")
				if sg then
					for _, d in ipairs(sg:GetDescendants()) do
						if d:IsA("TextLabel") then
							local t = string.lower(d.Text or "")
							if t:find("place") or t:find("ball in hand") or t:find("coloque") or t:find("posicion") then
								colocScanCache = true
								break
							end
						end
					end
				end
			end
		end
	end
	if colocScanCache then return true end
	local felt = entry.felt
	local topY = felt.Position.Y + math.abs(felt.CFrame.UpVector.Y) * felt.Size.Y / 2
	if cuePart.Position.Y - (topY + BALL_R) > 0.55 then return true end
	local okM, mouse = pcall(function() return player:GetMouse() end)
	if okM and mouse and mouse.Hit then
		if (mouse.Hit.Position - cuePart.Position).Magnitude < 0.7 then return true end
	end
	return false
end

local function calcularLimites(entry)
	local felt = entry.felt
	local cf = felt.CFrame
	-- Sem raycast: objetos invisiveis sobre a mesa (Camera/Barrier) encolhiam o limite.
	-- Limite = borda do feltro (Cube.295) menos a faixa da tabela e o raio da bola.
	local CUSHION = 0.5
	local ix = felt.Size.X / 2 - CUSHION - BALL_R
	local iz = felt.Size.Z / 2 - CUSHION - BALL_R
	local lim = { xmin = -ix, xmax = ix, zmin = -iz, zmax = iz }
	for _, b in ipairs(entry.bolas) do
		if b.part.Parent then
			local lp = cf:PointToObjectSpace(b.part.Position)
			lim.xmin = math.min(lim.xmin, lp.X)
			lim.xmax = math.max(lim.xmax, lp.X)
			lim.zmin = math.min(lim.zmin, lp.Z)
			lim.zmax = math.max(lim.zmax, lp.Z)
		end
	end
	lim.xmax = math.min(lim.xmax, felt.Size.X / 2 - BALL_R)
	lim.xmin = math.max(lim.xmin, -(felt.Size.X / 2 - BALL_R))
	lim.zmax = math.min(lim.zmax, felt.Size.Z / 2 - BALL_R)
	lim.zmin = math.max(lim.zmin, -(felt.Size.Z / 2 - BALL_R))
		return lim
end

-- MIRA: SnookerGuide.Part. No dump, guiaLook == vetor cue->guia em todas as
-- amostras, e ele fica a 1.7-4.6 studs da branca SO quando mirando.
local ultimaDirecao = nil
local function direcaoDaMira(cuePart)
	-- Direcao do mouse (input real): desempate se o guia estiver espelhado nesta mesa.
	local mouseDir = nil
	local okM, mouse = pcall(function() return player:GetMouse() end)
	if okM and mouse and mouse.Hit then
		local md = flatten(mouse.Hit.Position - cuePart.Position)
		if md.Magnitude > 2 then mouseDir = md.Unit end
	end
	if guiaPart and guiaPart.Parent then
		local paraGuia = flatten(guiaPart.Position - cuePart.Position)
		local look = flatten(guiaPart.CFrame.LookVector)
		if paraGuia.Magnitude < 8 and look.Magnitude > 0.1 then
			local lookU = look.Unit
			local paraU = lookU
			if paraGuia.Magnitude > 0.1 then paraU = paraGuia.Unit end
			if lookU:Dot(paraU) > 0.90 then
				ultimaDirecao = lookU -- guia integro: direcao exata dele, sem desvio do mouse
			elseif mouseDir then
				if lookU:Dot(mouseDir) >= paraU:Dot(mouseDir) then
					ultimaDirecao = lookU
				else
					ultimaDirecao = paraU
				end
			elseif lookU:Dot(paraU) > 0.85 then
				ultimaDirecao = lookU
			else
				ultimaDirecao = paraU
			end
			return ultimaDirecao
		end
		return nil -- guia longe/parado: nao esta mirando
	end
	if mouseDir then
		ultimaDirecao = mouseDir
		return ultimaDirecao
	end
	if ultimaDirecao then return ultimaDirecao end
	return nil
end

-- Primeiro evento geometrico (parede/bola/cacapa) a partir de pos+direcao.
-- Cacapa so ganha se o CENTRO dela estiver antes do contato com bola e a ate
-- 1 stud alem da parede; senao a linha segue a mira ate tabela/bola (sem snap).
local function primeiroEvento(inicio, d, ignorarInst)
	local pos = Vector3.new(math.clamp(inicio.X, XMIN, XMAX), 0, math.clamp(inicio.Z, ZMIN, ZMAX))
	local tWall = math.huge
	if d.X > 0.001 then
		local t = (XMAX - pos.X) / d.X
		if t > 0 and t < tWall then tWall = t end
	elseif d.X < -0.001 then
		local t = (XMIN - pos.X) / d.X
		if t > 0 and t < tWall then tWall = t end
	end
	if d.Z > 0.001 then
		local t = (ZMAX - pos.Z) / d.Z
		if t > 0 and t < tWall then tWall = t end
	elseif d.Z < -0.001 then
		local t = (ZMIN - pos.Z) / d.Z
		if t > 0 and t < tWall then tWall = t end
	end
	local tBall = math.huge
	local hitBall = nil
	for _, b in ipairs(bolasLocais) do
		if b.inst ~= ignorarInst then
			local oc = pos - b.pos
			local proj = d:Dot(oc)
			if proj < 0 then
				local disc = proj * proj - (oc:Dot(oc) - (BALL_R * 2) ^ 2)
				if disc >= 0 then
					local t = -proj - math.sqrt(disc)
					if t > 0.02 and t < tBall then tBall = t; hitBall = b end
				end
			end
		end
	end
	local CAP = 1.15
	local pocketHit = nil
	local pocketProj = math.huge
	for _, pk in ipairs(pocketsLocais) do
		local oc = pk - pos
		local proj = d:Dot(oc)
		if proj > 0 then
			local perpSq = oc:Dot(oc) - proj * proj
			if perpSq >= 0 and perpSq <= CAP * CAP and proj < pocketProj then
				pocketProj = proj
				pocketHit = pk
			end
		end
	end
	if pocketHit and (not hitBall or pocketProj <= tBall) and pocketProj <= tWall + 2.2 then
		-- Fim no ponto mais proximo do centro NO proprio raio: desliza junto com a mira
		-- (sem snap pro centro, que prendia a linha na cacapa ao mover pouco o taco).
		return pos + d * pocketProj, nil, "cacapa"
	end
	if hitBall and tBall <= tWall then
		return pos + d * tBall, hitBall, "bola"
	end
	if tWall < math.huge then
		return pos + d * tWall, nil, "parede"
	end
	return pos, nil, "parede"
end

-- Estende a linha REAL do jogo (direcao do SnookerGuide) ate cacapa/tabela,
-- rebatendo so nas paredes. Nao inventa desvio: se pegar bola, segue reto (como o guia).
local function estender(inicio, d0, ignorarInst)
	local pos = Vector3.new(math.clamp(inicio.X, XMIN, XMAX), 0, math.clamp(inicio.Z, ZMIN, ZMAX))
	local pontos = { pos }
	local d = d0
	local hitBall = nil
	local contato = nil
	local fimTipo = "parede"
	local bouncesWall = 0
	for _ = 1, 8 do
		local tWall = math.huge
		local eixo = nil
		if d.X > 0.001 then
			local t = (XMAX - pos.X) / d.X
			if t > 0 and t < tWall then tWall = t; eixo = "x" end
		elseif d.X < -0.001 then
			local t = (XMIN - pos.X) / d.X
			if t > 0 and t < tWall then tWall = t; eixo = "x" end
		end
		if d.Z > 0.001 then
			local t = (ZMAX - pos.Z) / d.Z
			if t > 0 and t < tWall then tWall = t; eixo = "z" end
		elseif d.Z < -0.001 then
			local t = (ZMIN - pos.Z) / d.Z
			if t > 0 and t < tWall then tWall = t; eixo = "z" end
		end
		local CAP = 1.15
		local pocketHit = nil
		local pocketProj = math.huge
		for _, pk in ipairs(pocketsLocais) do
			local oc = pk - pos
			local proj = d:Dot(oc)
			if proj > 0 then
				local perpSq = oc:Dot(oc) - proj * proj
				if perpSq >= 0 and perpSq <= CAP * CAP and proj < pocketProj then
					pocketProj = proj
					pocketHit = pk
				end
			end
		end
		local tBall = math.huge
		local ballHit = nil
		if not hitBall then
			for _, b in ipairs(bolasLocais) do
				if b.inst ~= ignorarInst then
					local oc = pos - b.pos
					local proj = d:Dot(oc)
					if proj < 0 then
						local disc = proj * proj - (oc:Dot(oc) - (BALL_R * 2) ^ 2)
						if disc >= 0 then
							local t = -proj - math.sqrt(disc)
							if t > 0.02 and t < tBall then tBall = t; ballHit = b end
						end
					end
				end
			end
		end
		if pocketHit and (not ballHit or pocketProj <= tBall) and pocketProj <= tWall + 2.2 then
			table.insert(pontos, pos + d * pocketProj)
			fimTipo = "cacapa"
			break
		end
		if ballHit and tBall <= tWall then
			local c = pos + d * tBall
			table.insert(pontos, c)
			hitBall = ballHit
			contato = c
			fimTipo = "bola"
			pos = c + d * 0.05
		elseif tWall < math.huge then
			local w = pos + d * tWall
			table.insert(pontos, w)
			fimTipo = "parede"
			bouncesWall = bouncesWall + 1
			if bouncesWall >= CONFIG.MaxBounces then break end
			if eixo == "x" then d = Vector3.new(-d.X, 0, d.Z) else d = Vector3.new(d.X, 0, -d.Z) end
			pos = w + d * 0.05
		else
			break
		end
	end
	return pontos, hitBall, contato, fimTipo
end

local function paraMundo(entry, pontosLocais, alturaY)
	local out = {}
	local cf = entry.felt.CFrame
	for _, p in ipairs(pontosLocais) do
		local w = cf:PointToWorldSpace(Vector3.new(p.X, 0, p.Z))
		table.insert(out, Vector3.new(w.X, alturaY, w.Z))
	end
	return out
end

-- TEMPO REAL: trilha observada + velocidade observada (sem prever fisica)
local trilhas = {}
local ultimoAimTempo = -999
local lastAlvoPrint = nil
local lastAlvoPrintT = 0
local function limparTrilhas()
	for _, tr in pairs(trilhas) do tr.pontos = {} end
end
local function desenharTrilha(part, cor)
	local tr = trilhas[part]
	if not tr or #tr.pontos < 2 then return end
	desenhar(tr.pontos, cor)
end
local function registrarMovimento(entry, agora)
	local algum = false
	for _, b in ipairs(entry.bolas) do
		local part = b.part
		if part.Parent then
			local tr = trilhas[part]
			if not tr then
				tr = { pontos = {}, posAnt = part.Position, tAnt = agora, dir = nil, moving = false, paradoDesde = agora, inicioMov = 0 }
				trilhas[part] = tr
			end
			local dt = agora - tr.tAnt
			if dt > 0.001 then
				local delta = part.Position - tr.posAnt
				local vel = delta.Magnitude / dt
				if vel > 1.5 then
					if not tr.moving then tr.inicioMov = agora end
					tr.moving = true
					tr.paradoDesde = nil
					algum = true
					if delta.Magnitude > 0.02 then
						local f = flatten(delta)
						if f.Magnitude > 0.001 then tr.dir = f.Unit end
					end
					local ult = tr.pontos[#tr.pontos]
					if not ult or (part.Position - ult).Magnitude > 0.15 then
						table.insert(tr.pontos, Vector3.new(part.Position.X, part.Position.Y + 0.03, part.Position.Z))
						if #tr.pontos > 42 then table.remove(tr.pontos, 1) end
					end
				else
					tr.moving = false
					if not tr.paradoDesde then tr.paradoDesde = agora end
				end
				tr.posAnt = part.Position
				tr.tAnt = agora
			end
		end
	end
	return algum
end
local function projetar(entry, part, dirWorld, cor, alturaY, maxLen)
	if not dirWorld then return end
	local lp = entry.felt.CFrame:PointToObjectSpace(part.Position)
	local inicio = Vector3.new(lp.X, 0, lp.Z)
	local dl3 = entry.felt.CFrame:VectorToObjectSpace(dirWorld)
	local dl = Vector3.new(dl3.X, 0, dl3.Z)
	if dl.Magnitude < 0.01 then return end
	local fim = primeiroEvento(inicio, dl.Unit, part)
	if maxLen and (fim - inicio).Magnitude > maxLen then
		fim = inicio + dl.Unit * maxLen
	end
	desenhar(paraMundo(entry, { inicio, fim }, alturaY), cor)
end

-- Controles na aba Pool do hub
local tituloPool = label(poolPage, "Sinuca", 8, 0, 302, 25, 19, purple)
tituloPool.TextXAlignment = Enum.TextXAlignment.Center
local divPool = create("Frame", poolPage, {Position = UDim2.fromOffset(48, 27), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0})
create("UIGradient", divPool, {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local statusCard = create("Frame", poolPage, {Position = UDim2.fromOffset(8, 34), Size = UDim2.fromOffset(302, 38), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(statusCard, 8)
create("UIStroke", statusCard, {Color = purple, Thickness = 1})
local statusLabel = label(statusCard, "Mesa: -", 10, 9, 282, 20, 13, white)
statusLabel.TextXAlignment = Enum.TextXAlignment.Center
local btnEnabled = button(poolPage, "Sinuca: ON", 8, 80, 302, 38)
btnEnabled.BackgroundColor3 = Color3.fromRGB(25, 100, 65)
create("UIStroke", btnEnabled, {Color = purple, Thickness = 1})
connect(btnEnabled.Activated, function()
	CONFIG.Enabled = not CONFIG.Enabled
	btnEnabled.Text = CONFIG.Enabled and "Sinuca: ON" or "Sinuca: OFF"
	btnEnabled.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
	if not CONFIG.Enabled then esconderTudo() end
end)
local btnObjeto = button(poolPage, "Object Ball: ON", 8, 124, 302, 38)
btnObjeto.BackgroundColor3 = Color3.fromRGB(25, 100, 65)
create("UIStroke", btnObjeto, {Color = purple, Thickness = 1})
connect(btnObjeto.Activated, function()
	CONFIG.ShowObject = not CONFIG.ShowObject
	btnObjeto.Text = CONFIG.ShowObject and "Object Ball: ON" or "Object Ball: OFF"
	btnObjeto.BackgroundColor3 = CONFIG.ShowObject and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
end)
local hintPool1 = label(poolPage, "Linha so na mira (guia real do jogo estendida ate a cacapa).", 8, 170, 302, 34, 11, muted)
hintPool1.TextXAlignment = Enum.TextXAlignment.Center
hintPool1.TextWrapped = true
local hintPool2 = label(poolPage, "Branca: sua bola. Branco: bola atingida ate a cacapa.", 8, 206, 302, 34, 11, muted)
hintPool2.TextXAlignment = Enum.TextXAlignment.Center
hintPool2.TextWrapped = true

-- LOOP
local loopConn = RunService.RenderStepped:Connect(function()
	if not CONFIG.Enabled then return end
	local agora = os.clock()
	if agora - ultimaColeta >= 1 then
		ultimaColeta = agora
		mesasCache = coletarMesas()
		selecionarMesa()
		if mesaAtual then mesaAtual.bolas = coletarBolas(mesaAtual) end
		guiaPart = encontrarGuia()
	end
	if not mesaAtual or not mesaAtual.felt then esconderTudo(); return end
	local entry = mesaAtual
	local cuePart = nil
	for _, b in ipairs(entry.bolas) do
		if b.ehBranca and b.part.Parent then cuePart = b.part; break end
	end
	if not cuePart then esconderTudo(); return end
	if not poolPage.Parent then
		if loopConn then loopConn:Disconnect() end
		if pastaSeg.Parent then pastaSeg:Destroy() end
		return
	end
	if not poolPage.Visible then esconderTudo(); return end
	BALL_R = math.clamp(cuePart.Size.Y / 2, 0.1, 0.4)
	local limites = limitesCache[entry.felt]
	if not limites then
		limites = calcularLimites(entry)
		limitesCache[entry.felt] = limites
	end
	XMIN, XMAX, ZMIN, ZMAX = limites.xmin, limites.xmax, limites.zmin, limites.zmax
	bolasLocais = {}
	for _, b in ipairs(entry.bolas) do
		if b.part.Parent then
			local lp = entry.felt.CFrame:PointToObjectSpace(b.part.Position)
			table.insert(bolasLocais, { inst = b.part, pos = Vector3.new(lp.X, 0, lp.Z), model = b.model })
		end
	end
	local hx = entry.felt.Size.X / 2
	local hz = entry.felt.Size.Z / 2
	pocketsLocais = {
		Vector3.new(-hx, 0, -hz),
		Vector3.new(hx, 0, -hz),
		Vector3.new(-hx, 0, hz),
		Vector3.new(hx, 0, hz),
		Vector3.new(0, 0, -hz),
		Vector3.new(0, 0, hz),
	}
	local alturaY = cuePart.Position.Y + 0.02
	local algumMovendo = registrarMovimento(entry, agora)
	local meuTurno = detectarMinhaVez(entry)
	local statusTxt = "Mesa: " .. tostring(entry.indice or "?") .. "/" .. tostring(#mesasCache) .. (meuTurno and " - sua vez" or " - aguardando vez")
	if statusLabel.Text ~= statusTxt then statusLabel.Text = statusTxt end
	if algumMovendo then
		-- Rolando: nao desenha nada. Linha so na mira, antes da tacada.
		esconderTudo()
		return
	end

	if not meuTurno then
		local trCue0 = trilhas[cuePart]
		if trCue0 and trCue0.paradoDesde and agora - trCue0.paradoDesde > 1.5 then limparTrilhas() end
		esconderTudo()
		return
	end
	if detectandoColocacao(entry, cuePart) then esconderTudo(); return end
	local aimWorld = direcaoDaMira(cuePart)
	if not aimWorld then
		local trCue0 = trilhas[cuePart]
		if trCue0 and trCue0.paradoDesde and agora - trCue0.paradoDesde > 1.5 then limparTrilhas() end
		esconderTudo()
		return
	end
	-- MIRANDO: so geometria ate o primeiro contato (fato, nao desvio chutado)
	limparTrilhas()
	ultimoAimTempo = agora
	esconderTudo()
	local dirLocal3 = entry.felt.CFrame:VectorToObjectSpace(aimWorld)
	local dirLocal = Vector3.new(dirLocal3.X, 0, dirLocal3.Z)
	if dirLocal.Magnitude < 0.01 then return end
	dirLocal = dirLocal.Unit
	local cueLocal3 = entry.felt.CFrame:PointToObjectSpace(cuePart.Position)
	local cuePos = Vector3.new(cueLocal3.X, 0, cueLocal3.Z)
	local fimCue, hitBall = primeiroEvento(cuePos, dirLocal, cuePart)
	if hitBall then
		desenhar(paraMundo(entry, { cuePos, fimCue }, alturaY), Color3.fromRGB(255, 255, 255))
		local segGhost = segmentos[cursorSeg]
		cursorSeg = cursorSeg + 1
		if segGhost then
			local gw = entry.felt.CFrame:PointToWorldSpace(Vector3.new(fimCue.X, 0, fimCue.Z))
			segGhost.Size = Vector3.new(0.34, 0.34, 0.34)
			segGhost.CFrame = CFrame.new(Vector3.new(gw.X, alturaY, gw.Z))
			segGhost.Color = Color3.fromRGB(255, 255, 255)
			segGhost.Transparency = 0.3
				tudoEscondido = false
		end
		local nGhost = hitBall.pos - fimCue
		if nGhost.Magnitude > 0.001 then
			nGhost = nGhost.Unit
			local tang = dirLocal - nGhost * dirLocal:Dot(nGhost)
			if tang.Magnitude >= 0.08 then
				local stubDir = tang.Unit
				local fimStub = primeiroEvento(fimCue, stubDir, hitBall.inst)
				if (fimStub - fimCue).Magnitude > CONFIG.CueStubLen then
					fimStub = fimCue + stubDir * CONFIG.CueStubLen
				end
				desenhar(paraMundo(entry, { fimCue, fimStub }, alturaY), Color3.fromRGB(255, 255, 255))
			end
		end
		if CONFIG.ShowObject then
			local n = hitBall.pos - fimCue
			if n.Magnitude > 0.001 then
				local fimAlvo, _h, tipoAlvo = primeiroEvento(hitBall.pos, n.Unit, hitBall.inst)
				desenhar(paraMundo(entry, { hitBall.pos, fimAlvo }, alturaY), Color3.fromRGB(255, 255, 255))
			end
		end
	else
		-- Sem bola na mira: trajetoria completa da branca com rebotes (como na referencia)
		local pontosCue = estender(cuePos, dirLocal, cuePart)
		desenhar(paraMundo(entry, pontosCue, alturaY), Color3.fromRGB(255, 255, 255))
	end

end)



env.PhantomPoolConfig = {
	get = function()
		return { Enabled = CONFIG.Enabled, ShowObject = CONFIG.ShowObject }
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.Enabled) == "boolean" then
			CONFIG.Enabled = cfg.Enabled
			btnEnabled.Text = CONFIG.Enabled and "Sinuca: ON" or "Sinuca: OFF"
			btnEnabled.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
			if not CONFIG.Enabled then esconderTudo() end
		end
		if type(cfg.ShowObject) == "boolean" then
			CONFIG.ShowObject = cfg.ShowObject
			btnObjeto.Text = CONFIG.ShowObject and "Object Ball: ON" or "Object Ball: OFF"
			btnObjeto.BackgroundColor3 = CONFIG.ShowObject and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
		end
	end,
}
env.PhantomPoolCleanup = function()
	if loopConn then loopConn:Disconnect() end
	if pastaSeg.Parent then pastaSeg:Destroy() end
	env.PhantomPoolCleanup = nil
end
end)()

;(function()
local easterPage = frame:FindFirstChild("EasterEggsPage")
if not easterPage then return end
if env.PhantomEasterCleanup then pcall(env.PhantomEasterCleanup) end
-- Easter Eggs ESP: contorno + nome sobre o item (comeca desligado)
local ligado = false
local ligadoImpostor = false
local ligadoBaterias = false
local destruido = false
local objetos = {}
local notifLigado = false
local vistos = { death = {}, impostor = {}, baterias = {} }
local jaViu = {}
local function removerItem(inst)
    local hl = inst:FindFirstChild("EasterESP_Highlight")
    if hl then hl:Destroy() end
    local bb = inst:FindFirstChild("EasterESP_Billboard")
    if bb then bb:Destroy() end
end
local function removerTudo()
    for inst in pairs(objetos) do
        removerItem(inst)
        objetos[inst] = nil
    end
end
local function removerChave(chave)
    local lista = {}
    for inst, k in pairs(objetos) do
        if k == chave then table.insert(lista, inst) end
    end
    for _, inst in ipairs(lista) do
        removerItem(inst)
        objetos[inst] = nil
    end
end
local function itemVisivel(inst)
    if inst:IsA("BasePart") then
        return inst.Transparency < 0.9
    end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency < 0.9 then
            return true
        end
    end
    return false
end
local function filtrarVisiveis(lista)
    local filtrados = {}
    for _, inst in ipairs(lista) do
        if itemVisivel(inst) then table.insert(filtrados, inst) end
    end
    return filtrados
end
local function procurar()
    local achados = {}
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 1")
    local estante = subsolo and subsolo:FindFirstChild("Bookshelf")
    local interativo = estante and estante:FindFirstChild("INTERACTIVE")
    local livro = interativo and interativo:FindFirstChild("Death Book")
    if livro then
        table.insert(achados, livro)
        return achados
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "Death Book" then table.insert(achados, d) end
    end
    return achados
end
local function procurarImpostor()
    local achados = {}
    local vistosImp = {}
    local function adicionar(inst)
        if inst and not vistosImp[inst] then
            vistosImp[inst] = true
            table.insert(achados, inst)
        end
    end
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 2")
    local nostalgic = subsolo and subsolo:FindFirstChild("Nostalgic Things 1")
    local interativo = nostalgic and nostalgic:FindFirstChild("INTERACTIVE")
    adicionar(interativo and interativo:FindFirstChild("Impostor Mask"))
    local pastaEggs = mapa and mapa:FindFirstChild("Easter Eggs")
    if pastaEggs then
        for _, d in ipairs(pastaEggs:GetDescendants()) do
            if d.Name == "Impostor Mask" then adicionar(d) end
        end
    end
    if #achados == 0 then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "Impostor Mask" then adicionar(d) end
        end
    end
    return achados
end
local function procurarBaterias()
    local achados = {}
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 2")
    local nostalgic = subsolo and subsolo:FindFirstChild("Nostalgic Things 1")
    local interativo = nostalgic and nostalgic:FindFirstChild("INTERACTIVE")
    local baterias = interativo and interativo:FindFirstChild("Batteries")
    if baterias then
        for _, filho in ipairs(baterias:GetChildren()) do
            if filho.Name == "Battery" then table.insert(achados, filho) end
        end
        if #achados > 0 then return achados end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "Battery" then
            local no = d.Parent
            local nivel = 0
            while no and nivel < 5 do
                if no.Name == "Batteries" then table.insert(achados, d) break end
                no = no.Parent
                nivel = nivel + 1
            end
        end
    end
    return achados
end
local function aplicarItem(inst, nomeExibido, chave)
    if not itemVisivel(inst) then
        if objetos[inst] then
            removerItem(inst)
            objetos[inst] = nil
        end
        return
    end
    if objetos[inst] then
        local hlEx = inst:FindFirstChild("EasterESP_Highlight")
        local bbEx = inst:FindFirstChild("EasterESP_Billboard")
        if hlEx and (not nomeExibido or bbEx) then
            return
        end
        removerItem(inst)
        objetos[inst] = nil
    end
    local hl = Instance.new("Highlight")
    hl.Name = "EasterESP_Highlight"
    hl.Adornee = inst
    hl.FillColor = Color3.fromRGB(255, 105, 180)
    hl.OutlineColor = Color3.fromRGB(255, 105, 180)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = true
    hl.Parent = inst
    if nomeExibido then
    local bb = Instance.new("BillboardGui")
    bb.Name = "EasterESP_Billboard"
    bb.Adornee = inst
    bb.Size = UDim2.fromOffset(180, 44)
    bb.StudsOffset = Vector3.new(0, 2, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 1000
    bb.Parent = inst
    local txt = Instance.new("TextLabel")
    txt.Name = "Nome"
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = nomeExibido
    txt.TextSize = 16
    txt.Font = Enum.Font.GothamBold
    txt.TextColor3 = Color3.fromRGB(255, 105, 180)
    txt.TextStrokeTransparency = 0
    txt.TextXAlignment = Enum.TextXAlignment.Center
    txt.Parent = bb
    end
    objetos[inst] = chave
end
local notifContainer = Instance.new("Frame")
notifContainer.Name = "EasterSpawnNotifs"
notifContainer.Size = UDim2.fromOffset(260, 240)
notifContainer.Position = UDim2.new(0, 12, 0, 90)
notifContainer.BackgroundTransparency = 1
notifContainer.Parent = gui
local layoutNotif = Instance.new("UIListLayout")
layoutNotif.SortOrder = Enum.SortOrder.LayoutOrder
layoutNotif.Padding = UDim.new(0, 6)
layoutNotif.HorizontalAlignment = Enum.HorizontalAlignment.Left
layoutNotif.Parent = notifContainer
local function notificar(nome)
    if not notifContainer.Parent then return end
    local frameN = Instance.new("Frame")
    frameN.Name = "SpawnNotif"
    frameN.Size = UDim2.fromOffset(250, 38)
    frameN.BackgroundTransparency = 0.25
    frameN.BorderSizePixel = 0
    frameN.LayoutOrder = math.floor(os.clock() * 1000) % 1000000
    frameN.Parent = notifContainer
    Instance.new("UICorner", frameN).CornerRadius = UDim.new(0, 8)
    local strokeN = Instance.new("UIStroke")
    strokeN.Thickness = 2
    strokeN.Parent = frameN
    local txtN = Instance.new("TextLabel")
    txtN.Size = UDim2.new(1, -16, 1, 0)
    txtN.Position = UDim2.fromOffset(8, 0)
    txtN.BackgroundTransparency = 1
    txtN.Text = "🟢 Spawnou: " .. nome
    txtN.Font = Enum.Font.GothamBold
    txtN.TextSize = 16
    txtN.TextXAlignment = Enum.TextXAlignment.Left
    txtN.Parent = frameN
    task.spawn(function()
        local t0 = os.clock()
        while frameN.Parent and os.clock() - t0 < 4.5 do
            local hue = (os.clock() * 0.6) % 1
            local cor = Color3.fromHSV(hue, 1, 1)
            txtN.TextColor3 = cor
            strokeN.Color = cor
            task.wait(0.03)
        end
        if frameN.Parent then
            pcall(function()
                TweenService:Create(frameN, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
                TweenService:Create(txtN, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
                TweenService:Create(strokeN, TweenInfo.new(0.4), {Transparency = 1}):Play()
            end)
            task.wait(0.45)
            if frameN.Parent then frameN:Destroy() end
        end
    end)
end
local function verificarSpawn(chave, achados, nome)
    local atuais = {}
    for _, inst in ipairs(achados) do atuais[inst] = true end
    if notifLigado and jaViu[chave] then
        for inst in pairs(atuais) do
            if not vistos[chave][inst] then
                notificar(nome)
                break
            end
        end
    end
    vistos[chave] = atuais
    jaViu[chave] = true
end
label(easterPage, "Item Spawn", 8, 0, 302, 25, 19, white)
label(easterPage, "Itens escondidos pelo mapa", 8, 26, 302, 20, 11, purple)
local setSwitchDeathNote = nil
local function criarSwitchEaster(texto, y, callback, destinoTp)
    local row = create("Frame", easterPage, {Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(302, 32), BackgroundColor3 = Color3.fromRGB(28, 28, 37), BorderSizePixel = 0})
    round(row, 7)
    label(row, texto, 10, 0, destinoTp and 185 or 230, 32, 12, white)
    local btn = button(row, "", 248, 5, 44, 22)
    round(btn, 11)
    local knob = create("Frame", btn, {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = white, BorderSizePixel = 0})
    round(knob, 8)
    if destinoTp then
        local btnTp = button(row, "tp", 196, 4, 34, 24)
        btnTp.TextSize = 12
        btnTp.BackgroundColor3 = purple
        btnTp.TextColor3 = white
        round(btnTp, 6)
        create("UIStroke", btnTp, {Color = Color3.fromRGB(255, 160, 220), Thickness = 1})
        connect(btnTp.MouseEnter, function()
            btnTp.BackgroundColor3 = Color3.fromRGB(175, 120, 255)
        end)
        connect(btnTp.MouseLeave, function()
            btnTp.BackgroundColor3 = purple
        end)
        local tpIndice = 0
        connect(btnTp.Activated, function()
            local charTp = player.Character
            local rootTp = charTp and charTp:FindFirstChild("HumanoidRootPart")
            if rootTp then
                local destinoFinal = destinoTp
                if type(destinoTp) == "table" then
                    tpIndice = (tpIndice % #destinoTp) + 1
                    destinoFinal = destinoTp[tpIndice]
                end
                rootTp.CFrame = CFrame.new(destinoFinal)
                rootTp.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end
    local estado = false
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
setSwitchDeathNote = criarSwitchEaster("Death Note", 52, function(state)
    ligado = state
    if ligado then
        for _, inst in ipairs(procurar()) do aplicarItem(inst, "Death Note", "death") end
    else
        removerChave("death")
    end
end, Vector3.new(5360, 237, -331))
local setSwitchImpostor = criarSwitchEaster("Impostor Mask", 92, function(state)
    ligadoImpostor = state
    if ligadoImpostor then
        for _, inst in ipairs(procurarImpostor()) do aplicarItem(inst, "Impostor Mask", "impostor") end
    else
        removerChave("impostor")
    end
end, {Vector3.new(5365, 237, -296), Vector3.new(5292, 186, 67), Vector3.new(4785, -12, -109)})
local setSwitchBaterias = criarSwitchEaster("Baterias", 132, function(state)
    ligadoBaterias = state
    if ligadoBaterias then
        for iBat, inst in ipairs(procurarBaterias()) do aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias") end
    else
        removerChave("baterias")
    end
end, Vector3.new(5368, 237, -298))
local setSwitchNotifSpawn = criarSwitchEaster("Notificação Spawn", 172, function(state)
    notifLigado = state
end)
local hintEaster = label(easterPage, "Death Note: Basement 1. Impostor Mask e Baterias: Basement 2, Nostalgic Things 1.", 8, 212, 302, 40, 11, muted)
hintEaster.TextWrapped = true
task.spawn(function()
    local ultimoScanEaster = 0
    while not destruido do
        task.wait(1)
        if destruido then break end
        if ligado or ligadoImpostor or ligadoBaterias or notifLigado then
            pcall(function()
                if os.clock() - ultimoScanEaster > 2.5 then
                    jaViu = {}
                end
                ultimoScanEaster = os.clock()
                local vivos = {}
                local achadosDeath = filtrarVisiveis(procurar())
                verificarSpawn("death", achadosDeath, "Death Note")
                if ligado then
                    for _, inst in ipairs(achadosDeath) do
                        vivos[inst] = true
                        aplicarItem(inst, "Death Note", "death")
                    end
                end
                local achadosImp = filtrarVisiveis(procurarImpostor())
                verificarSpawn("impostor", achadosImp, "Impostor Mask")
                if ligadoImpostor then
                    for _, inst in ipairs(achadosImp) do
                        vivos[inst] = true
                        aplicarItem(inst, "Impostor Mask", "impostor")
                    end
                end
                local achadosBat = filtrarVisiveis(procurarBaterias())
                verificarSpawn("baterias", achadosBat, "Baterias")
                if ligadoBaterias then
                    for iBat, inst in ipairs(achadosBat) do
                        vivos[inst] = true
                        aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias")
                    end
                end
                for inst in pairs(objetos) do
                    if not vivos[inst] then
                        removerItem(inst)
                        objetos[inst] = nil
                    end
                end
            end)
        end
    end
end)
env.PhantomEasterCleanup = function()
    destruido = true
    ligado = false
    ligadoImpostor = false
    ligadoBaterias = false
    notifLigado = false
    removerTudo()
    if notifContainer.Parent then notifContainer:Destroy() end
    env.PhantomEasterCleanup = nil
end
env.EasterConfig = {
    get = function() return { DeathNote = ligado, ImpostorMask = ligadoImpostor, Baterias = ligadoBaterias, NotifSpawn = notifLigado } end,
    set = function(cfg)
        if type(cfg) ~= "table" then return end
        if type(cfg.DeathNote) == "boolean" then
            ligado = cfg.DeathNote
            if setSwitchDeathNote then setSwitchDeathNote(ligado) end
            if ligado then
                for _, inst in ipairs(procurar()) do aplicarItem(inst, "Death Note", "death") end
            else
                removerChave("death")
            end
        end
        if type(cfg.ImpostorMask) == "boolean" then
            ligadoImpostor = cfg.ImpostorMask
            if setSwitchImpostor then setSwitchImpostor(ligadoImpostor) end
            if ligadoImpostor then
                for _, inst in ipairs(procurarImpostor()) do aplicarItem(inst, "Impostor Mask", "impostor") end
            else
                removerChave("impostor")
            end
        end
        if type(cfg.Baterias) == "boolean" then
            ligadoBaterias = cfg.Baterias
            if setSwitchBaterias then setSwitchBaterias(ligadoBaterias) end
            if ligadoBaterias then
                for iBat, inst in ipairs(procurarBaterias()) do aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias") end
            else
                removerChave("baterias")
            end
        end
        if type(cfg.NotifSpawn) == "boolean" then
            notifLigado = cfg.NotifSpawn
            if setSwitchNotifSpawn then setSwitchNotifSpawn(notifLigado) end
        end
    end,
}
end)()

;(function()
local welcomePage = frame:FindFirstChild("WelcomePage")
if not welcomePage then return end
-- Boas-vindas: mensagem centralizada, gradiente e caixa de features
local tituloW = label(welcomePage, "👋 Bem-vindo ao Phantom Hub", 8, 0, 302, 28, 20, purple)
tituloW.TextXAlignment = Enum.TextXAlignment.Center
local subW = label(welcomePage, "Phantom Hub • PERFORMANCE EDITION", 8, 30, 302, 18, 11, muted)
subW.TextXAlignment = Enum.TextXAlignment.Center
local divisoria = create("Frame", welcomePage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 3), BackgroundColor3 = white, BorderSizePixel = 0})
round(divisoria, 2)
create("UIGradient", divisoria, {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local msg1 = label(welcomePage, "Obrigado por usar o Phantom Hub! 💜", 8, 62, 302, 22, 14, white)
msg1.TextXAlignment = Enum.TextXAlignment.Center
local msg2 = label(welcomePage, "Use com moderação.", 8, 86, 302, 24, 17, purple)
msg2.TextXAlignment = Enum.TextXAlignment.Center
msg2.Font = Enum.Font.GothamBold
local msg3 = label(welcomePage, "Não me responsabilizo por mal uso do script pelo usuário.", 16, 112, 286, 32, 12, muted)
msg3.TextXAlignment = Enum.TextXAlignment.Center
msg3.TextWrapped = true
local msg4 = label(welcomePage, "Use por sua conta e risco.", 8, 146, 302, 20, 12, Color3.fromRGB(255, 120, 120))
msg4.TextXAlignment = Enum.TextXAlignment.Center
local caixaW = create("Frame", welcomePage, {Position = UDim2.fromOffset(8, 172), Size = UDim2.fromOffset(302, 40), BackgroundColor3 = Color3.fromRGB(25, 25, 35), BorderSizePixel = 0})
round(caixaW, 8)
create("UIStroke", caixaW, {Color = purple, Thickness = 1})
local featW = label(caixaW, "🏀 Auto Grab • 🖌 Auto Pincel • 🎱 Item Spawn\n❌ Jogo da Velha • 🐍 Snake • 🐤 Flappy Bird\n🎯 Aim Lock • 🛡 Esp Admin", 4, 2, 294, 36, 11, white)
featW.TextXAlignment = Enum.TextXAlignment.Center
featW.TextWrapped = true
local btnComecar = button(welcomePage, "▶ Começar a usar", 8, 218, 302, 30)
btnComecar.BackgroundColor3 = purple
btnComecar.TextSize = 14
connect(btnComecar.Activated, function()
    local estavaEscondida = not sidebar.Visible
    env.PhantomWelcomeIntro = false
    if estavaEscondida then
        sidebar.Visible = true
        sidebar.Position = UDim2.fromOffset(-142, 52)
        TweenService:Create(sidebar, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(10, 52)}):Play()
    end
    env.PhantomSelectTab(1)
end)
end)()

