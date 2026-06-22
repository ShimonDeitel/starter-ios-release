import SwiftUI
import SwiftData

struct HomeView: View {
    var forceScreen: String? = nil

    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store

    @State private var showSettings = false
    @State private var showPaywall = false
    @State private var showInsights = false
    @State private var showFeedLog = false

    var body: some View {
        NavigationStack {
            ZStack {
                QMBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        // Header greeting
                        headerSection

                        // Status card — fed today?
                        statusCard

                        // Metrics row
                        metricsRow

                        // Feed button
                        feedButton

                        // Last feeding details
                        lastFeedingCard

                        // Pro tile
                        proTile
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Starter")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundStyle(Color.qmAccent)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environmentObject(store)
                    .environmentObject(appModel)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environmentObject(store)
            }
            .sheet(isPresented: $showInsights) {
                InsightsView()
                    .environmentObject(appModel)
                    .environmentObject(store)
            }
            .sheet(isPresented: $showFeedLog) {
                GridView()
                    .environmentObject(appModel)
                    .environmentObject(store)
            }
            .onAppear {
                handleForceScreen()
            }
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(appModel.primaryStarter?.name ?? "My Starter")
                    .font(.title2.weight(.semibold))
                Text("est. \(appModel.primaryStarter?.createdDate ?? .now, format: .dateTime.month().year())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            // Jar icon
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.qmCard)
                    .frame(width: 56, height: 56)
                Image(systemName: "cup.and.saucer")
                    .font(.system(size: 26))
                    .foregroundStyle(Color.qmAccent)
            }
        }
    }

    private var statusCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(appModel.fedToday ? Color.qmCorrect.opacity(0.15) : Color.qmWrong.opacity(0.12))
                    .frame(width: 48, height: 48)
                Image(systemName: appModel.fedToday ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(appModel.fedToday ? Color.qmCorrect : Color.qmWrong)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(appModel.fedToday ? "Fed today" : "Not fed yet today")
                    .font(.headline)
                if let last = appModel.primaryStarter.flatMap({ appModel.lastFeeding(for: $0.id) }) {
                    Text("Last fed \(last.date, format: .relative(presentation: .named))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No feedings logged yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .qmCard()
    }

    private var metricsRow: some View {
        HStack(spacing: 12) {
            let streak = appModel.primaryStarter.flatMap { appModel.streak(for: $0.id) }
            MetricTile(value: "\(streak?.currentCount ?? 0)", label: "Day Streak")
            let sid = appModel.primaryStarter?.id
            MetricTile(value: "\(appModel.feedings.filter { $0.starterId == sid }.count)", label: "Total Feeds")
            MetricTile(value: appModel.primaryStarter?.feedRatio ?? "—", label: "Feed Ratio")
        }
    }

    private var feedButton: some View {
        Button {
            Haptics.tap()
            showFeedLog = true
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text(appModel.fedToday ? "Log Another Feeding" : "Log Today's Feeding")
            }
            .frame(maxWidth: .infinity)
        }
        .prominentButton()
    }

    private var lastFeedingCard: some View {
        Group {
            if let last = appModel.primaryStarter.flatMap({ appModel.lastFeeding(for: $0.id) }) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last Feeding")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(Int(last.flourGrams))g flour · \(Int(last.waterGrams))g water")
                                .font(.subheadline.weight(.medium))
                            Text("Rise: \(last.riseHours, format: .number.precision(.fractionLength(1)))h" +
                                 (last.peakHeight > 0 ? " · Peak: \(last.peakHeight, format: .number.precision(.fractionLength(1)))cm" : ""))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(last.date, format: .dateTime.month(.abbreviated).day())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if !last.notes.isEmpty {
                        Text(last.notes)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                .qmCard()
            }
        }
    }

    private var proTile: some View {
        Button {
            if store.isPro {
                showInsights = true
            } else {
                showPaywall = true
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.qmAccent.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: store.isPro ? "chart.xyaxis.line" : "star.circle")
                        .font(.system(size: 22))
                        .foregroundStyle(Color.qmAccent)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.isPro ? "Rise & History Charts" : "Starter Pro")
                        .font(.subheadline.weight(.semibold))
                    Text(store.isPro ? "Track trends over weeks" : "Reminders, charts & more")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .qmCard()
        }
        .buttonStyle(.plain)
    }

    // MARK: - Force screen

    private func handleForceScreen() {
        guard let screen = forceScreen else { return }
        switch screen {
        case "log": showFeedLog = true
        case "insights": showInsights = true
        case "paywall": showPaywall = true
        case "settings": showSettings = true
        default: break
        }
    }
}
