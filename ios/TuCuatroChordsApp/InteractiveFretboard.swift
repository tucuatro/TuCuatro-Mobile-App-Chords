import SwiftUI

/// Absolute fret cells, not a coordinate-to-nearest-fret approximation.
struct InteractiveFretboard: View {
    @Binding var fingering: ExactFingering
    let baseFret: Int
    let tuning: [String]
    let accent: Color
    private let ink = Color(red: 42 / 255, green: 39 / 255, blue: 35 / 255)
    private let paper = Color(red: 245 / 255, green: 241 / 255, blue: 232 / 255)

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text("String").frame(width: 48)
                    ForEach(fingering.strings.indices, id: \.self) { index in
                        VStack(spacing: 2) {
                            Text(stringName(index)).font(.caption.bold())
                            Text(stateName(fingering.strings[index])).font(.caption2)
                        }
                        .frame(minWidth: 48, maxWidth: .infinity)
                        .accessibilityElement(children: .combine)
                    }
                }
                HStack(spacing: 0) {
                    Text("Open").frame(width: 48)
                    ForEach(fingering.strings.indices, id: \.self) { i in
                        cell(i, .open, "○", drawGrid: false)
                    }
                }
                HStack(spacing: 0) {
                    Text("Mute").frame(width: 48)
                    ForEach(fingering.strings.indices, id: \.self) { i in
                        cell(i, .muted, "×", drawGrid: false)
                    }
                }
                ForEach(baseFret..<(baseFret + 4), id: \.self) { fret in
                    HStack(spacing: 0) {
                        Text("\(fret)").frame(width: 48)
                        ForEach(fingering.strings.indices, id: \.self) { i in
                            cell(i, .fret(fret), "●", drawGrid: true)
                        }
                    }
                }
            }
            .font(.caption)
            .foregroundStyle(ink)
            .frame(minWidth: CGFloat(48 * (fingering.strings.count + 1)))
            .padding(10)
        }
        .background(paper)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func cell(_ i: Int, _ state: ExactFingering.State, _ glyph: String, drawGrid: Bool) -> some View {
        let selected = fingering.strings[i] == state
        return Button {
            fingering.select(state, string: i)
        } label: {
            ZStack {
                if drawGrid {
                    Rectangle().fill(ink.opacity(0.65)).frame(width: 1.5)
                    VStack { Spacer(); Rectangle().fill(ink.opacity(0.5)).frame(height: 1) }
                }
                if selected {
                    Circle().fill(accent).frame(width: 30, height: 30)
                }
                Text(glyph)
                    .font(.headline)
                    .opacity(selected || !drawGrid ? 1 : 0)
                    .foregroundStyle(ink)
            }
            .frame(minWidth: 48, maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("String \(i + 1), \(stringName(i)), \(stateName(state))")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func stringName(_ i: Int) -> String {
        tuning.indices.contains(i) ? tuning[i] : "String \(i + 1)"
    }
    private func stateName(_ state: ExactFingering.State) -> String {
        switch state {
        case .open: return "Open"
        case .muted: return "Muted"
        case .fret(let f): return "Fret \(f)"
        }
    }
}
