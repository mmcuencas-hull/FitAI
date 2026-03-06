import SwiftUI

struct ContentView: View {
    @State private var status: String = "Checking…"

    var body: some View {
        VStack(spacing: 20) {
            Text("FitAI")
                .font(.title)
            Text("Supabase: \(status)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .task {
            if SupabaseClient.shared == nil {
                status = "Not configured: \(SupabaseClient.configurationFailureReason)"
                return
            }
            switch await SupabaseClient.checkConnection() {
            case .success:
                status = "Connected"
            case .failure(let error):
                status = "Error: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    ContentView()
}
