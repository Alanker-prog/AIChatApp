//
//  ExploreView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 14.04.2026.
//

import SwiftUI

struct ExploreView: View {
    
    @Environment(AvatarManager.self) private var avatarManager

    @State private var showCreateAvatar: Bool = false
    @State private var showDevSettings: Bool = false
    @State private var isLoading: Bool = true
    @State private var loadFailed = false
    @State private var selectedCategory: AvatarCategory?
    @State private var selectedAvatar: AvatarModel?
    
    private let categories: [AvatarCategory] = AvatarCategory.allCases
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else if loadFailed {
                        
                        ContentUnavailableView {
                            Label("Something went wrong", systemImage: "wifi.exclamationmark")
                        } description: {
                            Text("Failed to load avatars. Please try again.")
                        } actions: {
                            Button("Try again") {
                                Task { await loadAvatars() }
                            }
                        }
                    } else {
                        if !avatarManager.featuredAvatars.isEmpty {
                            featuredSection
                        }
                        categoriesSection
                        if !avatarManager.popularAvatars.isEmpty {
                            popularSection
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Explore")
            .task {
                await loadAvatars()
            }
            .sheet(isPresented: $showCreateAvatar, content: {
                CreateAvatarView()
            })
            .sheet(isPresented: $showDevSettings) {
                DevSettingsView()
            }
            .navigationDestination(item: $selectedCategory, destination: { category in
                CategoryListView(category: category)
            })
            .navigationDestination(item: $selectedAvatar, destination: { avatar in
                AvatarProfileView(avatar: avatar)
            })
            .toolbar {
                if BuildConfiguration.current != .prod {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            showDevSettings = true
                        } label: {
                            Image(systemName: "info.circle")
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreateAvatar = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    
                }
            }
        }
    }
    
    private func loadAvatars() async {
        isLoading = true
        loadFailed = false
        do {
            try await avatarManager.loadExploreAvatars()
        } catch {
            loadFailed = true
        }
        isLoading = false
    }
    
    private func onAvatarPressed(_ avatar: AvatarModel) {
        selectedAvatar = avatar
    }
    
    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Featured Avatars")
                .font(.title2)
                .bold()
            
            CarouselView(items: avatarManager.featuredAvatars) { avatar in
                HeroCellView(
                    title: avatar.name,
                    subtitle: avatar.characterDescription,
                    imageName: avatar.profileImageURL
                )
                .anyButton(.plain) {
                    onAvatarPressed(avatar)
                }
            }
        }
    }
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Categories")
                .font(.title2)
                .bold()
            
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(categories, id: \.self) { category in
                        CategoryCellView(
                            title: category.rawValue.capitalized,
                            imageName: category.imageName
                        )
                        .anyButton(.plain) {
                            selectedCategory = category
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .frame(height: 140)
        }
    }
    
    private var popularSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            Text("Popular")
                .font(.title2.bold())
            
            VStack(spacing: 8) {
                
                ForEach(avatarManager.popularAvatars) { avatar in
                    PopularCellView(
                        imageName: avatar.profileImageURL,
                        title: avatar.name,
                        subtitle: avatar.characterDescription
                    )
                    .anyButton(.highlight) {
                        onAvatarPressed(avatar)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }
}

#Preview("Has data") {
    ExploreView()
        .previewEnvironment()
}

#Preview("No data") {
    ExploreView()
        .environment(AvatarManager(service: MockAvatarService(avatars: []), imageService: MockImageGenerationService()))
        .previewEnvironment()
}

#Preview("Slow loading") {
    ExploreView()
        .environment(AvatarManager(service: MockAvatarService(delay: 5), imageService: MockImageGenerationService()))
        .previewEnvironment()
}

#Preview("Error") {
    ExploreView()
        .environment(AvatarManager(service: MockAvatarService(delay: 2, showError: true), imageService: MockImageGenerationService()))
        .previewEnvironment()
}
