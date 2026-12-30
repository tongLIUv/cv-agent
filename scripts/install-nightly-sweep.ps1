# Registers the nightly career sweep in Windows Task Scheduler for the current user (no admin needed).
# 19:30 every day; a run missed because the PC was off starts at the next logon, and covers everything since the
# last successful run.
$script = Join-Path $env:USERPROFILE 'cv-agent\scripts\nightly-sweep.ps1'
$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`""
$trigger = New-ScheduledTaskTrigger -Daily -At '19:30'
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) -MultipleInstances IgnoreNew
Register-ScheduledTask -TaskName 'Career nightly sweep' -Action $action -Trigger $trigger -Settings $settings `
    -Description 'Drafts missed career events from the day''s Claude Code conversations into ~/cv-agent' -Force
