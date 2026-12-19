# Instruções para agentes

## Fluxo de branches

- Por decisão do dono do projeto (dezembro de 2026), a branch `dev` foi encerrada: o trabalho é feito e enviado direto para a `main` (`origin/main`).
- Não crie outras branches. Se estiver em outra, verifique se há alterações locais e preserve-as ao mudar para `main`.
- Antes de cada push, rode os testes relevantes (`node tests/run-studio-tests.cjs <cenários>`) e confirme que passaram.
- Não use force push nem reescreva o histórico da `main`. Se o GitHub passar a exigir pull request ou revisão na `main`, siga a regra; não tente contornar a proteção.
- Antes de publicar uma versão do jogo, obtenha a autorização apropriada.
- Não descarte, sobrescreva ou inclua alterações existentes do usuário em commits sem verificar seu conteúdo e a intenção dele.
