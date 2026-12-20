# Verificador de Domínios

Script Python que lista os sites hospedados em um diretório e mostra para qual IP cada domínio aponta. Útil para descobrir quais sites de um servidor ainda apontam para ele.

## Como funciona

1. Lista as subpastas de um diretório (por padrão `/var/www`), tratando o nome de cada uma como um domínio.
2. Confere se o nome tem formato de domínio válido.
3. Consulta o IP (IPv4) no DNS e mostra o resultado.

## Requisitos

- Python 3.6 ou superior, sem bibliotecas externas
- Acesso à internet ou a um servidor DNS
- Permissão de leitura no diretório

## Como usar

1. Se os sites não estiverem em `/var/www`, altere a variável `CAMINHO` no início de `verifica_dominio.py`:

   ```python
   CAMINHO = '/var/www'
   ```

2. Execute:

   ```bash
   cd verificador_dominios
   python3 verifica_dominio.py
   ```

Para salvar o resultado em arquivo:

```bash
python3 verifica_dominio.py > dominios.txt
```

### Exemplo de saída

```
exemplo.com - 192.0.2.10
html - Nome inválido
outrodominio.com - Não resolvido
```

| Resultado | Significado |
|-----------|-------------|
| Endereço IP | O domínio aponta para esse IP |
| `Nome inválido` | O nome da pasta não tem formato de domínio |
| `Não resolvido` | O DNS não retornou um IP para o domínio |

## Observações

- O script não compara o IP com o do servidor; essa conferência é manual.
- Se o site usa um proxy como a Cloudflare, o IP exibido é o do proxy, e não o do servidor.
- Se o diretório de `CAMINHO` não existir, o script termina com `FileNotFoundError`.
- As consultas são feitas uma por vez, então listas grandes podem demorar.
