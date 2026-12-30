//
//  AppView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 13.04.2026.
//

import SwiftUI

struct AppView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(UserManager.self) private var userManager
    
    @State var appState: AppState = AppState()
    @State private var didStart = false
    
    var body: some View {
        AppViewBuilder(
            showTabbar: appState.showTabBar,
            tabbarView: {
                TabBarView()
            },
            onboarding: {
               WelcomeView()
            }
        )
        .environment(appState)
        .preferredColorScheme(appState.isDarkMode ? .dark : .light)
        .task {
            guard !didStart else { return }
            didStart = true
            authManager.startListening()
            await signInIfNeeded()
        }
    }
    
    private func signInIfNeeded() async {
        do {
            let auth = try await authManager.signInAnonymouslyIfNeeded()
            try await userManager.loadOrCreateUser(auth: auth)
        } catch {
            print("Sign in failed: \(error)")
        }
    }
}
#Preview("AppView - Tabbar") {
    AppView(appState: AppState(showTabBar: true)).previewEnvironment()
}
#Preview("AppView - Onboarding") {
    AppView(appState: AppState(showTabBar: false)).previewEnvironment()
}
