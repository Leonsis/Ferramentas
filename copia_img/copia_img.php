<?php
    echo "Informe a URL do site do qual você deseja baixar as imagens: ";
    $siteUrl = trim(fgets(STDIN));
    
    $destino = __DIR__ . "/imagens";
    if (!is_dir($destino)) {
        mkdir($destino, 0777, true);
    }

    function getAbsoluteUrl($src, $baseUrl) {
        $src = trim($src);

        // Se já tiver protocolo (http:, https:, data:), retorna como está
        if (preg_match('#^[a-z][a-z0-9+.-]*:#i', $src)) {
            return $src;
        }

        $parsedUrl = parse_url($baseUrl);

        // URL sem protocolo (//cdn.site.com/a.png): usa o mesmo da página
        if (strpos($src, '//') === 0) {
            return $parsedUrl['scheme'] . ':' . $src;
        }

        $raiz = $parsedUrl['scheme'] . "://" . $parsedUrl['host'];
        if (isset($parsedUrl['port'])) {
            $raiz .= ':' . $parsedUrl['port'];
        }

        // Caminho a partir da raiz do site (/img/a.png)
        if (strpos($src, '/') === 0) {
            return $raiz . $src;
        }

        // Caminho relativo à pasta da página (sem o arquivo HTML)
        $path = $parsedUrl['path'] ?? '/';
        $pasta = substr($path, 0, strrpos($path, '/') + 1);

        return $raiz . $pasta . $src;
    }

    function baixarImagem($url, $destino) {
        $ch = curl_init($url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
        curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
        curl_setopt($ch, CURLOPT_USERAGENT, "Mozilla/5.0 (Windows NT 10.0; Win64; x64)");
        $imagem = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);

        if ($httpCode === 200 && $imagem) {
            file_put_contents($destino, $imagem);
            return true;
        }
        return false;
    }

    function baixarImagens($url, $destino) {
        // Carregar o HTML do site
        $html = file_get_contents($url);
        $dom = new DOMDocument();
        @$dom->loadHTML($html);

        $images = $dom->getElementsByTagName('img');

        foreach ($images as $img) {
            $src = $img->getAttribute('src');
            $imageUrl = getAbsoluteUrl($src, $url);
            $fileName = basename(parse_url($imageUrl, PHP_URL_PATH));
            $filePath = $destino . '/' . $fileName;

            if (baixarImagem($imageUrl, $filePath)) {
                echo "Imagem baixada: $fileName\n";
            } else {
                echo "Falha ao baixar: $imageUrl\n";
            }
        }
    }

    baixarImagens($siteUrl, $destino);
    echo "Processo concluído.";
?>
