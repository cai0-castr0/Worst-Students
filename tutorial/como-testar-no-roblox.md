# Como testar o Worst Students no Roblox

Este guia mostra como abrir o projeto no Roblox Studio, conectar os arquivos e começar a usar modelos da biblioteca.

O jogo ainda está no começo: por enquanto, o primeiro teste serve para confirmar que a conexão funciona. As partidas, os papéis e as tarefas ainda serão desenvolvidos.

## 1. Instale o Roblox Studio

Baixe o [Roblox Studio](https://create.roblox.com/), entre com sua conta e crie uma experiência nova. Pode escolher o modelo **Baseplate**.

## 2. Instale o Rokit

Instale o [Rokit](https://github.com/rojo-rbx/rokit) seguindo as instruções do projeto. Depois, abra um PowerShell e rode:

```powershell
cd C:\DEV\Worst-Students
rokit install
```

O Rokit instala as ferramentas nas versões definidas pelo projeto, incluindo o **Rojo**.

## 3. Instale o plugin do Rojo

Com o Rokit instalado, rode no PowerShell:

```powershell
rojo plugin install
```

Se precisar de ajuda, consulte a [instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/).

## 4. Conecte o projeto ao Studio

Na pasta do projeto, rode:

```powershell
rojo serve
```

Deixe o PowerShell aberto. No Roblox Studio, abra o plugin **Rojo** e clique em **Connect**.

O Rojo leva as alterações dos arquivos de código para o Studio. O Rokit cuida da instalação e das versões das ferramentas.

## 5. Teste a conexão

No Studio, abra a janela **Output** e clique em **Play**. Se tudo estiver funcionando, você verá mensagens começando com `[Worst-Students]`, incluindo a mensagem de servidor iniciado.

## 6. Use modelos da biblioteca

No Studio, abra **Toolbox** e procure na **Creator Store** termos como:

- `classroom` — sala de aula;
- `school` — escola;
- `school desk` — carteira escolar;
- `school props` — objetos de escola.

Clique em um modelo para colocá-lo no cenário. Você também pode mover e organizar as peças no Studio.

Confira no **Explorer** se modelos de outras pessoas contêm scripts. Para objetos decorativos, como mesas e cadeiras, remova scripts desnecessários. Modelos da comunidade podem conter código malicioso. Saiba mais na [orientação de segurança do Roblox](https://create.roblox.com/docs/scripting/security/third-party-vulnerabilities).

## 7. Salve o cenário

Salve a experiência no Roblox Studio. Na configuração atual, o Rojo sincroniza o código, mas os mapas e modelos montados no Studio não são salvos automaticamente neste repositório.

## Como vamos trabalhar juntos

O assistente pode criar o código, as interfaces e modelos feitos por código, como carteiras, quadros e uma sala de aula. Com o Rojo conectado, as alterações do código podem aparecer no Studio.

Por enquanto, o assistente não tem acesso direto à interface do Studio nesta sessão. Você pode escolher modelos na Toolbox, testar o jogo e compartilhar erros ou observações para que ele ajude com os próximos passos.
