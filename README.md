# Backup e versionamento do n8n

## Onde ficam os arquivos do seu n8n

Container detectado:
- Nome: `n8n`
- Imagem: `n8nio/n8n:latest`

Mount do container:
- Destino no container: `/home/node/.n8n`
- Volume Docker: `n8n_data`
- Caminho físico no host Docker Engine: `/var/lib/docker/volumes/n8n_data/_data`

Observacao: no Windows com Docker Desktop, esse caminho fica dentro da VM Linux do Docker.

## O que versionar no Git

Recomendado versionar:
- `workflows/*.json` (export dos fluxos)
- `nodes/` (se voce usa custom nodes locais)
- `meta/` (inventario e metadados)

Evite versionar:
- `database.sqlite*` (grande e binario)
- `n8nEventLog*.log`
- `binaryData/`
- `config`

## Como gerar export para o repositorio

No PowerShell, dentro desta pasta:

```powershell
.\backup-n8n.ps1
```

Para incluir credenciais (sensivel):

```powershell
.\backup-n8n.ps1 -IncludeCredentials
```

## Inicializar este diretorio como repositorio

```powershell
git init
git add .
git commit -m "chore: add n8n backup/export structure"
```
