//
//  ProjectListViewModel.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/16/25.
//


import Foundation

class ProjectListViewModel: ObservableObject {
    @Published var projects: [Project] = []

    func fetchProjects() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/projects?type=1") else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }

            if let fetchedProjects = try? JSONDecoder().decode([Project].self, from: data) {
                DispatchQueue.main.async {
                    self.projects = fetchedProjects
                }
            }
        }.resume()
    }
}
