// Project author: Sid Reddy

import SwiftUI

extension Color {
    init(light: UInt32, dark: UInt32) {
        #if os(iOS)
        self.init(uiColor: UIColor { UIColor(Color(hex: $0.userInterfaceStyle == .dark ? dark : light)) })
        #else
        self.init(nsColor: NSColor(name: nil) { NSColor(Color(hex: $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light)) })
        #endif
    }
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let ground = Color(light: 0xF7F3EC, dark: 0x1C1816)
    static let card = Color(light: 0xFFFFFF, dark: 0x28221F)
    static let well = Color(light: 0xEBE1D3, dark: 0x40352F)
    static let ink = Color(light: 0x261F1C, dark: 0xF4EFEA)
    static let soft = Color(light: 0x66594F, dark: 0xC2B5A8)
    /// Terracotta. The light shade is a touch deeper than #C85A32 so white text on it passes 4.5:1.
    static let clay = Color(light: 0xB54C28, dark: 0xD96B43)
    static let onClay = Color(light: 0xFFFFFF, dark: 0x1C1816)
    static let honey = Color(light: 0xE0A958, dark: 0xE0A958)
    static let sage = Color(light: 0x6B8262, dark: 0x849E7A)
}

private struct CoveredKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    /// True while another screen hides this one, so its animations can stop and leave the frame budget alone.
    var covered: Bool { get { self[CoveredKey.self] } set { self[CoveredKey.self] = newValue } }
}

struct Card: ViewModifier {
    var pad = 18.0
    func body(content: Content) -> some View {
        content.padding(pad).frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.card, in: .rect(cornerRadius: 26, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Color(light: 0xE6DDD0, dark: 0x352C28), lineWidth: 1) }
    }
}

struct Squish: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.contentShape(.rect)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct BigButton: ButtonStyle {
    var quiet = false
    @Environment(\.isEnabled) private var on
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.headline).frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(quiet ? Color.ink : Color.onClay)
            .background(quiet ? Color.well : Color.clay, in: .capsule).contentShape(.capsule)
            .opacity(on ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

extension View {
    func card(_ pad: Double = 18) -> some View { modifier(Card(pad: pad)) }
    func chip(_ on: Bool = false) -> some View {
        font(.subheadline.weight(.semibold)).padding(.horizontal, 14).frame(minHeight: 44)
            .foregroundStyle(on ? Color.onClay : Color.ink).background(on ? Color.clay : Color.well, in: .capsule)
    }
    @ViewBuilder func numberPad() -> some View {
        #if os(iOS)
        keyboardType(.decimalPad)
        #else
        textFieldStyle(.plain)
        #endif
    }
    func field() -> some View {
        textFieldStyle(.plain).padding(14).background(Color.well, in: .rect(cornerRadius: 16, style: .continuous))
    }
    /// For sheets that are one scroll view: content runs to the edges instead of being cut off inside the padding.
    func scrollSheetLook() -> some View {
        contentMargins(20, for: .scrollContent).scrollIndicators(.hidden).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.ground).foregroundStyle(Color.ink).fontDesign(.rounded).presentationDragIndicator(.visible)
    }
    /// Shared look for every sheet.
    func sheetLook() -> some View {
        padding(20).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.ground).foregroundStyle(Color.ink).fontDesign(.rounded).presentationDragIndicator(.visible)
    }
}

/// Number entry that updates as you type and accepts a comma or a point.
struct NumberField: View {
    var label: String
    @Binding var value: Double
    @State private var text = ""
    @FocusState private var focused: Bool
    var body: some View {
        TextField(label, text: $text)
            .numberPad().multilineTextAlignment(.center).monospacedDigit().focused($focused)
            .accessibilityLabel(label)
            .onAppear { text = value.tidy }
            .onChange(of: text) {
                guard focused, let v = Double(text.replacingOccurrences(of: ",", with: ".")), v.isFinite, v >= 0 else { return }
                value = min(v, 99999)
            }
            .onChange(of: value) { if !focused { text = value.tidy } }
            .onChange(of: focused) { text = focused && value == 0 ? "" : value.tidy }
    }
}

struct Stepped: View {
    var label: String
    @Binding var value: Double
    var step: Double
    var low = 0.0
    var body: some View {
        HStack(spacing: 0) {
            button("minus") { value = max(low, value - step) }
            NumberField(label: label, value: $value).font(.headline).frame(minWidth: 34)
            button("plus") { value += step }
        }
        .background(Color.well, in: .capsule)
    }
    private func button(_ s: String, _ act: @escaping () -> Void) -> some View {
        Button(action: act) { Image(systemName: s).font(.subheadline.bold()).frame(width: 38, height: 44) }
            .buttonStyle(Squish()).buttonRepeatBehavior(.enabled)
            .accessibilityLabel(s == "plus" ? "More \(label)" : "Less \(label)")
    }
}

struct SheetTitle: View {
    var text: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        HStack {
            Text(text).font(.title2.bold())
            Spacer()
            Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 44).background(Color.well, in: .circle) }
                .buttonStyle(Squish()).accessibilityLabel("Close")
        }
    }
}
