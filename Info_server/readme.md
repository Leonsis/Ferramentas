# info_servidor.sh

Script em Bash que coleta informações públicas de um site/servidor a partir da URL e aponta problemas de configuração e segurança.

> ⚠️ **Use apenas em sites que são seus ou que você tem autorização por escrito para testar.** Varrer sistemas de terceiros sem permissão pode ser crime (no Brasil, Lei 12.737/2012).

---

## O que o script verifica

| # | Seção | O que analisa |
|---|-------|---------------|
| 1 | **DNS** | IPs (A/AAAA), servidores DNS (NS), e-mail (MX), SPF e DMARC, e se o site está atrás da Cloudflare |
| 2 | **HTTP** | Cadeia de redirecionamentos e se HTTP redireciona para HTTPS |
| 3 | **Servidor e tecnologias** | Cabeçalhos `Server`/`X-Powered-By`, flags dos cookies (Secure, HttpOnly, SameSite), tecnologias básicas e rotas de login/admin visíveis no HTML e nos arquivos JS |
| 4 | **Cabeçalhos de segurança** | HSTS, CSP, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy |
| 5 | **SSL/TLS** | Emissor e validade do certificado, versões de TLS aceitas |
| 6 | **Origem exposta** | Procura o IP real do servidor (subdomínios, MX, SPF) e testa se ele responde ao site diretamente, sem passar pela Cloudflare. Só se aplica a sites atrás da Cloudflare |
| 7 | **Arquivos públicos** | `robots.txt`, páginas de login, arquivos sensíveis (`.env`, `.git`, backups, `phpinfo`...) e listagem de diretórios |

Cada resultado é marcado como:

- **`[OK]`**: configuração correta
- **`[i]`**: informação
- **`[ATENÇÃO]`**: melhoria recomendada
- **`[RISCO]`**: problema que deve ser corrigido com prioridade

---

## Requisitos

- **Sistema:** Linux, WSL (Windows) ou macOS
- **Bash** 4 ou superior
- **Pacotes:**

| Comando | Para que serve | Pacote (Ubuntu/Debian) |
|---------|----------------|------------------------|
| `curl` | Requisições HTTP | `curl` |
| `dig` | Consultas DNS | `dnsutils` |
| `openssl` | Leitura do certificado SSL | `openssl` |
| `python3` | Verificar se um IP pertence à Cloudflare | `python3` |
| `timeout`, `date`, `awk`, `sed`, `grep` | Utilitários | já vêm instalados |

### Instalação dos requisitos

**Ubuntu / Debian / WSL:**
```bash
sudo apt update
sudo apt install curl dnsutils openssl python3
```

**Fedora / RHEL:**
```bash
sudo dnf install curl bind-utils openssl python3
```

**macOS (Homebrew):**
```bash
brew install bind openssl python coreutils
```
> No macOS o comando `date -d` não existe; a verificação de dias até a expiração do certificado pode falhar. As demais funcionam.

---

## Como executar

1. **Entre na pasta do script** (a partir da raiz do projeto):
   ```bash
   cd Info_server
   ```
   No WSL, se você salvou pelo Windows (ex.: em Downloads):
   ```bash
   cd /mnt/c/Users/SEU_USUARIO/Downloads
   ```

2. **Se o arquivo veio do Windows, corrija as quebras de linha** (só uma vez):
   ```bash
   sed -i 's/\r$//' info_servidor.sh
   ```

3. **Dê permissão de execução** (só uma vez):
   ```bash
   chmod +x info_servidor.sh
   ```

4. **Execute informando a URL:**
   ```bash
   ./info_servidor.sh https://www.seusite.com.br
   ```
   Também aceita sem `https://`:
   ```bash
   ./info_servidor.sh www.seusite.com.br
   ```
   Se executar com `sh info_servidor.sh ...`, o script se reinicia sozinho com bash.

### Salvar o relatório em arquivo

Mostrando na tela e salvando ao mesmo tempo:
```bash
./info_servidor.sh https://www.seusite.com.br | tee relatorio.txt
```

Sem as cores (arquivo mais limpo):
```bash
./info_servidor.sh https://www.seusite.com.br > relatorio.txt
```

### Modo diagnóstico

Mostra cada comando executado (útil se algo der errado):
```bash
DEBUG=1 ./info_servidor.sh https://www.seusite.com.br 2>&1 | tail -30
```

---

## Durante a execução

- Uma linha **`[...]`** no rodapé mostra o que está sendo testado no momento (ex.: `[...] testando /.env`). Ela some quando o teste termina.
- **Limites de tempo**, para o script nunca ficar parado:
  - consulta DNS: 2 s, 1 tentativa
  - conexão: 5 s
  - requisição completa: 10 s (8 s nos testes de TLS e de IP de origem)
- Se o DNS do sistema não responder (comum no WSL), o script avisa e passa a usar o DNS **1.1.1.1** automaticamente.
- No final aparece o **tempo total**. Normalmente leva de 20 s a 2 min.
- `Ctrl+C` interrompe a qualquer momento.

---

## Problemas comuns

| Erro | Causa / Solução |
|------|-----------------|
| `[[: not found`, `$Alvo:$`, `Host: https` | Versão antiga do script executada com `sh`. Atualize o script ou use `./info_servidor.sh URL` |
| `Permission denied` | Rode `chmod +x info_servidor.sh` |
| `bad interpreter: /bin/bash^M` | Quebras de linha do Windows. Rode `sed -i 's/\r$//' info_servidor.sh` |
| `Falta o comando 'dig'` | `sudo apt install dnsutils` |
| `Falta o comando 'python3'` | `sudo apt install python3` |
| Script parece travado | Olhe a linha `[...]` no rodapé. Se ela não mudar por mais de 15 s, rode em modo diagnóstico (`DEBUG=1`) e veja o último comando |
| Muitos resultados `403` ou páginas de CAPTCHA | O WAF (ex.: Cloudflare) está bloqueando as requisições. Libere temporariamente seu IP no painel do WAF durante o teste |
| `TLS 1.0 recusado` em todos os sites | Pode ser limitação do OpenSSL local (o Ubuntu desativa TLS antigo). Para teste completo de TLS use o [testssl.sh](https://github.com/drwetter/testssl.sh) |

---

## Observações

- O script faz em torno de **60 a 80 requisições** ao site, conforme a quantidade de arquivos JS da página. É leve, mas pode aparecer nos logs do servidor e acionar regras do WAF.
- Para evitar falsos positivos, ele compara cada resposta com a de uma página inexistente (detecção de *soft 404*).
- As seções 5 a 7 testam sempre o domínio em HTTPS na porta 443; caminho e porta informados na URL são ignorados nelas.
- Ele **não explora** vulnerabilidades: só lê o que já está publicamente acessível.
- Ferramentas complementares: `nmap`, `nikto`, `nuclei`, `ffuf`, `wpscan` (WordPress), `testssl.sh` e `OWASP ZAP`.
