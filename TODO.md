# Worst Students — plano do projeto

**Foco agora: o MVP**, uma versão com cara de jogo pronto para jogar com amigos: interface, modelos, animações, três mapas, minigames e bots melhores. O que não ajuda nesse teste fica para depois, e a monetização é a última fase.

| Ordem | Fase | Resultado |
| --- | --- | --- |
| **1** | **MVP para amigos (agora)** | Partidas completas em três mapas, no computador, com visual e animações prontos |
| 2 | Mais conteúdo | Mais mecânicas, circulação livre e salas simultâneas, conforme o retorno dos amigos |
| 3 | Celular e console | Partida completa em aparelhos reais |
| 4 | Lançamento público | Experiência pública, testada e monitorada |
| 5 | Classes, itens e missões | Motivos para voltar a jogar |
| 6 | Monetização | Game Pass, passe por temporada e loja por Robux |

Use `[ ]` para pendências. Depois de testar uma entrega concluída, retire-a desta lista. Os números entre parênteses (2.13, 3.9, 4.1...) são os do **“Roteiro completo do Worst Students”**. Tempos, metas e recompensas podem mudar depois dos testes.

## Fase 1 — MVP para testar com amigos

**Objetivo:** de 2 a 6 amigos entram, entendem o jogo sem explicação e jogam várias partidas seguidas.

**O que já existe:** lobby com salas, sorteio de papéis, bots, o Colégio com quatro aulas (Sala, Ginásio, Laboratório e Refeitório), tarefas com minigames, habilidades, esconderijos, bilhete, eventos, moedas, loja de cosméticos e tutorial. Faltam acabamento, variedade, publicação privada e teste com pessoas.

### Escopo proposto (Caio e Gabriel confirmam)

| Assunto | No MVP | Fica para depois |
| --- | --- | --- |
| Mapas | Três, com votação: Colégio, Escola grande e Refeitório refeito | Laboratório separado (o Colégio já tem um) e mapas novos |
| Minigames | De 2 para 6 tipos | Outros tipos, conforme o retorno |
| Bots | Memória, perseguição, esconderijo e três dificuldades | Jogador real assumindo a vaga de um bot |
| Itens | De 7 para cerca de 20, só visuais | Itens com habilidade, caixas, classes e missões |
| Passe de temporada | Só o conceito: tema, recompensas e desenho da tela | XP, trilha funcionando e venda |
| Jogadores | Até 6 no total, com o professor; bots completam as vagas | Outros tamanhos |
| Partidas | Uma por vez em cada servidor; quem chega depois espera no lobby | Salas simultâneas |
| Troca de aula no Colégio | Como hoje: quando a turma bate a meta da aula | Circulação livre entre salas |
| Saída do professor | Como hoje: a partida termina sem vencedor | Substituição por bot ou jogador |
| Aparelho | Computador | Celular e console |

- [ ] **M0 — Confirmar o escopo acima** e dividir as etapas entre Caio e Gabriel.

### Situação em 30/12/2026

Os 46 cenários automáticos passaram no Studio em 30/12, junto com os testes das regras dos minigames. **Ainda falta conferir em jogo** o visual, as animações e o equilíbrio; os itens continuam na lista até essa conferência.

| Etapa | Implementado | Falta |
| --- | --- | --- |
| M1 | Correção do laço dos bots (M1.6) | M1.1 a M1.5 e M1.7 dependem de vocês e do place publicado |
| M2 | Visual "caderno escolar": HUD em peças, botões com relevo, janelas em papel, "Ajustes" à esquerda | Revisar resultado e os minigames de ritmo, equilíbrio e momento; tablet e retrato; ícones próprios |
| M3 | Refeitório refeito, uniforme do professor e aparência dos alunos-bot | Direção de arte e modelos detalhados das salas |
| M4 | Animações por código, comemoração, clarão, tremor de câmera, confete, sistema de música | Ver as animações em jogo; ouvir e aprovar as três faixas de `Config.MUSIC`; sons por aula |
| M5 | Os quatro minigames novos | Calibrar a dificuldade com pessoas |
| M6 | Três mapas liberados, metas por mapa e cartões de votação | Testar os três mapas; arte da Escola grande |
| M7 | Memória, busca em esconderijos, fuga escondida e três dificuldades | Partidas simuladas e comparação com pessoas |
| M8 | 24 itens, raridade, categorias, experimentar e emotes | Conferir o encaixe das peças no avatar |
| M9 | [Conceito e desenho da tela](docs/passe-temporada.md) | Aprovação dos dois e opinião dos amigos |
| M10 e M11 | Nada | Partidas de verdade |

### Ordem de trabalho

1. **Base:** M1, seguida de um teste curto (M1.8) com o jogo como está.
2. **Padrão de qualidade:** deixar a Sala de aula do Colégio totalmente pronta, com HUD, modelos, animações e sons. Ela vira a referência do resto.
3. **Produção:** M2 a M8. Interface, arte e código podem andar em paralelo.
4. **Fechamento:** M9 a M11.

**Se precisar cortar,** cortar nesta ordem: itens além dos 12 primeiros, terceiro mapa, sexto e quinto minigames. Não cortar interface, animações, bots nem o teste com amigos.

### M1 — Publicação privada e base estável

Vem primeiro porque permissões de assets e salvamento só podem ser conferidos no place publicado.

- [ ] **M1.1 — Dono da experiência (0.2):** decidir entre a conta de um dos dois e um grupo do Roblox. Trocar depois pode exigir publicar de novo as animações.
- [ ] **M1.2 — Publicar o place de forma privada (0.2, 0.3):** limitar a 6 jogadores por servidor, dar acesso de edição aos dois e conferir no Creator Dashboard como liberar a entrada só para os amigos convidados.
- [ ] **M1.3 — Permissão dos assets:** conferir animações, sons e malhas no place publicado, com a conta de quem não é dono. As três animações são do Gabriel e deram erro 403 na conta do Caio (ver `tests/RESULTADOS.md`).
- [ ] **M1.4 — Cópia recuperável do mapa (0.5):** atualizar `backups/Place1.rbxl`, combinar onde guardar as cópias e como publicar novas versões privadas.
- [ ] **M1.5 — Salvamento básico (4.1):** ligar o acesso às APIs só onde for necessário, sem afetar dados reais. Confirmar que moedas, vitórias e cosméticos continuam lá depois de sair e voltar.
- [ ] **M1.6 — Travamento dos bots:** investigar o `Script timeout` do `BotService` visto uma vez no cenário `fases`. A suspeita é o laço de `studentBrain` repetir sem pausa.
- [ ] **M1.7 — Avisos no Output:** investigar o erro do plugin Combat R15 - R6 e os avisos de assets, caso persistam.
- [ ] **M1.8 — Teste curto:** jogar duas ou três partidas com um ou dois amigos antes de produzir arte e conteúdo. Serve para descobrir cedo se a ideia central diverte e se as regras são claras.

### M2 — Interface

- [ ] **M2.1 — HUD com menos texto:** trocar os blocos permanentes por ícones, indicadores de objetivo e mensagens curtas no momento em que forem úteis. Relógio, meta, advertências e papel devem ser entendidos de relance.
- [ ] **M2.2 — Ícones e prompts:** criar ícones para habilidades, advertências, moedas e tarefas e finalizar os prompts de interação. Hoje a interface não usa imagens.
- [ ] **M2.3 — Telas com o mesmo visual:** revisar fila do lobby, escolha de mapa, minigames, loja, tutorial, espectador e aviso de eliminação.
- [ ] **M2.4 — Tela de resultado:** mostrar com destaque quem venceu, os números da partida e as moedas ganhas. Avisar o motivo quando a partida acabar porque o professor saiu.
- [ ] **M2.5 — Configurações (2.10):** tirar o botão grande do HUD e deixar volume e dicas em um ícone discreto no canto ou em um menu de pausa.
- [ ] **M2.6 — Tutorial (4.8):** validar na tela a primeira partida como Aluno e como Professor, com o registro da conclusão por papel. Ajustar o texto do Professor para explicar o flagra por contato no Ginásio.
- [ ] **M2.7 — Tamanhos de tela no computador:** conferir se nada fica cortado ou sobreposto em janela pequena, notebook e monitor grande.
- [ ] **Opcional — Testar o ForgeGUI (MCP de geração de arte):** experimentar com os créditos grátis em ícones, molduras de HUD/loja ou thumbnail, e decidir se vale manter. Conectar **só o servidor MCP, sem o plugin**: a versão 1.9.7 (revisada em 27/12/2026, commit `292748b`) trata o gasto de créditos como sem limite por padrão. Na revisão parcial não apareceu código malicioso; o servidor não pôde ser auditado.
  - Usar o [forgegui.com](https://forgegui.com) (provavelmente o oficial, não confirmado) e evitar os domínios `.dev`, `.net` e `.si`, que parecem clones.
  - Criar a chave em Profile → MCP API keys, com validade curta; liberar `generation:write` só se for gerar. Não colar a chave no chat nem no repositório.
  - Rodar no próprio terminal: `claude mcp add --transport http forgegui https://azyjlkhpdgafuobyxoax.supabase.co/functions/v1/forgegui-mcp --header "Authorization: Bearer SUA_CHAVE"`
  - Aprovar cada geração manualmente.

### M3 — Modelos melhores

Vale para o lobby e os três mapas. Preservar os nomes, tags, atributos, colisões e pontos usados pelos scripts, e conferir scripts e permissões de todo modelo de terceiros.

- [ ] **M3.1 — Direção de arte:** escolher paleta e estilo para crianças e adolescentes, com cores por ambiente e papel. Aprovar entre os dois na Sala de aula antes de repetir nas outras.
- [ ] **M3.2 — Como guardar os modelos:** decidir antes de produzir. Sugestão: salvar cada modelo em `.rbxmx` no repositório, como os cosméticos, e deixar o `MapFactory` posicioná-lo. Assim o Rojo sincroniza tudo e nada depende só do place.
- [ ] **M3.3 — Personagens:** deixar o professor reconhecível de longe, seja jogador ou bot, e dar roupa e aparência aos alunos-bot, hoje diferenciados só por cor.
- [ ] **M3.4 — Kit comum:** carteira, cadeira, lousa, mesa do professor, porta, janela, armário, luminária e cartazes, reaproveitados nos três mapas.
- [ ] **M3.5 — Ginásio:** bola, cesta, cesto de bolas, placar, colchonetes e arquibancada.
- [ ] **M3.6 — Laboratório de Química do Colégio:** bancadas, microscópio, reagentes e armários.
- [ ] **M3.7 — Refeitório:** balcão, mesas, comida, bebedouro e pilares, usados no Colégio e no mapa separado.
- [ ] **M3.8 — Corredor, diretoria e lobby:** completar o que destoar das salas prontas.
- [ ] **M3.9 — Desempenho:** medir cada mapa com seis participantes no computador mais fraco do grupo.

### M4 — Animações e refinamento

Hoje há só três animações próprias (tarefa, escrita e flagra), e todas as tarefas usam a mesma. As novas devem funcionar em avatares R15 de jogadores e bots.

- [ ] **M4.1 — Animações das tarefas:** criar uma por tipo de ação: escrever/colar, arremessar, misturar, chutar, mexer/empurrar e pegar escondido. Ligar cada tarefa à sua em `TaskDefinitions`.
- [ ] **M4.2 — Animações do aluno:** correr, entrar e sair do esconderijo (3.12), vigiar, distrair, passar o bilhete e ir para a diretoria.
- [ ] **M4.3 — Animações do professor:** patrulhar, chamar atenção, inspecionar, virar rápido e dar o flagra.
- [ ] **M4.4 — Fim de partida:** comemoração do lado vencedor e reação cômica do perdedor.
- [ ] **M4.5 — Resposta às ações:** efeitos, som e movimento curto de câmera para tarefa concluída, flagra, advertência, troca de aula e vitória. Incluir opção de reduzir o movimento de câmera.
- [ ] **M4.6 — Interface animada:** transições curtas de telas, barra de progresso, contagem, moedas e recarga das habilidades.
- [ ] **M4.7 — Música e som (3.10):** acrescentar música no lobby, na partida e nos segundos finais, que hoje não existe, e sons próprios por aula. Separar o volume de música do volume de efeitos.

**Teste:** cada ação é reconhecida só de olhar o personagem, e nenhuma animação fica presa quando a ação é cancelada.

### M5 — Mais minigames

Hoje existem dois tipos: Sequência (setas) e Momento certo. Dez das 14 tarefas usam um deles; Bolinha, Roubar merenda, Guerra de comida e Derrubar livros só pedem para segurar o botão. Os quatro tipos novos são propostas:

- [ ] **M5.1 — Mirar e arremessar:** ajustar direção e força. Para Bolinha, Cesta e Guerra de comida.
- [ ] **M5.2 — Equilibrar:** manter o marcador dentro da faixa enquanto ela se move. Para Roubar merenda e Misturar poção.
- [ ] **M5.3 — Memória:** ver símbolos por um instante e repetir a ordem. Para Colar na prova.
- [ ] **M5.4 — Ritmo:** apertar no tempo das batidas. Para Derrubar livros e Entupir a pia.
- [ ] **M5.5 — Dificuldade e recompensa (3.11):** tarefas que valem mais devem ser mais longas ou difíceis. Conferir se nenhum tipo é sempre a melhor escolha.
- [ ] **M5.6 — Regras comuns:** o servidor sorteia o desafio e valida resultado e tempo mínimo; errar, ser flagrado, sair de perto ou trocar de aula encerra o minigame sem pontos. Ajustar os bots para levar um tempo parecido com o de uma pessoa.

**Teste:** acerto, erro, cancelamento, resposta adulterada e latência simulada em cada tipo, com um cenário automático por minigame novo.

### M6 — Mapas e escolha de mapas

O carregamento e a votação já funcionam no código, mas só o Colégio está liberado.

- [ ] **M6.1 — Colégio:** quatro aulas em sequência, finalizado com os modelos da M3.
- [ ] **M6.2 — Escola grande:** Sala, Biblioteca, Banheiro e Pátio, com circulação livre. Finalizar a arte e acrescentar tarefas, porque hoje só há uma exclusiva em cada um dos três últimos.
- [ ] **M6.3 — Refeitório:** refazer com salão, cozinha e depósito. Criar mais tarefas exclusivas (hoje são duas), esconderijos e rotas de fuga.
- [ ] **M6.4 — Regras por mapa:** definir meta e duração próprias. Fora do Colégio a meta é de só 6 pontos (`Config.TASK_GOAL`), baixa demais para uma partida de 5 minutos.
- [ ] **M6.5 — Tela de escolha:** trocar os botões de texto por cartões com imagem, nome, descrição curta, votos e destaque do vencedor. Manter o sorteio em caso de empate ou sem votos.
- [ ] **M6.6 — Liberar e testar:** incluir os três em `Config.ALLOWED_MAPS` e conferir votação, carregamento, caminhos, interações, câmera, limites do mapa e volta ao lobby.

**Teste:** três partidas seguidas, uma em cada mapa, sem sobras do mapa anterior.

### M7 — Bots mais inteligentes

Hoje os bots já calculam caminhos, investigam barulhos e usam habilidades. O professor-bot, porém, esquece o aluno assim que o perde de vista, e os alunos-bot não usam esconderijos.

- [ ] **M7.1 — Memória do professor:** ir ao último lugar onde viu o aluno, procurar em volta, conferir esconderijos próximos e só então voltar à patrulha.
- [ ] **M7.2 — Patrulha convincente:** cobrir as salas em uso, variar o trajeto e olhar em volta. Não saber posições que uma pessoa não teria como ver ou ouvir.
- [ ] **M7.3 — Alunos mais espertos (3.12):** esconder-se quando o professor se aproxima, fugir por rotas livres, dividir tarefas entre si e aproveitar as distrações dos colegas.
- [ ] **M7.4 — Regras de cada aula e mapa:** usar as linhas do Ginásio, a fumaça, as poças e os minigames novos.
- [ ] **M7.5 — Dificuldade:** criar Fácil, Normal e Difícil mudando tempo de reação, memória e erros, sem dar visão ou velocidade injustas. Usar Fácil nas primeiras partidas do Treino.
- [ ] **M7.6 — Naturalidade e custo:** variar hesitações e personalidade e medir o servidor com cinco bots. Referências: [guia de pathfinding do Roblox](https://create.roblox.com/docs/characters/pathfinding) e [módulo SimplePath](https://github.com/ahmicy/simplepath).

**Teste:** em 20 partidas simuladas por mapa, nenhum bot fica preso por mais de 5 segundos e os dois lados vencem algumas. Depois, comparar com partidas com pessoas.

### M8 — Mais itens

Todos são visuais e comprados com moedas do jogo. Não dão vantagem na partida.

- [ ] **M8.1 — Ampliar de 7 para cerca de 20 itens:** primeiro chegar a 12 e só depois completar. Ideias: óculos, fones, bigode falso, máscara de ciências, chapéu de cozinheiro, faixa de atleta, mochila de dinossauro, mochila-aquário e capa de caderno.
- [ ] **M8.2 — Novos espaços:** acrescentar Rosto e Emote a Chapéu e Mochila. Emotes para o lobby e o fim da partida.
- [ ] **M8.3 — Itens do professor:** incluir alguns pensados para o papel, como gravata, óculos e régua, sem esconder quem é o professor.
- [ ] **M8.4 — Raridade visual (4.14):** mostrar cor e nome da raridade na loja. Sem habilidades nem sorteio.
- [ ] **M8.5 — Loja:** organizar por categoria, com prévia no próprio avatar e estados claros: comprar, equipar, equipado e sem saldo.
- [ ] **M8.6 — Preços:** conferir se dá para comprar o primeiro item após uma ou duas partidas e se há algo para juntar por mais tempo.

**Teste:** comprar, equipar, trocar e reconectar com cada categoria; conferir o encaixe em avatares de tamanhos diferentes.

### M9 — Conceito do passe de temporada

Serve para mostrar a ideia aos amigos e ouvir opiniões. Não terá compra, XP nem recompensas funcionando. Os números e as regras de venda continuam na 4.17.

**Proposta para a Temporada 1: “Feira de Ciências Desastrosa”.** A escola se prepara para a feira, e todos os experimentos dão errado.

| Parte | Ideia |
| --- | --- |
| Visual | Verde-ácido, roxo e amarelo; fumaça, tubos, fitas de isolamento e cartazes de projeto |
| Moeda da temporada | Medalhas da Feira |
| Destaque do nível 1 (pago) | Mochila-laboratório, com tubos borbulhando |
| Destaque final (pago) | Conjunto “Experimento 150”, com brilho e fumaça |
| Trilha gratuita | Jaleco manchado, óculos de proteção, emote “Deu errado!” e variações de cor |
| Para o professor | Jaleco de jurado e prancheta de notas |
| Mudança no jogo | Decoração da feira no lobby e nos mapas, igual para todos |

- [ ] **M9.1 — Aprovar o conceito:** confirmar tema, nomes e destaques entre Caio e Gabriel.
- [ ] **M9.2 — Desenhar a tela:** uma imagem com as duas trilhas, cerca de 10 níveis de exemplo e o destaque final, no estilo da M2.
- [ ] **M9.3 — Mostrar aos amigos:** apresentar a imagem depois das partidas e perguntar o que chamou a atenção e o que falta.

### M10 — Partida equilibrada

- [ ] **M10.1 — Tempo e metas (3.9):** conferir se dá para vencer dos dois lados em cada mapa, com grupos pequenos e com seis. No Colégio, a turma precisa de 54 pontos nas quatro aulas (12 + 12 + 14 + 16) em 5 minutos.
- [ ] **M10.2 — Habilidades:** ajustar recargas e efeitos, incluindo a Distração.
- [ ] **M10.3 — Ginásio (3.16):** ver se o flagra por contato e a corrida do professor deixam o aluno escapar.

### M11 — Ensaio e teste com amigos

- [ ] **M11.1 — Testes automáticos:** rodar `node tests/run-studio-tests.cjs` completo e registrar o resultado em `tests/RESULTADOS.md`.
- [ ] **M11.2 — Ensaio dos dois:** Caio e Gabriel jogam no place privado como aluno e professor, nos três mapas. Conferir entrada e saída no meio da partida, saída do professor, espectador, loja, prévia 3D e encaixe dos cosméticos no avatar.
- [ ] **M11.3 — Jogar pelo menos cinco partidas com amigos**, algumas com seis pessoas e passando pelos três mapas. Não explicar as regras antes e anotar onde cada um trava.
- [ ] **M11.4 — Recolher o retorno,** com as mesmas perguntas para todos:
  - Você entendeu o que fazer como aluno? E como professor?
  - Qual foi o momento mais divertido? E o mais chato ou confuso?
  - Algum lado pareceu impossível de vencer?
  - Qual mapa e qual minigame você jogaria de novo? Qual tiraria?
  - Os bots pareceram espertos, bobos ou injustos?
  - Deu para perceber os passos, a sombra e o olhar do professor, e os avisos de eventos?
  - Você jogaria de novo?
- [ ] **M11.5 — Decidir os próximos passos:** corrigir o que impediu alguém de entender ou terminar a partida e reordenar a Fase 2 com base no retorno.

**Pode convidar os amigos quando:**

- cinco partidas seguidas terminarem sem intervenção manual nem erro novo no Output;
- o place privado abrir com sons, animações e modelos para quem não é dono;
- não houver modelo, animação ou tela provisória no lobby, nos três mapas ou no HUD;
- os dois lados tiverem vencido pelo menos uma partida no ensaio.

**MVP aprovado quando:** as cinco partidas com amigos forem jogadas, quem jogou entender os dois papéis e a maioria quiser jogar de novo.

## Fase 2 — Mais conteúdo

**Objetivo:** ampliar a variedade depois que os amigos confirmarem que a partida é divertida. A ordem abaixo é provisória e deve seguir o retorno do MVP.

- [ ] **3.16 — Ginásio (Educação Física):** criar a cena de entrada pulável com os alunos jogando futebol com a bola de basquete. Adicionar a bola compartilhada com chute a gol, passe, esconderijo e confisco.
- [ ] **Mais mecânicas (3.13):** avaliar inspeção de carteira e sinal antecipado, com playtest e balanceamento para cada adição.
- [ ] **Bots e jogadores (2.15):** decidir se um jogador real pode entrar em uma vaga de bot durante a partida. Avaliar gravações de movimento, como o [exemplo de módulo de replay](https://github.com/jakedog17/Replay-Module).
- [ ] **Alunos do ambiente (3.14):** avaliar NPCs sentados, interações e presença em outros mapas. Medir o impacto no desempenho.
- [ ] **Mais mapas:** refazer o `Laboratorio` à mão ou trocá-lo por um tema novo, já que o Colégio tem um laboratório. Repetir os testes da M6.6.
- [ ] **3.15 — Aulas diferentes e circulação entre salas:** o Colégio já troca de aula, tarefas e modo de flagra em sequência. Falta decidir se os jogadores poderão circular livremente entre as salas e se entram outras aulas, como Informática e Biblioteca.
  - O professor precisa de uma regra clara sobre qual aula está valendo. Proposta: sinal de troca em horários fixos, com aviso para todos.
  - Cada sala declara `TipoDeAula`, e o servidor carrega dela tarefas, modo de flagra e limites, sem código separado por mapa.
  - Para a partida não ficar espalhada, manter a meta global e dar mais pontos às tarefas exclusivas.
  - **Teste:** mudar de sala altera tarefas e regras, o professor só usa o modo de flagra da sala em que está e a vitória é contada de forma consistente.
- [ ] **3.1b — Salas simultâneas:** rodar várias partidas ao mesmo tempo (instâncias separadas do jogo e mapas em posições diferentes) ou usar servidores reservados; decidir antes, ver Decisões. Exige tirar o estado global de `GameService` e dos atributos de `ReplicatedStorage`. **Teste:** duas salas jogando juntas sem interferência de tarefas, relógio, pontos ou papéis.

**Pronto quando:** cada novidade escolhida foi testada com pessoas e não quebrou o equilíbrio do MVP.

## Fase 3 — Celular e console

Por decisão do dono, só começa depois de a mecânica e o protótipo estarem sólidos no computador.

- [ ] **Celular:** ajustar HUD, faixa de troca de aula, minigames em retrato e paisagem (Device Simulator) e botões de toque.
- [ ] **2.7 — Aparelhos reais:** completar uma partida em celular e com controle e registrar ajustes de interface e entrada.
- [ ] Medir a fluidez em aparelhos mais fracos e conferir a legibilidade de ícones e textos.
- [ ] Fazer um teste fechado com até seis jogadores em dispositivos diferentes; registrar dúvidas, erros e sugestões.

**Pronto quando:** seis pessoas em aparelhos diferentes entendem e terminam uma partida.

## Fase 4 — Lançamento público

### Dados e serviços

- [ ] **4.1 — Dados:** validar encerramento do servidor, reconexão e falhas de salvamento no DataStore real.
- [ ] **4.4 — Placar global:** conferir no place privado a lista de dez líderes por vitórias, a atualização e o aviso quando o serviço falhar.
- [ ] **4.9 — Analytics:** conferir no Creator Dashboard o funil de entrada, os eventos de primeira rodada, saída e retorno e os eventos de economia.
- [ ] **4.10 — Insígnias:** criar as insígnias de primeira vitória, primeiro flagra e 100 tarefas no Creator Dashboard, configurar os IDs em `Config.BADGES` e testar a concessão.
- [ ] Testar dados, compras com moeda do jogo, cosméticos e insígnias em ambiente apropriado; confirmar que falhas não causam perda ou duplicação de progresso.

### Apresentação

- [ ] **4.11 — Fidelidade ao original:** comparar as telas, fluxos e mecânicas do jogo que nos inspira com o nosso e ajustar o que falta, usando identidade própria (nome, arte, sons, textos e código nossos) e sem copiar assets ou marca. Ver Decisões.
- [ ] Criar ou selecionar ícone, imagens da página e novos cosméticos; conferir permissões de uso e publicar os assets necessários.
- [ ] Preparar nome e descrições em português e inglês, imagens da página, limite de jogadores e classificação etária.

### Testes finais e publicação

- [ ] Executar testes de regressão para cada papel, vitória, mapa, tarefa, habilidade e fluxo de progresso.
- [ ] Testar dois a seis jogadores, entrada e saída durante partidas, reconexão, encerramento de servidor, empate de votação e falhas de dados.
- [ ] Testar interface e controles em computador, celular e console quando disponíveis; corrigir erros novos no Output e problemas de desempenho.
- [ ] Fazer teste fechado com convidados, recolher feedback e corrigir problemas que impeçam entender ou concluir uma partida.
- [ ] Conferir na documentação e no Creator Dashboard os requisitos **atuais** de publicação, classificação, idade, privacidade, monetização e permissões. O PDF lista regras específicas, mas elas podem mudar e precisam ser verificadas antes do lançamento.
- [ ] Revisar juntos titularidade, acesso, nome, conteúdo da página e configuração de público.
- [ ] Obter a autorização dos dois, publicar a versão aprovada e verificar que novos jogadores conseguem encontrar e entrar na experiência.
- [ ] Monitorar erros e indicadores nos primeiros dias e corrigir problemas prioritários.
- [ ] Preparar, testar e publicar a primeira atualização após o lançamento.
- [ ] Considerar eventos sazonais, novos mapas e modo com dois professores após a primeira versão estar estável.

**Pronto quando:** as fases 1 a 4 estiverem atendidas, os testes finais forem aprovados pelos dois e a experiência estiver pública e acessível.

## Fase 5 — Classes, itens e missões (proposta, ideia mutável)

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

## Fase 6 — Monetização (proposta, ideia mutável)

**Objetivo:** gerar receita sem prejudicar o equilíbrio. Nada desta fase bloqueia as anteriores.

- [ ] **Divisão de receita (0.2):** combinar por escrito os responsáveis e a divisão antes de vender qualquer coisa.
- [ ] **4.7 — Game Pass (opcional):** se os dois aprovarem, definir benefício, criar o passe e verificar compra e concessão conforme o fluxo vigente do Roblox. Proposta detalhada na 4.17 (passe por temporada).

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

### Em aberto nas propostas das fases 5 e 6

- [ ] Confirmar a proposta com o Gabriel e dividir as entregas.
- [ ] Decidir se isto entra antes ou depois do lançamento. Por enquanto está planejado para depois.
- [ ] *Sugestão:* fazer as cinco partidas com amigos (Fase 1) e o balanceamento (3.9) antes de programar classes e habilidades, porque o equilíbrio ainda não foi testado com pessoas.
- [ ] *Sugestão:* seguir a ordem 4.12, 4.13, 4.14, 4.15, 4.16, 4.17 e 4.18.

## Decisões para resolver juntos

As decisões do MVP estão em “Escopo proposto”, na Fase 1. Estas podem esperar:

- [ ] Definir números finais de duração, meta de tarefas, advertências, recompensas e recargas, com base nas partidas com amigos.
- [ ] Definir se a diretoria, o espectador, as saídas no meio da rodada e a desconexão do professor mudam depois do MVP.
- [ ] Listar quais mecânicas, mapas, tarefas e telas do jogo original queremos igualar e quais teremos de forma própria. O `README.md` cita *Worst Class Ever* como inspiração; confirmar se é essa a referência.
- [ ] Decidir como as salas simultâneas funcionam (3.1b): várias partidas no mesmo servidor ou servidores reservados por teleporte; tamanhos de sala, mínimo para iniciar e tempo da fila.
- [ ] Definir como bots e alunos do ambiente aparecem para os jogadores (nome, visual e se contam para a meta).
- [ ] Decidir a regra de troca de aula (3.15) para depois do MVP: por meta, por horário, por escolha do professor ou por sala.
- [ ] Escolher quais mecânicas de 3.13 entram na primeira versão pública e o equilíbrio entre esconder, vigiar e flagrar.

## Como vamos trabalhar

- Entregas pequenas, com descrição e modo de teste, feitas na `main`. Rodar os cenários relevantes antes de cada push, conforme o `AGENTS.md`.
- Combinar quem assume antes de começar. Quem não fez a entrega revisa e testa; Caio e Gabriel decidem juntos regras, balanceamento e monetização.
- Registrar as entregas em issues, se os dois escolherem usar esse fluxo.
- Ideias novas vão para a Fase 2 ou depois e não aumentam o MVP em andamento.
- Os cenários ficam em `tests/`. Rode `node tests/run-studio-tests.cjs` com um único Studio aberto em modo de edição. Os cliques virtuais podem falhar de forma intermitente sob carga; repita o cenário isolado antes de investigar. Testes simulados não substituem partidas com pessoas.

## Segurança do trabalho (Rojo e place)

- O Rojo sincroniza `src/`. A sala feita no Studio está em `Place1.rbxl`, com uma versão gerada por código como alternativa se o mapa estiver ausente. O Colégio é gerado pelo `MapFactory`, a menos que exista um modelo `Colegio` em `ServerStorage/Maps`. Os IDs de animação ficam em `ASSETS.md` e `Config`.
- Os arquivos `.rbxl` e `.rbxlx` estão fora do Git, com exceção de `backups/Place1.rbxl`. Atualize essa cópia depois de editar mapas no Studio.
- Usar uma cópia local do place para testes individuais e apenas uma conexão Rojo por vez no place compartilhado. Combinar como revisar scripts alterados direto no Studio, para que não sejam sobrescritos.
- Se o plugin Rojo mostrar “Synced há horas” e o Studio estiver com código antigo, clique em Disconnect e Connect de novo e aceite a revisão.
