//
//  SwiftUI_CleanArchitecture_DemoApp.swift
//  SwiftUI_CleanArchitecture_Demo
//
//  Created by Muhammad Haroon on 17/06/2026.
//

import CleanArchCore
import CleanArchUI
import Combine
import SwiftUI

@main
struct SwiftUI_CleanArchitecture_DemoApp: App {

    // MARK: - Properties

    @StateObject private var appState: AppState
    @StateObject private var coordinator: AppCoordinator
    @StateObject private var networkMonitor = NetworkMonitor()

    // MARK: - Lifecycle

    init() {
        let state = AppState()
        _appState = StateObject(wrappedValue: state)
        _coordinator = StateObject(wrappedValue: AppCoordinator(appState: state))
    }

    // MARK: - Body

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appState)
                .environmentObject(coordinator)
                .environment(\.cleanArchTheme, .app)
                .onReceive(networkMonitor.$isConnected) { [weak appState] isConnected in
                    appState?.updateNetworkAvailability(isConnected)
                }
                .cleanArchAppShell(
                    isLoading: $appState.isLoading,
                    loadingMessage: NSLocalizedString("loading.global", comment: ""),
                    toastMessage: Binding(
                        get: { appState.toastMessage },
                        set: { appState.toastMessage = $0 }
                    ),
                    onDismissToast: { appState.dismissToast() },
                    errorTitle: NSLocalizedString("error.title", comment: ""),
                    presentedError: Binding(
                        get: { appState.presentedError },
                        set: { appState.presentedError = $0 }
                    ),
                    onDismissError: { appState.dismissError() }
                )
        }
    }
}
