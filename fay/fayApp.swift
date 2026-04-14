//
//  fayApp.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import CoreText
import SwiftUI

@main
struct fayApp: App {

    @State private var authStore = AuthStore(
        authService: DefaultAuthService(),
        appointmentService: DefaultAppointmentService()
    )

    init() {
        registerManropeFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(authStore)
        }
    }
}

// MARK: - Font registration

private func registerManropeFonts() {
    let fonts = ["Manrope-Medium", "Manrope-SemiBold", "Manrope-Bold", "Manrope-ExtraBold"]
    for name in fonts {
        guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else {
            print("⚠️ Missing font file: \(name).otf")
            continue
        }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
    #if DEBUG
    let loaded = UIFont.fontNames(forFamilyName: "Manrope")
    if loaded.isEmpty {
        print("⚠️ Manrope failed to register")
    } else {
        print("✅ Manrope loaded: \(loaded.sorted())")
    }
    #endif
}

// MARK: - RootView

private struct RootView: View {

    @Environment(AuthStore.self) private var authStore

    var body: some View {
        if authStore.isAuthenticated {
            MainTabView()
        } else {
            LoginView()
        }
    }
}
