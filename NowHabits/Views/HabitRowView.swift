import SwiftUI

struct HabitRowView: View {
    let habit: Habit
    var onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            // Checkmark Toggle Circle
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(habit.isCompletedToday ? Color.green : Color.gray.opacity(0.35), lineWidth: 2.5)
                        .frame(width: 30, height: 30)
                    
                    if habit.isCompletedToday {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 16, height: 16)
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Title & Scribble Strikethrough
            VStack(alignment: .leading, spacing: 4) {
                ZStack(alignment: .leading) {
                    Text(habit.habitName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)
                    
                    // Black Scribble Overlay
                    if habit.isCompletedToday {
                        ScribbleLineShape()
                            .stroke(Color.black.opacity(0.85), lineWidth: 2)
                            .frame(height: 8)
                    }
                }
                
                HStack(spacing: 8) {
                    Label("\(habit.currentStreak) days", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            
            Spacer()
            
            // LOCKED Style XP Pill Badge
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.caption2)
                    .foregroundStyle(.yellow)
                Text("+25 XP")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.purple)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.purple.opacity(0.12))
            .clipShape(Capsule())
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct ScribbleLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let startY = rect.midY
        
        path.move(to: CGPoint(x: 0, y: startY))
        path.addCurve(
            to: CGPoint(x: rect.width * 0.35, y: startY - 2),
            control1: CGPoint(x: rect.width * 0.1, y: startY + 3),
            control2: CGPoint(x: rect.width * 0.25, y: startY - 4)
        )
        path.addCurve(
            to: CGPoint(x: rect.width * 0.7, y: startY + 1),
            control1: CGPoint(x: rect.width * 0.45, y: startY + 2),
            control2: CGPoint(x: rect.width * 0.6, y: startY - 2)
        )
        path.addCurve(
            to: CGPoint(x: rect.width, y: startY - 1),
            control1: CGPoint(x: rect.width * 0.8, y: startY + 2),
            control2: CGPoint(x: rect.width * 0.95, y: startY - 3)
        )
        return path
    }
}
