//
//  ContentView.swift
//  DF748
//
//  Created by IGOR on 28/11/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()
    
    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainHubView()
                    .environmentObject(appState)
            } else {
                OnboardingView()
                    .environmentObject(appState)
            }
        }
    }
}

#Preview {
    ContentView()
}
