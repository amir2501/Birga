//
//  UserProfileSheet.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/28/25.
//
import SwiftUI

struct UserProfileSheet: View {
    let email: String
    let avatarColor: Color
    let avatarInitial: String
    
    @State private var profile: ProfileData?
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 16) {
            if let profile = profile {
                // Avatar
                Circle()
                    .fill(avatarColor)
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(avatarInitial)
                            .font(.title.bold())
                            .foregroundColor(.white)
                    )
                
                Text(profile.name ?? profile.email.components(separatedBy: "@").first!.capitalized)
                    .font(.title2.bold())
                
                Text("Email: \(profile.email)")
                Text("Balance: \(profile.bals) 💰")
            } else {
                ProgressView("Loading profile...")
            }
            
            Button("Close") {
                dismiss()
            }
            .padding(.top, 12)
        }
        .padding()
        .onAppear {
            fetchProfile()
        }
    }

    func fetchProfile() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/profile?email=\(email)&type=1") else {
            print("❌ Invalid URL for email: \(email)")
            return
        }
        
        print("🔵 Fetching profile from URL: \(url)")
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Error fetching profile: \(error.localizedDescription)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("🔵 HTTP response status code: \(httpResponse.statusCode)")
            } else {
                print("❌ Did not receive a valid HTTP response")
            }
            
            guard let data = data else {
                print("❌ No data received from profile fetch")
                return
            }
            
            do {
                let result = try JSONDecoder().decode(ProfileData.self, from: data)
                DispatchQueue.main.async {
                    profile = result
                    print("✅ Successfully loaded profile for \(email)")
                }
            } catch {
                print("❌ Failed to decode profile: \(error.localizedDescription)")
                if let responseData = String(data: data, encoding: .utf8) {
                    print("Response Data: \(responseData)")
                }
            }
        }.resume()
    }
}

struct ProfileData: Decodable {
    let email: String
    let name: String?  // Optional, since it might be missing
    let bals: Int

    enum CodingKeys: String, CodingKey {
        case email
        case name
        case bals = "money"  // Map "money" from JSON to "bals"
    }
}
