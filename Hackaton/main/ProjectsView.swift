//
//  HomeView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/15/25.
//
import SwiftUI

struct ProjectsView: View {
    @State private var projects: [Project] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Investment Projects")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hexString: "#FFA238"))
                        .padding(.bottom, 8)

                    ForEach(projects) { project in
                        NavigationLink(destination: ProjectDetailView(project: project)) {
                            ProjectCardView(project: project)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal)
                .padding(.top)
//                .padding()
            }
            .background(Color(hexString: "#FFF8E8")) // Light yellow
            .toolbarBackground(Color(hexString: "#FFF8E8"), for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
//            .toolbar {
//                ToolbarItem(placement: .principal) {
//                    Text("Investment Projects")
//                        .font(.system(size: 24, weight: .bold))
//                        
//                        .foregroundColor(Color(hexString: "#FFA238")) // Accent color
//                        .padding(0)
//                        
//                }
//            }
        }
        .onAppear {
            fetchProjects()
        }
    }

    func fetchProjects() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/projects?type=1") else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data {
                do {
                    let decodedProjects = try JSONDecoder().decode([Project].self, from: data)
                    DispatchQueue.main.async {
                        self.projects = decodedProjects
                    }
                } catch {
                    print("Decoding error:", error)
                }
            } else if let error = error {
                print("Network error:", error)
            }
        }.resume()
    }
}

#Preview{
    ProjectsView()
}
