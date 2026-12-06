//
//  ChatDestinationView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 06.12.2026.
//
import SwiftUI

struct ChatDestinationView: View {
    
    @Environment(AvatarManager.self) private var avatarManager
    let avatarID: String
    @State private var avatar: AvatarModel?
    @State private var isLoading = true
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let avatar {
                ChatView(avatar: avatar)
            } else {
                ContentUnavailableView(
                    "Avatar unavailable",
                    systemImage: "person.crop.circle.badge.xmark",
                    description: Text("This avatar was deleted by its author.")
                )
            }
        }
        .task { await loadAvatar() }
    }
    
    private func loadAvatar() async {
        do {
            avatar = try await avatarManager.getAvatar(id: avatarID)
        } catch {
            print("Failed to load avatar: \(error)")
        }
        isLoading = false
    }
}
