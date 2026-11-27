import SwiftUI

struct ContentView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var store = ChordStore()

    @State private var instrument = "cuatro"
    @State private var chord = "D"
    @State private var position = "default"
    @State private var showingChordPicker = false
    @State private var inverse = false
    @State private var fingering = ExactFingering(encoded: "0.0.0.0", stringCount: 4)!
    @State private var fretWindow = 1
    @State private var inverseSeed: ExactFingering?

    @State private var instrumentHandoffProgress: CGFloat = 0
    @State private var instrumentHandoffVisible = false
    @State private var instrumentPresentationOpacity: Double = 1
    @State private var instrumentHandoffGeneration = 0

    private var availableChords: [String] {
        store.chords(for: instrument)
    }

    private var availablePositions: [String] {
        store.positions(for: instrument, chord: chord)
    }

    private var shape: ChordShape? {
        store.library.shape(instrument: instrument, chord: chord, position: position)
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

                    Picker("Lookup mode", selection: $inverse) {
                        Text("By name").tag(false)
                        Text("By fingering").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 16)
                    .disabled(store.instruments.isEmpty)

                    if store.instruments.isEmpty {
                        Text("Reviewed chord library unavailable")
                            .foregroundStyle(cream)
                            .padding(.vertical, 28)
                    } else if inverse {
                        inverseBoard
                            .padding(.top, 24)
                    } else {
                        chordSearch.padding(.top, 16)
                        chordIdentity.padding(.top, 28)
                        if let shape = shape {
                            ChordDiagram(shape: shape, position: position, accent: accent, instrument: instrument)
                                .frame(height: max(320, CGFloat(shape.visibleFrets) * 48 + 122))
                                .padding(.top, 24)
                        } else {
                            Text("This reviewed shape is unavailable.")
                                .foregroundStyle(warmGray)
                                .padding(.vertical, 20)
                        }
                        if !availablePositions.isEmpty {
                            positionSelector.padding(.top, 22)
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
        .onChange(of: inverse) { enabled in
            if enabled {
                let seed = shape?.exact ?? ExactFingering(encoded: "0.0.0.0", stringCount: 4)!
                if inverseSeed != seed {
                    fingering = seed
                    fretWindow = min(21, max(1, shape?.baseFret ?? 1))
                    inverseSeed = seed
                }
            }
        }
        .onChange(of: instrument) { _ in
            inverseSeed = nil
            fingering = ExactFingering(encoded: "0.0.0.0", stringCount: 4)!
            fretWindow = 1
            if let first = availableChords.first {
                chord = first
            }
            position = store.positions(for: instrument, chord: chord).first ?? "default"
            triggerInstrumentHandoff()
        }
        .onChange(of: chord) { _ in
            inverseSeed = nil
            position = availablePositions.first ?? "default"
        }
        .onChange(of: position) { _ in
            inverseSeed = nil
        }
        .sheet(isPresented: $showingChordPicker) {
            ChordPickerSheet(
                chords: availableChords,
                selection: $chord,
                accent: accent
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
        Menu {
            ForEach(store.instruments, id: \.self) { item in
                Button(displayName(for: item)) {
                    instrument = item
                }
            }
        } label: {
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

                Image(systemName: "chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(warmGray)
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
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
        .accessibilityValue(chord)
        .disabled(availableChords.isEmpty)
    }

    private var chordIdentity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(chord)
                .font(.system(size: 60, weight: .bold, design: .rounded))
                .tracking(-1.5)
                .foregroundStyle(cream)
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            Text(instrumentDisplayName)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(warmGray)
        }
    }

    private var positionSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("POSITIONS")
                .font(.system(size: 12, weight: .bold))
                .tracking(1)
                .foregroundStyle(warmGray)

            ScrollView(.horizontal, showsIndicators: false) {
              HStack(spacing: 8) {
                ForEach(availablePositions, id: \.self) { item in
                    Button {
                        position = item
                    } label: {
                        Text(item == "default" ? "Default" : item)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(position == item ? Color(red: 24 / 255, green: 22 / 255, blue: 19 / 255) : cream)
                            .padding(.horizontal, 14)
                            .frame(height: 42)
                            .background(position == item ? accent : surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item == "default" ? "Default fingering" : "Position \(item)")
                }
              }
            }
        }
    }

    private var inverseBoard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tap one fret per string. Tap it again to open; × mutes.")
                .font(.subheadline)
                .foregroundStyle(warmGray)
            HStack {
                Button("Lower frets") { fretWindow = max(1, fretWindow - 4) }
                    .frame(minHeight: 44)
                    .disabled(fretWindow == 1)
                Spacer()
                Text("Frets \(fretWindow)–\(fretWindow + 3)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(cream)
                Spacer()
                Button("Higher frets") { fretWindow = min(21, fretWindow + 4) }
                    .frame(minHeight: 44)
                    .disabled(fretWindow >= 21)
            }
            .font(.caption)
            .tint(accent)
            InteractiveFretboard(fingering: $fingering, baseFret: fretWindow,
                                 tuning: store.library.tuning[instrument] ?? [], accent: accent)
            let labels = store.library.labels(instrument: instrument, fingering: fingering)
            Text(labels.isEmpty ? "Custom shape / not found" : labels.joined(separator: " / "))
                .font(.title2.bold())
                .foregroundStyle(cream)
                .accessibilityLabel(labels.isEmpty ? "Custom shape, not found in reviewed library" : "Matching chords: " + labels.joined(separator: ", "))
            Text("Exact matches in the reviewed Cuatro subset only.")
                .font(.caption)
                .foregroundStyle(warmGray)
            Button("Clear fingering") {
                fingering = ExactFingering(encoded: "0.0.0.0", stringCount: 4)!
                fretWindow = 1
            }
            .frame(minHeight: 44)
            .tint(accent)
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
            return "Reviewed Cuatro subset • offline"
        case .failed:
            return "Reviewed library unavailable"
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

        let chords = store.chords(for: instrument)
        if !chords.contains(chord), let firstChord = chords.first {
            chord = firstChord
        }

        let positions = store.positions(for: instrument, chord: chord)
        if !positions.contains(position) {
            position = positions.first ?? "default"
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
    @Binding var selection: String
    let accent: Color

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
                        selection = chord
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

private struct ChordDiagram: View {
    let shape: ChordShape
    let position: String
    let accent: Color
    let instrument: String

    private var visibleFrets: Int { shape.visibleFrets }

    private var isSixString: Bool {
        shape.strings.count == 6
    }

    private var diagramWidthFactor: CGFloat {
        isSixString ? 0.88 : 0.42
    }

    var body: some View {
        GeometryReader { proxy in
            let cardWidth = proxy.size.width
            let diagramWidth = cardWidth * diagramWidthFactor
            let left = (cardWidth - diagramWidth) / 2
            let top: CGFloat = 70
            let bottom: CGFloat = 52
            let width = diagramWidth
            let height = max(proxy.size.height - top - bottom, 1)
            let stringCount = max(shape.strings.count, 2)
            let stringSpacing = width / CGFloat(stringCount - 1)
            let fretSpacing = height / CGFloat(visibleFrets)

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color(red: 245 / 255, green: 241 / 255, blue: 232 / 255))

                HStack {
                    Text("POSITION \(positionNumber)")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(Color(red: 111 / 255, green: 102 / 255, blue: 93 / 255))

                    Spacer()
                }
                .padding(.horizontal, 22)
                .position(x: cardWidth / 2, y: 34)

                ForEach(0..<stringCount, id: \.self) { index in
                    Path { path in
                        let x = left + CGFloat(index) * stringSpacing
                        path.move(to: CGPoint(x: x, y: top))
                        path.addLine(to: CGPoint(x: x, y: top + height))
                    }
                    .stroke(Color(red: 42 / 255, green: 39 / 255, blue: 35 / 255), lineWidth: 2)
                }

                ForEach(0...visibleFrets, id: \.self) { fret in
                    Path { path in
                        let y = top + CGFloat(fret) * fretSpacing
                        path.move(to: CGPoint(x: left, y: y))
                        path.addLine(to: CGPoint(x: left + width, y: y))
                    }
                    .stroke(
                        Color(red: 83 / 255, green: 77 / 255, blue: 70 / 255),
                        lineWidth: fret == 0 && shape.baseFret == 1 ? 5 : 1
                    )
                }

                if shape.baseFret > 1 {
                    Text("\(shape.baseFret)fr")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(red: 111 / 255, green: 102 / 255, blue: 93 / 255))
                        .position(
                            x: max(left - 24, 16),
                            y: top + fretSpacing / 2
                        )
                }

                if let barreFret = shape.barreFret {
                    Capsule()
                        .fill(accent)
                        .frame(width: width + 6, height: 12)
                        .position(
                            x: left + width / 2,
                            y: top + (CGFloat(barreFret) - 0.5) * fretSpacing
                        )
                }

                ForEach(Array(shape.strings.enumerated()), id: \.offset) { index, state in
                    let x = left + CGFloat(index) * stringSpacing

                    switch state {
                    case .muted:
                        Text("×")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color(red: 42 / 255, green: 39 / 255, blue: 35 / 255))
                            .position(x: x, y: top - 22)

                    case .fret(0):
                        Circle()
                            .stroke(Color(red: 42 / 255, green: 39 / 255, blue: 35 / 255), lineWidth: 2)
                            .frame(width: 13, height: 13)
                            .position(x: x, y: top - 22)

                    case let .fret(fret):
                        let displayed = shape.displayFret(for: fret)
                        if shape.barreFret != displayed {
                            Circle()
                                .fill(accent)
                                .frame(width: 28, height: 28)
                                .position(
                                    x: x,
                                    y: top + (CGFloat(displayed) - 0.5) * fretSpacing
                                )
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chord diagram, " + shape.exact.encoded)
    }

    private var positionNumber: String {
        switch position {
        case "1st": return "1"
        case "2nd": return "2"
        case "3rd": return "3"
        case "4th": return "4"
        case "5th": return "5"
        default: return position
        }
    }
}

#Preview {
    ContentView()
}
