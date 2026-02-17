# =========================================================================================
# SUKI NETWORK DIAGNOSTICS TOOL
# -----------------------------------------------------------------------------------------
# PRIVACY NOTICE: This script collects network statistics only (latency, jitter, and route).
# It does NOT collect any personal data, files, or browsing history.
#
# SECURITY NOTICE: This script runs entirely in User Mode. It does not require 
# Administrative privileges, making it safe for non-technical users to execute.
# Before start of the script allow execution by running in terminal:
# Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#
# COMPATIBILITY: Microsoft Windows 10 & 11
# =========================================================================================

$Target = "suki-server.suki.ai"
$LogDir = "$home/Downloads"
$FileTimeStamp = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = "$LogDir/Suki_Network_Diagnostics_Log_$FileTimeStamp.txt"
$DurationMinutes = 30
$EndTime = (Get-Date).AddMinutes($DurationMinutes)
$TraceRouteIntervalSeconds = 300 

# Ensure log directory exists
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir | Out-Null
}

"=====================================================" | Out-File $LogFile
"SUKI NETWORK VOICE-OPTIMIZED DIAGNOSTICS REPORT" | Out-File $LogFile -Append
"Start Time: $(Get-Date)" | Out-File $LogFile -Append
"Target Domain: $Target" | Out-File $LogFile -Append
"=====================================================" | Out-File $LogFile -Append

Write-Host "Diagnostics started. Saving results to $LogFile. Please keep this window open." -ForegroundColor Cyan
Write-Host "The script will run for $DurationMinutes minutes and will finish at: $($EndTime.ToString('HH:mm:ss'))" -ForegroundColor Yellow

$LastTraceTime = (Get-Date).AddSeconds(-$TraceRouteIntervalSeconds)

while ((Get-Date) -lt $EndTime) {
    $CurrentTime = Get-Date
    $MinutesRemaining = [math]::Ceiling(($EndTime - $CurrentTime).TotalMinutes)
    
    # 1. Periodic TraceRoute and Progress Message (Every 5 Minutes)
    if (($CurrentTime - $LastTraceTime).TotalSeconds -ge $TraceRouteIntervalSeconds) {
        # Print progress message to console
        if ($MinutesRemaining -lt $DurationMinutes) {
            Write-Host "$MinutesRemaining minutes remaining until the end of the test, please keep this window open. You may continue your regular work during remaining time." -ForegroundColor Green
        }
        
        $TraceStamp = $CurrentTime.ToString("HH:mm:ss")
        "[$TraceStamp] REFRESHING NETWORK PATH (TraceRoute):" | Out-File $LogFile -Append
        tracert -d $Target >> $LogFile
        $LastTraceTime = $CurrentTime
        "LOGGING ACTIVE PERFORMANCE (VoIP Jitter & Loss):" | Out-File $LogFile -Append
        "Time | Latency | Result" | Out-File $LogFile -Append
    }

    # 2. High-Frequency Test-Connection (Simulating VoIP Packets every 500ms)
    $LoopTimeStamp = $CurrentTime.ToString("HH:mm:ss")
    try {
        $Ping = Test-Connection -ComputerName $Target -Count 1 -ErrorAction Stop
        $Latency = $Ping.ResponseTime
        "$LoopTimeStamp | $($Latency)ms | Success" | Out-File $LogFile -Append
    }
    catch {
        "$LoopTimeStamp | ERR | Request Timed Out (Packet Loss)" | Out-File $LogFile -Append
    }

    Start-Sleep -Milliseconds 500
}

"=====================================================" | Out-File $LogFile -Append
"End Time: $(Get-Date)" | Out-File $LogFile -Append
"Report Complete. Location: $LogFile" | Out-File $LogFile -Append
Write-Host "The network test is now complete. Please reply to email from Suki Support (support@suki.ai) attaching the file in your Downloads folder $LogFile . Thank you so much!" -ForegroundColor Green
