//
//  AppView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 13.04.2026.
//

import SwiftUI

struct AppView: View {
    
    @State var appState: AppState = AppState()
    @State var authManager = AuthManager(service: FirebaseAuthService())
    @State var userManager = UserManager(service: FirestoreUserService())
    @State var avatarManager = AvatarManager(service: FirestoreAvatarService(), imageService: FirebaseImageGenerationService())
    // TODO: Switch to FirestoreChatService (chat plan step 11)
    @State var chatManager = ChatManager(service: MockChatService())
    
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
        .environment(authManager)
        .environment(userManager)
        .environment(avatarManager)
        .environment(chatManager)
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
    AppView(
        appState: AppState(showTabBar: true),
        authManager: AuthManager(service: MockAuthService()),
        userManager: UserManager(service: MockUserService()),
        avatarManager: AvatarManager(service: MockAvatarService(), imageService: MockImageGenerationService()),
        chatManager: ChatManager(service: MockChatService())
    )
    
}
#Preview("AppView - Onboarding") {
    AppView(
        appState: AppState(showTabBar: false),
        authManager: AuthManager(service: MockAuthService()),
        userManager: UserManager(service: MockUserService()),
        avatarManager: AvatarManager(service: MockAvatarService(), imageService: MockImageGenerationService()),
        chatManager: ChatManager(service: MockChatService())
    )
}
