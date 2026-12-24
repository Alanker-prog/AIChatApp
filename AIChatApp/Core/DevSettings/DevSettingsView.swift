//
//  DevSettingsView.swift
//  AIChatApp
//

import SwiftUI
import UIKit

/// Debug info for testers: which build, which user, which device.
/// Shown only in Mock and Dev builds (button on ExploreView).
struct DevSettingsView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @Environment(AuthManager.self) private var authManager
    @Environment(UserManager.self) private var userManager

    @State private var didCopy = false

    var body: some View {
        NavigationStack {
            List {
                section("Build", rows: buildRows)
                section("Auth", rows: authRows)
                section("User (Firestore)", rows: userRows)
                section("App state", rows: appStateRows)
                section("Device", rows: deviceRows)

                Section {
                    Button(didCopy ? "Copied" : "Copy all info") {
                        onCopyAllPressed()
                    }
                } footer: {
                    Text("Paste it into a bug report together with a screenshot.")
                }
            }
            .navigationTitle("Dev Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Rows

    private var buildRows: [(String, String)] {
        let info = Bundle.main.infoDictionary
        return [
            ("Configuration", BuildConfiguration.current.rawValue),
            ("Bundle ID", Bundle.main.bundleIdentifier ?? "-"),
            ("Version", info?["CFBundleShortVersionString"] as? String ?? "-"),
            ("Build", info?["CFBundleVersion"] as? String ?? "-")
        ]
    }

    private var authRows: [(String, String)] {
        guard let auth = authManager.currentUser else {
            return [("Status", "Not signed in")]
        }
        return [
            ("UID", auth.uid),
            ("Anonymous", auth.isAnonymous ? "Yes" : "No"),
            ("Email", auth.email ?? "-"),
            ("Display name", auth.displayName ?? "-"),
            ("Created", format(auth.creationDate)),
            ("Last sign in", format(auth.lastSignInDate))
        ]
    }

    private var userRows: [(String, String)] {
        guard let user = userManager.currentUser else {
            return [("Status", "Not loaded")]
        }
        return [
            ("User ID", user.userID),
            ("Display name", user.displayName ?? "-"),
            ("Onboarding done", format(user.didCompleteOnboarding)),
            ("Profile color", user.profileColorHex ?? "-"),
            ("Profile image", user.profileImageURL ?? "-"),
            ("Created", format(user.creationDate))
        ]
    }

    private var appStateRows: [(String, String)] {
        [
            ("Show tab bar", format(appState.showTabBar)),
            ("Dark mode", format(appState.isDarkMode))
        ]
    }

    private var deviceRows: [(String, String)] {
        [
            ("Model", UIDevice.current.model),
            ("System", "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"),
            ("Locale", Locale.current.identifier),
            ("Time zone", TimeZone.current.identifier),
            ("Now", format(Date.now))
        ]
    }

    // MARK: - Views

    private func section(_ title: String, rows: [(String, String)]) -> some View {
        Section(title) {
            ForEach(rows, id: \.0) { row in
                LabeledContent(row.0) {
                    Text(row.1)
                        .textSelection(.enabled)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
    }

    // MARK: - Actions

    private func onCopyAllPressed() {
        let sections: [(String, [(String, String)])] = [
            ("Build", buildRows),
            ("Auth", authRows),
            ("User", userRows),
            ("App state", appStateRows),
            ("Device", deviceRows)
        ]
        let text = sections
            .map { title, rows in
                "[\(title)]\n" + rows.map { "\($0.0): \($0.1)" }.joined(separator: "\n")
            }
            .joined(separator: "\n\n")
        UIPasteboard.general.string = text
        didCopy = true
    }

    // MARK: - Formatting

    private func format(_ date: Date?) -> String {
        guard let date else { return "-" }
        return date.formatted(date: .abbreviated, time: .standard)
    }

    private func format(_ value: Bool?) -> String {
        guard let value else { return "-" }
        return value ? "Yes" : "No"
    }
}

#Preview {
    DevSettingsView()
        .previewEnvironment()
}
