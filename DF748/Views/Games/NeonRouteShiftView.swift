//
//  NeonRouteShiftView.swift
//  DF748
//
//  Neon Route Shift mini-game with levels
//

import SwiftUI

struct NeonRouteShiftView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    @State private var gameState: GameState = .setup
    @State private var selectedDifficulty: DifficultyLevel = .easy
    @State private var currentLevel = 1
    @State private var playerLane = 1
    @State private var obstacles: [Obstacle] = []
    @State private var distance = 0
    @State private var levelStartDistance = 0  // Дистанция на начало уровня
    @State private var gameTimer: Timer?
    @State private var earnedShards = 0
    @State private var isPaused = false
    @State private var obstacleSpeed: Double = 0.02
    @State private var levelTarget = 100
    
    private let laneCount = 3
    private let maxLevels = 10
    
    enum GameState {
        case setup, playing, paused, levelComplete, finished
    }
    
    struct Obstacle: Identifiable {
        let id = UUID()
        var lane: Int
        var position: CGFloat
    }
    
    var body: some View {
        ZStack {
            Color("MBBackgroundDark")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("Neon Route Shift")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    
                    if gameState == .setup {
                        Text("Navigate lanes and avoid obstacles")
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
                
                // Stats during play
                if gameState == .playing || gameState == .paused {
                    HStack(spacing: 12) {
                        StatCard(icon: "target", label: "Level", value: "\(currentLevel)")
                        StatCard(icon: "road.lanes", label: "Progress", value: "\(distance - levelStartDistance)")
                        StatCard(icon: "flag.fill", label: "Goal", value: "\(levelTarget)")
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
                
                // Controls
                actionButtons
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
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
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if gameState == .playing && !isPaused {
                        if value.translation.width < -30 {
                            movePlayer(to: max(0, playerLane - 1))
                        } else if value.translation.width > 30 {
                            movePlayer(to: min(2, playerLane + 1))
                        }
                    }
                }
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
            Image(systemName: "arrow.left.arrow.right")
                .font(.system(size: 60))
                .foregroundColor(Color("MBAccentOrange"))
                .padding(.bottom, 8)
            
            VStack(spacing: 12) {
                InstructionRow(icon: "arrow.left.arrow.right.circle.fill", text: "Swipe or tap arrows to switch lanes")
                InstructionRow(icon: "exclamationmark.triangle.fill", text: "Avoid red obstacles")
                InstructionRow(icon: "arrow.up.circle.fill", text: "Complete 10 progressively harder levels")
                InstructionRow(icon: "speedometer", text: "Speed increases each level")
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
            let laneWidth = width / CGFloat(laneCount)
            
            ZStack {
                // Lanes background
                HStack(spacing: 0) {
                    ForEach(0..<laneCount, id: \.self) { lane in
                        Rectangle()
                            .fill(Color("MBCardDark").opacity(0.3))
                            .frame(width: laneWidth)
                            .overlay(
                                Rectangle()
                                    .stroke(Color("MBPrimaryBlue").opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                .frame(width: width, height: height)
                .cornerRadius(12)
                
                // Obstacles
                ForEach(obstacles) { obstacle in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [Color.red, Color.red.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: laneWidth - 16, height: 40)
                        .overlay(
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 20))
                        )
                        .position(
                            x: CGFloat(obstacle.lane) * laneWidth + laneWidth / 2,
                            y: obstacle.position * height
                        )
                }
                
                // Player
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color("MBAccentOrange"), Color("MBAccentOrange").opacity(0.6)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 25
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                .position(
                    x: CGFloat(playerLane) * laneWidth + laneWidth / 2,
                    y: height - 60
                )
                .animation(.easeInOut(duration: 0.15), value: playerLane)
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
                
                Text("Distance: \(distance)")
                    .font(.system(size: 18))
                    .foregroundColor(Color("MBAccentOrange"))
                
                if currentLevel < maxLevels {
                    Text("Next level speed: faster!")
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
    
    // MARK: - Results
    var resultsView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color("MBAccentOrange").opacity(0.2))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "flag.checkered")
                    .font(.system(size: 50))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            
            VStack(spacing: 12) {
                Text("Route Complete!")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                
                VStack(spacing: 16) {
                    ResultRow(label: "Highest Level", value: "\(currentLevel)", color: Color("MBPrimaryBlue"))
                    ResultRow(label: "Total Distance", value: "\(distance)", color: Color("MBPrimaryBlue"))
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
            } else if gameState == .playing && !isPaused {
                HStack(spacing: 16) {
                    Button(action: { movePlayer(to: max(0, playerLane - 1)) }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("MBPrimaryBlue"))
                            .cornerRadius(16)
                    }
                    .disabled(playerLane == 0)
                    .opacity(playerLane == 0 ? 0.5 : 1.0)
                    
                    Button(action: { movePlayer(to: min(2, playerLane + 1)) }) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("MBPrimaryBlue"))
                            .cornerRadius(16)
                    }
                    .disabled(playerLane == 2)
                    .opacity(playerLane == 2 ? 0.5 : 1.0)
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
        playerLane = 1
        obstacles = []
        distance = 0
        levelStartDistance = 0
        earnedShards = 0
        isPaused = false
        configureLevel()
        startGameLoop()
    }
    
    func resetGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        currentLevel = 1
        playerLane = 1
        obstacles = []
        distance = 0
        levelStartDistance = 0
        earnedShards = 0
        isPaused = false
    }
    
    func configureLevel() {
        let baseSpeed: Double
        switch selectedDifficulty {
        case .easy:
            baseSpeed = 0.008  // Было 0.015 - замедлено почти вдвое
        case .medium:
            baseSpeed = 0.012  // Было 0.020
        case .hard:
            baseSpeed = 0.018  // Было 0.028
        }
        
        // Более плавное увеличение сложности
        obstacleSpeed = baseSpeed + Double(currentLevel - 1) * 0.0015  // Было 0.003
        
        // Цель для прохождения каждого отдельного уровня
        switch selectedDifficulty {
        case .easy:
            levelTarget = 300 + (currentLevel - 1) * 50  // Намного больше времени
        case .medium:
            levelTarget = 250 + (currentLevel - 1) * 40
        case .hard:
            levelTarget = 200 + (currentLevel - 1) * 30
        }
    }
    
    func startGameLoop() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            if !isPaused && gameState == .playing {
                updateGame()
            }
        }
    }
    
    func updateGame() {
        // Move obstacles
        for i in 0..<obstacles.count {
            obstacles[i].position += obstacleSpeed
        }
        
        // Remove off-screen obstacles
        obstacles.removeAll { $0.position > 1.2 }
        
        // Add new obstacles with increased spacing
        let spacing: Double
        switch selectedDifficulty {
        case .easy:
            spacing = 0.35  // Больше расстояние между препятствиями
        case .medium:
            spacing = 0.28
        case .hard:
            spacing = 0.22
        }
        
        if obstacles.isEmpty || obstacles.last!.position > spacing {
            let lane = Int.random(in: 0..<laneCount)
            obstacles.append(Obstacle(lane: lane, position: -0.1))
        }
        
        // Check collision
        for obstacle in obstacles {
            if obstacle.lane == playerLane && obstacle.position > 0.85 && obstacle.position < 0.95 {
                endGame()
                return
            }
        }
        
        // Increment distance
        distance += 1
        
        // Check level complete - сравниваем пройденную дистанцию на текущем уровне
        let levelDistance = distance - levelStartDistance
        if levelDistance >= levelTarget {
            completeLevel()
        }
    }
    
    func movePlayer(to lane: Int) {
        guard lane >= 0 && lane < laneCount else { return }
        playerLane = lane
    }
    
    func togglePause() {
        isPaused.toggle()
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
        currentLevel += 1
        levelStartDistance = distance  // Запоминаем дистанцию на начало нового уровня
        playerLane = 1
        obstacles = []
        configureLevel()
        gameState = .playing
        startGameLoop()
    }
    
    func endGame() {
        gameTimer?.invalidate()
        gameTimer = nil
        finishGame()
    }
    
    func finishGame() {
        gameState = .finished
        
        let difficultyMultiplier: Int
        switch selectedDifficulty {
        case .easy: difficultyMultiplier = 1
        case .medium: difficultyMultiplier = 2
        case .hard: difficultyMultiplier = 3
        }
        
        earnedShards = max(1, (distance / 10) * difficultyMultiplier + currentLevel * 10)
        
        appState.neonShards += earnedShards
        appState.gameStats.neonRouteSessions += 1
        
        if distance > appState.gameStats.neonRouteBestDistance {
            appState.gameStats.neonRouteBestDistance = distance
        }
        
        if currentLevel > appState.gameStats.neonRouteHighestLevel {
            appState.gameStats.neonRouteHighestLevel = currentLevel
        }
        
        if distance >= 200 {
            appState.unlockBadge(.routeExplorer)
        }
        
        appState.recordGameSession(shards: 0)
    }
}

#Preview {
    NavigationView {
        NeonRouteShiftView()
            .environmentObject(AppState())
    }
}
