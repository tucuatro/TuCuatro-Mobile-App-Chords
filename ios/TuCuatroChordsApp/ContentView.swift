import SwiftUI

struct ContentView: View {
    @StateObject private var store = ChordStore()

    private let instrument = "cuatro"
    @State private var showingChordPicker = false
    @State private var board = ChordBoardState()
    @ScaledMetric(relativeTo: .subheadline) private var aliasRowHeight: CGFloat = 22

    private var availableChords: [String] {
        store.chords(for: instrument)
    }

    private var displayedChord: String? {
        board.primaryLabel(instrument: instrument, library: store.library)
    }

    private var availablePositions: [String] {
        guard let displayedChord else { return [] }
        return store.positions(for: instrument, chord: displayedChord)
    }

    private var displayedPosition: String? {
        board.numberedPosition(instrument: instrument, library: store.library)
    }

    private var accent: Color {
        Color(red: 254 / 255, green: 160 / 255, blue: 47 / 255)
    }

    var body: some View {
        ZStack {
            CuatroBackdrop(accent: accent)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    brandLine
                        .padding(.top, 14)

                    instrumentLabel
                        .padding(.top, 10)

                    if !store.instruments.contains(instrument) {
                        Text("Chord library unavailable")
                            .foregroundStyle(cream)
                            .padding(.vertical, 28)
                    } else {
                        chordSearch.padding(.top, 12)
                        if let current = board.fingering(instrument: instrument, library: store.library) {
                            chordIdentity.padding(.top, 16)
                            editableBoard(current).padding(.top, 8)
                            positionSelector.padding(.top, 8)
                        } else {
                            Text("This chord is unavailable.")
                                .foregroundStyle(warmGray)
                                .padding(.vertical, 24)
                        }
                    }

                    syncFooter
                        .padding(.top, 18)
                        .padding(.bottom, 24)
                }
                .frame(maxWidth: 440)
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)

        }
        .preferredColorScheme(.dark)
        .task {
            await store.refresh()
            normalizeSelection()
        }
        .fullScreenCover(isPresented: $showingChordPicker) {
            ChordPickerSheet(
                chords: availableChords,
                selection: displayedChord,
                accent: accent,
                onSelect: { name in
                    board.load(name, instrument: instrument, library: store.library)
                }
            )
            .preferredColorScheme(.dark)
        }
    }

    private var brandLine: some View {
        HStack(alignment: .center, spacing: 10) {
            Image("TuCuatroMark")
                .resizable()
                .scaledToFit()
                .frame(width: 21, height: 38)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("TuCuatro Chords")
                    .font(.system(size: 23, weight: .bold, design: .rounded))
                    .foregroundStyle(cream)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                // Restrained musical flourish, without replacing the approved logo.
                Path { path in
                    path.move(to: CGPoint(x: 0, y: 6))
                    path.addCurve(to: CGPoint(x: 108, y: 2),
                                  control1: CGPoint(x: 42, y: -6),
                                  control2: CGPoint(x: 73, y: 11))
                }
                .stroke(accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 108, height: 8)
                .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    // The launch product is deliberately Cuatro-first; the engine remains instrument-scoped.
    private var instrumentLabel: some View {
        Text("Venezuelan Cuatro")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(cream)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                LinearGradient(colors: [Color(red: 0.28, green: 0.19, blue: 0.13), surface],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(accent.opacity(0.13), lineWidth: 1))
            .accessibilityAddTraits(.isHeader)
    }

    private var chordSearch: some View {
        Button {
            showingChordPicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.headline)
                    .foregroundStyle(warmGray)

                Text("Search chords")
                    .font(.system(size: 16))
                    .foregroundStyle(warmGray)

                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15).strokeBorder(cream.opacity(0.07), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Search chords")
        .accessibilityValue(displayedChord ?? String(localized: "Custom shape"))
        .disabled(availableChords.isEmpty)
    }

    private var chordIdentity: some View {
        let aliases = board.matches(instrument: instrument, library: store.library).filter { $0 != displayedChord }
        let detail = displayedChord == nil ? String(localized: "No match in this library") : aliases.joined(separator: " / ")

        return VStack(alignment: .leading, spacing: 4) {
            // Reserve the same title height even for a long alias or an unknown grip.
            Text(verbatim: displayedChord ?? String(localized: "Custom shape"))
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(cream)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 68, alignment: .leading)

            // Keep the fretboard stationary. Long alias lists scroll sideways,
            // rather than inserting extra vertical lines; empty lists reserve one row.
            ScrollView(.horizontal, showsIndicators: false) {
                Text(verbatim: detail.isEmpty ? " " : detail)
                    .font(.subheadline)
                    .foregroundStyle(warmGray)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel(Text(verbatim: displayedChord == nil ? detail : String(localized: "Also known as \(aliases.joined(separator: ", "))")))
            }
            .id(detail)
            .frame(height: aliasRowHeight)
            .opacity(detail.isEmpty ? 0 : 1)
            .accessibilityHidden(detail.isEmpty)
        }
    }

    private var positionSelector: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("POSITIONS")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.4)
                    .foregroundStyle(warmGray)
                    .opacity(availablePositions.isEmpty ? 0 : 1)
                    .accessibilityHidden(availablePositions.isEmpty)
                Spacer(minLength: 8)
                fretRangeMenu
                Button("Clear") {
                    board.clear(instrument: instrument, library: store.library)
                }
                .font(.subheadline.weight(.medium))
                .tint(accent)
                .frame(minHeight: 44)
                .accessibilityLabel("Clear fingering")
            }

            if !availablePositions.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(availablePositions, id: \.self) { item in
                            Button {
                                if let name = displayedChord {
                                    board.load(name, position: item, instrument: instrument, library: store.library)
                                }
                            } label: {
                                Text(verbatim: positionShortName(item))
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(displayedPosition == item ? Color(red: 24 / 255, green: 22 / 255, blue: 19 / 255) : cream)
                                    .padding(.horizontal, 16)
                                    .frame(minWidth: 58, minHeight: 44)
                                    .background(displayedPosition == item ? accent : surface)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().strokeBorder(cream.opacity(0.07), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text(verbatim: positionFullName(item)))
                            .accessibilityAddTraits(displayedPosition == item ? .isSelected : [])
                        }
                    }
                }
            }
        }
    }

    // Only translate the visible labels; never rename the catalog's numbered slots.
    private func positionShortName(_ item: String) -> String {
        switch item {
        case "1st": return String(localized: "1st")
        case "2nd": return String(localized: "2nd")
        case "3rd": return String(localized: "3rd")
        case "4th": return String(localized: "4th")
        case "5th": return String(localized: "5th")
        default: return item
        }
    }

    private func positionFullName(_ item: String) -> String {
        switch item {
        case "1st": return String(localized: "1st position")
        case "2nd": return String(localized: "2nd position")
        case "3rd": return String(localized: "3rd position")
        case "4th": return String(localized: "4th position")
        case "5th": return String(localized: "5th position")
        default: return " "
        }
    }

    // The usual chord positions fit automatically. Keep manual fret browsing
    // available as a quiet secondary control rather than a large navigation bar.
    private var fretRangeMenu: some View {
        let last = board.baseFret + board.visibleFrets - 1
        return Menu {
            Button("Lower frets") { board.moveWindow(-1) }
                .disabled(board.baseFret == 1)
            Button("Higher frets") { board.moveWindow(1) }
                .disabled(last >= 24)
            Button("Show selected frets") {
                board.fitSelection(instrument: instrument, library: store.library)
            }
        } label: {
            Text("Frets \(board.baseFret)–\(last)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(warmGray)
                .frame(minHeight: 44)
                .padding(.horizontal, 4)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Fret range")
        .accessibilityValue(Text("Frets \(board.baseFret)–\(last)"))
    }

    private func editableBoard(_ fingering: ExactFingering) -> some View {
        let last = board.baseFret + board.visibleFrets - 1
        return VStack(spacing: 8) {
            ChordDiagram(fingering: fingering, baseFret: board.baseFret,
                         visibleFrets: board.visibleFrets, accent: accent,
                         tuning: store.library.tuning[instrument] ?? []) { index, state in
                board.select(state, string: index, instrument: instrument, library: store.library)
            }
            .frame(height: CGFloat(board.visibleFrets) * 44 + 136)

            Text("Tap a fret to change the chord · ○ open · × mute")
                .font(.caption)
                .foregroundStyle(warmGray)
                .multilineTextAlignment(.center)

            if fingering.strings.contains(where: { state in
                if case .fret(let fret) = state { return fret < board.baseFret || fret > last }
                return false
            }) {
                Text("Some selected frets are outside this view: \(fingering.encoded)")
                    .font(.caption)
                    .foregroundStyle(warmGray)
            }
        }
    }

    private var syncFooter: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 7, height: 7)

            Text(verbatim: footerStatusText)
                .font(.system(size: 12))
                .foregroundStyle(quietGray)

            Spacer()

            Text(shortVersion)
                .font(.system(size: 12))
                .foregroundStyle(quietGray)
        }
    }

    private var footerStatusText: String {
        switch store.syncState {
        case .idle:
            return String(localized: "Chord library available offline")
        case .checking:
            return String(localized: "Checking for updates")
        case .current:
            return String(localized: "Library current")
        case .updated:
            return String(localized: "Library updated")
        case .offline:
            return String(localized: "Cuatro library • offline QA")
        case .failed:
            return String(localized: "Chord library unavailable")
        }
    }

    private var statusColor: Color {
        switch store.syncState {
        case .current, .updated:
            return Color(red: 102 / 255, green: 184 / 255, blue: 120 / 255)
        case .checking:
            return accent
        case .idle, .offline, .failed:
            return quietGray
        }
    }

    private var shortVersion: String {
        let raw = store.library.version
        if raw.hasPrefix("2026.") {
            return "v" + String(raw.prefix(7))
        }
        return raw == "prototype" ? "local" : raw
    }

    private var cream: Color {
        Color(red: 245 / 255, green: 241 / 255, blue: 232 / 255)
    }

    private var warmGray: Color {
        Color(red: 175 / 255, green: 166 / 255, blue: 155 / 255)
    }

    private var quietGray: Color {
        Color(red: 143 / 255, green: 135 / 255, blue: 126 / 255)
    }

    private var surface: Color {
        Color(red: 35 / 255, green: 32 / 255, blue: 28 / 255)
    }

    private func normalizeSelection() {
        guard store.instruments.contains(instrument) else { return }
        if !board.load(board.chord, instrument: instrument, library: store.library),
           let first = availableChords.first {
            board.load(first, instrument: instrument, library: store.library)
        }
    }
}

/// Lightweight, native illustration inspired by a cuatro's curves and four strings.
/// Entirely decorative: no raster assets, no gestures, no animation, no layout coupling.
private struct CuatroBackdrop: View {
    let accent: Color

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height

            ZStack {
                Color(red: 18 / 255, green: 17 / 255, blue: 15 / 255)
                RadialGradient(colors: [Color(red: 0.25, green: 0.13, blue: 0.065).opacity(0.52), .clear],
                               center: .topTrailing, startRadius: 12, endRadius: max(260, w * 0.9))
                RadialGradient(colors: [Color(red: 0.20, green: 0.10, blue: 0.045).opacity(0.35), .clear],
                               center: .bottomLeading, startRadius: 8, endRadius: max(210, w * 0.65))

                // Partial instrument body: stays outside the center of the reading area.
                Path { path in
                    path.move(to: CGPoint(x: w * 1.08, y: h * 0.10))
                    path.addCurve(to: CGPoint(x: w * 0.78, y: h * 0.20),
                                  control1: CGPoint(x: w * 0.88, y: h * 0.075),
                                  control2: CGPoint(x: w * 0.76, y: h * 0.115))
                    path.addCurve(to: CGPoint(x: w * 0.62, y: h * 0.36),
                                  control1: CGPoint(x: w * 0.81, y: h * 0.27),
                                  control2: CGPoint(x: w * 0.60, y: h * 0.28))
                    path.addCurve(to: CGPoint(x: w * 1.08, y: h * 0.48),
                                  control1: CGPoint(x: w * 0.62, y: h * 0.46),
                                  control2: CGPoint(x: w * 0.92, y: h * 0.51))
                }
                .stroke(accent.opacity(0.16), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))

                ForEach(0..<4, id: \.self) { index in
                    let delta = CGFloat(index) * w * 0.024
                    Path { path in
                        path.move(to: CGPoint(x: w * 0.90 + delta, y: h * 0.015))
                        path.addCurve(to: CGPoint(x: w * 0.56 + delta, y: h * 0.34),
                                      control1: CGPoint(x: w * 0.80 + delta, y: h * 0.13),
                                      control2: CGPoint(x: w * 0.87 + delta, y: h * 0.27))
                    }
                    .stroke(accent.opacity(0.10), lineWidth: 0.85)

                    Path { path in
                        path.move(to: CGPoint(x: -w * 0.05, y: h * 0.86 + delta))
                        path.addCurve(to: CGPoint(x: w * 0.66, y: h + delta),
                                      control1: CGPoint(x: w * 0.19, y: h * 0.88 + delta),
                                      control2: CGPoint(x: w * 0.15, y: h + delta))
                    }
                    .stroke(accent.opacity(0.12), lineWidth: 0.85)
                }
            }
        }
    }
}

private struct ChordPickerSheet: View {
    let chords: [String]
    let selection: String?
    let accent: Color
    let onSelect: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    private var filteredChords: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return chords }
        return chords.filter {
            $0.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField("Search chords", text: $searchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(Color.secondary.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 8)

                // Explicit, full-height vertical scroll region. No sheet detent
                // or automatic keyboard focus competes with scrolling the catalog.
                ScrollView(.vertical) {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        if filteredChords.isEmpty {
                            Text("No chords found")
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                        }
                        ForEach(filteredChords, id: \.self) { chord in
                            Button {
                                onSelect(chord)
                                dismiss()
                            } label: {
                                HStack {
                                    Text(verbatim: chord)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if chord == selection {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(accent)
                                    }
                                }
                                .padding(.horizontal, 18)
                                .frame(minHeight: 50)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(chord == selection ? .isSelected : [])
                            Divider().padding(.leading, 18)
                        }
                    }
                }
                .scrollIndicators(.visible)
                .scrollDismissesKeyboard(.interactively)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("chordSearchResults")
            }
            .background(Color(red: 18 / 255, green: 17 / 255, blue: 15 / 255).ignoresSafeArea())
            .navigationTitle("Choose Chord")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(accent)
    }
}

/// The familiar diagram itself is the only editable board.
private struct ChordDiagram: View {
    let fingering: ExactFingering
    let baseFret: Int
    let visibleFrets: Int
    let accent: Color
    let tuning: [String]
    let onSelect: (Int, ExactFingering.State) -> Void

    private let ink = Color(red: 42 / 255, green: 39 / 255, blue: 35 / 255)
    private let paper = Color(red: 245 / 255, green: 241 / 255, blue: 232 / 255)

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let count = fingering.strings.count
            let width = min(cardWidth - 44, max(CGFloat(count - 1) * 44, cardWidth * (count == 6 ? 0.88 : 0.46)))
            let left = (cardWidth - width) / 2
            let top: CGFloat = 112
            let height = proxy.size.height - top - 24
            let spacing = width / CGFloat(max(1, count - 1))
            let row = height / CGFloat(visibleFrets)
            let shape = ChordShape(exact: fingering)

            ZStack {
                RoundedRectangle(cornerRadius: 27, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.99, green: 0.964, blue: 0.916), paper],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                ForEach(fingering.strings.indices, id: \.self) { index in
                    let x = left + CGFloat(index) * spacing
                    Path { path in
                        path.move(to: CGPoint(x: x, y: top))
                        path.addLine(to: CGPoint(x: x, y: top + height))
                    }
                    .stroke(ink, lineWidth: 2)
                    .accessibilityHidden(true)
                }
                ForEach(0...visibleFrets, id: \.self) { offset in
                    let y = top + CGFloat(offset) * row
                    Path { path in
                        path.move(to: CGPoint(x: left, y: y))
                        path.addLine(to: CGPoint(x: left + width, y: y))
                    }
                    .stroke(ink.opacity(0.8), lineWidth: offset == 0 && baseFret == 1 ? 5 : 1)
                    .accessibilityHidden(true)
                }
                if let barre = shape.barreFret {
                    let absolute = shape.baseFret + barre - 1
                    if absolute >= baseFret && absolute < baseFret + visibleFrets {
                        Capsule()
                            .fill(accent)
                            .frame(width: width + 6, height: 12)
                            .position(x: left + width / 2, y: top + (CGFloat(absolute - baseFret) + 0.5) * row)
                            .accessibilityHidden(true)
                    }
                }
                ForEach(fingering.strings.indices, id: \.self) { index in
                    let x = left + CGFloat(index) * spacing
                    Text(stringName(index))
                        .font(.caption2.bold())
                        .foregroundStyle(ink.opacity(0.8))
                        .position(x: x, y: 13)
                        .accessibilityHidden(true)
                    marker(index, .open, width: spacing)
                        .position(x: x, y: 42)
                    marker(index, .muted, width: spacing)
                        .position(x: x, y: 86)
                }
                ForEach(0..<visibleFrets, id: \.self) { offset in
                    let fret = baseFret + offset
                    let y = top + (CGFloat(offset) + 0.5) * row
                    Text("\(fret)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(ink.opacity(0.65))
                        .position(x: max(left - spacing / 2 - 9, 12), y: y)
                        .accessibilityHidden(true)
                    ForEach(fingering.strings.indices, id: \.self) { index in
                        fretCell(index, fret, width: spacing, height: row)
                            .position(x: left + CGFloat(index) * spacing, y: y)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Editable chord diagram")
    }

    private func stringName(_ index: Int) -> String {
        tuning.indices.contains(index) ? tuning[index] : String(localized: "String \(index + 1)")
    }

    private func marker(_ index: Int, _ state: ExactFingering.State, width: CGFloat) -> some View {
        let selected = fingering.strings[index] == state
        return Button {
            onSelect(index, state)
        } label: {
            ZStack {
                if state == .open {
                    Circle().stroke(ink.opacity(selected ? 1 : 0.25), lineWidth: selected ? 2 : 1)
                        .frame(width: 14, height: 14)
                } else {
                    Text("×")
                        .font(.system(size: 20, weight: selected ? .bold : .regular))
                        .foregroundStyle(ink.opacity(selected ? 1 : 0.25))
                }
            }
            .frame(width: width, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("String \(index + 1), \(stringName(index)), \(state == .open ? String(localized: "open") : String(localized: "mute"))"))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func fretCell(_ index: Int, _ fret: Int, width: CGFloat, height: CGFloat) -> some View {
        let selected = fingering.strings[index] == .fret(fret)
        return Button {
            onSelect(index, .fret(fret))
        } label: {
            Circle()
                .fill(selected ? accent : Color.clear)
                .frame(width: 28, height: 28)
                .frame(width: width, height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("String \(index + 1), \(stringName(index)), fret \(fret)"))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    ContentView()
}
