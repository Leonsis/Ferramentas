<?php
	/* 
 		Script para Ajudar na linkagem do site, ajuda a colocar sec e con nas class corretas.
   		Para identificar quais vão ser a seções e os conteudos de cada seção.
 	*/
	$index = __DIR__ . '/arquivo.html';
	$content = file_get_contents($index);
	
	if($content == false){
		echo "O arquivo.html não possui conteudo ou não foi encontrado.\n";
		die();
	}

	// Adiciona a classe preservando as existentes, sem repetir se ela já estiver presente
	function adicionarClasse($classes, $nova) {
		$lista = preg_split('/\s+/', $classes, -1, PREG_SPLIT_NO_EMPTY);
		if (in_array($nova, $lista, true)) {
			return $classes;
		}
		return trim($classes . ' ' . $nova);
	}

	// Manipulando o arquivo
	libxml_use_internal_errors(true); // Ignorar erros de HTML malformado
	$dom = new DOMDocument();
	@$dom->loadHTML($content);
	$xpath = new DOMXpath($dom);

	$sections = $xpath->query('/html/body/section');
	if($sections->length > 0) {
		foreach ($sections as $sectionNoSec) {
			if($sectionNoSec instanceof DOMElement) {
				$existingClass = $sectionNoSec->getAttribute('class');
				$newClass = adicionarClasse($existingClass, 'sec');
				$sectionNoSec->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}        
	} else {
		$divsNoSec = $xpath->query('/html/body/div[not(@class="sec")]');
        if($divsNoSec->length > 0) {
			foreach($divsNoSec as $divNoSec) {
				if($divNoSec instanceof DOMElement) {
					$existingClass = $divNoSec->getAttribute('class');
					$newClass = adicionarClasse($existingClass, 'sec');
					$divNoSec->setAttribute('class', $newClass);
				} else {
					echo "Elemento encontrado não é um DOMElement.\n";
				}
			}
		}
	}
    
    /*
        Condição para adicionar a tag x somante quando a tag div tiver conteudo dentro dela.
        Caso a tag div não tenha nada a tag x não será colocada.
    */
    $divs = $xpath->query('.//div[not(.//p | .//a | .//h1 | .//h2 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x | .//span | .//li) and  normalize-space(text())]');
    if($divs->length > 0) {
        foreach ($divs as $div) {
			if ($div instanceof DOMElement) {
				// Encapsula só os textos diretos, mantendo os demais elementos da div (i, br, button...)
				foreach (iterator_to_array($div->childNodes) as $child) {
					if ($child instanceof DOMText && trim($child->nodeValue) !== '') {
						$newElement = $dom->createElement('x', htmlspecialchars($child->nodeValue));
						$div->replaceChild($newElement, $child);
					}
				}
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
        }
    }

  	// Encontrar as tags específicas dentro de cada <section>
	$lis = $xpath->query('.//li[not(.//p | .//a | .//h1 | .//h2 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x | .//span)]');
	if ($lis->length > 0) {
		foreach ($lis as $li) {
			// Verifica se o texto não é vazio
			if (trim($li->textContent) !== '') {
				$hasSpecialTags = $xpath->query('.//i | .//img', $li)->length > 0;

				if ($hasSpecialTags) {
					// Caso tenha <i> ou <img>, encapsula o texto em um <x>
					foreach ($li->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;  // Pegar o texto original
							$child->nodeValue = '';     // Limpar o texto no nó atual

							// Criar o novo elemento <x> com o texto original
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$li->insertBefore($newElement, $child); // Adicionar <x> no lugar do texto
						}
					}
				} else {
					// Caso contrário, apenas adiciona a classe "con" ao <a>
					if ($li instanceof DOMElement) {
						$existingClass = $li->getAttribute('class');
						$newClass = adicionarClasse($existingClass, 'con');
						$li->setAttribute('class', $newClass);
					}
				}
			}
		}
	}

	// Encontrar as tags específicas dentro de cada <section>
	$h1s = $xpath->query('.//h1[not(.//p | .//a | .//h2 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x)]');
	if($h1s->length > 0) {
		foreach ($h1s as $h1) {
			if ($h1 instanceof DOMElement) {
				$hasIorImg = $xpath->query('.//i | .//img', $h1)->length > 0;
				$hasSpan = $xpath->query('.//span', $h1)->length > 0;

				if ($hasIorImg) {
					// Encapsula texto puro em <x> se houver <i> ou <img>
					foreach ($h1->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;
							$child->nodeValue = '';
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$h1->insertBefore($newElement, $child);
						}
					}
				} elseif ($hasSpan) {
					// Encapsula texto puro que é irmão direto de <span> em <x>
					foreach ($h1->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;
							$child->nodeValue = '';
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$h1->insertBefore($newElement, $child);
						}
					}
				} else {
					// Adiciona a classe 'con' normalmente
					$existingClass = $h1->getAttribute('class');
					$newClass = adicionarClasse($existingClass, 'con');
					$h1->setAttribute('class', $newClass);
				}
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	}

	// Encontrar as tags específicas dentro de cada <section>
	$h2s = $xpath->query('.//h2[not(.//p | .//a | .//h1 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x)]');
	if($h2s->length > 0) {
		foreach ($h2s as $h2) {
			if ($h2 instanceof DOMElement) {
				$hasIorImg = $xpath->query('.//i | .//img', $h2)->length > 0;
				$hasSpan = $xpath->query('.//span', $h2)->length > 0;

				if ($hasIorImg) {
					// Encapsula texto puro em <x> se houver <i> ou <img>
					foreach ($h2->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;
							$child->nodeValue = '';
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$h2->insertBefore($newElement, $child);
						}
					}
				} elseif ($hasSpan) {
					// Encapsula texto puro que é irmão direto de <span> em <x>
					foreach ($h2->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;
							$child->nodeValue = '';
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$h2->insertBefore($newElement, $child);
						}
					}
				} else {
					// Adiciona a classe 'con' normalmente
					$existingClass = $h2->getAttribute('class');
					$newClass = adicionarClasse($existingClass, 'con');
					$h2->setAttribute('class', $newClass);
				}
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	}

	// Encontrar as tags específicas dentro de cada <section>
	$h3s = $xpath->query('.//h3[not(.//p | .//a | .//h1 | .//h2 |  .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x | .//span)]');
	if($h3s->length > 0) {
		foreach ($h3s as $h3) {
			// Verificar se o $tag é uma instância de DOMElement
			if ($h3 instanceof DOMElement) {
				// Obter o valor atual do atributo class
				$existingClass = $h3->getAttribute('class');
				// Adicionar a classe 'con', preservando as classes existentes
				$newClass = adicionarClasse($existingClass, 'con');
				$h3->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	}
	
    // Encontrar as tags específicas dentro de cada <section>
	$h5s = $xpath->query('.//h5[not(.//p | .//a | .//h1 | .//h2 | .//h4 | .//h6 | .//img | .//strong | .//textarea | .//x | .//span)]');
	if($h5s->length > 0) {
		foreach ($h5s as $h5) {
			// Verificar se o $tag é uma instância de DOMElement
			if ($h5 instanceof DOMElement) {
				// Obter o valor atual do atributo class
				$existingClass = $h5->getAttribute('class');
				// Adicionar a classe 'con', preservando as classes existentes
				$newClass = adicionarClasse($existingClass, 'con');
				$h5->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	} 

	// Encontrar as tags específicas dentro de cada <section>
	$h6s = $xpath->query('.//h6[not(.//p | .//a | .//h1 | .//h2 | .//h4 | .//h5 | .//img | .//strong | .//textarea | .//x | .//span)]');
	if($h6s->length > 0) {
		foreach ($h6s as $h6) {
			// Verificar se o $tag é uma instância de DOMElement
			if ($h6 instanceof DOMElement) {
				// Obter o valor atual do atributo class
				$existingClass = $h6->getAttribute('class');
				// Adicionar a classe 'con', preservando as classes existentes
				$newClass = adicionarClasse($existingClass, 'con');
				$h6->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	} 

	$buttons = $xpath->query('.//button[not(.//i | .//p | .//a | .//span | .//h1 | .//h2 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x)]');
	if($buttons->length > 0) {
		foreach ($buttons as $button) {
			// Verificar se o $tag é uma instância de DOMElement
			if ($button instanceof DOMElement) {
				// Obter o valor atual do atributo class
				$existingClass = $button->getAttribute('class');
				// Adicionar a classe 'con', preservando as classes existentes
				$newClass = adicionarClasse($existingClass, 'con');
				$button->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	}

	$labels = $xpath->query('.//label[not(.//i | .//p | .//a | .//span | .//h1 | .//h2 | .//h3 | .//h4 | .//h5 | .//h6 | .//img | .//strong | .//textarea | .//x)]');
	if($labels->length > 0) {
		foreach ($labels as $label) {
			// Verificar se o $tag é uma instância de DOMElement
			if ($label instanceof DOMElement) {
				// Obter o valor atual do atributo class
				$existingClass = $label->getAttribute('class');
				// Adicionar a classe 'con', preservando as classes existentes
				$newClass = adicionarClasse($existingClass, 'con');
				$label->setAttribute('class', $newClass);
			} else {
				echo "Elemento encontrado não é um DOMElement.\n";
			}
		}
	}

	$spans = $xpath->query('.//span[not(.//p) and not(.//a) and not(.//h1) and not(.//h2) and not(.//h3) and not(.//h4) and not(.//h5) and not(.//h6) and not(.//strong) and not(.//textarea) and not(.//x) and not(.//button) and not(.//span) and not(.//time) and normalize-space() != ""]');
	if ($spans->length > 0) {
		foreach ($spans as $span) {
			// Verifica se o texto não é vazio
			if (trim($span->textContent) !== '') {
				$hasSpecialTags = $xpath->query('.//i | .//img', $span)->length > 0;

				if ($hasSpecialTags) {
					// Caso tenha <i> ou <img>, encapsula o texto em um <x>
					foreach ($span->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;  // Pegar o texto original
							$child->nodeValue = '';     // Limpar o texto no nó atual

							// Criar o novo elemento <x> com o texto original
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$span->insertBefore($newElement, $child); // Adicionar <x> no lugar do texto
						}
					}
				} else {
					// Caso contrário, apenas adiciona a classe "con" ao <span>
					if ($span instanceof DOMElement) {
						$existingClass = $span->getAttribute('class');
						$newClass = adicionarClasse($existingClass, 'con');
						$span->setAttribute('class', $newClass);
					}
				}
			}
		}
	}


	$as = $xpath->query('.//a[not(.//p) and not(.//h1) and not(.//h2) and not(.//h3) and not(.//h4) and not(.//h5) and not(.//h6) and not(.//strong) and not(.//textarea) and not(.//x) and not(.//button) and not(.//span) and not(.//time) and normalize-space() != ""]');
	if ($as->length > 0) {
		foreach ($as as $a) {
			// Verifica se o texto não é vazio
			if (trim($a->textContent) !== '') {
				$hasSpecialTags = $xpath->query('.//i | .//img', $a)->length > 0;

				if ($hasSpecialTags) {
					// Caso tenha <i> ou <img>, encapsula o texto em um <x>
					foreach ($a->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;  // Pegar o texto original
							$child->nodeValue = '';     // Limpar o texto no nó atual

							// Criar o novo elemento <x> com o texto original
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$a->insertBefore($newElement, $child); // Adicionar <x> no lugar do texto
						}
					}
				}
			}
		}
	}

	$ps = $xpath->query('.//p[not(.//p) and not(.//a) and not(.//h1) and not(.//h2) and not(.//h3) and not(.//h4) and not(.//h5) and not(.//h6) and not(.//strong) and not(.//textarea) and not(.//x) and not(.//button) and not(.//span) and not(.//time) and normalize-space() != ""]');
	if ($ps->length > 0) {
		foreach ($ps as $p) {
			// Verifica se o texto não é vazio
			if (trim($p->textContent) !== '') {
				$hasSpecialTags = $xpath->query('.//i | .//img', $p)->length > 0;

				if ($hasSpecialTags) {
					// Caso tenha <i> ou <img>, encapsula o texto em um <x>
					foreach ($p->childNodes as $child) {
						if ($child instanceof DOMText && trim($child->wholeText) !== '') {
							$text = $child->wholeText;  // Pegar o texto original
							$child->nodeValue = '';     // Limpar o texto no nó atual

							// Criar o novo elemento <x> com o texto original
							$newElement = $dom->createElement('x', htmlspecialchars($text));
							$p->insertBefore($newElement, $child); // Adicionar <x> no lugar do texto
						}
					}
				} else {
					// Caso contrário, apenas adiciona a classe "con" ao <p>
					if ($p instanceof DOMElement) {
						$existingClass = $p->getAttribute('class');
						$newClass = adicionarClasse($existingClass, 'con');
						$p->setAttribute('class', $newClass);
					}
				}
			}
		}
	}

	$tags = $xpath->query('.//h4 | .//img | .//strong | .//textarea | .//x | .//a');
	foreach ($tags as $tag) {
		// Verificar se o $tag é uma instância de DOMElement
		if ($tag instanceof DOMElement) {
			// Obter o valor atual do atributo class
			$existingClass = $tag->getAttribute('class');
			// Adicionar a classe 'con', preservando as classes existentes
			$newClass = adicionarClasse($existingClass, 'con');
			$tag->setAttribute('class', $newClass);
		} else {
			echo "Elemento encontrado não é um DOMElement.\n";
		}
	}

	// Salvar as alterações no arquivo HTML
	$updatedHtml = $dom->saveHTML();
	if (file_put_contents($index, $updatedHtml) !== false) {
		echo 'Arquivo arquivo.html atualizado com sucesso.';
	} else {
		echo 'Erro ao salvar o arquivo arquivo.html.';
	}
?>
