# Demonstração dos fluxos

Os scripts desta pasta usam o ambiente local descrito em `../LEIA-ME.md`. Execute-os a partir da pasta `trabalho3`, com os dois servidores ativos e o realm `portal` configurado.

```bash
./apresentacao/demonstracao.sh
```

O script solicita os segredos de `cliente-teste` e `api-notas` sem exibir a digitação, gera PKCE e uma URL para login. Após o retorno ao endereço `localhost:9999`, copie a URL do callback para o terminal. A conexão recusada nessa porta é esperada. O script mostra os campos selecionados do token e o resultado da introspecção sem imprimir os tokens completos.

Para o fluxo de dispositivo:

```bash
./apresentacao/demonstracao-dispositivo.sh
```

O script consulta o estado antes da autorização, solicita que o usuário abra a URL no navegador e confirme o consentimento e, após o intervalo indicado pelo servidor, informa se recebeu os tokens.

Os segredos são obtidos no console do broker, na aba Credentials de cada cliente. Não os registre no repositório nem os exiba em capturas de tela. As exportações parciais dos realms não incluem usuários nem permitem recuperar os segredos mascarados; ao restaurá-las, recrie as contas e configure os segredos correspondentes.
