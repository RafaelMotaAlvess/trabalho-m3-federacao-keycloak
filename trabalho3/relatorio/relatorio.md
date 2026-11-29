---
title: "Federação de credenciais com Keycloak"
subtitle: "Segurança de Sistemas Computacionais"
author: "Rafael Mota Alves; Kauan Adami; Nilson Andrade; Breno Souza"
date: "28 de novembro de 2026"
lang: pt-BR
---

\pagestyle{empty}
\section*{RESUMO}
\begingroup\singlespacing

Este relatório descreve a construção e a avaliação de um ambiente local de federação de credenciais composto por dois servidores Keycloak. O provedor da Universidade autentica usuários fictícios e o *broker* do parceiro recebe os atributos, aplica regras de autorização e emite *tokens* próprios. Foram exercitados os fluxos *Authorization Code* com PKCE e *Device Authorization Grant*, além de consultas a *userinfo*, introspecção e renovação. Os testes mostraram que os dois discentes receberam o papel usuario e a docente recebeu também gestor; o *token* emitido pelo *broker* apresentou a audiência esperada e assinatura RS256 válida. O trabalho discute a minimização de dados, os limites dos testes, as fronteiras de confiança e seis ameaças STRIDE. O laboratório usa HTTP e credenciais de teste e não constitui configuração adequada para produção.

\endgroup
\section*{QUADRO DE PARTICIPAÇÃO}

A distribuição a seguir é uma proposta para apresentação e deve ser conferida pela equipe antes da entrega.

\begin{center}
\small\singlespacing
\begin{tabularx}{\textwidth}{|p{3.1cm}|X|X|}
\hline
\textbf{Integrante} & \textbf{Atividade principal} & \textbf{Atividades complementares} \\
\hline
Rafael Mota Alves & Coordenação do trabalho e arquitetura da federação & Integração das etapas, revisão do relatório e preparação da demonstração \\
\hline
Kauan Adami & Análise dos \textit{tokens} e dos riscos & Introspecção e conclusão \\
\hline
Nilson Andrade & Fluxos OAuth e OpenID Connect & Testes de autorização e apresentação do PKCE \\
\hline
Breno Souza & Configuração de usuários e papéis & Mapeamento de atributos e revisão dos resultados \\
\hline
\end{tabularx}
\end{center}
\begin{center}\small Fonte: Elaborado pelos próprios autores.\end{center}

\clearpage
\renewcommand{\contentsname}{\makebox[\textwidth][c]{SUMÁRIO}}
\begingroup\singlespacing
\tableofcontents
\endgroup
\thispagestyle{empty}
\clearpage
\pagestyle{plain}

# 1 INTRODUÇÃO

A federação permite que uma aplicação confie na autenticação feita por outro domínio sem receber a senha do usuário. Neste laboratório, a Universidade mantém as credenciais e um parceiro opera o Portal Acadêmico. O objetivo é configurar dois servidores Keycloak para autenticar usuários da Universidade no portal do parceiro e verificar os atributos e papéis recebidos. O laboratório utiliza contas fictícias e serviços locais. Após a descrição do ambiente e da configuração, o relatório apresenta os testes, seus resultados e as ameaças identificadas. Uma ferramenta de inteligência artificial auxiliou na elaboração do fluxograma e dos scripts auxiliares utilizados nas validações pelo console.

# 2 FUNDAMENTAÇÃO TEÓRICA

OAuth 2.0 trata da delegação de acesso; OpenID Connect acrescenta uma camada de identidade e o *ID token*. O *authorization code* é trocado por *tokens* no canal de retaguarda. O PKCE vincula essa troca a um `code_verifier`: o servidor compara seu resumo com o `code_challenge` previamente recebido, dificultando o uso de um código interceptado (SAKIMURA; BRADLEY; AGARWAL, 2015; OPENID FOUNDATION, 2023).

Um JWT pode carregar *claims* como emissor, audiência e expiração. Sua representação em Base64URL pode ser lida por qualquer pessoa: a verificação criptográfica da assinatura e das *claims* é indispensável (JONES; BRADLEY; SAKIMURA, 2015). A introspecção permite que um recurso autenticado consulte o servidor de autorização sobre o estado de um *token* (RICHER, 2015). O fluxo de dispositivo permite iniciar o acesso em equipamento de entrada limitada e concluí-lo em outro navegador (DENNISS et al., 2019).

A autenticação multifator combina fatores de categorias distintas, como conhecimento e posse. O NIST organiza a garantia de autenticação em três níveis: AAL1 admite autenticação por um fator; AAL2 exige dois fatores e disponibilidade de uma opção resistente a *phishing*; AAL3 acrescenta requisitos de resistência a *phishing* e chave não exportável. Cada nível depende do atendimento de suas condições completas (NIST, 2025). Senhas roubadas, *tokens* adulterados, redirecionamentos indevidos e privilégios excessivos são exemplos de ameaças à gestão de identidades. No contexto da federação, o IdP autentica o usuário e o *broker* decide quais informações e garantias serão aceitas pelo parceiro.

# 3 AMBIENTE E ARQUITETURA

O ambiente local foi preparado no computador descrito no Quadro 1. As duas instâncias utilizam a mesma imagem do Keycloak; os dados de cada servidor são mantidos em um volume separado.

\begin{center}
\textbf{Quadro 1: Ambiente utilizado no laboratório}
\end{center}
\begin{center}\small\singlespacing
\begin{tabularx}{\textwidth}{|p{4.1cm}|X|}\hline
\textbf{Componente} & \textbf{Configuração} \\\hline
Computador & Dell Inspiron 15 3520 \\\hline
Processador & Intel Core i5-1235U, 12ª geração \\\hline
Memória & 15,30 GiB \\\hline
Sistema operacional & Omarchy 4.5.0-3, baseado em Linux \\\hline
Servidores de identidade & Keycloak 26.8.2, em dois contêineres Docker \\\hline
Ferramentas & Docker Compose, curl, Python e Brave \\\hline
Servidor de origem & idp.localhost:8081, \textit{realm} univali \\\hline
Servidor parceiro & broker.localhost:8080, \textit{realm} portal \\\hline
\end{tabularx}
\end{center}
\vspace{\baselineskip}
\begin{center}\small Fonte: Elaborado pelos próprios autores.\end{center}

A imagem `quay.io/keycloak/keycloak:26.8.2` possui o digest SHA-256 informado abaixo. As quebras dividem a mesma sequência, sem alterar seu valor.

\begin{center}\small\ttfamily\singlespacing
sha256:7e66a96e47392390\\
70aeaf72e4c5decf\\
0f7f682cfc725b9f\\
7ea2b336eaba38b3
\end{center}

O cliente confidencial `cliente-teste` solicita *tokens*; `api-notas` representa o recurso que consulta a introspecção. Não há API de notas implementada.


A autenticação começa no cliente e prossegue no navegador, que encaminha o usuário ao *broker* e ao IdP da Universidade. Após receber a identidade, o *broker* emite os *tokens* para o cliente. O cliente consulta o *userinfo*, enquanto a API representada consulta a introspecção. As fronteiras de confiança separam o dispositivo do usuário, o domínio do parceiro e o domínio da Universidade.

O diagrama a seguir delimita o dispositivo da pessoa, o domínio do parceiro e o domínio da Universidade. A API é apenas representada pelo cliente que consulta introspecção; não existe serviço de notas implementado.

![DFD do ambiente federado e fronteiras de confiança](relatorio/diagramas/dfd-compacto.png){ width=100% }

# 4 PARTE A: FEDERAÇÃO E MAPEAMENTO

No IdP foram criados os usuários fictícios Ana (matrícula 2026001, discente), Bruno (2026002, discente) e Carla (9000001, docente). O cliente confidencial `portal-broker` usa redirecionamento exato ao *endpoint* do *broker* e PKCE S256. Mapeadores de atributos do cliente expõem `matricula` e `vinculo` para a federação.

No *broker* foram criados os papéis `usuario` e `gestor`, com `usuario` como papel padrão. O provedor `univali` usa *discovery* OIDC, validação de assinatura por JWKS e PKCE. Os mapeadores importam matrícula e vínculo; outro associa `vinculo=docente` ao papel `gestor`. O cliente `cliente-teste` usa o *callback* exato `http://localhost:9999/callback`, PKCE S256 e os fluxos *authorization code* e dispositivo. Os mapeadores incluem matrícula, audiência `api-notas` e a nota de sessão `identity_provider`.

## 4.1 Etapas da configuração

### 4.1.1 Usuários no provedor de origem (A1)

No servidor da Universidade, foi criado o *realm* `univali` e habilitado o uso de atributos personalizados. Foram cadastradas as contas Ana, Bruno e Carla, com os atributos `matricula` e `vinculo`. Ana e Bruno receberam o vínculo discente e Carla, docente. As contas aparecem na figura a seguir. A senha de cada usuário foi definida no IdP e não é apresentada neste relatório.

![Usuários no provedor da Universidade](evidencias/capturas-validadas/a1-usuarios.png){ width=95% }


![Atributos de Ana no provedor de origem](evidencias/capturas-validadas/a1-atributos-ana.png){ width=95% }


### 4.1.2 Cliente do broker no IdP (A2)

O cliente `portal-broker` foi registrado como confidencial e com o fluxo padrão de autorização habilitado. O método de desafio de PKCE foi configurado como S256, e a URI de retorno foi limitada ao *endpoint* do provedor `univali` no *broker*. Dois mapeadores *User Attribute* enviam `matricula` e `vinculo` como *claims*. A URI exata impede que o IdP redirecione o código para um endereço escolhido pelo solicitante.

![Cliente do portal cadastrado no provedor da Universidade](evidencias/capturas-validadas/a2-cliente-idp-nome.png){ width=95% }

![Configuração de PKCE no cliente do provedor de origem](evidencias/capturas-validadas/a2-cliente-idp.png){ width=95% }


### 4.1.3 Papéis no broker (A3)

No servidor do parceiro, foi criado o *realm* `portal`. Nele foram criados os papéis `usuario` e `gestor`; o primeiro foi incluído entre os papéis padrão. Assim, quando uma conta é criada pela primeira autenticação federada, ela recebe `usuario`. A atribuição de `gestor` depende do mapeamento de vínculo descrito em A5. A consulta às credenciais das três contas no *broker* não encontrou senhas locais.

![Papéis criados no servidor do parceiro](evidencias/capturas-validadas/a3-papeis.png){ width=95% }


### 4.1.4 Relação de confiança (A4)

No *realm* `portal`, o provedor OpenID Connect recebeu o alias `univali` e foi configurado a partir do documento de descoberta do IdP. O *broker* autentica o cliente `portal-broker` com seu segredo, utiliza PKCE S256 e consulta o JWKS do IdP para validar assinaturas. A opção *Trust Email* ficou desativada e o modo de sincronização foi definido como *Force*. A configuração de validação e PKCE aparece na figura a seguir.

![Provedor da Universidade configurado no portal](evidencias/capturas-validadas/a4-provedor.png){ width=95% }

![Validação de assinatura e PKCE no provedor federado](evidencias/capturas-validadas/a4-assinatura-pkce.png){ width=95% }


### 4.1.5 Importação e mapeamento (A5)

Os mapeadores `importa-matricula` e `importa-vinculo` copiam os *claims* recebidos para atributos do usuário no *broker*. O mapeador `docente-vira-gestor`, do tipo *Claim to Role*, associa o valor `docente` ao papel `gestor`. Essa regra pertence ao parceiro e depende da autenticidade do atributo fornecido pela Universidade. Os mapeadores configurados estão apresentados a seguir.

![Mapeadores de atributos e de papel](evidencias/capturas-validadas/a5-mapeadores.png){ width=95% }


### 4.1.6 Clientes de teste (A6)

O cliente confidencial `cliente-teste` foi configurado para os fluxos de autorização e de dispositivo, com PKCE S256 e retorno para `http://localhost:9999/callback`. Seus mapeadores incluem a matrícula, a origem da identidade e a audiência `api-notas` no *token*. O cliente `api-notas` representa o servidor de recursos e se autentica ao consultar a introspecção. Os segredos permanecem na configuração local dos servidores.

![Fluxos e PKCE do cliente de teste](evidencias/capturas-validadas/a6-cliente.png){ width=95% }


![Papel gestor atribuído a Carla](evidencias/capturas-validadas/a6-carla-papeis.png){ width=95% }


![Vínculo federado da conta de Ana](evidencias/capturas-validadas/a6-vinculo-ana.png){ width=95% }


A matrícula foi compartilhada para identificar o vínculo acadêmico no portal, e o vínculo para decidir o papel; nome e e-mail atendem à identificação e ao contato no cenário proposto. Em produção, a necessidade de cada dado deve ser revisada com os responsáveis e os atributos dispensáveis devem ser excluídos. A senha não é enviada ao parceiro. Essa justificativa responde ao princípio da necessidade da Lei Geral de Proteção de Dados (BRASIL, 2018), mas não substitui uma análise completa da LGPD.

O *login* foi realizado no navegador Brave, e os códigos foram trocados por requisições HTTP. Os resultados de cada usuário estão no quadro a seguir. As figuras anteriores mostram as configurações existentes nos consoles.

\begin{center}\textbf{Quadro 2: Papéis atribuídos às contas federadas}\end{center}
\begin{center}\small\singlespacing
\begin{tabularx}{\textwidth}{|l|l|X|X|l|}\hline
\textbf{Usuário} & \textbf{Matrícula} & \textbf{usuario} & \textbf{gestor} & \textbf{Provedor} \\\hline
Ana & 2026001 & Sim & Não & univali \\\hline
Bruno & 2026002 & Sim & Não & univali \\\hline
Carla & 9000001 & Sim & Sim & univali \\\hline
\end{tabularx}\end{center}
\vspace{\baselineskip}
\begin{center}\small Fonte: Elaborado pelos próprios autores.\end{center}


# 5 PARTE B: FLUXOS E RESULTADOS

## 5.1 *Discovery* e chaves

O *issuer* do *broker* obtido por *discovery* é `http://broker.localhost:8080/realms/portal`. O documento anuncia, entre outros, `authorization_code`, `refresh_token` e o *grant* de dispositivo, além de RS256 entre os algoritmos. O JWKS do *broker* continha os identificadores `DN0I...` e `_GCi...`. O do IdP continha `5z-v...` e `5MIk...`. Os identificadores apresentados são públicos e foram abreviados aos quatro primeiros caracteres para facilitar a leitura. Eles podem mudar após rotação ou recriação das chaves. A presença de um algoritmo no *discovery* não significa que todo *token* o use.

## 5.2 *Authorization code* e PKCE

Foi gerado um *verifier* aleatório e seu *challenge* S256. O navegador acessou o *endpoint* `/auth` do *broker*, selecionou a Universidade, autenticou no IdP e retornou ao *callback*. A conexão recusada na porta 9999 é esperada porque não há servidor ouvindo nela. O código retornado foi trocado no *endpoint* `/token` com o *verifier* e a autenticação do cliente. O `state` retornado correspondeu ao enviado. A verificação ocorreu para os três usuários; os *tokens* completos não foram armazenados no relatório.

O cliente inicia a autorização no *broker*, informando o `state` e o *challenge* do PKCE. Em seguida, o navegador é redirecionado ao IdP, onde o usuário informa suas credenciais. O IdP devolve um código ao *broker* pelo navegador; o *broker* troca esse código com o IdP e recebe os dados de identidade. Após aplicar suas regras, o *broker* envia outro código ao endereço de retorno do cliente. Por fim, o cliente troca esse código e o *verifier* pelos *tokens* do *broker*.

A troca de código entre o *broker* e o IdP ocorre em retaguarda e não aparece na aba Network. As demais requisições foram acompanhadas no navegador. A figura e o quadro a seguir apresentam os redirecionamentos observados, sem parâmetros ou corpos das requisições.

![Requisições observadas no navegador, com parâmetros de sessão ocultados](evidencias/capturas-validadas/b2-network-tarjado.png){ width=95% }

\begin{center}\textbf{Quadro 3: Requisições observadas no navegador}\end{center}
\begin{center}\small\singlespacing
\begin{tabularx}{\textwidth}{|l|X|}\hline
\textbf{Método} & \textbf{Destino e operação} \\\hline
GET & \textit{Broker}: \textit{endpoint} de autorização \\\hline
GET & IdP: \textit{endpoint} de autorização \\\hline
POST & IdP: formulário de autenticação \\\hline
GET & \textit{Broker}: \textit{endpoint} do provedor univali \\\hline
GET & localhost:9999/callback \\\hline
\end{tabularx}\end{center}
\vspace{\baselineskip}
\begin{center}\small Fonte: Elaborado pelos próprios autores.\end{center}


Os *endpoints* de troca entre servidores não aparecem no tráfego do navegador.

Nos três *access tokens* foi observado `iss` do *broker*, `aud` contendo `api-notas` e `account`, a matrícula correspondente e `identity_provider=univali`. `userinfo` retornou HTTP 200; a introspecção autenticada por `api-notas` retornou `active: true`; e o *refresh* retornou HTTP 200. O *access token* teve `expires_in=300` e o *refresh token* `refresh_expires_in=1800` segundos. Em outro *login* de Ana, foi realizada validação independente do *access token* com a chave RSA pública do JWKS do *broker*: assinatura RS256, *issuer*, audiência e expiração foram verificados. O resultado sanitizado está em `evidencias/validacao-assinatura.json`.

![Resultado da autenticação e introspecção para ana](evidencias/capturas-validadas/b2-resultado-ana.png){ width=95% }

![Resultado da autenticação e introspecção para bruno](evidencias/capturas-validadas/b2-resultado-bruno.png){ width=95% }

![Resultado da autenticação e introspecção para carla](evidencias/capturas-validadas/b2-resultado-carla.png){ width=95% }

![Sequência da autenticação federada](relatorio/diagramas/sequencia-contraste.png){ width=100% }

## 5.3 Fluxo de dispositivo

A solicitação de dispositivo retornou um intervalo de cinco segundos. Antes da autorização, o *token endpoint* respondeu `authorization_pending`. O navegador abriu a URI de verificação completa, fez o *login* federado de Ana e aceitou o consentimento; após o intervalo, o *endpoint* retornou *tokens*. São aplicações típicas televisores e ferramentas de linha de comando. Um atacante pode induzir a vítima a autorizar um código iniciado por ele; a interface precisa apresentar contexto claro e o usuário deve confirmar que iniciou a operação.

![Resposta do fluxo de dispositivo antes da autorização](evidencias/capturas-validadas/b3-pendente.png){ width=95% }

## 5.4 Comandos e resultados

Os trechos a seguir apresentam os campos necessários para compreender as respostas. Códigos de autorização, senhas, segredos e *tokens* completos foram omitidos. As variáveis de sessão seguem o arquivo `comandos_curl.sh`.

### 5.4.1 Descoberta

A consulta ao *broker* foi feita com:

![Consulta ao documento de descoberta](relatorio/figuras-comandos/01.png){ width=100% }

O campo `issuer` retornou `http://broker.localhost:8080/realms/portal`. O documento também informa os *endpoints* `/auth`, `/token`, `/certs` e `/auth/device`. As chaves públicas de cada *realm* foram consultadas no *endpoint* `/certs`.

### 5.4.2 Troca do código

Depois do *login* e da conferência do `state`, a troca foi realizada com os parâmetros indicados a seguir. Na execução, `SEGREDO`, `CODE` e `VERIFIER` tinham valores locais de sessão.

![Troca do código de autorização](relatorio/figuras-comandos/02.png){ width=100% }

A resposta continha *access token*, *ID token* e *refresh token*. Após a decodificação do *access token* de Ana, foram selecionados os seguintes dados:

![Campos selecionados do token de acesso](relatorio/figuras-comandos/03.png){ width=100% }

O *ID token* apresentou o mesmo emissor, audiência `cliente-teste` e `email_verified: false`. A assinatura do *access token* foi validada separadamente com a chave pública do *broker*. A extração não exige publicar o JWT completo.

### 5.4.3 Fluxo de dispositivo

A solicitação a `/auth/device` utilizou o *challenge* gerado para essa transação:

![Solicitação de autorização para dispositivo](relatorio/figuras-comandos/04.png){ width=100% }

A resposta forneceu a URI de verificação e o intervalo de cinco segundos. A consulta posterior utilizou o *device code* recebido e o *verifier* correspondente:

![Consulta do resultado da autorização](relatorio/figuras-comandos/05.png){ width=100% }

Antes do consentimento, a consulta a `/token` respondeu `authorization_pending`; após a autenticação e a confirmação da tela de acesso, a resposta incluiu *tokens*. As telas a seguir mostram o consentimento e a conclusão da autorização.

![Consentimento no fluxo de dispositivo](evidencias/capturas-validadas/b3-consentimento.png){ width=95% }


![Conclusão da autorização de dispositivo](evidencias/capturas-validadas/b3-concluido.png){ width=95% }


### 5.4.4 Uso e renovação

Foram consultados `userinfo`, introspecção e renovação:

![Consulta de perfil, introspecção e renovação](relatorio/figuras-comandos/06.png){ width=100% }

O `userinfo` retornou o usuário `ana` e a matrícula `2026001`. A introspecção retornou `active: true` e audiência incluindo `api-notas`. A renovação retornou um novo *access token* com `expires_in: 300`. Os campos utilizados na verificação constam em `evidencias/respostas-curl.json`.

## 5.5 Respostas obrigatórias

(B-Q1) O *ID token* informa ao cliente o resultado da autenticação; o *access token* autoriza chamadas ao recurso para a audiência e escopos adequados; o *refresh token* permite ao cliente obter novos *tokens*. Uma API deve receber *access token* adequado e validá-lo, não tratar o *ID token* como autorização de recurso.

(B-Q2) `state` correlaciona requisição e retorno e contribui para mitigar CSRF quando imprevisível e verificado. `nonce` vincula o *ID token* à requisição e ajuda a detectar *replay*. PKCE vincula o código ao *verifier* do cliente e mitiga sua interceptação. Nesta execução foi verificado o retorno do state; a detecção de *replay* e os ataques correspondentes não foram exercitados.

(B-Q3) O *broker* assina o *token* recebido pelo cliente; seu `iss` identifica o *realm* `portal`. O `kid` do cabeçalho deve selecionar a chave correspondente no JWKS desse emissor. O IdP assina seus próprios *tokens* com as chaves do *realm* `univali`. Reemitir a identidade significa que o *broker* valida a resposta da origem, aplica políticas e gera outro *token* sob sua própria autoridade. Na verificação independente, o `kid` `_GCi...` correspondeu a uma chave do JWKS do *broker* e não apareceu no JWKS do IdP; a assinatura RS256 foi aceita com a chave do *broker*.

(B-Q4) O *mapper* *User Attribute* do cliente `portal-broker` emite o *claim* `vinculo` no IdP; o *mapper* *Attribute Importer* o importa no *broker*; o *mapper* *Claim to Role* associa `docente` a `gestor`. O *broker* é responsável por essa decisão de autorização, dependendo da confiabilidade do atributo fornecido pelo IdP.

(B-Q5) `Trust Email` desativado impede que o *broker* aceite automaticamente o estado de verificação do e-mail vindo da origem. Nos três *ID tokens* do *broker* observou-se `email_verified=false`.

(B-Q6) O *realm* `portal` apresenta `accessCodeLifespan=60`, `accessTokenLifespan=300`, `ssoSessionIdleTimeout=1800` e `ssoSessionMaxLifespan=36000` segundos. A resposta inicial informou `refresh_expires_in=1800` segundos nesta sessão. As opções ficam em *Realm settings*, em *Tokens* e *Sessions*; tempos efetivos podem variar com a configuração e o estado da sessão.

(B-Q7) Validação local, com assinatura, algoritmo permitido, *issuer*, audiência, expiração e demais regras pertinentes, reduz dependência de rede e latência, mas não descobre imediatamente toda revogação. Introspecção consulta o estado no servidor, porém introduz latência e dependência de disponibilidade. A autenticação restringe quem pode consultar informações dos *tokens* e protege o *endpoint* contra uso indevido (RICHER, 2015).

# 6 CONCEITOS E AMEAÇAS

Identificação aparece no *username* e no `sub`; autenticação, na verificação da senha pelo IdP; autorização, nos papéis `usuario` e `gestor`; federação, na confiança entre servidores. Assinatura e validação de emissor contribuem para integridade e autenticidade. HTTP neste laboratório não oferece confidencialidade em trânsito; em produção deve-se usar TLS. A auditoria de eventos pode apoiar rastreabilidade, mas não estabelece por si só não repúdio. A auditoria foi habilitada nos dois realms; a tela de eventos do *broker* registra logins e trocas de código observados após a ativação. O registro administrativo também apresenta a atualização da configuração de eventos, como mostram as figuras a seguir.

![Eventos de usuário no broker](evidencias/capturas-validadas/eventos-usuario.png){ width=95% }


![Evento administrativo de configuração da auditoria](evidencias/capturas-validadas/eventos-admin.png){ width=95% }


A análise a seguir identifica agente, ação, elemento, fraqueza e impacto. As seis situações são ameaças plausíveis e não foram submetidas a testes de exploração neste laboratório.

*Spoofing* (falsificação). Agente: atacante com credencial roubada. Ação: autenticar-se como outra pessoa. Elemento: conta no IdP. Fraqueza: senha comprometida sem segundo fator. Impacto: acesso indevido ao portal. Controle: MFA e detecção de tentativas.

*Tampering* (adulteração). Agente: portador de *token*. Ação: alterar o papel no *payload*. Elemento: JWT. Fraqueza: recurso que confia em conteúdo apenas decodificado. Impacto: privilégio indevido. Controle: validação de assinatura, algoritmo e *claims*.

*Repudiation* (repúdio). Agente: usuário autorizado. Ação: negar uma operação realizada. Elemento: registros de auditoria. Fraqueza: eventos desabilitados ou modificáveis. Impacto: dificuldade de investigação. Controle: retenção, integridade e correlação de eventos; os logs não provam não repúdio por si só.

*Information disclosure* (divulgação). Agente: observador de rede. Ação: capturar *token* em trânsito. Elemento: canal entre componentes. Fraqueza: HTTP sem criptografia. Impacto: exposição de dados e possível reuso do *token*. Controle: TLS e minimização de atributos.

*Denial of service* (indisponibilidade). Agente: atacante remoto. Ação: provocar tentativas erradas em massa. Elemento: *login* do IdP. Fraqueza: bloqueio de contas sem controles complementares. Impacto: indisponibilidade para usuários legítimos. Controle: limites, monitoramento e recuperação.

*Elevation of privilege* (elevação de privilégio). Agente: fornecedor de identidade comprometido. Ação: afirmar vinculo docente indevido. Elemento: *mapper* *Claim to Role*. Fraqueza: confiança excessiva em atributos da origem. Impacto: concessão de gestor. Controle: restringir provedores confiáveis, auditar alterações e revisar papéis.

A autenticação é abrangida por OWASP Top 10:2025 A07; controle de acesso inadequado pode se relacionar a A01 e configuração insegura a A02. Essas categorias identificam riscos, não demonstram que cada exploração tenha ocorrido no laboratório.

Em produção seriam necessários TLS, persistência externa, alta disponibilidade, gestão e rotação de segredos e chaves, controles de auditoria e política de autenticação apropriada.

# 7 CONCLUSÃO

O laboratório demonstrou que o IdP da Universidade pode autenticar os usuários enquanto o *broker* emite *tokens* próprios e decide os papéis do portal. A execução confirmou a diferenciação de discentes e docente, a audiência da API, o fluxo de dispositivo e as operações de consulta e renovação. As capturas mostram o estado atual e os eventos após a ativação de auditoria. A assinatura de um *access token* foi validada independentemente com o JWKS do *broker*. As capturas documentam o estado das configurações e as telas observadas durante os fluxos.


# REFERÊNCIAS

BRASIL. Lei nº 13.709, de 14 de agosto de 2018. Lei Geral de Proteção de Dados Pessoais. Brasília, DF: Presidência da República, 2018. Disponível em: https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm. Acesso em: 28 nov. 2026.


DENNISS, W. et al. *OAuth 2.0 Device Authorization Grant*. RFC 8628. IETF, 2019. Disponível em: https://www.rfc-editor.org/rfc/rfc8628. Acesso em: 28 nov. 2026.

JONES, M.; BRADLEY, J.; SAKIMURA, N. *JSON Web Token (JWT)*. RFC 7519. IETF, 2015. Disponível em: https://www.rfc-editor.org/rfc/rfc7519. Acesso em: 28 nov. 2026.

NIST. *Digital Identity Guidelines: Authentication and Authenticator Management*. NIST SP 800-63B-4. Gaithersburg: NIST, 2025. Disponível em: https://pages.nist.gov/800-63-4/sp800-63b.html. Acesso em: 28 nov. 2026.

OPENID FOUNDATION. *OpenID Connect Core 1.0 incorporating errata set 2*. 2023. Disponível em: https://openid.net/specs/openid-connect-core-1_0.html. Acesso em: 28 nov. 2026.

RICHER, J. (ed.). *OAuth 2.0 Token Introspection*. RFC 7662. IETF, 2015. Disponível em: https://www.rfc-editor.org/rfc/rfc7662. Acesso em: 28 nov. 2026.

SAKIMURA, N.; BRADLEY, J.; AGARWAL, N. *Proof Key for Code Exchange by OAuth Public Clients*. RFC 7636. IETF, 2015. Disponível em: https://www.rfc-editor.org/rfc/rfc7636. Acesso em: 28 nov. 2026.
