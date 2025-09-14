import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var isLoading = true
    @AppStorage("userEmail") private var userEmail = ""

    var body: some View {
        ZStack {
            Color(hexString: "#FFF8E8").ignoresSafeArea() // Full background

            if isLoading {
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hexString: "#FFA238")))
                        .scaleEffect(2)
                    Text("Loading...")
                        .foregroundColor(Color(hexString: "#FFA238"))
                        .font(.headline)
                        .padding(.top, 8)
                }
            } else {
                TabView(selection: $selectedTab) {
                    HomeView()
                        .tabItem {
                            VStack {
                                Image(systemName: "house.fill")
                                Text("Home")
                            }
                        }
                        .tag(0)

                    ProjectsView()
                        .tabItem {
                            VStack {
                                Image(systemName: "chart.bar.fill")
                                Text("Projects")
                            }
                        }
                        .tag(1)

                    ProfileView()
                        .tabItem {
                            VStack {
                                Image(systemName: "person.crop.circle")
                                Text("Profile")
                            }
                        }
                        .tag(2)
                }
                .accentColor(Color(hexString: "#FFA238")) // Tab bar highlight
                .background(Color(hexString: "#FFF8E8").ignoresSafeArea())
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                isLoading = false
            }
        }
    }
}

#Preview {
    MainTabView()
}
