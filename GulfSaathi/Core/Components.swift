import SwiftUI

struct GCard<Content: View>: View {
    var bg: Color = GS.surface
    var border: Color = GS.outline
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(border, lineWidth: 1)
        )
    }
}

/// Primary action button: ALWAYS white bold text on dark teal/green/danger background.
struct BigButton: View {
    let title: String
    var icon: String? = nil
    var color: Color = GS.primary
    var disabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 50)
            .padding(.horizontal, 14)
            .background(disabled ? GS.muted.opacity(0.45) : color)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

struct OutlineButton: View {
    let title: String
    var icon: String? = nil
    var tint: Color = GS.primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(2)
            }
            .foregroundColor(tint)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 46)
            .padding(.horizontal, 12)
            .background(GS.surface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(tint.opacity(0.55), lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ChipPill: View {
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(selected ? .white : GS.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(selected ? GS.primary : GS.surface)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(selected ? GS.primary : GS.outline, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(GS.muted)
            .textCase(nil)
            .padding(.top, 4)
    }
}

struct NoteText: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(GS.muted)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct LabeledField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(GS.muted)
            TextField(placeholder, text: $text)
                .keyboardType(keyboard)
                .font(.system(size: 16))
                .foregroundColor(GS.ink)
                .padding(11)
                .background(GS.bg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(GS.outline, lineWidth: 1)
                )
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

enum Formatters {
    static func aed(_ v: Double) -> String {
        String(format: "AED %.2f", v)
    }
    static func num(_ v: Double, _ decimals: Int = 2) -> String {
        String(format: "%.(decimals)f", v)
    }
    static func todayString() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        return f.string(from: Date())
    }
    static func monthString(_ date: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM"
        f.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        return f.string(from: date)
    }
    static func parseDate(_ s: String) -> Date? {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        return f.date(from: s)
    }
    static func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        return f.string(from: d)
    }
}
