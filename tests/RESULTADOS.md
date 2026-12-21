# Resultados dos testes no Studio

## 21/12/2026 — Fase 4 (commit 9881254)

Máquina: computador do Caio (DESKTOP-4HIDQIA), Roblox Studio com `backups/Place1.rbxl` não publicado, Rojo 7.8.0 (o projeto fixa 7.4.4), MCP do Studio ligado. Executado com `node tests/run-studio-tests.cjs <cenário>`, um cenário por vez.

**Resultado: 32 de 39 cenários passaram. Os 7 que falharam não têm relação com a Fase 4**: são falhas de permissão das animações nesta conta.

| Resultado | Cenários |
| --- | --- |
| PASS na primeira execução (31) | progress, round, round3, hud, click, button, catch, leave, marathon, random, rate, warning, settings, join, media, rooms, botstudents, botteacher, entrance, spectate, ambient, abilities, abilityui, botlab, botcafe, vote, hide, events, fases, zones, note |
| PASS na repetição (1) | botescola: na primeira execução a sessão de teste travou e devolveu `nil` em 5 s, e a causa não foi encontrada |
| FAIL nas duas execuções (7) | task, task2, chair, minigamewrong, minigamefast, minigameui (`Tempo esgotado: animação da tarefa`) e board (`Tempo esgotado: animação do quadro`) |

### Por que os 7 falharam

As animações de `Config.ANIMATIONS` (Task 129912530193505, Board 127847836598851 e Caught 102620463063613) pertencem à conta do Gabriel. Nesta conta, o Output mostra `Requester does not have permission for Asset` (403). Esses cenários exigem `track.Length > 0`, ou seja, que a animação tenha sido baixada. Numa cópia temporária do teste, sem essa exigência, os 7 passaram. Isso serviu só como diagnóstico e não conta como PASS oficial. Para passarem em outra conta, é preciso que o dono das animações dê permissão a ela, ou que os testes deixem de exigir o download.

### O que o cenário `progress` (Fase 4) confirmou

- Moedas do professor (flagras, participação e vitória) e do aluno (participação), igual ao `Config.REWARDS`.
- O resumo "+N moedas" da partida bate com o saldo.
- Leaderstats de Moedas e Vitórias atualizados.
- Loja: a compra válida funciona. Item inexistente, saldo insuficiente e equipar item que não tem são recusados.
- O cosmético aparece no personagem.
- Após a reconexão, com 2 falhas simuladas do armazenamento, moedas, itens, equipamento e vitórias continuam lá.
- A trava de sessão impede salvar por cima de outro servidor. O aviso `[Dados] ... está em outro servidor; salvamento ignorado.` é esperado neste passo.

### O que ainda não foi testado

- O DataStore real: em place não publicado, o Studio responde "You must publish this place to the web to access DataStore" e o jogo usa a memória. Testar num place publicado de forma privada.
- O placar global (4.4), que depende do DataStore.
- As insígnias (4.10): os IDs ainda estão em 0.
- Os eventos de analytics (4.9) no painel do Creator Dashboard.
- O tutorial (4.8) na tela.

### Problemas encontrados (fora da Fase 4)

- Na primeira execução de `fases`, que passou, apareceu `Script timeout: exhausted allowed execution time` no `BotService`. Suspeita: o laço do `studentBrain` repete sem `task.wait` quando `moveTo` retorna na hora (o `continue` perto da linha 369). Não se repetiu.
- O `run-studio-tests.cjs` às vezes falha com "Abra apenas um Studio..." porque o Studio leva cerca de 1,7 s para aparecer no MCP. Uma espera de alguns segundos antes de `list_roblox_studios` resolve.
