# Configuração e validação

Os realms `univali` e `portal`, três usuários fictícios, papéis `usuario` e `gestor`, clientes `portal-broker`, `cliente-teste` e `api-notas`, provedor `univali` e mapeadores foram configurados no ambiente local.

Em 28/11/2026 o login foi testado em Chromium real com os três usuários; a troca de código, userinfo, introspecção e refresh foram testados por requisições HTTP. O fluxo de dispositivo foi concluído com Ana. O arquivo `validacao-automatica.json` registra os resultados sem credenciais ou tokens. A primeira tentativa, anterior a esta validação, usou uma sessão Python e falhou com `cookie_not_found`.

As capturas com data/hora mostram o estado atual da configuração e os eventos; o trajeto do navegador foi registrado via Chrome DevTools Protocol. As imagens não registram os cliques históricos da configuração. A verificação utilizou automação de navegador e HTTP; não substitui a demonstração ao vivo com os comandos curl.
