# Configuração inicial

Foram criados os realms `univali` e `portal`, os usuários Ana, Bruno e Carla no IdP, os papéis `usuario` e `gestor`, os clientes `portal-broker`, `cliente-teste` e `api-notas` e o provedor `univali` no broker. Também foram configurados mapeadores para matrícula, vínculo, audiência e origem da credencial.

A descoberta OIDC do broker respondeu em `/realms/portal/.well-known/openid-configuration` com o issuer `http://broker.localhost:8080/realms/portal`.

A primeira tentativa automatizada de login usando uma sessão HTTP Python terminou com `cookie_not_found` no broker. A federação e os mapeadores ainda precisam ser testados em navegador, e esta configuração não deve ser considerada validada.
