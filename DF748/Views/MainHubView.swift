//
//  MainHubView.swift
//  DF748
//
//  Main hub screen for Midnight Streak Challenge
//

import SwiftUI

struct MainHubView: View {
    @EnvironmentObject var appState: AppState
    @State private var showStreakTaps = false
    @State private var showNeonRoute = false
    @State private var showColorSync = false
    @State private var showRewards = false
    @State private var showSettings = false
    @State private var pulseAnimation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                Color("MBBackgroundDark")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header
                        VStack(spacing: 8) {
                            Text("Midnight Streak")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text(appState.currentMilestone.rawValue)
                                .font(.system(size: 15))
                                .foregroundColor(Color("MBAccentOrange"))
                        }
                        .padding(.top, 20)
                        
                        // Streak Summary Card
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Streak Level")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Text("\(appState.streakLevel)")
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(Color("MBPrimaryBlue"))
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 4) {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(Color("MBAccentOrange"))
                                }
                            }
                            
                            // Progress bar
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Next Milestone")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.7))
                                
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color("MBCardDark").opacity(0.5))
                                            .frame(height: 12)
                                        
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color("MBAccentOrange"))
                                            .frame(width: geo.size.width * appState.progressToNextMilestone, height: 12)
                                            .animation(.easeInOut(duration: 0.5), value: appState.progressToNextMilestone)
                                    }
                                }
                                .frame(height: 12)
                            }
                            
                            Text("Play today to keep your streak alive")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.6))
                                .italic()
                        }
                        .padding(20)
                        .background(Color("MBCardDark"))
                        .cornerRadius(16)
                        .shadow(
                            color: Color("MBPrimaryBlue").opacity(pulseAnimation ? 0.3 : 0.1),
                            radius: pulseAnimation ? 12 : 6
                        )
                        .padding(.horizontal, 20)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                                pulseAnimation = true
                            }
                        }
                        
                        // Quick Stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Stats")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            HStack(spacing: 12) {
                                StatCard(
                                    icon: "gamecontroller.fill",
                                    label: "Sessions",
                                    value: "\(appState.gameStats.totalSessions)"
                                )
                                
                                StatCard(
                                    icon: "star.fill",
                                    label: "Neon Shards",
                                    value: "\(appState.neonShards)"
                                )
                                
                                StatCard(
                                    icon: "calendar",
                                    label: "Active Days",
                                    value: "\(appState.activeDays.count)"
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Mini-games
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Play Challenges")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                            
                            VStack(spacing: 12) {
                                MiniGameCard(
                                    title: "Streak Taps",
                                    description: "10 levels • 3 difficulties • Quick reactions",
                                    icon: "hand.tap.fill",
                                    color: Color("MBPrimaryBlue"),
                                    bestLevel: appState.gameStats.streakTapsHighestLevel
                                ) {
                                    showStreakTaps = true
                                }
                                
                                MiniGameCard(
                                    title: "Neon Route Shift",
                                    description: "10 levels • 3 difficulties • Lane dodging",
                                    icon: "arrow.left.arrow.right",
                                    color: Color("MBAccentOrange"),
                                    bestLevel: appState.gameStats.neonRouteHighestLevel
                                ) {
                                    showNeonRoute = true
                                }
                                
                                MiniGameCard(
                                    title: "Color Sync Pulse",
                                    description: "10 levels • 3 difficulties • Perfect timing",
                                    icon: "waveform",
                                    color: Color("MBPrimaryBlue").opacity(0.8),
                                    bestLevel: appState.gameStats.colorSyncHighestLevel
                                ) {
                                    showColorSync = true
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Navigation buttons
                        VStack(spacing: 12) {
                            Button(action: {
                                showRewards = true
                            }) {
                                HStack {
                                    Image(systemName: "trophy.fill")
                                        .font(.system(size: 20))
                                    Text("Rewards & Badges")
                                        .font(.system(size: 17, weight: .semibold))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                                .foregroundColor(.white)
                                .padding(16)
                                .background(Color("MBCardDark"))
                                .cornerRadius(12)
                            }
                            
                            Button(action: {
                                showSettings = true
                            }) {
                                HStack {
                                    Image(systemName: "chart.bar.fill")
                                        .font(.system(size: 20))
                                    Text("Statistics & Settings")
                                        .font(.system(size: 17, weight: .semibold))
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                }
                                .foregroundColor(.white)
                                .padding(16)
                                .background(Color("MBCardDark"))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 30)
                    }
                }
            }
            .background(
                NavigationLink(destination: StreakTapsView(), isActive: $showStreakTaps) { EmptyView() }
            )
            .background(
                NavigationLink(destination: NeonRouteShiftView(), isActive: $showNeonRoute) { EmptyView() }
            )
            .background(
                NavigationLink(destination: ColorSyncPulseView(), isActive: $showColorSync) { EmptyView() }
            )
            .background(
                NavigationLink(destination: RewardsView(), isActive: $showRewards) { EmptyView() }
            )
            .background(
                NavigationLink(destination: SettingsView(), isActive: $showSettings) { EmptyView() }
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}


// MARK: - Mini Game Card Component
struct MiniGameCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let bestLevel: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(color.opacity(0.2))
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: icon)
                            .font(.system(size: 28))
                            .foregroundColor(color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                        
                        Text(description)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Text("Play")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color("MBPrimaryBlue"))
                        .cornerRadius(8)
                }
                .padding(16)
                
                if bestLevel > 0 {
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal, 16)
                    
                    HStack {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 12))
                            .foregroundColor(Color("MBAccentOrange"))
                        
                        Text("Best: Level \(bestLevel)")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
            }
            .background(Color("MBCardDark"))
            .cornerRadius(12)
        }
    }
}

#Preview {
    MainHubView()
        .environmentObject(AppState())
}

