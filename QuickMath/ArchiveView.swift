import SwiftUI
import Charts

/// Pro feature: rise history, streaks, and feeding insights over time.
struct InsightsView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            ZStack {
                QMBackground()
                VStack(spacing: 0) {
                    // Tab picker
                    Picker("View", selection: $selectedTab) {
                        Text("Rise Chart").tag(0)
                        Text("Feed Log").tag(1)
                        Text("Starters").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    TabView(selection: $selectedTab) {
                        riseChartTab.tag(0)
                        feedLogTab.tag(1)
                        startersTab.tag(2)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                }
            }
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.qmAccent)
                }
            }
        }
    }

    // MARK: - Rise Chart Tab

    private var riseChartTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Summary metrics
                let primaryFeedings = appModel.primaryStarter.map { s in
                    appModel.feedings.filter { $0.starterId == s.id }
                } ?? []

                HStack(spacing: 12) {
                    let avgRise = primaryFeedings.isEmpty ? 0.0 :
                        primaryFeedings.map(\.riseHours).reduce(0, +) / Double(primaryFeedings.count)
                    let maxPeak = primaryFeedings.map(\.peakHeight).max() ?? 0
                    MetricTile(value: String(format: "%.1fh", avgRise), label: "Avg Rise")
                    MetricTile(value: String(format: "%.1fcm", maxPeak), label: "Best Peak")
                    MetricTile(value: "\(primaryFeedings.count)", label: "Feedings")
                }

                // Rise hours chart (last 14 feedings)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Rise Time — Last 14 Feedings")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)

                    let chartData = Array(primaryFeedings.prefix(14).reversed())

                    if chartData.isEmpty {
                        Text("Log feedings to see your rise history chart.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 120)
                            .multilineTextAlignment(.center)
                    } else {
                        Chart(chartData, id: \.id) { f in
                            BarMark(
                                x: .value("Date", f.date, unit: .day),
                                y: .value("Rise (h)", f.riseHours)
                            )
                            .foregroundStyle(Color.qmAccent)
                            .cornerRadius(4)
                        }
                        .frame(height: 180)
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                    }
                }
                .qmCard()

                // Peak height chart
                VStack(alignment: .leading, spacing: 8) {
                    Text("Peak Height (cm)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)

                    let peakData = Array(primaryFeedings.filter { $0.peakHeight > 0 }.prefix(14).reversed())

                    if peakData.isEmpty {
                        Text("Log peak heights to chart your starter's activity.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 80)
                            .multilineTextAlignment(.center)
                    } else {
                        Chart(peakData, id: \.id) { f in
                            LineMark(
                                x: .value("Date", f.date, unit: .day),
                                y: .value("Peak (cm)", f.peakHeight)
                            )
                            .foregroundStyle(Color.qmCorrect)
                            .symbol(Circle())
                        }
                        .frame(height: 140)
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                    }
                }
                .qmCard()
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
    }

    // MARK: - Feed Log Tab

    private var feedLogTab: some View {
        ScrollView {
            VStack(spacing: 12) {
                if appModel.feedings.isEmpty {
                    Text("No feedings logged yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 60)
                } else {
                    ForEach(appModel.feedings, id: \.id) { f in
                        feedingRow(f)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
    }

    private func feedingRow(_ f: Feeding) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(f.date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                    .font(.subheadline.weight(.semibold))
                Text("\(Int(f.flourGrams))g flour · \(Int(f.waterGrams))g water")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !f.notes.isEmpty {
                    Text(f.notes)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.1fh rise", f.riseHours))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.qmAccent)
                if f.peakHeight > 0 {
                    Text(String(format: "%.1fcm peak", f.peakHeight))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .qmCard(cornerRadius: 14)
    }

    // MARK: - Starters Tab (Pro: multiple starters)

    private var startersTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Add starter button
                Button {
                    Haptics.tap()
                    appModel.addStarter(name: "Starter \(appModel.starters.count + 1)")
                } label: {
                    Label("Add Starter", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .prominentButton()

                ForEach(appModel.starters, id: \.id) { starter in
                    starterCard(starter)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
    }

    private func starterCard(_ starter: StarterModel) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(starter.name)
                        .font(.headline)
                    Text("Ratio: \(starter.feedRatio)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                let sk = appModel.streak(for: starter.id)
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(sk?.currentCount ?? 0)")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.qmAccent)
                    Text("day streak")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            let feedCount = appModel.feedings.filter { $0.starterId == starter.id }.count
            Text("\(feedCount) feedings logged")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .qmCard()
    }
}
