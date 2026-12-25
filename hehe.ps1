# update_ip.ps1
# Publikus IP figyelő és Discord webhook értesítő

$webhookUrl = "https://discord.com/api/webhooks/1585367522138394634/i0Y3zOJGmWxQX3gRbUXqZfx82g_kI4rQAovqf-2yLrb-s8avpeaGIn6CDoO8ITW_NZUq"

# Publikus IP lekérése
try {
    $ip = (Invoke-RestMethod -Uri 'https://api.ipify.org?format=json').ip
} catch {
    Write-Host "Nem sikerült lekérni az IP-t: $_"
    exit 1
}

# Korábbi IP gyorsítótárból
$cacheFile = "$env:APPDATA\last_ip.txt"
$lastIp = if (Test-Path $cacheFile) { (Get-Content $cacheFile -Raw).Trim() } else { "" }

# Csak akkor küld, ha változott az IP
if ($ip -ne $lastIp) {
    $hostname = $env:COMPUTERNAME
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    $body = @{
        content = "**Szerver IP frissítés**`nGép: $hostname`nIP: $ip`nIdő: $timestamp"
    } | ConvertTo-Json

    try {
        Invoke-RestMethod -Uri $webhookUrl -Method Post -ContentType 'application/json' -Body $body
        Set-Content -Path $cacheFile -Value $ip
        Write-Host "IP elküldve: $ip"
    } catch {
        Write-Host "Nem sikerült elküldeni a webhookra: $_"
    }
} else {
    Write-Host "Nincs változás, nem küldünk üzenetet. ($ip)"
}
