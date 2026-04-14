//
//  AppointmentsView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// The main appointments screen.
///
/// Structure mirrors the Figma spec:
/// 1. "Appointments" heading + "New" button
/// 2. Underline-style Upcoming / Past tab switcher
/// 3. Scrollable list of appointment cards
struct AppointmentsView: View {

    @Environment(AuthStore.self) private var authStore
    @State private var viewModel: AppointmentsViewModel?

    var body: some View {
        Group {
            if let viewModel {
                AppointmentsContentView(viewModel: viewModel)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = AppointmentsViewModel(
                    appointmentService: authStore.appointmentService,
                    authStore: authStore
                )
                Task { await viewModel?.loadAppointments() }
            }
        }
    }
}

// MARK: - Content

private struct AppointmentsContentView: View {

    @Bindable var viewModel: AppointmentsViewModel

    var body: some View {
        VStack(spacing: 0) {
            // MARK: Header
            AppointmentsHeaderView(viewModel: viewModel)

            // MARK: Content
            ScrollView {
                LazyVStack(spacing: FaySpacing.cardGap) {
                    switch viewModel.state {
                    case .idle, .loading:
                        loadingPlaceholders

                    case .loaded:
                        if viewModel.visibleAppointments.isEmpty {
                            EmptyAppointmentsView(tab: viewModel.selectedTab)
                        } else {
                            let appointments = viewModel.visibleAppointments
                            ForEach(Array(zip(appointments.indices, appointments)), id: \.1.id) { index, appointment in
                                AppointmentCardView(
                                    appointment: appointment,
                                    isFirst: appointment.id == viewModel.firstUpcomingId
                                        && viewModel.selectedTab == .upcoming
                                )
                                .cardEntrance(index: index)
                            }
                        }

                    case .failed:
                        errorView
                    }
                }
                .padding(.horizontal, FaySpacing.screenHorizontal)
                .padding(.top, FaySpacing.cardGap)
                .padding(.bottom, 32)
            }
            .refreshable {
                await viewModel.loadAppointments()
            }
        }
        .background(FayColor.surface)
    }

    // MARK: - Loading placeholders

    private var loadingPlaceholders: some View {
        ForEach(0..<3, id: \.self) { _ in
            AppointmentCardPlaceholder()
        }
    }

    // MARK: - Error

    private var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 36))
                .foregroundStyle(FayColor.border)

            Text("Couldn't load appointments")
                .font(FayFont.smallBodyBold)
                .foregroundStyle(FayColor.textPrimary)

            if let message = viewModel.errorMessage {
                Text(message)
                    .font(FayFont.captionMedium)
                    .foregroundStyle(FayColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Button("Try Again") {
                Task { await viewModel.retry() }
            }
            .buttonStyle(FayPrimaryButtonStyle())
            .frame(width: 160)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Header

private struct AppointmentsHeaderView: View {

    @ScaledMetric(relativeTo: .body) private var newIconSize: CGFloat = 14

    @Bindable var viewModel: AppointmentsViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Title row
            HStack(alignment: .center) {
                Text("Appointments")
                    .font(FayFont.h1)
                    .foregroundStyle(FayColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Button {
                    // No-op — creating appointments is out of scope.
                } label: {
                    HStack(spacing: 6) {
                        Image("NewChat")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: newIconSize, height: newIconSize)
                        Text("New")
                    }
                }
                .buttonStyle(FaySecondaryButtonStyle())
            }
            .padding(.horizontal, FaySpacing.screenHorizontal)
            .padding(.vertical, 12)

            // Tab switcher
            AppointmentsTabBar(selectedTab: $viewModel.selectedTab)
        }
    }
}

// MARK: - Underline tab switcher

private struct AppointmentsTabBar: View {

    @Binding var selectedTab: AppointmentsViewModel.Tab

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            ForEach(AppointmentsViewModel.Tab.allCases, id: \.self) { tab in
                TabItem(tab: tab, isSelected: selectedTab == tab) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct TabItem: View {

    let tab: AppointmentsViewModel.Tab
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                Text(tab.rawValue)
                    .font(FayFont.smallBodyBold)
                    .foregroundStyle(isSelected ? FayColor.primary : FayColor.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 10)
                    .padding(.horizontal, FaySpacing.screenHorizontal)
                    .fixedSize(horizontal: false, vertical: true)

                Rectangle()
                    .fill(isSelected ? FayColor.primary : FayColor.border)
                    .frame(height: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Skeleton placeholder

private struct AppointmentCardPlaceholder: View {

    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: FaySpacing.cardGap) {
            RoundedRectangle(cornerRadius: FaySpacing.calendarBadgeCornerRadius)
                .fill(FayColor.border)
                .frame(
                    width: FaySpacing.calendarBadgeSize,
                    height: FaySpacing.calendarBadgeSize
                )

            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(FayColor.border)
                    .frame(height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(FayColor.border)
                    .frame(width: 180, height: 12)
            }
        }
        .padding(FaySpacing.cardPadding)
        .fayCard()
        .opacity(isAnimating ? 0.5 : 1.0)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Preview

#Preview {
    AppointmentsView()
        .environment(AuthStore(
            authService: PreviewAuthService(),
            appointmentService: PreviewAppointmentService()
        ))
}

private struct PreviewAuthService: AuthService {
    func signIn(username: String, password: String) async throws -> AuthToken {
        AuthToken(value: "preview-token")
    }
}

private struct PreviewAppointmentService: AppointmentService {
    func fetchAppointments(token: String) async throws -> [Appointment] {
        [
            .preview(status: .scheduled, daysFromNow: 1),
            .preview(status: .scheduled, daysFromNow: 7),
            .preview(status: .completed, daysFromNow: -14)
        ]
    }
}

// MARK: - Card entrance animation

private struct CardEntranceModifier: ViewModifier {

    let index: Int
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 24)
            .onAppear {
                withAnimation(
                    .spring(response: 0.45, dampingFraction: 0.8)
                    .delay(Double(index) * 0.07)
                ) {
                    appeared = true
                }
            }
    }
}

private extension View {
    func cardEntrance(index: Int) -> some View {
        modifier(CardEntranceModifier(index: index))
    }
}
