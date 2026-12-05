//
//  FirestoreChatService.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 04.12.2026.
//

import FirebaseFirestore
import FirebaseFunctions

struct FirestoreChatService: ChatServiceProtocol {
    
    private var collection: CollectionReference {
        Firestore.firestore().collection("chats")
    }
    
    nonisolated private struct SendMessageRequest: Encodable {
        let avatarId: String
        let text: String
    }
    
    nonisolated private struct SendMessageResponse: Decodable { }
    
    func getChats(userID: String) async throws -> [ChatModel] {
        let snapshot = try await collection
            .whereField("user_id", isEqualTo: userID)
            .order(by: "updated_at", descending: true)
            .getDocuments()
        
        return try snapshot.documents.map { document in
            try document.data(as: ChatModel.self)
        }
    }
    
    func sendMessage(avatarID: String, text: String) async throws {
        let callable = Functions.functions().httpsCallable("sendChatMessage", requestAs: SendMessageRequest.self, responseAs: SendMessageResponse.self)
        
        _ = try await callable.call(SendMessageRequest(avatarId: avatarID, text: text))
    }
    
    func streamMessages(chatID: String) -> AsyncThrowingStream<[ChatMessageModel], Error> {
        AsyncThrowingStream { continuation in
            nonisolated(unsafe) let listener = collection.document(chatID).collection("messages")
                .order(by: "created_at")
                .addSnapshotListener { snapshot, error in
                    if let error {
                        continuation.finish(throwing: error)
                        return
                    }
                    guard let snapshot else { return }
                    do {
                        let messages = try snapshot.documents.map { document in
                            try document.data(as: ChatMessageModel.self)
                        }
                        continuation.yield(messages)
                    } catch {
                        continuation.finish(throwing: error)
                    }
                }
            
            continuation.onTermination = { _ in listener.remove() }
        }
    }
    
}


