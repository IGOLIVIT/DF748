//
//  SettingsView.swift
//  DF748
//
//  Statistics and Settings screen
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    @State private var showResetConfirmation = false
    
    var body: some View {
        ZStack {
            Color("MBBackgroundDark")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    Text("Statistics & Settings")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    // Statistics Block
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color("MBPrimaryBlue"))
                            
                            Text("Your Statistics")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.2))
                        
                        VStack(spacing: 16) {
                            StatisticRow(
                                icon: "gamecontroller.fill",
                                label: "Total Sessions",
                                value: "\(appState.gameStats.totalSessions)"
                            )
                            
                            StatisticRow(
                                icon: "calendar",
                                label: "Active Days",
                                value: "\(appState.activeDays.count)"
                            )
                            
                            StatisticRow(
                                icon: "star.fill",
                                label: "Most Played Game",
                                value: appState.gameStats.mostPlayedGame
                            )
                            
                            StatisticRow(
                                icon: "bolt.fill",
                                label: "Streak Level",
                                value: "\(appState.streakLevel)"
                            )
                            
                            Divider()
                                .background(Color.white.opacity(0.1))
                            
                            // Per-game stats
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Game Records")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.9))
                                
                                GameStatRow(
                                    gameName: "Streak Taps",
                                    sessions: appState.gameStats.streakTapsSessions,
                                    bestScore: "Streak: \(appState.gameStats.streakTapsBestStreak)",
                                    bestLevel: appState.gameStats.streakTapsHighestLevel
                                )
                                
                                GameStatRow(
                                    gameName: "Neon Route Shift",
                                    sessions: appState.gameStats.neonRouteSessions,
                                    bestScore: "Distance: \(appState.gameStats.neonRouteBestDistance)",
                                    bestLevel: appState.gameStats.neonRouteHighestLevel
                                )
                                
                                GameStatRow(
                                    gameName: "Color Sync Pulse",
                                    sessions: appState.gameStats.colorSyncSessions,
                                    bestScore: "Streak: \(appState.gameStats.colorSyncBestStreak)",
                                    bestLevel: appState.gameStats.colorSyncHighestLevel
                                )
                            }
                        }
                    }
                    .padding(20)
                    .background(Color("MBCardDark"))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    
                    // Settings Block
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color("MBAccentOrange"))
                            
                            Text("Settings")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Divider()
                            .background(Color.white.opacity(0.2))
                        
                        VStack(spacing: 12) {
                            Button(action: {
                                showResetConfirmation = true
                            }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.red)
                                    
                                    Text("Reset Progress")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(.red.opacity(0.7))
                                }
                                .padding(16)
                                .background(Color.red.opacity(0.15))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding(20)
                    .background(Color("MBCardDark"))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .alert(isPresented: $showResetConfirmation) {
            Alert(
                title: Text("Reset Progress"),
                message: Text("Are you sure you want to erase all streaks, shards and badges? This action cannot be undone."),
                primaryButton: .cancel(),
                secondaryButton: .destructive(Text("Reset")) {
                    appState.resetAllProgress()
                }
            )
        }
    }
}

// MARK: - Statistic Row Component
struct StatisticRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color("MBAccentOrange"))
                    .frame(width: 24)
                
                Text(label)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Game Stat Row Component
struct GameStatRow: View {
    let gameName: String
    let sessions: Int
    let bestScore: String
    let bestLevel: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(gameName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
            
            HStack {
                Text("\(sessions) sessions")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("•")
                    .foregroundColor(.white.opacity(0.4))
                
                Text(bestScore)
                    .font(.system(size: 13))
                    .foregroundColor(Color("MBPrimaryBlue"))
                
                if bestLevel > 0 {
                    Text("•")
                        .foregroundColor(.white.opacity(0.4))
                    
                    HStack(spacing: 4) {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 10))
                        Text("Lv. \(bestLevel)")
                    }
                    .font(.system(size: 13))
                    .foregroundColor(Color("MBAccentOrange"))
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationView {
        SettingsView()
            .environmentObject(AppState())
    }
}

