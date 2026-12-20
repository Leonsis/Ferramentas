import os
import shutil
import subprocess
import sys

# Lista dos diretórios fornecidos
dominios = [
    "villasboasempreendimentos.com.br",
    "extintoreslorenzi.com.br",
    "ritatrindade.com",
    "usina61.com.br",
    "valesilva.com.br",
    "ritatrindade.com.br",
    "portalnumismatica.hoogli.dev.br",
    "rbuniformes.com.br",
    "bentesbrasil.com.br",
    "quatromalhas.com.br",
    "boinacostelaria.com.br",
    "johnnydamasceno.com.br",
    "cynthia.hoogli.dev.br",
    "clinicaandros.com.br",
    "polilonas.hoogli.dev.br",
    "simpluscontabil.com.br",
    "vipsformosa.com.br",
    "mundialtelhastermicas.com.br",
    "ppem.com.br",
    "cascol.academy",
    "deboragrohs.com.br",
    "vivendoahistoria.com.br",
    "rezgatte.com.br",
    "bentesbrasil.com",
    "jgmincorporadora.com.br",
    "neuronorte.com.br",
    "sofisticattoparkhotel.com.br",
    "guinchoworker.com.br",
    "artezanesculturas.hoogli.cloud",
    "lemanth.com.br",
    "mundialtelhastermicas.com.br",
    "lummi.hoogli.cloud",
    "lepainrustique.com.br",
    "ritatrinidadespa.hoogli.dev.br",
    "ieb.hoogli.dev.br",
    "masterforttelhas.com.br",
    "crossnew.hoogli.partners",
    "age.hoogli.cloud",
    "blooim.hoogli.cloud",
    "showhouse.hoogli.cloud",
    "vioon.hoogli.cloud"
]

base_path = "/var/www" # Caminho ate o diretorio.
destino = "/var/backups/zipdeploy" # Onde os ZIPs são salvos. Deve ficar fora da pasta pública dos sites.

if shutil.which("zip") is None:
    sys.exit("[ERRO] Comando 'zip' não encontrado. Instale com: sudo apt install zip")

destino = os.path.realpath(destino)
if os.path.commonpath([destino, os.path.realpath(base_path)]) == os.path.realpath(base_path):
    sys.exit(f"[ERRO] O destino {destino} fica dentro de {base_path} e pode ser acessado pela web.")

try:
    os.makedirs(destino, mode=0o700, exist_ok=True)
except OSError as e:
    sys.exit(f"[ERRO] Não foi possível criar {destino}: {e}")
if not os.access(destino, os.W_OK | os.X_OK):
    sys.exit(f"[ERRO] Sem permissão de escrita em {destino}")

for dominio in dominios:
    project_path = os.path.join(base_path, dominio)

    if not os.path.isdir(project_path):
        print(f"[AVISO] Diretório não encontrado: {project_path}")
        continue

    # Usa o domínio completo: site.com e site.com.br não podem gerar o mesmo arquivo
    zip_name = dominio + ".zip"
    zip_path = os.path.join(destino, zip_name)
    zip_temp = os.path.join(destino, dominio + ".tmp.zip")

    # Versões antigas do script deixavam o ZIP dentro da pasta do site
    zip_antigo = dominio.split(".")[0] + ".zip"
    if os.path.exists(os.path.join(project_path, zip_antigo)):
        print(f"[AVISO] Há um ZIP na pasta do site, possivelmente público: {os.path.join(project_path, zip_antigo)}")

    print(f"[ZIPANDO] {dominio} → {zip_name}")

    try:
        # Cria um ZIP novo e só então substitui o anterior, para não manter arquivos já apagados
        if os.path.exists(zip_temp):
            os.remove(zip_temp)
        subprocess.run(
            ['zip', '-r', zip_temp, '.', '-x', zip_antigo],
            cwd=project_path,
            check=True
        )
        os.replace(zip_temp, zip_path)
        print(f"[OK] Criado: {zip_path}\n")
    except (subprocess.CalledProcessError, OSError) as e:
        print(f"[ERRO] Falha ao zipar {dominio}: {e}\n")
