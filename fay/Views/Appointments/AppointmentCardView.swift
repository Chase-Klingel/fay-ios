//
//  AppointmentCardView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import EventKit
import SwiftUI

/// A single appointment card with three visual variants:
/// - **Highlighted** (first upcoming): elevated shadow, join button
/// - **Active** (other upcoming): flat border, accent badge
/// - **Past**: flat border, neutral badge
struct AppointmentCardView: View {

    let appointment: Appointment
    let isFirst: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var calendarState: CalendarSheetState = .idle

    private var isUpcoming: Bool {
        appointment.status == .scheduled && appointment.start > Date()
    }

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: FaySpacing.cardGap) {
            appointmentRow
            if isFirst && isUpcoming { JoinButton() }
        }
        .padding(FaySpacing.cardPadding)
        .fayCard(
            isElevated: isFirst && isUpcoming,
            borderColor: isFirst && isUpcoming ? FayColor.surfaceFaint : FayColor.border
        )
        .contextMenu {
            Button { addToCalendar() } label: {
                Label("Add to Calendar", systemImage: "calendar.badge.plus")
            }
        }
        .sheet(isPresented: calendarEditBinding) {
            if case .editing(let event) = calendarState {
                EventEditView(event: event, store: CalendarService.shared.store) {
                    calendarState = .idle
                }
                .ignoresSafeArea()
            }
        }
        .alert("Calendar Access Required", isPresented: calendarDeniedBinding) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Please allow Fay to access your calendar in Settings.")
        }
    }

    // MARK: - Subviews

    private var appointmentRow: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: FaySpacing.cardGap) {
                    badge
                    info
                }
            } else {
                HStack(alignment: .center, spacing: FaySpacing.cardGap) {
                    badge
                    info
                }
            }
        }
    }

    private var badge: some View {
        CalendarBadgeView(date: appointment.start, isUpcoming: isUpcoming)
    }

    private var info: some View {
        AppointmentInfoView(appointment: appointment)
    }

    // MARK: - Calendar

    private func addToCalendar() {
        Task {
            let service = CalendarService.shared
            if service.isAuthorized {
                calendarState = .editing(service.event(for: appointment))
            } else {
                let granted = await service.requestAccess()
                if granted {
                    calendarState = .editing(service.event(for: appointment))
                } else {
                    calendarState = .denied
                }
            }
        }
    }

    private var calendarEditBinding: Binding<Bool> {
        Binding(
            get: { if case .editing = calendarState { return true } else { return false } },
            set: { if !$0 { calendarState = .idle } }
        )
    }

    private var calendarDeniedBinding: Binding<Bool> {
        Binding(
            get: { calendarState == .denied },
            set: { if !$0 { calendarState = .idle } }
        )
    }
}

// MARK: - Calendar sheet state

private enum CalendarSheetState: Equatable {
    case idle
    case editing(EKEvent)
    case denied

    static func == (lhs: CalendarSheetState, rhs: CalendarSheetState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.denied, .denied): return true
        case (.editing(let a), .editing(let b)): return a === b
        default: return false
        }
    }
}

// MARK: - Appointment info

private struct AppointmentInfoView: View {

    let appointment: Appointment

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.timeRange(from: appointment.start, to: appointment.end))
                .font(FayFont.smallBodyBold)
                .foregroundStyle(FayColor.textPrimary)

            Text("\(appointment.appointmentType) with \(AppointmentsViewModel.providerName)")
                .font(FayFont.captionMedium)
                .foregroundStyle(FayColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Join button

private struct JoinButton: View {

    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 16

    var body: some View {
        Button { } label: {
            HStack(spacing: 8) {
                Image("VideoCamera")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                Text("Join appointment")
            }
        }
        .buttonStyle(FayPrimaryButtonStyle())
    }
}

// MARK: - Previews

#Preview("Highlighted") {
    AppointmentCardView(appointment: .preview(status: .scheduled, daysFromNow: 1), isFirst: true)
        .padding()
        .background(FayColor.surfaceFaint)
}

#Preview("Upcoming") {
    AppointmentCardView(appointment: .preview(status: .scheduled, daysFromNow: 7), isFirst: false)
        .padding()
        .background(FayColor.surfaceFaint)
}

#Preview("Past") {
    AppointmentCardView(appointment: .preview(status: .completed, daysFromNow: -14), isFirst: false)
        .padding()
        .background(FayColor.surfaceFaint)
}

// MARK: - Preview helpers

extension Appointment {
    static func preview(status: AppointmentStatus, daysFromNow: Int) -> Appointment {
        let start = Calendar.current.date(byAdding: .day, value: daysFromNow, to: Date())!
        let end = Calendar.current.date(byAdding: .hour, value: 1, to: start)!
        return Appointment(
            appointmentId: UUID().uuidString,
            patientId: "1",
            providerId: "100",
            status: status,
            appointmentType: "Follow-up",
            start: start,
            end: end,
            durationInMinutes: 60,
            recurrenceType: "Weekly"
        )
    }
}
