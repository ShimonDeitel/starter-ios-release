import SwiftUI

/// Primary feed-logging screen. User enters flour/water grams, rise time, peak height, notes.
struct GridView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var flourGrams: Double = 50
    @State private var waterGrams: Double = 50
    @State private var riseHours: Double = 4
    @State private var peakHeight: Double = 0
    @State private var notes: String = ""
    @State private var flourText = "50"
    @State private var waterText = "50"
    @State private var riseText = "4"
    @State private var peakText = ""
    @State private var didSave = false

    var body: some View {
        NavigationStack {
            ZStack {
                QMBackground()
                ScrollView {
                    VStack(spacing: 20) {
                        // Jar illustration header
                        jarHeader

                        // Flour + Water row
                        ratioSection

                        // Rise time
                        riseSection

                        // Peak height (optional)
                        peakSection

                        // Notes
                        notesSection

                        // Save button
                        saveButton
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Log Feeding")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.qmAccent)
                }
            }
        }
    }

    // MARK: - Subviews

    private var jarHeader: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.qmCard)
                    .frame(width: 80, height: 80)
                VStack(spacing: 2) {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Color.qmAccent)
                }
            }
            Text(appModel.primaryStarter?.name ?? "My Starter")
                .font(.headline)
            Text(Date.now, format: .dateTime.weekday(.wide).month().day())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var ratioSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Feed Weights")
            HStack(spacing: 12) {
                numberField(title: "Flour (g)", text: $flourText, value: $flourGrams,
                            icon: "circle.dotted", iconColor: Color(white: 0.5))
                numberField(title: "Water (g)", text: $waterText, value: $waterGrams,
                            icon: "drop.fill", iconColor: Color.qmAccent)
            }
            // Hydration indicator
            let hydration = flourGrams > 0 ? (waterGrams / flourGrams * 100) : 0
            HStack {
                Text("Hydration")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(hydration))%")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.qmAccent)
            }
            .padding(.horizontal, 4)
        }
        .qmCard()
    }

    private var riseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Rise Time")
            HStack(spacing: 12) {
                numberField(title: "Hours", text: $riseText, value: $riseHours,
                            icon: "timer", iconColor: Color.qmAccent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Expected")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(riseLabel(hours: riseHours))
                        .font(.subheadline.weight(.medium))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .qmCard()
    }

    private var peakSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Peak Height (optional)")
            numberField(title: "cm from mark", text: $peakText, value: $peakHeight,
                        icon: "arrow.up.circle", iconColor: Color.qmCorrect)
        }
        .qmCard()
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Notes")
            TextField("e.g. smells tangy, doubled in 3h…", text: $notes, axis: .vertical)
                .font(.subheadline)
                .lineLimit(3...6)
                .padding(12)
                .background(Color.qmField, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .qmCard()
    }

    private var saveButton: some View {
        Button {
            guard let starter = appModel.primaryStarter else { return }
            let peak = Double(peakText) ?? 0
            appModel.logFeeding(for: starter,
                                flour: flourGrams,
                                water: waterGrams,
                                riseHours: riseHours,
                                peakHeight: peak,
                                notes: notes)
            didSave = true
            dismiss()
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("Save Feeding")
            }
            .frame(maxWidth: .infinity)
        }
        .prominentButton()
    }

    // MARK: - Helpers

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
            .tracking(0.5)
    }

    private func numberField(title: String, text: Binding<String>,
                             value: Binding<Double>, icon: String, iconColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
                .labelStyle(.titleAndIcon)
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.leading)
                .padding(10)
                .background(Color.qmField, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onChange(of: text.wrappedValue) { _, newVal in
                    if let d = Double(newVal) { value.wrappedValue = d }
                }
        }
        .frame(maxWidth: .infinity)
    }

    private func riseLabel(hours: Double) -> String {
        if hours < 3 { return "Fast rise" }
        if hours < 6 { return "Healthy" }
        if hours < 10 { return "Slow rise" }
        return "Very slow"
    }
}
