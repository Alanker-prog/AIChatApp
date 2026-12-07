//
//  OnboardingCompletedView.swift
//  AIChatApp
//
//  Created by Алан Парастаев on 15.04.2026.
//

import SwiftUI

struct OnboardingCompletedView: View {
    
    @Environment(AppState.self) private var appState
    @Environment(UserManager.self) private var userManager
    
    @State private var isLoading: Bool = false
    var selectedColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Text("Setup complete!")
                .font(.largeTitle)
                .fontWeight(.semibold)
                .foregroundStyle(selectedColor)
            
            Group {
                Text("You set up your profile.")
                +   Text("\nYou can start chatting now.")
            }
            .font(.title2)
            .fontWeight(.medium)
            .foregroundStyle(.secondary)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        
        .safeAreaInset(edge: .bottom) {
            ctaButton
        }
        .padding(22)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
    
    private var ctaButton: some View {
        Button {
            onFinishButtonPressed()
        } label: {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Finish")
                }
            }
            .callToActionButton()
        }
        .disabled(isLoading)
    }
    
    private func onFinishButtonPressed() {
        guard let hex = selectedColor.toHex() else { return }
        isLoading = true
        Task {
            do {
                try await userManager.completeOnboarding(profileColorHex: hex)
                appState.updateViewState(showTabBarView: true)
            } catch {
                print("Failed to complete onboarding: \(error)")
            }
            isLoading = false
        }
    }
}

#Preview {
    OnboardingCompletedView( selectedColor: .yellow)
        .previewEnvironment()
}
