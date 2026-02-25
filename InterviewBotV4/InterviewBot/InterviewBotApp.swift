import SwiftUI

@main
struct InterviewBotApp: App {
    var body: some Scene {
        WindowGroup {
            SplashView()
                .onAppear {
                    print("App is launching!")
                }
        }
    }
}
