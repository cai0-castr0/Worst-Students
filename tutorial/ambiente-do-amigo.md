# Montar o mesmo ambiente em outra máquina (e testar)

Para quem tem acesso ao repositório e **não** está no computador do Gabriel. Ao final você terá o mesmo código, o mesmo mapa, o Rojo sincronizando, o MCP do Studio conectado e a suíte de testes rodando. Sistema: **Windows**.

Resumo do que existe onde:

| O que | Onde fica |
| --- | --- |
| Código (servidor, cliente, compartilhado) | Repositório Git, pastas `src/` |
| Mapa `SalaDeAula`, animações geradas, lobby | **Só no arquivo do place**: `backups/Place1.rbxl` (versionado) |
| Mapas `Laboratorio`, `Refeitorio`, `Escola` | Gerados por código (`MapFactory`); não dependem do place |
| Testes automáticos | `tests/` |

## 0. Pré-requisitos

Instale e entre com a sua conta Roblox:

1. [Roblox Studio](https://create.roblox.com/).
2. [Git](https://git-scm.com/download/win).
3. [Node.js](https://nodejs.org/) (qualquer versão atual; os testes usam só o Node).
4. [Rokit](https://github.com/rojo-rbx/rokit) (instala o Rojo na versão certa).
5. [Claude Code](https://code.claude.com/docs/en/setup) (opcional, mas é quem usa o MCP; os testes automáticos não precisam dele, só do `mcp.bat` do Studio).

## 1. Clone e use a branch `main`

A branch `dev` foi encerrada: todo o trabalho está na `main`. Antes de cada push rode os testes relevantes e nunca use force push.

```powershell
git clone https://github.com/cai0-castr0/Worst-Students.git
cd Worst-Students
git pull
```

Não crie outras branches (regra do `AGENTS.md`). Confirme com `git status`: deve estar em `main` e limpo.

## 2. Instale as ferramentas do projeto

Na pasta do projeto:

```powershell
rokit install
rojo --version      # deve mostrar 7.4.4
```

Se `rojo` não for reconhecido, feche e abra o PowerShell (o Rokit precisa estar no `PATH`).

Instale o plugin do Rojo no Studio:

```powershell
rojo plugin install
```

## 3. Abra o mapa (o passo mais importante)

O `.rbxl` normal é ignorado pelo Git, mas **`backups/Place1.rbxl` é versionado** e tem o que não está no código (SalaDeAula, animações geradas).

1. Copie `backups/Place1.rbxl` para fora da pasta `backups` se quiser editar (por exemplo, `Place1.rbxl` na raiz do projeto, que o Git ignora). Assim você não suja o backup.
2. Abra essa cópia no Roblox Studio (Arquivo → Abrir do arquivo).
3. No Explorer, confira que existe `ServerStorage → Maps → SalaDeAula`. Se não existir, o jogo recria a sala por código, mas sem a arte original.

> Abra o place **sem publicar**. Não use Arquivo → Publicar: isso criaria uma experiência na sua conta. O jogo é testado localmente.

Animações: os IDs em `src/shared/Config.luau` pertencem à conta do Gabriel. Se na sua conta as animações não tocarem (aparece erro de permissão no Output), isso não afeta a lógica e o jogo segue funcionando sem elas, **mas os cenários task, task2, chair, board e minigame* falham** (eles exigem que a animação baixe). Ver `tests/RESULTADOS.md`. Detalhes em `ASSETS.md`.

## 4. Conecte o Rojo

1. Em um PowerShell na pasta do projeto, deixe rodando:

   ```powershell
   rojo serve
   ```

2. No Studio, com o place aberto: aba **Plugins → Rojo → Connect** (endereço normalmente `localhost:34872`).
3. Se o plugin mostrar uma tela de revisão das mudanças, **aceite** (Accept) para o Studio receber o código.

Confira no Explorer que existem:

- `ServerScriptService → Server` (com `GameService`, `BotService`, `MapFactory`...);
- `ReplicatedStorage → Shared`;
- `StarterPlayer → StarterPlayerScripts → Client` (com `Minigame`, `UITheme`...).

**Sinal de que o sync está certo:** `StarterPlayerScripts.Client.Minigame` e `ServerScriptService.Server.MapFactory` existem. Se o Rojo disser "Synced X hours ago" ou faltarem esses módulos, clique **Disconnect**, depois **Connect** de novo e aceite a revisão. Testar com código antigo dá falhas confusas.

Regra de ouro: **não edite scripts no Studio**; edite os arquivos em `src/` (o Rojo sobrescreve o Studio).

## 5. Conecte o MCP do Studio

Os testes automáticos conversam com o Studio por esse canal.

1. No Studio, abra o **Assistant** → **… → Manage MCP Servers** → ative **Enable Studio as MCP server**.
2. Para usar com o Claude Code: em **Quick connect** escolha **Claude Code**, ou cadastre pelo terminal:

   ```powershell
   claude mcp add --transport stdio Roblox_Studio -- cmd.exe /c '%LOCALAPPDATA%\Roblox\mcp.bat'
   claude mcp list
   ```

3. Confirme que existe o arquivo `%LOCALAPPDATA%\Roblox\mcp.bat` (o Studio o cria ao ativar o MCP). O executor de testes usa exatamente esse arquivo.

## 6. Rode os testes

Regras para dar certo:

- **Apenas um** Studio aberto, em modo **Edit** (fora do Play).
- Rojo conectado e sincronizado (passo 4).
- Nenhum outro cliente MCP ocupando o Studio.

Na raiz do projeto:

```powershell
node tests/run-studio-tests.cjs round          # um cenário, teste rápido
node tests/run-studio-tests.cjs task catch hide  # alguns cenários
node tests/run-studio-tests.cjs                # todos (demora mais de 10 minutos)
```

Saída esperada: uma linha `PASS: WorstStudents:<nome>` por cenário. O executor **para no primeiro FAIL**.

Dicas de uso:

- A suíte completa passa de 10 minutos. Rode em partes (por exemplo 15 cenários de cada vez) ou em segundo plano.
- O cenário `vote` é intermitente (usa cliques virtuais). Se falhar na suíte, rode sozinho: `node tests/run-studio-tests.cjs vote`.
- Os testes inserem scripts temporários no place (`WorstStudentsTemporaryTest` em `ServerScriptService` e `WorstStudentsTemporaryClient` em `StarterPlayerScripts`) e os removem no fim. Se você interromper no meio, apague esses dois no Explorer, senão o próximo teste falha com "Já existem scripts temporários".
- Erro "Abra apenas um Studio ... em modo de edição": pare o Play e feche os outros Studios.
- Não salve o place com os scripts temporários dentro.

## 7. Teste jogando (manual)

1. Com o Rojo conectado, clique em **Play** no Studio. Você nasce no lobby.
2. Pise em um quadrado colorido. **Treino** começa sozinho, completando a sala com bots (basta 1 jogador).
3. Para testar com várias pessoas na máquina: aba **Test → Clients and Servers**, 2 a 6 jogadores, **Start**. Cada janela entra em uma sala diferente do lobby, ou todas no mesmo quadrado.
4. Controles: **E** (segurar) faz tarefa; **F** esconde-se em carteiras/estantes/árvores/boxes; **Esc** cancela um minigame; teclas de habilidade aparecem como botões; o Professor flagra com clique/toque.
5. Celular: **Test → Device** simula aparelhos (por exemplo iPhone em retrato) para conferir a interface.

## 8. Fluxo de trabalho com Git

- Trabalhe e faça commit na `main`. Antes de começar: `git pull`.
- Rode os testes relevantes e envie com `git push origin main`. Nunca use force push.
- Se o GitHub passar a exigir pull request ou revisão na `main`, siga a regra; não tente contornar.
- Se mexer no mapa do place (SalaDeAula, lobby), salve o place e atualize `backups/Place1.rbxl` num commit **combinado** com o Gabriel, para dois não sobrescreverem o arquivo do outro (é binário e não dá para fazer merge).
- Não commite chaves, `.env` nem credenciais.

## 9. Checklist: ambiente equivalente

- [ ] `git status` mostra a branch `main`, limpa, atualizada com `origin/main`.
- [ ] `rojo --version` mostra 7.4.4.
- [ ] Place aberto a partir de `backups/Place1.rbxl` e `ServerStorage.Maps.SalaDeAula` presente.
- [ ] Rojo conectado; `Client.Minigame` e `Server.MapFactory` aparecem no Explorer.
- [ ] MCP ativo e `%LOCALAPPDATA%\Roblox\mcp.bat` existe.
- [ ] `node tests/run-studio-tests.cjs round` termina em `PASS`.
- [ ] `node tests/run-studio-tests.cjs fases hide` termina em `PASS` (valida o jogo em fases com bots e o esconder-se).

Se todos os itens estiverem marcados, o seu ambiente equivale ao do Gabriel. O tutorial mais geral, com mais contexto sobre cada ferramenta, é [como-testar-no-roblox.md](como-testar-no-roblox.md).
