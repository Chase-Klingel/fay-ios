//
//  MainTabView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// The root tab container, shown after successful authentication.
struct MainTabView: View {

    @State private var selectedTab: FayTab = .appointments

    var body: some View {
        VStack(spacing: 0) {
            // Content area
            TabContentView(selectedTab: selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom tab bar
            FayTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
        .background(FayColor.surface)
    }
}

// MARK: - Tab enum

enum FayTab: CaseIterable {
    case appointments, chat, journal, profile

    var label: String {
        switch self {
        case .appointments: return "Appointments"
        case .chat: return "Chat"
        case .journal: return "Journal"
        case .profile: return "Profile"
        }
    }

    func iconName(isSelected: Bool) -> String {
        switch self {
        case .appointments: return isSelected ? "CalendarFilled" : "Calendar"
        case .chat: return "Chats"
        case .journal: return "NotebookText"
        case .profile: return "User"
        }
    }
}

// MARK: - Tab content router

private struct TabContentView: View {

    let selectedTab: FayTab

    var body: some View {
        switch selectedTab {
        case .appointments: AppointmentsView()
        case .chat: ChatView()
        case .journal: JournalView()
        case .profile: ProfileView()
        }
    }
}

// MARK: - Custom tab bar

private struct FayTabBar: View {

    @Binding var selectedTab: FayTab
    @ScaledMetric(relativeTo: .caption2) private var _tabBarHeight: CGFloat = 56
    private var tabBarHeight: CGFloat { min(_tabBarHeight, 84) }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(FayColor.border)
                .frame(height: 1)

            HStack(spacing: 0) {
                ForEach(FayTab.allCases, id: \.self) { tab in
                    FayTabItem(
                        tab: tab,
                        isSelected: selectedTab == tab,
                        onTap: { selectedTab = tab }
                    )
                }
            }
            .frame(height: tabBarHeight)
            .background(FayColor.surface)
        }
        .background(FayColor.surface.ignoresSafeArea(edges: .bottom))
    }
}

// MARK: - Individual tab item

private struct FayTabItem: View {

    let tab: FayTab
    let isSelected: Bool
    let onTap: () -> Void

    @ScaledMetric(relativeTo: .body) private var _iconSize: CGFloat = 24
    private var iconSize: CGFloat { min(_iconSize, 36) }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(tab.iconName(isSelected: isSelected))
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(isSelected ? FayColor.primary : FayColor.textPrimary)
                    .frame(width: iconSize, height: iconSize)

                Text(tab.label)
                    .font(isSelected ? FayFont.tabLabelActive : FayFont.tabLabelInactive)
                    .foregroundStyle(isSelected ? FayColor.primary : FayColor.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Preview

#Preview {
    MainTabView()
        .environment(AuthStore(
            authService: PreviewAuthService(),
            appointmentService: PreviewAppointmentService()
        ))
}

private struct PreviewAuthService: AuthService {
    func signIn(username: String, password: String) async throws -> AuthToken {
        AuthToken(value: "preview")
    }
}

private struct PreviewAppointmentService: AppointmentService {
    func fetchAppointments(token: String) async throws -> [Appointment] {
        [
            .preview(status: .scheduled, daysFromNow: 1),
            .preview(status: .scheduled, daysFromNow: 7),
            .preview(status: .completed, daysFromNow: -30)
        ]
    }
}
