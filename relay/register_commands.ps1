# NAO cole este arquivo no PowerShell. Rode apenas a linha:
# powershell -ExecutionPolicy Bypass -File "C:\Users\pvkis\.gemini\antigravity\brain\a8aaa8b6-3375-47b3-9d33-c63bf6f7d096\scratch\TempoHub\relay\register_commands.ps1" -AppId "1580147083489316896" -BotToken "SEU_TOKEN" -GuildId "ID_DO_SERVIDOR"
# Registra apenas o comando /painel (Components v2 com todos os botoes e formularios!)
param(
    [Parameter(Mandatory=$true)][string]$AppId,
    [Parameter(Mandatory=$true)][string]$BotToken,
    [Parameter(Mandatory=$false)][string]$GuildId = ""
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$commands = @(
    @{
        name = "painel"
        description = "Abre o Painel Interativo (Components v2) de controle do TempoHub"
    }
)

$body = ConvertTo-Json -InputObject $commands -Depth 6
$utf8Body = [System.Text.Encoding]::UTF8.GetBytes($body)

$headers = @{
    Authorization = "Bot $BotToken"
    "User-Agent" = "DiscordBot (https://tempohub-log.pvkis-pdc.workers.dev, 1.0)"
    "Content-Type" = "application/json; charset=utf-8"
}

$uri = if ($GuildId -ne "") {
    "https://discord.com/api/v10/applications/$AppId/guilds/$GuildId/commands"
} else {
    "https://discord.com/api/v10/applications/$AppId/commands"
}

$res = Invoke-RestMethod -Uri $uri `
    -Method PUT `
    -Headers $headers `
    -Body $utf8Body

Write-Host "Comando registrado com sucesso:" ($res.name -join ", ") -ForegroundColor Green
