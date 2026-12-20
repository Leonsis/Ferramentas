# VerificadorCSS

Dois scripts Python que reúnem em um único arquivo (`home.css`) o CSS espalhado em uma página: primeiro o das tags `<style>`, depois o de um arquivo externo.

> A identificação de estilos duplicados, objetivo final do projeto, **ainda não foi implementada**. Por enquanto, os scripts apenas juntam o CSS.

## Requisitos

- Python 3
- [Beautiful Soup](https://www.crummy.com/software/BeautifulSoup/bs4/doc/)

```bash
pip install beautifulsoup4
```

Se o sistema bloquear o `pip` (erro `externally-managed-environment`, comum no Ubuntu e Debian), instale com `sudo apt install python3-bs4`.

## Como usar

Os scripts usam nomes de arquivo fixos e devem ser executados dentro da pasta `verificadorcss`.

1. Coloque na pasta os arquivos de entrada, substituindo os de exemplo:
   - `index.html`: página com as tags `<style>`
   - `style.css`: CSS externo

2. Extraia o CSS das tags `<style>`:

   ```bash
   python3 tool.py
   ```

   O `home.css` é **recriado** a cada execução.

3. Acrescente o CSS externo:

   ```bash
   python3 tool2.py
   ```

   O conteúdo de `style.css` é adicionado ao **final** do `home.css`. O terminal mostra o `style.css` e o `home.css` antes e depois.

> Execute na ordem e uma vez cada. Rodar o `tool2.py` de novo acrescenta o `style.css` outra vez. Para recomeçar, execute o `tool.py`.

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `tool.py` | Extrai o CSS das tags `<style>` do `index.html` para o `home.css` |
| `tool2.py` | Acrescenta o `style.css` ao final do `home.css` |
| `index.html` | Entrada: página HTML (exemplo incluído) |
| `style.css` | Entrada: CSS externo (exemplo incluído) |
| `home.css` | Saída: CSS combinado |

## Observações

- Estilos no atributo `style="..."` e arquivos ligados por `<link>` não são extraídos.
- O `tool.py` termina com a mensagem `Estilos combinados foram salvos em 'combined_styles.css'`, mas o arquivo gerado é o `home.css`.
- Para usar outros nomes de arquivo, edite `nomeFile` em `tool.py`, `nameFile` em `tool2.py` e os nomes de entrada nas chamadas `open(...)`.

## Próximos passos

- Identificar e listar regras duplicadas no CSS combinado
- Receber os nomes dos arquivos por parâmetro
- Criar uma interface para visualizar e remover as duplicidades
