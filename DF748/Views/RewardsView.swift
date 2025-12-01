//
//  RewardsView.swift
//  DF748
//
//  Rewards and Progress screen
//

import SwiftUI

struct RewardsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color("MBBackgroundDark")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    Text("Rewards & Badges")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    // Neon Shards
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "sparkles")
                                .font(.system(size: 24))
                                .foregroundColor(Color("MBAccentOrange"))
                            
                            Text("Neon Shards")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("\(appState.neonShards)")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(Color("MBAccentOrange"))
                        }
                        
                        Text("Earned by completing challenges and building your streak")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(20)
                    .background(Color("MBCardDark"))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    
                    // Milestone
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color("MBPrimaryBlue"))
                            
                            Text("Current Milestone")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(appState.currentMilestone.rawValue)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color("MBPrimaryBlue"))
                            
                            Text("\(appState.gameStats.totalSessions) sessions completed")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        
                        if appState.currentMilestone != .focusMaster {
                            let nextMilestone = nextMilestoneTitle()
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Next: \(nextMilestone.rawValue)")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.8))
                                
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color("MBCardDark").opacity(0.5))
                                            .frame(height: 10)
                                        
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color("MBPrimaryBlue"))
                                            .frame(width: geo.size.width * appState.progressToNextMilestone, height: 10)
                                            .animation(.easeInOut(duration: 0.5), value: appState.progressToNextMilestone)
                                    }
                                }
                                .frame(height: 10)
                                
                                Text("\(nextMilestone.requiredSessions - appState.gameStats.totalSessions) more sessions needed")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                    }
                    .padding(20)
                    .background(Color("MBCardDark"))
                    .cornerRadius(16)
                    .padding(.horizontal, 20)
                    
                    // Badges
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "rosette")
                                .font(.system(size: 24))
                                .foregroundColor(Color("MBAccentOrange"))
                            
                            Text("Streak Badges")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(StreakBadge.allCases, id: \.self) { badge in
                                BadgeCard(
                                    badge: badge,
                                    isUnlocked: appState.isBadgeUnlocked(badge)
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
    }
    
    func nextMilestoneTitle() -> MilestoneTitle {
        let sessions = appState.gameStats.totalSessions
        return MilestoneTitle.allCases.first { $0.requiredSessions > sessions } ?? .focusMaster
    }
}

// MARK: - Badge Card Component
struct BadgeCard: View {
    let badge: StreakBadge
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? Color("MBPrimaryBlue").opacity(0.2) : Color("MBCardDark").opacity(0.3))
                    .frame(width: 60, height: 60)
                
                Image(systemName: badge.icon)
                    .font(.system(size: 28))
                    .foregroundColor(isUnlocked ? Color("MBAccentOrange") : Color.white.opacity(0.3))
            }
            
            VStack(spacing: 4) {
                Text(badge.rawValue)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isUnlocked ? .white : .white.opacity(0.5))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                
                Text(badge.description)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(12)
        .background(isUnlocked ? Color("MBCardDark") : Color("MBCardDark").opacity(0.5))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isUnlocked ? Color("MBPrimaryBlue").opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .opacity(isUnlocked ? 1.0 : 0.6)
    }
}

#Preview {
    NavigationView {
        RewardsView()
            .environmentObject(AppState())
    }
}

