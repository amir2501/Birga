import SwiftUI

struct AuthView: View {
    let authType: AuthType

    @State private var email = ""
    @State private var password = ""
    @State private var showMainTab = false
    @State private var showAlert = false
    @State private var errorMessage = ""
    @Environment(\.dismiss) var dismiss
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @AppStorage("userEmail") private var userEmail = ""

    

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.9), Color.yellow.opacity(0.7)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                    Text(authType == .login ? "Login to Your Account" : "Create New Account")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .transition(.opacity.combined(with: .slide))

                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(12)

                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 30)

                    Button(action: {
                        authenticate()
                    }) {
                        Text(authType == .login ? "Login" : "Register")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.blue)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 30)

                    Button("Go Back") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .padding(.top, 10)
                }
                .padding()
            }
            .alert("Error", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .fullScreenCover(isPresented: $showMainTab) {
                MainTabView()
            }
        }
    }

    func authenticate() {
        let endpoint = authType == .login ? "login" : "register"
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/\(endpoint)") else {
            errorMessage = "Invalid URL"
            showAlert = true
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "email": email,
            "password": password,
            "type": 1
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    errorMessage = "Network error: \(error.localizedDescription)"
                    showAlert = true
                }
                return
            }

            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    errorMessage = "Invalid server response"
                    showAlert = true
                }
                return
            }

            DispatchQueue.main.async {
                if httpResponse.statusCode == 200 {
                    // Inside login success
                    userEmail = email
                    isLoggedIn = true
                    
                    showMainTab = true
                } else {
                    errorMessage = authType == .login ? "Login failed" : "Registration failed"
                    showAlert = true
                }
            }
        }.resume()
    }
}
