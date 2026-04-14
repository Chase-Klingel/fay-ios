//
//  FayComponentStyles.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

// MARK: - Card modifier

/// Applies the Fay appointment card surface style:
/// white background, rounded corners, border, and optional drop shadow.
struct FayCardModifier: ViewModifier {

    /// When `true`, applies the elevated shadow used on the first upcoming appointment.
    let isElevated: Bool
    let borderColor: Color

    func body(content: Content) -> some View {
        content
            .background(FayColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: FaySpacing.cardCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: FaySpacing.cardCornerRadius)
                    .stroke(borderColor, lineWidth: 1)
            )
            .shadow(
                color: isElevated ? Color.black.opacity(FaySpacing.cardShadowColor) : .clear,
                radius: FaySpacing.cardShadowRadius,
                x: 0,
                y: FaySpacing.cardShadowY
            )
    }
}

extension View {
    /// Applies the Fay card surface style.
    func fayCard(isElevated: Bool = false, borderColor: Color = FayColor.border) -> some View {
        modifier(FayCardModifier(isElevated: isElevated, borderColor: borderColor))
    }
}

// MARK: - Primary button style

/// The filled indigo button used for "Join appointment" and "Sign In".
struct FayPrimaryButtonStyle: ButtonStyle {

    var isLoading: Bool = false

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            if isLoading {
                ProgressView()
                    .tint(FayColor.surface)
                    .scaleEffect(0.8)
            }
            configuration.label
                .font(FayFont.smallBodyBold)
                .foregroundStyle(FayColor.surface)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, FaySpacing.buttonVerticalPadding)
        .padding(.horizontal, FaySpacing.buttonHorizontalPadding)
        .background(isEnabled ? FayColor.primary : FayColor.border)
        .clipShape(RoundedRectangle(cornerRadius: FaySpacing.buttonCornerRadius))
        .opacity(configuration.isPressed ? 0.85 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        .animation(.easeInOut(duration: 0.15), value: isEnabled)
    }
}

// MARK: - Secondary button style (bordered)

/// A bordered button used for the "New" header action.
struct FaySecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(FayFont.smallBodyBold)
            .foregroundStyle(FayColor.textPrimary)
            .padding(.vertical, 11.5)
            .padding(.horizontal, 16)
            .background(FayColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: FaySpacing.buttonCornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: FaySpacing.buttonCornerRadius)
                    .stroke(FayColor.border, lineWidth: 0.75)
            )
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

// MARK: - Text field style

/// Styled input field matching the login screen design.
struct FayTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(FayFont.smallBodyBold)
            .foregroundStyle(FayColor.textPrimary)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(FayColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(FayColor.border, lineWidth: 1)
            )
    }
}
