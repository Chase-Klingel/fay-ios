//
//  ProfileView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// Placeholder for the Profile tab, with a sign-out action.
struct ProfileView: View {

    @Environment(AuthStore.self) private var authStore

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Image(systemName: "person")
                .font(.system(size: 48))
                .foregroundStyle(FayColor.border)

            Spacer().frame(height: 16)

            Text("Profile")
                .font(FayFont.h1)
                .foregroundStyle(FayColor.textPrimary)

            Text("Manage your account")
                .font(FayFont.captionMedium)
                .foregroundStyle(FayColor.textSecondary)

            Spacer()

            Button("Sign Out") {
                authStore.signOut()
            }
            .buttonStyle(FayPrimaryButtonStyle())
            .padding(.horizontal, FaySpacing.screenHorizontal)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FayColor.surface)
    }
}
