//
//  LoginView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

struct LoginView: View {

    @Environment(AuthStore.self) private var authStore
    @State private var viewModel: LoginViewModel?

    var body: some View {
        Group {
            if let viewModel {
                LoginFormView(viewModel: viewModel)
            } else {
                Color.clear
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = LoginViewModel(
                    authService: authStore.authService,
                    authStore: authStore
                )
            }
        }
    }
}

// MARK: - Form

private struct LoginFormView: View {

    @Bindable var viewModel: LoginViewModel
    @FocusState private var focusedField: Field?

    enum Field { case username, password }

    var body: some View {
        ZStack {
            AnimatedGradientBackground()

            VStack(spacing: 0) {
                Spacer()
                VStack(spacing: 48) {
                    WordmarkView()
                    formSection
                }
                Spacer()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.errorMessage != nil)
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - Subviews

    private var formSection: some View {
        VStack(spacing: 16) {
            fields
            if let message = viewModel.errorMessage { errorLabel(message) }
            signInButton
        }
        .padding(.horizontal, 28)
    }

    private var fields: some View {
        VStack(spacing: 10) {
            GlassTextField(
                placeholder: "Username",
                text: $viewModel.username,
                isSecure: false,
                isFocused: focusedField == .username
            )
            .focused($focusedField, equals: .username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.next)
            .onSubmit { focusedField = .password }

            GlassTextField(
                placeholder: "Password",
                text: $viewModel.password,
                isSecure: true,
                isFocused: focusedField == .password
            )
            .focused($focusedField, equals: .password)
            .submitLabel(.go)
            .onSubmit { Task { await viewModel.signIn() } }
        }
    }

    private func errorLabel(_ message: String) -> some View {
        Text(message)
            .font(FayFont.captionMedium)
            .foregroundStyle(.white.opacity(0.85))
            .multilineTextAlignment(.center)
            .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var signInButton: some View {
        Button {
            focusedField = nil
            Task { await viewModel.signIn() }
        } label: {
            ZStack {
                if viewModel.isLoading {
                    HStack(spacing: 8) {
                        ProgressView().tint(FayColor.primary)
                        Text("Signing in…")
                            .font(FayFont.smallBodyBold)
                            .foregroundStyle(FayColor.primary)
                    }
                } else {
                    Text("Sign In")
                        .font(FayFont.smallBodyBold)
                        .foregroundStyle(FayColor.primary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isLoading)
    }
}

// MARK: - Animated gradient background

private struct AnimatedGradientBackground: View {

    @State private var animate = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(hex: "#3D4BC7"),
                    Color(hex: "#6874E8"),
                    Color(hex: "#9B8FF5"),
                ],
                startPoint: animate ? .topLeading : .bottomLeading,
                endPoint: animate ? .bottomTrailing : .topTrailing
            )

            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 360, height: 360)
                .offset(x: animate ? -80 : 80, y: animate ? -160 : -80)
                .blur(radius: 60)

            Circle()
                .fill(Color(hex: "#B8C4FF").opacity(0.12))
                .frame(width: 280, height: 280)
                .offset(x: animate ? 100 : -60, y: animate ? 220 : 320)
                .blur(radius: 70)
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Wordmark

private struct WordmarkView: View {

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 10) {
            Text("Fay")
                .font(.custom("Manrope-ExtraBold", size: 52))
                .foregroundStyle(.white)
                .kerning(-1)
                .offset(y: appeared ? 0 : 16)
                .opacity(appeared ? 1 : 0)

            Text("Your health, simplified.")
                .font(.custom("Manrope-Medium", size: 16))
                .foregroundStyle(.white.opacity(0.65))
                .offset(y: appeared ? 0 : 10)
                .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.15)) {
                appeared = true
            }
        }
    }
}

// MARK: - Glass text field

private struct GlassTextField: View {

    let placeholder: String
    @Binding var text: String
    let isSecure: Bool
    let isFocused: Bool

    var body: some View {
        inputField
            .font(FayFont.smallBodyBold)
            .foregroundStyle(.white)
            .padding(.vertical, 17)
            .padding(.horizontal, 18)
            .background(.white.opacity(isFocused ? 0.18 : 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(isFocused ? 0.5 : 0.2), lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
    }

    @ViewBuilder
    private var inputField: some View {
        if isSecure {
            SecureField("", text: $text, prompt: prompt)
        } else {
            TextField("", text: $text, prompt: prompt)
        }
    }

    private var prompt: Text {
        Text(placeholder)
            .font(FayFont.smallBodyBold)
            .foregroundColor(.white.opacity(0.45))
    }
}

// MARK: - Preview

#Preview {
    LoginView()
        .environment(AuthStore(
            authService: PreviewAuthService(),
            appointmentService: PreviewAppointmentService()
        ))
}

private struct PreviewAuthService: AuthService {
    func signIn(username: String, password: String) async throws -> AuthToken {
        throw NetworkError.unauthorized
    }
}

private struct PreviewAppointmentService: AppointmentService {
    func fetchAppointments(token: String) async throws -> [Appointment] { [] }
}
