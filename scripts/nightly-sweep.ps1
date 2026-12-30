# Nightly safety net of the career capture: reads this PC's Claude Code conversations since the last run and drafts,
# in this employer's inbox, what was decided, resolved or diagnosed but not captured during the session.
# Run by Windows Task Scheduler (scripts/install-nightly-sweep.ps1). Reads only this PC's conversations, so the
# employers stay independent. The extract holds internal details: it lives in %TEMP% and is deleted after the run.
param([int]$MaxChars = 1500)
$ErrorActionPreference = 'Stop'

$userHome = $env:USERPROFILE
$repo = Join-Path $userHome 'cv-agent'
$state = Join-Path $userHome '.claude\career-sweep.last'
$log = Join-Path $userHome '.claude\career-sweep.log'
$started = (Get-Date).ToUniversalTime()

function Write-Log([string]$text) {
    Add-Content -Path $log -Encoding UTF8 -Value ("{0:yyyy-MM-dd HH:mm}Z {1}" -f $started, $text)
}

# employer folder from the user-level CLAUDE.md ("Employer on this PC: iSYBUY")
$userClaude = Join-Path $userHome '.claude\CLAUDE.md'
$employerLine = Select-String -Path $userClaude -Pattern '^Employer on this PC:\s*([A-Za-z]+)' | Select-Object -First 1
if (-not $employerLine) { Write-Log "no 'Employer on this PC' line in $userClaude"; exit 1 }
$folder = $employerLine.Matches[0].Groups[1].Value.ToLower()

$since = $started.AddDays(-1)
if (Test-Path $state) { $since = [datetime]::Parse((Get-Content $state -Raw).Trim()).ToUniversalTime() }

# claude on PATH, else the newest binary of the VS Code extension (its folder changes with each update)
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
    $claude = Get-ChildItem "$userHome\.vscode\extensions\anthropic.claude-code-*\resources\native-binary\claude.exe" -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.FullName -replace '.*claude-code-([0-9.]+)-.*', '$1') } | Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $claude) { Write-Log 'claude not found'; exit 1 }

# user and assistant text of the main conversations since $since; tool calls, tool results and reminders left out
$out = New-Object System.Text.StringBuilder
$sessions = Get-ChildItem (Join-Path $userHome '.claude\projects\*\*.jsonl') |
    Where-Object { $_.LastWriteTimeUtc -gt $since -and $_.Directory.Name -notlike '*-cv-agent' }
foreach ($file in $sessions) {
    $header = $false
    foreach ($line in [IO.File]::ReadLines($file.FullName)) {
        if (-not ($line.Contains('"type":"user"') -or $line.Contains('"type":"assistant"'))) { continue }
        try { $entry = $line | ConvertFrom-Json } catch { continue }
        if ($entry.isMeta -or $entry.isSidechain -or -not $entry.timestamp) { continue }
        $when = [datetime]::Parse($entry.timestamp).ToUniversalTime()
        if ($when -le $since) { continue }
        $content = $entry.message.content
        $text = if ($content -is [string]) { $content } else { ($content | Where-Object { $_.type -eq 'text' } | ForEach-Object { $_.text }) -join "`n" }
        $text = [regex]::Replace("$text", '(?s)<system-reminder>.*?</system-reminder>', '').Trim()
        if (-not $text) { continue }
        if ($text.Length -gt $MaxChars) { $text = $text.Substring(0, $MaxChars) + ' [...]' }
        if (-not $header) { [void]$out.AppendLine("`n## Conversation in $($file.Directory.Name)"); $header = $true }
        $who = if ($entry.type -eq 'user') { 'ME' } else { 'CLAUDE' }
        [void]$out.AppendLine(("[{0:yyyy-MM-dd HH:mm}Z] {1}: {2}" -f $when, $who, $text))
    }
}
if ($out.Length -eq 0) {
    Set-Content -Path $state -Encoding ASCII -Value $started.ToString('o')
    Write-Log "since $($since.ToString('o')): no conversation"
    exit 0
}

$tmp = Join-Path $env:TEMP 'career-sweep'
New-Item -ItemType Directory -Force $tmp | Out-Null
$extract = Join-Path $tmp ("extract-{0:yyyyMMdd-HHmm}.md" -f $started)
[IO.File]::WriteAllText($extract, $out.ToString(), (New-Object System.Text.UTF8Encoding $false))

$prompt = @"
Nightly career sweep, employer folder '$folder'. $extract holds my Claude Code conversations on this PC since
$($since.ToString('yyyy-MM-dd HH:mm'))Z (my text and Claude's text only). Follow ~/cv-agent/rules/career-capture.md
and ~/cv-agent/CLAUDE.md. Find the decisions made, problems resolved and causes diagnosed there that are not already
in $folder/inbox/ or $folder/entries/, and add them as the rules say; mark an event [verified: <ref>] only when the
conversation names the PR, commit or ticket, else [recalled: nightly sweep, conversation of <date>]. Then commit and
push only those inbox files, as the rules allow. If nothing is new, change nothing. End with one line per draft
written or changed, or "nothing new".
"@

Push-Location $repo
try {
    $OutputEncoding = New-Object System.Text.UTF8Encoding $false
    # Windows PowerShell turns each stderr line of a program into an error record: with 'Stop', a mere warning
    # (sign-in expiry) would end the script before the log is written
    $ErrorActionPreference = 'Continue'
    $raw = $prompt | & $claude -p --model sonnet --no-session-persistence --add-dir $tmp `
        --allowedTools Read Glob Grep Write Edit 'Bash(git:*)' 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $result = ($raw | ForEach-Object { "$_" }) -join "`n"
} finally {
    Pop-Location
    Remove-Item $extract -Force -ErrorAction SilentlyContinue
}
Write-Log ("since {0}: {1} conversation(s), exit {2}`n{3}" -f $since.ToString('o'), @($sessions).Count, $code, $result.Trim())
if ($code -eq 0) { Set-Content -Path $state -Encoding ASCII -Value $started.ToString('o') }
exit $code
