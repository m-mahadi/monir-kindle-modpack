param(
    [string]$KindleDrive = "F:",
    [string]$ScreensaverSource = ""
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$repoRoot = Split-Path -Parent $PSScriptRoot
$drive = $KindleDrive.TrimEnd("\")
$pluginRoot = Join-Path $drive "koreader\plugins"
$extensionRoot = Join-Path $drive "extensions"
$settingsPath = Join-Path $drive "koreader\settings.reader.lua"

if (-not (Test-Path -LiteralPath $pluginRoot)) {
    throw "KOReader plugin folder not found at $pluginRoot"
}
if (-not (Test-Path -LiteralPath $extensionRoot)) {
    throw "KUAL extensions folder not found at $extensionRoot"
}
if (-not (Test-Path -LiteralPath $settingsPath)) {
    throw "KOReader settings file not found at $settingsPath"
}

function Set-LuaSettingLine([string]$Path, [string]$Key, [string]$Value) {
    $text = Get-Content -LiteralPath $Path -Raw
    $pattern = "(?m)^\s+\[`"$([regex]::Escape($Key))`"\]\s*=.*,$"
    $line = "    [`"$Key`"] = $Value,"
    if ($text -notmatch $pattern) {
        throw "Could not find setting $Key in $Path"
    }
    $text = [regex]::Replace($text, $pattern, $line)
    Set-Content -LiteralPath $Path -Value $text -Encoding UTF8
}

function Set-ContentUtf8NoBom([string]$Path, [string]$Value) {
    $encoding = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($Path, $Value, $encoding)
}

function Replace-Required([string]$Text, [string]$Pattern, [string]$Replacement, [string]$Label) {
    if ($Text -notmatch $Pattern) {
        throw "Could not patch Assistant chat style: $Label"
    }
    return [regex]::Replace($Text, $Pattern, $Replacement, 1)
}

function Set-AssistantChatStyle([string]$AssistantRoot) {
    $dialogPath = Join-Path $AssistantRoot "assistant_dialog.lua"
    $featurePath = Join-Path $AssistantRoot "assistant_featuredialog.lua"

    $dialog = Get-Content -LiteralPath $dialogPath -Raw
    $dialog = Replace-Required $dialog `
        'return "### .+? User: " \.\. user_message' `
        'return "> " .. user_message:gsub("\n", "\n> ") .. "\n\n"' `
        "dialog user label"
    $dialog = Replace-Required $dialog `
        'return string\.format\("### .+? Assistant:\\n\\n%s\\n\\n", assistant_content\)' `
        'return assistant_content .. "\n\n"' `
        "dialog assistant label"
    $dialog = Replace-Required $dialog `
        'assistant_content = normalizeMarkdownHeadings\(assistant_content, 3, 6\) or assistant_content' `
        @'
assistant_content = normalizeMarkdownHeadings(assistant_content, 3, 6) or assistant_content
      assistant_content = assistant_content:gsub("You are Kindle, a warm and concise reading companion%. Answer directly; do not introduce yourself unless asked%.", "")
'@ `
        "dialog system prompt scrub"
    Set-ContentUtf8NoBom $dialogPath $dialog

    $feature = Get-Content -LiteralPath $featurePath -Raw
    $feature = Replace-Required $feature `
        'local normalized_answer = normalizeMarkdownHeadings\(answer, 2, 6\) or answer' `
        @'
local normalized_answer = normalizeMarkdownHeadings(answer, 2, 6) or answer
      normalized_answer = normalized_answer:gsub("You are Kindle, a warm and concise reading companion%. Answer directly; do not introduce yourself unless asked%.", "")
'@ `
        "feature initial system prompt scrub"
    $feature = Replace-Required $feature `
        'local normalized_answer = normalizeMarkdownHeadings\(answer, 3, 6\) or answer' `
        @'
local normalized_answer = normalizeMarkdownHeadings(answer, 3, 6) or answer
            normalized_answer = normalized_answer:gsub("You are Kindle, a warm and concise reading companion%. Answer directly; do not introduce yourself unless asked%.", "")
'@ `
        "feature follow-up system prompt scrub"
    $feature = Replace-Required $feature `
        'local additional_text = "\\n\\n### .+? User: \\n" \.\. \(type\(user_question\) == "string" and user_question or \(user_question\.text or user_question\)\) \.\. "\\n\\n### .+? Assistant:\\n" \.\. normalized_answer' `
        @'
local clean_question = type(user_question) == "string" and user_question or (user_question.text or user_question)
            local quoted_question = "> " .. tostring(clean_question or ""):gsub("\n", "\n> ")
            local additional_text = "\n\n" .. quoted_question .. "\n\n" .. normalized_answer
'@ `
        "feature follow-up labels"
    Set-ContentUtf8NoBom $featurePath $feature
}

function Remove-ProviderSystemPrompt([string]$AssistantRoot) {
    $configPath = Join-Path $AssistantRoot "configuration.lua"
    if (-not (Test-Path -LiteralPath $configPath)) {
        return
    }
    $config = Get-Content -LiteralPath $configPath -Raw
    $config = [regex]::Replace(
        $config,
        '(?m)^            system_prompt\s*=\s*\[\[You are Kindle, a warm and concise reading companion\. Answer directly; do not introduce yourself unless asked\.\]\],\r?\n',
        ''
    )
    $config = Set-FeatureSettingLine $config "system_prompt" '[[You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.]]'
    $config = Set-FeatureSettingLine $config "max_text_length_for_analysis" "3500"
    $config = Set-FeatureSettingLine $config "max_page_size_for_analysis" "8"
    Set-ContentUtf8NoBom $configPath $config
}

function Set-FeatureSettingLine([string]$Config, [string]$Key, [string]$Value) {
    $line = "        $Key = $Value,"
    $pattern = "(?m)^        $([regex]::Escape($Key))\s*=.*,$"
    if ($Config -match $pattern) {
        return [regex]::Replace($Config, $pattern, $line, 1)
    }
    return [regex]::Replace($Config, "features\s*=\s*\{\r?\n", "features = {`n$line`n", 1)
}

function Install-ZipPlugin([string]$Url, [string]$ZipName, [string]$PluginName) {
    $tmpRoot = Join-Path ([IO.Path]::GetTempPath()) "monir-kindle-modpack"
    $extractDir = Join-Path $tmpRoot ([IO.Path]::GetFileNameWithoutExtension($ZipName))
    $zipPath = Join-Path $tmpRoot $ZipName
    New-Item -ItemType Directory -Force -Path $tmpRoot | Out-Null
    if (Test-Path -LiteralPath $extractDir) {
        Remove-Item -LiteralPath $extractDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $extractDir | Out-Null

    Invoke-WebRequest -Uri $Url -OutFile $zipPath
    Expand-Archive -LiteralPath $zipPath -DestinationPath $extractDir -Force

    $source = Get-ChildItem -LiteralPath $extractDir -Directory -Recurse |
        Where-Object { $_.Name -eq $PluginName } |
        Select-Object -First 1
    if (-not $source) {
        throw "Could not find $PluginName inside $ZipName"
    }

    $dest = Join-Path $pluginRoot $PluginName
    $preservedConfig = $null
    if ($PluginName -eq "assistant.koplugin") {
        $configPath = Join-Path $dest "configuration.lua"
        if (Test-Path -LiteralPath $configPath) {
            $preservedConfig = Join-Path $tmpRoot "assistant-configuration.lua"
            Copy-Item -LiteralPath $configPath -Destination $preservedConfig -Force
        }
    }
    if (Test-Path -LiteralPath $dest) {
        Remove-Item -LiteralPath $dest -Recurse -Force
    }
    Copy-Item -LiteralPath $source.FullName -Destination $dest -Recurse -Force
    if ($preservedConfig) {
        Copy-Item -LiteralPath $preservedConfig -Destination (Join-Path $dest "configuration.lua") -Force
    }
}

Install-ZipPlugin `
    -Url "https://github.com/omer-faruq/assistant.koplugin/releases/download/v1.11/assistant.koplugin-v1.11.zip" `
    -ZipName "assistant.koplugin-v1.11.zip" `
    -PluginName "assistant.koplugin"

$oldSudoku = Join-Path $pluginRoot "sudoku.koplugin"
if (Test-Path -LiteralPath $oldSudoku) {
    Remove-Item -LiteralPath $oldSudoku -Recurse -Force
}

$monirSource = Join-Path $repoRoot "koreader\plugins\monirmode.koplugin"
$monirDest = Join-Path $pluginRoot "monirmode.koplugin"
if (Test-Path -LiteralPath $monirDest) {
    Remove-Item -LiteralPath $monirDest -Recurse -Force
}
Copy-Item -LiteralPath $monirSource -Destination $monirDest -Recurse -Force

$tetrisSource = Join-Path $repoRoot "koreader\plugins\tetris.koplugin"
$tetrisDest = Join-Path $pluginRoot "tetris.koplugin"
if (Test-Path -LiteralPath $tetrisDest) {
    Remove-Item -LiteralPath $tetrisDest -Recurse -Force
}
Copy-Item -LiteralPath $tetrisSource -Destination $tetrisDest -Recurse -Force

$monirAppsSource = Join-Path $repoRoot "kual\monirapps"
$monirAppsDest = Join-Path $extensionRoot "monirapps"
if (Test-Path -LiteralPath $monirAppsSource) {
    if (Test-Path -LiteralPath $monirAppsDest) {
        Remove-Item -LiteralPath $monirAppsDest -Recurse -Force
    }
    Copy-Item -LiteralPath $monirAppsSource -Destination $monirAppsDest -Recurse -Force
}

$groqOverride = Join-Path $repoRoot "koreader\overrides\assistant.koplugin\api_handlers\groq.lua"
if (Test-Path -LiteralPath $groqOverride) {
    Copy-Item -LiteralPath $groqOverride -Destination (Join-Path $pluginRoot "assistant.koplugin\api_handlers\groq.lua") -Force
}
Set-AssistantChatStyle (Join-Path $pluginRoot "assistant.koplugin")
Remove-ProviderSystemPrompt (Join-Path $pluginRoot "assistant.koplugin")

Set-LuaSettingLine $settingsPath "cre_header_author" "0"
Set-LuaSettingLine $settingsPath "cre_header_battery_percent" "1"
Set-LuaSettingLine $settingsPath "cre_header_chapter_marks" "0"
Set-LuaSettingLine $settingsPath "cre_header_page_count" "0"
Set-LuaSettingLine $settingsPath "cre_header_page_number" "0"
Set-LuaSettingLine $settingsPath "cre_header_reading_percent" "1"
Set-LuaSettingLine $settingsPath "home_dir" '"/mnt/us/Books"'
Set-LuaSettingLine $settingsPath "lastdir" '"/mnt/us/Books"'
Set-LuaSettingLine $settingsPath "lock_home_folder" "true"
Set-LuaSettingLine $settingsPath "progress_bar_min_width_pct" "35"
Set-LuaSettingLine $settingsPath "reader_footer_custom_text" '""'
Set-LuaSettingLine $settingsPath "reader_footer_custom_text_repetitions" '"0"'
Set-LuaSettingLine $settingsPath "screensaver_dir" '"/mnt/us/koreader/screensavers"'
Set-LuaSettingLine $settingsPath "screensaver_show_message" "false"
Set-LuaSettingLine $settingsPath "screensaver_stretch_images" "false"
Set-LuaSettingLine $settingsPath "screensaver_type" '"random_image"'
Set-LuaSettingLine $settingsPath "start_with" '"filemanager"'
Set-LuaSettingLine $settingsPath "text_font_bold" "true"
Set-LuaSettingLine $settingsPath "text_font_size" "16"

if ($ScreensaverSource) {
    if (-not (Test-Path -LiteralPath $ScreensaverSource)) {
        throw "Screensaver source not found: $ScreensaverSource"
    }
    $screensaverDir = Join-Path $drive "koreader\screensavers"
    New-Item -ItemType Directory -Force -Path $screensaverDir | Out-Null
    Copy-Item -LiteralPath $ScreensaverSource -Destination (Join-Path $screensaverDir "monir-offscreen.png") -Force
}

Write-Output "Installed Monir Mode, Tetris, Monir Apps, Assistant, and reader settings."
Write-Output "Restart KOReader on the Kindle."
