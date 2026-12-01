import SwiftUI

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var store = ChordStore()

    @State private var instrument = "cuatro"
    @State private var showingChordPicker = false
    @State private var board = ChordBoardState()
    @ScaledMetric(relativeTo: .subheadline) private var aliasRowHeight: CGFloat = 22

    @State private var instrumentHandoffProgress: CGFloat = 0
    @State private var instrumentHandoffVisible = false
    @State private var instrumentPresentationOpacity: Double = 1
    @State private var instrumentHandoffGeneration = 0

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
        switch instrument.lowercased() {
        case "cuatro":
            return Color(red: 254 / 255, green: 160 / 255, blue: 47 / 255) // #FEA02F
        case "guitar":
            return Color(red: 2 / 255, green: 116 / 255, blue: 190 / 255) // #0274BE
        case "ukulele":
            return Color(red: 230 / 255, green: 33 / 255, blue: 23 / 255) // #E62117
        case "cavaquinho":
            return Color(red: 139 / 255, green: 195 / 255, blue: 74 / 255) // #8BC34A
        default:
            return Color(red: 254 / 255, green: 160 / 255, blue: 47 / 255)
        }
    }

    var body: some View {
        ZStack {
            Color(red: 18 / 255, green: 17 / 255, blue: 15 / 255)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    brandLine
                        .padding(.top, 20)

                    instrumentSelector
                        .padding(.top, 14)

                    if store.instruments.isEmpty {
                        Text("Chord library unavailable")
                            .foregroundStyle(cream)
                            .padding(.vertical, 28)
                    } else {
                        chordSearch.padding(.top, 16)
                        if let current = board.fingering(instrument: instrument, library: store.library) {
                            chordIdentity.padding(.top, 24)
                            editableBoard(current).padding(.top, 16)
                            if !availablePositions.isEmpty {
                                positionSelector.padding(.top, 16)
                            }
                            Button("Clear fingering") {
                                board.clear(instrument: instrument, library: store.library)
                            }
                            .frame(minHeight: 44)
                            .tint(accent)
                            .padding(.top, 8)
                        } else {
                            Text("This chord is unavailable.")
                                .foregroundStyle(warmGray)
                                .padding(.vertical, 24)
                        }
                    }

                    syncFooter
                        .padding(.top, 28)
                        .padding(.bottom, 24)
                }
                .padding(.horizontal, 28)
            }
            .scrollIndicators(.hidden)

        }
        .preferredColorScheme(.dark)
        .task {
            await store.refresh()
            normalizeSelection()
        }
        .onChange(of: instrument) { _ in
            if let first = availableChords.first {
                board.load(first, instrument: instrument, library: store.library)
            }
            triggerInstrumentHandoff()
        }
        .sheet(isPresented: $showingChordPicker) {
            ChordPickerSheet(
                chords: availableChords,
                selection: displayedChord,
                accent: accent,
                onSelect: { name in
                    board.load(name, instrument: instrument, library: store.library)
                }
            )
            .presentationDetents([.medium, .large])
        }
    }

    private var brandLine: some View {
        HStack(spacing: 10) {
            Image("TuCuatroMark")
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 34)
                .accessibilityHidden(true)

            Text("TuCuatro Chords")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(cream)

            Spacer()
        }
        .accessibilityElement(children: .combine)
    }

    private var instrumentSelector: some View {
        Group {
            if store.instruments.count > 1 {
                Menu {
                    ForEach(store.instruments, id: \.self) { item in
                        Button(displayName(for: item)) {
                            instrument = item
                        }
                    }
                } label: {
                    instrumentLabel(showsChevron: true)
                }
                .buttonStyle(.plain)
            } else {
                instrumentLabel(showsChevron: false)
                    .accessibilityElement(children: .combine)
            }
        }
        .overlay(alignment: .trailing) {
            if instrumentHandoffVisible && !reduceMotion {
                InstrumentHandoffTrace(progress: instrumentHandoffProgress)
                    .frame(width: 112, height: 32)
                    .padding(.trailing, 52)
                    .offset(y: 18)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private func instrumentLabel(showsChevron: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: instrumentSymbol)
                .font(.headline)
                .foregroundStyle(accent)
                .opacity(instrumentPresentationOpacity)

            Text(instrumentDisplayName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(cream)
                .lineLimit(1)
                .opacity(instrumentPresentationOpacity)

            Spacer()

            if showsChevron {
                Image(systemName: "chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(warmGray)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
            .frame(height: 48)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Search chords")
        .accessibilityValue(displayedChord ?? "Custom shape")
        .disabled(availableChords.isEmpty)
    }

    private var chordIdentity: some View {
        let aliases = board.matches(instrument: instrument, library: store.library).filter { $0 != displayedChord }
        let detail = displayedChord == nil ? "No match in this library" : aliases.joined(separator: " / ")

        return VStack(alignment: .leading, spacing: 4) {
            // Reserve the same title height even for a long alias or an unknown grip.
            Text(displayedChord ?? "Custom shape")
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(cream)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 72, alignment: .leading)

            // Keep the fretboard stationary. Long alias lists scroll sideways,
            // rather than inserting extra vertical lines; empty lists reserve one row.
            ScrollView(.horizontal, showsIndicators: false) {
                Text(detail.isEmpty ? " " : detail)
                    .font(.subheadline)
                    .foregroundStyle(warmGray)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel(displayedChord == nil ? detail : "Also known as " + aliases.joined(separator: ", "))
            }
            .id(detail)
            .frame(height: aliasRowHeight)
            .opacity(detail.isEmpty ? 0 : 1)
            .accessibilityHidden(detail.isEmpty)
        }
    }

    private var positionSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("POSITIONS")
                .font(.system(size: 12, weight: .bold))
                .tracking(1)
                .foregroundStyle(warmGray)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(availablePositions, id: \.self) { item in
                        Button {
                            if let name = displayedChord {
                                board.load(name, position: item, instrument: instrument, library: store.library)
                            }
                        } label: {
                            Text(item)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(displayedPosition == item ? Color(red: 24 / 255, green: 22 / 255, blue: 19 / 255) : cream)
                                .padding(.horizontal, 14)
                                .frame(height: 44)
                                .background(displayedPosition == item ? accent : surface)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Position \(item)")
                        .accessibilityAddTraits(displayedPosition == item ? .isSelected : [])
                    }
                }
            }
        }
    }

    private func editableBoard(_ fingering: ExactFingering) -> some View {
        let last = board.baseFret + board.visibleFrets - 1
        return VStack(spacing: 8) {
            HStack {
                Button {
                    board.moveWindow(-1)
                } label: {
                    Image(systemName: "chevron.left").frame(width: 44, height: 44)
                }
                .disabled(board.baseFret == 1)
                .accessibilityLabel("Lower frets")
                Spacer()
                VStack(spacing: 2) {
                    Text(displayedPosition.map { "\($0) position" } ?? " ")
                        .font(.subheadline.bold())
                        .foregroundStyle(cream)
                        .lineLimit(1)
                        .opacity(displayedPosition == nil ? 0 : 1)
                        .accessibilityHidden(displayedPosition == nil)
                    Text("Frets \(board.baseFret)–\(last)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(warmGray)
                }
                Spacer()
                Button {
                    board.moveWindow(1)
                } label: {
                    Image(systemName: "chevron.right").frame(width: 44, height: 44)
                }
                .disabled(last >= 24)
                .accessibilityLabel("Higher frets")
            }
            .tint(accent)

            ChordDiagram(fingering: fingering, baseFret: board.baseFret,
                         visibleFrets: board.visibleFrets, accent: accent,
                         tuning: store.library.tuning[instrument] ?? []) { index, state in
                board.select(state, string: index, instrument: instrument, library: store.library)
            }
            .frame(height: CGFloat(board.visibleFrets) * 50 + 152)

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

            Text(footerStatusText)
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
            return "Chord library available offline"
        case .checking:
            return "Checking for updates"
        case .current:
            return "Library current"
        case .updated:
            return "Library updated"
        case .offline:
            return "Cuatro library • offline QA"
        case .failed:
            return "Chord library unavailable"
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

    private func triggerInstrumentHandoff() {
        instrumentHandoffGeneration += 1
        let generation = instrumentHandoffGeneration

        instrumentHandoffVisible = false
        instrumentHandoffProgress = 0
        instrumentPresentationOpacity = 1

        Task { @MainActor in
            // Let the native iOS Menu finish dismissing before showing the brand handoff.
            // The selection/data update still happens immediately in onChange.
            try? await Task.sleep(nanoseconds: 220_000_000)
            guard generation == instrumentHandoffGeneration else { return }

            if reduceMotion {
                withAnimation(nil) {
                    instrumentPresentationOpacity = 0.72
                }
                withAnimation(.linear(duration: 0.08)) {
                    instrumentPresentationOpacity = 1
                }
                return
            }

            withAnimation(nil) {
                instrumentHandoffVisible = true
                instrumentHandoffProgress = 0
                instrumentPresentationOpacity = 0.55
            }

            withAnimation(.linear(duration: 0.18)) {
                instrumentHandoffProgress = 1
            }

            withAnimation(.linear(duration: 0.12)) {
                instrumentPresentationOpacity = 1
            }

            try? await Task.sleep(nanoseconds: 230_000_000)
            guard generation == instrumentHandoffGeneration else { return }
            instrumentHandoffVisible = false
            instrumentHandoffProgress = 0
        }
    }

    private var instrumentDisplayName: String {
        displayName(for: instrument)
    }

    private var instrumentSymbol: String {
        switch instrument.lowercased() {
        case "guitar": return "guitars"
        case "ukulele", "cavaquinho", "cuatro": return "music.note"
        default: return "music.note"
        }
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

    private func displayName(for value: String) -> String {
        switch value.lowercased() {
        case "cuatro": return "Venezuelan Cuatro"
        case "guitar": return "Guitar"
        case "ukulele": return "Ukulele"
        case "cavaquinho": return "Cavaquinho"
        default: return value.capitalized
        }
    }

    private func normalizeSelection() {
        if !store.instruments.contains(instrument),
           let firstInstrument = store.instruments.first {
            instrument = firstInstrument
        }
        if !board.load(board.chord, instrument: instrument, library: store.library),
           let first = availableChords.first {
            board.load(first, instrument: instrument, library: store.library)
        }
    }
}


private struct InstrumentHandoffTrace: View {
    let progress: CGFloat

    private let strokeColor = Color(red: 175 / 255, green: 166 / 255, blue: 155 / 255)
    private let pointColor = Color(red: 245 / 255, green: 241 / 255, blue: 232 / 255)

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let p0 = CGPoint(x: 0, y: size.height * 0.54)
            let p1 = CGPoint(x: size.width * 0.24, y: size.height * 0.08)
            let p2 = CGPoint(x: size.width * 0.58, y: size.height * 0.94)
            let p3 = CGPoint(x: size.width, y: size.height * 0.54)

            Path { path in
                path.move(to: p0)
                path.addCurve(to: p3, control1: p1, control2: p2)
            }
            .trim(from: 0, to: progress)
            .stroke(strokeColor.opacity(fade(progress) * 0.92), style: StrokeStyle(lineWidth: 2.0, lineCap: .round))

            if progress > 0.02 && progress < 0.98 {
                Circle()
                    .fill(pointColor)
                    .frame(width: 11, height: 11)
                    .position(cubicPoint(progress: progress, p0: p0, p1: p1, p2: p2, p3: p3))
                    .opacity(fade(progress))
            }
        }
    }

    private func fade(_ progress: CGFloat) -> Double {
        let fadeIn = min(max(progress / 0.12, 0), 1)
        let fadeOut = min(max((1 - progress) / 0.22, 0), 1)
        return Double(min(fadeIn, fadeOut))
    }

    private func cubicPoint(progress: CGFloat, p0: CGPoint, p1: CGPoint, p2: CGPoint, p3: CGPoint) -> CGPoint {
        let t = min(max(progress, 0), 1)
        let oneMinusT = 1 - t
        let x = oneMinusT * oneMinusT * oneMinusT * p0.x
            + 3 * oneMinusT * oneMinusT * t * p1.x
            + 3 * oneMinusT * t * t * p2.x
            + t * t * t * p3.x
        let y = oneMinusT * oneMinusT * oneMinusT * p0.y
            + 3 * oneMinusT * oneMinusT * t * p1.y
            + 3 * oneMinusT * t * t * p2.y
            + t * t * t * p3.y
        return CGPoint(x: x, y: y)
    }
}

private struct ChordPickerSheet: View {
    let chords: [String]
    let selection: String?
    let accent: Color
    let onSelect: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @FocusState private var searchIsFocused: Bool

    private var filteredChords: [String] {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return chords
        }
        return chords.filter {
            $0.localizedCaseInsensitiveContains(searchText)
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
                        .focused($searchIsFocused)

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

                List(filteredChords, id: \.self) { chord in
                    Button {
                        onSelect(chord)
                        dismiss()
                    } label: {
                        HStack {
                            Text(chord)
                                .foregroundStyle(.primary)
                            Spacer()
                            if chord == selection {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(accent)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Choose Chord")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                try? await Task.sleep(nanoseconds: 180_000_000)
                searchIsFocused = true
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
            let width = min(cardWidth - 44, max(CGFloat(count - 1) * 44, cardWidth * (count == 6 ? 0.88 : 0.42)))
            let left = (cardWidth - width) / 2
            let top: CGFloat = 120
            let height = proxy.size.height - top - 32
            let spacing = width / CGFloat(max(1, count - 1))
            let row = height / CGFloat(visibleFrets)
            let shape = ChordShape(exact: fingering)

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous).fill(paper)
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
                        .position(x: x, y: 16)
                        .accessibilityHidden(true)
                    marker(index, .open, width: spacing)
                        .position(x: x, y: 48)
                    marker(index, .muted, width: spacing)
                        .position(x: x, y: 92)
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
        tuning.indices.contains(index) ? tuning[index] : "String \(index + 1)"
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
        .accessibilityLabel("String \(index + 1), \(stringName(index)), \(state == .open ? "open" : "mute")")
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
        .accessibilityLabel("String \(index + 1), \(stringName(index)), fret \(fret)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    ContentView()
}
