import SwiftUI

struct TrialTimelineView: View {
    let timeline: TrialTimeline
    var showsContinueButton = false
    var onContinue: () -> Void = { }

    private var dateStyle: Date.FormatStyle {
        .dateTime.month(.abbreviated).day().year()
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TrialTimelineRow(
                        dayLabel: "Day 0",
                        title: "Today",
                        message: "Your free trial starts \(timeline.startDate.formatted(dateStyle))",
                        systemImage: "play.circle.fill",
                        tint: .green
                    )

                    TrialTimelineRow(
                        dayLabel: "Day 2",
                        title: "Reminder",
                        message: "Reminder notification sent \(timeline.reminderDate.formatted(dateStyle))",
                        systemImage: "bell.badge.fill",
                        tint: .blue
                    )

                    TrialTimelineRow(
                        dayLabel: "Day 6",
                        title: "Final Reminder",
                        message: "Final notification sent \(timeline.finalReminderDate.formatted(dateStyle))",
                        systemImage: "exclamationmark.bell.fill",
                        tint: .orange
                    )

                    TrialTimelineRow(
                        dayLabel: "Day 7",
                        title: "Trial Ends",
                        message: "Your free trial ends \(timeline.endDate.formatted(dateStyle)) - trial ends, payment required to continue",
                        systemImage: "lock.fill",
                        tint: .purple
                    )
                }
            }
            .navigationTitle("Trial Timeline")
            .safeAreaInset(edge: .bottom) {
                if showsContinueButton {
                    Button(action: onContinue) {
                        Text("Continue to NowHabits")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    .padding()
                    .background(.bar)
                }
            }
        }
    }
}

private struct TrialTimelineRow: View {
    let dayLabel: String
    let title: String
    let message: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.headline)
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(dayLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tint)
                    .textCase(.uppercase)

                Text(title)
                    .font(.headline)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    TrialTimelineView(timeline: TrialTimeline(startDate: Date()), showsContinueButton: true)
}
