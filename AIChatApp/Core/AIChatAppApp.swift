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
        }
        .modelContainer(for: RecentAvatarEntity.self)
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
    FirebaseApp.configure()

    return true
  }
}
