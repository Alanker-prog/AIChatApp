//
//  ChatModel.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 11.05.2026.
//

import Foundation

struct ChatModel: Identifiable, Hashable, Codable {
    
    let id: String
    let userID: String
    let avatarID: String
    let createdAt: Date
    let updatedAt: Date
    let lastMessageText: String?
}

extension ChatModel {
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case userID = "user_id"
        case avatarID = "avatar_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case lastMessageText = "last_message_text"
    }
}

extension ChatModel {
    static func chatID(userID: String, avatarID: String) -> String {
        "\(userID)_\(avatarID)"
    }
}

extension ChatModel {
    
    static let mocks: [ChatModel] = [
        ChatModel(
            id: ChatModel.chatID(userID: "mock_user_123", avatarID: "avatar_1"),
            userID: "mock_user_123",
            avatarID: "avatar_1",
            createdAt: .now,
            updatedAt: .now,
            lastMessageText: "Hello AI"
        ),
        ChatModel(
            id: ChatModel.chatID(userID: "mock_user_123", avatarID: "avatar_2"),
            userID: "mock_user_123",
            avatarID: "avatar_2",
            createdAt: .distantPast,
            updatedAt: .now,
            lastMessageText: nil
        ),
        ChatModel(
            id: ChatModel.chatID(userID: "mock_user_123", avatarID: "avatar_3"),
            userID: "mock_user_123",
            avatarID: "avatar_3",
            createdAt: .distantPast,
            updatedAt: .distantPast,
            lastMessageText: "Last message"
        ),
        ChatModel(
            id: ChatModel.chatID(userID: "mock_user_123", avatarID: "avatar_4"),
            userID: "mock_user_123",
            avatarID: "avatar_4",
            createdAt: .now,
            updatedAt: .now,
            lastMessageText: nil
        ),
        ChatModel(
            id: ChatModel.chatID(userID: "mock_user_123", avatarID: "avatar_5"),
            userID: "user_1",
            avatarID: "avatar_5",
            createdAt: .now,
            updatedAt: .now,
            lastMessageText: nil
        )
    ]
    
    static let mock: ChatModel = mocks[0]
}
