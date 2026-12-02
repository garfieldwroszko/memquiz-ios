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

## Do zrobienia
- Sensory (CoreMotion): potrząśnięcie → `showHint()`, przechylenie w lewo/prawo → `answer(1)` / `answer(0)`
- Wykres postępów (DGCharts) w `ResultsView.swift`
