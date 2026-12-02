//
//  AvatarServiceProtocol.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 09.10.2026.
//

import Foundation

protocol AvatarServiceProtocol: Sendable {
    func getFeaturedAvatars() async throws -> [AvatarModel]
    func getAvatars(category: AvatarCategory) async throws -> [AvatarModel]
    func getAvatars(authorID: String) async throws -> [AvatarModel]
    func getAvatar(id: String) async throws -> AvatarModel?
    func getPopularAvatars() async throws -> [AvatarModel]
    func saveAvatar(_ avatar: AvatarModel) async throws
    func deleteAvatar(avatarID: String) async throws
    func incrementClickCount(avatarID: String) async throws
}
