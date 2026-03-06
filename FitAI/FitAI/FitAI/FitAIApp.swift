import SwiftUI

@main
struct FitAIApp: App {
    @State private var auth = AuthViewModel()

    init() {
        // Replace this string with your real function URL from Supabase
        FoodAIService.endpointURL = URL(string: "https://vxfisgydupfgwvbvabxm.supabase.co/functions/v1/analyze-meals")
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if auth.isSignedIn {
                    MainAppView(auth: auth)
                } else {
                    LoginView(auth: auth)
                }
            }
            .task {
                await auth.refreshSession()
            }
        }
    }
}
