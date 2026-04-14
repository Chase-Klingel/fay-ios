//
//  PlaceholderTabView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// A reusable "coming soon" placeholder used by Chat, Journal, and Profile tabs.
struct PlaceholderTabView: View {

    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(FayColor.border)

            Text(title)
                .font(FayFont.h1)
                .foregroundStyle(FayColor.textPrimary)

            Text(subtitle)
                .font(FayFont.captionMedium)
                .foregroundStyle(FayColor.textSecondary)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FayColor.surface)
        .navigationTitle(title)
    }
}
