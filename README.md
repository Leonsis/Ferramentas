# Ferramentas

Scripts que uso no dia a dia de trabalho para automatizar tarefas repetitivas de desenvolvimento e manutenção de sites. Cada pasta é uma ferramenta independente, com README próprio.

## Ferramentas

| Ferramenta | Linguagem | O que faz |
|------------|-----------|-----------|
| [Baixador de Imagens](copia_img/README.md) | PHP | Baixa as imagens das tags `<img>` de uma página web |
| [EditDOMPHP](EditDOMPHP/README.md) | PHP | Adiciona as classes `sec` e `con` aos elementos de um arquivo HTML |
| [VerificadorCSS](verificadorcss/README.md) | Python | Junta em um único arquivo o CSS das tags `<style>` e de um CSS externo |
| [Conversor de Extensões](conversor-de-extenção/README.md) | Python | Troca a extensão de vários arquivos de uma vez |
| [Verificador de Domínios](verificador_dominios/README.md) | Python | Lista os domínios hospedados em um diretório e o IP de cada um |
| [ZipDeploy](ZipDeploy/README.md) | Python | Cria um arquivo ZIP para cada site de uma lista de domínios |
| [Info Servidor](Info_server/readme.md) | Bash | Coleta informações públicas de um site e aponta problemas de configuração e segurança |

## Como começar

```bash
git clone https://github.com/Leonsis/Ferramentas.git
cd Ferramentas
```

Depois, entre na pasta da ferramenta e siga o README dela.

### Requisitos por ferramenta

| Ferramenta | Requisitos |
|------------|------------|
| Baixador de Imagens | PHP com as extensões `curl` e `dom` |
| EditDOMPHP | PHP com a extensão `dom` |
| VerificadorCSS | Python 3 e `beautifulsoup4` |
| Conversor de Extensões | Python 3.6+ |
| Verificador de Domínios | Python 3.6+ |
| ZipDeploy | Python 3.6+ e o comando `zip` |
| Info Servidor | Bash, `curl`, `dig`, `openssl` e `python3` |

## Cuidados

- **EditDOMPHP** e **Conversor de Extensões** alteram os arquivos originais. Faça uma cópia antes.
- **ZipDeploy** gera arquivos com código-fonte e senhas dos sites. Mantenha a pasta de destino fora da área pública.
- **Info Servidor** só deve ser usado em sites seus ou com autorização para testar.

## Como contribuir

O padrão de branches e commits está em [Fluxo de Trabalho do Projeto](fluxo-de-trabalho-do-projeto.md). Em resumo: crie uma branch a partir da `main` (`add-`, `change-` ou `fix-`) e não faça merge na `main` diretamente.
