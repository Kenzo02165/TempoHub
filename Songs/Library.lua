local SongLibrary = {}

SongLibrary.Classes = {
    "Anime",
    "Melancólicas",
    "Nostálgicas",
    "Clássicas",
    "Pop & Rock",
    "Natal",
    "Custom"
}

-- Lista de musicas embutidas (alem das musicas carregadas via Cloudflare RemoteConfig.extraSongs)
SongLibrary.Songs = {
    -- =========================================================================
    -- ANIME
    -- =========================================================================
    {
        id = "Anime::Unravel (Tokyo Ghoul)",
        title = "Unravel (Tokyo Ghoul)",
        artist = "TK from Ling tosite sigure",
        class = "Anime",
        bpm = 132,
        difficulty = "Avançado",
        sheet = [[
            Bb2@2+F3@2+Bb4:0.5 C5:0.5 Bb4:0.5 A4:0.5 G4:1.5 _:0.5
            C3@2+G3@2+C5:0.5 Bb4:0.5 A4:0.5 G4:0.5 F4:1.5 _:0.5
            D2@2+A2@2+F4:0.5 F4:0.5 E4:0.5 D4:0.5 F4:1 G4:1
            G2@2+D3@2+G4:1.5 F4:0.5 D4:2
            |
            Bb2@2+F3@2+D5:0.5 D5:0.5 C5:0.5 Bb4:0.5 C3@2+G3@2+C5:1 A4:1
            D2@2+A2@2+A4:0.5 G4:0.5 F4:0.5 G4:0.5 A4:2
            G2@2+D3@2+Bb4:0.5 C5:0.5 Bb4:0.5 A4:0.5 G4:1 F4:1
            Eb2@2+Bb2@2+G4:1 F4:0.5 Eb4:0.5 D4:2
            G1+D2+G2+Bb2+D3+G3+Bb3:3.5~
        ]]
    },
    {
        id = "Anime::Blue Bird (Naruto Shippuden)",
        title = "Blue Bird (Naruto Shippuden)",
        artist = "Ikimonogakari",
        class = "Anime",
        bpm = 152,
        difficulty = "Intermediário",
        sheet = [[
            C#2@2+G#2@2+G#4:0.5 B4:0.5 C#5:1 B4:0.5 G#4:0.5 F#4:1
            A2@2+E3@2+E4:0.5 F#4:0.5 G#4:1 F#4:0.5 E4:0.5 C#4:1
            B1@2+F#2@2+F#4:0.5 G#4:0.5 B4:1 G#4:0.5 F#4:0.5 E4:1
            C#2@2+G#2@2+G#4:1.5 F#4:0.5 G#4:2
            |
            A2@2+E3@2+A4:0.5 B4:0.5 C#5:1 B4:0.5 A4:0.5 G#4:1
            B1@2+F#2@2+F#4:0.5 G#4:0.5 B4:1 G#4:0.5 F#4:0.5 E4:1
            C#1+G#1+C#2+E2+G#2+C#3+E3:3.5~
        ]]
    },
    {
        id = "Anime::Sadness and Sorrow (Naruto)",
        title = "Sadness and Sorrow (Naruto)",
        artist = "Toshio Masuda",
        class = "Anime",
        bpm = 76,
        difficulty = "Fácil / Intermediário",
        sheet = [[
            E2@2+B2@2+E4:1 G4:0.5 A4:0.5 B4:2
            C2@2+G2@2+E4:1 G4:0.5 A4:0.5 G4:2
            D2@2+A2@2+D4:1 F#4:0.5 G4:0.5 A4:1.5 G4:0.5
            B1@2+F#2@2+F#4:1 E4:0.5 D4:0.5 E4:2
            |
            E2@2+B2@2+B4:1 C5:0.5 B4:0.5 A4:1 G4:1
            C2@2+G2@2+A4:1 B4:0.5 A4:0.5 G4:1 E4:1
            D2@2+A2@2+F#4:1 G4:0.5 F#4:0.5 D4:2
            E1+B1+E2+G2+B2+E3+G3:3.5~
        ]]
    },
    {
        id = "Anime::Gurenge (Demon Slayer)",
        title = "Gurenge (Demon Slayer)",
        artist = "LiSA",
        class = "Anime",
        bpm = 135,
        difficulty = "Intermediário",
        sheet = [[
            E2@2+B2@2+E4:0.5 G4:0.5 A4:0.5 B4:1 A4:0.5 G4:0.5 E4:0.5
            C2@2+G2@2+E4:0.5 G4:0.5 A4:0.5 B4:1 C5:0.5 B4:0.5 A4:0.5
            D2@2+A2@2+D5:1 C5:0.5 B4:0.5 A4:1 G4:1
            E2@2+B2@2+B4:1.5 A4:0.5 G4:2
            |
            C2@2+G2@2+G4:0.5 A4:0.5 B4:1 D5:1 C5:1
            D2@2+A2@2+B4:0.5 A4:0.5 G4:1 F#4:1 D4:1
            E1+B1+E2+G2+B2+E3+G3+B3:3.5~
        ]]
    },
    {
        id = "Anime::Giorno's Theme (JoJo)",
        title = "Giorno's Theme (Il Vento D'oro)",
        artist = "Yugo Kanno",
        class = "Anime",
        bpm = 135,
        difficulty = "Avançado",
        sheet = [[
            B2@1+F#3@1+B4:0.75 D5:0.25 B4:0.5 A4:0.5 B4:0.5 C#5:0.5 D5:0.5 E5:0.5
            G2@1+D3@1+F#5:0.75 D5:0.25 B4:0.5 A4:0.5 F#4:0.5 A4:0.5 B4:0.5 D5:0.5
            E2@1+B2@1+E5:0.75 D5:0.25 C#5:0.5 B4:0.5 A4:0.5 G4:0.5 F#4:0.5 E4:0.5
            F#2@1+C#3@1+F#4:1 A#4:1 C#5:1 F#5:1
            B1+F#2+B2+D3+F#3+B3+D4:3~
        ]]
    },
    {
        id = "Anime::A Cruel Angel's Thesis (Evangelion)",
        title = "A Cruel Angel's Thesis (Evangelion)",
        artist = "Yoko Takahashi",
        class = "Anime",
        bpm = 128,
        difficulty = "Intermediário",
        sheet = [[
            C2@2+G2@2+C4:1 Eb4:1 F4:0.75 Eb4:0.25 F4:1
            Ab1@2+Eb2@2+F4:0.5 F4:0.5 Bb4:0.5 Ab4:0.5 G4:0.5 F4:0.5 G4:1
            C2@2+G2@2+G4:1 Bb4:1 C5:0.75 F4:0.25 Eb4:1
            Bb1@2+F2@2+Bb4:0.5 Bb4:0.5 G4:0.5 Bb4:0.5 Bb4:0.5 C5:1.5
            C2+G2+C3+Eb3+G3+C4:3.5~
        ]]
    },
    {
        id = "Anime::Sparkle (Your Name)",
        title = "Sparkle (Kimi no Na wa)",
        artist = "RADWIMPS",
        class = "Anime",
        bpm = 114,
        difficulty = "Avançado",
        sheet = [[
            F#2@2+C#3@2+F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25 F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25
            D#2@2+A#2@2+F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25 F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25
            B1@2+F#2@2+F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25 F#4:0.25 G#4:0.25 A#4:0.25 C#5:0.25
            C#2@2+G#2@2+F4:0.5 G#4:0.5 C#5:1 B4:0.5 A#4:0.5
            F#1+C#2+F#2+A#2+C#3+F#3:4~
        ]]
    },
    {
        id = "Anime::L's Theme (Death Note)",
        title = "L's Theme (Death Note)",
        artist = "Hideki Taniuchi",
        class = "Anime",
        bpm = 118,
        difficulty = "Fácil / Intermediário",
        sheet = [[
            E4:0.5 B4:0.5 G4:0.5 A4:0.5 F#4:0.5 G4:0.5 E4:0.5 F#4:0.5
            E2@1+E4:0.5 B4:0.5 G4:0.5 A4:0.5 F#4:0.5 G4:0.5 E4:0.5 F#4:0.5
            C2@1+E4:0.5 B4:0.5 G4:0.5 A4:0.5 D2@1+F#4:0.5 G4:0.5 E4:0.5 F#4:0.5
            E1+B1+E2+G2+B2+E3:3.5~
        ]]
    },
    {
        id = "Anime::Shinzou wo Sasageyo (Attack on Titan)",
        title = "Shinzou wo Sasageyo (AoT)",
        artist = "Linked Horizon",
        class = "Anime",
        bpm = 148,
        difficulty = "Avançado",
        sheet = [[
            D2@2+A2@2+D4:0.5 E4:0.5 F4:1 E4:0.5 D4:0.5 A4:1
            Bb1@2+F2@2+Bb4:0.5 A4:0.5 G4:1 F4:0.5 E4:0.5 D4:1
            C2@2+G2@2+E4:0.5 F4:0.5 G4:1 A4:0.5 Bb4:0.5 C5:1
            A1@2+E2@2+A4:1.5 G#4:0.5 A4:2
            D1+A1+D2+F2+A2+D3+F3:3.5~
        ]]
    },

    -- =========================================================================
    -- MELANCÓLICAS & FAMOSAS DE PIANO
    -- =========================================================================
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
    },
    {
        id = "Melancolicas::River Flows in You",
        title = "River Flows in You",
        artist = "Yiruma",
        class = "Melancólicas",
        bpm = 82,
        difficulty = "Intermediário",
        sheet = [[
            F#2@2+C#3@2+A4:0.5 G#4:0.5 A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D4:0.5
            D2@2+A2@2+A4:0.5 G#4:0.5 A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D4:0.5
            A2@2+E3@2+A4:0.25 B4:0.25 C#5:0.5 B4:0.5 A4:0.5 G#4:0.5 E4:1
            E2@2+B2@2+E4:0.5 F#4:0.5 G#4:0.5 A4:0.5 B4:1 E4:1
            F#1+C#2+F#2+A2+C#3+F#3+A3:4~
        ]]
    },
    {
        id = "Melancolicas::Golden Hour",
        title = "Golden Hour (Piano)",
        artist = "JVKE",
        class = "Melancólicas",
        bpm = 94,
        difficulty = "Avançado",
        sheet = [[
            A2@2+E3@2+C#4:0.25 E4:0.25 A4:0.25 C#5:0.25 E4:0.25 A4:0.25 C#5:0.25 E5:0.25
            G#2@2+E3@2+B3:0.25 E4:0.25 G#4:0.25 B4:0.25 E4:0.25 G#4:0.25 B4:0.25 E5:0.25
            F#2@2+C#3@2+A3:0.25 C#4:0.25 F#4:0.25 A4:0.25 C#4:0.25 F#4:0.25 A4:0.25 C#5:0.25
            D2@2+A2@2+F#3:0.25 A3:0.25 D4:0.25 F#4:0.25 A3:0.25 D4:0.25 F#4:0.25 A4:0.25
            A2+E3+A3+C#4+E4+A4:3.5~
        ]]
    },
    {
        id = "Melancolicas::505",
        title = "505 (Melancholic Piano)",
        artist = "Arctic Monkeys",
        class = "Melancólicas",
        bpm = 140,
        difficulty = "Intermediário",
        sheet = [[
            D2@4+A2@4+D3@4+F4:1 A4:0.5 A4:0.5 G4:1 F4:1
            E2@4+B2@4+E3@4+E4:1.5 G4:0.5 G4:1 E4:1
            D2@4+A2@4+F4:0.5 F4:0.5 A4:0.5 A4:0.5 G4:1 F4:0.5 E4:0.5
            E2@4+B2@4+G4:1 E4:0.5 E4:0.5 D4:1 E4:1
            D2+A2+D3+F3+A3+D4+F4+A4:4~
        ]]
    },

    -- =========================================================================
    -- CLÁSSICAS FAMOSAS DE PIANO
    -- =========================================================================
    {
        id = "Classicas::Fur Elise",
        title = "Für Elise",
        artist = "Ludwig van Beethoven",
        class = "Clássicas",
        bpm = 120,
        difficulty = "Intermediário",
        sheet = [[
            E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A2@2+E3@2+A3@2+A4:1 C4:0.5 E4:0.5 A4:0.5
            E2@2+E3@2+G#3@2+B4:1 E4:0.5 G#4:0.5 B4:0.5
            A2@2+E3@2+A3@2+C5:1 E4:0.5 E5:0.5 D#5:0.5
            E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A1+E2+A2+C3+E3+A3+C4+A4:3~
        ]]
    },
    {
        id = "Classicas::Moonlight Sonata (1st Movement)",
        title = "Moonlight Sonata (1st Mvt)",
        artist = "Ludwig van Beethoven",
        class = "Clássicas",
        bpm = 62,
        difficulty = "Intermediário",
        sheet = [[
            C#2@2+C#3@2+G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5
            B1@2+B2@2+G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5 G#3:0.5 C#4:0.5 E4:0.5
            A1@2+A2@2+A3:0.5 C#4:0.5 E4:0.5 A3:0.5 C#4:0.5 E4:0.5 F#1@2+F#2@2+A3:0.5 D4:0.5 F#4:0.5 A3:0.5 D4:0.5 F#4:0.5
            C#1+G#1+C#2+G#2+C#3+E3+G#3:4~
        ]]
    },
    {
        id = "Classicas::Clair de Lune",
        title = "Clair de Lune",
        artist = "Claude Debussy",
        class = "Clássicas",
        bpm = 66,
        difficulty = "Avançado",
        sheet = [[
            F2@2+A2@2+F4:1.5 A4:1.5 F4:1.5
            Db2@2+Ab2@2+F4:0.5 Gb4:0.5 F4:1 Eb4:1.5
            Gb2@2+Bb2@2+Eb4:0.5 F4:0.5 Eb4:1 Db4:1.5
            Db1+Ab1+Db2+F2+Ab2+Db3+F3:4~
        ]]
    },
    {
        id = "Classicas::Nuvole Bianche",
        title = "Nuvole Bianche",
        artist = "Ludovico Einaudi",
        class = "Clássicas",
        bpm = 74,
        difficulty = "Intermediário",
        sheet = [[
            F2@2+C3@2+Ab4:1 Bb4:0.5 C5:1.5 Bb4:1
            Db2@2+Ab2@2+Ab4:1 Bb4:0.5 C5:1.5 Ab4:1
            Ab1@2+Eb2@2+Eb4:1 F4:0.5 Ab4:1.5 Bb4:1
            Eb2@2+Bb2@2+G4:1.5 F4:0.5 Eb4:2
            F1+C2+F2+Ab2+C3+F3+Ab3:4~
        ]]
    },
    {
        id = "Classicas::Interstellar (Cornfield Chase)",
        title = "Interstellar - Cornfield Chase",
        artist = "Hans Zimmer",
        class = "Clássicas",
        bpm = 92,
        difficulty = "Intermediário",
        sheet = [[
            F2@2+C3@2+A4:0.5 E4:0.5 A4:0.5 E4:0.5 A4:0.5 E4:0.5 A4:0.5 E4:0.5
            G2@2+D3@2+B4:0.5 E4:0.5 B4:0.5 E4:0.5 B4:0.5 E4:0.5 B4:0.5 E4:0.5
            A2@2+E3@2+C5:0.5 E4:0.5 C5:0.5 E4:0.5 C5:0.5 E4:0.5 C5:0.5 E4:0.5
            G2@2+D3@2+B4:0.5 E4:0.5 B4:0.5 E4:0.5 A4:0.5 E4:0.5 G4:0.5 E4:0.5
            A1+E2+A2+C3+E3+A3+C4+E4+A4:4~
        ]]
    },
    {
        id = "Anime::Idol (Oshi no Ko)",
        title = "Idol (Oshi no Ko)",
        artist = "YOASOBI",
        class = "Anime",
        bpm = 166,
        difficulty = "Avançado",
        sheet = [[
            C#2@1+G#2@1+C#4:0.5 F4:0.5 G#4:0.5 C#5:0.5 C5:0.5 G#4:0.5 F4:0.5 G#4:0.5
            A1@1+E2@1+A4:0.5 G#4:0.5 F#4:0.5 E4:0.5 F#4:0.5 G#4:0.5 A4:0.5 B4:0.5
            B1@1+F#2@1+C#5:0.5 B4:0.5 A4:0.5 G#4:0.5 F#4:0.5 G#4:0.5 A4:0.5 B4:0.5
            C#2+G#2+C#3+F3+G#3+C#4:3~
        ]]
    },
    {
        id = "Anime::Suzume (Suzume no Tojimari)",
        title = "Suzume (Suzume no Tojimari)",
        artist = "RADWIMPS ft. Toaka",
        class = "Anime",
        bpm = 78,
        difficulty = "Fácil / Intermediário",
        sheet = [[
            D2@2+A2@2+F4:1 E4:0.5 D4:0.5 A4:2
            Bb1@2+F2@2+D4:1 E4:0.5 F4:0.5 G4:2
            C2@2+G2@2+E4:1 F4:0.5 G4:0.5 A4:1.5 G4:0.5
            D2@2+A2@2+F4:1 E4:0.5 D4:0.5 D4:2
            D1+A1+D2+F2+A2+D3+F3:3.5~
        ]]
    },
    {
        id = "Anime::Kaikai Kitan (Jujutsu Kaisen)",
        title = "Kaikai Kitan (Jujutsu Kaisen)",
        artist = "Eve",
        class = "Anime",
        bpm = 185,
        difficulty = "Avançado",
        sheet = [[
            E2@1+B2@1+E4:0.5 G4:0.5 B4:0.5 E5:0.5 D5:0.5 B4:0.5 G4:0.5 B4:0.5
            C2@1+G2@1+C5:0.5 B4:0.5 A4:0.5 G4:0.5 A4:0.5 B4:0.5 C5:0.5 D5:0.5
            D2@1+A2@1+E5:0.5 D5:0.5 C5:0.5 B4:0.5 A4:0.5 G4:0.5 F#4:0.5 D4:0.5
            E1+B1+E2+G2+B2+E3+G3:3~
        ]]
    },
    {
        id = "Anime::Crossing Field (Sword Art Online)",
        title = "Crossing Field (SAO)",
        artist = "LiSA",
        class = "Anime",
        bpm = 179,
        difficulty = "Avançado",
        sheet = [[
            F#2@1+C#3@1+F#4:0.5 G#4:0.5 A4:1 G#4:0.5 F#4:0.5 E4:1
            D2@1+A2@1+D4:0.5 E4:0.5 F#4:1 E4:0.5 D4:0.5 C#4:1
            E2@1+B2@1+E4:0.5 F#4:0.5 G#4:1 A4:0.5 B4:0.5 C#5:1
            F#1+C#2+F#2+A2+C#3+F#3:3~
        ]]
    },
    {
        id = "Anime::Silhouette (Naruto Shippuden)",
        title = "Silhouette (Naruto Shippuden)",
        artist = "KANA-BOON",
        class = "Anime",
        bpm = 183,
        difficulty = "Intermediário",
        sheet = [[
            D2@1+A2@1+D5:0.5 D5:0.5 C#5:0.5 B4:0.5 A4:1 F#4:1
            G2@1+D3@1+B4:0.5 B4:0.5 A4:0.5 G4:0.5 F#4:1 D4:1
            A2@1+E3@1+E4:0.5 F#4:0.5 G4:0.5 A4:0.5 B4:1 C#5:1
            D1+A1+D2+F#2+A2+D3+F#3:3~
        ]]
    },
    {
        id = "Classicas::Mariage d'Amour",
        title = "Mariage d'Amour",
        artist = "Paul de Senneville",
        class = "Clássicas",
        bpm = 74,
        difficulty = "Avançado",
        sheet = [[
            G2@2+D3@2+Bb4:0.5 A4:0.5 Bb4:0.5 G4:0.5 D4:1 Bb4:1
            C2@2+G2@2+Eb5:0.5 D5:0.5 Eb5:0.5 C5:0.5 G4:1 Eb5:1
            F2@2+C3@2+D5:0.5 C5:0.5 D5:0.5 Bb4:0.5 F4:1 D5:1
            Bb1@2+F2@2+C5:0.5 Bb4:0.5 A4:0.5 G4:0.5 F#4:1 D4:1
            G1+D2+G2+Bb2+D3+G3:4~
        ]]
    },
    {
        id = "Classicas::Canon in D",
        title = "Canon in D",
        artist = "Johann Pachelbel",
        class = "Clássicas",
        bpm = 84,
        difficulty = "Intermediário",
        sheet = [[
            D2@2+A2@2+F#4:2 A1@2+E2@2+E4:2
            B1@2+F#2@2+D4:2 F#1@2+C#2@2+C#4:2
            G1@2+D2@2+B3:2 D1@2+A1@2+A3:2
            G1@2+D2@2+B3:2 A1@2+E2@2+C#4:2
            D2+A2+D3+F#3+A3+D4+F#4:3~
        ]]
    },
    {
        id = "Classicas::Experience",
        title = "Experience",
        artist = "Ludovico Einaudi",
        class = "Clássicas",
        bpm = 96,
        difficulty = "Intermediário",
        sheet = [[
            F#2@2+C#3@2+A4:0.5 C#4:0.5 F#4:0.5 C#4:0.5 A4:0.5 C#4:0.5 F#4:0.5 C#4:0.5
            D2@2+A2@2+A4:0.5 D4:0.5 F#4:0.5 D4:0.5 A4:0.5 D4:0.5 F#4:0.5 D4:0.5
            A2@2+E3@2+A4:0.5 E4:0.5 C#4:0.5 E4:0.5 A4:0.5 E4:0.5 C#4:0.5 E4:0.5
            E2@2+B2@2+G#4:0.5 E4:0.5 B3:0.5 E4:0.5 G#4:0.5 E4:0.5 B3:0.5 E4:0.5
            F#1+C#2+F#2+A2+C#3+F#3+A3:4~
        ]]
    },
    {
        id = "Classicas::Rush E (Speed Challenge)",
        title = "Rush E (Speed Challenge)",
        artist = "Sheet Music Boss",
        class = "Clássicas",
        bpm = 190,
        difficulty = "Virtuoso",
        sheet = [[
            E4:0.25 E4:0.25 E4:0.25 E4:0.25 E4:0.25 E4:0.25 E4:0.25 E4:0.25
            E4:0.25 F4:0.25 E4:0.25 D#4:0.25 E4:0.5 C4:0.5 B3:0.5 A3:0.5
            E2@1+E4:0.25 E4:0.25 E4:0.25 E4:0.25 F4:0.25 E4:0.25 D#4:0.25 E4:0.25
            A1+E2+A2+C3+E3+A3+C4+E4:2.5~
        ]]
    }
}

return SongLibrary
