import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SpendWiseViewModel?
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if let viewModel {
                TabView(selection: $selectedTab) {
                    NavigationStack {
                        DashboardView(viewModel: viewModel)
                    }
                    .tabItem { Label("Overview", systemImage: "chart.pie.fill") }
                    .tag(0)

                    NavigationStack {
                        ExpenseListView(viewModel: viewModel)
                    }
                    .tabItem { Label("Activity", systemImage: "list.bullet.rectangle") }
                    .tag(1)

                    NavigationStack {
                        ReportsView(viewModel: viewModel)
                    }
                    .tabItem { Label("Reports", systemImage: "chart.bar.fill") }
                    .tag(2)

                    NavigationStack {
                        CategoryManagementView(viewModel: viewModel)
                    }
                    .tabItem { Label("Categories", systemImage: "square.grid.2x2.fill") }
                    .tag(3)
                }
                .tint(Color(hex: "#2563EB"))
                .alert("Something went wrong", isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )) {
                    Button("OK", role: .cancel) { viewModel.errorMessage = nil }
                } message: {
                    Text(viewModel.errorMessage ?? "")
                }
            } else {
                ProgressView("Preparing SpendWise…")
            }
        }
        .task {
            if viewModel == nil {
                let model = SpendWiseViewModel(context: modelContext)
                model.load()
                viewModel = model
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt64(cleaned, radix: 16) ?? 0x64748B
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
