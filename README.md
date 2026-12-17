# Worst-Students

Jogo de festa para o Roblox sobre caos em sala de aula: um jogador é o **Professor**, os outros são **Alunos** que tentam aprontar sem serem pegos. Inspirado no gênero de jogos "professor vs. alunos" (como *Worst Class Ever*, da Steam), com personagens, mapas e arte próprios.

## Ideia central

- **Alunos:** completam tarefas bagunceiras (colar na prova, jogar bolinha de papel, trocar a cadeira do professor...) enquanto o Professor está de costas.
- **Professor:** escreve no quadro, anda pela sala e precisa flagrar os alunos no ato. Cada flagra dá uma advertência.
- **Vitória:** os Alunos ganham se cumprirem as tarefas antes do fim da aula; o Professor ganha se mandar todos para a diretoria.

## Estilo visual

- Low poly, cores fortes e personagens exagerados, com animações cômicas.
- Câmera em terceira pessoa; a sala é pequena para manter o caos próximo.

## Planejamento

| Fase | Objetivo |
| --- | --- |
| 1. Protótipo | Lobby, sorteio de papéis, uma sala, 2 ou 3 tarefas, sistema de flagra |
| 2. Jogável | Rodadas com tempo, interface (tarefas, advertências), sons e animações |
| 3. Conteúdo | Novas salas (laboratório, refeitório), mais tarefas e habilidades do Professor |
| 4. Lançamento | Moedas e cosméticos, placar, testes com jogadores e publicação |

## Estrutura do projeto

O código é sincronizado com o Roblox Studio pelo [Rojo](https://rojo.space).

```
src/
  server/   -> ServerScriptService (regras da partida, rodadas, papéis)
  client/   -> StarterPlayerScripts (interface, controles, câmera)
  shared/   -> ReplicatedStorage (configurações e módulos usados pelos dois lados)
default.project.json  -> mapeamento das pastas para o Studio
rokit.toml            -> versões das ferramentas (Rojo, StyLua)
```

## Como rodar

1. Instale o [Rokit](https://github.com/rojo-rbx/rokit) e rode `rokit install` na pasta do projeto.
2. Instale o plugin do Rojo no Roblox Studio.
3. Rode `rojo serve` e clique em **Connect** no plugin dentro do Studio.
4. Mapas e modelos 3D ficam no arquivo do Studio; o código fica aqui no repositório.
