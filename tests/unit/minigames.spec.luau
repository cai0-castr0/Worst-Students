-- Testes das regras dos minigames, sem Studio: luau tests/unit/minigames.spec.luau
local Rules = require("../../src/shared/MinigameRules")

-- Sorteio determinístico no formato do Random do Roblox.
local random = {}
function random:NextInteger(low, high)
	return math.random(low, high)
end
function random:NextNumber(low, high)
	return (low or 0) + math.random() * ((high or 1) - (low or 0))
end
math.randomseed(7)

local checks = 0
local function expect(value, message)
	checks += 1
	assert(value, message)
end

-- Instante em que o marcador passa pela posição `target`.
local function timeAt(target, period)
	return target * period / 2
end

local SPECS = {
	Sequencia = { Kind = "Sequencia", Length = 4, MaxTime = 9 },
	Momento = { Kind = "Momento", Period = 1.4, Width = 0.12, MaxTime = 8 },
	Mirar = { Kind = "Mirar", Period = 1.6, Width = 0.12, MaxTime = 8 },
	Memoria = { Kind = "Memoria", Length = 4, ShowTime = 1.8, MaxTime = 10 },
	Ritmo = { Kind = "Ritmo", Beats = 4, Gap = 0.6, Window = 0.18, MaxTime = 8 },
	Equilibrio = { Kind = "Equilibrio", Duration = 4, Half = 0.17, Need = 0.55, Frequency = 0.3, MaxTime = 8 },
}

for round = 1, 200 do
	local data = Rules.generate(SPECS.Sequencia, random)
	expect(Rules.validate("Sequencia", data, table.clone(data.Sequence), 2), "sequência certa")
	expect(not Rules.validate("Sequencia", data, table.clone(data.Sequence), 0.2), "sequência rápida demais")
	expect(not Rules.validate("Sequencia", data, {}, 2), "sequência vazia")

	data = Rules.generate(SPECS.Momento, random)
	local press = timeAt(data.Center, data.Period) + data.Period
	expect(Rules.validate("Momento", data, press, press + 0.1), "momento certo")
	expect(not Rules.validate("Momento", data, press, press + 1), "momento com atraso grande")
	expect(not Rules.validate("Momento", data, 0 / 0, 1), "momento NaN")

	data = Rules.generate(SPECS.Mirar, random)
	local first = timeAt(data.Direction, data.Period)
	local second = first + data.Period + timeAt(data.Power, data.Period)
	expect(Rules.validate("Mirar", data, { first, second }, second + 0.1), "mira certa")
	expect(not Rules.validate("Mirar", data, { first, first }, first + 0.1), "mira sem segundo toque")
	expect(not Rules.validate("Mirar", data, { "a" }, 2), "mira adulterada")

	data = Rules.generate(SPECS.Memoria, random)
	expect(Rules.validate("Memoria", data, table.clone(data.Sequence), 4), "memória certa")
	expect(not Rules.validate("Memoria", data, table.clone(data.Sequence), 1), "memória respondida antes de sumir")
	expect(not Rules.validate("Memoria", data, table.clone(data.Sequence), 11), "memória fora do tempo")

	data = Rules.generate(SPECS.Ritmo, random)
	local last = data.Beats[#data.Beats]
	expect(Rules.validate("Ritmo", data, table.clone(data.Beats), last + 0.1), "ritmo certo")
	local late = table.clone(data.Beats)
	late[2] += 0.4
	expect(not Rules.validate("Ritmo", data, late, last + 0.1), "ritmo fora da janela")

	-- Equilibrar: um "jogador" que corrige a cada 6 passos passa; ficar parado, não.
	data = Rules.generate(SPECS.Equilibrio, random)
	local toggles, holding, y, v = {}, false, 0.5, 0
	for step = 1, Rules.balanceSteps(data) do
		if step % 6 == 1 then
			local want = y + v * 0.15 < Rules.zoneCenter(data, (step + 8) * Rules.STEP)
			if want ~= holding then
				table.insert(toggles, step)
				holding = want
			end
		end
		y, v = Rules.balanceStep(y, v, holding)
	end
	local good = Rules.simulateBalance(data, toggles)
	expect(good >= data.Need, `equilíbrio jogável ({round}: {good})`)
	expect(Rules.validate("Equilibrio", data, toggles, data.Duration + 0.1), "equilíbrio certo")
	expect(not Rules.validate("Equilibrio", data, {}, data.Duration + 0.1), "equilíbrio sem tocar")
	expect(not Rules.validate("Equilibrio", data, { 1 }, data.Duration + 0.1), "equilíbrio só segurando")
	expect(not Rules.validate("Equilibrio", data, toggles, 1), "equilíbrio antes do fim")
	expect(not Rules.validate("Equilibrio", data, { 5, 5 }, data.Duration + 0.1), "passos repetidos")
end

for kind, spec in SPECS do
	local time = Rules.expectedTime(spec)
	expect(time > 0 and time <= spec.MaxTime, `tempo esperado de {kind}: {time}`)
end

print(`OK: {checks} verificações`)
