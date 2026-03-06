import SwiftUI

struct LoginView: View {
    @Bindable var auth: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false

    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                Text("FitAI")
                    .font(.largeTitle)
                    .padding(.bottom, 8)

                Text(isSignUp ? "Create an account" : "Sign in")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 40)
                    .disabled(auth.isLoading)

                SecureField("Password", text: $password)
                    .textContentType(isSignUp ? .newPassword : .password)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 40)
                    .disabled(auth.isLoading)

                if let message = auth.errorMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Button {
                    Task {
                        if isSignUp {
                            await auth.signUp(email: email, password: password)
                        } else {
                            await auth.signIn(email: email, password: password)
                        }
                    }
                } label: {
                    Text(isSignUp ? "Sign up" : "Sign in")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(auth.isLoading || email.isEmpty || password.isEmpty)
                .padding(.horizontal, 40)

                Button {
                    isSignUp.toggle()
                    auth.errorMessage = nil
                } label: {
                    Text(isSignUp ? "Already have an account? Sign in" : "Need an account? Sign up")
                        .font(.subheadline)
                }
                .disabled(auth.isLoading)
                .padding(.top, 8)
            }
            .padding()
            .blur(radius: auth.isLoading ? 4 : 0)
            .allowsHitTesting(!auth.isLoading)

            if auth.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.4)
                    Text(isSignUp ? "Signing up…" : "Signing in…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.ultraThinMaterial)
            }
        }
    }
}

#Preview {
    LoginView(auth: AuthViewModel())
}
