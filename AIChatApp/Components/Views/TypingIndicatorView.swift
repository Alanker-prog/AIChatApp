//
//  TypingIndicatorView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 08.12.2026.
//

import SwiftUI

struct TypingIndicatorView: View {
    
    private let dotSize: CGFloat = 6

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .frame(width: dotSize, height: dotSize)
                        .foregroundStyle(.secondary)
                    
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            
            Spacer(minLength: 40)
        }
    }
    
}

#Preview {
    TypingIndicatorView()
        .padding()
}
