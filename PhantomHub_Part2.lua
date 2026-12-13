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
local muted = S.muted
local red = S.red
do
-- YANG | JOGO DA VELHA V1.3 PRO
-- Advanced Strategy Engine
-- Minimax + Transposition Cache + Offensive Analysis

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local ENV = getgenv and getgenv() or _G
local RNG = Random.new()

if ENV.YangVelhaCleanup then
    pcall(ENV.YangVelhaCleanup)
end

local function findStructures()
    local map = workspace:FindFirstChild("Map")
    local island = map and map:FindFirstChild("Isle Construct 2")
    return island and island:FindFirstChild("Structures")
end

local enabled = false
local running = true
local minimized = false
local moveDelay = 2

local wins, draws, losses = 0, 0, 0

local currentTable
local currentSymbol
local lastAction
local lastResult
local lastBoard
local pending

local positions = {
    "11", "12", "13",
    "21", "22", "23",
    "31", "32", "33"
}

local winningLines = {
    {1, 2, 3},
    {4, 5, 6},
    {7, 8, 9},
    {1, 4, 7},
    {2, 5, 8},
    {3, 6, 9},
    {1, 5, 9},
    {3, 5, 7}
}

local priority = {
    1, 3, 7, 9, 5, 2, 4, 6, 8
}

local corners = {
    [1] = true,
    [3] = true,
    [7] = true,
    [9] = true
}

local oppositeCorners = {
    [1] = 9,
    [3] = 7,
    [7] = 3,
    [9] = 1
}

local minimaxCache = {}
local offensiveCache = {}

local function opponent(symbol)
    return symbol == "X" and "O" or "X"
end

local function boardKey(board)
    return table.concat(board, "|")
end

local function countPieces(board)
    local count = 0

    for i = 1, 9 do
        if board[i] ~= "" then
            count += 1
        end
    end

    return count
end

local function getWinner(board)
    for _, line in ipairs(winningLines) do
        local a, b, c = line[1], line[2], line[3]

        if board[a] ~= ""
            and board[a] == board[b]
            and board[a] == board[c]
        then
            return board[a]
        end
    end

    for i = 1, 9 do
        if board[i] == "" then
            return nil
        end
    end

    return "Draw"
end

-- =========================================
-- MINIMAX COM CACHE EXATO
-- =========================================

local function minimax(board, turn, me)
    local result = getWinner(board)

    if result then
        local empty = 9 - countPieces(board)

        if result == me then
            return 10 + empty
        elseif result == opponent(me) then
            return -10 - empty
        else
            return 0
        end
    end

    local key =
        boardKey(board) .. ":" .. turn .. ":" .. me

    local cached = minimaxCache[key]

    if cached ~= nil then
        return cached
    end

    local maximizing = turn == me
    local best = maximizing and -math.huge or math.huge

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = turn

            local score = minimax(
                board,
                opponent(turn),
                me
            )

            board[i] = ""

            if maximizing then
                best = math.max(best, score)
            else
                best = math.min(best, score)
            end
        end
    end

    minimaxCache[key] = best

    return best
end

-- =========================================
-- DETECÇÃO DE AMEAÇAS
-- =========================================

local function countThreats(board, symbol)
    if getWinner(board) then
        return 0
    end

    local threats = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = symbol

            if getWinner(board) == symbol then
                threats += 1
            end

            board[i] = ""
        end
    end

    return threats
end

local function countForks(board, symbol)
    if getWinner(board) then
        return 0
    end

    local forks = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = symbol

            if not getWinner(board)
                and countThreats(board, symbol) >= 2
            then
                forks += 1
            end

            board[i] = ""
        end
    end

    return forks
end

local function countOpenLines(board, symbol)
    local enemy = opponent(symbol)
    local score = 0

    for _, line in ipairs(winningLines) do
        local blocked = false
        local pieces = 0

        for _, i in ipairs(line) do
            if board[i] == enemy then
                blocked = true
                break
            elseif board[i] == symbol then
                pieces += 1
            end
        end

        if not blocked then
            score += pieces * pieces
        end
    end

    return score
end
-- =========================================
-- SIMULAÇÃO OFENSIVA COMPLETA
-- =========================================

local function offensiveSearch(board, turn, me)
    local result = getWinner(board)

    if result == me then
        return 1
    elseif result == opponent(me) then
        return -1
    elseif result == "Draw" then
        return 0
    end

    local key =
        boardKey(board) .. ":" .. turn .. ":" .. me

    local cached = offensiveCache[key]

    if cached ~= nil then
        return cached
    end

    local moves = {}
    local bestSafety = -math.huge

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = turn

            local safety = minimax(
                board,
                opponent(turn),
                turn
            )

            board[i] = ""

            bestSafety = math.max(
                bestSafety,
                safety
            )

            moves[#moves + 1] = {
                index = i,
                safety = safety
            }
        end
    end

    local value

    if turn == me then
        value = -math.huge

        for _, move in ipairs(moves) do
            if move.safety == bestSafety then
                board[move.index] = turn

                local outcome = offensiveSearch(
                    board,
                    opponent(turn),
                    me
                )

                board[move.index] = ""

                value = math.max(value, outcome)
            end
        end
    else
        local total = 0
        local totalWeight = 0

        for _, move in ipairs(moves) do
            -- Modelo de adversário:
            -- favorece boas jogadas, mas admite erros.

            local weight

            if move.safety == bestSafety then
                weight = 6
            elseif move.safety >= 0 then
                weight = 3
            else
                weight = 1
            end

            board[move.index] = turn

            local outcome = offensiveSearch(
                board,
                opponent(turn),
                me
            )

            board[move.index] = ""

            total += outcome * weight
            totalWeight += weight
        end

        value = total / totalWeight
    end

    offensiveCache[key] = value

    return value
end

-- =========================================
-- ANÁLISE DAS RESPOSTAS ADVERSÁRIAS
-- =========================================

local function analyzeReplies(board, symbol)
    if getWinner(board) then
        return 0, 0, 0
    end

    local enemy = opponent(symbol)

    local replies = 0
    local winningReplies = 0
    local dangerousReplies = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = enemy
            replies += 1

            local score = minimax(
                board,
                symbol,
                symbol
            )

            if score > 0 then
                winningReplies += 1
            elseif score < 0 then
                dangerousReplies += 1
            end

            board[i] = ""
        end
    end

    local chance = replies > 0
        and winningReplies / replies
        or 0

    return chance, winningReplies, dangerousReplies
end

-- =========================================
-- MOTOR ESTRATÉGICO V1.3
-- =========================================

local function bestMove(board, symbol)
    if getWinner(board) then
        return nil
    end

    local enemy = opponent(symbol)
    local pieces = countPieces(board)

    local enemyThreatsBefore =
        countThreats(board, enemy)

    local enemyForksBefore =
        countForks(board, enemy)

    local bestSafety = -math.huge
    local candidates = {}

    -- CAMADA 1: SEGURANÇA MATEMÁTICA

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = symbol

            local safety = minimax(
                board,
                enemy,
                symbol
            )

            board[i] = ""

            if safety > bestSafety then
                bestSafety = safety
                candidates = {i}
            elseif safety == bestSafety then
                candidates[#candidates + 1] = i
            end
        end
    end

    if #candidates == 0 then
        return nil
    end

    -- CAMADA 2: INTELIGÊNCIA OFENSIVA

    local evaluated = {}
    local bestStrategy = -math.huge

    for _, i in ipairs(candidates) do
        local opposite = oppositeCorners[i]

        local ownsOpposite =
            opposite and board[opposite] == symbol

        board[i] = symbol

        local result = getWinner(board)

        local threats =
            countThreats(board, symbol)

        local enemyThreats =
            countThreats(board, enemy)

        local forks =
            countForks(board, symbol)

        local enemyForks =
            countForks(board, enemy)

        local chance, winningReplies, dangerous =
            analyzeReplies(board, symbol)

        local expected = offensiveSearch(
            board,
            enemy,
            symbol
        )

        local score = 0
        local strategy = "Pressão estratégica"

        -- Probabilidade ofensiva estimada

        score += expected * 120
        score += chance * 40
        score += winningReplies * 2

        -- Pressão e armadilhas

        score += threats * 12
        score += forks * 7

        score -= enemyThreats * 50
        score -= enemyForks * 8
        score -= dangerous * 20

        score += countOpenLines(board, symbol) * 2
        score -= countOpenLines(board, enemy)

        -- Aberturas pelos cantos

        if pieces == 0 then
            if corners[i] then
                score += 200
                strategy = "Abertura pelo canto"
            elseif i == 5 then
                score += 5
                strategy = "Controle central"
            end

        elseif corners[i] then
            score += 5
            strategy = "Controle dos cantos"

            if ownsOpposite then
                score += 10
                strategy = "Cantos opostos"
            end

        elseif i == 5 then
            score += 6
            strategy = "Controle central"

        else
            strategy = "Ataque lateral"
        end

        -- Classificação estratégica

        if result == symbol then
            score += 100000
            strategy = "Vitória imediata"

        elseif threats >= 2
            and enemyThreats == 0
        then
            score += 1000
            strategy = "Dupla ameaça"

        elseif enemyThreatsBefore > 0
            and enemyThreats == 0
        then
            score += 30

            if threats > 0 then
                strategy = "Contra-ataque"
            else
                strategy = "Bloqueio imediato"
            end

        elseif enemyForksBefore > enemyForks then
            score += 15
            strategy = "Defesa contra armadilha"

        elseif threats == 1 then
            score += 15
            strategy = "Jogada forçada"

        elseif forks > 0 then
            score += 10
            strategy = "Preparando dupla ameaça"

        elseif chance > 0 and pieces > 0 then
            strategy = "Induzindo erro"

        elseif bestSafety == 0 and pieces >= 6 then
            strategy = "Garantindo empate"
        end

        board[i] = ""

        evaluated[i] = {
            score = score,
            strategy = strategy,
            expected = expected
        }

        bestStrategy = math.max(
            bestStrategy,
            score
        )
    end

    -- CAMADA 3: VARIAÇÃO SEGURA

    local finalMoves = {}

    for _, i in ipairs(candidates) do
        if evaluated[i].score >= bestStrategy - 2 then
            finalMoves[#finalMoves + 1] = i
        end
    end

    local selected = finalMoves[
        RNG:NextInteger(1, #finalMoves)
    ]

    return selected,
        bestSafety,
        evaluated[selected].strategy
end

-- =========================================
-- DETECÇÃO DAS MESAS
-- =========================================

local function detectTable()
    local character = LP.Character

    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    local seat = humanoid and humanoid.SeatPart

    if not seat then
        return nil
    end

    local Structures = findStructures()
    if not Structures then return nil end
    for _, name in ipairs({
        "TicTacToe1",
        "TicTacToe2"
    }) do
        local model = Structures:FindFirstChild(name)

        if model and seat:IsDescendantOf(model) then
            return model, seat
        end
    end

    return nil
end

local function detectSymbol(model, seat)
    local tableModel = model:FindFirstChild("Table")

    if not tableModel then
        return nil
    end

    local left = tableModel:FindFirstChild("ArrowLeft")
    local right = tableModel:FindFirstChild("ArrowRight")

    if not left or not right then
        return nil
    end

    local leftDistance =
        (seat.Position - left.Position).Magnitude

    local rightDistance =
        (seat.Position - right.Position).Magnitude

    return leftDistance < rightDistance
        and "O"
        or "X"
end

local function readBoard(model)
    local tableModel = model:FindFirstChild("Table")

    local boardModel = tableModel
        and tableModel:FindFirstChild("TicTacToeBoard")

    if not boardModel then
        return nil
    end

    local board = table.create(9, "")
    local cells = {}

    for i, name in ipairs(positions) do
        local cell = boardModel:FindFirstChild(name)

        if not cell then
            return nil
        end

        cells[i] = cell

        local x = cell:FindFirstChild("X")
        local o = cell:FindFirstChild("O")

        if x and o then
            return nil
        elseif x then
            board[i] = "X"
        elseif o then
            board[i] = "O"
        end
    end

    return board, cells
end

local function getTurn(model)
    local tableModel = model:FindFirstChild("Table")

    if not tableModel then
        return nil
    end

    local left = tableModel:FindFirstChild("ArrowLeft")
    local right = tableModel:FindFirstChild("ArrowRight")

    if not left or not right then
        return nil
    end

    local leftVisible = left.Transparency < 0.5
    local rightVisible = right.Transparency < 0.5

    if leftVisible and not rightVisible then
        return "O"
    elseif rightVisible and not leftVisible then
        return "X"
    end

    return nil
end

-- =========================================
-- INTERFACE
-- =========================================

local function create(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent

    return object
end

local function round(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local colors = {
    Background = Color3.fromRGB(16, 17, 22),
    Panel = Color3.fromRGB(25, 27, 35),
    Cell = Color3.fromRGB(37, 40, 51),
    White = Color3.fromRGB(240, 240, 245),
    Gray = Color3.fromRGB(145, 149, 165),
    Purple = Color3.fromRGB(139, 105, 240),
    Green = Color3.fromRGB(85, 220, 160),
    Red = Color3.fromRGB(255, 69, 81),
    Blue = Color3.fromRGB(102, 187, 188),
    Yellow = Color3.fromRGB(234, 193, 107)
}

local frame = S.hubPage
local function label(text, x, y, w, h, size, color, parent)
    return create("TextLabel", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        Text = text,
        TextSize = size,
        TextColor3 = color,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent or frame)
end

local content = create("Frame", {
    Position = UDim2.fromOffset(19, 32),
    Size = UDim2.fromOffset(280, 417),
    BackgroundTransparency = 1
}, frame)
label("Jogo da Velha",8,0,302,28,16,colors.White,frame)

local function contentLabel(text, x, y, w, h, size, color)
    return label(
        text, x, y, w, h,
        size, color, content
    )
end

local tableLabel = contentLabel(
    "Mesa: Nenhuma",
    15, 2, 250, 20, 12, colors.Gray
)

local symbolLabel = contentLabel(
    "Seu símbolo: --",
    15, 24, 250, 20, 12, colors.White
)

-- TABULEIRO VISUAL

local boardPanel = create("Frame", {
    Position = UDim2.fromOffset(64, 52),
    Size = UDim2.fromOffset(152, 152),
    BackgroundColor3 = colors.Panel,
    BorderSizePixel = 0
}, content)

round(boardPanel, 10)

local visualCells = {}

for i = 1, 9 do
    local x = (i - 1) % 3
    local y = math.floor((i - 1) / 3)

    local cell = create("TextLabel", {
        Position = UDim2.fromOffset(
            7 + x * 47,
            7 + y * 47
        ),
        Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = colors.Cell,
        BorderSizePixel = 0,
        Text = "",
        TextSize = 28,
        Font = Enum.Font.GothamBold,
        TextColor3 = colors.White
    }, boardPanel)

    round(cell, 6)

    visualCells[i] = cell
end

local status = contentLabel(
    "Desativado",
    15, 208, 250, 22, 12, colors.Gray
)

status.TextXAlignment = Enum.TextXAlignment.Center

local strategyLabel = contentLabel(
    "Estratégia: --",
    15, 230, 250, 20, 11, colors.Purple
)

strategyLabel.TextXAlignment =
    Enum.TextXAlignment.Center

-- CONTADORES

local function stat(name, x, color)
    local panel = create("Frame", {
        Position = UDim2.fromOffset(x, 260),
        Size = UDim2.fromOffset(80, 42),
        BackgroundColor3 = colors.Panel,
        BorderSizePixel = 0
    }, content)

    round(panel, 7)

    local value = label(
        "0", 0, 1, 80, 23, 17, color, panel
    )

    value.TextXAlignment =
        Enum.TextXAlignment.Center

    local nameLabel = label(
        name, 0, 23, 80, 16, 10, colors.Gray, panel
    )

    nameLabel.TextXAlignment =
        Enum.TextXAlignment.Center

    return value
end

local winLabel = stat("Vitórias", 15, colors.Green)
local drawLabel = stat("Empates", 100, colors.Yellow)
local lossLabel = stat("Derrotas", 185, colors.Red)

-- DELAY

local delayPanel = create("Frame", {
    Position = UDim2.fromOffset(15, 312),
    Size = UDim2.fromOffset(250, 48),
    BackgroundColor3 = colors.Panel,
    BorderSizePixel = 0
}, content)

round(delayPanel, 8)

label(
    "Delay por jogada",
    10, 3, 170, 18, 11,
    colors.Gray,
    delayPanel
)

local delayValue = label(
    "2.0s",
    180, 3, 60, 18, 12,
    colors.Purple,
    delayPanel
)

delayValue.TextXAlignment =
    Enum.TextXAlignment.Right

local slider = create("Frame", {
    Position = UDim2.fromOffset(12, 31),
    Size = UDim2.fromOffset(226, 5),
    BackgroundColor3 = colors.Cell,
    BorderSizePixel = 0,
    Active = true
}, delayPanel)

round(slider, 5)

local sliderFill = create("Frame", {
    Size = UDim2.fromScale(
        (moveDelay - 0.5) / 4.5, 1
    ),
    BackgroundColor3 = colors.Purple,
    BorderSizePixel = 0
}, slider)

round(sliderFill, 5)

local sliderKnob = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(
        (moveDelay - 0.5) / 4.5, 0.5
    ),
    Size = UDim2.fromOffset(13, 13),
    BackgroundColor3 = colors.White,
    BorderSizePixel = 0
}, slider)

round(sliderKnob, 20)

local sliderHitbox = create("TextButton", {
    Position = UDim2.fromOffset(0, -10),
    Size = UDim2.new(1, 0, 0, 25),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 5
}, slider)

local function updateDelay(x)
    local ratio = math.clamp(
        (x - slider.AbsolutePosition.X)
        / slider.AbsoluteSize.X,
        0,
        1
    )

    moveDelay = math.clamp(
        math.round((0.5 + ratio * 4.5) * 2) / 2,
        0.5,
        5
    )

    ratio = (moveDelay - 0.5) / 4.5

    sliderFill.Size =
        UDim2.fromScale(ratio, 1)

    sliderKnob.Position =
        UDim2.fromScale(ratio, 0.5)

    delayValue.Text =
        string.format("%.1fs", moveDelay)
end

-- AUTO PLAY

local toggle = create("TextButton", {
    Position = UDim2.fromOffset(15, 370),
    Size = UDim2.fromOffset(250, 36),
    BackgroundColor3 = colors.Cell,
    Text = "AUTO PLAY PRO  •  OFF",
    TextColor3 = colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false
}, content)

round(toggle, 8)

local function setStatus(text, color)
    status.Text = text
    status.TextColor3 = color or colors.Gray
end

local function setStrategy(text)
    strategyLabel.Text = "Estratégia: " .. text
end

local function updateVisual(board)
    for i = 1, 9 do
        local symbol = board[i]

        visualCells[i].Text = symbol

        visualCells[i].TextColor3 =
            symbol == "X" and colors.Red
            or symbol == "O" and colors.Blue
            or colors.White

        visualCells[i].BackgroundColor3 =
            colors.Cell
    end
end

local function updateStats()
    winLabel.Text = tostring(wins)
    drawLabel.Text = tostring(draws)
    lossLabel.Text = tostring(losses)
end

local function cancelPending()
    if pending then
        if visualCells[pending.move] then
            visualCells[pending.move].BackgroundColor3 =
                colors.Cell
        end

        pending = nil
    end
end

-- =========================================
-- GUI MÓVEL
-- =========================================

local dragging = false
local sliding = false
local dragStart
local startPosition

local connections = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)

    connections[#connections + 1] = connection

    return connection
end

connect(sliderHitbox.InputBegan, function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1
        or input.UserInputType ==
        Enum.UserInputType.Touch
    then
        sliding = true

        updateDelay(input.Position.X)
    end
end)

connect(UIS.InputChanged, function(input)
    if input.UserInputType ~=
        Enum.UserInputType.MouseMovement
        and input.UserInputType ~=
        Enum.UserInputType.Touch
    then
        return
    end

    if sliding then
        updateDelay(input.Position.X)

    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1
        or input.UserInputType ==
        Enum.UserInputType.Touch
    then
        dragging = false
        sliding = false
    end
end)

-- CONTROLES

connect(toggle.Activated, function()
    enabled = not enabled

    cancelPending()

    toggle.Text = enabled
        and "AUTO PLAY PRO  •  ON"
        or "AUTO PLAY PRO  •  OFF"

    toggle.BackgroundColor3 = enabled
        and colors.Purple
        or colors.Cell

    setStatus(
        enabled
            and "Procurando mesa..."
            or "Desativado"
    )

    setStrategy("--")
end)

local function cleanup()
    enabled = false
    running = false
    pending = nil

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(minimaxCache)
    table.clear(offensiveCache)

    content:Destroy()
end

ENV.YangVelhaCleanup = cleanup
ENV.YangVelhaConfig = {
	get = function() return { Delay = moveDelay } end,
	set = function(cfg)
		if type(cfg) == "table" and type(cfg.Delay) == "number" then
			local ratio = math.clamp((cfg.Delay - 0.5) / 4.5, 0, 1)
			updateDelay(slider.AbsolutePosition.X + ratio * slider.AbsoluteSize.X)
		end
	end
}



-- =========================================
-- LOOP PRINCIPAL
-- =========================================

local function update()
    if not enabled then
        return
    end

    local model, seat = detectTable()

    if not model then
        cancelPending()

        currentTable = nil
        currentSymbol = nil
        lastAction = nil
        lastResult = nil

        if lastBoard ~= nil then
            updateVisual(table.create(9, ""))
            lastBoard = nil
        end

        tableLabel.Text = "Mesa: Nenhuma"
        symbolLabel.Text = "Seu símbolo: --"
        symbolLabel.TextColor3 = colors.White

        setStatus("Sente-se em uma mesa")
        setStrategy("--")

        return
    end

    if model ~= currentTable then
        cancelPending()

        currentTable = model
        currentSymbol = nil
        lastAction = nil
        lastResult = nil
        lastBoard = nil
    end

    local symbol = detectSymbol(model, seat)

    if not symbol then
        cancelPending()

        setStatus("Identificando símbolo...")

        return
    end

    if symbol ~= currentSymbol then
        cancelPending()

        lastAction = nil
        lastResult = nil
    end

    currentSymbol = symbol

    tableLabel.Text = "Mesa: " .. model.Name
    symbolLabel.Text = "Seu símbolo: " .. symbol

    symbolLabel.TextColor3 = symbol == "X"
        and colors.Red
        or colors.Blue

    local board, cells = readBoard(model)

    if not board then
        cancelPending()

        setStatus("Lendo tabuleiro...")

        return
    end

    local key = boardKey(board)

    if key ~= lastBoard then
        cancelPending()

        lastBoard = key
        lastAction = nil

        updateVisual(board)
    end

    -- RESULTADO

    local result = getWinner(board)

    if result then
        cancelPending()

        if lastResult ~= key then
            lastResult = key

            if result == symbol then
                wins += 1
            elseif result == "Draw" then
                draws += 1
            else
                losses += 1
            end

            updateStats()
        end

        if result == symbol then
            setStatus("Vitória!", colors.Green)

        elseif result == "Draw" then
            setStatus("Empate!", colors.Yellow)

        else
            setStatus("Derrota", colors.Red)
        end

        return
    end

    lastResult = nil

    -- DETECÇÃO DO TURNO

    local turn = getTurn(model)

    if not turn then
        cancelPending()

        setStatus("Aguardando partida...")
        setStrategy("--")

        return
    end

    if turn ~= symbol then
        cancelPending()

        setStatus("Vez do adversário")

        return
    end

    local actionKey = key .. ":" .. turn

    if lastAction == actionKey then
        setStatus("Aguardando confirmação...")

        return
    end

    -- MOTOR PRO

    if not pending then
        setStatus(
            "Analisando estratégias...",
            colors.Purple
        )

        local startedAt = os.clock()

        local move, score, strategy = bestMove(
            table.clone(board),
            symbol
        )

        if not move then
            setStatus("Nenhuma jogada disponível")

            return
        end

        pending = {
            move = move,
            score = score,
            strategy = strategy,
            key = actionKey,
            model = model,
            seat = seat,
            symbol = symbol,
            deadline = startedAt + moveDelay
        }

        setStrategy(strategy)

        visualCells[move].BackgroundColor3 =
            Color3.fromRGB(75, 55, 125)
    end

    -- VALIDAÇÃO

    if pending.key ~= actionKey
        or pending.model ~= model
        or pending.seat ~= seat
        or pending.symbol ~= symbol
        or board[pending.move] ~= ""
    then
        cancelPending()

        return
    end

    local remaining =
        pending.deadline - os.clock()

    if remaining > 0 then
        setStatus(
            string.format(
                "Pensando... %.1fs",
                remaining
            ),
            colors.Purple
        )

        return
    end

    -- VERIFICAÇÃO FINAL

    local checkModel, checkSeat = detectTable()

    if checkModel ~= model
        or checkSeat ~= seat
        or getTurn(model) ~= symbol
    then
        cancelPending()

        return
    end

    local checkBoard, checkCells = readBoard(model)

    if not checkBoard
        or boardKey(checkBoard) ~= key
        or checkBoard[pending.move] ~= ""
        or getWinner(checkBoard)
    then
        cancelPending()

        return
    end

    local move = pending.move
    local score = pending.score
    local strategy = pending.strategy

    local detector =
        checkCells[move]:FindFirstChildWhichIsA(
            "ClickDetector",
            true
        )

    if not detector then
        cancelPending()

        setStatus(
            "ClickDetector não encontrado",
            colors.Red
        )

        return
    end

    if type(fireclickdetector) ~= "function" then
        cancelPending()

        setStatus(
            "Executor incompatível",
            colors.Red
        )

        return
    end

    pending = nil
    lastAction = actionKey

    fireclickdetector(detector)

    setStrategy(strategy)

    if score > 0 then
        setStatus("Buscando vitória", colors.Green)

    elseif score == 0 then
        setStatus("Jogada segura", colors.Purple)

    else
        setStatus(
            "Melhor defesa possível",
            colors.Yellow
        )
    end
end

-- =========================================
-- MONITORAMENTO OTIMIZADO
-- =========================================

task.spawn(function()
    while running do
        if enabled then
            local ok, err = pcall(update)

            if not ok then
                cancelPending()

                warn(
                    "[YANG JOGO DA VELHA V1.3]",
                    err
                )

                setStatus(
                    "Erro de detecção",
                    colors.Red
                )
            end
        end

        task.wait(enabled and 0.1 or 0.5)
    end
end)

print("[YANG] Jogo da Velha V1.3 PRO carregado!")
end
-- TERCEIRO MODULO
 do
-- YANG | AUTO PLAY 2.9.5
-- Real Physics / Enhanced Safety

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

for _, gui in ipairs(PG:GetChildren()) do
    if gui.Name:match("^YangAutoPlay") then
        gui:Destroy()
    end
end

-- FISICA ORIGINAL

local FP = 256
local GRAVITY = 47
local IMPULSE = -470
local MAX_FALL = 1024

local GROUND = 23552
local BIRD_H = 2304

local BIRD_LEFT = 5376
local BIRD_RIGHT = 6912

local PIPE_HALF = 1280
local GAP_HALF = 3584

-- CONFIGURACOES

local HORIZON = 48
local BEAM_WIDTH = 20

local MARGIN = 220
local SAFE_CLEARANCE = 1200

local UPPER_CLEARANCE = 1450
local UPPER_PENALTY = 1.5

local MIN_FLAP_INTERVAL = 3
local FLAP_PENALTY = 2

local SEARCH_INTERVAL = 1

local enabled = false
local runner
local lastTick = -1
local lastSearch = -math.huge
local connection

-- Interface compartilhada
label(S.birdPage,"Flappy Bird",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(S.birdPage,"📱 Minigame do telefone",8,27,302,20,11,purple).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", S.birdPage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local version=label(S.birdPage,"Pronto para jogar",8,60,302,24,12,muted)
version.TextXAlignment=Enum.TextXAlignment.Center
version.Font=Enum.Font.GothamBold
local toggle=button(S.birdPage,"AUTO PLAY: OFF",8,94,302,36)
toggle.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",toggle,{Color=purple,Thickness=1})
label(S.birdPage,"Inicie a partida no telefone do jogo.",8,144,302,24,12,muted).TextXAlignment=Enum.TextXAlignment.Center

-- VALIDAR ESTADO

local function validState(state)
    return type(state) == "table"
        and type(state.Y) == "number"
        and type(state.Velocity) == "number"
        and type(state.Tick) == "number"
        and type(state.Speed) == "number"
        and type(state.PipeX) == "table"
        and type(state.PipeGap) == "table"
        and type(state.PipeLive) == "table"
end

-- LOCALIZAR RUNNER

local function findRunner()
    if type(getgc) ~= "function" then
        return nil
    end

    local success, objects = pcall(getgc, true)

    if not success or type(objects) ~= "table" then
        return nil
    end

    local candidate

    for _, obj in ipairs(objects) do
        if type(obj) == "table" then
            local peek = rawget(obj, "Peek")
            local push = rawget(obj, "Push")

            if type(peek) == "function"
                and type(push) == "function"
                and type(rawget(obj, "Attach")) == "function"
                and type(rawget(obj, "Detach")) == "function" then

                local ok, state = pcall(peek)

                if ok and validState(state) then
                    if state.Started and not state.Over then
                        return obj
                    end

                    if not state.Over then
                        candidate = obj
                    end
                end
            end
        end
    end

    return candidate
end

-- PRE-CALCULAR LIMITES DOS CANOS

local targets = table.create(HORIZON)
local minimums = table.create(HORIZON)
local maximums = table.create(HORIZON)
local activePipe = table.create(HORIZON)

local function buildPrediction(state)
    local pipes = {}

    for i = 1, 4 do
        if state.PipeLive[i] == 1 then
            pipes[#pipes + 1] = {
                x = state.PipeX[i],
                gap = state.PipeGap[i],
                passed = state.PipePassed
                    and state.PipePassed[i] == 1
            }
        end
    end

    table.sort(pipes, function(a, b)
        return a.x < b.x
    end)

    local speed = state.Speed
    local score = state.Score or 0

    for tick = 1, HORIZON do
        local minY = 0
        local maxY = GROUND - BIRD_H - 1

        local first
        local second
        local inside = false

        for _, pipe in ipairs(pipes) do
            pipe.x -= speed

            local x = pipe.x

            if x + PIPE_HALF > BIRD_LEFT - MARGIN then
                if not first then
                    first = pipe
                elseif not second then
                    second = pipe
                end
            end

            if x - PIPE_HALF < BIRD_RIGHT + MARGIN
                and x + PIPE_HALF > BIRD_LEFT - MARGIN then

                inside = true

                minY = math.max(
                    minY,
                    pipe.gap - GAP_HALF - FP + MARGIN
                )

                maxY = math.min(
                    maxY,
                    pipe.gap + GAP_HALF
                        - BIRD_H + FP - MARGIN
                )
            end

            if not pipe.passed and x < 6144 then
                pipe.passed = true
                score += 1

                if score % 5 == 0 then
                    speed = math.min(336, speed + 8)
                end
            end
        end

        local target = 46 * FP

        if first then
            target = first.gap - BIRD_H * 0.5

            if second then
                local nextTarget =
                    second.gap - BIRD_H * 0.5

                local exitTicks = (
                    first.x + PIPE_HALF - BIRD_LEFT
                ) / speed

                local blend = math.clamp(
                    (8 - exitTicks) / 8,
                    0,
                    1
                )

                blend = blend * blend * (3 - 2 * blend)

                target +=
                    (nextTarget - target)
                    * blend * 0.45
            end
        end

        if minY <= maxY then
            local center = (minY + maxY) * 0.5

            if inside then
                target = math.clamp(
                    target,
                    math.min(minY + SAFE_CLEARANCE, center),
                    math.max(maxY - SAFE_CLEARANCE, center)
                )
            else
                target = math.clamp(
                    target,
                    minY,
                    maxY
                )
            end
        end

        targets[tick] = target
        minimums[tick] = minY
        maximums[tick] = maxY
        activePipe[tick] = inside
    end
end

-- BUSCA DE TRAJETORIAS

local function predict(state)
    buildPrediction(state)

    local beam = {
        {
            y = state.Y,
            v = state.Velocity,
            flap = state.FlapTick or -100,
            cost = 0,
            first = 0
        }
    }

    local bestAction = 0

    for depth = 1, HORIZON do
        local candidates = {}
        local visited = {}

        local tick = state.Tick + depth

        local target = targets[depth]
        local minY = minimums[depth]
        local maxY = maximums[depth]

        for _, node in ipairs(beam) do
            for action = 0, 1 do

                local allowed = action == 0
                    or tick - node.flap >= MIN_FLAP_INTERVAL

                if allowed then
                    local v = node.v
                    local flap = node.flap
                    local cost = node.cost

                    if action == 1 then
                        v = IMPULSE
                        flap = tick
                        cost += FLAP_PENALTY
                    end

                    v = math.min(
                        v + GRAVITY,
                        MAX_FALL
                    )

                    local y = node.y + v

                    if y < 0 then
                        y = 0
                        v = 0
                    end

                    if y >= minY and y <= maxY then
                        local deviation =
                            math.abs(y - target) / FP

                        cost += deviation * 0.35
                        cost += math.abs(v) / FP * 0.05

                        if activePipe[depth] then

                            local upperDistance = y - minY
                            local lowerDistance = maxY - y

                            local clearance = math.min(
                                upperDistance,
                                lowerDistance
                            )

                            local danger = math.max(
                                0,
                                SAFE_CLEARANCE - clearance
                            ) / FP

                            cost += danger * danger * 3

                            -- PROTECAO DA QUINA SUPERIOR
                            -- Penaliza subir muito perto
                            -- da parte superior do cano.

                            if v < 0 then
                                local upperDanger = math.max(
                                    0,
                                    UPPER_CLEARANCE
                                        - upperDistance
                                ) / FP

                                local upwardSpeed =
                                    math.abs(v) / FP

                                cost += upperDanger
                                    * upperDanger
                                    * UPPER_PENALTY
                                    * (1 + upwardSpeed)
                            end
                        end

                        local first = node.first

                        if depth == 1 then
                            first = action
                        end

                        local cooldown = math.max(
                            0,
                            MIN_FLAP_INTERVAL - (tick - flap)
                        )

                        local key =
                            math.floor(y / 96)
                            .. ":"
                            .. math.floor(v / 47)
                            .. ":"
                            .. cooldown
                            .. ":"
                            .. first

                        local old = visited[key]

                        if not old or cost < old.cost then
                            visited[key] = {
                                y = y,
                                v = v,
                                flap = flap,
                                cost = cost,
                                first = first
                            }
                        end
                    end
                end
            end
        end

        for _, candidate in pairs(visited) do
            candidates[#candidates + 1] = candidate
        end

        if #candidates == 0 then
            break
        end

        table.sort(candidates, function(a, b)
            return a.cost < b.cost
        end)

        bestAction = candidates[1].first

        beam = {}

        for i = 1, math.min(
            BEAM_WIDTH,
            #candidates
        ) do
            beam[i] = candidates[i]
        end
    end

    return bestAction
end

-- STATUS DA INTERFACE

local currentStatus

local function setStatus(status)
    if currentStatus == status then
        return
    end

    currentStatus = status

    if status == "OFF" then

        toggle.Text = "AUTO PLAY: OFF"

        toggle.BackgroundColor3 =
            Color3.fromRGB(155, 45, 55)

        version.Text = "Pronto para jogar"

    elseif status == "WAITING" then

        toggle.Text = "AGUARDANDO..."

        toggle.BackgroundColor3 =
            Color3.fromRGB(170, 115, 35)

        version.Text = "INICIE A PARTIDA"

    elseif status == "ACTIVE" then

        toggle.Text = "AUTO PLAY: ON"

        toggle.BackgroundColor3 =
            Color3.fromRGB(35, 150, 95)

        version.Text = "Pronto para jogar"

    elseif status == "ERROR" then

        toggle.Text = "AUTO PLAY: OFF"

        toggle.BackgroundColor3 =
            Color3.fromRGB(155, 45, 55)

        version.Text = "GETGC INDISPONIVEL"
    end
end

-- ATIVAR / DESATIVAR

toggle.MouseButton1Click:Connect(function()
    if enabled then
        enabled = false
        runner = nil
        lastTick = -1

        setStatus("OFF")
        return
    end

    if type(getgc) ~= "function" then
        setStatus("ERROR")
        return
    end

    enabled = true
    runner = nil
    lastTick = -1
    lastSearch = -math.huge

    setStatus("WAITING")
end)

-- LOOP PRINCIPAL

connection = RunService.Heartbeat:Connect(function()
    if not enabled then
        return
    end

    -- BUSCA AUTOMATICA
    -- Procura apenas quando necessario.

    if not runner then
        local now = os.clock()

        if now - lastSearch < SEARCH_INTERVAL then
            return
        end

        lastSearch = now
        runner = findRunner()

        if not runner then
            setStatus("WAITING")
            return
        end

        lastTick = -1
    end

    local success, state = pcall(runner.Peek)

    if not success or not validState(state) then
        runner = nil
        lastTick = -1

        setStatus("WAITING")
        return
    end

    -- AGUARDAR PRIMEIRO PULO

    if not state.Started or state.Over then
        lastTick = -1

        setStatus("WAITING")

        -- Verifica se existe um novo Runner
        -- apos reiniciar a partida.

        local now = os.clock()

        if now - lastSearch >= SEARCH_INTERVAL then
            lastSearch = now

            local newRunner = findRunner()

            if newRunner then
                runner = newRunner
            end
        end

        return
    end

    setStatus("ACTIVE")

    -- UMA DECISAO POR TICK REAL

    if state.Tick == lastTick then
        return
    end

    lastTick = state.Tick

    local action = predict(state)

    if action == 1 then
        pcall(runner.Push, 1)
    end
end)

-- LIMPEZA

local function cleanupBird()
    enabled = false
    runner = nil

    if connection then
        connection:Disconnect()
        connection = nil
    end

    table.clear(targets)
    table.clear(minimums)
    table.clear(maximums)
    table.clear(activePipe)
end
env.YangBirdCleanup = cleanupBird
env.YangBirdConfig = {
	get = function() return { Enabled = enabled } end,
	set = function(cfg)
		if type(cfg) == "table" then
			enabled = cfg.Enabled == true
			setStatus(enabled and "WAITING" or "OFF")
		end
	end
}
S.birdPage.Destroying:Connect(cleanupBird)
end
 do
-- YANG AUTO SNAKE V1.0
-- Smart Pathfinding

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local W, H = 18, 25
local TOTAL = W * H

local ENV = getgenv and getgenv() or _G

if ENV.YangSnakeCleanup then
    pcall(ENV.YangSnakeCleanup)
end

local enabled = false
local runner
local lastHead
local lastState
local lastRestart = 0
local lastSearch = 0

-- Vizinhos pré-calculados

local neighbors = table.create(TOTAL)

for i = 1, TOTAL do
    local x = (i - 1) % W
    local y = math.floor((i - 1) / W)

    neighbors[i] = {
        y > 0 and i - W or 0,
        x < W - 1 and i + 1 or 0,
        y < H - 1 and i + W or 0,
        x > 0 and i - 1 or 0
    }
end

local function opposite(d)
    return (d + 1) % 4 + 1
end

local function getBody(s)
    local body = table.create(s.Length)

    for i = 1, s.Length do
        body[i] = s.Ring[
            (s.Start + i - 1) % TOTAL + 1
        ]
    end

    return body
end

local function occupied(body)
    local blocked = {}

    for _, cell in ipairs(body) do
        blocked[cell] = true
    end

    return blocked
end

-- Busca BFS

local function BFS(start, goal, blocked, dir)
    if start == goal then
        return {}
    end

    local queue = {start}
    local visited = {[start] = true}
    local previous = {}
    local directions = {}

    local first, last = 1, 1

    while first <= last do
        local cell = queue[first]
        first += 1

        for d = 1, 4 do
            local n = neighbors[cell][d]

            if n ~= 0
                and not visited[n]
                and not blocked[n]
                and not (
                    cell == start
                    and dir
                    and d == opposite(dir)
                )
            then
                visited[n] = true
                previous[n] = cell
                directions[n] = d

                if n == goal then
                    local path = {}
                    local current = goal

                    while current ~= start do
                        path[#path + 1] =
                            directions[current]

                        current = previous[current]
                    end

                    local result = table.create(#path)

                    for i = 1, #path do
                        result[i] = path[#path - i + 1]
                    end

                    return result
                end

                last += 1
                queue[last] = n
            end
        end
    end
end

-- Simulação de movimentos

local function simulate(body, path, food, dir)
    local copy = table.clone(body)
    local blocked = occupied(copy)

    for _, d in ipairs(path) do
        if d == opposite(dir) then
            return nil
        end

        local head = copy[#copy]
        local target = neighbors[head][d]
        local tail = copy[1]

        if target == 0 then
            return nil
        end

        local eating = target == food

        if blocked[target]
            and (target ~= tail or eating)
        then
            return nil
        end

        if not eating then
            blocked[tail] = nil
            table.remove(copy, 1)
        else
            food = 0
        end

        copy[#copy + 1] = target
        blocked[target] = true
        dir = d
    end

    return copy, dir
end

-- Verificação de rota de fuga

local function canEscape(body, dir)
    if #body >= TOTAL then
        return true
    end

    local blocked = occupied(body)
    blocked[body[1]] = nil

    return BFS(
        body[#body],
        body[1],
        blocked,
        dir
    ) ~= nil
end

-- Calcula espaço disponível

local function freeSpace(body)
    local blocked = occupied(body)
    blocked[body[1]] = nil

    local head = body[#body]
    local queue = {head}
    local visited = {[head] = true}

    local first, last = 1, 1

    while first <= last do
        local cell = queue[first]
        first += 1

        for d = 1, 4 do
            local n = neighbors[cell][d]

            if n ~= 0
                and not blocked[n]
                and not visited[n]
            then
                visited[n] = true
                last += 1
                queue[last] = n
            end
        end
    end

    return last
end

-- Inteligência principal

local function chooseDirection(s)
    local body = getBody(s)
    local head = body[#body]
    local tail = body[1]
    local blocked = occupied(body)

    -- Prioridade 1: comida

    if s.Food > 0 then
        local path = BFS(
            head,
            s.Food,
            blocked,
            s.Dir
        )

        if path and #path > 0 then
            local future, dir = simulate(
                body,
                path,
                s.Food,
                s.Dir
            )

            if future and canEscape(future, dir) then
                return path[1], "Buscando comida"
            end
        end
    end

    -- Prioridade 2: seguir cauda

    blocked[tail] = nil

    local path = BFS(
        head,
        tail,
        blocked,
        s.Dir
    )

    if path and #path > 0 then
        local future, dir = simulate(
            body,
            {path[1]},
            s.Food,
            s.Dir
        )

        if future and canEscape(future, dir) then
            return path[1], "Seguindo cauda"
        end
    end

    -- Prioridade 3: maior área livre

    local best
    local bestValue = -math.huge

    for d = 1, 4 do
        if d ~= opposite(s.Dir) then
            local future, dir = simulate(
                body,
                {d},
                s.Food,
                s.Dir
            )

            if future then
                local value = freeSpace(future)

                if canEscape(future, dir) then
                    value += TOTAL
                end

                if value > bestValue then
                    bestValue = value
                    best = d
                end
            end
        end
    end

    return best, "Evitando colisao"
end

-- Localização do Runner

local function validRunner(obj)
    if type(obj) ~= "table" then
        return false
    end

    if type(rawget(obj, "Peek")) ~= "function"
        or type(rawget(obj, "Push")) ~= "function"
        or type(rawget(obj, "Phase")) ~= "function"
        or type(rawget(obj, "Toggle")) ~= "function"
    then
        return false
    end

    local ok, state = pcall(obj.Peek)

    return ok
        and type(state) == "table"
        and type(state.Ring) == "table"
        and type(state.Cells) == "table"
        and #state.Cells == TOTAL
        and type(state.Food) == "number"
        and type(state.Length) == "number"
end

local function findRunner()
    if type(getgc) ~= "function" then
        return nil
    end

    for _, obj in ipairs(getgc(true)) do
        if validRunner(obj) then
            return obj
        end
    end

    return nil
end

-- Interface integrada
local gray=muted
local scoreLabel=label(S.snakePage,"Score: 0 / 447",8,65,302,25,16,white)
scoreLabel.TextXAlignment=Enum.TextXAlignment.Center
scoreLabel.Font=Enum.Font.GothamBold
local sizeLabel=label(S.snakePage,"Tamanho: 3",8,100,302,22,12,gray)
sizeLabel.TextXAlignment=Enum.TextXAlignment.Center
local status=label(S.snakePage,"Desativado",8,130,302,22,12,gray)
status.TextXAlignment=Enum.TextXAlignment.Center
local button=button(S.snakePage,"AUTO SNAKE  •  OFF",8,170,302,38)
create("UIStroke",button,{Color=purple,Thickness=1})
label(S.snakePage,"Snake",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(S.snakePage,"📱 Minigame do telefone",8,27,302,20,11,purple).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", S.snakePage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local function setStatus(text, color)
    if status.Text ~= text then
        status.Text = text
    end

    status.TextColor3 = color or green
end

button.Activated:Connect(function()
    enabled = not enabled
    lastHead = nil

    button.Text = enabled
        and "AUTO SNAKE  •  ON"
        or "AUTO SNAKE  •  OFF"

    button.BackgroundColor3 = enabled
        and Color3.fromRGB(30, 115, 75)
        or Color3.fromRGB(40, 42, 52)

    if enabled then
        runner = nil
        lastSearch = 0
        setStatus("Localizando Snake...", gray)
    else
        setStatus("Desativado", gray)
    end
end)

-- Execução automática

local function update()
    if not enabled then
        return
    end

    if not runner then
        if os.clock() - lastSearch >= 2 then
            lastSearch = os.clock()
            runner = findRunner()

            if runner then
                setStatus("Snake conectado!")
            else
                setStatus("Abra o Snake no celular", red)
            end
        end

        return
    end

    local phase = runner.Phase()

    if phase == "ready" or phase == "over" then
        if os.clock() - lastRestart >= 2 then
            lastRestart = os.clock()
            lastHead = nil

            setStatus("Iniciando partida...")
            runner.Toggle()
        end

        return
    end

    if phase == "paused" then
        setStatus("Partida pausada", gray)
        return
    end

    if phase ~= "playing" then
        setStatus("Aguardando partida...", gray)
        return
    end

    local s = runner.Peek()

    if not s or s.Over then
        return
    end

    if s ~= lastState then
        lastState = s
        lastHead = nil
    end

    local head = s.Ring[
        (s.Start + s.Length - 1) % TOTAL + 1
    ]

    -- Evita recalcular a cada frame

    if head == lastHead then
        return
    end

    if s.Queued > 0 then
        return
    end

    lastHead = head

    local direction, strategy = chooseDirection(s)

    scoreLabel.Text =
        "Score: " .. s.Score .. " / 447"

    sizeLabel.Text =
        "Tamanho: " .. s.Length

    setStatus(strategy or "Sem rota")

    if direction and direction ~= s.Dir then
        runner.Push(direction)
    end
end

local connection

connection = RunService.Heartbeat:Connect(function()
    if not enabled then
        return
    end

    local ok, err = pcall(update)

    if not ok then
        warn("[YANG SNAKE]", err)
        runner = nil
        lastSearch = os.clock()

        setStatus("Reconectando...", red)
    end
end)

local function cleanup()
    enabled = false

    if connection then
        connection:Disconnect()
        connection = nil
    end

    S.snakePage:Destroy()
end

ENV.YangSnakeCleanup = cleanup
ENV.YangSnakeConfig = {
	get = function() return { Enabled = enabled } end,
	set = function(cfg)
		if type(cfg) == "table" then
			enabled = cfg.Enabled == true
			button.Text = enabled and "AUTO SNAKE  —  ON" or "AUTO SNAKE  —  OFF"
			button.BackgroundColor3 = enabled and Color3.fromRGB(30, 115, 75) or Color3.fromRGB(40, 42, 52)
			if enabled then
				runner = nil
				lastSearch = 0
				setStatus("Localizando Snake...", gray)
			else
				setStatus("Desativado", gray)
			end
		end
	end
}

S.snakePage.Destroying:Connect(function()
    enabled=false
    if connection then connection:Disconnect() connection=nil end
end)

print("[YANG] Auto Snake V1.0 carregado!")
end

