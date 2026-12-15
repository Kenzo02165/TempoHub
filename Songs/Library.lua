local SongLibrary = {}

SongLibrary.Classes = {
    "Melancólicas",
    "Nostálgicas",
    "Anime & Jogos",
    "Clássicas",
    "Pop & Rock",
    "Natal",
    "Custom"
}

-- Lista vazia por padrao: todas as musicas sao carregadas dinamicamente
-- via Cloudflare (RemoteConfig.extraSongs) a partir do Painel Admin do site.
SongLibrary.Songs = {}

return SongLibrary
