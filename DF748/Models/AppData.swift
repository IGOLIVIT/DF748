//
//  AppData.swift
//  DF748
//
//  Data models and persistence for Midnight Streak Challenge
//

import Foundation
import SwiftUI
import Combine

// MARK: - Difficulty Level
enum DifficultyLevel: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var color: String {
        switch self {
        case .easy: return "MBPrimaryBlue"
        case .medium: return "MBAccentOrange"
        case .hard: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .easy: return "star.fill"
        case .medium: return "flame.fill"
        case .hard: return "bolt.fill"
        }
    }
}

// MARK: - Badge System
enum StreakBadge: String, CaseIterable, Codable {
    case firstNightStreak = "First Night Streak"
    case deepFocus = "Deep Focus"
    case comebackNight = "Comeback Night"
    case streakMaster = "Streak Master"
    case perfectSync = "Perfect Sync"
    case routeExplorer = "Route Explorer"
    
    var description: String {
        switch self {
        case .firstNightStreak: return "Complete your first game"
        case .deepFocus: return "Reach a streak of 10 in any game"
        case .comebackNight: return "Return after a break"
        case .streakMaster: return "Reach streak level 5"
        case .perfectSync: return "Perfect run in Color Sync"
        case .routeExplorer: return "Survive 50 steps in Neon Route"
        }
    }
    
    var icon: String {
        switch self {
        case .firstNightStreak: return "star.fill"
        case .deepFocus: return "bolt.fill"
        case .comebackNight: return "arrow.uturn.forward.circle.fill"
        case .streakMaster: return "crown.fill"
        case .perfectSync: return "checkmark.seal.fill"
        case .routeExplorer: return "map.fill"
        }
    }
}

// MARK: - Milestone System
enum MilestoneTitle: String, CaseIterable, Codable {
    case neonBeginner = "Neon Beginner"
    case streakExplorer = "Streak Explorer"
    case midnightSpecialist = "Midnight Specialist"
    case focusMaster = "Focus Master"
    
    var requiredSessions: Int {
        switch self {
        case .neonBeginner: return 0
        case .streakExplorer: return 10
        case .midnightSpecialist: return 25
        case .focusMaster: return 50
        }
    }
}

// MARK: - Game Statistics
struct GameStats: Codable {
    var streakTapsBestStreak: Int = 0
    var streakTapsSessions: Int = 0
    var streakTapsHighestLevel: Int = 0
    
    var neonRouteBestDistance: Int = 0
    var neonRouteSessions: Int = 0
    var neonRouteHighestLevel: Int = 0
    
    var colorSyncBestStreak: Int = 0
    var colorSyncSessions: Int = 0
    var colorSyncHighestLevel: Int = 0
    
    var totalSessions: Int {
        streakTapsSessions + neonRouteSessions + colorSyncSessions
    }
    
    var mostPlayedGame: String {
        let games = [
            ("Streak Taps", streakTapsSessions),
            ("Neon Route Shift", neonRouteSessions),
            ("Color Sync Pulse", colorSyncSessions)
        ]
        return games.max(by: { $0.1 < $1.1 })?.0 ?? "None"
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var hasCompletedOnboarding: Bool {
        didSet { save() }
    }
    
    @Published var streakLevel: Int {
        didSet { save() }
    }
    
    @Published var neonShards: Int {
        didSet { save() }
    }
    
    @Published var unlockedBadges: Set<String> {
        didSet { save() }
    }
    
    @Published var gameStats: GameStats {
        didSet { save() }
    }
    
    @Published var activeDays: Set<String> {
        didSet { save() }
    }
    
    @Published var lastPlayedDate: Date? {
        didSet { save() }
    }
    
    init() {
        // Load from UserDefaults
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.streakLevel = UserDefaults.standard.integer(forKey: "streakLevel")
        self.neonShards = UserDefaults.standard.integer(forKey: "neonShards")
        
        if let badgesData = UserDefaults.standard.data(forKey: "unlockedBadges"),
           let badges = try? JSONDecoder().decode(Set<String>.self, from: badgesData) {
            self.unlockedBadges = badges
        } else {
            self.unlockedBadges = []
        }
        
        if let statsData = UserDefaults.standard.data(forKey: "gameStats"),
           let stats = try? JSONDecoder().decode(GameStats.self, from: statsData) {
            self.gameStats = stats
        } else {
            self.gameStats = GameStats()
        }
        
        if let daysData = UserDefaults.standard.data(forKey: "activeDays"),
           let days = try? JSONDecoder().decode(Set<String>.self, from: daysData) {
            self.activeDays = days
        } else {
            self.activeDays = []
        }
        
        if let timestamp = UserDefaults.standard.object(forKey: "lastPlayedDate") as? TimeInterval {
            self.lastPlayedDate = Date(timeIntervalSince1970: timestamp)
        } else {
            self.lastPlayedDate = nil
        }
    }
    
    private func save() {
        UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding")
        UserDefaults.standard.set(streakLevel, forKey: "streakLevel")
        UserDefaults.standard.set(neonShards, forKey: "neonShards")
        
        if let badgesData = try? JSONEncoder().encode(unlockedBadges) {
            UserDefaults.standard.set(badgesData, forKey: "unlockedBadges")
        }
        
        if let statsData = try? JSONEncoder().encode(gameStats) {
            UserDefaults.standard.set(statsData, forKey: "gameStats")
        }
        
        if let daysData = try? JSONEncoder().encode(activeDays) {
            UserDefaults.standard.set(daysData, forKey: "activeDays")
        }
        
        if let date = lastPlayedDate {
            UserDefaults.standard.set(date.timeIntervalSince1970, forKey: "lastPlayedDate")
        }
    }
    
    func resetAllProgress() {
        hasCompletedOnboarding = true // Keep onboarding complete
        streakLevel = 0
        neonShards = 0
        unlockedBadges = []
        gameStats = GameStats()
        activeDays = []
        lastPlayedDate = nil
    }
    
    func recordGameSession(shards: Int) {
        neonShards += shards
        streakLevel += 1
        
        // Record active day
        let today = dateString(from: Date())
        activeDays.insert(today)
        
        // Check for comeback badge
        if let lastPlayed = lastPlayedDate {
            let daysSince = Calendar.current.dateComponents([.day], from: lastPlayed, to: Date()).day ?? 0
            if daysSince >= 1 {
                unlockBadge(.comebackNight)
            }
        }
        
        lastPlayedDate = Date()
        
        // Check milestone badges
        if gameStats.totalSessions >= 1 {
            unlockBadge(.firstNightStreak)
        }
        if streakLevel >= 5 {
            unlockBadge(.streakMaster)
        }
    }
    
    func unlockBadge(_ badge: StreakBadge) {
        unlockedBadges.insert(badge.rawValue)
    }
    
    func isBadgeUnlocked(_ badge: StreakBadge) -> Bool {
        unlockedBadges.contains(badge.rawValue)
    }
    
    var currentMilestone: MilestoneTitle {
        let sessions = gameStats.totalSessions
        if sessions >= MilestoneTitle.focusMaster.requiredSessions {
            return .focusMaster
        } else if sessions >= MilestoneTitle.midnightSpecialist.requiredSessions {
            return .midnightSpecialist
        } else if sessions >= MilestoneTitle.streakExplorer.requiredSessions {
            return .streakExplorer
        }
        return .neonBeginner
    }
    
    var progressToNextMilestone: Double {
        let sessions = gameStats.totalSessions
        let current = currentMilestone
        
        if current == .focusMaster {
            return 1.0
        }
        
        let nextMilestone = MilestoneTitle.allCases.first { $0.requiredSessions > sessions } ?? .focusMaster
        let currentRequired = current.requiredSessions
        let nextRequired = nextMilestone.requiredSessions
        let progress = Double(sessions - currentRequired) / Double(nextRequired - currentRequired)
        return min(max(progress, 0), 1.0)
    }
    
    private func dateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

