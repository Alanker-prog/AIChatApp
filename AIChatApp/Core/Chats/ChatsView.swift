//
//  ChatsView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 14.04.2026.
//

import SwiftUI

struct ChatsView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(AvatarManager.self) private var avatarManager
    @Environment(ChatManager.self) private var chatManager

    @State private var chats: [ChatModel] = []
    @State private var avatars: [String: AvatarModel] = [:]
    // TODO: сделать «недавние» наполняемыми — при заходе в чат добавлять аватар собеседника в начало recentAvatars (без дублей, обрезать до ~10)
    @State private var recentAvatars: [AvatarModel] = AvatarModel.mocks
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
                if let avatar = avatars[chat.avatarID] {
                    ChatView(avatar: avatar)
                } else {
                    ContentUnavailableView(
                        "Avatar unavailable",
                        systemImage: "person.crop.circle.badge.xmark",
                        description: Text("This avatar was deleted by its author.")
                    )
                    
                }
                
            }
            .navigationDestination(for: AvatarModel.self) { avatar in
                AvatarProfileView(avatar: avatar)
            }
        }
    }

    private var recentSection: some View {
            Section("RECENT") {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(recentAvatars) { avatar in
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
                                onAvatarPressed(avatar)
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
                    avatars[chat.avatarID] = avatar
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
    
    private func onAvatarPressed(_ avatar: AvatarModel) {
        if let chat = chats.first(where: { $0.avatarID == avatar.id }) {
            path.append(chat)
        }
        // TODO: если чата нет — создать новый чат с этим аватаром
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
