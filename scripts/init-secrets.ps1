<#
Generates the client secrets of an installation, once.

Fills only keys that are empty or missing. It never overwrites a value, so it is safe to run again:
Keycloak imports a realm only once, and a changed secret would no longer match the realm.
The one exception is a published WEBSOCKET_ENCRYPT_KEY (see $Replaceable), which is replaced.

Usage: .\init-secrets.ps1 [ENV_FILE ...]
  Every file gets the same value for each key. A missing file is created from the sample.env beside it.
#>
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$EnvFiles)

$ErrorActionPreference = 'Stop'
$DefaultEnvFiles = @((Join-Path $PSScriptRoot '..\docker-compose\.env'))
# One secret per Keycloak client. Keycloak needs each of them when it imports the realm, also for a
# service that this Compose file does not start. The KEYCLOAK_TENANT/ADMIN ones are for multi-tenant
# installations. Last, the key that forms-flow-bpm and the web app share to encrypt the token on the socket.
$Keys = @('KEYCLOAK_BPM_CLIENT_SECRET', 'KEYCLOAK_WEBAPI_CLIENT_SECRET', 'KEYCLOAK_GATEWAY_CLIENT_SECRET', 'KEYCLOAK_MCP_CLIENT_SECRET', 'KEYCLOAK_ADMIN_CLIENT_SECRET', 'KEYCLOAK_TENANT_BPM_CLIENT_SECRET', 'WEBSOCKET_ENCRYPT_KEY')
# Values that were published in earlier releases. They are never generated and never accepted as "set".
$Published = @('e4bdbd25-1467-4f7f-b993-bc4b1944c943', '786001d6-68a8-4519-903c-bc5b5a870d68', 'giert989jkwrgb@DR55', 'FormsFlow.AI')
# Keys whose published value is replaced with a new one. Nothing stored depends on them; the services that
# share the key read it again on restart. A client secret is different: the realm must change with it.
$Replaceable = @('WEBSOCKET_ENCRYPT_KEY')

# True when $File has no usable value for $Key: empty, or a published value of a replaceable key.
function Test-NeedsValue([string]$File, [string]$Key) {
    $v = Read-Value $File $Key
    if (-not $v) { return $true }
    return ($Replaceable -contains $Key) -and ($Published -contains $v)
}

if (-not $EnvFiles -or $EnvFiles.Count -eq 0) { $EnvFiles = $DefaultEnvFiles }
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function New-Secret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return -join ($bytes | ForEach-Object { $_.ToString('x2') })
}

# Returns the value of $Key in $File (last uncommented assignment), without quotes.
function Read-Value([string]$File, [string]$Key) {
    if (-not (Test-Path -LiteralPath $File)) { return '' }
    $value = ''
    foreach ($line in [System.IO.File]::ReadAllLines($File)) {
        if ($line -match "^\s*$([regex]::Escape($Key))=(.*)$") { $value = $Matches[1].Trim() }
    }
    if ($value -match '^"(.*)"$' -or $value -match "^'(.*)'$") { $value = $Matches[1] }
    return $value
}

function Set-Value([string]$File, [string]$Key, [string]$Value) {
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.AddRange([System.IO.File]::ReadAllLines($File))
    $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match "^\s*$([regex]::Escape($Key))=") { $lines[$i] = "$Key=$Value"; $found = $true }
    }
    if (-not $found) { $lines.Add(''); $lines.Add("$Key=$Value") }
    [System.IO.File]::WriteAllText($File, (($lines -join "`n") + "`n"), $Utf8)
}

$EnvFiles = @($EnvFiles | ForEach-Object { $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($_) })
foreach ($file in $EnvFiles) {
    if (-not (Test-Path -LiteralPath $file)) {
        $dir = Split-Path -Parent $file
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
        $sample = Join-Path $dir 'sample.env'
        if (Test-Path -LiteralPath $sample) {
            Copy-Item -LiteralPath $sample -Destination $file
            Write-Host "created $file from sample.env"
        } else {
            [System.IO.File]::WriteAllText($file, '', $Utf8)
            Write-Host "created $file"
        }
    }
}

$status = 0
foreach ($key in $Keys) {
    $value = ''
    $skip = $false
    foreach ($file in $EnvFiles) {
        $v = Read-Value $file $key
        if (-not $v) { continue }
        if (($Published -contains $v) -and ($Replaceable -contains $key)) {
            Write-Host "$key in $file is a published default; it is replaced"
            continue
        }
        if ($Published -contains $v) {
            [Console]::Error.WriteLine("ERROR: $key in $file is a published default. It is not safe and is left unchanged.")
            [Console]::Error.WriteLine('       New install: empty the value and run this script again.')
            [Console]::Error.WriteLine('       Existing install: rotate it with secure_realm.py (forms-flow-ai-ee, forms-flow-idm/migration/SECURE_REALM.md).')
            $status = 1; $skip = $true; break
        }
        if ($value -and $value -ne $v) {
            [Console]::Error.WriteLine("ERROR: $key has different values in the given files. Nothing was changed for this key.")
            $status = 1; $skip = $true; break
        }
        $value = $v
    }
    if ($skip) { continue }
    $generated = $false
    if (-not $value) { $value = New-Secret; $generated = $true }
    foreach ($file in $EnvFiles) {
        if (-not (Test-NeedsValue $file $key)) { continue }
        Set-Value $file $key $value
        if ($generated) { Write-Host "${key}: generated, written to $file" } else { Write-Host "${key}: copied to $file" }
    }
    if (-not $generated) { Write-Host "${key}: already set, kept" }
}
exit $status
