import SwiftUI
import LocalAuthentication

struct ContentView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @State private var animate = false
    @State private var showLogin = false
    @State private var showRegister = false
    @State private var isAuthenticated = false
    @State private var faceIDChecked = false

    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.9), Color.yellow.opacity(0.7)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()

                Image(systemName: "globe.europe.africa.fill")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .foregroundColor(.white)
                    .scaleEffect(animate ? 1 : 0.6)
                    .opacity(animate ? 1 : 0)
                    .animation(.easeOut(duration: 1).delay(0.2), value: animate)

                Text("Welcome")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .opacity(animate ? 1 : 0)
                    .offset(y: animate ? 0 : 20)
                    .animation(.easeOut(duration: 1).delay(0.4), value: animate)

                VStack(spacing: 16) {
                    Button(action: {
                        showLogin = true
                    }) {
                        Text("Login")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .foregroundColor(Color.blue.opacity(0.5))
                            .cornerRadius(12)
                    }

                    Button(action: {
                        showRegister = true
                    }) {
                        Text("Register")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.9), lineWidth: 2)
                            )
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 30)
                .opacity(animate ? 1 : 0)
                .offset(y: animate ? 0 : 40)
                .animation(.easeOut(duration: 1).delay(0.6), value: animate)

                Spacer()
            }

            // Optional loading indicator while Face ID is checking
            if isLoggedIn && !faceIDChecked {
                Color.black.opacity(0.4).ignoresSafeArea()
                ProgressView("Authenticating...")
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(12)
            }
        }
        .background(Color(hexString: "#FFF8E8"))
        .onAppear {
            animate = true
            if isLoggedIn && !faceIDChecked {
                authenticateWithFaceID()
            } else {
                faceIDChecked = true
            }
        }
        .fullScreenCover(isPresented: .constant(isLoggedIn && isAuthenticated)) {
            MainTabView()
        }
        .fullScreenCover(isPresented: $showLogin) {
            AuthView(authType: .login)
        }
        .fullScreenCover(isPresented: $showRegister) {
            AuthView(authType: .register)
        }
    }

    func authenticateWithFaceID() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Authenticate to access your account"

            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                DispatchQueue.main.async {
                    self.faceIDChecked = true
                    self.isAuthenticated = success
                }
            }
        } else {
            // Fallback if no biometric
            faceIDChecked = true
            isAuthenticated = true
        }
    }
}

#Preview {
    ContentView()
}
