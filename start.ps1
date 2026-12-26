$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    $archive = 'napcat-4.9.26-linux-amd64.tar.gz'
    $expected = @(Get-Content -LiteralPath 'SHA256SUMS' | Where-Object { $_.EndsWith("  $archive") })
    if ($expected.Count -ne 1 -or (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expected[0].Split(' ')[0]) {
        throw 'Image checksum mismatch.'
    }
    docker load -i $archive
    if ($LASTEXITCODE -ne 0) { throw 'Docker image import failed.' }
    docker compose -f compose.yaml up -d
    if ($LASTEXITCODE -ne 0) { throw 'Docker Compose failed.' }
    Write-Host 'WebUI: http://127.0.0.1:6099/webui/'
    Write-Host 'View your token locally: docker compose exec napcat cat /app/napcat/config/webui.json'
} finally {
    Pop-Location
}
