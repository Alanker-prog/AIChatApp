//
//  AvatarManager.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 12.10.2026.
//

import SwiftUI

@MainActor
@Observable
class AvatarManager {
    
    private let service: AvatarServiceProtocol
    private let imageService: ImageGenerationServiceProtocol
    private(set) var featuredAvatars: [AvatarModel] = []
    private(set) var popularAvatars: [AvatarModel] = []
    
    init(service: AvatarServiceProtocol, imageService: ImageGenerationServiceProtocol) {
        self.service = service
        self.imageService = imageService
    }
    
    func loadExploreAvatars() async throws {
        async let featured = service.getFeaturedAvatars()
        async let popular = service.getPopularAvatars()
        
        (featuredAvatars, popularAvatars) = try await (featured, popular)
    }
    
    func saveAvatar(_ avatar: AvatarModel) async throws {
        try await service.saveAvatar(avatar)
        featuredAvatars.insert(avatar, at: 0)
    }
    
    func deleteAvatar(avatarID: String) async throws {
        try await service.deleteAvatar(avatarID: avatarID)
    }
    
    func generateImage(description: String) async throws -> String {
        return try await imageService.generateImage(description: description)
    }
    
    func getAvatars(category: AvatarCategory) async throws -> [AvatarModel] {
        return try await service.getAvatars(category: category)
    }
    
    func getAvatars(authorID: String) async throws -> [AvatarModel] {
        return try await service.getAvatars(authorID: authorID)
    }
    
    func getAvatar(id: String) async throws -> AvatarModel? {
        return try await service.getAvatar(id: id)
    }
    
    func incrementClickCount(avatarID: String) async throws {
        try await service.incrementClickCount(avatarID: avatarID)
    }
}

#if DEBUG
extension AvatarManager {
    static var mock: AvatarManager {
        AvatarManager(service: MockAvatarService(), imageService: MockImageGenerationService())
    }
}
#endif
