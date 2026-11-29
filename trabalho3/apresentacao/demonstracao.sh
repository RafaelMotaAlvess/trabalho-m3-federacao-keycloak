#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
BROKER='http://broker.localhost:8080/realms/portal/protocol/openid-connect'
REDIRECT='http://localhost:9999/callback'
LAB='ferramentas/oidc_lab.py'
TMP_M3=$(mktemp -d)
trap 'rm -rf "$TMP_M3"' EXIT
umask 077
printf 'Cole o segredo do cliente-teste (entrada oculta): '
read -rs SEGREDO
printf '\nCole o segredo do api-notas (entrada oculta): '
read -rs SEGREDO_API
printf '\n'
eval "$(python3 "$LAB" pkce)"
STATE=$(python3 -c 'import secrets; print(secrets.token_urlsafe(24))')
export BROKER REDIRECT CHALLENGE STATE
printf '\n1. Abra em uma janela anônima a URL abaixo:\n\n'
python3 - <<'PY'
import os,urllib.parse
p={'client_id':'cliente-teste','response_type':'code','scope':'openid profile email','redirect_uri':os.environ['REDIRECT'],'state':os.environ['STATE'],'code_challenge':os.environ['CHALLENGE'],'code_challenge_method':'S256'}
print(os.environ['BROKER']+'/auth?'+urllib.parse.urlencode(p))
PY
printf '\n2. Clique em Entrar com a Universidade e faça login como ana.\n'
printf '3. A página de localhost:9999 vai falhar: copie a URL completa da barra.\n'
printf 'Cole a URL de retorno (entrada oculta): '
read -rs CALLBACK
printf '\n'
export CALLBACK
CODE=$(python3 - <<'PY'
import os,sys,urllib.parse
u=urllib.parse.urlsplit(os.environ['CALLBACK']);q=urllib.parse.parse_qs(u.query)
if (u.scheme,u.hostname,u.port,u.path)!=('http','localhost',9999,'/callback') or q.get('state',[''])[0]!=os.environ['STATE'] or not q.get('code'):
 sys.exit('Callback inválido, state incorreto ou código ausente.')
print(q['code'][0])
PY
)
unset CALLBACK
curl -fsS -u "cliente-teste:$SEGREDO" -d grant_type=authorization_code --data-urlencode "code=$CODE" --data-urlencode "redirect_uri=$REDIRECT" --data-urlencode "code_verifier=$VERIFIER" "$BROKER/token" > "$TMP_M3/tokens.json"
python3 - "$TMP_M3/tokens.json" > "$TMP_M3/access" <<'PY'
import json,sys
j=json.load(open(sys.argv[1]));print(j['access_token'],end='')
PY
python3 - "$TMP_M3/tokens.json" <<'PY'
import json,sys,base64
j=json.load(open(sys.argv[1]));s=j['access_token'].split('.')[1];p=json.loads(base64.urlsafe_b64decode(s+'='*(-len(s)%4)))
print('\n4. Campos selecionados do access token (decodificação não valida assinatura):')
print(json.dumps({k:p.get(k) for k in ['iss','aud','matricula','identity_provider','realm_access']},ensure_ascii=False,indent=2))
print('Tempo do access token:',j.get('expires_in'),'s')
PY
curl -fsS -u "api-notas:$SEGREDO_API" --data-urlencode "token@$TMP_M3/access" "$BROKER/token/introspect" > "$TMP_M3/introspect.json"
python3 - "$TMP_M3/introspect.json" <<'PY'
import json,sys
j=json.load(open(sys.argv[1]));print('\n5. Resultado da introspecção pela API:');print(json.dumps({'active':j.get('active'),'aud':j.get('aud')},ensure_ascii=False,indent=2))
PY
unset SEGREDO SEGREDO_API CODE VERIFIER
printf '\nFim: arquivos temporários serão apagados.\n'
