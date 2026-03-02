param(
    [string]$ContainerName = "n8n",
    [switch]$IncludeCredentials
)

$ErrorActionPreference = "Stop"

$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$exportsDir = Join-Path $baseDir "exports"
$workflowsDir = Join-Path $exportsDir "workflows"
$metaDir = Join-Path $exportsDir "meta"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

New-Item -ItemType Directory -Force -Path $exportsDir | Out-Null
New-Item -ItemType Directory -Force -Path $workflowsDir | Out-Null
New-Item -ItemType Directory -Force -Path $metaDir | Out-Null

Write-Host "Exportando workflows do container '$ContainerName'..."
docker exec $ContainerName n8n export:workflow --all --separate --output=/tmp/workflows

Write-Host "Copiando workflows para o repositorio..."
docker cp "${ContainerName}:/tmp/workflows/." $workflowsDir
docker exec $ContainerName sh -lc "rm -rf /tmp/workflows"

if ($IncludeCredentials) {
    Write-Host "Exportando credenciais (arquivo sensivel)..."
    docker exec $ContainerName n8n export:credentials --all --output=/tmp/credentials.json
    docker cp "${ContainerName}:/tmp/credentials.json" (Join-Path $exportsDir "credentials.json")
    docker exec $ContainerName sh -lc "rm -f /tmp/credentials.json"
}

Write-Host "Gerando inventario..."
docker exec $ContainerName n8n list:workflow > (Join-Path $metaDir "workflow-list-$timestamp.txt")
docker inspect $ContainerName > (Join-Path $metaDir "docker-inspect-$timestamp.json")
docker volume inspect n8n_data > (Join-Path $metaDir "docker-volume-n8n_data-$timestamp.json")

Write-Host "Concluido. Arquivos em: $exportsDir"
