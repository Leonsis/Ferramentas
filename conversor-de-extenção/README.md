# Conversor de Extensões de Arquivos

Script Python que troca a extensão de vários arquivos de uma vez. Pode ser usado respondendo a perguntas no terminal ou por linha de comando.

> ⚠️ **O script só renomeia; ele não converte o conteúdo.** Trocar `.docx` por `.pdf` ou `.jpg` por `.png` não gera um PDF ou PNG de verdade. Use-o quando o conteúdo já serve para a nova extensão (ex.: `.txt` → `.md`, `.html` → `.php`).

## Requisitos

- Python 3.6 ou superior, sem bibliotecas externas
- Permissão de escrita na pasta dos arquivos

## Como usar

### Modo interativo

Execute sem parâmetros e responda às perguntas:

```bash
cd conversor-de-extenção
python3 convercor-extencao.py
```

O script pede a extensão atual, a nova extensão, o diretório (Enter usa o atual) e se deve incluir as subpastas.

### Linha de comando

Simular antes, sem alterar nada:

```bash
python3 convercor-extencao.py -a .txt -n .md -d ./notas --dry-run
```

Renomear, incluindo as subpastas:

```bash
python3 convercor-extencao.py -a .txt -n .md -d ./notas -r
```

| Parâmetro | Descrição | Obrigatório |
|-----------|-----------|-------------|
| `-a`, `--atual` | Extensão atual, com ou sem ponto | Sim |
| `-n`, `--nova` | Nova extensão, com ou sem ponto | Sim |
| `-d`, `--diretorio` | Pasta a processar (padrão: pasta atual) | Não |
| `-r`, `--recursivo` | Inclui as subpastas | Não |
| `--dry-run` | Mostra o que seria feito, sem renomear | Não |
| `-h`, `--help` | Mostra a ajuda | Não |

Nos dois modos, o script lista os arquivos e só renomeia após a confirmação (`sim`, `s`, `yes` ou `y`). Para usar em automações, envie a resposta pela entrada padrão:

```bash
echo sim | python3 convercor-extencao.py -a .txt -n .md -d ./notas
```

### Exemplo de saída

```
Buscando arquivos com extensão '.txt' em './notas'...

Encontrados 2 arquivo(s):
  - ./notas/compras.txt
  - ./notas/ideias.txt

Deseja renomear todos os arquivos de '.txt' para '.md'?
Digite 'sim' para confirmar: sim

Renomeando arquivos...
✓ ./notas/compras.txt
✓ ./notas/ideias.txt

=== Relatório Final ===
Arquivos renomeados com sucesso: 2
Falhas: 0
Total processado: 2
```

## Comportamento

- **Não sobrescreve:** se já existir um arquivo com o novo nome, ele é pulado e contado como falha.
- **Diferencia maiúsculas de minúsculas:** `.txt` não encontra `FOTO.TXT`.
- **Extensões compostas:** só a última parte é trocada. De `.tar.gz` para `.zip`, `a.tar.gz` vira `a.tar.zip`.
- **Não há desfazer:** faça uma cópia antes de processar muitos arquivos.
- No `--dry-run`, o relatório final conta os arquivos como renomeados, mas nada é alterado. Conflitos de nome também não são detectados na simulação.

## Problemas comuns

| Mensagem | Solução |
|----------|---------|
| `Nenhum arquivo encontrado com a extensão especificada.` | Confira a pasta, as maiúsculas da extensão e se precisa do `-r` |
| `Aviso: O arquivo '...' já existe. Pulando...` | Renomeie ou mova o arquivo em conflito |
| `Erro: O diretório '...' não existe!` | Confira o caminho informado |
| `Erro: Sem permissão para acessar o diretório '...'` | Ajuste as permissões da pasta |

## Licença

Domínio público.
