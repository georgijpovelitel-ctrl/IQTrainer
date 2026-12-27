#if compiler(<5.9)
#error("Для сборки IQ Trainer нужен Swift 5.9 или новее")
#endif

import SwiftUI

@main
struct IQTrainerApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(\.locale, Locale(identifier: "ru_RU"))
                .tint(.indigo)
                .font(.system(.body, design: .rounded))
        }
    }
}
