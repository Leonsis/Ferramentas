# EditDOMPHP

Script PHP que prepara um arquivo HTML para ser integrado ao sistema da empresa. Ele adiciona a classe `sec` às seções da página e a classe `con` aos elementos de conteúdo, preservando as classes que já existem.

## Requisitos

- PHP 7.4 ou superior, com a extensão `dom` (pacote `php-xml` no Ubuntu/Debian)
- Permissão de escrita no `arquivo.html`

## Como usar

1. Cole o HTML da página em `arquivo.html`, na mesma pasta do script. **Guarde uma cópia do original**, porque o arquivo é sobrescrito.

2. Execute:

   ```bash
   cd EditDOMPHP
   php editSecCon.php
   ```

3. O resultado fica no próprio `arquivo.html`:

   ```
   Arquivo arquivo.html atualizado com sucesso.
   ```

Se o arquivo não existir ou estiver vazio, o script avisa e termina sem alterar nada.

> **Execute apenas uma vez por arquivo.** Uma segunda execução repete as classes (`con con`).

## Regras aplicadas

### Classe `sec`

- Vai para cada `<section>` filha direta do `<body>`.
- Se não houver nenhuma `<section>` a marcar, vai para as `<div>` filhas diretas do `<body>`.

### Classe `con`

| Elemento | Quando recebe `con` |
|----------|---------------------|
| `<h4>`, `<img>`, `<strong>`, `<textarea>`, `<a>`, `<x>` | Sempre |
| `<h1>`, `<h2>`, `<h3>`, `<h5>`, `<h6>`, `<p>`, `<li>`, `<span>`, `<button>`, `<label>` | Só quando não contêm outros elementos de conteúdo (links, títulos, imagens, `<strong>` etc.) |

### Tag `<x>`

O texto solto é colocado dentro de uma tag `<x>`, que também recebe `con`, nestes casos:

- `<div>` com texto direto e sem outros elementos de conteúdo;
- `<li>`, `<h1>`, `<h2>`, `<span>`, `<a>` e `<p>` em que o texto divide espaço com um ícone `<i>`;
- `<h1>` e `<h2>` em que o texto divide espaço com um `<span>`.

### Exemplo

Antes:

```html
<section class="banner">
  <h1>Título</h1>
  <a href="#"><i class="icone"></i> Saiba mais</a>
  <div>Texto solto</div>
</section>
```

Depois (espaçamento simplificado):

```html
<section class="banner sec">
  <h1 class="con">Título</h1>
  <a href="#" class="con"><i class="icone"></i><x class="con"> Saiba mais</x></a>
  <div><x class="con">Texto solto</x></div>
</section>
```

## Cuidados

- **Acentuação:** coloque `<meta charset="utf-8">` como primeira tag do `<head>`, antes do `<title>`. Sem isso, os acentos podem ser corrompidos.
- **Texto solto em `<div>`:** ao criar a tag `<x>`, o script mantém só o texto. Elementos internos como `<i>`, `<br>`, `<button>` ou `<input>` são perdidos quando a `<div>` começa com texto e não tem outros elementos de conteúdo. Revise o resultado.
- O HTML é regravado pelo `DOMDocument`, que pode corrigir marcação inválida e converter caracteres.

## Personalização

As regras são consultas XPath em `editSecCon.php`. Para mudar quais elementos recebem cada classe, edite a consulta do elemento correspondente. A lista dos que sempre recebem `con` está no final do arquivo, na variável `$tags`.

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `editSecCon.php` | Script principal |
| `arquivo.html` | HTML de entrada e de saída |
| `organiza.html` | Arquivo vazio, não usado pelo script |
