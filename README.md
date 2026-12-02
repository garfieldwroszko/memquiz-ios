# MemQuiz – iOS

Aplikacja z quizem o zarządzaniu pamięcią (projekt finalny, Systemy mobilne).
Wersja na iOS: SwiftUI, minimum iOS 17.

Powiązane repozytoria: `memquiz-android`, `memquiz-data` (pytania w `questions.json`).

## Uruchomienie
1. Xcode → **Clone Git Repository…** → adres tego repozytorium.
2. Xcode otworzy `MemQuiz.xcodeproj` i sam pobierze pakiet **Alamofire** (Swift Package Manager).
3. Wybierz symulator iPhone'a i uruchom: **Product → Run** (Cmd+R).

Jeśli Xcode zgłosi błąd podpisywania: target **MemQuiz → Signing & Capabilities** → wybierz swój zespół (Team)
albo zmień **Bundle Identifier** na unikalny, np. `com.twojanazwa.MemQuiz`.

## Struktura
```
MemQuiz/
├── MemQuizApp.swift          – punkt startowy (@main)
├── Models/
│   └── Question.swift        – model pytania i wyniku
├── Services/
│   ├── QuestionAPI.swift     – pobieranie questions.json z GitHuba (Alamofire)
│   └── ResultsStorage.swift  – zapis historii wyników (UserDefaults)
├── ViewModels/
│   └── QuizViewModel.swift   – logika quizu (losowanie 10 pytań, punkty, podpowiedzi)
└── Views/
    ├── ContentView.swift     – nawigacja między ekranami
    ├── StartView.swift       – ekran startowy
    ├── QuizView.swift        – ekran pytania
    └── ResultsView.swift     – ekran wyników (miejsce na wykres)
```

Folder `MemQuiz/` jest synchronizowany z projektem: nowe pliki `.swift` dodane do niego
(także spoza Xcode) automatycznie trafiają do kompilacji.

## Sensory i wykres
- **Potrząśnięcie** → podpowiedź (maks. 3 na quiz). W symulatorze: **Device → Shake** (Ctrl+Cmd+Z).
- **Przechylenie** w lewo/prawo → „Fałsz” / „Prawda” w pytaniach prawda/fałsz (akcelerometr, CoreMotion).
  Symulator nie ma akcelerometru, więc tam działają **strzałki ← / →** na klawiaturze
  (I/O → Keyboard → Connect Hardware Keyboard musi być włączone).
- **Wykres postępów** (DGCharts) na ekranie wyników – ostatnie 10 podejść.
