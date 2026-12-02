//
//  AvatarProfileView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 24.06.2026.
//

import SwiftUI

struct AvatarProfileView: View {
    
    let avatar: AvatarModel
    
    var body: some View {
        List {
            ImageLoaderView(urlString: avatar.profileImageURL ?? Constants.randomImage)
                .overlay(alignment: .bottom) {
                    LinearGradient(
                        colors: [.black.opacity(0.6), .clear],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                    .frame(height: 150)
                }
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(avatar.name)
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    .foregroundStyle(.white)
                    .padding()
                }
                .asStretchyHeader(startingHeight: 500)   // Растягивает изображение
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)

            Section("Information") {
                LabeledContent("Name", value: avatar.name)
                LabeledContent("Description", value: avatar.characterDescription)
            }
            .labeledContentStyle(VerticalLabeledContentStyle())
        }
        .listStyle(.plain)
        .ignoresSafeArea(edges: .top)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarVisibility(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) {
                NavigationLink {
                    ChatView(avatar: avatar)
                } label: {
                    Text("Start chat")
                        .callToActionButton()
                }
                .padding()
            }
    }
}

#Preview {
    NavigationStack {
        AvatarProfileView(avatar: .mock)
    }
    .previewEnvironment()
    .preferredColorScheme(.dark)
}
