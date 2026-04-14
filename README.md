# Fay iOS Take-Home

## Demo

[![Watch the demo](https://img.shields.io/badge/Watch%20Demo-YouTube-red?style=for-the-badge&logo=youtube)](https://www.youtube.com/watch?v=WNnwR0i_CdQ)

---

## Implementation Notes

### Architecture

The app follows **MVVM with protocol-oriented services**. ViewModels are `@Observable @MainActor` and services are `actor` types — Swift 6 strict concurrency is enabled across the entire project with no `@unchecked Sendable` anywhere.

**Dependency injection** was a core focus. Every ViewModel takes protocol types in its initializer (`AuthService`, `AppointmentService`), and `fayApp.swift` is the only place concrete types are instantiated. For a production-scale app I'd reach for a DI framework like [Factory](https://github.com/hmlongco/Factory) to manage the object graph — but for this scope, manual injection keeps things explicit and easy to follow.

### Design System

All design tokens live in a dedicated `DesignSystem/` folder — `FayColor`, `FayFont`, `FaySpacing`, and `FayComponentStyles`. No magic numbers appear in view files. Manrope is loaded programmatically via `CTFontManagerRegisterFontsForURL` rather than through the plist, which proved more reliable with Xcode's generated Info.plist.

### Keychain & Auto-Login

Token storage uses the Security framework directly — no third-party wrappers. On cold launch, `AuthStore` reads the keychain and skips the login screen if a valid token is present. A 401 from the API triggers `signOut()`, which clears the token and returns the user to login.

### Calendar Integration

Long-pressing any appointment card offers an "Add to Calendar" context menu item. This uses `EventKit` — `EKEventEditViewController` is bridged into SwiftUI via `UIViewControllerRepresentable` and pre-filled with the appointment's title, date, and time. If calendar access is denied, an alert deep-links directly to Settings.

### Unit Tests

Tests use **Swift Testing** (not XCTest). The key design decision: `AppointmentsViewModel` accepts a `now: () -> Date` clock that defaults to `Date.init` in production. Tests inject `{ .testReference }` — a fixed date in 2024 — so grouping and sorting logic is deterministic regardless of when the suite runs. Mocks are hand-rolled; for a larger codebase I'd evaluate [Cuckoo](https://github.com/Brightify/Cuckoo) for protocol mock generation.

### Accessibility

The app fully supports Dynamic Type. `@ScaledMetric` drives icon and badge sizes, and appointment card layouts switch from `HStack` to `VStack` at accessibility sizes via `dynamicTypeSize.isAccessibilitySize`.

### Trade-offs

- **Dark mode:** I considered it but didn't optimize for it here. All colors are centralized in `FayColor` so adding dark variants would be straightforward — it just wasn't the highest-value use of the remaining time.
- **`LazyVStack` over `List`:** Chose `ScrollView` + `LazyVStack` for the appointments list to retain full control over card styling. This means swipe actions aren't available (they only work in `List`), so calendar integration uses a long-press context menu instead.

### Tooling

This project was built with **Claude Code** as an AI pair programmer, with the **Figma MCP server** connected directly to the design file. That setup allowed design tokens, spacing values, and SVG assets to be extracted programmatically — keeping the implementation faithful to spec while focusing human attention on architecture and engineering decisions.

---

## Time Breakdown

| Area | Time |
|---|---|
| Login screen | 45 min |
| Appointments screen + design system | 1.5 hrs |
| Nice-to-haves (animations, calendar integration, app icon) | 1 hr |
| Unit tests | 45 min |
| Architecture / Swift 6 concurrency | 30 min |
| Figma MCP → asset extraction + design token mapping | 30 min |
| **Total** | **~5 hours** |
