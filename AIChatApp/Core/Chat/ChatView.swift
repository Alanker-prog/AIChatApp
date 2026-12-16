//
//  ChatView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 09.06.2026.
//

import SwiftUI
import SwiftData

struct ChatView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Environment(AuthManager.self) private var authManager
    @Environment(UserManager.self) private var userManager
    @Environment(ChatManager.self) private var chatManager
    
    let avatar: AvatarModel  // 👈 Фото и Ник собеседника этого чата
    private let fieldCornerRadius: CGFloat = 30
    private let horizontalPadding: CGFloat = 12
    
    @FocusState private var isTextFieldFocused: Bool
    @State private var chatMessages: [ChatMessageModel] = []
    @State private var pendingMessages: [ChatMessageModel] = []
    @State private var textFieldText: String = ""
    private var allMessages: [ChatMessageModel] { chatMessages + pendingMessages }
    
    private var myBubbleColor: Color {
        userManager.currentUser?.profileColor ?? .accent
    }
    
    private var isAvatarTyping: Bool {
        pendingMessages.contains { $0.status == .sending }
    }
    
    private var draftKey: String? {
        guard let uid = authManager.currentUser?.uid else { return nil }
        return "draft_" + ChatModel.chatID(userID: uid, avatarID: avatar.id)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(allMessages) { message in
                            ChatBubbleView(message: message, myBubbleColor: myBubbleColor) {
                                Task { await onRetryPressed(message) }
                            }
                            .id(message.id)
                        }
                        if isAvatarTyping {
                            TypingIndicatorView()
                                .id("typing")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, horizontalPadding)
                }
                .padding(.bottom, 14)
                .defaultScrollAnchor(.bottom)
                .scrollDismissesKeyboard(.interactively)
                .onTapGesture { isTextFieldFocused = false }
                .onChange(of: allMessages.count) {
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: isAvatarTyping) {
                    if isAvatarTyping {
                        withAnimation { proxy.scrollTo("typing", anchor: .bottom) }
                    }
                }
                .onChange(of: textFieldText) { saveDraft() }
                .onAppear {
                    scrollToBottom(proxy: proxy)
                }
            }
            
            textFieldSection
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                NavigationLink(value: avatar) {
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
        .task {
            saveToRecents()
            loadDraft()
            await listenToMessages()
        }
    }
    
    private func saveToRecents() {
        let avatarID = avatar.id
        let descriptor = FetchDescriptor<RecentAvatarEntity>(
            predicate: #Predicate { $0.avatarID == avatarID }
        )
        
        if let existing = try? modelContext.fetch(descriptor).first {
            existing.name = avatar.name
            existing.profileImageURL = avatar.profileImageURL
            existing.lastOpenedAt = .now
        } else {
            modelContext.insert(RecentAvatarEntity(avatar: avatar))
        }
        try? modelContext.save()
    }
    
    private func listenToMessages() async {
        guard let uid = authManager.currentUser?.uid else { return }
        let chatID = ChatModel.chatID(userID: uid, avatarID: avatar.id)
        
        do {
            for try await messages in chatManager.streamMessages(chatID: chatID) {
                chatMessages = messages
            }
        } catch {
            print("Error load messages: \(error)")
        }
    }
    
    private func send(text: String) async {
        guard let uid = authManager.currentUser?.uid else { return }
        let chatID = ChatModel.chatID(userID: uid, avatarID: avatar.id)
        
        let pending = ChatMessageModel(
            id: UUID().uuidString,
            chatID: chatID,
            role: .user,
            text: text,
            createdAt: .now,
            status: .sending
        )
        pendingMessages.append(pending)
        
        do {
            try await chatManager.sendMessage(avatarID: avatar.id, text: text)
            pendingMessages.removeAll { $0.id == pending.id }
        } catch {
            if let index = pendingMessages.firstIndex(where: { $0.id == pending.id }) {
                pendingMessages[index].status = .failed
            }
            print("Error send messages: \(error)")
        }
    }
    
    private func loadDraft() {
        guard let draftKey else { return }
        textFieldText = UserDefaults.standard.string(forKey: draftKey) ?? ""
    }
    
    private func saveDraft() {
        guard let draftKey else { return }
        
        if textFieldText.isEmpty {
            UserDefaults.standard.removeObject(forKey: draftKey)
        } else {
            UserDefaults.standard.set(textFieldText, forKey: draftKey)
        }
    }
    
    private func onRetryPressed(_ message: ChatMessageModel) async {
        pendingMessages.removeAll { $0.id == message.id }
        await send(text: message.text)
    }
    
    private func onSendMessagePressed() async {
        let text = textFieldText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        textFieldText = ""
        await send(text: text)
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let lastMessage = allMessages.last else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.easeOut(duration: 0.25)) {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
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
                        Task { await onSendMessagePressed() }
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.blue)
                    }
                    .padding(.trailing, 6)
                }
            }
            .padding(.horizontal, horizontalPadding)
            .focused($isTextFieldFocused)
    }
}

#Preview {
    NavigationStack {
        ChatView(avatar: .mock)
            .previewEnvironment()
    }
    .preferredColorScheme(.dark)
}

#Preview("Slow + error") {
    NavigationStack {
        ChatView(avatar: .mock)
            .environment(ChatManager(service: MockChatService(delay: 2, showError: true)))
            .previewEnvironment()
    }
    .preferredColorScheme(.dark)
}
