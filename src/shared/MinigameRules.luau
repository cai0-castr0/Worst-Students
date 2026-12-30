--!strict
-- Regras dos minigames (M5). Sem APIs do Roblox: o servidor usa para sortear e validar, o cliente
-- usa as mesmas contas para desenhar, e os testes rodam fora do Studio.
local Rules = {}

Rules.DIRECTIONS = { "Up", "Down", "Left", "Right" }
Rules.SYMBOLS = { "★", "●", "■", "▲" }
Rules.STEP = 1 / 60 -- passo fixo da simulação do Equilibrar

-- Atraso aceito entre o fim da jogada no cliente e a chegada no servidor.
local MIN_LAG, MAX_LAG = -0.05, 0.35

export type Random = {
	NextInteger: (Random, number, number) -> number,
	NextNumber: (Random, number?, number?) -> number,
}

-- Marcador que vai e volta: 0 -> 1 -> 0 a cada `period` segundos.
function Rules.pingPong(time: number, period: number): number
	local phase = (time / period) % 1
	return if phase < 0.5 then phase * 2 else 2 - phase * 2
end

-- Centro da faixa do Equilibrar no instante `time`.
function Rules.zoneCenter(data: any, time: number): number
	return 0.5 + 0.28 * math.sin(2 * math.pi * data.Frequency * time + data.Phase)
end

-- Um passo da física do marcador: segurar sobe, soltar desce.
function Rules.balanceStep(y: number, v: number, holding: boolean): (number, number)
	local acceleration = if holding then 2.6 else -2.6
	v = (v + acceleration * Rules.STEP) * 0.96
	y += v * Rules.STEP
	if y <= 0 then
		return 0, 0
	elseif y >= 1 then
		return 1, 0
	end
	return y, v
end

function Rules.balanceSteps(data: any): number
	return math.floor(data.Duration / Rules.STEP + 0.5)
end

-- Fração do tempo dentro da faixa, dados os passos em que o botão mudou (aperta, solta, aperta...).
function Rules.simulateBalance(data: any, toggles: { number }): number
	local y, v = 0.5, 0
	local holding = false
	local nextToggle = 1
	local inside = 0
	local steps = Rules.balanceSteps(data)
	for step = 1, steps do
		while toggles[nextToggle] and toggles[nextToggle] <= step do
			holding = not holding
			nextToggle += 1
		end
		y, v = Rules.balanceStep(y, v, holding)
		if math.abs(y - Rules.zoneCenter(data, step * Rules.STEP)) <= data.Half then
			inside += 1
		end
	end
	return inside / steps
end

function Rules.generate(spec: any, random: Random): any
	local data: any = { MaxTime = spec.MaxTime }
	if spec.Kind == "Sequencia" then
		data.Sequence = {}
		for index = 1, spec.Length do
			data.Sequence[index] = Rules.DIRECTIONS[random:NextInteger(1, #Rules.DIRECTIONS)]
		end
	elseif spec.Kind == "Momento" then
		data.Center = random:NextNumber(0.3, 0.7)
		data.Period = spec.Period
		data.Width = spec.Width
	elseif spec.Kind == "Mirar" then
		data.Direction = random:NextNumber(0.25, 0.75)
		data.Power = random:NextNumber(0.35, 0.85)
		data.Period = spec.Period
		data.Width = spec.Width
	elseif spec.Kind == "Memoria" then
		data.Sequence = {}
		for index = 1, spec.Length do
			data.Sequence[index] = random:NextInteger(1, #Rules.SYMBOLS)
		end
		data.ShowTime = spec.ShowTime
	elseif spec.Kind == "Ritmo" then
		data.Beats = {}
		local at = 1
		for index = 1, spec.Beats do
			data.Beats[index] = at
			at += spec.Gap * (if random:NextNumber() < 0.3 then 1.5 else 1)
		end
		data.Window = spec.Window
	elseif spec.Kind == "Equilibrio" then
		data.Duration = spec.Duration
		data.Half = spec.Half
		data.Need = spec.Need
		data.Frequency = spec.Frequency
		data.Phase = random:NextNumber(0, 2 * math.pi)
	else
		error(`Minigame desconhecido: {spec.Kind}`)
	end
	return data
end

local function number(value: any): boolean
	return type(value) == "number" and value == value and value >= 0 and value < 1000
end

local function onTime(elapsed: number, finishedAt: number): boolean
	local lag = elapsed - finishedAt
	return lag >= MIN_LAG and lag <= MAX_LAG
end

local function sameList(answer: any, expected: { any }): boolean
	if type(answer) ~= "table" or #answer ~= #expected then
		return false
	end
	for index, value in expected do
		if answer[index] ~= value then
			return false
		end
	end
	return true
end

-- `answer` vem do cliente: pode ser qualquer coisa. `elapsed` é o tempo medido no servidor.
function Rules.validate(kind: string, data: any, answer: any, elapsed: number): boolean
	if elapsed > data.MaxTime then
		return false
	end
	if kind == "Sequencia" then
		return elapsed >= 0.25 * #data.Sequence and sameList(answer, data.Sequence)
	elseif kind == "Momento" then
		return number(answer)
			and onTime(elapsed, answer)
			and math.abs(Rules.pingPong(answer, data.Period) - data.Center) <= data.Width
	elseif kind == "Mirar" then
		if type(answer) ~= "table" then
			return false
		end
		local first, second = answer[1], answer[2]
		if not number(first) or not number(second) or second - first < 0.1 or not onTime(elapsed, second) then
			return false
		end
		return math.abs(Rules.pingPong(first, data.Period) - data.Direction) <= data.Width
			and math.abs(Rules.pingPong(second - first, data.Period) - data.Power) <= data.Width
	elseif kind == "Memoria" then
		return elapsed >= data.ShowTime + 0.15 * #data.Sequence and sameList(answer, data.Sequence)
	elseif kind == "Ritmo" then
		if type(answer) ~= "table" or #answer ~= #data.Beats then
			return false
		end
		for index, beat in data.Beats do
			local press = answer[index]
			if not number(press) or math.abs(press - beat) > data.Window then
				return false
			end
		end
		return onTime(elapsed, answer[#answer])
	elseif kind == "Equilibrio" then
		if type(answer) ~= "table" or #answer > 300 or elapsed < data.Duration - 0.1 then
			return false
		end
		local last = 0
		for index = 1, #answer do
			local step = answer[index]
			if not number(step) or step % 1 ~= 0 or step <= last then
				return false
			end
			last = step
		end
		return Rules.simulateBalance(data, answer) >= data.Need
	end
	return false
end

-- Tempo que uma pessoa costuma levar: o aluno-bot fica exposto pelo mesmo tempo.
function Rules.expectedTime(spec: any): number
	if spec.Kind == "Sequencia" then
		return 0.6 * spec.Length + 0.5
	elseif spec.Kind == "Momento" then
		return spec.Period * 1.5
	elseif spec.Kind == "Mirar" then
		return spec.Period * 2
	elseif spec.Kind == "Memoria" then
		return spec.ShowTime + 0.6 * spec.Length
	elseif spec.Kind == "Ritmo" then
		return 1 + spec.Gap * spec.Beats * 1.1
	elseif spec.Kind == "Equilibrio" then
		return spec.Duration + 0.2
	end
	return 0
end

return Rules
