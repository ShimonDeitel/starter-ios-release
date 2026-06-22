import SwiftUI

struct PaywallView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    private let benefits: [(icon: String, text: String)] = [
        ("bell.badge", "Smart feeding reminders based on your schedule and last feed time"),
        ("chart.xyaxis.line", "Rise-height and activity history charts over weeks"),
        ("tray.2", "Track multiple starters with individual streaks")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                QMBackground()
                ScrollView {
                    VStack(spacing: 28) {
                        // Icon + title
                        headerSection

                        // Benefits
                        benefitsSection

                        // CTA
                        ctaSection

                        // Disclosure
                        disclosureSection
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.secondary)
                }
            }
            .onChange(of: store.isPro) { _, isPro in
                if isPro { dismiss() }
            }
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.qmAccent.opacity(0.12))
                    .frame(width: 88, height: 88)
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Color.qmAccent)
            }
            .padding(.top, 8)

            Text("Starter Pro")
                .font(.largeTitle.weight(.bold))

            Text("$0.99 / month. Auto-renews until you cancel.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var benefitsSection: some View {
        VStack(spacing: 0) {
            ForEach(Array(benefits.enumerated()), id: \.offset) { _, benefit in
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: benefit.icon)
                        .font(.system(size: 20))
                        .foregroundStyle(Color.qmAccent)
                        .frame(width: 28)
                    Text(benefit.text)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                }
                .padding(.vertical, 14)
                .overlay(alignment: .bottom) {
                    if benefit.text != benefits.last?.text {
                        Color.qmHair.frame(height: 0.5)
                    }
                }
            }
        }
        .qmCard()
    }

    private var ctaSection: some View {
        VStack(spacing: 12) {
            Button {
                Task { await store.purchase() }
            } label: {
                Group {
                    if store.purchaseInFlight {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Text("Unlock for \(store.displayPrice)/month")
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .prominentButton()
            .disabled(store.purchaseInFlight)

            Button {
                Task { await store.restore() }
            } label: {
                Text("Restore Purchases")
                    .frame(maxWidth: .infinity)
            }
            .softButton()
        }
    }

    private var disclosureSection: some View {
        VStack(spacing: 8) {
            Text("Subscription automatically renews for $0.99/month until cancelled. Cancel anytime in your Apple ID settings. Manage subscription at apple.com/account.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 20) {
                Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    .font(.caption2)
                    .foregroundStyle(Color.qmAccent)
                Link("Privacy Policy", destination: URL(string: "https://shimondeitel.github.io/starter-site/privacy.html")!)
                    .font(.caption2)
                    .foregroundStyle(Color.qmAccent)
            }
        }
        .padding(.horizontal, 8)
    }
}
