//
//  TypingIndicatorView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 08.12.2026.
//

import SwiftUI

struct TypingIndicatorView: View {
    
    @State private var isAnimating: Bool = false
    
    private let dotSize: CGFloat = 6

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .frame(width: dotSize, height: dotSize)
                        .foregroundStyle(.secondary)
                        .opacity(isAnimating ? 0.3 : 1)
                        .scaleEffect(isAnimating ? 0.7 : 1)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2)
                            , value: isAnimating)
                    
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            
            Spacer(minLength: 40)
        }
        .onAppear { isAnimating = true }
    }
    
}

#Preview {
    TypingIndicatorView()
        .padding()
}
