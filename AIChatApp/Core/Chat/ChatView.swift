//
//  ChatView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 09.06.2026.
//

import SwiftUI

struct ChatView: View {
    
    @Environment(AuthManager.self) private var authManager
    
    let avatar: AvatarModel  // 👈 Фото и Ник собеседника этого чата
    private let fieldCornerRadius: CGFloat = 30
    private let horizontalPadding: CGFloat = 12
    
    @State private var chatMessages: [ChatMessageModel] = []
    @State private var textFieldText: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader(content: { proxi in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(chatMessages) { message in
                            ChatBubbleView(message: message) {
                                onRetryPressed(message)
                            }
                            .id(message.id)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, horizontalPadding)
                }
                .padding(.bottom, 14)
                .defaultScrollAnchor(.bottom)
                .onChange(of: chatMessages.count) {
                    scrollToBottom(proxi: proxi)
                }
                .onAppear {
                    scrollToBottom(proxi: proxi)
                }
            })
            
            textFieldSection
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                NavigationLink( value: avatar) {
                    HStack(spacing: 8) {
                        Text(avatar.name)
                        AvatarView(
                            imageURL: avatar.profileImageURL,
                            fallbackText: String(avatar.name.first ?? "?"),
                            size: 42
                        )
                    }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .onAppear {
            loadMessages()
        }
    }
    
    private func loadMessages() {
        guard let uid = authManager.currentUser?.uid else { return }
        let chatID = ChatModel.chatID(userID: uid, avatarID: avatar.id)
        chatMessages = ChatMessageModel.mocks.filter { $0.chatID == chatID }
    }
    
    private func onRetryPressed(_ message: ChatMessageModel) {
        print("Retry pressed for message: \(message.id)")
        // TODO: подключить реальную переотправку через сервис/ViewModel
    }
    
    private func onSendMessagePressed() {
        guard let uid = authManager.currentUser?.uid else { return }
        let chatID = ChatModel.chatID(userID: uid, avatarID: avatar.id)
        let newMessageText = textFieldText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !newMessageText.isEmpty else { return }
        
        let message = ChatMessageModel(
            id: UUID().uuidString,
            chatID: chatID,
            role: .user,
            text: newMessageText,
            createdAt: .now,
            status: .sent
        )
        
        chatMessages.append(message)
        textFieldText = ""
    }
    
    private func scrollToBottom(proxi: ScrollViewProxy) {
        guard let lastMessage = chatMessages.last else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeOut(duration: 0.25)) {
                proxi.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }
    
    private var textFieldSection: some View {
        TextField("Message", text: $textFieldText, axis: .vertical)
            .lineLimit(1...5)
            .padding(12)
            .padding(.trailing, 40)
            .padding(.leading, 8)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: fieldCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: fieldCornerRadius)
                    .stroke(Color(.separator), lineWidth: 1)   // обводка
            }
            .overlay(alignment: .trailing) {
                if !textFieldText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Button {
                        onSendMessagePressed()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.blue)
                    }
                    .padding(.trailing, 6)
                }
            }
            .padding(.horizontal, horizontalPadding)
    }
}

#Preview {
    NavigationStack {
        ChatView(avatar: .mock)
            .previewEnvironment()
    }
    .preferredColorScheme(.dark)
}
