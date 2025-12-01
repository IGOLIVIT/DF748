//
//  StreakTapsView.swift
//  DF748
//
//  Streak Taps mini-game with levels and difficulty
//

import SwiftUI

struct StreakTapsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .setup
    @State private var selectedDifficulty: DifficultyLevel = .easy
    @State private var currentLevel = 1
    @State private var currentStreak = 0
    @State private var highlightedTile: Int? = nil
    @State private var highlightDuration: Double = 1.5
    @State private var round = 0
    @State private var roundsPerLevel = 8
    @State private var earnedShards = 0
    @State private var isPaused = false
    @State private var gameTimer: Timer?
    
    private let gridSize = 3
    private let totalTiles = 9
    private let maxLevels = 10
    
    enum GameState {
        case setup, playing, paused, levelComplete, finished
    }
    
    var body: some View {
        ZStack {
            Color("MBBackgroundDark")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Text("Streak Taps")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        if gameState == .setup {
                            Text("Tap the highlighted tiles as quickly as you can")
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Difficulty selection
                    if gameState == .setup {
                        difficultySelector
                            .padding(.horizontal, 20)
                    }
                    
                    // Game stats during play
                    if gameState == .playing || gameState == .paused {
                        HStack(spacing: 12) {
                            StatCard(icon: "target", label: "Level", value: "\(currentLevel)")
                            StatCard(icon: "flame.fill", label: "Streak", value: "\(currentStreak)")
                            StatCard(icon: "circle.grid.3x3.fill", label: "Round", value: "\(round)/\(roundsPerLevel)")
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Game content
                    if gameState == .setup {
                        instructionsView
                            .padding(.horizontal, 20)
                    } else if gameState == .playing || gameState == .paused {
                        gameGrid
                            .padding(.horizontal, 20)
                            .blur(radius: isPaused ? 5 : 0)
                            .overlay(
                                pauseOverlay
                            )
                    } else if gameState == .levelComplete {
                        levelCompleteView
                            .padding(.horizontal, 20)
                    } else if gameState == .finished {
                        resultsView
                            .padding(.horizontal, 20)
                    }
                    
                    // Action buttons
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
    
    // MARK: - Instructions View
    var instructionsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "hand.tap.fill")
                .font(.system(size: 60))
                .foregroundColor(Color("MBAccentOrange"))
                .padding(.bottom, 8)
            
            VStack(spacing: 12) {
                InstructionRow(icon: "target", text: "Tap tiles that light up")
                InstructionRow(icon: "timer", text: "React quickly before they fade")
                InstructionRow(icon: "arrow.up.circle.fill", text: "Progress through 10 levels")
                InstructionRow(icon: "sparkles", text: "Higher levels = faster speed")
            }
            .padding(20)
            .background(Color("MBCardDark"))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Game Grid
    var gameGrid: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, 400)
            let tileSize = (size - CGFloat(gridSize - 1) * 12) / CGFloat(gridSize)
            
            VStack(spacing: 12) {
                ForEach(0..<gridSize, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(0..<gridSize, id: \.self) { col in
                            let index = row * gridSize + col
                            TileView(
                                isHighlighted: highlightedTile == index,
                                size: tileSize,
                                isPaused: isPaused
                            )
                            .onTapGesture {
                                if !isPaused {
                                    handleTileTap(index)
                                }
                            }
                        }
                    }
                }
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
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
    
    // MARK: - Level Complete View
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
                
                Text("Streak: \(currentStreak)")
                    .font(.system(size: 18))
                    .foregroundColor(Color("MBAccentOrange"))
                
                if currentLevel < maxLevels {
                    Text("Ready for next level?")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.7))
                } else {
                    Text("All levels completed! 🎉")
                        .font(.system(size: 15))
                        .foregroundColor(Color("MBAccentOrange"))
                }
            }
            .padding(20)
            .background(Color("MBCardDark"))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Results View
    var resultsView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color("MBAccentOrange").opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            .padding(.top, 20)
            
            VStack(spacing: 12) {
                Text("Game Complete!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    ResultRow(label: "Highest Level", value: "\(currentLevel)", color: Color("MBPrimaryBlue"))
                    ResultRow(label: "Best Streak", value: "\(currentStreak)", color: Color("MBPrimaryBlue"))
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
        round = 0
        earnedShards = 0
        isPaused = false
        configureLevel()
        nextRound()
    }
    
    func resetGame() {
        currentLevel = 1
        currentStreak = 0
        round = 0
        highlightedTile = nil
        earnedShards = 0
        isPaused = false
    }
    
    func configureLevel() {
        // Adjust difficulty based on level and selected difficulty
        let baseDuration: Double
        switch selectedDifficulty {
        case .easy:
            baseDuration = 2.5  // Было 1.8 - увеличено для комфортной игры
        case .medium:
            baseDuration = 1.8  // Было 1.3
        case .hard:
            baseDuration = 1.3  // Было 0.9
        }
        
        // Decrease time as level increases - более плавно
        highlightDuration = max(0.7, baseDuration - Double(currentLevel - 1) * 0.08)  // Было 0.1
        roundsPerLevel = 8 + (currentLevel - 1) * 2 // More rounds per level as you progress
    }
    
    func nextRound() {
        guard round < roundsPerLevel else {
            completeLevel()
            return
        }
        
        round += 1
        
        // Первый раунд - дать больше времени подготовиться
        let delay = round == 1 ? 1.0 : 0.5
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            highlightedTile = Int.random(in: 0..<totalTiles)
            
            // Auto-fail if not tapped in time
            DispatchQueue.main.asyncAfter(deadline: .now() + highlightDuration) {
                if highlightedTile != nil && gameState == .playing && !isPaused {
                    failLevel()
                }
            }
        }
    }
    
    func handleTileTap(_ index: Int) {
        guard gameState == .playing, !isPaused, let highlighted = highlightedTile else { return }
        
        if index == highlighted {
            // Correct tap
            currentStreak += 1
            highlightedTile = nil
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if gameState == .playing {
                    nextRound()
                }
            }
        } else {
            // Wrong tap
            failLevel()
        }
    }
    
    func completeLevel() {
        if currentLevel >= maxLevels {
            finishGame()
        } else {
            gameState = .levelComplete
        }
    }
    
    func nextLevel() {
        currentLevel += 1
        round = 0
        configureLevel()
        gameState = .playing
        nextRound()
    }
    
    func failLevel() {
        highlightedTile = nil
        finishGame()
    }
    
    func togglePause() {
        isPaused.toggle()
    }
    
    func finishGame() {
        gameState = .finished
        
        // Calculate shards based on performance
        let difficultyMultiplier: Int
        switch selectedDifficulty {
        case .easy: difficultyMultiplier = 1
        case .medium: difficultyMultiplier = 2
        case .hard: difficultyMultiplier = 3
        }
        
        earnedShards = max(1, (currentStreak * difficultyMultiplier) + (currentLevel * 5))
        
        // Update app state
        appState.neonShards += earnedShards
        appState.gameStats.streakTapsSessions += 1
        
        if currentStreak > appState.gameStats.streakTapsBestStreak {
            appState.gameStats.streakTapsBestStreak = currentStreak
        }
        
        if currentLevel > appState.gameStats.streakTapsHighestLevel {
            appState.gameStats.streakTapsHighestLevel = currentLevel
        }
        
        // Check for badges
        if currentStreak >= 10 {
            appState.unlockBadge(.deepFocus)
        }
        if currentLevel >= maxLevels {
            appState.unlockBadge(.streakMaster)
        }
        
        appState.recordGameSession(shards: 0)
    }
}

// MARK: - Tile View
struct TileView: View {
    let isHighlighted: Bool
    let size: CGFloat
    let isPaused: Bool
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(isHighlighted ? Color("MBAccentOrange") : Color("MBCardDark"))
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isHighlighted ? Color("MBAccentOrange").opacity(0.5) : Color.clear, lineWidth: 4)
                )
            
            if isHighlighted && !isPaused {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: size * 0.4))
                    .foregroundColor(.white)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isHighlighted)
        .shadow(color: isHighlighted ? Color("MBAccentOrange").opacity(0.5) : Color.clear, radius: 10)
    }
}

#Preview {
    NavigationView {
        StreakTapsView()
            .environmentObject(AppState())
    }
}
