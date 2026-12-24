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

-- Lista de musicas embutidas (alem das musicas carregadas via Cloudflare RemoteConfig.extraSongs)
SongLibrary.Songs = {
    {
        id = "Melancolicas::Lovely (Billie Eilish & Khalid)",
        title = "Lovely (Billie Eilish & Khalid)",
        artist = "Billie Eilish & Khalid",
        class = "Melancólicas",
        bpm = 115,
        difficulty = "Intermediário",
        sheet = [[
            C2@2+G2@2+E4:0.5 G4:0.5 B4:0.5 G4:0.5 E4:0.5 G4:0.5 B4:0.5 G4:0.5
            E2@2+B2@2+E4:0.5 G4:0.5 B4:0.5 G4:0.5 E4:0.5 G4:0.5 B4:0.5 G4:0.5
            B1@2+F#2@2+D#4:0.5 F#4:0.5 B4:0.5 F#4:0.5 D#4:0.5 F#4:0.5 B4:0.5 F#4:0.5
            E2@2+B2@2+E4:0.5 G4:0.5 B4:0.5 G4:0.5 E4:0.5 G4:0.5 B4:0.5 G4:0.5
            |
            C2@2+G2@2+C3@2+G4:1 F#4:0.5 E4:0.5 G4:1 F#4:0.5 E4:0.5
            E2@2+B2@2+E3@2+G4:1 F#4:0.5 E4:0.5 B3:2
            B1@2+F#2@2+B2@2+F#4:1 E4:0.5 D#4:0.5 F#4:1 E4:0.5 D#4:0.5
            E2@2+B2@2+E3@2+E4:1.5 G4:0.5 B4:2
            |
            C2@2+G2@2+E5:1 D5:0.5 B4:0.5 G4:1 B4:1
            E2@2+B2@2+B4:1 A4:0.5 G4:0.5 E4:2
            B1@2+F#2@2+F#4:1 G4:0.5 F#4:0.5 D#4:1 B3:1
            E1+B1+E2+G2+B2+E3+G3+B3:4~
        ]]
    }
}

return SongLibrary
