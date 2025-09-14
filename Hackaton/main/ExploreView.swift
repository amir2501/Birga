//
//  ExploreView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/16/25.
//


import SwiftUI

struct ExploreView: View {
    @StateObject private var viewModel = ProjectListViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.projects) { project in
                        NavigationLink {
                            ProjectDetailView(project: project, onInvestmentComplete: {
                                viewModel.fetchProjects()
                            })
                        } label: {
                            ProjectCardView(project: project)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Explore")
            .onAppear {
                viewModel.fetchProjects()
            }
        }
    }
}
