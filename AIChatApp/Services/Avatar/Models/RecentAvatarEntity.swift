//
//  RecentAvatarEntity.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 14.12.2026.
//
import SwiftData
import Foundation

@Model
final class RecentAvatarEntity {
    
    @Attribute(.unique) var avatarID: String
    var name: String
    var profileImageURL: String?
    var lastOpenedAt: Date
    
    init(avatar: AvatarModel) {
        self.avatarID = avatar.id
        self.name = avatar.name
        self.profileImageURL = avatar.profileImageURL
        self.lastOpenedAt = .now
    }
}
