import Foundation

/// Exact Web-derived private QA candidate; broader Music review remains pending.
struct ReviewedSnapshot: Decodable {
    struct Row: Decodable {
        let encoded: String
        let pitchClasses: [Int]
        let entries: [Association]
    }
    struct Association: Decodable {
        let label: String
        let slots: [String]
        let musicReviewedSlots: [String]
    }
    struct Fixture: Decodable {
        let instrument: String
        let encoded: String
        let expectedLabels: [String]
    }
    struct Source: Decodable {
        let repository: String
        let commit: String
        let priorReviewedBlob: String
    }
    struct Count: Decodable {
        let acceptedSlots: Int
        let acceptedDistinctLabels: Int
        let acceptedShapes: Int
        let acceptedDefaultLabels: Int
        let reviewedSlots: Int
    }
    let schema: String
    let source: Source
    let scope: [String]
    let tuning: [String: [String]]
    let count: Count
    let instruments: [String: [String: String]]
    let positions: [String: [String: [String: String]]]
    let rows: [Row]
    let fixtures: [Fixture]
}

struct ChordLibrary {
    static let pinnedBlob = "2907e1aae14b5690c37f712cbc71607392b560bc"
    static let numberedPositions = ["1st", "2nd", "3rd", "4th", "5th"]
    static let positionOrder = ["default"] + numberedPositions
    let version: String
    let sourceHash: String
    let positions: [String: [String: [String: String]]]
    let tuning: [String: [String]]
    private let reverse: [String: ExactFingeringIndex]

    static let unavailable = ChordLibrary(version: "unavailable", sourceHash: "", positions: [:], tuning: [:], reverse: [:])

    /// Caller checks exact Git blob digest; also validate the two source projections
    /// independently and keep default slots distinct from numbered positions.
    static func fromPinnedSnapshot(_ data: Data) -> ChordLibrary? {
        guard let snapshot = try? JSONDecoder().decode(ReviewedSnapshot.self, from: data),
              snapshot.schema == "tucuatro-canonical-cuatro-pitch-gated-v1",
              snapshot.source.repository == "tucuatro/tucuatro-chords",
              snapshot.source.commit == "7df3269212cf45f48e73acceb032cafc9ad237d6",
              snapshot.source.priorReviewedBlob == "056c6d0a964c5fa7749a01615a3565776b5ff173",
              snapshot.scope == ["cuatro"],
              snapshot.tuning["cuatro"] == ["A3", "D4", "F#4", "B3"],
              snapshot.instruments.keys.sorted() == ["cuatro"],
              snapshot.positions.keys.sorted() == ["cuatro"],
              snapshot.rows.count == 692, snapshot.fixtures.count == 13,
              snapshot.count.acceptedShapes == 692,
              snapshot.count.acceptedSlots == 1876,
              snapshot.count.acceptedDistinctLabels == 433,
              snapshot.count.acceptedDefaultLabels == 342,
              snapshot.count.reviewedSlots == 129 else { return nil }

        var forward: [String: [String: String]] = [:]
        var entries: [ExactFingeringIndex.Entry] = []
        var seenShapes = Set<ExactFingering>()
        var reviewedCount = 0
        for row in snapshot.rows {
            guard let shape = ExactFingering(encoded: row.encoded, stringCount: 4),
                  shape.encoded == row.encoded,
                  seenShapes.insert(shape).inserted, !row.entries.isEmpty else { return nil }
            let openPitches = [9, 2, 6, 11]
            let pitches = Set(shape.strings.enumerated().compactMap { index, state -> Int? in
                switch state {
                case .muted: return nil
                case .open: return openPitches[index]
                case .fret(let fret): return (openPitches[index] + fret % 12) % 12
                }
            })
            guard !pitches.isEmpty, pitches == Set(row.pitchClasses),
                  shape.strings.allSatisfy({ state in
                      if case .fret(let fret) = state { return fret <= 24 }
                      return true
                  }) else { return nil }
            for entry in row.entries {
                guard !entry.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                      !entry.slots.isEmpty, Set(entry.slots).count == entry.slots.count,
                      entry.slots.allSatisfy({ positionOrder.contains($0) }),
                      Set(entry.musicReviewedSlots).count == entry.musicReviewedSlots.count,
                      entry.musicReviewedSlots.allSatisfy({ entry.slots.contains($0) }) else { return nil }
                reviewedCount += entry.musicReviewedSlots.count
                for slot in entry.slots {
                    guard forward[entry.label]?[slot] == nil else { return nil }
                    forward[entry.label, default: [:]][slot] = shape.encoded
                    entries.append(.init(label: entry.label, position: slot, encoded: shape.encoded))
                }
            }
        }
        var projected: [String: [String: String]] = [:]
        for (label, encoded) in snapshot.instruments["cuatro"] ?? [:] {
            projected[label, default: [:]]["default"] = encoded
        }
        for (label, slots) in snapshot.positions["cuatro"] ?? [:] {
            guard !slots.isEmpty, slots.keys.allSatisfy({ numberedPositions.contains($0) }) else { return nil }
            for (slot, encoded) in slots { projected[label, default: [:]][slot] = encoded }
        }
        guard forward == projected, forward.count == 433,
              entries.count == 1876, reviewedCount == 129,
              forward.values.filter({ $0["default"] != nil }).count == 342,
              let index = ExactFingeringIndex(stringCount: 4, verifiedEntries: entries) else { return nil }
        let library = ChordLibrary(version: "canonical-qa", sourceHash: pinnedBlob,
                                   positions: ["cuatro": forward], tuning: ["cuatro": ["A3", "D4", "F#4", "B3"]], reverse: ["cuatro": index])
        for fixture in snapshot.fixtures {
            guard fixture.instrument == "cuatro",
                  let shape = ExactFingering(encoded: fixture.encoded, stringCount: 4),
                  Set(library.labels(instrument: fixture.instrument, fingering: shape)) == Set(fixture.expectedLabels) else { return nil }
        }
        return library
    }

    func shape(instrument: String, chord: String, position: String) -> ChordShape? {
        guard let encoded = positions[instrument]?[chord]?[position],
              let count = tuning[instrument]?.count,
              let exact = ExactFingering(encoded: encoded, stringCount: count) else { return nil }
        return ChordShape(exact: exact)
    }

    func labels(instrument: String, fingering: ExactFingering) -> [String] {
        Array(Set(reverse[instrument]?.matches(fingering).map(\.label) ?? [])).sorted()
    }

    func numberedSlots(instrument: String, chord: String) -> [String] {
        let slots = positions[instrument]?[chord] ?? [:]
        return Self.numberedPositions.filter { slots[$0] != nil }
    }

    /// A source-only grip may be searched, but never receives an invented position number.
    func preferredSlot(instrument: String, chord: String) -> String? {
        numberedSlots(instrument: instrument, chord: chord).first
            ?? (positions[instrument]?[chord]?["default"] == nil ? nil : "default")
    }
}

/// One editable diagram state shared by search, numbered positions and direct taps.
struct ChordBoardState {
    private(set) var chord = "D"
    private(set) var position = "1st"
    private(set) var edited: ExactFingering?
    private(set) var baseFret = 1
    private(set) var visibleFrets = 4

    func fingering(instrument: String, library: ChordLibrary) -> ExactFingering? {
        edited ?? library.shape(instrument: instrument, chord: chord, position: position)?.exact
    }

    @discardableResult
    mutating func load(_ name: String, position requested: String? = nil, instrument: String, library: ChordLibrary) -> Bool {
        guard let slot = requested ?? library.preferredSlot(instrument: instrument, chord: name),
              let shape = library.shape(instrument: instrument, chord: name, position: slot) else { return false }
        chord = name
        position = slot
        edited = nil
        baseFret = shape.baseFret
        visibleFrets = shape.visibleFrets
        return true
    }

    mutating func select(_ state: ExactFingering.State, string index: Int, instrument: String, library: ChordLibrary) {
        guard var current = fingering(instrument: instrument, library: library),
              current.strings.indices.contains(index) else { return }
        current.select(state, string: index)
        edited = current
    }

    mutating func clear(instrument: String, library: ChordLibrary) {
        guard let count = library.tuning[instrument]?.count,
              let open = ExactFingering(encoded: Array(repeating: "0", count: count).joined(separator: "."), stringCount: count) else { return }
        edited = open
        baseFret = 1
        visibleFrets = 4
    }

    mutating func moveWindow(_ direction: Int) {
        baseFret = min(max(1, 25 - visibleFrets), max(1, baseFret + direction * visibleFrets))
    }

    /// Reframe the selected grip without changing any string, alias or position.
    mutating func fitSelection(instrument: String, library: ChordLibrary) {
        guard let current = fingering(instrument: instrument, library: library) else { return }
        let shape = ChordShape(exact: current)
        visibleFrets = shape.visibleFrets
        baseFret = min(shape.baseFret, max(1, 25 - visibleFrets))
    }

    func matches(instrument: String, library: ChordLibrary) -> [String] {
        guard let current = fingering(instrument: instrument, library: library) else { return [] }
        return library.labels(instrument: instrument, fingering: current)
    }

    func primaryLabel(instrument: String, library: ChordLibrary) -> String? {
        let labels = matches(instrument: instrument, library: library)
        return labels.contains(chord) ? chord : labels.first
    }

    func numberedPosition(instrument: String, library: ChordLibrary) -> String? {
        guard let label = primaryLabel(instrument: instrument, library: library),
              let current = fingering(instrument: instrument, library: library) else { return nil }
        let matching = library.numberedSlots(instrument: instrument, chord: label).filter {
            library.shape(instrument: instrument, chord: label, position: $0)?.exact == current
        }
        return label == chord && matching.contains(position) ? position : matching.first
    }
}

struct ChordShape: Equatable {
    enum StringState: Equatable { case muted, fret(Int) }
    let exact: ExactFingering
    var strings: [StringState] {
        exact.strings.map {
            switch $0 {
            case .muted: return .muted
            case .open: return .fret(0)
            case .fret(let fret): return .fret(fret)
            }
        }
    }
    var pressedFrets: [Int] {
        strings.compactMap { if case .fret(let f) = $0, f > 0 { return f }; return nil }
    }
    var baseFret: Int {
        guard let low = pressedFrets.min(), let high = pressedFrets.max(), high > 4 else { return 1 }
        return low
    }
    var visibleFrets: Int { max(4, (pressedFrets.max() ?? 0) - baseFret + 1) }
    func displayFret(for fret: Int) -> Int { fret == 0 ? 0 : fret - baseFret + 1 }
    // Only depict an unambiguous full barre; otherwise show individual frets.
    var barreFret: Int? {
        guard let first = pressedFrets.first, pressedFrets.count == strings.count,
              pressedFrets.allSatisfy({ $0 == first }) else { return nil }
        return displayFret(for: first)
    }
}
