# Testes da Fase 1

No Windows, instale o Node.js, abra o `Place1.rbxl` no Roblox Studio, conecte o Rojo e ative o MCP do Studio. Deixe apenas uma janela do Studio aberta e fora do modo Play.

Na raiz do projeto, execute:

```powershell
node tests/run-studio-tests.cjs
```

O comando inicia sessões locais simuladas com dois ou três jogadores (levados ao quadrado de uma sala do lobby) e verifica o ciclo, saída no intervalo, tarefa, quadro, interface, clique de flagrante e condições de vitória. Para rodar apenas alguns cenários, use por exemplo:

```powershell
node tests/run-studio-tests.cjs task catch
```

Os scripts de teste são inseridos temporariamente no Studio e removidos ao final. Se o processo for interrompido antes da limpeza, remova `WorstStudentsTemporaryTest` de `ServerScriptService` e `WorstStudentsTemporaryClient` de `StarterPlayerScripts` no Studio. Os testes não publicam o jogo. Eles complementam, mas não substituem, partidas com pessoas reais.

O cenário `progress` (Fase 4) troca o DataStore por um armazenamento em memória durante o teste, então não precisa do acesso às APIs no Studio e não mexe em dados reais. Para testar o DataStore de verdade, habilite *Game Settings > Security > Enable Studio Access to API Services*; no Studio o jogo usa lojas com o sufixo `_Studio`.

## Regras dos minigames sem o Studio

As regras de `src/shared/MinigameRules.luau` não usam APIs do Roblox e podem ser testadas com o [Luau de linha de comando](https://github.com/luau-lang/luau/releases):

```powershell
luau tests/unit/minigames.spec.luau
```
