<div align="center">

<img src="assets/banner.svg" alt="Bash Shell Scripting - Challenge Lab AWS" width="100%"/>

<br/>

![AWS](https://img.shields.io/badge/AWS-EC2-1E1B4B?style=flat&logo=amazonaws&logoColor=C4B5FD)
![Amazon Linux](https://img.shields.io/badge/Amazon_Linux-SSH-1E1B4B?style=flat&logo=amazonec2&logoColor=C4B5FD)
![Bash](https://img.shields.io/badge/Bash-Shell_Script-8B5CF6?style=flat&logo=gnubash&logoColor=white)
![Git](https://img.shields.io/badge/Git-versionado-1E1B4B?style=flat&logo=git&logoColor=C4B5FD)
![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-22C55E?style=flat)

**Um script Bash que cria lotes de 25 arquivos vazios, sempre continuando de onde parou.**

</div>

<img src="assets/divider.svg" width="100%" alt=""/>

## Sobre o laboratório

Este repositório documenta o **Challenge Lab: Bash Shell Scripting Exercise**, do treinamento AWS. O desafio: conectar a uma instância **Amazon Linux EC2** via SSH e escrever um script que gera arquivos de forma incremental, sem números fixos no código.

| | |
|---|---|
| 🎓 **Contexto** | Laboratório do curso de AWS Training and Certification |
| ☁️ **Ambiente** | EC2 `t3.micro` (1 vCPU, 1 GiB) com Amazon Linux |
| 🎯 **Objetivo** | Automatizar a criação de arquivos com numeração contínua |

<img src="assets/divider.svg" width="100%" alt=""/>

## O desafio

| # | Requisito | Status |
|:-:|---|:-:|
| 1 | Criar um diretório | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |
| 2 | Criar **25 arquivos vazios (0 KB)** com `touch` | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |
| 3 | Nomes no padrão `<seuNome><número>` | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |
| 4 | Cada execução cria o **próximo lote**, a partir do maior número existente | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |
| 5 | **Nenhum número fixo** no código (tudo calculado) | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |
| 6 | Validar com listagem longa (`ls -l`) | ![ok](https://img.shields.io/badge/Conclu%C3%ADdo-22C55E?style=flat) |

<img src="assets/divider.svg" width="100%" alt=""/>

## Como funciona

```mermaid
flowchart LR
    A[Início] --> B[Cria o diretório<br/>se não existir]
    B --> C[Lê os arquivos<br/>nome + número]
    C --> D[Descobre o<br/>maior número]
    D --> E[Cria os próximos 25<br/>com touch]
    E --> F[Fim]
```

1. **Cria o diretório** com `mkdir -p` (não falha se já existir).
2. **Varre os arquivos** que seguem o padrão `<nome><número>` e guarda o maior número.
3. **Cria o próximo lote** de `maior + 1` até `maior + 25` com `touch`.

Na primeira execução não há arquivos, então o maior número é `0` e o lote vai de 1 a 25. Na segunda, de 26 a 50, e assim por diante.

> **Nota:** o enunciado diz para começar "a partir do último ou maior número". O script começa em `maior + 1`, para que cada execução gere de fato 25 arquivos **novos** (um `touch` no último arquivo não criaria nada).

<img src="assets/divider.svg" width="100%" alt=""/>

## O script

[`scripts/criar_arquivos.sh`](scripts/criar_arquivos.sh)

```bash
#!/usr/bin/env bash
set -euo pipefail

NOME="${1:-gabrielly}"      # prefixo dos arquivos (<seuNome>)
DIR="${2:-arquivos}"        # diretório de destino
QTD=25                      # tamanho do lote

mkdir -p "$DIR"

# Descobre o maior número já existente (sem hardcode)
ultimo=0
shopt -s nullglob
for arquivo in "$DIR/$NOME"[0-9]*; do
  numero="${arquivo##*/}"
  numero="${numero#"$NOME"}"
  [[ "$numero" =~ ^[0-9]+$ ]] || continue
  if (( 10#$numero > ultimo )); then
    ultimo=$(( 10#$numero ))
  fi
done

# Cria o próximo lote: ultimo+1 ... ultimo+25
inicio=$(( ultimo + 1 ))
fim=$(( ultimo + QTD ))
for (( i = inicio; i <= fim; i++ )); do
  touch "$DIR/${NOME}${i}"
done

echo "Lote criado: ${NOME}${inicio} até ${NOME}${fim} em ./${DIR}"
```

### Decisões de projeto

| Decisão | Motivo |
|---|---|
| `set -euo pipefail` | Faz o script parar ao primeiro erro, em vez de seguir com estado inconsistente |
| `shopt -s nullglob` | Se não houver arquivos, o padrão vira lista vazia (e não o texto literal) |
| `10#$numero` | Força base decimal e evita que `08` seja lido como octal |
| Regex `^[0-9]+$` | Ignora arquivos que não seguem o padrão |
| Nome e diretório como argumentos | Reuso sem editar o código (padrão: `gabrielly` e `arquivos`) |

<img src="assets/divider.svg" width="100%" alt=""/>

## Como executar

**1. Conectar na instância (macOS/Linux)**

```bash
chmod 400 labsuser.pem
ssh -i labsuser.pem ec2-user@<public-ip>
```

> No Windows, use o PuTTY com o arquivo `labsuser.ppk`.

**2. Baixar o repositório e dar permissão de execução**

```bash
git clone https://github.com/PixieCyber/aws-lab-bash-shell-scripting.git
cd aws-lab-bash-shell-scripting
chmod +x scripts/criar_arquivos.sh
```

**3. Rodar o script (quantas vezes quiser)**

```bash
./scripts/criar_arquivos.sh
./scripts/criar_arquivos.sh
./scripts/criar_arquivos.sh
```

**4. Validar com a listagem longa**

```bash
ls -lv arquivos
ls arquivos | wc -l
```

> `-v` ordena numericamente (`1, 2, 3...10`) em vez de alfabeticamente (`1, 10, 11...`).

<img src="assets/divider.svg" width="100%" alt=""/>

## Resultado esperado

Saída de três execuções seguidas (teste local do script):

```text
Lote criado: gabrielly1 até gabrielly25 em ./arquivos
Lote criado: gabrielly26 até gabrielly50 em ./arquivos
Lote criado: gabrielly51 até gabrielly75 em ./arquivos
```

| Verificação | Resultado |
|---|:-:|
| Total de arquivos após 3 execuções | 75 |
| Primeiro / último arquivo | `gabrielly1` / `gabrielly75` |
| Arquivos com tamanho maior que 0 | 0 |
| Início de cada lote | 1, 26, 51 (calculado) |


<img src="assets/divider.svg" width="100%" alt=""/>

## Estrutura do repositório

```text
aws-lab-bash-shell-scripting/
├── scripts/
│   └── criar_arquivos.sh     # script principal
├── assets/                   # banner e divisores
├── .gitignore                # bloqueia *.pem e *.ppk
├── LICENSE
└── README.md
```

<img src="assets/divider.svg" width="100%" alt=""/>

## Aprendizados

| # | Conceito | Onde apareceu |
|:-:|---|---|
| 1 | Conexão remota por SSH com par de chaves | Acesso à instância EC2 |
| 2 | Permissões de arquivo (`chmod 400`, `chmod +x`) | Chave `.pem` e script |
| 3 | Expansão de padrões (globbing) e `nullglob` | Busca dos arquivos existentes |
| 4 | Aritmética e laços em Bash | Cálculo e criação do lote |
| 5 | Idempotência do fluxo (rodar de novo sem sobrescrever) | Numeração contínua |

<img src="assets/divider.svg" width="100%" alt=""/>

## Segurança

- Nunca versione a chave `labsuser.pem` ou `.ppk`. O `.gitignore` já bloqueia esses arquivos.
- Não publique o IP público da instância nos prints.
- Encerre o laboratório (**End Lab**) ao terminar, para liberar os recursos.

<img src="assets/divider.svg" width="100%" alt=""/>

## Vamos conversar

[![GitHub](https://img.shields.io/badge/GitHub-PixieCyber-1E1B4B?style=flat&logo=github&logoColor=C4B5FD)](https://github.com/PixieCyber)

<div align="center">

*Aprendendo, construindo e evoluindo, um commit de cada vez.*

</div>
