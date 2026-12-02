//
//  ChatRowCellViewBuilder.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 15.05.2026.
//

import SwiftUI

struct ChatRowCellViewBuilder: View {
    
    var currentUserId: String = "1"
    var chat: ChatModel = .mock
    var getAvatar: () async -> AvatarModel?

    @State private var avatar: AvatarModel?

    var body: some View {
        ChatRowCellView(
            imageName: avatar?.profileImageURL,
            headline: avatar?.name,
            subheadline: chat.lastMessageText,
            hasNewMessage: hasNewChat
        )
        .task {
            avatar = await getAvatar()
        }
    }
    
    // TODO: unread badge (deferred, see chat layer plan)
    private var hasNewChat: Bool {
        false
    }
}

#Preview {
    ZStack {
        Color(.systemBackground).ignoresSafeArea()
        
        VStack {
            ChatRowCellViewBuilder(
                chat: .mock,
                getAvatar: { .mock }
            )
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
