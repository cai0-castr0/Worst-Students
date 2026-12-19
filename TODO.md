# Worst Students — plano do projeto

Este TODO transforma o documento **“Roteiro completo do Worst Students”** em etapas para levar o projeto da versão atual até um jogo completo e público. A numeração das entregas segue a do roteiro para facilitar a conversa: por exemplo, “vamos fazer a 1.4”.

Use `[x]` para o que foi concluído e `[ ]` para o que ainda falta. Cada entrega deve ser testada antes de ser marcada. Os números de jogadores, tempos e recompensas são pontos de partida e podem mudar depois dos testes.

## Onde estamos

- [x] Projeto inicial criado com pastas de servidor, cliente e configurações compartilhadas.
- [x] Rojo instalado e conectado ao Roblox Studio; MCP do Studio respondeu nesta sessão.
- [x] Primeira sala simples criada no Studio e salva localmente em `Place1.rbxl`.
- [x] Inicialização dos scripts de servidor e cliente verificada no Studio.
- [x] Confirmar o estado da PR #1: ela existe e está aberta, ainda sem merge. A implementação foi aplicada aos arquivos locais, com uma correção na verificação de jogadores no fim da contagem.
- [ ] Testar o ciclo de rodadas com dois jogadores no Studio e revisar a PR #1 antes do merge. A implementação local ainda não está integrada à `main` do GitHub.
- [ ] Adaptar a sala criada à estrutura exigida em **1.S**. Ela é um começo visual, não está completa para o sistema de mapas do roteiro.
- [ ] Investigar o erro do plugin Combat R15 - R6 e os avisos de asset observados no teste, caso persistam.

**Marco final:** uma experiência Roblox pública, com partidas completas, três mapas, progressão salva, loja, tutorial, testes e operação após o lançamento. O Game Pass é opcional.

## Como vamos trabalhar

- [ ] Usar entregas pequenas e ordenadas por dependência; cada uma deve ter uma descrição e um modo de teste. O roteiro sugere uma funcionalidade ou correção por PR e aproximadamente 100–150 linhas quando fizer sentido.
- [ ] Antes de começar uma entrega, combinar quem assume. Quem não fez a PR revisa e testa antes do merge; Caio e Gabriel decidem juntos as regras, o balanceamento e a monetização.
- [ ] Registrar as entregas em issues, se os dois escolherem usar esse fluxo, e manter a `main` atualizada antes de começar uma nova branch.
- [ ] Manter no repositório os scripts sincronizados pelo Rojo; combinar como revisar mudanças feitas diretamente no Studio para que não sejam sobrescritas.
- [ ] Usar uma cópia local do place para testes individuais e combinar apenas uma conexão Rojo por vez no place compartilhado.
- [ ] Definir uma rotina de salvar, publicar versões privadas e recuperar o mapa. Os arquivos `.rbxl` e `.rbxlx` estão ignorados pelo Git; garantir uma cópia segura antes de depender apenas do arquivo local.
- [ ] Anotar novas ideias ao final de cada fase sem bloquear a entrega em andamento.

O roteiro atribui trilhas para Caio e Gabriel, mas apresenta uma divergência sobre quem faz a **1.1**. Confirmar a divisão juntos antes de criar as issues; manter a revisão cruzada. Ferramentas como o MCP podem ajudar no trabalho de Studio, com revisão dos dois.

## Fase 0 — Preparação

**Objetivo:** ter ambiente, mapa e colaboração preparados para desenvolver e testar com segurança.

- [ ] **0.1 — Rodadas / PR #1:** a PR está aberta e seu código está aplicado localmente; testar com pelo menos dois jogadores as transições espera → intervalo → partida → resultado e o retorno à espera quando faltarem jogadores. Incluir a correção local na PR e integrar somente depois de revisão e teste.
- [ ] **0.2 — Experiência:** decidir a titularidade conjunta, criar ou escolher o grupo do Roblox, combinar por escrito responsáveis e divisão de receita e publicar o place de forma privada. Verificar permissões e opções atuais do Roblox antes de configurar.
- [ ] **0.3 — Colaboração:** dar acesso ao repositório e à experiência, configurar colaboração no Studio e confirmar que os dois conseguem abrir e testar cópias do projeto.
- [ ] **0.4 — Estrutura no Studio:** preparar `Workspace/Lobby`, um ponto de nascimento no lobby, `ServerStorage/Maps` e `ReplicatedStorage/Assets`. Manter os nomes e a responsabilidade de cada pasta documentados.
- [ ] **0.5 — Fluxo de trabalho:** combinar criação de issues e PRs, revisão cruzada, testes, backups do mapa e publicação de versões privadas.
- [ ] Definir ambiente seguro para testar dados persistentes e habilitar acesso aos serviços de API no Studio somente quando necessário, evitando afetar dados reais.

**Pronto quando:** os dois conseguem colaborar, existe uma versão privada recuperável e a base de rodadas está testada ou sua implementação está claramente planejada.

## Fase 1 — Protótipo: primeira partida completa

**Objetivo:** jogar uma rodada do começo ao fim com professor e alunos.

### Preparação do mapa

- [ ] **1.S — Sala em blocos:** adaptar a sala existente e colocá-la como `ServerStorage/Maps/SalaDeAula`, com piso, paredes, acesso, quadro, mesa do professor e 6 a 8 carteiras.
- [ ] Criar `Spawns/Professor` e `Spawns/Aluno1` a `Aluno6`, invisíveis e sem colisão; criar também um ponto `Diretoria` fora da sala.
- [ ] Preparar os pontos de interação e preservar os nomes e tags que os scripts usarão. Ajustar a quantidade de spawns ao limite final de jogadores.

### Entregas

- [ ] **1.1 — Sorteio de papéis:** escolher um Professor e os demais Alunos, registrar o papel e apresentá-lo aos jogadores. **Teste:** com três jogadores há um professor e dois alunos; o sorteio funciona em novas rodadas.
- [ ] **1.2 — Estado e relógio:** mostrar espera, início, partida e contagem regressiva. **Teste:** os clientes acompanham o mesmo estado e tempo.
- [ ] **1.3 — Carregamento do mapa:** copiar a sala para a rodada, posicionar cada papel nos spawns e devolver os jogadores ao lobby ao final. **Depende de 1.S e 1.1.** **Teste:** posições corretas e limpeza do mapa no fim.
- [ ] **1.4 — Base de tarefas:** criar definições e serviço de tarefas no servidor, pontos de interação e estado de tarefa em andamento. **Teste:** só alunos elegíveis conseguem iniciar e concluir uma tarefa.
- [ ] **1.5 — Bolinha de papel:** primeira tarefa curta nas carteiras, com progresso contado no servidor. **Teste:** conclusão registrada corretamente.
- [ ] **1.6 — Professor no quadro:** interação para escrever, virar para o quadro e registrar o estado de costas. **Teste:** estado e progresso aparecem corretamente.
- [ ] **1.7 — Flagra:** validar no servidor se o alvo está fazendo tarefa, visível, no campo de visão e se o professor não está de costas. **Depende de 1.4 e 1.6.** **Teste:** aluno parado ou atrás de parede não recebe flagra válido.
- [ ] **1.8 — Advertências e diretoria:** contar flagras, eliminar o aluno ao atingir o limite e impedir novas tarefas. **Teste:** após o limite configurado, ele vai à diretoria e vira espectador.
- [ ] **1.9 — Vitória:** alunos vencem ao atingir a meta; professor vence se todos forem eliminados ou o tempo acabar. **Depende de 1.8.** **Teste:** as três condições terminam a partida com o vencedor correto.
- [ ] **1.10 — Interface por papel:** aluno vê tarefas e advertências; professor vê os alunos restantes. **Teste:** números acompanham a partida.
- [ ] **1.11 — Resultado:** exibir vencedor e resumo de tarefas e flagras a todos; limpar a tela na rodada seguinte.

- [ ] Jogar pelo menos cinco partidas com amigos, anotar dúvidas e problemas e ajustar tempos, meta e advertências.

**Pronto quando:** uma partida completa pode ser iniciada, jogada, encerrada e reiniciada sem intervenção manual.

## Fase 2 — Jogável: clareza, sensação e segurança

**Objetivo:** tornar a partida compreensível, variada e confortável em diferentes dispositivos.

- [ ] **2.1 — Colar na prova:** tarefa mais longa e barulhenta, valendo mais pontos. **Teste:** aparece no lugar correto e soma o valor definido.
- [ ] **2.2 — Trocar a cadeira do professor:** tarefa arriscada junto à mesa do professor. **Teste:** há um ponto por sala e a recompensa é aplicada corretamente.
- [ ] **2.3 — Sortear tarefas:** variar os pontos ativos a cada rodada. **Teste:** rodadas podem oferecer tarefas em posições diferentes.
- [ ] **2.4 — Sons:** tocar sons apropriados para sinal, conclusão de tarefa, flagra e vitória, para os jogadores corretos.
- [ ] **2.5 — Animações:** criar ou adquirir, publicar quando necessário e integrar animações de tarefa, escrita e flagra.
- [ ] **2.6 — Alerta ao aluno:** indicar quando o professor está olhando em sua direção. **Teste:** o aviso acompanha a orientação.
- [ ] **2.7 — Celular e console:** adaptar interação, flagra e interface para toque, controle e tamanhos de tela. **Teste:** completar uma partida em cada controle suportado.
- [ ] **2.8 — Segurança:** validar no servidor ações, papéis, distância, estado e frequência de pedidos dos clientes. **Teste:** chamadas repetidas ou inválidas são rejeitadas.
- [ ] **2.9 — Entrada no meio da rodada:** deixar novos jogadores no lobby como espectadores até a rodada seguinte, sem quebrar a partida.
- [ ] **2.10 — Configurações:** permitir ajustar volume e esconder dicas durante a sessão.
- [ ] Finalizar a arte da sala, substituir ou melhorar modelos e escolher sons; manter pontos, nomes e tags necessários à jogabilidade. Conferir os scripts e permissões de assets de terceiros.
- [ ] Fazer teste fechado com até seis jogadores, incluindo dispositivos diferentes; registrar dúvidas, erros e sugestões.

**Pronto quando:** seis pessoas conseguem entender e jogar uma partida, com interface, sons, animações e controles adequados.

## Fase 3 — Conteúdo: mais variedade

**Objetivo:** ter três mapas e partidas diferentes entre si.

- [ ] **3.1 — Vários mapas:** carregar mapas compatíveis a partir de `ServerStorage/Maps`. **Teste:** ao menos dois mapas são carregados corretamente em rodadas diferentes.
- [ ] **3.2 — Votação:** oferecer dois ou três mapas no intervalo e carregar o vencedor; definir desempate e ausência de votos.
- [ ] **3.3 — Base de habilidades:** criar uso, recarga e apresentação de habilidades. **Teste:** uma habilidade de teste respeita sua recarga.
- [ ] **3.4 — Virar rápido:** habilidade do professor para se voltar à sala, com recarga visível.
- [ ] **3.5 — Chamar atenção:** professor interrompe tarefas em andamento por um período; definir claramente o que acontece com o progresso.
- [ ] **3.6 — Distração:** aluno provoca uma distração para o professor, com indicação visual e sonora. **Depende de 3.3.**
- [ ] **3.7 — Laboratório:** criar duas tarefas exclusivas e seus pontos de interação.
- [ ] **3.8 — Refeitório:** criar duas tarefas exclusivas e seus pontos de interação.
- [ ] **3.9 — Balanceamento:** ajustar tempo, meta e habilidades conforme a quantidade de jogadores; testar com grupos pequenos e com seis jogadores.
- [ ] Construir `Laboratorio` e `Refeitorio` com estrutura compatível de spawns, diretoria, quadro ou equivalente e pontos de tarefa.
- [ ] Testar votação, carregamento, caminhos, interações e retorno ao lobby nos três mapas.

**Pronto quando:** sala de aula, laboratório e refeitório funcionam com tarefas próprias e habilidades equilibradas.

## Fase 4 — Lançamento: progresso e conteúdo final

**Objetivo:** preparar retenção, economia, apresentação e acesso público.

- [ ] **4.1 — Dados:** salvar progresso com tratamento de falhas e novas tentativas; cobrir entrada, saída e encerramento do servidor. **Teste:** dados persistem após reconexão.
- [ ] **4.2 — Moedas:** conceder recompensas por tarefas, flagras e vitória, e salvá-las. **Teste:** valores do resultado batem com o saldo após reconexão.
- [ ] **4.3 — Leaderstats:** mostrar moedas e vitórias na lista de jogadores.
- [ ] **4.4 — Placar global:** apresentar líderes por vitórias no lobby, com atualização controlada e tratamento de erro.
- [ ] **4.5 — Cosméticos:** criar catálogo e equipar chapéus e mochilas visíveis aos demais jogadores.
- [ ] **4.6 — Loja:** comprar cosméticos com moedas e salvar posse e equipamento. **Depende de 4.1 e 4.2.** **Teste:** compra, saldo e item persistem após reconexão.
- [ ] **4.7 — Game Pass (opcional):** se os dois aprovarem, definir benefício, criar o passe e verificar compra e concessão conforme o fluxo vigente do Roblox.
- [ ] **4.8 — Tutorial:** ensinar objetivos e controles por papel na primeira partida; registrar a conclusão.
- [ ] **4.9 — Analytics:** medir entrada, primeira rodada e retorno, com eventos suficientes para identificar abandono e problemas.
- [ ] **4.10 — Insígnias:** conceder insígnias por primeira vitória, primeiro flagra e 100 tarefas, com IDs e tratamento de falhas.
- [ ] Criar ou selecionar cosméticos, animações, sons, ícone e imagens; conferir permissões de uso e publicar os assets necessários.
- [ ] Preparar nome e descrições em português e inglês, imagens da página, limite de jogadores e classificação etária.
- [ ] Testar dados, compras com moeda do jogo, cosméticos e insígnias em ambiente apropriado; confirmar que falhas não causam perda ou duplicação de progresso.

**Pronto quando:** o conteúdo previsto funciona de ponta a ponta e os dados sobrevivem a novas sessões.

## Fase 5 — Testes finais e publicação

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
- [ ] Decidir se haverá Game Pass, qual benefício terá e como evitar prejudicar o equilíbrio.
- [ ] Definir onde guardar cópias recuperáveis dos mapas, já que os arquivos de place estão fora do Git.

## Ideias para depois do lançamento

- [ ] Considerar eventos sazonais, novos mapas e modo com dois professores após a primeira versão estar estável.
