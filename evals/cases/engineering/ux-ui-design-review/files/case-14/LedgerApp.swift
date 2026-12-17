import SwiftUI

@main
struct LedgerApp: App {
    var body: some Scene {
        WindowGroup {
            AccountsView()
        }
    }
}

struct AccountsView: View {
    @State private var accounts = ["Checking", "Savings", "Credit card"]
    @State private var selection: String?
    @State private var showingExport = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            List(accounts, id: \.self, selection: $selection) { name in
                HStack {
                    Text(name)
                    Spacer()
                    Button(action: { remove(name) }) {
                        Image("minus-small")
                    }
                    .buttonStyle(.plain)
                    .frame(width: 16, height: 16)
                }
            }
            Text("Balances update every 15 minutes.")
                .font(.system(size: 9))
                .foregroundColor(.secondary)
            Text("Show hidden accounts")
                .foregroundColor(.accentColor)
                .onTapGesture { accounts.append("Old savings") }
        }
        .padding()
        .toolbar {
            Button("Export") { showingExport = true }
        }
        .sheet(isPresented: $showingExport) {
            ExportSheet(isPresented: $showingExport)
        }
    }

    private func remove(_ name: String) {
        accounts.removeAll { $0 == name }
    }
}

struct ExportSheet: View {
    @Binding var isPresented: Bool
    @State private var format = "CSV"

    var body: some View {
        VStack(spacing: 12) {
            Picker("Format", selection: $format) {
                Text("CSV").tag("CSV")
                Text("PDF").tag("PDF")
            }
            HStack {
                Button("Close") { isPresented = false }
                Button("Save") { isPresented = false }
            }
        }
        .padding()
        .frame(width: 320)
    }
}
