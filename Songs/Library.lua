local SongLibrary = {}

SongLibrary.Classes = {
    "Natal",
    "Desenhos",
    "Melancólicas",
    "Anime & Jogos",
    "Clássicas"
}

SongLibrary.Songs = {}

local function add(song)
    song.id = song.id or (song.class .. "::" .. song.title)
    table.insert(SongLibrary.Songs, song)
end

-- =========================================================================
-- NATAL (ESPECIAL DE FIM DE ANO)
-- =========================================================================
add({
    title = "Jingle Bells (Jazz Piano)",
    artist = "James Lord Pierpont",
    class = "Natal",
    bpm = 132,
    difficulty = "Intermediário",
    sheet = [[
        C3@1+E4:0.5 E4:0.5 E4:1 G2@1+E4:0.5 E4:0.5 E4:1
        C3@1+E4:0.5 G4:0.5 C4:0.75 D4:0.25 E4:2
        F2@1+F4:0.5 F4:0.5 F4:0.75 F4:0.25 C3@1+F4:0.5 E4:0.5 E4:0.5 E4:0.25 E4:0.25
        G2@1+E4:0.5 D4:0.5 D4:0.5 E4:0.5 D4:1 G4:1
        |
        C3@1+E4:0.5 E4:0.5 E4:1 G2@1+E4:0.5 E4:0.5 E4:1
        C3@1+E4:0.5 G4:0.5 C4:0.75 D4:0.25 E4:2
        F2@1+F4:0.5 F4:0.5 F4:0.75 F4:0.25 C3@1+F4:0.5 E4:0.5 E4:0.5 E4:0.25 E4:0.25
        G2@1+G4:0.5 G4:0.5 F4:0.5 D4:0.5 C2+G2+C3+E3+G3+C4:2.5~
    ]]
})

add({
    title = "Carol of the Bells",
    artist = "Mykola Leontovych",
    class = "Natal",
    bpm = 148,
    difficulty = "Avançado",
    sheet = [[
        E4:1 D4:0.5 E4:0.5 C4:1 E4:1 D4:0.5 E4:0.5 C4:1
        A2@1.5+E4:1 D4:0.5 E4:0.5 C4:1 G2@1.5+E4:1 D4:0.5 E4:0.5 C4:1
        F2@1.5+E4:1 D4:0.5 E4:0.5 C4:1 E2@1.5+E4:1 D4:0.5 E4:0.5 C4:1
        |
        A2@1.5+A4:1 G4:0.5 A4:0.5 F4:1 G2@1.5+G4:1 F4:0.5 G4:0.5 E4:1
        F2@1.5+F4:1 E4:0.5 F4:0.5 D4:1 E2@1.5+E4:1 D4:0.5 E4:0.5 C4:1
        A2@1.5+C5:1 B4:0.5 A4:0.5 G4:1 F4:1 E4:0.5 D4:0.5 C4:1
        A1+E2+A2+C3+E3+A3+C4+E4:3~
    ]]
})

add({
    title = "Last Christmas",
    artist = "Wham!",
    class = "Natal",
    bpm = 108,
    difficulty = "Fácil / Intermediário",
    sheet = [[
        C3@2+G3@2+E4@2+G4:1.5 G4:0.5 F4:1.5 C4:0.5
        A2@2+E3@2+C4@2+G4:0.5 G4:0.5 A4:0.5 F4:1.5 _:1
        D2@2+A2@2+F3@2+F4:1 F4:0.5 E4:0.5 F4:0.5 E4:0.5 D4:1
        G2@2+D3@2+B3@2+D4:1 E4:0.5 F4:0.5 E4:1.5 C4:0.5
        C2+G2+C3+E3+G3+C4:3~
    ]]
})

add({
    title = "All I Want for Christmas Is You",
    artist = "Mariah Carey",
    class = "Natal",
    bpm = 150,
    difficulty = "Avançado",
    sheet = [[
        G2@2+B3@2+D4@2+G4:1 B4:1 D5:1 F#5:0.5 E5:0.5
        G2@2+C4@2+E4@2+D5:1.5 B4:0.5 G4:2
        C3@2+E4@2+G4@2+C5:1 E5:1 G5:1 F#5:0.5 E5:0.5
        D2@2+F#3@2+A3@2+D5:1.5 C5:0.5 A4:2
        G2+D3+G3+B3+D4+G4:3~
    ]]
})

-- =========================================================================
-- DESENHOS
-- =========================================================================
add({
    title = "Gravity Falls - Main Theme",
    artist = "Brad Breeck",
    class = "Desenhos",
    bpm = 160,
    difficulty = "Avançado",
    sheet = [[
        D3@1+D4:0.5 F4:0.5 A4:0.5 D5:0.5 F4:0.5 A4:0.5 D5:0.5 A4:0.5
        D3@1+D4:0.5 F4:0.5 A4:0.5 D5:0.5 F4:0.5 A4:0.5 D5:0.5 A4:0.5
        Bb2@1+Bb3:0.5 D4:0.5 F4:0.5 Bb4:0.5 D4:0.5 F4:0.5 Bb4:0.5 F4:0.5
        A2@1+A3:0.5 C#4:0.5 E4:0.5 A4:0.5 C#4:0.5 E4:0.5 A4:0.5 E4:0.5
        |
        D2@2+D3@2+D4:1.5 E4:0.5 F2@2+F3@2+F4:2
        A2@2+A3@2+A4:0.75 G4:0.75 A4:0.5 C3@2+C4@2+C4:2
        D2@2+D3@2+D4:1.5 E4:0.5 F2@2+F3@2+F4:2
        E2@2+E3@2+E4:1 G4:1 A4:1 G4:0.5 F4:0.5
        |
        D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
        Bb2@1+Bb3@1+A4:0.5 A4:0.5 F3@1+A4:0.5 G4:0.5 Bb2@1+A4:0.5 G4:0.5 F3@1+F4:1
        D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
        A2@1+A3@1+A4:0.5 A4:0.5 E3@1+A4:0.5 C#5:0.5 A2@1+C#5:0.5 C#5:0.5 E3@1+A4:1
        |
        D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
        Bb2@1+Bb3@1+Bb4:0.5 Bb4:0.5 F3@1+Bb4:0.5 G4:0.5 C3@1+C5:0.5 A4:0.5 G3@1+D5:1
        D2@2+A2@2+D3@2+F4+A4+D5:2~ _:0.5 D5:0.5 C#5:0.5 D5:1.5
        D1+D2+D3+D4+F4+A4+D5:3~
    ]]
})

add({
    title = "Steven Universe - Love Like You",
    artist = "Rebecca Sugar",
    class = "Desenhos",
    bpm = 92,
    difficulty = "Intermediário",
    sheet = [[
        F2@2+A3@2+C4@2+E4@2:0.5~ C4:0.5 D4:0.5 E4:0.5 F4:0.5 G4:0.5 E4:0.5 D4:0.5
        E2@2+G3@2+B3@2+D4@2:0.5~ _:0.5 D4:0.5 E4:0.5 A2@2+G3@2+C#4@2+F4:0.5 G4:0.5 F4:0.5 E4:0.5
        D2@2+F3@2+A3@2+C4@2:1~ D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:0.5
        G2@2+F3@2+B3@2+D4@2:0.5~ F4:0.5 E4:1 C3@2+E3@2+G3@2+B3@2:1.5~ _:0.5
        |
        F2@2+A3@2+C4@2+E4@2:0.5~ C4:0.5 D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:0.5
        E2@2+G3@2+Bb3@2+D4@2:0.5~ F4:0.5 E4:0.5 D4:0.5 A2@2+G3@2+C#4@2+E4:1.5~ _:0.5
        D2@2+F3@2+A3@2+C4@2:0.5~ D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 Bb4:0.5 A4:0.5
        G2@2+F3@2+Bb3@2+D4@2:1~ G4:1 C3@2+E3@2+Bb3@2+D4@2:1.5~ A4:0.5
        |
        Bb2@2+D3@2+F3@2+A3@2+F4:2~ Bb2@2+Db3@2+F3@2+G3@2+E4:1.5~ D4:0.5
        A2@2+C3@2+E3@2+G3@2+C4:1.5~ D4:0.5 D2@2+C3@2+F#3@2+A3@2+E4:1.5~ F4:0.5
        G2@2+F3@2+Bb3@2+D4@2+G4:1.5~ A4:0.5 C3@2+E3@2+Bb3@2+D4@2+G4:1.5~ E4:0.5
        F2@4+A3@4+C4@4+E4@4+F4:4~
    ]]
})

add({
    title = "Steven Universe - We Are the Crystal Gems",
    artist = "Rebecca Sugar",
    class = "Desenhos",
    bpm = 132,
    difficulty = "Intermediário",
    sheet = [[
        Bb2@1.5+F3@1.5+Bb3:0.5 D4:0.5 F4:0.5 Bb2@1.5+G4:1 F4:0.5 D4:0.5
        D2@2+A3@2+C4@2+F4:1.5 D4:0.5 F4:2
        Eb2@1.5+Bb3@1.5+G4:0.5 F4:0.5 Eb4:0.5 Eb2@1.5+D4:1 C4:0.5 Bb3:0.5
        F2@2+C3@2+A3@2+C4:1.5 D4:0.5 C4:2
        |
        Bb2@1.5+F3@1.5+Bb3:0.5 D4:0.5 F4:0.5 Bb2@1.5+G4:1 A4:0.5 Bb4:0.5
        D2@2+A3@2+C5:1 Bb4:0.5 A4:0.5 G4:1 F4:0.5 D4:0.5
        Eb2@1.5+Bb3@1.5+G4:0.5 F4:0.5 D4:0.5 C3@1.5+G3@1.5+C4:1 Bb3:0.5 C4:0.5
        F2@2+C3@2+A3@2+D4:1.5 C4:0.5 Bb2+D3+F3+Bb3:2~
    ]]
})

add({
    title = "Steven Universe - It's Over, Isn't It",
    artist = "Rebecca Sugar",
    class = "Desenhos",
    bpm = 114,
    difficulty = "Avançado",
    sheet = [[
        C3@1+G3:0.5 E4:0.5 G4:0.5 C5:0.5 C3@1+G3:0.5 E4:0.5 G4:0.5 B4:0.5
        A2@1+E3:0.5 C4:0.5 E4:0.5 A4:0.5 F2@1+C3:0.5 A3:0.5 C4:0.5 G4:0.5
        |
        C3@1.5+E4:0.5 F4:0.5 G4:0.5 G3@1.5+A4:1 G4:0.5 E4:0.5 C4:0.5
        F2@1.5+C3@1.5+A4:1 G4:0.5 F4:0.5 G2@1.5+D3@1.5+E4:1 D4:0.5 C4:0.5
        C3@1.5+G3@1.5+G4:1 C5:0.5 B4:0.5 A2@1.5+E3@1.5+A4:1 G4:0.5 E4:0.5
        F2@1.5+C3@1.5+F4:1 A4:0.5 G4:0.5 G2@1.5+D3@1.5+F4:1 E4:0.5 D4:0.5
        C3@1.5+G3@1.5+D4:0.5 E4:0.5 F4:0.5 G2@1.5+D3@1.5+G4:1 A4:0.5 G4:0.5
        C2+G2+C3+E3+G3+C4:3~
    ]]
})

add({
    title = "Adventure Time - Come Along With Me",
    artist = "Ashley Eriksson",
    class = "Desenhos",
    bpm = 104,
    difficulty = "Fácil",
    sheet = [[
        G2@2+D3@2+F#3@2+B4:0.5 D5:0.5 B4:0.5 A4:0.5 G4:2
        G2@2+D3@2+E3@2+G4:0.5 A4:0.5 B4:0.5 A4:0.5 G4:0.5 E4:1.5
        C3@2+E3@2+G3@2+B3@2+E4:0.5 G4:0.5 A4:0.5 B4:0.5 A4:1 G4:1
        D3@2+F#3@2+A3@2+C4@2+F#4:1.5 G4:0.5 A4:2
        |
        G2@2+D3@2+F#3@2+B4:0.5 D5:0.5 B4:0.5 A4:0.5 G4:1.5 A4:0.5
        E2@2+B2@2+G3@2+B4:0.5 A4:0.5 G4:0.5 E4:0.5 D4:2
        C3@2+E3@2+G3@2+B3@2+E4:0.5 G4:0.5 A4:0.5 G4:0.5 D3@2+F#3@2+A3@2+D4@2+F#4:1.5 E4:0.5
        G2+D3+G3+B3+D4+G4:3~
    ]]
})

add({
    title = "Avatar - Avatar's Love",
    artist = "Jeremy Zuckerman",
    class = "Desenhos",
    bpm = 84,
    difficulty = "Fácil",
    sheet = [[
        F3@1+C4:0.5 A4:0.5 G4:0.5 F4:0.5 E4:1 C4:1
        G3@1+D4:0.5 B4:0.5 A4:0.5 G4:0.5 F4:1 D4:1
        E3@1+B3:0.5 G4:0.5 F4:0.5 E4:0.5 D4:1 B3:1
        A2@2+E3@2+A3@2+C4:2~ _:0.5 E4:0.5 G4:0.5 A4:0.5
        |
        F3@2+C4@2+A4:1 G4:0.5 F4:0.5 G3@2+D4@2+E4:1 D4:1
        A2@2+E3@2+C4@2+E4:1.5 D4:0.5 C4:2
        F2@2+C3@2+A3@2+C4@2+A4:1.5 G4:0.5 G2@2+D3@2+B3@2+G4:1.5 E4:0.5
        A2+E3+A3+C4+E4:3~
    ]]
})

add({
    title = "Over the Garden Wall - Into the Unknown",
    artist = "The Blasting Company",
    class = "Desenhos",
    bpm = 96,
    difficulty = "Intermediário",
    sheet = [[
        A2@1.5+E3@1.5+A4:1 B4:0.5 C5:1.5
        E2@1.5+B2@1.5+G#4:1 A4:0.5 B4:1.5
        F2@1.5+C3@1.5+A4:1 G4:0.5 F4:1.5
        E2@1.5+B2@1.5+E4:2.5 _:0.5
        |
        D2@1.5+A2@1.5+F4:1 G4:0.5 A4:1.5
        A2@1.5+E3@1.5+E4:1 F4:0.5 E4:1.5
        D2@1.5+A2@1.5+D4:1 C4:0.5 B3:1.5
        A2+E3+A3+C4+E4:3~
    ]]
})

-- =========================================================================
-- MELANCÓLICAS
-- =========================================================================
add({
    title = "Married Life (Up)",
    artist = "Michael Giacchino",
    class = "Melancólicas",
    bpm = 138,
    difficulty = "Intermediário",
    sheet = [[
        F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+E4:1
        F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+D4:1
        Bb2@1+D4:0.5 F3+Bb3@1+F4:0.5 D4:0.5 F3+Bb3@1+C4:1
        C2@1+C4:0.5 G3+Bb3@1+E4:0.5 G4:0.5 G3+Bb3@1+Bb4:0.5 A4:0.5
        |
        F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+E4:1
        D2@1+F4:0.5 A3+D4@1+A4:0.5 F4:0.5 A3+D4@1+D4:1
        G2@1.5+Bb3@1.5+D4@1.5+G4:1.5 C3@1.5+E3@1.5+Bb3@1.5+E4:1.5
        F2+C3+F3+A3+F4:3~
        |
        D2@2+A2@2+F4:1.5 E4:0.5 D4:1
        Bb1@2+F2@2+D4:1.5 C4:0.5 Bb3:1
        G2@2+D3@2+Bb3:1.5 C4:0.5 A2@2+E3@2+C#4:1
        D2+A2+D3+F3+A3+D4:3~
    ]]
})

add({
    title = "River Flows in You",
    artist = "Yiruma",
    class = "Melancólicas",
    bpm = 74,
    difficulty = "Avançado",
    sheet = [[
        F#2@1.5+A4:0.5 C#3@1+G#4:0.5 F#3@1+A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D2@1.5+D4:1
        A2@1+E3:0.5 A3:0.5 C#4:0.5 E4:0.5 E2@1.5+B2@1.5+E3:1
        F#2@1.5+A4:0.5 C#3@1+G#4:0.5 F#3@1+A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D2@1.5+D4:1
        A2@1+E3:0.5 A3:0.5 C#4:0.5 E4:0.5 E2@1.5+B2@1.5+G#3:1
        |
        F#2@1+C#3@1+A4:0.5 B4:0.5 C#5:0.5 A4:0.25 B4:0.25 C#5:0.5 D2@1+A2@1+D5:0.5 E5:0.5 C#5:0.5 B4:0.5
        A2@1+E3@1+A4:0.5 G#4:0.5 F#4:0.5 E4:0.5 E2@1+B2@1+G#4:0.5 A4:0.5 B4:0.5 G#4:0.5
        F#2@1+C#3@1+A4:0.5 B4:0.5 C#5:0.5 A4:0.25 B4:0.25 C#5:0.5 D2@1+A2@1+D5:0.5 E5:0.5 F#5:0.5 E5:0.5
        A2@1+E3@1+C#5:0.5 B4:0.5 A4:0.5 G#4:0.5 E2@1+B2@1+G#4:1 F#4:0.5 E4:0.5
        F#2+C#3+F#3+A3+C#4+F#4:3~
    ]]
})

add({
    title = "Nuvole Bianche",
    artist = "Ludovico Einaudi",
    class = "Melancólicas",
    bpm = 68,
    difficulty = "Avançado",
    sheet = [[
        F2@1+C3@1+F3:0.5 Ab3:0.5 C4:0.5 F4:0.5 Db2@1+Ab2@1+Db3:0.5 F3:0.5 Ab3:0.5 Db4:0.5
        Ab2@1+Eb3@1+Ab3:0.5 C4:0.5 Eb4:0.5 Ab4:0.5 Eb2@1+Bb2@1+Eb3:0.5 G3:0.5 Bb3:0.5 Eb4:0.5
        |
        F2@2+C3@2+F3@2+C5:1 Bb4:0.5 Ab4:0.5 Db2@2+Ab2@2+Db3@2+Ab4:1 G4:0.5 F4:0.5
        Ab2@2+Eb3@2+Ab3@2+Eb4:1 F4:0.5 G4:0.5 Eb2@2+Bb2@2+Eb3@2+G4:1.5 F4:0.5
        F2@2+C3@2+Ab3@2+C5:0.5 Db5:0.5 C5:0.5 Bb4:0.5 Db2@2+Ab2@2+F3@2+Ab4:0.5 Bb4:0.5 Ab4:0.5 G4:0.5
        Ab2@2+Eb3@2+C4@2+Ab4:0.5 G4:0.5 F4:0.5 Eb4:0.5 Eb2@2+Bb2@2+G3@2+G4:2
        F2+C3+F3+Ab3+C4+F4:3~
    ]]
})

add({
    title = "Somewhere Only We Know",
    artist = "Keane",
    class = "Melancólicas",
    bpm = 86,
    difficulty = "Fácil",
    sheet = [[
        A2@1.5+E3@1.5+A3:0.5 C#4:0.5 E4:0.5 A4:0.5 E4:0.5 C#4:0.5 A3:0.5
        G#2@1.5+E3@1.5+B3:0.5 E4:0.5 G#4:0.5 E4:0.5 B3:0.5 E4:0.5
        F#2@1.5+C#3@1.5+A3:0.5 C#4:0.5 F#4:0.5 C#4:0.5 A3:0.5 C#4:0.5
        D2@2+A2@2+D4:1 E4:0.5 F#4:0.5 E4:1 D4:1
        A2@2+E3@2+C#5:0.5 B4:0.5 A4:1 E2@2+B2@2+B4:0.5 A4:0.5 G#4:1
        F#2@2+C#3@2+A4:0.5 G#4:0.5 F#4:1 D2@2+A2@2+F#4:0.5 E4:0.5 D4:1
        A2+E3+A3+C#4+E4:3~
    ]]
})

add({
    title = "Yellow",
    artist = "Coldplay",
    class = "Melancólicas",
    bpm = 87,
    difficulty = "Intermediário",
    sheet = [[
        B2@2+F#3@2+B3@2+D#4:1 F#4:1 B4:1 A#4:1
        F#2@2+C#3@2+F#3@2+A#4:1 F#4:1 C#4:1 F#4:1
        E2@2+B2@2+E3@2+G#4:1 F#4:1 E4:1 D#4:1
        B2@2+F#3@2+B3@2+D#4:2~ _:1 F#4:1
        B2@2+F#3@2+B4:0.5 A#4:0.5 G#4:1 F#4:1 F#2@2+C#3@2+F#4:1.5 D#4:0.5 C#4:1
        E2@2+B2@2+G#4:0.5 F#4:0.5 E4:1 D#4:1 B2+F#3+B3+D#4:3~
    ]]
})

add({
    title = "Gymnopédie No. 1",
    artist = "Erik Satie",
    class = "Melancólicas",
    bpm = 72,
    difficulty = "Fácil",
    sheet = [[
        G2:1 B3+D4+F#4:1 _:1 D2:1 A3+C#4+F#4:1 _:1
        G2:1 B3+D4+F#4:1 F#5:1 D2:1 A3+C#4+F#4+A5:1 G5:1
        G2:1 B3+D4+F#4+F#5:1 C#5:1 D2:1 A3+C#4+F#4+B4:1 C#5:1
        G2:1 B3+D4+F#4+D5:1 A4:1 D2:1 A3+C#4+F#4:2
        F#2:1 A3+C#4+F#4+F#4:3 B2:1 D4+F#4+B4:2
        E2:1 G3+B3+D4+E4:2 D2+A2+D3+F#3+A3+D4:3~
    ]]
})

add({
    title = "Moonlight Sonata (1º Mov.)",
    artist = "L. van Beethoven",
    class = "Melancólicas",
    bpm = 54,
    difficulty = "Intermediário",
    sheet = [[
        C#2@2+C#3@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        B1@2+B2@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        A1@2+A2@2+A3:0.333 C#4:0.333 E4:0.333 A3:0.333 C#4:0.333 E4:0.333
        F#1@2+F#2@2+A3:0.333 D4:0.333 F#4:0.333 A3:0.333 D4:0.333 F#4:0.333
        G#1@2+G#2@2+G#3:0.333 C4:0.333 F#4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        C#2@2+C#3@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
        G#3+G#4:0.333 C#4:0.333 E4:0.333 G#3+G#4:0.333 C#4:0.333 E4:0.333
        D#2@2+D#3@2+A3+A4:0.333 C#4:0.333 F#4:0.333 A3:0.333 C#4:0.333 F#4:0.333
        G#3+G#4:0.333 C#4:0.333 E4:0.333 G#3+F#4:0.333 B3:0.333 D#4:0.333
        C#2+C#3+G#3+C#4+E4:3~
    ]]
})

add({
    title = "Minecraft - Sweden",
    artist = "C418",
    class = "Melancólicas",
    bpm = 62,
    difficulty = "Fácil",
    sheet = [[
        A2@3+E3@3+B3@3+C#4@3:2~ E4:1 A4:1
        F#2@3+C#3@3+A3@3+E4@3:2~ C#4:1 B3:1
        D2@3+A2@3+F#3@3+A3@3:2~ E4:1 F#4:1
        E2@3+B2@3+G#3@3+B3@3:2~ E4:1 D4:1
        A2@3+E3@3+C#4@3+A4:2~ G#4:1 F#4:1
        F#2@3+C#3@3+A3@3+E4:2~ C#4:1 A3:1
        D2@3+A2@3+F#3@3+B3:2~ C#4:1 A3:1
        A2+E3+A3+C#4+E4:4~
    ]]
})

add({
    title = "Minecraft - Wet Hands",
    artist = "C418",
    class = "Melancólicas",
    bpm = 74,
    difficulty = "Fácil",
    sheet = [[
        A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 E4:0.5 C#4:0.5 A3:1
        D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 D4:0.5 A3:0.5 F#3:1
        A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 A4:0.5 G#4:0.5 E4:1
        D2@2+F#3:0.5 A3:0.5 D4:0.5 F#4:0.5 E4:0.5 D4:0.5 C#4:1
        F#2@2+A3:0.5 C#4:0.5 F#4:0.5 G#4:0.5 A4:1 G#4:0.5 E4:0.5
        D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 F#4:1 E4:0.5 D4:0.5
        A2+E3+A3+C#4+E4:3~
    ]]
})

-- =========================================================================
-- ANIME & JOGOS
-- =========================================================================
add({
    title = "Hikaru Nara (Your Lie in April)",
    artist = "Goose house",
    class = "Anime & Jogos",
    bpm = 152,
    difficulty = "Avançado",
    sheet = [[
        A2@1.5+E3@1.5+A4:0.5 B4:0.5 C#5:0.5 E5:1 C#5:0.5 B4:0.5 A4:1
        E2@1.5+B2@1.5+G#4:0.5 A4:0.5 B4:0.5 E5:1 B4:0.5 A4:0.5 G#4:1
        F#2@1.5+C#3@1.5+A4:0.5 B4:0.5 C#5:0.5 E5:1 F#5:0.5 E5:0.5 C#5:1
        D2@2+A2@2+D5:1 C#5:0.5 B4:0.5 A4:1 E2@1+B2@1+G#4:1
        A2+E3+A3+C#4+E4+A4:2.5~
    ]]
})

add({
    title = "Naruto - Sadness and Sorrow",
    artist = "Toshio Masuda",
    class = "Anime & Jogos",
    bpm = 76,
    difficulty = "Intermediário",
    sheet = [[
        D2@2+A2@2+F4:0.5 E4:0.5 D4:0.5 A3:0.5 D4:1 E4:0.5 F4:0.5
        Bb1@2+F2@2+G4:0.5 F4:0.5 E4:0.5 C4:0.5 D4:2
        C2@2+G2@2+E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:1 E4:0.5 C4:0.5
        A1@2+E2@2+D4:0.5 E4:0.5 F4:0.5 E4:0.5 D4:2
        D2@2+A2@2+A4:1 D5:0.5 E5:0.5 F5:1 E5:0.5 D5:0.5
        Bb1@2+F2@2+C5:0.5 D5:0.5 C5:0.5 Bb4:0.5 A4:2
        G2@2+D3@2+G4:0.5 A4:0.5 Bb4:0.5 G4:0.5 A2@2+E3@2+A4:1 G4:0.5 E4:0.5
        D2+A2+D3+F3+A3+D4:3~
    ]]
})

add({
    title = "Howl's Moving Castle - Merry-Go-Round",
    artist = "Joe Hisaishi",
    class = "Anime & Jogos",
    bpm = 132,
    difficulty = "Avançado",
    sheet = [[
        D4:0.5 G4:0.5 Bb4:0.5 D5:1 C5:0.5 Bb4:0.5 A4:0.5 G4:0.5 F#4:0.5 A4:1.5
        G2:1 Bb3+D4:1 Bb3+D4:1
        G2:1 Bb3+D4+D4:0.5 G4:0.5 Bb3+D4+Bb4:0.5 D5:0.5
        C2:1 G3+C4+D5:1 G3+C4+C5:0.5 Bb4:0.5
        D2:1 A3+C4+A4:1 A3+C4+Bb4:0.5 G4:0.5
        G2:1 Bb3+D4+F4:1 Bb3+D4+Eb4:0.5 D4:0.5
        Eb2:1 G3+Bb3+Eb4:1 G3+Bb3+G4:0.5 Bb4:0.5
        C2:1 G3+C4+D5:1 G3+C4+C5:0.5 Bb4:0.5
        D2:1 F#3+A3+C4+A4:2
        G2+D3+G3+Bb3+D4+G4:3~
    ]]
})

add({
    title = "Spirited Away - One Summer's Day",
    artist = "Joe Hisaishi",
    class = "Anime & Jogos",
    bpm = 80,
    difficulty = "Intermediário",
    sheet = [[
        E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 D4+G4:0.5 E4+A4:0.5 D4+G4:1
        F2@2+C3@2+A3@2+E4:0.5 F4:0.5 G4:1 C5:1 G4:1
        E2@2+B2@2+G3@2+E4:0.5 F4:0.5 G4:1 B4:1 G4:1
        D2@2+A2@2+F3@2+D4:0.5 E4:0.5 F4:1 A4:1 G4:0.5 F4:0.5
        C2@2+G2@2+E3@2+E4:2~ _:0.5 D4:0.5 E4:0.5 G4:0.5
        C2+G2+C3+E3+G3+C4:3~
    ]]
})

add({
    title = "Undertale - His Theme / Memory",
    artist = "Toby Fox",
    class = "Anime & Jogos",
    bpm = 90,
    difficulty = "Fácil",
    sheet = [[
        Bb2@2+F3@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 D5:0.5 D5:0.5 Eb5:0.5
        C3@2+G3@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 D5:0.5 D5:0.5 Eb5:0.5
        Eb2@2+Bb2@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 G5:0.5 F5:0.5 Eb5:0.5
        F2@2+C3@2+D5:1 Bb4:0.5 C5:0.5 D5:1 F5:1
        Bb2+F3+Bb3+D4+Bb4:3~
    ]]
})

add({
    title = "Zelda - Song of Storms",
    artist = "Koji Kondo",
    class = "Anime & Jogos",
    bpm = 152,
    difficulty = "Intermediário",
    sheet = [[
        D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
        D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
        E2:1 G3+Bb3+E5:1 F5:0.5 E5:0.5
        F2:0.5 F5:0.5 E5:0.5 C5:0.5 A4:1.5
        A2:1 C#4+E4+A4:1 D4:1
        F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 A4:2
        A2:1 C#4+E4+A4:1 D4:1
        F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 E4:2
        D2+A2+D3+F3+A3+D4:3~
    ]]
})

-- =========================================================================
-- CLÁSSICAS
-- =========================================================================
add({
    title = "Für Elise",
    artist = "L. van Beethoven",
    class = "Clássicas",
    bpm = 128,
    difficulty = "Intermediário",
    sheet = [[
        E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
        A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
        E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 G#4:0.5 B4:0.5
        A2@1.5+C5:0.5 E3:0.5 A3:0.5 E4:0.5 E5:0.5 D#5:0.5
        E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
        A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
        E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 C5:0.5 B4:0.5
        A2+E3+A3+A4:2~
    ]]
})

add({
    title = "Interstellar - Cornfield Chase",
    artist = "Hans Zimmer",
    class = "Clássicas",
    bpm = 96,
    difficulty = "Avançado",
    sheet = [[
        A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5
        B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5
        F2@2+F3@2+A4:0.5 E5:0.5 A4:0.5 E5:0.5 G2@2+G3@2+B4:0.5 E5:0.5 B4:0.5 E5:0.5
        A2@2+A3@2+C5:0.5 E5:0.5 C5:0.5 E5:0.5 E2@2+E3@2+D5:0.5 E5:0.5 C5:0.5 B4:0.5
        F1@2+F2@2+F3@2+A4+A5:0.5 E5:0.5 A4:0.5 E5:0.5 G1@2+G2@2+G3@2+B4+B5:0.5 E5:0.5 B4:0.5 E5:0.5
        A1@2+A2@2+A3@2+C5+C6:0.5 E5:0.5 C5:0.5 E5:0.5 E1@2+E2@2+E3@2+D5+D6:0.5 E5:0.5 B4+B5:1
        A1+A2+A3+E3+A3+C4+E4+A4:4~
    ]]
})

add({
    title = "Turkish March (Rondo Alla Turca)",
    artist = "W. A. Mozart",
    class = "Clássicas",
    bpm = 136,
    difficulty = "Virtuoso",
    sheet = [[
        B4:0.5 A4:0.5 G#4:0.5 A4:0.5 A2@1+C5:1 _:1
        D5:0.5 C5:0.5 B4:0.5 C5:0.5 A2@1+E5:1 _:1
        F5:0.5 E5:0.5 D#5:0.5 E5:0.5 B5:0.5 A5:0.5 G#5:0.5 A5:0.5 B5:0.5 A5:0.5 G#5:0.5 A5:0.5
        A2+E3+A3+C6:1 A2+C5:0.5 B4:0.5 A4:0.5 G4:0.5
        E2+B2+E3+G#3+B3+E4:2~
    ]]
})

add({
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
        D2@2+F#4:0.5 A4:0.5 D5:0.5 C#5:0.5 A1@2+B4:0.5 A4:0.5 G4:0.5 A4:0.5
        B1@2+D4:0.5 F#4:0.5 B4:0.5 A4:0.5 F#1@2+G4:0.5 F#4:0.5 E4:0.5 F#4:0.5
        G1@2+D4:0.5 G4:0.5 B4:0.5 A4:0.5 D1@2+G4:0.5 F#4:0.5 E4:0.5 D4:0.5
        G1@2+B4:0.5 D5:0.5 G5:0.5 F#5:0.5 A1@2+E5:0.5 D5:0.5 C#5:0.5 E5:0.5
        D2+A2+D3+F#3+A3+D4+F#4:3~
    ]]
})

-- =========================================================================
-- MELANCOLICAS INDIE & ARCTIC MONKEYS (NOVO PACOTE)
-- =========================================================================
add({
    title = "505 (Melancholic Piano)",
    artist = "Arctic Monkeys",
    class = "Melancólicas",
    bpm = 140,
    difficulty = "Intermediário",
    sheet = [[
        D2@4+A2@4+D3@4+F3@4+A3@4:2 _:2
        E2@4+B2@4+E3@4+G3@4+B3@4:2 _:2
        D2@4+A2@4+D3@4+F4:1 A4:0.5 A4:0.5 G4:1 F4:1
        E2@4+B2@4+E3@4+E4:1.5 G4:0.5 G4:1 E4:1
        |
        D2@4+A2@4+F4:0.5 F4:0.5 A4:0.5 A4:0.5 G4:1 F4:0.5 E4:0.5
        E2@4+B2@4+G4:1 E4:0.5 E4:0.5 D4:1 E4:1
        D2@4+A2@4+D3@4+A4:1 A4:0.5 G4:0.5 F4:1 D4:1
        E2@4+B2@4+E3@4+G4:1.5 F#4:0.5 E4:2
        |
        D2@2+D3@2+A4:0.5 A4:0.5 A4:0.5 C5:0.5 D2@2+A2@2+D5:1 C5:0.5 A4:0.5
        E2@2+E3@2+B4:0.5 B4:0.5 B4:0.5 G4:0.5 E2@2+B2@2+E4:2
        D2@2+A2@2+D4+F4+A4:1 D5:0.5 C5:0.5 A4:1 F4:1
        E2@2+B2@2+E4+G4+B4:1 B4:0.5 A4:0.5 G4:1 E4:1
        D2+A2+D3+F3+A3+D4+F4+A4:4~
    ]]
})

add({
    title = "I Wanna Be Yours",
    artist = "Arctic Monkeys",
    class = "Melancólicas",
    bpm = 68,
    difficulty = "Fácil / Intermediário",
    sheet = [[
        C2@2+G2@2+C3@2+Eb4:0.5 Eb4:0.5 Eb4:0.5 D4:0.5 C4:1 _:1
        F2@2+C3@2+F3@2+F4:0.5 F4:0.5 Eb4:0.5 D4:0.5 C4:1 _:1
        G2@2+D3@2+G3@2+D4:0.5 D4:0.5 C4:0.5 B3:0.5 C4:1.5 _:0.5
        C2@2+G2@2+Eb4:0.5 G4:0.5 F4:0.5 Eb4:0.5 D4:1 C4:1
        |
        F2@2+C3@2+Ab4:1 G4:0.5 F4:0.5 Eb4:1 C4:1
        G2@2+D3@2+G4:1 F4:0.5 D4:0.5 B3:1 G3:1
        C2+G2+C3+Eb3+G3+C4+Eb4:3.5~
    ]]
})

add({
    title = "Do I Wanna Know? (Acoustic Piano)",
    artist = "Arctic Monkeys",
    class = "Melancólicas",
    bpm = 85,
    difficulty = "Intermediário",
    sheet = [[
        G2@1+F3:0.5 G3:0.5 Bb3:1.5 G3:0.5
        G2@1+F3:0.5 G3:0.5 Bb3:0.5 C4:0.5 Bb3:0.5 G3:0.5
        Eb2@2+Bb2@2+Eb3@2+G4:1 F4:0.5 Eb4:0.5 D4:1 C4:1
        C2@2+G2@2+C3@2+Eb4:1 D4:0.5 C4:0.5 Bb3:1 G3:1
        |
        G2@2+D3@2+G4:0.5 G4:0.5 F4:0.5 D4:0.5 Bb3:1 G3:1
        Eb2@2+Bb2@2+G4:1 F4:0.5 Eb4:0.5 D4:1.5 C4:0.5
        D2@2+A2@2+F#4:1 E4:0.5 D4:0.5 G2+D3+G3+Bb3+D4+G4:3~
    ]]
})

add({
    title = "No Surprises",
    artist = "Radiohead",
    class = "Melancólicas",
    bpm = 76,
    difficulty = "Intermediário",
    sheet = [[
        F2@2+C3@2+A4:0.5 F4:0.5 C4:0.5 A4:0.5 F4:0.5 C4:0.5 A4:0.5 F4:0.5
        F2@2+C3@2+A4:0.5 F4:0.5 C4:0.5 A4:0.5 F4:0.5 C4:0.5 A4:0.5 F4:0.5
        Bb1@2+F2@2+Bb4:0.5 F4:0.5 D4:0.5 Bb4:0.5 F4:0.5 D4:0.5 A4:0.5 F4:0.5
        G2@2+D3@2+G4:0.5 D4:0.5 Bb3:0.5 G4:0.5 C3@2+E4:0.5 C4:0.5 G4:0.5 E4:0.5
        |
        F2@2+C3@2+A4:1 G4:0.5 F4:0.5 C4:2
        Bb1@2+F2@2+D4:1 F4:0.5 G4:0.5 F4:2
        F1+C2+F2+A2+C3+F3+A3+C4:3.5~
    ]]
})

add({
    title = "Sweater Weather (Slow Piano)",
    artist = "The Neighbourhood",
    class = "Melancólicas",
    bpm = 112,
    difficulty = "Intermediário",
    sheet = [[
        C2@2+G2@2+C3@2+Eb4:1 G4:0.5 F4:0.5 Eb4:1 C4:1
        Ab1@2+Eb2@2+Ab2@2+Eb4:1 G4:0.5 F4:0.5 Eb4:1 C4:1
        Eb2@2+Bb2@2+Eb3@2+G4:1 Bb4:0.5 Ab4:0.5 G4:1 Eb4:1
        Bb1@2+F2@2+Bb2@2+F4:1 G4:0.5 F4:0.5 D4:1 Bb3:1
        |
        C2@2+G2@2+G4:0.5 G4:0.5 F4:0.5 Eb4:0.5 G4:1 Eb4:1
        Ab1@2+Eb2@2+F4:0.5 F4:0.5 Eb4:0.5 C4:0.5 Eb4:2
        C2+G2+C3+Eb3+G3+C4:3~
    ]]
})

add({
    title = "Apocalypse (Late Night Piano)",
    artist = "Cigarettes After Sex",
    class = "Melancólicas",
    bpm = 94,
    difficulty = "Fácil / Intermediário",
    sheet = [[
        F2@2+C3@2+A3@2+C4:1 A4:1 G4:1 F4:1
        Bb1@2+F2@2+D3@2+F4:1 D4:1 C4:1 Bb3:1
        C2@2+G2@2+E3@2+G4:1 E4:1 D4:1 C4:1
        F2@2+C3@2+A3@2+A4:1.5 G4:0.5 F4:2
        |
        Bb1@2+F2@2+D4:1 F4:1 A4:1 G4:1
        C2@2+G2@2+E4:1 G4:1 C5:1 A4:1
        F1+C2+F2+A2+C3+F3+A3+C4:4~
    ]]
})

add({
    title = "Chamber of Reflection",
    artist = "Mac DeMarco",
    class = "Melancólicas",
    bpm = 104,
    difficulty = "Intermediário",
    sheet = [[
        A2@2+E3@2+C4@2+E4:0.5 G4:0.5 A4:1 G4:0.5 E4:0.5 D4:1
        F2@2+C3@2+A3@2+C4:0.5 E4:0.5 G4:1 E4:0.5 C4:0.5 A3:1
        D2@2+A2@2+F3@2+D4:0.5 F4:0.5 A4:1 G4:0.5 F4:0.5 E4:1
        E2@2+B2@2+G#3@2+E4:1 D4:0.5 C4:0.5 B3:2
        A1+E2+A2+C3+E3+A3+C4+E4:3.5~
    ]]
})

add({
    title = "Snowfall (Ambient Piano)",
    artist = "Oneheart & reidenshi",
    class = "Melancólicas",
    bpm = 96,
    difficulty = "Fácil",
    sheet = [[
        F#2@4+C#3@4+A3@4+C#4:1.5 B3:0.5 A3:2
        D2@4+A2@4+F#3@4+A3:1.5 F#3:0.5 E3:2
        E2@4+B2@4+G#3@4+B3:1.5 A3:0.5 G#3:2
        C#2@4+G#2@4+E3@4+G#3:1.5 F#3:0.5 E3:2
        |
        F#2@4+C#3@4+F#4:1 E4:1 C#4:1 A3:1
        D2@4+A2@4+F#4:1 E4:1 D4:1 A3:1
        E2@4+B2@4+G#4:1 F#4:1 E4:1 B3:1
        F#1+C#2+F#2+A2+C#3+F#3+A3:4~
    ]]
})

add({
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
        |
        A2@2+E3@2+C#5:1 B4:0.5 A4:0.5 E4:2
        G#2@2+E3@2+B4:1 A4:0.5 G#4:0.5 E4:2
        F#2@2+C#3@2+A4:1 G#4:0.5 F#4:0.5 C#4:2
        D2@2+A2@2+F#4:1 E4:0.5 D4:0.5 A2+E3+A3+C#4+E4+A4:3~
    ]]
})

add({
    title = "Past Lives (Melancholic)",
    artist = "sapientdream",
    class = "Melancólicas",
    bpm = 110,
    difficulty = "Fácil / Intermediário",
    sheet = [[
        C3@2+G3@2+E4:1 G4:1 C5:1 B4:1
        A2@2+E3@2+C4:1 E4:1 A4:1 G4:1
        F2@2+C3@2+A3:1 C4:1 F4:1 E4:1
        G2@2+D3@2+B3:1 D4:1 G4:1 D4:1
        |
        C3@2+G3@2+E5:1.5 D5:0.5 C5:1 G4:1
        A2@2+E3@2+C5:1.5 B4:0.5 A4:1 E4:1
        F2@2+C3@2+A4:1 G4:0.5 F4:0.5 G2@2+D3@2+G4:2
        C2+G2+C3+E3+G3+C4+E4:3.5~
    ]]
})

add({
    title = "Freaks (Indie Piano)",
    artist = "Surf Curse",
    class = "Melancólicas",
    bpm = 175,
    difficulty = "Intermediário",
    sheet = [[
        A2@2+E3@2+C#5:0.5 C#5:0.5 B4:0.5 A4:0.5 E4:1 A4:1
        F#2@2+C#3@2+A4:0.5 A4:0.5 G#4:0.5 F#4:0.5 C#4:1 F#4:1
        D2@2+A2@2+F#4:0.5 F#4:0.5 E4:0.5 D4:0.5 A3:1 D4:1
        E2@2+B2@2+G#4:0.5 G#4:0.5 F#4:0.5 E4:0.5 B3:1 E4:1
        A1+E2+A2+C#3+E3+A3+C#4:3~
    ]]
})

add({
    title = "Notion (Slowed Piano)",
    artist = "The Rare Occasions",
    class = "Melancólicas",
    bpm = 128,
    difficulty = "Intermediário",
    sheet = [[
        E2@2+B2@2+G#4:0.5 G#4:0.5 F#4:0.5 E4:0.5 B3:1 E4:1
        C#2@2+G#2@2+E4:0.5 E4:0.5 D#4:0.5 C#4:0.5 G#3:1 C#4:1
        A2@2+E3@2+C#4:0.5 C#4:0.5 B3:0.5 A3:0.5 E4:1 C#4:1
        B1@2+F#2@2+D#4:1 F#4:1 B4:1 F#4:1
        E1+B1+E2+G#2+B2+E3+G#3:3.5~
    ]]
})

add({
    title = "Unravel (Tokyo Ghoul)",
    artist = "TK from Ling tosite sigure",
    class = "Anime & Jogos",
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
        G1+D2+G2+Bb2+D3+G3+Bb3:3.5~
    ]]
})

add({
    title = "Blue Bird (Naruto Shippuden)",
    artist = "Ikimonogakari",
    class = "Anime & Jogos",
    bpm = 152,
    difficulty = "Intermediário",
    sheet = [[
        C#2@2+G#2@2+G#4:0.5 B4:0.5 C#5:1 B4:0.5 G#4:0.5 F#4:1
        A2@2+E3@2+E4:0.5 F#4:0.5 G#4:1 F#4:0.5 E4:0.5 C#4:1
        B1@2+F#2@2+F#4:0.5 G#4:0.5 B4:1 G#4:0.5 F#4:0.5 E4:1
        C#2@2+G#2@2+G#4:1.5 F#4:0.5 G#4:2
        C#1+G#1+C#2+E2+G#2+C#3+E3:3~
    ]]
})

add({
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
        |
        F1@2+C2@2+F2@2+A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5
        G1@2+D2@2+G2@2+B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5
        A1+E2+A2+C3+E3+A3+C4+E4+A4:4~
    ]]
})

add({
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
})

return SongLibrary
