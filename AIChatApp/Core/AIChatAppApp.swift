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
    configureFirebase()
    return true
  }

  private func configureFirebase() {
    switch BuildConfiguration.current {
    case .mock:
      // Mock build works on mock services only, Firebase is not needed.
      break
    case .dev:
      // Dev uses its own file because its bundle ID is different (.dev).
      guard
        let path = Bundle.main.path(forResource: "GoogleService-Info-Dev", ofType: "plist"),
        let options = FirebaseOptions(contentsOfFile: path)
      else {
        fatalError("GoogleService-Info-Dev.plist not found. Download it from Firebase Console for bundle ID com.alanparastaev.AIChatApp.dev.")
      }
      FirebaseApp.configure(options: options)
    case .prod:
      // Reads GoogleService-Info.plist.
      FirebaseApp.configure()
    }
  }
}
