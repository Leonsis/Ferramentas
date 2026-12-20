# Baixador de Imagens

Script PHP que baixa as imagens de uma página web. Ele pede a URL no terminal, procura as tags `<img>` no HTML e salva os arquivos na pasta `imagens`.

## Requisitos

- PHP 7.4 ou superior, com as extensões `curl` e `dom`
- `allow_url_fopen` ativado no `php.ini` (usado para ler o HTML da página)

Para conferir as extensões:

```bash
php -m | grep -iE 'curl|dom'
```

No Ubuntu/Debian:

```bash
sudo apt install php-cli php-curl php-xml
```

## Como usar

1. Entre na pasta e execute o script:

   ```bash
   cd copia_img
   php copia_img.php
   ```

2. Informe a URL completa, com `http://` ou `https://`:

   ```
   Informe a URL do site do qual você deseja baixar as imagens: https://www.exemplo.com.br/index.html
   ```

As imagens são salvas em `copia_img/imagens`. A pasta é criada automaticamente se não existir.

> O repositório já traz imagens de um uso anterior nessa pasta. Esvazie-a antes de baixar outro site, para não misturar os arquivos.

### Exemplo de saída

```
Imagem baixada: logo.png
Imagem baixada: banner.jpg
Falha ao baixar: https://www.exemplo.com.br/icone.svg
Processo concluído.
```

## Como funciona

| Função | Papel |
|--------|-------|
| `getAbsoluteUrl($src, $baseUrl)` | Transforma o endereço relativo da imagem em URL absoluta |
| `baixarImagem($url, $destino)` | Baixa um arquivo com cURL, seguindo redirecionamentos e enviando um User-Agent de navegador |
| `baixarImagens($url, $destino)` | Lê o HTML, percorre as tags `<img>` e baixa cada imagem |

## Limitações

- Lê apenas o atributo `src` das tags `<img>`. Não baixa imagens de fundo do CSS, `srcset`, `<picture>` nem imagens carregadas por JavaScript ou *lazy load* (`data-src`).
- Caminhos que começam com `/` são resolvidos a partir da pasta da página, e não da raiz do site. Em `https://site.com/demo/home.html`, `/img/a.png` vira `https://site.com/demo/img/a.png` e o download pode falhar.
- URLs sem protocolo (`//cdn.site.com/a.png`) não são resolvidas corretamente.
- Imagens com o mesmo nome em pastas diferentes se sobrescrevem.
- A verificação do certificado SSL está desativada (`CURLOPT_SSL_VERIFYPEER = false`).

## Problemas comuns

| Problema | O que verificar |
|----------|-----------------|
| `Falha ao baixar` | Abra a URL exibida no navegador. Se ela estiver errada, veja as limitações de caminho acima |
| Nenhuma imagem baixada | A página pode montar as imagens por JavaScript, ou a URL foi informada sem `https://` |
| `Permission denied` | Permissão de escrita na pasta do script |
| `Call to undefined function curl_init()` | Extensão `curl` do PHP não instalada |
| `Class "DOMDocument" not found` | Extensão `dom` não instalada (pacote `php-xml`) |

## Licença

MIT.
