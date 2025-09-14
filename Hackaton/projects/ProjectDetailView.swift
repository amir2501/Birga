//
//  ProjectDetailView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/15/25.
//
import SwiftUI

struct ProjectDetailView: View {
    var project: Project
    var onInvestmentComplete: (() -> Void)? = nil

    @AppStorage("userEmail") private var userEmail = ""
    @State private var moneyInput = ""
    @State private var updatedProject: Project

    init(project: Project, onInvestmentComplete: (() -> Void)? = nil) {
        self.project = project
        self._updatedProject = State(initialValue: project)
        self.onInvestmentComplete = onInvestmentComplete
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Project Image
                AsyncImage(url: URL(string: updatedProject.imageName)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(16)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: UIScreen.main.bounds.width - 40, height: 220) // ✅ fixed size
                            .clipped()
                            .cornerRadius(16)
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: UIScreen.main.bounds.width - 40, height: 220) // ✅ fixed size
                            .foregroundColor(.gray)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(16)
                    @unknown default:
                        EmptyView()
                    }
                }

                // Title
                Text(updatedProject.title)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)

                // Description
                Text(updatedProject.longDescription)
                    .font(.body)
                    .foregroundColor(.secondary)

                // Progress Section
                VStack(alignment: .leading, spacing: 8) {
                    ProgressView(value: updatedProject.investedAmount / updatedProject.targetAmount)
                        .tint(.blue)
                        .frame(height: 6)
                        .clipShape(Capsule())

                    Text("Raised: $\(Int(updatedProject.investedAmount)) of $\(Int(updatedProject.targetAmount))")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }

                Divider()
                    .padding(.vertical, 8)

                // Input and Invest Button
                VStack(alignment: .leading, spacing: 12) {
                    Text("Invest Amount")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    HStack(spacing: 12) {
                        TextField("Enter amount", text: $moneyInput)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)

                        Button(action: investMoney) {
                            Text("Invest")
                                .fontWeight(.semibold)
                                .frame(minWidth: 80)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 16)
                                .background(Color(hexString: "#FFA238"))
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                        .disabled(moneyInput.isEmpty)
                    }
                }

                Spacer()
            }
            .padding()
            .background(
                Color.white
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
            )
            .padding()
        }
//        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Project Details")
        .navigationBarTitleDisplayMode(.inline)
//        .padding()
        .frame(maxWidth: UIScreen.main.bounds.width * 0.95)
        .cornerRadius(20)
        .shadow(color: Color.primary.opacity(0.05), radius: 10, x: 0, y: 4)
//        .frame(maxWidth: .infinity) // centers the card
    }

    func investMoney() {
        guard let amount = Int(moneyInput), !userEmail.isEmpty else { return }

        let payload: [String: Any] = [
            "email": userEmail,
            "amount": amount,
            "projectId": updatedProject.id,
            "type": 1
        ]

        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/updateMoney?type=invest"),
              let httpBody = try? JSONSerialization.data(withJSONObject: payload) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else { return }

            struct ServerResponse: Decodable {
                let money: Double
                let project: Project?
            }

            if let result = try? JSONDecoder().decode(ServerResponse.self, from: data) {
                DispatchQueue.main.async {
                    if let updated = result.project {
                        self.updatedProject = updated
                    } else {
                        self.updatedProject.investedAmount += Double(amount)
                    }
                    moneyInput = ""
                    onInvestmentComplete?()
                }
            }
        }.resume()
    }
}
