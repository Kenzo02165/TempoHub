# Rode este script 1 vez no PowerShell para registrar os 5 Slash Commands no seu Bot do Discord
param(
    [Parameter(Mandatory=$true)][string]$AppId,
    [Parameter(Mandatory=$true)][string]$BotToken
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$commands = @(
    @{
        name = "manutencao"
        description = "Pausa ou reativa o TempoHub para atualizacao"
        options = @(
            @{ name = "ativo"; description = "true para pausar, false para liberar"; type = 5; required = $true },
            @{ name = "mensagem"; description = "Mensagem exibida aos usuarios"; type = 3; required = $false }
        )
    },
    @{
        name = "addwallpaper"
        description = "Adiciona um novo wallpaper remoto ao TempoHub"
        options = @(
            @{ name = "nome"; description = "Nome do wallpaper"; type = 3; required = $true },
            @{ name = "url"; description = "Link direto da imagem (.jpg/.png)"; type = 3; required = $true }
        )
    },
    @{
        name = "addmusica"
        description = "Adiciona uma musica (Roblox Audio ID ou link .mp3) ao Player"
        options = @(
            @{ name = "titulo"; description = "Nome da musica"; type = 3; required = $true },
            @{ name = "fonte"; description = "Audio ID do Roblox ou URL .mp3"; type = 3; required = $true }
        )
    },
    @{
        name = "anuncio"
        description = "Atualiza a mensagem de anuncio do TempoHub"
        options = @(
            @{ name = "texto"; description = "Texto do anuncio"; type = 3; required = $true }
        )
    },
    @{
        name = "status"
        description = "Mostra o status atual do TempoHub"
    }
)

$body = $commands | ConvertTo-Json -Depth 6
$utf8Body = [System.Text.Encoding]::UTF8.GetBytes($body)

$headers = @{
    Authorization = "Bot $BotToken"
    "User-Agent" = "DiscordBot (https://tempohub-log.pvkis-pdc.workers.dev, 1.0)"
    "Content-Type" = "application/json; charset=utf-8"
}

$res = Invoke-RestMethod -Uri "https://discord.com/api/v10/applications/$AppId/commands" `
    -Method PUT `
    -Headers $headers `
    -Body $utf8Body

Write-Host "Comandos registrados com sucesso:" ($res.name -join ", ") -ForegroundColor Green
