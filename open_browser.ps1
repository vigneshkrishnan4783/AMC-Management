$chromePaths = @(
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)

$targetUrl = "http://localhost:8080/"

$found = $false
foreach ($p in $chromePaths) {
    if (Test-Path $p) {
        Write-Output "Launching Chrome: $p"
        Start-Process $p -ArgumentList $targetUrl
        $found = $true
        break
    }
}

if (-not $found) {
    Write-Output "Launching default system browser..."
    Start-Process $targetUrl
}
