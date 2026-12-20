# ZipDeploy

Script Python que cria um arquivo ZIP para cada site de uma lista de domínios. Serve para backup, migração de servidor ou preparação de deploy.

> ⚠️ **Os ZIPs contêm código-fonte, senhas e configurações.** Eles são salvos em `/var/backups/zipdeploy`, fora da pasta dos sites. Versões anteriores salvavam dentro da pasta de cada site, onde podiam ser baixados por qualquer pessoa: se o script avisar que encontrou um ZIP lá, confira e apague.

## Requisitos

- Python 3.6 ou superior, sem bibliotecas externas
- Comando `zip`
- Permissão de leitura nas pastas dos sites e de escrita na pasta de destino (a padrão normalmente exige `sudo`)

| Sistema | Instalação do `zip` |
|---------|---------------------|
| Ubuntu/Debian | `sudo apt install zip` |
| Fedora/RHEL | `sudo dnf install zip` |
| macOS | `brew install zip` |

## Como usar

1. Em `ZipDeploy.py`, ajuste a lista de domínios. Cada item deve ser igual ao nome da pasta do site:

   ```python
   dominios = [
       "exemplo.com.br",
       "outrosite.com",
   ]
   ```

2. Se precisar, altere a pasta dos sites e a de destino:

   ```python
   base_path = "/var/www"
   destino = "/var/backups/zipdeploy"
   ```

   O destino é criado automaticamente, com acesso restrito ao usuário que executa. O script não aceita um destino dentro de `base_path`.

3. Execute:

   ```bash
   cd ZipDeploy
   sudo python3 ZipDeploy.py
   ```

Para também salvar o log em arquivo:

```bash
sudo python3 ZipDeploy.py 2>&1 | tee zipdeploy.log
```

## Resultado

Para cada domínio, o script compacta todo o conteúdo da pasta, exceto o ZIP deixado por versões anteriores (ex.: `exemplo.zip`). O arquivo recebe o nome completo do domínio:

```
/var/backups/zipdeploy/exemplo.com.br.zip
/var/backups/zipdeploy/loja.exemplo.com.br.zip
```

A cada execução o ZIP é criado do zero e só substitui o anterior se der certo.

### Mensagens

A saída do comando `zip`, com a lista de arquivos, aparece junto com estas mensagens:

| Mensagem | Significado |
|----------|-------------|
| `[ZIPANDO]` | Começou a processar o domínio |
| `[OK]` | ZIP criado |
| `[AVISO]` | Pasta não encontrada (passa para o próximo) ou ZIP antigo encontrado na pasta do site |
| `[ERRO]` | Falha ao zipar um domínio (passa para o próximo) ou problema de configuração, como `zip` não instalado ou destino sem permissão (encerra o script) |

## Execução automática (cron)

Todos os dias às 2h, no cron do root (`sudo crontab -e`):

```bash
0 2 * * * cd /caminho/para/ZipDeploy && python3 ZipDeploy.py >> /var/log/zipdeploy.log 2>&1
```

## Limitações

- **Sem histórico:** cada site tem um único ZIP, sem data no nome.
- **Bancos de dados não são incluídos**, apenas os arquivos da pasta.
- Os arquivos não são criptografados.

## Licença

Uso livre para fins comerciais e pessoais.
