//
//  ChatsView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 14.04.2026.
//

import SwiftUI
import SwiftData

struct ChatsView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(AvatarManager.self) private var avatarManager
    @Environment(ChatManager.self) private var chatManager
    
    @Query(sort: \RecentAvatarEntity.lastOpenedAt, order: .reverse)
    private var recentAvatars: [RecentAvatarEntity]
    
    @State private var chats: [ChatModel] = []
    @State private var path = NavigationPath()   // стек навигации
    
    var body: some View {
        NavigationStack(path: $path) {
            List {
                if !recentAvatars.isEmpty {
                    recentSection
                }
                chatsSection
            }
            .navigationTitle("Chats")
            .listStyle(.plain)
            .task(id: authManager.currentUser?.uid) {
                await loadChats()
            }
            .navigationDestination(for: ChatModel.self) { chat in
                ChatDestinationView(avatarID: chat.avatarID)
            }
            .navigationDestination(for: AvatarModel.self) { avatar in
                AvatarProfileView(avatar: avatar)
            }
            .navigationDestination(for: String.self) { avatarID in
                ChatDestinationView(avatarID: avatarID)
            }
        }
    }
    
    private var recentSection: some View {
        Section("RECENT") {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(recentAvatars.prefix(10)) { avatar in
                        VStack(spacing: 8) {
                            AvatarView(
                                imageURL: avatar.profileImageURL,
                                fallbackText: String(avatar.name.first ?? "?"),
                                size: 55
                            )
                            Text(avatar.name)
                                .font(.caption)
                                .lineLimit(1)
                                .frame(maxWidth: 60)
                        }
                        .anyButton(.plain) {
                            onRecentPressed(avatar)
                        }
                    }
                }
                .padding(6)
            }
            .listRowInsets(EdgeInsets())
        }
    }
    
    private var chatsSection: some View {
        ForEach(chats) { chat in
            ChatRowCellViewBuilder(
                currentUserId: chat.userID,
                chat: chat,
                getAvatar: {
                    guard let avatar = try? await avatarManager.getAvatar(
                        id: chat.avatarID
                    ) else {
                        return nil
                    }
                    return avatar
                }
            )
            .anyButton(.highlight) {
                onChatPressed(chat)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private func onChatPressed(_ chat: ChatModel) {
        path.append(chat)
    }
    
    private func onRecentPressed(_ recent: RecentAvatarEntity) {
        path.append(recent.avatarID)
    }
    
    private func loadChats() async {
        guard let uid = authManager.currentUser?.uid else { return }
        
        do {
            chats = try await chatManager.getChats(userID: uid)
        } catch {
            print("Error load chats: \(error)")
        }
    }
}

#Preview {
    ChatsView()
        .previewEnvironment()
        .preferredColorScheme(.dark)
}
