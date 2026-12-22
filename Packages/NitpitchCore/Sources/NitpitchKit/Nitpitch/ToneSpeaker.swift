import SwiftUI

/// A speaker toggle bound to one tone tag — its own observable island, so a
/// tone starting re-renders the speakers and nothing else. Enabled on
/// locked instruments: sounding a target changes no state.
struct ToneSpeaker: View {
    @ObservedObject var tone: ToneGenerator
    let tag: ToneTag
    let identifier: String
    var font: Font = .body
    /// When set, the text IS the button — the reference readout tappable
    /// anywhere, the speaker glyph riding along as the hint.
    var text: Text?
    /// A toolbar item keeps the system's button style: iPhone Duo moves
    /// only those into the column beside its clock, and a borderless one
    /// stays behind in the bar on its own.
    var isToolbarItem = false
    let action: () -> Void

    var body: some View {
        if isToolbarItem {
            button
        } else {
            button.buttonStyle(.borderless)
        }
    }

    private var button: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: isSounding ? "speaker.wave.2.fill" : "speaker.wave.2")
                    .font(text == nil ? font : .caption)
                    .foregroundStyle(
                        isSounding ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary)
                    )
                if let text {
                    text
                        .font(.body.monospacedDigit())
                        .foregroundStyle(.primary)
                }
            }
            .frame(minWidth: 24, minHeight: 24)
            .contentShape(Rectangle())
        }
        .accessibilityIdentifier(identifier)
        .accessibilityLabel(Text("Reference tone", bundle: .module))
        .accessibilityValue(
            isSounding ? Text("On", bundle: .module) : Text("Off", bundle: .module))
    }

    private var isSounding: Bool { tone.playingTag == tag }
}
