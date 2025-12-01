//
//  OnboardingView.swift
//  DF748
//
//  Onboarding flow for Midnight Streak Challenge
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0
    @State private var animateContent = false
    private let totalPages = 4
    
    var body: some View {
        ZStack {
            // Animated background
            LinearGradient(
                colors: [
                    Color("MBBackgroundDark"),
                    Color("MBPrimaryBlue").opacity(0.1),
                    Color("MBBackgroundDark")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Page content
                    Group {
                        switch currentPage {
                        case 0:
                            OnboardingPage1()
                        case 1:
                            OnboardingPage2()
                        case 2:
                            OnboardingPage3()
                        case 3:
                            OnboardingPage4()
                        default:
                            OnboardingPage1()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .opacity(animateContent ? 1 : 0)
                    .offset(y: animateContent ? 0 : 20)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .onChange(of: currentPage) { _ in
                        animateContent = false
                        withAnimation(.easeOut(duration: 0.4)) {
                            animateContent = true
                        }
                    }
                    
                    Spacer(minLength: 30)
                    
                    // Page indicators
                    HStack(spacing: 8) {
                        ForEach(0..<totalPages, id: \.self) { index in
                            Circle()
                                .fill(index == currentPage ? Color("MBAccentOrange") : Color("MBCardDark"))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        }
                    }
                    .padding(.vertical, 20)
                    
                    // Action button
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            if currentPage < totalPages - 1 {
                                currentPage += 1
                            } else {
                                appState.hasCompletedOnboarding = true
                            }
                        }
                    }) {
                        Text(currentPage == totalPages - 1 ? "Start My Streak" : "Continue")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color("MBPrimaryBlue"))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                }
                .frame(minHeight: UIScreen.main.bounds.height - 100)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                animateContent = true
            }
        }
    }
}

// MARK: - Page 1
struct OnboardingPage1: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 60)
            
            // Visual illustration
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("MBPrimaryBlue").opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                Image(systemName: "bolt.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            .padding(.bottom, 20)
            
            // Title
            Text("Short Streak Challenges")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Description
            Text("Quick neon mini-challenges designed to train your focus and reaction. Each session takes just a few minutes.")
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .lineSpacing(4)
            
            Spacer(minLength: 40)
        }
    }
}

// MARK: - Page 2
struct OnboardingPage2: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 60)
            
            // Visual illustration
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color("MBPrimaryBlue").opacity(0.4), Color("MBAccentOrange").opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 180, height: 180)
                
                VStack(spacing: 12) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 60))
                        .foregroundColor(Color("MBAccentOrange"))
                    
                    Text("ONE STREAK")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.bottom, 20)
            
            // Title
            Text("One Streak For All Games")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Description
            Text("Every challenge you complete contributes to a single unified streak. Build your focus level and unlock rewards.")
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .lineSpacing(4)
            
            Spacer(minLength: 40)
        }
    }
}

// MARK: - Page 3
struct OnboardingPage3: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 60)
            
            // Visual illustration
            ZStack {
                ForEach(0..<3) { i in
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("MBPrimaryBlue").opacity(0.6), lineWidth: 3)
                        .frame(width: 140 - CGFloat(i * 20), height: 140 - CGFloat(i * 20))
                        .rotationEffect(.degrees(Double(i * 15)))
                }
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            .frame(height: 200)
            .padding(.bottom, 20)
            
            // Title
            Text("Track Your Progress")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Description
            Text("See how often you return, which games you play most, and what badges you unlock. Earn Neon Shards and climb milestones.")
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .lineSpacing(4)
            
            Spacer(minLength: 40)
        }
    }
}

// MARK: - Page 4
struct OnboardingPage4: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 60)
            
            // Visual illustration
            ZStack {
                Circle()
                    .fill(Color("MBCardDark"))
                    .frame(width: 200, height: 200)
                
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [Color("MBPrimaryBlue"), Color("MBAccentOrange"), Color("MBPrimaryBlue")],
                            center: .center
                        ),
                        lineWidth: 8
                    )
                    .frame(width: 180, height: 180)
                
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 70))
                    .foregroundColor(Color("MBAccentOrange"))
            }
            .padding(.bottom, 20)
            
            // Title
            Text("Play When It Fits")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // Description
            Text("Sessions are short and can be played anytime. Build your midnight streak one challenge at a time.")
                .font(.system(size: 17))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .lineSpacing(4)
            
            Spacer(minLength: 40)
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}

