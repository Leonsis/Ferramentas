# ZipDeploy

Script Python que cria um arquivo ZIP para cada site de uma lista de domínios. Serve para backup, migração de servidor ou preparação de deploy.

> ⚠️ **O ZIP é salvo dentro da pasta do próprio site.** Se essa pasta for servida pela web, qualquer pessoa pode baixá-lo (ex.: `https://exemplo.com.br/exemplo.zip`), com código-fonte, senhas e configurações. Mova ou apague os arquivos logo depois de gerá-los.

## Requisitos

- Python 3.6 ou superior, sem bibliotecas externas
- Comando `zip`
- Permissão de leitura e escrita nas pastas dos sites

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

2. Se os sites não estiverem em `/var/www`, altere também o caminho base:

   ```python
   base_path = "/var/www"
   ```

3. Execute:

   ```bash
   cd ZipDeploy
   python3 ZipDeploy.py
   ```

Para também salvar o log em arquivo:

```bash
python3 ZipDeploy.py 2>&1 | tee zipdeploy.log
```

## Resultado

Para cada domínio, o script compacta todo o conteúdo da pasta, exceto o próprio ZIP. O nome do arquivo é a parte do domínio antes do primeiro ponto:

```
/var/www/exemplo.com.br/exemplo.zip
/var/www/loja.exemplo.com.br/loja.zip
```

### Mensagens

A saída do comando `zip`, com a lista de arquivos, aparece junto com estas mensagens:

| Mensagem | Significado |
|----------|-------------|
| `[ZIPANDO]` | Começou a processar o domínio |
| `[OK]` | ZIP criado |
| `[AVISO]` | Pasta não encontrada; passa para o próximo |
| `[ERRO]` | O comando `zip` falhou; passa para o próximo |

## Execução automática (cron)

Todos os dias às 2h:

```bash
0 2 * * * cd /caminho/para/ZipDeploy && python3 ZipDeploy.py >> /var/log/zipdeploy.log 2>&1
```

Antes de agendar, garanta que os ZIPs não fiquem acessíveis pela web.

## Limitações

- **Arquivos apagados continuam no ZIP:** se o ZIP já existir, ele é atualizado, e não recriado. Para um backup fiel, apague o ZIP antigo antes de executar.
- **Sem histórico:** cada site tem um único ZIP, sem data no nome.
- **Bancos de dados não são incluídos**, apenas os arquivos da pasta.
- Se o comando `zip` não estiver instalado, o script para com `FileNotFoundError` no primeiro site encontrado.
- Os arquivos não são criptografados.

## Licença

Uso livre para fins comerciais e pessoais.
