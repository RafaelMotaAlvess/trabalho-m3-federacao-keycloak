#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
BROKER='http://broker.localhost:8080/realms/portal/protocol/openid-connect'
TMP_M3=$(mktemp -d)
trap 'rm -rf "$TMP_M3"' EXIT
umask 077
printf 'Cole o segredo do cliente-teste (entrada oculta): '
read -rs SEGREDO
printf '\n'
eval "$(python3 ferramentas/oidc_lab.py pkce)"
curl -fsS -u "cliente-teste:$SEGREDO" -d scope=openid \
  -d "code_challenge=$CHALLENGE" -d code_challenge_method=S256 \
  "$BROKER/auth/device" > "$TMP_M3/dispositivo.json"
DEVICE_CODE=$(python3 ferramentas/oidc_lab.py campo device_code < "$TMP_M3/dispositivo.json")
INTERVALO=$(python3 ferramentas/oidc_lab.py campo interval < "$TMP_M3/dispositivo.json")
URI=$(python3 ferramentas/oidc_lab.py campo verification_uri_complete < "$TMP_M3/dispositivo.json")
consulta() {
  curl -sS -u "cliente-teste:$SEGREDO" \
    -d grant_type=urn:ietf:params:oauth:grant-type:device_code \
    --data-urlencode "device_code=$DEVICE_CODE" \
    --data-urlencode "code_verifier=$VERIFIER" "$BROKER/token" > "$TMP_M3/resposta.json"
}
consulta
python3 - "$TMP_M3/resposta.json" <<'PY'
import json,sys
j=json.load(open(sys.argv[1])); e=j.get('error')
if e!='authorization_pending': sys.exit('Resposta inesperada antes da autorização: '+str(e or 'sem erro'))
print('\nAntes do login: authorization_pending')
PY
printf '\nPode fotografar somente a linha authorization_pending, sem outros dados sensíveis.\n'
printf 'Pressione Enter para mostrar a URL de verificação (não a fotografe): '
read -r _
printf '\nAbra no Brave esta URL temporária:\n%s\n' "$URI"
printf '\nFaça login e aceite o consentimento. Depois volte aqui e pressione Enter: '
read -r _
printf 'Aguardando o intervalo de consulta de %s segundos...\n' "$INTERVALO"
sleep "$INTERVALO"
consulta
python3 - "$TMP_M3/resposta.json" <<'PY'
import json,sys
j=json.load(open(sys.argv[1]))
if 'access_token' not in j: sys.exit('A autorização não foi concluída: '+str(j.get('error','resposta inesperada')))
print('Após consentimento: tokens recebidos. Tokens completos não são exibidos.')
PY
unset SEGREDO DEVICE_CODE VERIFIER URI
printf 'Fim. Os arquivos temporários serão apagados.\n'
