//
//  ChatManager.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 27.11.2026.
//

import SwiftUI

@MainActor
@Observable
final class ChatManager {
    
    private let service: ChatServiceProtocol
    
    init(service: ChatServiceProtocol) {
        self.service = service
    }
    
    func getChats(userID: String) async throws -> [ChatModel] {
        try await service.getChats(userID: userID)
    }
    
    func sendMessage(avatarID: String, text: String) async throws {
        try await service.sendMessage(avatarID: avatarID, text: text)
    }
    
    func streamMessages(chatID: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
        service.streamMessages(chatID: chatID)
    }
}

#if DEBUG
extension ChatManager {
    static var mock: ChatManager {
        ChatManager(service: MockChatService())
    }
}
#endif
