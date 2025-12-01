//
//  ColorSyncPulseView.swift
//  DF748
//
//  Color Sync Pulse mini-game with levels - FIXED VERSION
//

import SwiftUI

struct ColorSyncPulseView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .setup
    @State private var selectedDifficulty: DifficultyLevel = .easy
    @State private var currentLevel = 1
    @State private var currentStreak = 0
    @State private var pulses: [Pulse] = []
    @State private var gameTimer: Timer?
    @State private var earnedShards = 0
    @State private var correctPulses = 0      // Правильно нажатые пульсы
    @State private var missedPulses = 0       // Промахи
    @State private var pulsesForLevel = 20    // Цель для уровня
    @State private var isPaused = false
    @State private var pulseSpeed: Double = 0.006
    @State private var allowedMisses = 5
    @State private var nextPulseDelay: Double = 2.0
    @State private var lastPulseTime: Date = Date()
    
    private let gameColors: [Color] = [
        Color("MBPrimaryBlue"),
        Color("MBAccentOrange"),
        Color.purple
    ]
    
    private let syncZone: ClosedRange<CGFloat> = 0.82...0.98
    private let maxLevels = 10
    
    enum GameState {
        case setup, playing, paused, levelComplete, finished
    }
    
    struct Pulse: Identifiable {
        let id = UUID()
        var colorIndex: Int
        var position: CGFloat
        var isSynced = false
        var isMissed = false
    }
    
    var body: some View {
        ZStack {
            Color("MBBackgroundDark")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("Color Sync Pulse")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    if gameState == .setup {
                        Text("Match colors in perfect sync")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // Difficulty selector
                if gameState == .setup {
                    difficultySelector
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                }
                
                // Stats
                if gameState == .playing || gameState == .paused {
                    HStack(spacing: 12) {
                        StatCard(icon: "target", label: "Level", value: "\(currentLevel)")
                        StatCard(icon: "checkmark.circle.fill", label: "Score", value: "\(correctPulses)/\(pulsesForLevel)")
                        StatCard(icon: "heart.fill", label: "Lives", value: "\(allowedMisses - missedPulses)")
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
                
                // Game area
                if gameState == .setup {
                    instructionsView
                        .padding(.horizontal, 20)
                } else if gameState == .playing || gameState == .paused {
                    gameArea
                        .padding(.horizontal, 20)
                        .blur(radius: isPaused ? 5 : 0)
                        .overlay(pauseOverlay)
                } else if gameState == .levelComplete {
                    levelCompleteView
                        .padding(.horizontal, 20)
                } else if gameState == .finished {
                    ScrollView {
                        resultsView
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                    }
                }
                
                Spacer()
                
                // Color buttons or action buttons
                if gameState == .playing && !isPaused {
                    colorButtons
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                } else {
                    actionButtons
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .navigationBarItems(
            leading: Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(Color("MBPrimaryBlue"))
            },
            trailing: (gameState == .playing || gameState == .paused) ? Button(action: { togglePause() }) {
                Image(systemName: isPaused ? "play.fill" : "pause.fill")
                    .foregroundColor(Color("MBPrimaryBlue"))
            } : nil
        )
        .onDisappear {
            gameTimer?.invalidate()
            gameTimer = nil
        }
    }
    
    // MARK: - Difficulty Selector
    var difficultySelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Select Difficulty")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            HStack(spacing: 12) {
                ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                    Button(action: { selectedDifficulty = difficulty }) {
                        VStack(spacing: 8) {
                            Image(systemName: difficulty.icon)
                                .font(.system(size: 24))
                                .foregroundColor(selectedDifficulty == difficulty ? .white : .white.opacity(0.5))
                            
                            Text(difficulty.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(selectedDifficulty == difficulty ? .white : .white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            selectedDifficulty == difficulty
                                ? Color(difficulty.color)
                                : Color("MBCardDark")
                        )
                        .cornerRadius(12)
                    }
                }
            }
        }
    }
    
    // MARK: - Instructions
    var instructionsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "waveform")
                .font(.system(size: 60))
                .foregroundColor(Color("MBAccentOrange"))
                .padding(.bottom, 8)
            
            VStack(spacing: 12) {
                InstructionRow(icon: "circle.fill", text: "Watch pulses fall from top")
                InstructionRow(icon: "hand.tap.fill", text: "Tap matching color at sync line")
                InstructionRow(icon: "heart.fill", text: "Don't run out of lives!")
                InstructionRow(icon: "arrow.up.circle.fill", text: "Complete 10 levels")
            }
            .padding(20)
            .background(Color("MBCardDark"))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Game Area
    var gameArea: some View {
        GeometryReader { geometry in
            let width = min(geometry.size.width, 400)
            let height = min(geometry.size.height, 500)
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("MBCardDark").opacity(0.3))
                    .frame(width: width, height: height)
                
                // Sync line
                Rectangle()
                    .fill(Color("MBAccentOrange").opacity(0.5))
                    .frame(width: width, height: 4)
                    .position(x: width / 2, y: height * 0.9)
                
                Text("SYNC LINE")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("MBAccentOrange"))
                    .position(x: width / 2, y: height * 0.9 - 18)
                
                // Pulses
                ForEach(pulses) { pulse in
                    if !pulse.isSynced && !pulse.isMissed {
                        Circle()
                            .fill(gameColors[pulse.colorIndex])
                            .frame(width: 50, height: 50)
                            .overlay(
                                Circle()
                                    .stroke(gameColors[pulse.colorIndex].opacity(0.5), lineWidth: 3)
                            )
                            .position(
                                x: width / 2,
                                y: pulse.position * height
                            )
                    }
                }
            }
            .frame(width: width, height: height)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(0.8, contentMode: .fit)
    }
    
    // MARK: - Pause Overlay
    var pauseOverlay: some View {
        Group {
            if isPaused {
                VStack(spacing: 20) {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color("MBPrimaryBlue"))
                    
                    Text("Game Paused")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Button(action: { togglePause() }) {
                        Text("Resume")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 200)
                            .frame(height: 50)
                            .background(Color("MBPrimaryBlue"))
                            .cornerRadius(12)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.8))
            }
        }
    }
    
    // MARK: - Color Buttons
    var colorButtons: some View {
        HStack(spacing: 12) {
            ForEach(0..<gameColors.count, id: \.self) { index in
                Button(action: { handleColorTap(index) }) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(gameColors[index])
                        .frame(height: 70)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                }
            }
        }
    }
    
    // MARK: - Level Complete
    var levelCompleteView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color("MBPrimaryBlue").opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color("MBPrimaryBlue"))
            }
            
            VStack(spacing: 12) {
                Text("Level \(currentLevel) Complete!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Score: \(correctPulses)/\(pulsesForLevel)")
                    .font(.system(size: 18))
                    .foregroundColor(Color("MBAccentOrange"))
                
                if currentLevel < maxLevels {
                    Text("Next level: faster pulses!")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.7))
                } else {
                    Text("Perfect sync master! 🎉")
                        .font(.system(size: 15))
                        .foregroundColor(Color("MBAccentOrange"))
                }
            }
            .padding(20)
            .background(Color("MBCardDark"))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Results
    var resultsView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color("MBAccentOrange").opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            
            VStack(spacing: 12) {
                Text("Sync Complete!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    ResultRow(label: "Highest Level", value: "\(currentLevel)", color: Color("MBPrimaryBlue"))
                    ResultRow(label: "Best Streak", value: "\(currentStreak)", color: Color("MBPrimaryBlue"))
                    ResultRow(label: "Total Score", value: "\(correctPulses)", color: Color("MBPrimaryBlue").opacity(0.8))
                    ResultRow(label: "Difficulty", value: selectedDifficulty.rawValue, color: Color(selectedDifficulty.color))
                    ResultRow(label: "Neon Shards Earned", value: "+\(earnedShards)", color: Color("MBAccentOrange"))
                }
                .padding(20)
                .background(Color("MBCardDark"))
                .cornerRadius(16)
            }
        }
    }
    
    // MARK: - Action Buttons
    var actionButtons: some View {
        VStack(spacing: 12) {
            if gameState == .setup {
                Button(action: startGame) {
                    Text("Start Game")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color("MBPrimaryBlue"))
                        .cornerRadius(16)
                }
            } else if gameState == .levelComplete {
                if currentLevel < maxLevels {
                    Button(action: nextLevel) {
                        Text("Next Level")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("MBPrimaryBlue"))
                            .cornerRadius(16)
                    }
                } else {
                    Button(action: finishGame) {
                        Text("Finish Game")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("MBAccentOrange"))
                            .cornerRadius(16)
                    }
                }
            } else if gameState == .finished {
                Button(action: {
                    gameState = .setup
                    resetGame()
                }) {
                    Text("Play Again")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color("MBPrimaryBlue"))
                        .cornerRadius(16)
                }
            }
        }
    }
    
    // MARK: - Game Logic
    func startGame() {
        gameState = .playing
        currentLevel = 1
        currentStreak = 0
        pulses = []
        earnedShards = 0
        correctPulses = 0
        missedPulses = 0
        isPaused = false
        lastPulseTime = Date()
        
        // Настройки сложности
        switch selectedDifficulty {
        case .easy:
            allowedMisses = 5
        case .medium:
            allowedMisses = 3
        case .hard:
            allowedMisses = 2
        }
        
        configureLevel()
        startGameLoop()
    }
    
    func resetGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        currentLevel = 1
        currentStreak = 0
        pulses = []
        earnedShards = 0
        correctPulses = 0
        missedPulses = 0
        isPaused = false
    }
    
    func configureLevel() {
        // Настройка скорости
        let baseSpeed: Double
        switch selectedDifficulty {
        case .easy:
            baseSpeed = 0.006
        case .medium:
            baseSpeed = 0.009
        case .hard:
            baseSpeed = 0.013
        }
        pulseSpeed = baseSpeed + Double(currentLevel - 1) * 0.001
        
        // Интервал между пульсами
        switch selectedDifficulty {
        case .easy:
            nextPulseDelay = max(1.5, 2.5 - Double(currentLevel - 1) * 0.1)
        case .medium:
            nextPulseDelay = max(1.2, 2.0 - Double(currentLevel - 1) * 0.08)
        case .hard:
            nextPulseDelay = max(1.0, 1.5 - Double(currentLevel - 1) * 0.05)
        }
        
        // Количество пульсов для завершения уровня
        switch selectedDifficulty {
        case .easy:
            pulsesForLevel = 15 + currentLevel * 3
        case .medium:
            pulsesForLevel = 12 + currentLevel * 2
        case .hard:
            pulsesForLevel = 10 + currentLevel * 2
        }
    }
    
    func startGameLoop() {
        // Основной таймер игры
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            if !isPaused && gameState == .playing {
                updateGame()
            }
        }
    }
    
    func updateGame() {
        // Двигаем пульсы вниз
        for i in 0..<pulses.count {
            if !pulses[i].isSynced && !pulses[i].isMissed {
                pulses[i].position += pulseSpeed
            }
        }
        
        // Проверяем пропущенные пульсы
        for i in 0..<pulses.count {
            if !pulses[i].isSynced && !pulses[i].isMissed && pulses[i].position > syncZone.upperBound + 0.05 {
                pulses[i].isMissed = true
                missedPulses += 1
                currentStreak = 0
                
                if missedPulses >= allowedMisses {
                    endGame()
                    return
                }
            }
        }
        
        // Удаляем старые пульсы
        pulses.removeAll { $0.position > 1.1 || $0.isSynced || $0.isMissed }
        
        // Добавляем новые пульсы по таймеру
        let timeSinceLastPulse = Date().timeIntervalSince(lastPulseTime)
        if timeSinceLastPulse >= nextPulseDelay && correctPulses < pulsesForLevel {
            addPulse()
            lastPulseTime = Date()
        }
        
        // Проверяем завершение уровня - когда набрали нужное количество правильных пульсов
        if correctPulses >= pulsesForLevel {
            completeLevel()
        }
    }
    
    func addPulse() {
        let colorIndex = Int.random(in: 0..<gameColors.count)
        pulses.append(Pulse(colorIndex: colorIndex, position: 0))
    }
    
    func handleColorTap(_ colorIndex: Int) {
        guard gameState == .playing, !isPaused else { return }
        
        // Ищем пульс в зоне синхронизации с правильным цветом
        if let index = pulses.firstIndex(where: {
            !$0.isSynced && !$0.isMissed &&
            syncZone.contains($0.position) &&
            $0.colorIndex == colorIndex
        }) {
            // Правильное нажатие!
            pulses[index].isSynced = true
            currentStreak += 1
            correctPulses += 1
            
            if currentStreak >= 15 {
                appState.unlockBadge(.perfectSync)
            }
        } else {
            // Неправильное нажатие
            missedPulses += 1
            currentStreak = 0
            
            if missedPulses >= allowedMisses {
                endGame()
            }
        }
    }
    
    func togglePause() {
        isPaused.toggle()
        if !isPaused {
            lastPulseTime = Date() // Сбрасываем таймер при возобновлении
        }
    }
    
    func completeLevel() {
        gameTimer?.invalidate()
        gameTimer = nil
        
        if currentLevel >= maxLevels {
            finishGame()
        } else {
            gameState = .levelComplete
        }
    }
    
    func nextLevel() {
        // Сохраняем статистику текущего уровня
        updateStats()
        
        currentLevel += 1
        correctPulses = 0
        missedPulses = 0
        pulses = []
        lastPulseTime = Date()
        configureLevel()
        gameState = .playing
        startGameLoop()
    }
    
    func updateStats() {
        // Обновляем лучший результат
        if currentStreak > appState.gameStats.colorSyncBestStreak {
            appState.gameStats.colorSyncBestStreak = currentStreak
        }
        
        // Обновляем лучший уровень
        if currentLevel > appState.gameStats.colorSyncHighestLevel {
            appState.gameStats.colorSyncHighestLevel = currentLevel
        }
    }
    
    func endGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        finishGame()
    }
    
    func finishGame() {
        gameState = .finished
        
        // Финальное обновление статистики
        updateStats()
        
        let difficultyMultiplier: Int
        switch selectedDifficulty {
        case .easy: difficultyMultiplier = 1
        case .medium: difficultyMultiplier = 2
        case .hard: difficultyMultiplier = 3
        }
        
        earnedShards = max(1, (correctPulses * difficultyMultiplier) + (currentLevel * 15))
        
        appState.neonShards += earnedShards
        appState.gameStats.colorSyncSessions += 1
        
        if currentStreak >= 10 {
            appState.unlockBadge(.deepFocus)
        }
        if currentStreak >= 15 {
            appState.unlockBadge(.perfectSync)
        }
        
        appState.recordGameSession(shards: 0)
    }
}

#Preview {
    NavigationView {
        ColorSyncPulseView()
            .environmentObject(AppState())
    }
}
