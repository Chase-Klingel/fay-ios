//
//  EventEditView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import EventKitUI
import SwiftUI

/// Bridges `EKEventEditViewController` into SwiftUI.
struct EventEditView: UIViewControllerRepresentable {

    let event: EKEvent
    let store: EKEventStore
    var onDone: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onDone: onDone) }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let vc = EKEventEditViewController()
        vc.event = event
        vc.eventStore = store
        vc.editViewDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, EKEventEditViewDelegate {
        private let onDone: () -> Void
        init(onDone: @escaping () -> Void) { self.onDone = onDone }

        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            controller.dismiss(animated: true)
            onDone()
        }
    }
}
