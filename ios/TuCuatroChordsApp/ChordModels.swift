import Foundation

/// The only library admitted to this private, bounded feature build.
struct ReviewedSnapshot: Decodable {
    struct Row: Decodable {
        let encoded: String
        let pitchClasses: [Int]
        let entries: [Association]
    }
    struct Association: Decodable {
        let label: String
        let position: String
        let sourcePositions: [String]
        let sourceDefault: Bool
    }
    struct Fixture: Decodable {
        let instrument: String
        let encoded: String
        let expectedLabels: [String]
    }
    let schema: String
    let instrumentScope: [String]
    let tuning: [String: [String]]
    let rows: [Row]
    let fixtures: [Fixture]
}

struct ChordLibrary {
    static let pinnedBlob = "056c6d0a964c5fa7749a01615a3565776b5ff173"
    static let positionOrder = ["default", "1st", "2nd", "3rd", "4th", "5th"]
    let version: String
    let sourceHash: String
    let positions: [String: [String: [String: String]]]
    let tuning: [String: [String]]
    private let reverse: [String: ExactFingeringIndex]

    static let unavailable = ChordLibrary(version: "unavailable", sourceHash: "", positions: [:], tuning: [:], reverse: [:])

    /// Caller checks the exact Git blob digest before decoding bytes.
    /// Validate structure, provenance and all supplied fixture label sets.
    static func fromPinnedSnapshot(_ data: Data) -> ChordLibrary? {
        guard let snapshot = try? JSONDecoder().decode(ReviewedSnapshot.self, from: data),
              snapshot.schema == "tucuatro-reviewed-exact-shapes-v1",
              snapshot.instrumentScope == ["cuatro"],
              snapshot.tuning["cuatro"] == ["A3", "D4", "F#4", "B3"],
              snapshot.rows.count == 24, snapshot.fixtures.count == 10 else { return nil }
        var forward: [String: [String: String]] = [:]
        var entries: [ExactFingeringIndex.Entry] = []
        var seenShapes = Set<ExactFingering>()
        var associationCount = 0
        for row in snapshot.rows {
            guard let shape = ExactFingering(encoded: row.encoded, stringCount: 4),
                  seenShapes.insert(shape).inserted, !row.entries.isEmpty else { return nil }
            let openPitches = [9, 2, 6, 11]
            let pitches = Set(shape.strings.enumerated().compactMap { index, state -> Int? in
                switch state {
                case .muted: return nil
                case .open: return openPitches[index]
                case .fret(let fret): return (openPitches[index] + fret % 12) % 12
                }
            })
            guard !pitches.isEmpty, pitches == Set(row.pitchClasses) else { return nil }
            for entry in row.entries {
                associationCount += 1
                guard !entry.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                      entry.sourcePositions.contains(entry.position),
                      entry.sourcePositions.allSatisfy({ positionOrder.dropFirst().contains($0) }) else { return nil }
                let slots = (entry.sourceDefault ? ["default"] : []) + entry.sourcePositions
                guard !slots.isEmpty else { return nil }
                for slot in slots {
                    if let previous = forward[entry.label]?[slot], previous != shape.encoded { return nil }
                    forward[entry.label, default: [:]][slot] = shape.encoded
                    entries.append(.init(label: entry.label, position: slot, encoded: shape.encoded))
                }
            }
        }
        guard associationCount == 70,
              let index = ExactFingeringIndex(stringCount: 4, verifiedEntries: entries) else { return nil }
        let library = ChordLibrary(version: "reviewed-24", sourceHash: pinnedBlob,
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
