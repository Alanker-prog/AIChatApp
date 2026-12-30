//
//  AIChatAppApp.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 10.04.2026.
//

import SwiftUI
import SwiftData
import FirebaseCore

@main
struct AIChatAppApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            AppView()
                .environment(delegate.dependencies.authManager)
                .environment(delegate.dependencies.userManager)
                .environment(delegate.dependencies.avatarManager)
                .environment(delegate.dependencies.chatManager)
        }
        .modelContainer(for: RecentAvatarEntity.self)
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    
    private(set) var dependencies: Dependencies!
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        
        let config: BuildConfiguration
        
        #if MOCK
        config = .mock(signedIn: true)
        #elseif DEV
        config = .dev
        #else
        config = .prod
        #endif
        
        config.configure()
        dependencies = Dependencies(config: config)
        return true
    }
}

enum BuildConfiguration {
    case mock(signedIn: Bool), dev, prod
    
    func configure() {
        switch self {
        case .mock:
            // Mock build does NOT run Firebase
            break
        case .dev:
            let plist = Bundle.main.path(forResource: "GoogleService-Info-Dev", ofType: "plist")!
            let options = FirebaseOptions(contentsOfFile: plist)!
            FirebaseApp.configure(options: options)
        case .prod:
            let plist = Bundle.main.path(forResource: "GoogleService-Info-Prod", ofType: "plist")!
            let options = FirebaseOptions(contentsOfFile: plist)!
            FirebaseApp.configure(options: options)
        }
    }
}

@MainActor
struct Dependencies {
    let authManager: AuthManager
    let userManager: UserManager
    let avatarManager: AvatarManager
    let chatManager: ChatManager

    init(config: BuildConfiguration) {
        switch config {
        case .mock(let signedIn):
            authManager = AuthManager(service: MockAuthService(user: signedIn ? .mock() : nil))
            userManager = UserManager(service: MockUserService())
            avatarManager = AvatarManager(service: MockAvatarService(delay: 1), imageService: MockImageGenerationService())
            chatManager = ChatManager(service: MockChatService(delay: 1))
        case .dev:
            authManager = AuthManager(service: FirebaseAuthService())
            userManager = UserManager(service: FirestoreUserService())
            avatarManager = AvatarManager(service: FirestoreAvatarService(), imageService: FirebaseImageGenerationService())
            chatManager = ChatManager(service: FirestoreChatService())
        case .prod:
            authManager = AuthManager(service: FirebaseAuthService())
            userManager = UserManager(service: FirestoreUserService())
            avatarManager = AvatarManager(service: FirestoreAvatarService(), imageService: FirebaseImageGenerationService())
            chatManager = ChatManager(service: FirestoreChatService())
        }
    }
}
