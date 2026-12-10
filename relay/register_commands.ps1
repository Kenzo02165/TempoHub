# NAO cole este arquivo no PowerShell. Rode apenas a linha:
# powershell -ExecutionPolicy Bypass -File "CAMINHO\register_commands.ps1" -AppId "1580147083489316896" -BotToken "SEU_TOKEN" -GuildId "ID_DO_SERVIDOR"
# Registra os 17 Slash Commands do TempoHub v3.5
param(
    [Parameter(Mandatory=$true)][string]$AppId,
    [Parameter(Mandatory=$true)][string]$BotToken,
    [Parameter(Mandatory=$false)][string]$GuildId = ""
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
        name = "removerwallpaper"
        description = "Remove um wallpaper adicionado via Discord"
        options = @(
            @{ name = "nome"; description = "Nome exato do wallpaper"; type = 3; required = $true }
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
        name = "removermusica"
        description = "Remove uma musica adicionada via Discord"
        options = @(
            @{ name = "titulo"; description = "Titulo exato da musica"; type = 3; required = $true }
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
        name = "banir"
        description = "Bloqueia um usuario (nick, user KeyAuth ou HWID) na Blacklist"
        options = @(
            @{ name = "alvo"; description = "Nick do Roblox, usuario KeyAuth ou HWID"; type = 3; required = $true },
            @{ name = "motivo"; description = "Motivo do bloqueio"; type = 3; required = $false }
        )
    },
    @{
        name = "desbanir"
        description = "Remove um usuario ou HWID da Blacklist"
        options = @(
            @{ name = "alvo"; description = "Nick, usuario ou HWID para desbanir"; type = 3; required = $true }
        )
    },
    @{
        name = "versao"
        description = "Define a versao minima obrigatoria do TempoHub"
        options = @(
            @{ name = "minima"; description = "Ex: 3.2"; type = 3; required = $true },
            @{ name = "mensagem"; description = "Aviso de atualizacao"; type = 3; required = $false }
        )
    },
    @{
        name = "radio"
        description = "Toca uma musica sincronizada na Radio TempoHub para todos"
        options = @(
            @{ name = "titulo"; description = "Nome da musica na radio"; type = 3; required = $true },
            @{ name = "fonte"; description = "Roblox Audio ID ou link direto .mp3"; type = 3; required = $true }
        )
    },
    @{
        name = "changelog"
        description = "Publica uma nova nota de atualizacao no Launcher do TempoHub"
        options = @(
            @{ name = "nota"; description = "Ex: v3.4 - Chat privado e Nuvem"; type = 3; required = $true }
        )
    },
    @{
        name = "enquete"
        description = "Cria uma enquete ao vivo no menu do TempoHub (ou 'off' para fechar)"
        options = @(
            @{ name = "pergunta"; description = "Pergunta da enquete (ou 'off' para fechar)"; type = 3; required = $true },
            @{ name = "op1"; description = "Opcao 1 (ex: Sim)"; type = 3; required = $false },
            @{ name = "op2"; description = "Opcao 2 (ex: Nao)"; type = 3; required = $false }
        )
    },
    @{
        name = "mutar"
        description = "Silencia um usuario no Chat Privado do TempoHub"
        options = @(
            @{ name = "alvo"; description = "Usuario KeyAuth ou HWID"; type = 3; required = $true },
            @{ name = "motivo"; description = "Motivo"; type = 3; required = $false }
        )
    },
    @{
        name = "desmutar"
        description = "Libera um usuario silenciado no chat"
        options = @(
            @{ name = "alvo"; description = "Usuario KeyAuth ou HWID"; type = 3; required = $true }
        )
    },
    @{
        name = "limparchat"
        description = "Limpa todas as mensagens do Chat Privado do TempoHub"
    },
    @{
        name = "online"
        description = "Mostra quem esta usando o TempoHub agora"
    },
    @{
        name = "status"
        description = "Mostra o status completo do TempoHub"
    }
)

$body = $commands | ConvertTo-Json -Depth 6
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

Write-Host "Comandos registrados com sucesso:" ($res.name -join ", ") -ForegroundColor Green
