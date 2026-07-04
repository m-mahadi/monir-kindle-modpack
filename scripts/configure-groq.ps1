param(
    [string]$KindleDrive = "F:",
    [string]$Model = "openai/gpt-oss-20b"
)

$ErrorActionPreference = "Stop"

$drive = $KindleDrive.TrimEnd("\")
$pluginDir = Join-Path $drive "koreader\plugins\assistant.koplugin"
$target = Join-Path $pluginDir "configuration.lua"
$template = Join-Path (Split-Path -Parent $PSScriptRoot) "templates\assistant-configuration.groq.lua"

if (-not (Test-Path -LiteralPath $pluginDir)) {
    throw "Assistant plugin is missing at $pluginDir. Run scripts\install-extras.ps1 first."
}

$secure = Read-Host "Groq API key (hidden input)" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $apiKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if ([string]::IsNullOrWhiteSpace($apiKey)) {
    throw "No API key provided."
}

function Escape-LuaString([string]$value) {
    return $value.Replace("\", "\\").Replace('"', '\"')
}

$config = Get-Content -LiteralPath $template -Raw
$config = $config.Replace("__GROQ_API_KEY__", (Escape-LuaString $apiKey))
$config = $config.Replace("__MODEL__", (Escape-LuaString $Model))

Set-Content -LiteralPath $target -Value $config -Encoding UTF8
Write-Output "Wrote $target"
Write-Output "Restart KOReader, then use Tools > AI Assistant."

