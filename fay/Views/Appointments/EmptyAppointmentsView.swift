//
//  EmptyAppointmentsView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// Shown when a tab has no appointments to display.
struct EmptyAppointmentsView: View {

    let tab: AppointmentsViewModel.Tab

    private var message: String {
        switch tab {
        case .upcoming: return "No upcoming appointments"
        case .past: return "No past appointments"
        }
    }

    private var subMessage: String {
        switch tab {
        case .upcoming: return "Your next appointment will appear here once scheduled."
        case .past: return "Completed appointments will appear here."
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 40))
                .foregroundStyle(FayColor.border)

            Text(message)
                .font(FayFont.smallBodyBold)
                .foregroundStyle(FayColor.textPrimary)

            Text(subMessage)
                .font(FayFont.captionMedium)
                .foregroundStyle(FayColor.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}
