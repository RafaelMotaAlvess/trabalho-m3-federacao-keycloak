# Conferência do roteiro do professor

Referência: seções 2, 5, 6, 10, 11 e 12 do roteiro fornecido. Os estados abaixo descrevem os arquivos e testes registrados, não aprovação do professor.

| Requisito | Situação | Evidência / ação |
|---|---|---|
| Capa, resumo e quadro de participação | Parcial | Capa e resumo prontos; atividades propostas devem ser conferidas pela equipe. |
| Introdução, fundamentação e ao menos três referências | Preparado | Relatório, seções 1–2 e referências. |
| Ambiente, versões e digest | Preparado | Relatório, seção 3; registro em `evidencias/ambiente.txt`. |
| Federação A1–A6 e três usuários | Testado | Relatório, seção 4, capturas manuais do estado atual e resultados dos três usuários; não há registros históricos de cada clique de configuração. |
| Discovery, PKCE, fluxo de dispositivo, userinfo, introspecção e refresh | Testado | Relatório, seção 5 e `respostas-curl.json`; fluxos executados com curl e navegador para autenticação. |
| Comandos e respostas, tabela de rede, sequência e B-Q1–B-Q7 | Preparado | Relatório, seção 5; comandos completos em `comandos_curl.sh` e registro sanitizado em `requisicoes-navegador.json`. A captura manual do Network foi incluída com tarjas opacas sobre os parâmetros de sessão. |
| Tokens decodificados e validação | Testado | Claims selecionados no relatório; `validacao-assinatura.json` registra validação de um access token. Tokens completos omitidos. |
| Conceitos da disciplina e seis ameaças STRIDE com DFD | Preparado | Relatório, seções 3 e 6. Ameaças explicitamente marcadas como plausíveis e não testadas. |
| Eventos de usuário e de administração | Registrado | Auditoria habilitada; há capturas manuais separadas de eventos de usuário e de administração. |
| Eventos de reuso do código e revogação | Pendente | Os experimentos da Parte C são opcionais no roteiro, mas a tabela de conceitos os menciona; não foram executados nem alegados. |
| Ataques C, MFA prático e outro provedor | Opcionais não executados | A fundamentação inclui MFA; não há evidência de implementação ou exploração. |
| PDF, ZIP dos realms e repositório | Preparado localmente | Revisar PDF, preencher dados de equipe, publicar repositório e enviar ao AVA. As exportações parciais mascaram segredos e não incluem usuários. |
| Apresentação de até 15 minutos e participação da equipe | Requer ensaio humano | `apresentacao/slides.md` e `apresentacao/README.md`; todos apresentam e fazem uma pergunta a outra equipe. |

## Fontes de formatação e projeto

- UNIVALI, Biblioteca. Normas e procedimentos: https://portal.univali.br/biblioteca/normas-e-procedimentos
- UNIVALI. Trabalhos acadêmico-científicos: normas para elaboração: https://portal.univali.br/downloads/biblioteca/livro-digital-para-elaboracao-de-trabalhos-academicos.pdf
- HARVARD T. H. CHAN SCHOOL. Strategies for clear, engaging slides: https://hsph.harvard.edu/research/health-communication/resources/strategies-for-clear-engaging-slides/

A fonte Times New Roman não está instalada neste ambiente. O PDF foi gerado com Tinos, uma alternativa de métricas compatíveis; quem tiver a fonte licenciada pode alterar `mainfont` em `relatorio/gerar-pdf.sh` e regenerar. O PDF usa A4, texto preto, corpo 12, margens de 3/2 cm e espaçamento 1,5 como escolhas baseadas no manual institucional. Legendas e referências seguem tratamento próprio. Este trabalho é um relatório de disciplina, não uma submissão a evento da SBC; não se aplicou o template de artigo da SBC.
