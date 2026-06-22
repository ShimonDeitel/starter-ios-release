import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @EnvironmentObject var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    @AppStorage("quickmath.theme") private var themeRaw = AppTheme.system.rawValue
    @State private var showPaywall = false
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                QMBackground()
                List {
                    // Pro section
                    Section("Subscription") {
                        if store.isPro {
                            HStack {
                                Label("Starter Pro", systemImage: "star.fill")
                                    .foregroundStyle(Color.qmAccent)
                                Spacer()
                                Text("Active")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.qmCorrect)
                            }
                            Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                                Label("Manage Subscription", systemImage: "arrow.up.right.square")
                            }
                            .foregroundStyle(Color.qmAccent)
                        } else {
                            Button {
                                showPaywall = true
                            } label: {
                                Label("Unlock Starter Pro", systemImage: "star.circle")
                                    .foregroundStyle(Color.qmAccent)
                            }
                            Button {
                                Task { await store.restore() }
                            } label: {
                                Label("Restore Purchases", systemImage: "arrow.clockwise")
                            }
                            .foregroundStyle(Color.qmAccent)
                        }
                    }

                    // Appearance
                    Section("Appearance") {
                        Picker("Theme", selection: $themeRaw) {
                            ForEach(AppTheme.allCases) { theme in
                                Text(theme.label).tag(theme.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowSeparator(.hidden)
                    }

                    // Legal
                    Section("Legal") {
                        Link(destination: URL(string: "https://shimondeitel.github.io/starter-site/privacy.html")!) {
                            Label("Privacy Policy", systemImage: "lock.shield")
                        }
                        .foregroundStyle(Color.qmAccent)

                        Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                            Label("Terms of Use", systemImage: "doc.text")
                        }
                        .foregroundStyle(Color.qmAccent)
                    }

                    // Data
                    Section("Data") {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("Delete All Data", systemImage: "trash")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.qmAccent)
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environmentObject(store)
            }
            .confirmationDialog("Delete all starters and feeding history?",
                                isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete All", role: .destructive) {
                    appModel.deleteAllData()
                    Haptics.warning()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}
