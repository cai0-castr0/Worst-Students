# Como abrir e testar o Worst Students no Roblox

Este tutorial explica o caminho que usamos no Windows para abrir o jogo, sincronizar o código e conectar o Claude Code ao Roblox Studio. Você pode seguir do começo em um computador novo ou ir direto para a etapa que falta.

## Entenda as ferramentas

- **Roblox Studio:** onde abrimos o mapa, montamos o cenário e testamos o jogo.
- **Rokit:** instala as ferramentas do projeto nas versões configuradas.
- **Rojo:** sincroniza os scripts da pasta do projeto com o Studio.
- **MCP do Roblox Studio:** permite que o Claude Code interaja com o Studio aberto, por exemplo para inspecionar objetos, criar modelos e ajudar nos testes.

O Rojo e o MCP têm funções diferentes e podem ser usados juntos. O projeto ainda está em desenvolvimento: consulte o [TODO do projeto](../TODO.md) para ver o que falta.

## 1. Abra ou crie o mapa no Roblox Studio

1. Instale o [Roblox Studio](https://create.roblox.com/) e entre na sua conta.
2. Se você **já tem o mapa salvo**, abra o arquivo `.rbxl` ou `.rbxlx` no Studio. Neste computador, a primeira sala foi salva como `Place1.rbxl` na pasta do projeto.
3. Se ainda não tem um mapa, na tela inicial do Studio crie uma experiência nova usando **Baseplate**. Isso abre um terreno simples com um ponto de nascimento.
4. Com o mapa aberto, escolha **Arquivo → Salvar como** e salve o arquivo em uma pasta que você consiga encontrar depois.

Foi nesse mapa que criamos a primeira sala de aula. Criar uma nova Baseplate não traz automaticamente a sala já construída: para continuar a partir dela, abra o arquivo salvo que a contém.

> **Guarde uma cópia do mapa.** Neste projeto, arquivos `.rbxl`, `.rbxlx`, `.rbxm` e `.rbxmx` são ignorados pelo Git. O mapa salvo no computador não é enviado ao repositório automaticamente. Combinar uma cópia de segurança ou uma experiência privada publicada é importante para compartilhar e recuperar o cenário.

## 2. Instale o Rokit e as ferramentas

1. Instale o [Rokit](https://github.com/rojo-rbx/rokit) seguindo as instruções oficiais.
2. Abra o PowerShell e vá até a pasta do projeto. Neste computador:

   ```powershell
   cd C:\DEV\Worst-Students
   ```

   Se você clonou o projeto em outra pasta, troque o caminho pelo seu.

3. Instale as ferramentas definidas em `rokit.toml`:

   ```powershell
   rokit install
   ```

4. Confira se o Rojo está disponível:

   ```powershell
   rojo --version
   ```

O projeto define a versão do Rojo e também instala o StyLua, usado para formatar o código. Se o comando não for reconhecido, feche e abra o PowerShell e confira se a pasta de executáveis do Rokit está no `PATH`.

## 3. Instale e abra o plugin do Rojo

No PowerShell, dentro da pasta do projeto, rode:

```powershell
rojo plugin install
```

Depois, feche e abra o Roblox Studio novamente e **abra o mapa**. Com o mapa aberto, procure o botão **Rojo** na barra de ferramentas de plugins.

Se não encontrar:

1. No menu **Plugins** do Studio, clique em **Pasta de plugins**.
2. Confira se existe um arquivo chamado `RojoManagedPlugin.rbxm` na pasta aberta.
3. Feche o Studio por completo, abra-o novamente e entre no mapa antes de procurar o botão.
4. Se ainda não aparecer, consulte a [instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/) para outras formas de instalar o plugin. O gerenciador de plugins e a barra de ferramentas são telas diferentes; encontrar o arquivo na pasta, por si só, não confirma que o botão foi carregado.

## 4. Conecte o Rojo ao projeto

1. No PowerShell, dentro da pasta do projeto, rode:

   ```powershell
   rojo serve
   ```

2. Deixe essa janela aberta. O comando inicia o servidor local do Rojo; fechá-la encerra a sincronização.
3. No Roblox Studio, com o mapa aberto, clique no botão **Rojo**.
4. Na janela do plugin, clique em **Connect**. Se pedir um endereço, use o mostrado pelo `rojo serve`; normalmente é `localhost:34872`.
5. Quando estiver conectado, a janela mostra o nome **Worst-Students**, o endereço e o botão **Disconnect**.

A partir daí, alterações nos arquivos de código do projeto são levadas ao Studio. Evite editar diretamente no Studio os scripts que o Rojo gerencia: uma sincronização posterior pode sobrescrever essas alterações.

Para conferir no **Explorer**, procure:

- `ServerScriptService → Server` — scripts do servidor;
- `ReplicatedStorage → Shared` — módulos compartilhados;
- `StarterPlayer → StarterPlayerScripts → Client` — scripts do cliente.

Mapas e objetos criados no Studio ficam no arquivo do mapa ou na experiência salva; o mapeamento atual do Rojo sincroniza as pastas de código, não o cenário inteiro.

## 5. Configure o MCP para o Claude Code

O MCP é uma conexão separada do Rojo. Com ela, o Claude Code pode inspecionar o mapa, criar e editar objetos, procurar recursos e ajudar a executar testes no Studio. Algumas ações podem exigir permissões ou confirmação no Studio.

### Ative o servidor no Studio

1. Deixe o Roblox Studio aberto e abra o **Assistant** / **Assistente**.
2. No painel do assistente, clique em **… → Manage MCP Servers** / **Gerenciar servidores MCP**.
3. Ative **Enable Studio as MCP server** / **Ativar Studio como servidor MCP**.
4. Na opção **Quick connect** / **Conexão rápida**, selecione **Claude Code**, se ele aparecer na lista. O Claude Code precisa estar instalado; se não aparecer, reinicie o Studio após instalá-lo.

Essa tela do MCP fica no **Assistant**, não no gerenciador de plugins mostrado pelo menu Plugins.

### Alternativa: cadastrar pelo terminal

Se a conexão rápida não estiver disponível, com o [Claude Code instalado](https://code.claude.com/docs/en/setup), abra um PowerShell na pasta do projeto e rode:

```powershell
claude mcp add --transport stdio Roblox_Studio -- cmd.exe /c '%LOCALAPPDATA%\Roblox\mcp.bat'
```

Esse cadastro usa o arquivo `mcp.bat` instalado pelo Roblox Studio e fica no escopo local do Claude Code para esse projeto. O comando deve ser executado no terminal, fora da conversa do Claude. Se o servidor já estiver cadastrado, não é necessário adicioná-lo de novo.

Para verificar o cadastro:

```powershell
claude mcp list
```

Reinicie o Claude Code para carregar a configuração. Dentro dele, use `/mcp` para verificar o estado da conexão. No painel de MCP do Studio, um indicador verde mostra quando há um cliente conectado.

Com o mapa aberto, peça ao Claude Code:

> Use o MCP do Roblox Studio para listar o mapa aberto e os objetos que estão no Workspace.

Se ele conseguir listar os objetos, a conexão está funcionando. Em nossa configuração anterior, o MCP encontrou o Studio, e a primeira sala foi criada diretamente nele.

Se não conectar, confira se o Studio está aberto, se o servidor MCP está ativado, se o arquivo `%LOCALAPPDATA%\Roblox\mcp.bat` existe e se o Claude Code foi reiniciado. Veja também a [documentação do MCP do Roblox](https://create.roblox.com/docs/pt-br/studio/mcp) e a [documentação de MCP do Claude Code](https://code.claude.com/docs/en/mcp).

## 6. Teste o jogo

1. Deixe `rojo serve` rodando e confirme que o plugin está conectado.
2. No Studio, abra a janela **Output** / **Saída**.
3. Clique em **Play** / **Jogar**.
4. Confira se aparecem mensagens começando com `[Worst-Students]`. A mensagem de servidor iniciado ajuda a confirmar que o código foi carregado.
5. Para testar algo que exige mais de um jogador, pare o teste e use as opções de **Clients and Servers** na aba de testes do Studio. Inicie dois clientes e observe o Output do servidor.

O jogo está em desenvolvimento. Ver mensagens no Output confirma a inicialização, mas não significa que todas as tarefas e regras já estejam prontas. Para testar alterações de código feitas durante uma partida, encerre o teste e inicie outro.

## 7. Use modelos da biblioteca e crie o cenário

No Studio, abra a **Toolbox** e pesquise na **Creator Store** termos como:

- `classroom` — sala de aula;
- `school` — escola;
- `school desk` — carteira escolar;
- `school props` — objetos de escola.

Clique ou arraste um modelo para colocá-lo no mapa. Você pode mover, redimensionar e organizar as peças no **Explorer**. Também pode pedir ao Claude Code, com o MCP conectado, para pesquisar recursos ou criar objetos simples, como carteiras, quadro e paredes. Confira o resultado no Studio.

Antes de usar um modelo de outra pessoa, confira no Explorer se ele contém scripts. Remova scripts desnecessários de objetos decorativos e peça uma revisão quando não souber o que eles fazem. Veja a [orientação de segurança do Roblox para assets de terceiros](https://create.roblox.com/docs/scripting/security/third-party-vulnerabilities).

## 8. Salve antes de fechar

Use **Arquivo → Salvar** no Studio depois de alterar o cenário. Isso salva o mapa no arquivo ou na experiência em que você está trabalhando; não envia automaticamente o arquivo local ao Git.

Se o projeto estiver sendo compartilhado, combinem como salvar cópias, publicar versões privadas e evitar duas pessoas conectando o Rojo ao mesmo place compartilhado ao mesmo tempo. O Claude Code pode ajudar a verificar o estado do Studio e salvar quando a ferramenta estiver disponível, mas vale confirmar o resultado no próprio Studio.
