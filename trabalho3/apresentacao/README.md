# Estrutura da apresentação — Trabalho M3

Equipe: Rafael, Breno, Nilson e Kauan. Tempo máximo: 15 minutos, seguido de perguntas. Todos apresentam; a divisão abaixo é uma sugestão para o ensaio.

1. **Capa e objetivo** (Rafael, 1 min): apresentar a equipe e o cenário de federação.
2. **Arquitetura e fronteiras de confiança** (Rafael, 2 min): usuário, navegador, cliente, broker, IdP e API; explicar quem autentica e quem emite o token.
3. **Configuração e autorização** (Breno, 3 min): realms, provedor, mappers e papéis; demonstrar a diferença entre discente e docente.
4. **Fluxo de login com PKCE** (Nilson, 3 min): sequência pelo navegador e terminal; mostrar evidências de `state`, desafio PKCE e troca do código sem expor segredos.
5. **Tokens e testes de segurança** (Nilson e Kauan, 3 min): explicar introspecção, audiência, adulteração e resultado dos experimentos efetivamente concluídos.
6. **MFA, ameaças e conclusão** (Kauan, 3 min): mostrar o MFA se implementado, uma ameaça STRIDE, limitações e mudanças necessárias para produção.

## Demonstração

Preparar os serviços, os comandos e uma sessão de terminal legível antes de começar. Mostrar o login federado e interpretar a resposta da introspecção. Ter capturas de evidência disponíveis caso a demonstração falhe. Não exibir senhas, segredos ou tokens completos. Ajustar o roteiro aos resultados reais do laboratório.

Cada integrante deve conhecer o laboratório inteiro. A equipe deve fazer ao menos uma pergunta a outra equipe.
