#!/usr/bin/env bash
# =============================================================================
#  info_servidor.sh — coleta informações públicas de um site/servidor via URL
#
#  Uso:   ./info_servidor.sh https://www.seusite.com.br
#
#  Requisitos: curl, dig (pacote dnsutils), openssl, python3
#     sudo apt install curl dnsutils openssl python3
#
#  ATENÇÃO: use apenas em sites que são seus ou que você tem autorização
#  para testar. O script faz poucas requisições, mas testa caminhos sensíveis.
# =============================================================================

# Se for executado com "sh" (dash), reexecuta automaticamente com bash
if [ -z "${BASH_VERSION:-}" ]; then
  exec bash "$0" "$@"
fi

set -u
[ "${DEBUG:-0}" = "1" ] && set -x        # modo diagnóstico: DEBUG=1 ./info_servidor.sh URL
trap 'echo; echo "Interrompido."; exit 130' INT

# ---------- cores ----------
if [ -t 1 ]; then
  R=$'\e[31m'; G=$'\e[32m'; Y=$'\e[33m'; B=$'\e[34m'; C=$'\e[36m'; W=$'\e[1m'; D=$'\e[2m'; N=$'\e[0m'
else
  R=""; G=""; Y=""; B=""; C=""; W=""; D=""; N=""
fi
ok()   { echo "  ${G}[OK]${N}    $*"; }
warn() { echo "  ${Y}[ATENÇÃO]${N} $*"; }
bad()  { echo "  ${R}[RISCO]${N} $*"; }
info() { echo "  ${C}[i]${N}     $*"; }
secao(){ echo; echo "${W}${B}=== $* ===${N}"; }

# ---------- entrada ----------
if [ $# -lt 1 ]; then
  echo "Uso: $0 https://www.seusite.com.br"
  exit 1
fi

URL="$1"
[[ "$URL" =~ ^https?:// ]] || URL="https://$URL"
URL="${URL%/}"
ESQUEMA="${URL%%://*}"
RESTO="${URL#*://}"
HOSTPORTA="${RESTO%%/*}"
HOST="${HOSTPORTA%%:*}"
if [[ "$HOSTPORTA" == *:* ]]; then
  PORTA="${HOSTPORTA##*:}"
else
  [ "$ESQUEMA" = "https" ] && PORTA=443 || PORTA=80
fi
BASE="$ESQUEMA://$HOSTPORTA"          # esquema e porta da URL informada são respeitados
MAX_PREFIXOS="${MAX_PREFIXOS:-10}"   # diretórios de assets testados na seção 8
DOMINIO=$(echo "$HOST" | sed -E 's/^www\.//')
UA="Mozilla/5.0 (X11; Linux x86_64) info_servidor/1.0"
TIMEOUT=10

for cmd in curl dig openssl python3; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "${R}Falta o comando '$cmd'.${N} Instale com: sudo apt install curl dnsutils openssl python3"; exit 1; }
done

echo "${W}Alvo:${N} $URL   ${W}Host:${N} $HOST   ${W}Porta:${N} $PORTA   ${W}Domínio:${N} $DOMINIO"
echo "${W}Data:${N} $(date '+%d/%m/%Y %H:%M:%S')"

# ---------- wrappers com limite de tempo (evitam travar) ----------
# dig: 2 s por consulta, 1 tentativa (o padrão é 5 s x 3 tentativas = 15 s)
dq() { dig +short +time=2 +tries=1 "$@" 2>/dev/null | grep -v '^;;'; }
# curl: desiste de conectar em 5 s
curl() { command curl --connect-timeout 5 "$@"; }
progresso() { [ -t 2 ] && printf '\r  %s[...]%s %-70s' "$D" "$N" "$*" >&2; }
limpa_progresso() { [ -t 2 ] && printf '\r%-90s\r' "" >&2; }

# ---------- faixas de IP da Cloudflare ----------
progresso "baixando faixas de IP da Cloudflare"
CF_RANGES=$(curl -s --max-time 8 https://www.cloudflare.com/ips-v4; echo; curl -s --max-time 8 https://www.cloudflare.com/ips-v6)
if ! echo "$CF_RANGES" | grep -q '/'; then
  # lista de reserva caso o download falhe
  CF_RANGES="173.245.48.0/20 103.21.244.0/22 103.22.200.0/22 103.31.4.0/22 141.101.64.0/18
108.162.192.0/18 190.93.240.0/20 188.114.96.0/20 197.234.240.0/22 198.41.128.0/17
162.158.0.0/15 104.16.0.0/13 104.24.0.0/14 172.64.0.0/13 131.0.72.0/22
2400:cb00::/32 2606:4700::/32 2803:f800::/32 2405:b500::/32 2405:8100::/32 2a06:98c0::/29 2c0f:f248::/32"
fi
export CF_RANGES
limpa_progresso

is_cf() {
  python3 -c '
import ipaddress, os, sys
ip = ipaddress.ip_address(sys.argv[1])
for r in os.environ["CF_RANGES"].split():
    try:
        if ip in ipaddress.ip_network(r.strip()):
            sys.exit(0)
    except ValueError:
        pass
sys.exit(1)
' "$1" 2>/dev/null
}

so_ips() { grep -E '^[0-9a-fA-F:.]+$' | grep -E '[.:]' ; }

# =============================================================================
secao "1. DNS"
# =============================================================================
progresso "testando o DNS..."
T0=$(date +%s)
dig +time=3 +tries=1 "$HOST" >/dev/null 2>&1; RC=$?
limpa_progresso
if [ $RC -ne 0 ]; then
  warn "O DNS não respondeu em 3 s (comum no WSL). As consultas vão usar o DNS 1.1.1.1."
  dq() { dig @1.1.1.1 +short +time=2 +tries=1 "$@" 2>/dev/null | grep -v '^;;'; }
fi
A=$(dq A "$HOST" | so_ips)
AAAA=$(dq AAAA "$HOST" | so_ips)
info "A (IPv4) de $HOST:    $(echo $A)"
[ -n "$AAAA" ] && info "AAAA (IPv6) de $HOST: $(echo $AAAA)"
info "NS (servidores DNS):  $(dq NS "$DOMINIO" | tr '\n' ' ')"
MX=$(dq MX "$DOMINIO")
info "MX (e-mail):          $(echo "$MX" | tr '\n' ' ')"
SPF=$(dq TXT "$DOMINIO" | grep -i "v=spf1")
# DMARC: procura no próprio domínio e, se não houver, sobe pelos domínios pais,
# de onde a política é herdada. Define DMARC, DMARC_DOM e DMARC_POL (política efetiva).
busca_dmarc() {
  local d="$1" r
  DMARC=""; DMARC_DOM=""; DMARC_POL=""
  while [[ "$d" == *.* ]]; do
    r=$(dq TXT "_dmarc.$d" | sed 's/" "//g; s/"//g' | grep -i '^v=dmarc1' | head -1)
    # psd=y é registro de sufixo público (ex.: com.br), não do dono do domínio
    if [ -n "$r" ] && ! echo "$r" | grep -qiE ';[[:space:]]*psd=y'; then
      DMARC="$r"; DMARC_DOM="$d"
      # em subdomínio vale sp=; sem sp=, vale p=
      [ "$d" != "$1" ] && DMARC_POL=$(echo "$r" | grep -oiE ';[[:space:]]*sp=[a-z]+' | cut -d= -f2)
      [ -z "$DMARC_POL" ] && DMARC_POL=$(echo "$r" | grep -oiE ';[[:space:]]*p=[a-z]+' | cut -d= -f2)
      DMARC_POL=$(echo "$DMARC_POL" | tr '[:upper:]' '[:lower:]')
      return 0
    fi
    d="${d#*.}"
  done
  return 1
}
busca_dmarc "$DOMINIO"
if [ -n "$SPF" ]; then
  ok "SPF configurado: $SPF"
elif [[ "$DMARC_POL" == reject || "$DMARC_POL" == quarantine ]]; then
  info "Sem SPF em $DOMINIO (SPF não é herdado), mas o DMARC já protege contra falsificação (política: $DMARC_POL)"
else
  warn "Sem registro SPF em $DOMINIO (SPF não é herdado; facilita falsificar e-mails @$DOMINIO)"
fi
if [ -z "$DMARC" ]; then
  warn "Sem registro DMARC em $DOMINIO nem nos domínios acima (facilita falsificar e-mails)"
else
  ORIG_DMARC="configurado"; [ "$DMARC_DOM" != "$DOMINIO" ] && ORIG_DMARC="herdado de $DMARC_DOM"
  if [[ "$DMARC_POL" == reject || "$DMARC_POL" == quarantine ]]; then
    ok "DMARC $ORIG_DMARC (política: $DMARC_POL): $DMARC"
  else
    warn "DMARC $ORIG_DMARC, mas só monitora, não bloqueia (política: ${DMARC_POL:-não definida}): $DMARC"
  fi
fi

ATRAS_CF=0
for ip in $A; do
  if is_cf "$ip"; then ATRAS_CF=1; fi
done
[ $ATRAS_CF -eq 1 ] && ok "O site resolve para IPs da Cloudflare (proxy ativo)" || info "O site NÃO está atrás da Cloudflare (IP direto)"

# =============================================================================
secao "2. Resposta HTTP e redirecionamentos"
# =============================================================================
TODOS_HEADERS=$(curl -sk -L --max-time $TIMEOUT -A "$UA" -o /dev/null -D - "$URL" | tr -d '\r')
HEADERS=$(echo "$TODOS_HEADERS" | awk 'BEGIN{RS=""} {b=$0} END{print b}')
hdr() { echo "$HEADERS" | grep -i "^$1:" | head -1 | cut -d' ' -f2- ; }

echo "$TODOS_HEADERS" | grep -iE "^(HTTP/|location:)" | sed 's/^/    /'
STATUS=$(echo "$HEADERS" | head -1)
info "Status final: $STATUS"

# HTTP -> HTTPS (se a URL já é http, testa ela mesma, com a porta informada)
if [ "$ESQUEMA" = "http" ]; then URL_HTTP="$BASE/"; else URL_HTTP="http://$HOST/"; fi
HTTP_LOC=$(curl -s --max-time $TIMEOUT -A "$UA" -o /dev/null -w "%{http_code} %{redirect_url}" "$URL_HTTP")
if [[ "$HTTP_LOC" =~ ^30[1278]\ https:// ]]; then
  ok "HTTP redireciona para HTTPS ($HTTP_LOC)"
else
  bad "HTTP não redireciona para HTTPS (resposta: $HTTP_LOC)"
fi

# =============================================================================
secao "3. Servidor e tecnologias"
# =============================================================================
for h in server x-powered-by x-turbo-charged-by via x-generator x-aspnet-version x-aspnetmvc-version x-drupal-cache x-litespeed-cache x-cache cf-ray x-vercel-id x-served-by; do
  v=$(hdr "$h")
  [ -n "$v" ] && info "$h: $v"
done
[ -n "$(hdr x-powered-by)" ] && warn "X-Powered-By expõe a tecnologia/versão — considere remover"
if hdr server | grep -qE '[0-9]+\.[0-9]+'; then
  warn "O cabeçalho Server mostra versão ($(hdr server)) — considere esconder"
fi

# cookies
COOKIES=$(echo "$HEADERS" | grep -i "^set-cookie:" | cut -d' ' -f2- )
if [ -n "$COOKIES" ]; then
  echo "$COOKIES" | while read -r c; do
    nome=$(echo "$c" | cut -d= -f1)
    flags=""
    echo "$c" | grep -qi "secure"   || flags="$flags sem-Secure"
    echo "$c" | grep -qi "httponly" || flags="$flags sem-HttpOnly"
    echo "$c" | grep -qi "samesite" || flags="$flags sem-SameSite"
    if [ -n "$flags" ]; then warn "Cookie '$nome':$flags"; else ok "Cookie '$nome' com Secure/HttpOnly/SameSite"; fi
  done
  echo "$COOKIES" | grep -qi "PHPSESSID"        && info "Cookie indica PHP"
  echo "$COOKIES" | grep -qi "laravel_session"  && info "Cookie indica Laravel"
  echo "$COOKIES" | grep -qi "wordpress\|wp-"   && info "Cookie indica WordPress"
  echo "$COOKIES" | grep -qi "ASP.NET"          && info "Cookie indica ASP.NET"
  echo "$COOKIES" | grep -qi "connect.sid"      && info "Cookie indica Node.js/Express"
fi

# HTML
BODY=$(curl -sk -L --max-time $TIMEOUT -A "$UA" "$URL")
GEN=$(echo "$BODY" | grep -ioE '<meta[^>]+name="generator"[^>]*>' | head -1)
[ -n "$GEN" ] && info "Meta generator: $GEN"
echo "$BODY" | grep -qi "wp-content\|wp-includes" && info "HTML indica WordPress"
echo "$BODY" | grep -qi "/_next/"                 && info "HTML indica Next.js"
echo "$BODY" | grep -qi "data-reactroot\|react"   && info "HTML menciona React"
echo "$BODY" | grep -qi "ng-version"              && info "HTML indica Angular"
echo "$BODY" | grep -qi "__nuxt\|/_nuxt/"         && info "HTML indica Nuxt/Vue"
echo "$BODY" | grep -qi "elementor"               && info "HTML indica Elementor"
echo "$BODY" | grep -qi "shopify"                 && info "HTML indica Shopify"
echo "$BODY" | grep -qi "wix.com"                 && info "HTML indica Wix"

# rotas de login/admin no HTML e JS
ROTAS=$(echo "$BODY" | grep -ioE "[\"'/](login|admin|painel|dashboard|entrar|signin|wp-admin|administrator)[a-z0-9/_-]*" | tr -d "\"'" | sort -u | head -15)
for js in $(echo "$BODY" | grep -oE 'src="[^"]+\.js[^"]*"' | cut -d'"' -f2 | head -15); do
  case "$js" in
    http*) ;;
    //*)   js="https:$js" ;;
    *)     js="$BASE/${js#/}" ;;
  esac
  progresso "lendo $(basename "${js%%\?*}")"
  ROTAS="$ROTAS
$(curl -sk --max-time $TIMEOUT -A "$UA" "$js" | grep -ioE "[\"'/](login|admin|painel|dashboard|entrar|signin)[a-z0-9/_-]*" | tr -d "\"'" | sort -u | head -10)"
done
limpa_progresso
ROTAS=$(echo "$ROTAS" | grep -v '^$' | sort -u)
[ -n "$ROTAS" ] && warn "Possíveis rotas de login/admin visíveis no HTML/JS: $(echo $ROTAS)"

# =============================================================================
secao "4. Cabeçalhos de segurança"
# =============================================================================
checa_hdr() {
  local nome="$1" dica="$2" v
  v=$(hdr "$nome")
  if [ -n "$v" ]; then ok "$nome: $v"; else warn "Falta $nome — $dica"; fi
}
checa_hdr strict-transport-security "força HTTPS (HSTS)"
checa_hdr content-security-policy   "principal defesa contra XSS"
checa_hdr x-frame-options           "protege contra clickjacking"
checa_hdr x-content-type-options    "use: nosniff"
checa_hdr referrer-policy           "ex.: strict-origin-when-cross-origin"
checa_hdr permissions-policy        "ex.: camera=(), microphone=(), geolocation=()"

HSTS_AGE=$(hdr strict-transport-security | grep -oE 'max-age=[0-9]+' | cut -d= -f2)
if [ -n "$HSTS_AGE" ] && [ "$HSTS_AGE" -lt 31536000 ]; then
  info "HSTS max-age=$HSTS_AGE (< 1 ano). Recomendado: 31536000"
fi

# =============================================================================
secao "5. Certificado SSL/TLS"
# =============================================================================
if [ "$ESQUEMA" = "http" ]; then
  warn "URL informada em HTTP: testes de certificado/TLS ignorados"
else
  CERT=$(echo | timeout 10 openssl s_client -connect "$HOST:$PORTA" -servername "$HOST" 2>/dev/null | openssl x509 -noout -subject -issuer -enddate 2>/dev/null)
  if [ -n "$CERT" ]; then
    echo "$CERT" | sed 's/^/    /'
    FIM=$(echo "$CERT" | grep notAfter | cut -d= -f2)
    if [ -n "$FIM" ]; then
      DIAS=$(( ( $(date -d "$FIM" +%s) - $(date +%s) ) / 86400 ))
      if   [ $DIAS -lt 0 ];  then bad  "Certificado EXPIRADO há $(( -DIAS )) dias"
      elif [ $DIAS -lt 15 ]; then warn "Certificado expira em $DIAS dias"
      else ok "Certificado válido por mais $DIAS dias"; fi
    fi
  else
    warn "Não foi possível ler o certificado"
  fi

  for v in 1.0 1.1 1.2 1.3; do
    progresso "testando TLS $v"
    if curl -sk -o /dev/null --max-time 8 --tlsv$v --tls-max $v "$BASE/" 2>/dev/null; then
      limpa_progresso
      case $v in 1.0|1.1) bad "TLS $v aceito (versão antiga, deveria estar desativada)";; *) ok "TLS $v aceito";; esac
    else
      limpa_progresso
      case $v in 1.0|1.1) ok "TLS $v recusado (ou não suportado pelo seu OpenSSL local)";; *) info "TLS $v não aceito";; esac
    fi
  done
fi

# =============================================================================
secao "6. IP real (origem) exposto?"
# =============================================================================
if [ $ATRAS_CF -eq 0 ]; then
  info "O site não usa proxy da Cloudflare; o IP do servidor já é público: $(echo $A)"
else
  CANDIDATOS=""
  for sub in "" www mail webmail smtp pop imap ftp cpanel whm direct origin dev staging test api admin painel ns1 ns2; do
    nome="$DOMINIO"; [ -n "$sub" ] && nome="$sub.$DOMINIO"
    progresso "consultando $nome"
    for ip in $(dq A "$nome" | so_ips); do
      is_cf "$ip" || CANDIDATOS="$CANDIDATOS $ip|$nome"
    done
  done
  for mx in $(echo "$MX" | awk '{print $2}' | sed 's/\.$//'); do
    for ip in $(dq A "$mx" | so_ips); do
      is_cf "$ip" || CANDIDATOS="$CANDIDATOS $ip|MX:$mx"
    done
  done
  # SPF também costuma revelar IPs
  for ip in $(echo "$SPF" | grep -oE 'ip4:[0-9./]+' | cut -d: -f2 | cut -d/ -f1); do
    CANDIDATOS="$CANDIDATOS $ip|SPF"
  done

  limpa_progresso
  CANDIDATOS=$(echo "$CANDIDATOS" | tr ' ' '\n' | grep -v '^$' | sort -u)
  if [ -z "$CANDIDATOS" ]; then
    ok "Nenhum registro DNS comum aponta para IP fora da Cloudflare"
  else
    for c in $CANDIDATOS; do
      ip="${c%%|*}"; origem="${c#*|}"
      info "IP fora da Cloudflare: $ip  (de $origem)"
      progresso "testando se $ip responde ao site"
      R_HDR=$(curl -sk -o /dev/null -D - --max-time 8 --resolve "$HOST:$PORTA:$ip" "$BASE/" 2>/dev/null | tr -d '\r')
      R_ST=$(echo "$R_HDR" | head -1 | awk '{print $2}')
      R_SV=$(echo "$R_HDR" | grep -i '^server:' | head -1 | cut -d' ' -f2-)
      limpa_progresso
      if [[ "$R_ST" =~ ^[23] ]] && ! echo "$R_HDR" | grep -qi '^cf-ray:'; then
        bad "ORIGEM EXPOSTA: $ip responde ao site diretamente (HTTP $R_ST, server: ${R_SV:-?}) — a Cloudflare pode ser contornada"
      elif [ -n "$R_ST" ]; then
        warn "$ip respondeu HTTP $R_ST (server: ${R_SV:-?}) — verifique manualmente"
      else
        ok "$ip não serve o site (sem resposta/recusado)"
      fi
    done
  fi
fi

# =============================================================================
secao "7. Arquivos e caminhos públicos"
# =============================================================================
# referência de "página inexistente" (código e tamanho), para detectar soft 404
linha_base() {   # $1 = prefixo (ex.: "template/"), $2 = extensão (ex.: ".php")
  curl -sk -o /dev/null --max-time $TIMEOUT -A "$UA" -w "%{http_code} %{size_download}" \
       "$BASE/${1}nao-existe-$RANDOM$RANDOM$2"
}
# mesmo código da referência = inexistente; num soft 404 (200) tolera variação
# de tamanho (páginas de erro costumam repetir o caminho pedido)
igual_base() {   # $1 = resposta, $2 = referência
  local c="${1% *}" t="${1#* }" bc="${2% *}" bt="${2#* }" d
  [ "$c" != "$bc" ] && return 1
  [ "$bc" != 200 ] && return 0
  d=$(( t > bt ? t - bt : bt - t ))
  [ "$d" -le $(( bt / 10 + 64 )) ]
}

REF_OUTROS=$(linha_base "" "")
REF_PHP=$(linha_base "" ".php")
info "Página inexistente responde: HTTP ${REF_OUTROS% *} (${REF_OUTROS#* } bytes) — usado como referência"

declare -A TESTADOS   # evita testar o mesmo caminho duas vezes
testa() {
  local caminho="$1" nivel="$2" ref r cod tam
  [ -n "${TESTADOS[$caminho]:-}" ] && return
  TESTADOS[$caminho]=1
  if [[ "$caminho" == *.php ]]; then ref="$REF_PHP"; else ref="$REF_OUTROS"; fi
  progresso "testando /$caminho"
  r=$(curl -sk -o /dev/null --max-time $TIMEOUT -A "$UA" -w "%{http_code} %{size_download}" "$BASE/$caminho")
  cod="${r% *}"; tam="${r#* }"
  limpa_progresso
  igual_base "$r" "$ref" && return                     # igual à página inexistente
  case "$cod" in
    200) case "$nivel" in
           alto)  bad  "/$caminho  → HTTP 200 ($tam bytes) ACESSÍVEL";;
           medio) warn "/$caminho  → HTTP 200 ($tam bytes) exposto";;
           *)     info "/$caminho  → HTTP 200 ($tam bytes)";;
         esac ;;
    500) [[ "$caminho" == *.php ]] && warn "/$caminho  → HTTP 500 (o arquivo existe e o PHP é executado)";;
    401|403) info "/$caminho  → HTTP $cod (existe, mas bloqueado)";;
    301|302|307|308) info "/$caminho  → HTTP $cod (redireciona)";;
  esac
}

# informativos
for p in robots.txt sitemap.xml .well-known/security.txt humans.txt; do testa "$p" baixo; done
# login/admin comuns
for p in login admin administrator painel dashboard wp-login.php wp-admin/ user/login cpanel phpmyadmin/ adminer.php; do testa "$p" baixo; done
# sensíveis (não deveriam estar acessíveis)
for p in .git/HEAD .git/config .env .env.local .env.production .htaccess .htpasswd .DS_Store \
         config.php.bak wp-config.php.bak backup.zip backup.sql dump.sql database.sql site.zip www.zip \
         phpinfo.php info.php server-status server-info composer.json package.json .vscode/sftp.json \
         web.config error_log debug.log wp-content/debug.log xmlrpc.php \
         Dockerfile Dockerfilecopy docker-compose.yml docker-compose.yaml composer.lock composer.phar \
         package-lock.json yarn.lock .gitignore .gitlab-ci.yml .dockerignore vendor/autoload.php \
         vendor/composer/installed.json infra/.env; do
  testa "$p" alto
done

ROBOTS=$(curl -sk --max-time $TIMEOUT -A "$UA" "$BASE/robots.txt")
if echo "$ROBOTS" | grep -qi "^disallow"; then
  info "Caminhos citados no robots.txt:"
  echo "$ROBOTS" | grep -i "^disallow" | sed 's/^/      /'
fi

# listagem de diretórios
for d in uploads images img files assets wp-content/uploads backup static media; do
  progresso "verificando listagem em /$d/"
  if curl -sk --max-time $TIMEOUT -A "$UA" "$BASE/$d/" | grep -qi "<title>Index of"; then
    bad "Listagem de diretório ABERTA em /$d/"
  fi
done
limpa_progresso

# =============================================================================
secao "8. Diretórios de assets e bibliotecas de terceiros"
# =============================================================================
# Diretórios que a própria página referencia (src/href do mesmo site), 1 e 2 níveis
PREFIXOS=$(echo "$BODY" | grep -oiE "(src|href)=[\"'][^\"'#?]+" | sed -E "s/^(src|href)=[\"']//I" |
  while read -r ref; do
    case "$ref" in
      "$BASE"/*) ref="/${ref#"$BASE"/}" ;;
      http://*|https://*|//*|data:*|javascript:*|mailto:*) continue ;;
      /*) ;;
      *) ref="/$ref" ;;
    esac
    [[ "$ref" == *..* ]] && continue
    echo "$ref" | awk -F/ 'NF>=3 {print $2"/"} NF>=4 {print $2"/"$3"/"}'
  done | sort -u | head -"$MAX_PREFIXOS")

if [ -n "$PREFIXOS" ]; then
  info "Diretórios referenciados pela página: $(echo $PREFIXOS)"
else
  info "Nenhum diretório de assets referenciado pela página"
fi

# Controle de versão, CI e manifestos: revelam estrutura interna e versões
MANIFESTOS=".git/HEAD .git/config .env .gitignore .gitlab-ci.yml composer.json composer.lock
  package.json Dockerfile README.md CHANGELOG.md"
# Scripts de bibliotecas de terceiros que não deveriam executar em produção
# (upload anônimo, gerenciadores de arquivo, demos e exemplos)
TERCEIROS="server/php/index.php jquery_file_upload/server/php/index.php
  js/forms/jquery_file_upload/server/php/index.php
  file-manager/browse.php file-manager/upload.php kcfinder/browse.php kcfinder/upload.php
  filemanager/dialog.php elfinder/php/connector.minimal.php
  ckeditor/samples/ ckeditor/samples/old/sample_posteddata.php samples/old/sample_posteddata.php
  jqwidgets/demos/php/login.php jquery/jqwidgets/demos/php/login.php
  lib/datatables/server_side.php datatables/server_side.php media/unit_testing/controller.php
  phpinfo.php info.php test.php"

for pre in "" $PREFIXOS; do
  # cada diretório pode ter um 404 diferente (ex.: Apache x aplicação)
  REF_OUTROS=$(linha_base "$pre" "")
  REF_PHP=$(linha_base "$pre" ".php")
  if [ -n "$pre" ]; then
    for m in $MANIFESTOS; do
      case "$m" in .git/*|.env) testa "$pre$m" alto;; *) testa "$pre$m" medio;; esac
    done
  fi
  for t in $TERCEIROS; do testa "$pre$t" alto; done
done

limpa_progresso
echo
echo "${W}Concluído${N} em $(( $(date +%s) - T0 )) s. Itens ${R}[RISCO]${N} são prioridade; ${Y}[ATENÇÃO]${N} são melhorias recomendadas."
