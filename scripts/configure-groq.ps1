param(
    [string]$KindleDrive = "F:",
    [string]$Model = "llama-3.3-70b-versatile"
)

$ErrorActionPreference = "Stop"

$drive = $KindleDrive.TrimEnd("\")
$pluginDir = Join-Path $drive "koreader\plugins\assistant.koplugin"
$target = Join-Path $pluginDir "configuration.lua"
$template = Join-Path (Split-Path -Parent $PSScriptRoot) "templates\assistant-configuration.groq.lua"

if (-not (Test-Path -LiteralPath $pluginDir)) {
    throw "Assistant plugin is missing at $pluginDir. Run scripts\install-extras.ps1 first."
}

$secure = Read-Host "Groq API key(s), separated by spaces or commas (hidden input)" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

function Escape-LuaString([string]$value) {
    return $value.Replace("\", "\\").Replace('"', '\"')
}

$keys = @($apiKey -split "[\s,;]+" | Where-Object { $_ -match '\S' })
if ($keys.Count -eq 0) {
    throw "No API key provided."
}

$luaKeys = ($keys | ForEach-Object { '                "' + (Escape-LuaString $_) + '",' }) -join [Environment]::NewLine

$config = Get-Content -LiteralPath $template -Raw
$config = $config.Replace("__FIRST_GROQ_API_KEY__", (Escape-LuaString $keys[0]))
$config = $config.Replace("__GROQ_API_KEYS__", $luaKeys)
$config = $config.Replace("__MODEL__", (Escape-LuaString $Model))

Set-Content -LiteralPath $target -Value $config -Encoding UTF8
Write-Output "Wrote $target"
Write-Output "Restart KOReader, then use Tools > AI Assistant."
