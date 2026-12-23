# Worst Students — plano do projeto

Este TODO transforma o documento **“Roteiro completo do Worst Students”** em etapas para levar o projeto da versão atual até um jogo completo e público. A numeração das entregas segue a do roteiro para facilitar a conversa: por exemplo, “vamos fazer a 1.4”.

Use `[x]` para o que foi concluído e `[ ]` para o que ainda falta. Cada entrega deve ser testada antes de ser marcada. Os números de jogadores, tempos e recompensas são pontos de partida e podem mudar depois dos testes.

## Onde estamos

- [x] Projeto inicial criado com pastas de servidor, cliente e configurações compartilhadas.
- [x] Rojo instalado e conectado ao Roblox Studio; MCP do Studio respondeu nesta sessão.
- [x] Primeira sala simples criada no Studio e salva localmente em `Place1.rbxl`.
- [x] Inicialização dos scripts de servidor e cliente verificada no Studio.
- [x] Corrigir a verificação do número de jogadores no fim da contagem da primeira implementação de rodadas.
- [x] Testar o ciclo de rodadas com dois jogadores simulados no Studio. A implementação está na `main`.
- [x] Adaptar a sala local à estrutura exigida em **1.S** e salvar o place. O código também cria uma sala simples caso o place aberto não tenha o mapa.
- [ ] Investigar o erro do plugin Combat R15 - R6 e os avisos de asset observados no teste, caso persistam.

**Marco final:** uma experiência Roblox pública, com partidas completas, três mapas, progressão salva, loja, tutorial, testes e operação após o lançamento. O Game Pass é opcional.

## Como vamos trabalhar

- [ ] Usar entregas pequenas e ordenadas por dependência. Cada uma deve ter uma descrição e um modo de teste. Trabalhar na `main` e rodar os cenários relevantes antes de cada push, conforme o `AGENTS.md`.
- [ ] Antes de começar uma entrega, combinar quem assume. Quem não fez a PR revisa e testa antes do merge; Caio e Gabriel decidem juntos as regras, o balanceamento e a monetização.
- [ ] Registrar as entregas em issues, se os dois escolherem usar esse fluxo.
- [ ] Manter no repositório os scripts sincronizados pelo Rojo; combinar como revisar mudanças feitas diretamente no Studio para que não sejam sobrescritas.
- [ ] Usar uma cópia local do place para testes individuais e combinar apenas uma conexão Rojo por vez no place compartilhado.
- [ ] Definir uma rotina de salvar, publicar versões privadas e recuperar o mapa. Os arquivos `.rbxl` e `.rbxlx` estão ignorados pelo Git; garantir uma cópia segura antes de depender apenas do arquivo local.
- [ ] Anotar novas ideias ao final de cada fase sem bloquear a entrega em andamento.

O roteiro atribui trilhas para Caio e Gabriel, mas apresenta uma divergência sobre quem faz a **1.1**. Confirmar a divisão juntos antes de criar as issues; manter a revisão cruzada. Ferramentas como o MCP podem ajudar no trabalho de Studio, com revisão dos dois.

## Fase 0 — Preparação

**Objetivo:** ter ambiente, mapa e colaboração preparados para desenvolver e testar com segurança.

- [x] **0.1 — Rodadas:** ciclo na `main`, testado com dois jogadores simulados, incluindo a volta à espera após uma saída.
- [ ] **0.2 — Experiência:** decidir a titularidade conjunta, criar ou escolher o grupo do Roblox, combinar por escrito responsáveis e divisão de receita e publicar o place de forma privada. Verificar permissões e opções atuais do Roblox antes de configurar.
- [ ] **0.3 — Colaboração:** dar acesso ao repositório e à experiência, configurar colaboração no Studio e confirmar que os dois conseguem abrir e testar cópias do projeto.
- [ ] **0.4 — Estrutura no Studio:** preparar `Workspace/Lobby`, um ponto de nascimento no lobby, `ServerStorage/Maps` e `ReplicatedStorage/Assets`. Manter os nomes e a responsabilidade de cada pasta documentados.
- [ ] **0.5 — Fluxo de trabalho:** combinar criação de issues e PRs, revisão cruzada, testes, backups do mapa e publicação de versões privadas.
- [ ] Definir ambiente seguro para testar dados persistentes e habilitar acesso aos serviços de API no Studio somente quando necessário, evitando afetar dados reais.

**Pronto quando:** os dois conseguem colaborar, existe uma versão privada recuperável e a base de rodadas está testada ou sua implementação está claramente planejada.

## Fase 1 — Protótipo: primeira partida completa

**Objetivo:** jogar uma rodada do começo ao fim com professor e alunos.

### Preparação do mapa

- [x] **1.S — Sala em blocos:** adaptar a sala existente e colocá-la como `ServerStorage/Maps/SalaDeAula`, com piso, paredes, acesso, quadro, mesa do professor e carteiras. O arquivo local foi salvo no Studio.
- [x] Criar `Spawns/Professor` e `Spawns/Aluno1` a `Aluno6`, invisíveis e sem colisão; criar também um ponto `Diretoria` fora da sala.
- [x] Preparar os pontos de interação e preservar os nomes e tags usados pelos scripts. A definição final de jogadores continua na seção de decisões.

### Entregas

- [x] **1.1 — Sorteio de papéis:** um Professor e os demais Alunos; teste simulado com três jogadores.
- [x] **1.2 — Estado e relógio:** espera, intervalo, partida e resultado exibidos na interface; teste em dois clientes simulados.
- [x] **1.3 — Carregamento do mapa:** copiar a sala, posicionar os papéis, devolver jogadores ao lobby e remover o mapa ao final.
- [x] **1.4 — Base de tarefas:** definições compartilhadas, interações e validação no servidor.
- [x] **1.5 — Bolinha de papel:** tarefa nas carteiras com progresso contado no servidor; conclusão testada com entrada simulada.
- [x] **1.6 — Professor no quadro:** interação para escrever, virar para o quadro e registrar o estado de costas; testada com entrada simulada.
- [x] **1.7 — Flagra:** clique testado e validação de tarefa em andamento, campo de visão, obstáculos e professor de costas.
- [x] **1.8 — Advertências e diretoria:** limite de flagras e eliminação testados no servidor.
- [x] **1.9 — Vitória:** testadas vitória dos alunos por tarefas e vitória do professor por flagras e tempo.
- [x] **1.10 — Interface por papel:** interfaces dos dois papéis testadas nos clientes simulados.
- [x] **1.11 — Resultado:** vencedor e resumo exibidos; retorno para nova rodada testado.

- [ ] Jogar pelo menos cinco partidas com amigos, anotar dúvidas e problemas e ajustar tempos, meta e advertências.

Os cenários automatizados ficam em `tests/` e foram executados no Studio, incluindo cinco rodadas simuladas consecutivas. A aprovação da fase ainda depende das cinco partidas com amigos; testes simulados não substituem esse retorno.

**Pronto quando:** uma partida completa pode ser iniciada, jogada, encerrada e reiniciada sem intervenção manual.

## Fase 2 — Jogável: clareza, sensação e segurança

**Objetivo:** tornar a partida compreensível, variada e confortável em diferentes dispositivos.

- [x] **2.1 — Colar na prova:** tarefa mais longa e barulhenta, valendo mais pontos. Testada no cenário `task2`: aparece nas carteiras e soma o valor definido.
- [x] **2.2 — Trocar a cadeira do professor:** tarefa arriscada junto à mesa do professor. Testada no cenário `chair`: um ponto por sala e recompensa correta.
- [x] **2.3 — Sortear tarefas:** variar os pontos ativos a cada rodada. Testada no cenário `random`.
- [x] **2.4 — Sons:** sinal, papel, conclusão, flagra e vitória, tocados para os jogadores corretos. IDs e créditos em `ASSETS.md`; carregamento testado no cenário `media`.
- [x] **2.5 — Animações:** animações de tarefa, escrita e flagra geradas e integradas (somente R15). Revisar permissões se a experiência mudar de dono; ver `ASSETS.md`.
- [x] **2.6 — Alerta ao aluno:** indica quando o professor está olhando em sua direção. Testado no cenário `warning`.
- [ ] **2.7 — Celular e console:** botão FLAGRAR, textos por tipo de entrada e interface escalável implementados e testados com clique virtual (cenário `button`). **Falta:** completar uma partida em celular e em controle reais.
- [x] **2.8 — Segurança:** validação no servidor de ações, papéis, distância, estado e frequência de pedidos. Testada nos cenários `rate` e `catch`.
- [x] **2.9 — Entrada no meio da rodada:** novos jogadores ficam no lobby até a rodada seguinte. Testado no cenário `join`.
- [x] **2.10 — Configurações:** volume e dicas ajustáveis durante a sessão. Testadas no cenário `settings`.
- [x] **2.11 — Lobby:** `LobbyService` monta o ponto de nascimento, bancos, quadrados e placas das salas. A primeira revisão visual acrescentou armários, livros, janelas, luminárias e uma moldura para o letreiro. O placar de vitórias (4.4) tem espaço na parede direita. O cenário `rooms` cobre a entrada e o retorno ao lobby.
- [x] **2.12 — Salas com quadrado de entrada:** cinco quadrados (Treino e salas de 3 a 6), com fila, contador de vagas e tempo de espera na placa. Sair do quadrado libera a vaga. A partida começa quando a sala enche ou após `QUEUE_WAIT`, com o mínimo de jogadores, e sorteia o professor entre os participantes. O servidor roda uma partida por vez e as demais filas continuam abertas. Testado em `rooms`, `leave`, `marathon` e `roomqueue`, que coloca duas salas na fila e verifica saída e retorno à segunda fila durante a primeira partida. O Treino aceita um jogador com `BOTS_ENABLED`.
- [x] **2.13 — Entrada do professor:** *(implementada: `GameService.entrance`, câmera lateral e aviso no cliente; ponto `Entrada` criado automaticamente no fundo da sala; tarefas e flagras ficam bloqueados durante a cena; cenário `entrance`. Falta: porta desenhada e som de abertura. A cena não pode ser pulada por enquanto.)* Antes: animação e cena de entrada na sala (porta que abre, passos, câmera ou aviso para os alunos), com sons e um tempo curto de preparação em que os alunos já podem se posicionar. **Teste:** a cena toca para todos da sala, não trava o relógio e é pulada com segurança se o professor sair.
- [x] **2.15 — Bots jogadores:** *(implementado em `BotService`; testado nos cenários `botstudents` e `botteacher`. Bots só entram no início da partida, não substituem quem sai; dificuldade fixa por `Config`; visual simples por cor, sem roupas.)* bots (aluno e professor) que completam as vagas da sala quando faltam jogadores, ou que preenchem tudo em uma sala de treino. Alunos-bot escolhem tarefas, andam por caminhos, evitam o professor e podem ser flagrados e eliminados; professor-bot patrulha, escreve no quadro, vira e flagra. Regras de projeto: o sorteio de professor inclui bots; bots usam as mesmas regras e validações do servidor (nenhum atalho de vitória); nome e visual identificáveis como bot; saem quando um jogador real entra e não contam para progresso, moedas, insígnias ou placar. Dificuldade configurável. Exige abstrair jogador e bot em `GameService` (hoje usa `Player` e `ProximityPrompt` diretamente). **Teste planejado:** partida de bots sozinha chega ao fim; 1 humano com bots como professor e como aluno; troca de bot por humano; desempenho com seis participantes.
- [x] **2.16 — Alunos do ambiente no lobby:** 4 NPCs (`Config.LOBBY_NPCS`) passeiam pelo lobby, falam balões e dão dicas a quem chega perto; não têm papel nem entram na partida (cenário `ambient`). A versão na escola inteira segue na 3.14.
- [x] **2.14 — Tensão e clareza:** barra de progresso da turma e botão Assistir para eliminados (cenário `spectate`).
- [ ] **2.14b — Passos e sombra do professor** perto dos alunos e avisos curtos de eventos (precisam de sons escolhidos e de teste de percepção com pessoas).
- [ ] Finalizar a arte da sala, substituir ou melhorar modelos e escolher sons; manter pontos, nomes e tags necessários à jogabilidade. Conferir os scripts e permissões de assets de terceiros.
- [ ] Fazer teste fechado com até seis jogadores, incluindo dispositivos diferentes; registrar dúvidas, erros e sugestões.

Os cenários de teste ficam em `tests/`; rode `node tests/run-studio-tests.cjs` com um único Studio aberto em modo de edição. Os cliques virtuais podem falhar de forma intermitente sob carga; repita o cenário isolado antes de investigar.

**Estado da Fase 2:** todas as entregas que dependem só de código estão feitas e testadas (24 cenários em `tests/`). O que resta depende de pessoas ou de arte e **não pode ser concluído por teste simulado**: 2.7 em celular e controle reais, arte final da sala, permissões dos assets de terceiros, 2.14b (sons de passos) e o teste fechado com seis jogadores.

**Pronto quando:** seis pessoas conseguem entender e jogar uma partida, entrando pelo lobby e por uma sala escolhida, com interface, sons, animações e controles adequados.

## Fase 3 — Conteúdo: mais variedade

**Objetivo:** ter três mapas e partidas diferentes entre si.

- [x] **3.1 — Vários mapas:** `MapService` carrega qualquer modelo válido de `ServerStorage/Maps` (Spawns/Professor, Lousa) e completa o que falta; testado com Laboratório e Refeitório (`botlab`, `botcafe`) além da sala de aula. Os dois mapas novos são **gerados por código** (`MapFactory`) como versão funcional; a arte final deve ser feita à mão com os mesmos nomes.
- [ ] **3.1b — Salas simultâneas** (movida da Fase 2, pois depende de posicionar vários mapas ao mesmo tempo, ver 3.1): rodar várias partidas ao mesmo tempo (instâncias separadas do jogo e mapas em posições diferentes) ou usar servidores reservados; decidir antes, ver Decisões. Exige tirar o estado global de `GameService` e dos atributos de `ReplicatedStorage`. **Teste:** duas salas jogando juntas sem interferência de tarefas, relógio, pontos ou papéis.
- [x] **3.2 — Votação:** durante a contagem da sala (10 s), cada jogador vota em um dos mapas; vence o mais votado, **empate e ausência de votos são sorteados**. Testada com cliques reais no cenário `vote`.
- [x] **3.3 — Base de habilidades:** `AbilityDefinitions` (papel, recarga, parâmetros), pedido validado no servidor, recarga replicada por atributo, botões com contagem regressiva e `InputContext` (Q/X e R/Y). Bots também usam. Testada no cenário `abilities`. **Obs.:** teclado e controle exigem `Workspace.PlayerScriptsUseInputActionSystem` habilitado pelo desenvolvedor; botões funcionam sem isso.
- [x] **3.4 — Virar rápido:** o professor encerra a escrita e se vira para a sala (recarga de 15 s). Testada em `abilities`.
- [x] **3.5 — Chamar atenção:** alunos num raio de 30 estudos têm a tarefa em andamento **cancelada (o progresso da tarefa se perde)** e não podem começar outra por 3 s; recarga de 20 s. Testada em `abilities`.
- [x] **3.6 — Distração:** o aluno cria um barulho com marcador visível e som; o professor a até 25 estudos fica 2,5 s sem conseguir flagrar; recarga de 30 s. Testada em `abilities`. **Falta equilibrar** com jogos reais.
- [x] **3.7 — Laboratório:** tarefas exclusivas Misturar poção e Mexer no microscópio, em `PontosExclusivos` (testado em `botlab`).
- [x] **3.8 — Refeitório:** tarefas exclusivas Roubar merenda e Começar guerra de comida (testado em `botcafe`).
- [ ] **3.9 — Balanceamento:** ajustar tempo, meta e habilidades conforme a quantidade de jogadores; testar com grupos pequenos e com seis jogadores.
- [x] **3.10 — Escola grande (versão 1):** mapa `Escola` gerado por código em `MapFactory.buildEscola` (160×96 studs): sala de aula com 8 carteiras e quadro, biblioteca com estantes, banheiro com boxes, corredor com armários, pátio com quadra/árvores/bola e diretoria. Tarefas exclusivas Derrubar livros, Entupir a pia (minigame) e Chutar a bola (minigame); pontos de patrulha para o professor-bot; entrada do professor pelo corredor. Teste `botescola` (caminhos de aluno e professor até cada ponto, bots concluem tarefas). Pendente: arte feita à mão, esconderijos de verdade (3.12), medir desempenho em aparelho fraco e partidas com 6 pessoas. Texto original:  substituir a sala única por uma escola maior com corredor, sala de aula, banheiro, biblioteca e pátio (a lista final sai da decisão sobre o original). Manter spawns, diretoria, caminhos e pontos de tarefa compatíveis; avaliar desempenho (streaming e quantidade de partes) e o tamanho do mapa para seis jogadores. **Teste:** professor consegue cobrir o mapa, alunos têm rotas e esconderijos, e a rodada carrega sem queda de desempenho.
- [x] **3.11 — Minigames de tarefa (versão 1):** Cola, Cadeira, Microscópio e Misturar agora usam minigame (sequência de setas ou momento certo); Bolinha e Roubar merenda seguem segurando E. Servidor sorteia o desafio e valida resposta, tempo mínimo/máximo e distância; acertar antes da duração da tarefa não a encurta (o aluno fica exposto até completar o tempo); erro cancela a tarefa e faz barulho. Painel em toque, mouse, teclado e controle (testes `minigamewrong`, `minigamefast`, `minigameui`). Pendente: mais tipos (ritmo, arrastar), dificuldade por risco/recompensa e tolerância de latência do "momento certo" (hoje o cliente informa o tempo e o servidor limita a diferença a ~0,4 s). Texto original:  trocar o “segurar E” de algumas tarefas por pequenos desafios curtos (por exemplo sequência de teclas, ritmo, arrastar ou acertar o momento), com dificuldade ligada ao risco e à recompensa. O servidor decide o resultado e valida tempo e distância; a interface funciona em toque e controle. **Teste:** acerto concede pontos, erro faz barulho ou falha, e entradas inválidas são rejeitadas.
- [x] **3.12 — Esconder-se (versão 1):** tecla F (ou toque) na cadeira de cada carteira, na estante, na árvore ou no box do banheiro. Escondido: some da vista (quase invisível), fica parado, não é flagrado nem visto pelo professor, não faz tarefa nem usa habilidade; limite de 7 s (`HIDE_MAX`), recarga de 8 s (`HIDE_COOLDOWN`), barulho ao entrar (`HIDE_NOISE_RADIUS`) e botão/tecla para sair. Esconder-se durante uma tarefa a interrompe (sem pontos). Teste `hide`. Pendente: animação de entrar/sair, bots-aluno que se escondem, esconderijos nos mapas Laboratório/Refeitório e na SalaDeAula feita à mão além das carteiras. Texto original:  aluno pode se esconder embaixo da carteira ou da mesa ou atrás de objetos; o professor não o flaga enquanto escondido. Definir limites (tempo, recarga, ruído ao entrar, não conta tarefa enquanto escondido) e animação de entrada e saída. **Depende de 3.3.** **Teste:** não pode ser flagrado escondido, perde o esconderijo ao estourar o limite e não pode abusar de entradas repetidas.
- [x] **3.14 — Alunos do ambiente na escola (versão 1):** 8 NPCs na Escola grande (atributo `AlunosAmbiente` e pasta `Ambiente` do mapa; teto `Config.SCHOOL_NPCS_MAX`) passeiam pelas salas, corredor e pátio, conversam por balões e avisam quando o professor chega perto. Sem papel, sem pontos, não podem ser flagrados e não bloqueiam a visão do flagra; somem ao fim da partida. Teste: `botescola`. Pendente: sentar nas carteiras, interações (testemunhas, empurrão, pedir ajuda), NPCs nos outros mapas, medir desempenho em aparelho fraco. Texto original: NPCs que caminham pelos corredores, pátio e salas, sentam nas carteiras, conversam (balões de fala) e reagem ao professor. **Análise:** (1) são decoração e jogabilidade secundária, separados dos bots da 2.15: não têm papel, não contam como alunos nem como alvo de flagra e têm marcação própria; (2) custo: usar poucos NPCs (meta inicial de 8 a 12 por mapa), caminhos com `PathfindingService` em rotas curtas pré-definidas ou ao longo de waypoints, parar quando não há jogador por perto e usar `SetNetworkOwner(nil)` no servidor para evitar disputa de física; (3) interações candidatas, a escolher: balão de dica para o tutorial, pedir ajuda ou entregar um item, trombar e cair (empurrão), testemunhas que “contam” ao professor se virem uma tarefa (aumenta o risco e dá o que observar), esconderijo atrás de grupos de NPCs e eventos como fila do refeitório ou intervalo no pátio; (4) risco: confundir jogadores e poluir o flagra, então precisam de visual distinto e de uma regra clara; (5) depende da escola grande (3.10) e deve vir depois dos bots (2.15), que fornecem a base de movimento. **Teste:** NPCs circulam sem travar por uma rodada inteira, não afetam tarefas nem vitória, e a taxa de quadros se mantém.
- [ ] **3.15 — Aulas diferentes e circulação entre salas:** a escola passa a ter salas com aulas distintas (Educação Física, Química, Informática, Biblioteca, Refeitório, entre outras). Os jogadores podem sair de uma sala e ir a outra pelos corredores durante a partida; cada aula muda as **tarefas e minigames** disponíveis e dá ao professor **uma forma própria de pegar os alunos**. **Análise:** (1) é a ideia que dá identidade ao jogo e reaproveita 3.7 e 3.8 (laboratório e refeitório), 3.11 (minigames) e 3.3 (habilidades); (2) o professor precisa de regra clara para “qual aula está valendo” (ele pode estar em qualquer sala? a aula troca por horário? ele escolhe a sala ao entrar?), então proponho **sinal de troca de aula em horários fixos**, com aviso para todos, para evitar que ele esteja em todo lugar; (3) cada sala deve declarar `TipoDeAula` e o servidor carrega as regras dela (tarefas, modo de flagra, limites), em vez de código separado por mapa; (4) risco de a partida ficar espalhada e sem encontros: manter a meta de tarefas global e dar incentivo para circular (tarefas exclusivas valem mais); (5) depende de 3.10 (escola grande), 3.3, 3.11 e da decisão sobre o que o jogo original faz. **Teste:** mudar de sala altera tarefas e regras, o professor só usa o modo de flagra da sala em que está e a vitória é contada de forma consistente.
- [ ] **3.16 — Ginásio (Educação Física).** Implementado no Colégio: o professor pode dar uma advertência por contato dentro das linhas da quadra. Obstáculos e esconderijos protegem o aluno. Cada contato contínuo dá no máximo uma advertência. A habilidade **Correr na quadra** substitui Inspecionar nessa aula, dá 40% de velocidade por 3 s, recarrega em 9 s e se encerra ao sair da quadra. A regra vale também para bots. O cenário `gym` cobre troca de aula, limites da quadra e recarga. **Falta:** cena de entrada pulável com os alunos jogando futebol com a bola de basquete, bola compartilhada com chute a gol, passe, esconderijo e confisco, e balanceamento com pessoas.
- [x] **3.13 — Mais mecânicas (versão 1: eventos aleatórios):** escolhidos dois eventos de partida, sorteados em intervalos (`Config.EVENT_*`): **Apagão** (tela escurece e o professor enxerga só metade do alcance) e **Chamada surpresa** (o professor enxerga em volta toda, sem limite de ângulo), ambos com aviso de 2 s e faixa na tela; o servidor decide a visão em `canSee`. Teste `events`. Feito também: **Vigiar** (tecla F: aluno parado por até 10 s salva um colega a até 18 studs de um flagrante, uma vez; se o colega estava com o bilhete, ganha 3 s sem ser flagrado por ele; se andar ou fizer tarefa, perde a vigia) e **Correr** (tecla R). Feita também: **Inspecionar** (professor, tecla F: acerta quem concluiu tarefa nos últimos 20 s, dando advertência; errar deixa o professor 2,5 s sem poder flagrar). Feito também: **Bilhete** (objeto que aparece num ponto de tarefa; o aluno pega, passa a colegas com o botão no portador; +1 por passe e, na entrega, +2 por passe feito; cada aluno recebe o mesmo bilhete uma vez só e segura por 4 s antes de passar; a entrega é no 3º passe ou quando já passou por toda a turma (bots não contam); o professor pode flagrar o portador; perde-se em 25 s; cenário `note`). Pendente (com balanceamento):  de carteira/mochila e sinal antecipado. Texto original: avaliar e escolher entre: itens para os alunos (por exemplo bilhete passado de mão em mão, fone ou cola), distração a distância (derrubar objeto, abrir janela), ações de equipe (um vigia para o colega), armadilhas e investigação do professor (inspecionar mochila ou carteira, conferir presença), e eventos aleatórios (apagão, sinal antecipado, chamada surpresa). Cada ideia entra como entrega própria com teste e balanceamento antes de ir para o jogo.
- [ ] Refazer `Laboratorio` e `Refeitorio` à mão (hoje são gerados por código, sem arte) com estrutura compatível de spawns, diretoria, quadro ou equivalente e pontos de tarefa.
- [ ] Testar votação, carregamento, caminhos, interações e retorno ao lobby nos três mapas.

**Protótipo em fases (Colégio):** mapa único `Colegio` (4 salas + corredor + diretoria) em que cada aula é uma fase: 1 Sala de aula, 2 Ginásio, 3 Laboratório de Química, 4 Refeitório. Cada fase tem meta de pontos, tarefas e minigames próprios (Cesta, Placar, Explodir, Suco etc.), lousa própria e contorno amarelo nas tarefas ativas; ao bater a meta toca o sinal e todos vão para a sala seguinte (`Config.STAGE_TRANSITION`); vencer a última fase vence a partida. Bots com navegação nova (recalcula caminho, detecta travamento, pula) e decisões melhores: o aluno escolhe tarefa longe do professor e foge dele; o professor investiga barulho, se vira para quem ouve, persegue e cobre a sala. Lobby e iluminação com visual novo. Teste `fases`. Pendente: arte feita à mão, sons por fase, animações e balanceamento com pessoas reais.

**Estado da Fase 3:** 3.1 a 3.8 e 3.10 a 3.14 estão funcionais em versão inicial. O Colégio já troca de aula pela meta de pontos e aplica a regra de contato no ginásio. Permanecem abertas as salas simultâneas (3.1b), o balanceamento (3.9), a circulação com regras por sala (3.15), a cena e a bola compartilhada do ginásio (3.16), outras mecânicas da 3.13 e a arte dos mapas.

**Visual:** primeira revisão de arte no lobby e no Colégio, com modelos low-poly próprios, entradas coloridas por aula, iluminação local e brilho suave. O HUD usa o tema de lousa e giz de `UITheme`, com relógio separado, papel destacado e barra de tarefas animada. O aviso de pontuação acompanha o tema. Falta finalizar a arte das salas, ícones, prompts de interação e conferir a interface em aparelhos reais.

- [ ] **Direção de arte para crianças e adolescentes:** deixar o jogo e a interface mais vivos com cores por ambiente e papel, modelos mais expressivos e efeitos pontuais. Usar uma paleta equilibrada e medir a fluidez em aparelhos mais fracos.
- [ ] **HUD com menos texto:** trocar blocos permanentes por ícones, indicadores de objetivo e mensagens curtas no momento em que forem úteis. Testar se quem joga pela primeira vez entende o que fazer como aluno ou professor.
- [ ] **Acesso às configurações (2.10):** avaliar retirar o botão do HUD ou mover volume e dicas para um ícone discreto em um canto ou para um menu de pausa. Manter os controles acessíveis nos dispositivos já previstos.
- [ ] **Movimento e decisões dos bots (2.15):** melhorar a movimentação dos alunos e, em especial, a patrulha, a investigação e a perseguição do professor. `BotService` já recalcula rotas quando elas ficam bloqueadas ou o alvo muda de posição. A pesquisa encontrou módulos de navegação e de replay. Um replay reproduz movimentos gravados. Para decisões durante a partida, o professor precisa combinar o último lugar onde viu um aluno, rotas pelo mapa, tempos de reação e as regras de cada aula. Comparar com partidas humanas e medir o custo com seis participantes. [Guia de pathfinding do Roblox](https://create.roblox.com/docs/characters/pathfinding), [módulo SimplePath](https://github.com/ahmicy/simplepath), [exemplo de módulo de replay](https://github.com/jakedog17/Replay-Module).

**Pronto quando:** a escola grande, o laboratório e o refeitório funcionam com tarefas, minigames e habilidades equilibrados.

## Fase 4 — Lançamento: progresso e conteúdo final

**Objetivo:** preparar retenção, economia, apresentação e acesso público.

- [ ] **4.1 — Dados:** `DataService` tenta salvar até 4 vezes com `UpdateAsync`, usa trava de sessão por servidor e salva ao sair, no intervalo de `DATA_AUTOSAVE`, no fim da partida e no `BindToClose`. Se o carregamento falhar, o jogador recebe um aviso e pode jogar sem gravar progresso. `progress` já passou no Studio com armazenamento em memória e falhas simuladas. **Falta:** validar o DataStore real e a reconexão em um place privado.
- [x] **4.2 — Moedas:** *(implementado em `ProgressService`, valores em `Config.REWARDS`; partidas com bots rendem metade; o resultado mostra “+N moedas”.)* conceder recompensas por tarefas, flagras e vitória, e salvá-las. **Teste:** valores do resultado batem com o saldo após reconexão.
- [x] **4.3 — Leaderstats:** *(implementado: Moedas e Vitórias.)* mostrar moedas e vitórias na lista de jogadores.
- [ ] **4.4 — Placar global:** *(implementado em `LeaderboardService`: quadro `PlacarGlobal` na parede direita do lobby, top 10 por vitórias, gravação agrupada e leitura a cada `LEADERBOARD_REFRESH` s, aviso se o serviço falhar.)* apresentar líderes por vitórias no lobby, com atualização controlada e tratamento de erro.
- [x] **4.5 — Cosméticos:** *(implementado: 4 chapéus e 3 mochilas em `CosmeticDefinitions`, montados com peças simples no servidor, sem colisão nem bloqueio do flagra; somem junto com o aluno escondido.)* criar catálogo e equipar chapéus e mochilas visíveis aos demais jogadores.
- [x] **4.6 — Loja:** *(implementada em `ShopService` + `Progress.client.luau`: botão Loja no lobby, comprar, equipar e tirar, validado no servidor; compra bloqueada se o progresso não carregou.)* comprar cosméticos com moedas e salvar posse e equipamento. **Depende de 4.1 e 4.2.** **Teste:** compra, saldo e item persistem após reconexão.
- [x] **Loja com modelos 3D:** os sete cosméticos aparecem em cartões com o modelo, o nome e a ação de compra ou equipamento. As prévias são montadas na primeira abertura da loja e usam a mesma geometria dos itens equipados. Testado nos cenários `shopui` e `progress`.
- [ ] **4.7 — Game Pass (opcional):** se os dois aprovarem, definir benefício, criar o passe e verificar compra e concessão conforme o fluxo vigente do Roblox. Proposta detalhada na 4.17 (passe por temporada).
- [ ] **4.8 — Tutorial:** *(implementado: cartão de 3 passos na primeira partida como Aluno e como Professor, sem travar o jogo; conclusão salva por papel.)* ensinar objetivos e controles por papel na primeira partida; registrar a conclusão.
- [ ] **4.9 — Analytics:** *(implementado em `AnalyticsTracker`: funil de entrada em 5 passos (entrou, fila, primeira partida, tutorial, primeira partida concluída), eventos PartidaIniciada, PartidaTerminada, SaiuNaPartida, Retorno e TutorialConcluido, e economia de moedas (ganho e loja).)* medir entrada, primeira rodada e retorno, com eventos suficientes para identificar abandono e problemas.
- [ ] **4.10 — Insígnias:** *(implementado; **falta criar as 3 insígnias no Creator Dashboard e colocar os IDs em `Config.BADGES`** (0 = desligada). Quem já cumpriu a condição recebe na próxima entrada.)* conceder insígnias por primeira vitória, primeiro flagra e 100 tarefas, com IDs e tratamento de falhas.
- [ ] **4.11 — Fidelidade ao original:** comparar as telas, fluxos e mecânicas do jogo que nos inspira com o nosso e ajustar o que falta, usando identidade própria (nome, arte, sons, textos e código nossos) e sem copiar assets ou marca. Ver Decisões.
- [ ] Criar ou selecionar cosméticos, animações, sons, ícone e imagens; conferir permissões de uso e publicar os assets necessários.
- [ ] Preparar nome e descrições em português e inglês, imagens da página, limite de jogadores e classificação etária.
- [ ] Testar dados, compras com moeda do jogo, cosméticos e insígnias em ambiente apropriado; confirmar que falhas não causam perda ou duplicação de progresso.

**Estado da Fase 4:** 4.1 a 4.6 e 4.8 a 4.10 implementadas em código. O cenário `progress` passou no Studio em 21/12 (moedas, vitórias, leaderstats, loja, reconexão com falhas simuladas e trava de sessão); ver `tests/RESULTADOS.md`. 4.1, 4.4, 4.8, 4.9 e 4.10 continuam abertas até o teste em place publicado (DataStore real, placar, analytics, insígnias com ID) e o teste do tutorial na tela. Ficam para decisão ou ação de vocês: 4.7 (Game Pass, opcional), 4.11 (comparação com o original), IDs das insígnias, habilitar o acesso às APIs no Studio para testar o DataStore de verdade e o teste em servidor publicado privado.

**Pronto quando:** o conteúdo previsto funciona de ponta a ponta e os dados sobrevivem a novas sessões.

## Proposta — Classes, itens, missões e passe (ideia mutável)

**Objetivo:** dar aos jogadores motivos para voltar (classes, coleção, missões e temporada) sem estragar o equilíbrio da partida.

**Situação:** ideia do Caio, detalhada em 22/12/2026. Nada disto está no código e tudo pode mudar. **Todos os números são pontos de partida, ainda por testar no Studio e com pessoas.** Falta confirmar com o Gabriel, porque regras, balanceamento e monetização são decididos pelos dois. Os pontos marcados como *sugestão em aberto* ainda não foram decididos.

### 4.12 — Economia de moedas

- [ ] Multiplicar por 10 o que o jogo paga (`Config.REWARDS`). Partidas com bots continuam rendendo metade.

| Ação | Hoje | Proposta |
| --- | --- | --- |
| Cada ponto de tarefa | 2 | 20 |
| Cada flagra | 5 | 50 |
| Terminar a partida | 5 | 50 |
| Vencer | 20 | 200 |

- [ ] Multiplicar por 10 também os preços da loja atual (hoje de 30 a 200) e dar uma raridade aos 7 cosméticos que já existem.
- [ ] Rodar no Studio a simulação da economia (moedas ganhas, partidas necessárias, caixas abertas, tentativa de quebrar). O script `simulacao-economia.luau` está guardado nos arquivos do projeto do Caio e só faz contas, sem alterar o place.

**Ensaio feito fora do Studio em 22/12:** 1.000 jogadores simulados por caso, supondo sala de 6 sem bots, 50% de vitória para cada lado e catálogo de 42 itens.

| Resultado | Valor |
| --- | --- |
| Média por partida | 346 moedas (173 com bots) |
| Primeira classe, sem missões | cerca de 9 partidas |
| As 16 classes pagas (42.000 moedas), sem missões | cerca de 122 partidas |
| Quem já tem tudo e só abre caixas | sempre fica sem moedas; recebe de volta de 32% a 43% do gasto |

Ritmo pela caixa Premium para quem joga 10 partidas por dia e faz todas as missões da 4.16:

| Item | Partidas | Tempo de jogo |
| --- | --- | --- |
| Lendário | cerca de 300 | umas 30 horas |
| Mítico | cerca de 1.130 | umas 113 horas |

O Caio aprovou o ritmo de cerca de 30 horas para um lendário e 100 para um mítico. As garantias da 4.15 foram dobradas para mantê-lo, porque as moedas das missões aceleravam as caixas.

### 4.13 — Classes

- [ ] Criar as classes, compradas com moedas do jogo. Todos começam como **Novato**, sem bônus nem desvantagem, igual ao jogo de hoje.

| Classe | Papel | Preço | Ganha | Perde |
| --- | --- | --- | --- | --- |
| Novato | Aluno e professor | grátis | nada | nada |
| Valentão | Aluno | 3.000 | mais resistência (*sugestão em aberto:* 4 advertências em vez de 3) | tarefas um pouco mais demoradas (*sugestão em aberto:* minigames mais difíceis) |
| Nerd | Aluno | 3.000 | conclui tarefas mais rápido (*sugestão em aberto:* uma seta a menos ou faixa de acerto maior) | fica "suspeito" para o Inspecionar por mais tempo (30 s em vez de 20 s); mantém 3 advertências |
| Descolado | Aluno | 3.000 | Distração mais longa (3,5 s em vez de 2,5 s) e colegas próximos concluem tarefas um pouco mais rápido | a Distração revela onde ele está |
| Olheiro | Aluno | 3.000 | Vigiar alcança 26 studs em vez de 18 | Correr acelera 25% em vez de 50% |
| Bagunceiro | Aluno | 3.000 | atira a Distração a até 20 studs em vez de 4 | a Distração recarrega em 40 s em vez de 30 s |
| Atleta | Aluno | 3.000 | Correr recarrega em 18 s em vez de 25 s | só aguenta 4 s escondido em vez de 7 s |
| Queridinho | Aluno | 3.000 | fica "suspeito" por 10 s em vez de 20 s | o Vigiar dos colegas não o salva |
| Quietinho | Aluno | 3.000 | esconde-se sem barulho e por até 10 s em vez de 7 s | a Distração dura 1,5 s em vez de 2,5 s |
| Dorminhoco | Aluno | 3.000 | o Chamar atenção só o atinge a até 15 studs em vez de 30 | anda 10% mais devagar |
| Fofoqueiro | Aluno | 3.000 | passa o bilhete a até 14 studs em vez de 7 | o Vigiar dura 6 s em vez de 10 s |
| Inspetor | Professor | 2.000 | Inspecionar recarrega em 12 s em vez de 18 s | flagra a até 35 studs em vez de 50 |
| Carrasco | Professor | 2.000 | Chamar atenção trava os alunos por 4,5 s em vez de 3 s | o alcance dessa habilidade cai de 30 para 22 studs |
| Educação Física | Professor | 2.000 | anda 10% mais rápido; no ginásio, 5% | Inspecionar recarrega em 21 s em vez de 18 s |
| Bibliotecária | Professor | 2.000 | vê na tela, por 2 s, de onde veio um barulho | anda 10% mais devagar |
| Veterana | Professor | 2.000 | campo de visão de 160° em vez de 120° | flagra a até 40 studs em vez de 50 |
| Substituto | Professor | 2.000 | o aviso "PROFESSOR OLHANDO!" só aparece para alunos a até 25 studs; ele continua flagrando a até 50 | Chamar atenção trava os alunos por 2 s em vez de 3 s |

- [ ] Limitar a **2 jogadores por classe** em cada sala; o Novato não tem limite. Se a classe já estiver cheia, o jogador troca por outra que tenha comprado ou, se não tiver outra, joga como Novato.
- [ ] Salvar uma classe para cada papel, porque o professor é sorteado.
- [ ] **Testar a Educação Física no ginásio.** A corrida do professor dá 40% de velocidade por 3 s. Ver se o bônus proposto de 5% para a classe ainda faz sentido e se o aluno consegue escapar ao usar Correr, que chega a 24 studs por segundo com a velocidade padrão do Roblox.
- [ ] **Corrigir o bilhete antes de criar o Fofoqueiro.** Pela leitura do código, dois alunos lado a lado podem passá-lo entre si 3 vezes e ganhar 9 pontos em segundos.
- [ ] **Testar o Bagunceiro.** A Distração atirada a até 20 studs não pode atravessar paredes.
- [ ] **Testar o Substituto.** Se ele ainda ficar fraco nessa versão, tirar a classe.
- [ ] *Sugestão em aberto:* mostrar ao aluno quando ele está "suspeito". Hoje a tela não avisa.
- [ ] *Sugestão em aberto:* a ajuda do Descolado não acumula com a de outro Descolado.
- [ ] *Sugestão em aberto:* observar nos testes dois Olheiros se revezando. Se protegerem demais, um colega salvo pelo Vigiar esperaria 15 s até poder ser salvo de novo.

**Nota técnica:** em 10 das 14 tarefas quem define o tempo é o minigame, não a duração. "Mais rápido" ou "mais lento" precisa mudar o minigame de cada jogador, com validação no servidor. O aviso "PROFESSOR OLHANDO!" é calculado na tela do aluno com o alcance e o ângulo padrão, então precisa seguir a classe do professor. Hoje só o professor-bot sabe de onde vem o barulho; a Bibliotecária exige enviar essa posição ao jogador.

**Teste:** cada bônus e desvantagem vale só para quem tem a classe, a terceira pessoa com a mesma classe é trocada e a escolha persiste após reconexão.

### 4.14 — Itens, raridades e habilidades

- [ ] Classificar os itens em seis raridades: Comum, Incomum, Raro, Épico, Lendário e Mítico.
- [ ] Dar aos itens **Lendários e Míticos** uma habilidade simples, ativa ou passiva (um bônus ou uma mudança pequena de jogabilidade). As dos míticos são melhores que as dos lendários.
- [ ] Permitir **1 habilidade por item e 1 item com habilidade por jogador** na partida. Os demais itens equipados são só visuais.
- [ ] Salvar um item com habilidade para cada papel, aluno e professor.
- [ ] Evitar ao máximo vários míticos na mesma sala. *Sugestão em aberto:* 1 mítico ativo por partida, aplicado na sala do lobby; os outros aparecem no visual com efeito de lendário.
- [ ] *Sugestão em aberto:* lendários só passivos e míticos com um quarto botão, porque o aluno já tem 3 habilidades na tela.
- [ ] *Sugestão em aberto:* o mítico ter um efeito mais divertido, com vantagem pequena, para não virar "pagar para vencer".

**Regra obrigatória:** nenhuma habilidade pode ser exagerada. É inaceitável, por exemplo, concluir tarefas automaticamente ou anular o professor. Toda habilidade precisa ser avaliada **em conjunto com as classes**, já que os efeitos se somam.

**Teste:** a partida continua jogável para os dois lados com cada combinação de classe e habilidade, e o servidor recusa um segundo item com habilidade.

### 4.15 — Caixas (lootboxes)

- [ ] Criar três caixas, compradas **somente com moedas ganhas jogando** ou recebidas em missões. Caixas com mais raros e épicos custam mais.

| | Simples (500) | Especial (1.000) | Premium (2.500) | Repetido devolve |
| --- | --- | --- | --- | --- |
| Comum | 62% | 32% | não vem | 100 |
| Incomum | 28% | 40% | 25% | 250 |
| Raro | 8% | 22% | 50% | 600 |
| Épico | 1,945% | 5,78% | 24,45% | 1.500 |
| Lendário | 0,05% | 0,2% | 0,5% | 5.000 |
| Mítico | 0,005% | 0,02% | 0,05% | 15.000 |
| **Lendário garantido em** | 800 caixas | 300 caixas | 100 caixas | |
| **Mítico garantido em** | não tem | não tem | 400 caixas | |

- [ ] **Piedade:** cada caixa tem a sua contagem, salva no perfil. Ganhar um lendário ou mítico zera a do lendário; ganhar um mítico zera a do mítico. O item garantido é um que o jogador ainda não tem, enquanto houver.
- [ ] **Item repetido:** devolve moedas conforme a raridade. Nenhuma caixa pode devolver, em média, mais do que custa; refazer a conta sempre que mudar preço, chance ou devolução.
- [ ] Ampliar o catálogo antes de lançar as caixas. Com só 7 cosméticos, quase tudo viria repetido.
- [ ] Mostrar as chances na tela antes da compra (*sugestão em aberto*, recomendada mesmo se a regra abaixo não se aplicar).

**Regra do Roblox:** item aleatório comprado direta ou indiretamente com Robux precisa mostrar as chances e respeitar `ArePaidRandomItemsRestricted`. No Brasil, esse tipo de item é bloqueado para menores de 18 anos e para adultos sem idade verificada. Por isso moedas e caixas não devem vir de nada pago. Fontes, consultadas em 22/12/2026: [itens aleatórios pagos](https://create.roblox.com/docs/production/monetization/paid-random-items) e [regras no Brasil](https://en.help.roblox.com/hc/en-us/articles/48706630819476-Brazil-Digital-ECA-Updates). Conferir de novo antes de publicar.

**Teste:** o servidor sorteia, cobra e entrega; as chances batem numa amostra grande; a piedade e a contagem persistem após reconexão; uma falha no salvamento não perde nem duplica moedas ou itens.

### 4.16 — Missões

- [ ] Criar o quadro de missões: **diárias, semanais, do passe e gerais da conta**.
- [ ] Focar em manter o jogador jogando: concluir X partidas, fazer X tarefas, ganhar X jogos.
- [ ] Recompensar as diárias, semanais e gerais com moedas, caixas e skins, estas **no máximo Incomuns**. As **missões do passe dão XP do passe**.
- [ ] Pagar em média o valor de **2,5 partidas** por missão (cerca de 850 moedas), variando com a dificuldade. Os valores de cada nível são proposta:

| Dificuldade | Moedas | Equivale a |
| --- | --- | --- |
| Fácil | 500 | cerca de 1,5 partida |
| Média | 850 | cerca de 2,5 partidas |
| Difícil | 1.200 | cerca de 3,5 partidas |

- [ ] Dar as caixas grátis **só em missões abertas a todos**, nunca nas do passe. A caixa entra no lugar das moedas da missão, pelo preço dela, para não acelerar o ritmo da 4.12.
- [ ] *Sugestão em aberto:* 3 missões diárias e 3 semanais, uma de cada dificuldade. É a quantidade usada na conta do ritmo da 4.12.
- [ ] *Sugestão em aberto:* partidas com bots contam metade, como já acontece com as moedas.

**Teste:** o progresso conta uma vez por ação, persiste após reconexão e as diárias e semanais renovam no horário certo.

### 4.17 — Passe por temporada

Detalha a 4.7. Cada temporada dura **no máximo um trimestre** e chega junto com uma atualização de conteúdo do jogo. O passe tem **150 níveis**, com uma versão gratuita e uma paga.

| | Gratuito | Pago |
| --- | --- | --- |
| Missões do passe | sim | mais missões que o gratuito |
| Recompensas | 1 a cada 3 a 5 níveis | em todos os níveis, e melhores |
| Destaques | 1 ou 2 skins raras e poucas comuns espalhadas | 1 lendário no nível 1, assim que compra, e 1 mítico ao concluir |
| Itens estéticos fixos | alguns | a maior parte da trilha |
| Moeda da temporada | pouca, para poucas compras na loja da temporada | mais que no gratuito |
| Moedas comuns | várias vezes, em pequena quantidade | não |
| Caixas | não | não |

Quem tem o passe pago recebe também a trilha gratuita.

**XP (proposta):** 1.000 XP por nível, ou 150.000 no total. Toda semana entram missões do passe de 1.000, 2.000 e 3.000 XP: duas de cada no gratuito (12 níveis por semana) e três de cada no pago (18 níveis por semana). Em 13 semanas:

| Missões concluídas | Gratuito termina em | Pago termina em |
| --- | --- | --- |
| Todas | nível 150, na 13ª semana | nível 150, na 9ª semana |
| 80% | nível 124 | nível 150, na 11ª semana |
| 60% | nível 93 | nível 140 |

- [ ] *Sugestão em aberto:* manter abertas até o fim da temporada as missões das semanas anteriores, para quem começou depois ou perdeu uma semana.
- [ ] **Preço: 399 Robux, cerca de R$ 30** (aprovado pelo Caio em 22/12/2026, falta confirmar com o Gabriel). Em 22/12/2026, R$ 29,90 compram 400 Robux no aplicativo ou 500 no site ([tabela](https://antihype.com.br/c/games/quanto-custa-robux-em-reais/)). Os passes pesquisados custam de 399 a 799 Robux. Conferir os preços de novo antes de publicar.
- [ ] *Sugestão em aberto:* criar um Game Pass novo a cada temporada. Ele é uma [compra única](https://create.roblox.com/docs/production/monetization/passes) e já vem com [preço regional](https://create.roblox.com/docs/production/monetization/regional-pricing) ligado, que pode reduzir o valor conforme a região.
- [ ] Dar no passe pago **somente itens fixos e moeda da temporada**, sem moedas comuns nem caixas, por causa da regra de itens aleatórios da 4.15.
- [ ] Não vender níveis, XP nem aceleradores do passe por Robux.
- [ ] *Sugestão em aberto:* contar o XP das missões extras só na trilha paga. Sem isso, quem paga recebe mais rápido as moedas comuns da trilha gratuita, e a [documentação do Roblox](https://create.roblox.com/docs/production/monetization/paid-random-items) não diz como trata esse caso.

**Moeda da temporada:** só compra itens estéticos fixos na loja da temporada. **Não compra o passe, caixas nem moedas comuns.** O nome ainda será escolhido.

- [ ] Criar a loja da temporada, com itens só visuais e preço à vista, sem sorteio. Preços propostos:

| Item da loja | Preço |
| --- | --- |
| Pequeno (variação de cor, título, adesivo) | 75 |
| Médio (emote, efeito, moldura de perfil) | 150 |
| Skin da temporada | 500 |

- [ ] Dar **300 na trilha gratuita** (proposta), em 10 recompensas de 30, uma a cada 15 níveis. Dá para poucas coisas, como 1 item médio e 2 pequenos, e não chega a uma skin. Quem conclui 80% das missões recebe 240.
- [ ] Dar **850 na trilha paga** (proposta), em 17 recompensas de 50. Somando a trilha gratuita são 1.150, o que compra, por exemplo, 1 skin, 2 itens médios e 4 pequenos.
- [ ] Manter a loja maior do que o jogador consegue comprar. Com 2 skins, 4 itens médios e 8 pequenos, ela custaria 2.200 no total, e quem tem o passe pago compraria cerca de metade.
- [ ] Guardar a moeda que sobrar para a temporada seguinte. Assim, quem conclui o passe gratuito consegue uma skin em 2 temporadas e ninguém perde o que juntou.

**Distribuição das recompensas (proposta):**

| Tipo | Gratuito | Pago |
| --- | --- | --- |
| Itens grandes | 2 skins raras e 4 comuns | 1 lendário no nível 1 e 15 itens grandes, um a cada 10 níveis (o do nível 150 é o mítico) |
| Itens estéticos pequenos | 6 | 117 (variações de cor, títulos, adesivos, emotes, efeitos e molduras de perfil) |
| Moeda da temporada | 10 vezes, 30 cada | 17 vezes, 50 cada |
| Moedas comuns | 13 vezes, 200 cada | nenhuma |
| **Total** | **35** | **150** |

- [ ] **Planejar o conteúdo:** são 133 itens fixos por trimestre na trilha paga, mais os da loja da temporada, e hoje o jogo tem 7 cosméticos. Pacotes com o conteúdo mostrado antes da compra, sem sorteio, também contam como recompensa fixa.

**Teste:** a compra libera o nível 1 na hora, cada recompensa é entregue uma única vez, o XP não conta em dobro, a loja da temporada recusa compra sem saldo, a moeda que sobra continua no perfil na temporada seguinte e o progresso reinicia só na troca de temporada.

### 4.18 — Loja por Robux

- [ ] Criar uma loja com todos os itens do jogo, com preço em Robux de acordo com a raridade.
- [ ] Vender pacotes de itens por Robux. *Sugestão em aberto:* mostrar o conteúdo exato antes da compra, sem sorteio.
- [ ] Nunca vender moedas do jogo por Robux.
- [ ] *Sugestão em aberto:* bloquear a compra de itens que o jogador já tem e não devolver moedas por repetidos comprados com Robux, porque essas moedas comprariam caixas.

**Teste:** compra concluída, cancelada e repetida; o item é entregue uma única vez mesmo se o servidor cair no meio.

### Em aberto nesta proposta

- [ ] Confirmar a proposta com o Gabriel e dividir as entregas.
- [ ] Decidir se isto entra antes ou depois do lançamento.
- [ ] *Sugestão:* fazer as cinco partidas com amigos (Fase 1) e o balanceamento (3.9) antes de programar classes e habilidades, porque o equilíbrio ainda não foi testado com pessoas.
- [ ] *Sugestão:* seguir a ordem 4.12, 4.13, 4.14, 4.15, 4.16, 4.17 e 4.18.

## Fase 5 — Testes finais e publicação
- [ ] **Última etapa — Celular (por decisão do dono):** só depois de a mecânica e o protótipo estarem sólidos. Foco em HUD, faixa de troca de aula, minigames em retrato e paisagem (Device Simulator), botões de toque e uma partida completa em aparelho real. Até lá, o foco total é mecânica e jogo funcional no computador.

- [ ] Executar testes de regressão para cada papel, vitória, mapa, tarefa, habilidade e fluxo de progresso.
- [ ] Testar dois a seis jogadores, entrada e saída durante partidas, reconexão, encerramento de servidor, empate de votação e falhas de dados.
- [ ] Testar interface e controles em computador, celular e console quando disponíveis; corrigir erros novos no Output e problemas de desempenho.
- [ ] Fazer teste fechado com convidados, recolher feedback e corrigir problemas que impeçam entender ou concluir uma partida.
- [ ] Conferir na documentação e no Creator Dashboard os requisitos **atuais** de publicação, classificação, idade, privacidade, monetização e permissões. O PDF lista regras específicas, mas elas podem mudar e precisam ser verificadas antes do lançamento.
- [ ] Revisar juntos titularidade, acesso, divisão de receita, nome, conteúdo da página e configuração de público.
- [ ] Publicar a versão aprovada e verificar que novos jogadores conseguem encontrar e entrar na experiência.
- [ ] Monitorar erros e indicadores nos primeiros dias e corrigir problemas prioritários.
- [ ] Preparar, testar e publicar a primeira atualização após o lançamento.

**Projeto concluído para lançamento quando:** todos os marcos das fases 0 a 4 estiverem atendidos, os testes finais forem aprovados pelos dois e a experiência estiver pública e acessível.

## Decisões e dúvidas para resolver juntos

- [ ] Confirmar a distribuição de tarefas entre Caio e Gabriel, especialmente a divergência sobre a entrega 1.1.
- [ ] Confirmar se o limite será de seis jogadores no total ou seis alunos mais um professor; alinhar spawns, testes e configuração do servidor.
- [ ] Definir números finais de duração, meta de tarefas, advertências, recompensas e recargas após testes.
- [ ] Definir o funcionamento da diretoria, do modo espectador, de jogadores que saem no meio da rodada e de desconexão do professor.
- [ ] Decidir se haverá Game Pass, qual benefício terá e como evitar prejudicar o equilíbrio. Há uma proposta do Caio nas entregas 4.12 a 4.18, a confirmar com o Gabriel.
- [ ] Listar quais mecânicas, mapas, tarefas e telas do jogo original queremos igualar e quais teremos de forma própria. Dizer qual é o jogo, para eu usar como referência (não sei qual é pelo repositório e não vou supor as regras dele).
- [ ] Decidir como as salas funcionam (2.12): várias partidas no mesmo servidor ou servidores reservados por teleporte; tamanhos de sala, mínimo para iniciar e tempo da fila.
- [ ] Definir como bots e alunos do ambiente aparecem para os jogadores (nome, visual, se contam para a meta) e a dificuldade padrão dos bots.
- [ ] Decidir a regra de troca de aula (3.15): por horário, por escolha do professor ou por sala, e quantas aulas entram na primeira versão.
- [ ] Escolher quais mecânicas de 3.12 e 3.13 entram na primeira versão e o equilíbrio entre esconder, vigiar e flagrar.
- [ ] Definir onde guardar cópias recuperáveis dos mapas, já que os arquivos de place estão fora do Git.

## Ideias para depois do lançamento

- [ ] Considerar eventos sazonais, novos mapas e modo com dois professores após a primeira versão estar estável.

## Segurança do trabalho (Rojo e place)

- O Rojo só sincroniza `src/` (scripts); isso está no Git. O que **só existe no `Place1.rbxl`**: o mapa `ServerStorage.Maps.SalaDeAula` e as animações geradas (os IDs delas estão em `ASSETS.md`/`Config`). `backups/Place1.rbxl` é uma cópia versionada: atualize-a (salvar no Studio e copiar) depois de mexer em mapas.
- [x] `SalaDeAula` exportada como código (`MapFactory.buildSalaDeAula`, idêntica à do place: 149 partes com mesmas posições e tamanhos). Se o place não tiver o mapa, o código recria; o do place continua valendo se existir.
- Se o plugin Rojo mostrar “Synced há horas” e o Studio estiver com código antigo, clique em Disconnect e Connect de novo e aceite a revisão.
