import Foundation

/// An absolute fingering. No pitch inference or catalog trust is implied.
struct ExactFingering: Hashable {
    enum State: Hashable {
        case open, muted, fret(Int)
    }

    private(set) var strings: [State]

    init?(encoded: String, stringCount: Int) {
        guard stringCount == 4 || stringCount == 6 else { return nil }
        let tokens = encoded.split(separator: ".", omittingEmptySubsequences: false)
        guard tokens.count == stringCount else { return nil }
        var states: [State] = []
        for token in tokens {
            if token.lowercased() == "x" { states.append(.muted); continue }
            guard !token.isEmpty, token.utf8.allSatisfy({ (48...57).contains($0) }),
                  let value = Int(token) else { return nil }
            states.append(value == 0 ? .open : .fret(value))
        }
        strings = states
    }

    var encoded: String {
        strings.map { state in
            switch state {
            case .open: return "0"
            case .muted: return "x"
            case .fret(let number): return String(number)
            }
        }.joined(separator: ".")
    }

    /// Retapping a pressed fret clears it to open; mute is explicit.
    mutating func select(_ state: State, string index: Int) {
        guard strings.indices.contains(index) else { return }
        if case .fret(let number) = state {
            guard number > 0 else { return }
            strings[index] = strings[index] == state ? .open : state
        } else {
            strings[index] = state
        }
    }
}

/// Construct only from a separately verified instrument-scoped catalog.
struct ExactFingeringIndex {
    struct Entry: Hashable {
        let label: String
        let position: String
        let encoded: String
    }

    private let byShape: [ExactFingering: Set<Entry>]
    private let stringCount: Int

    init?(stringCount: Int, verifiedEntries: [Entry]) {
        guard stringCount == 4 || stringCount == 6 else { return nil }
        var index: [ExactFingering: Set<Entry>] = [:]
        for entry in verifiedEntries {
            guard !entry.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !entry.position.isEmpty,
                  let shape = ExactFingering(encoded: entry.encoded, stringCount: stringCount) else { return nil }
            index[shape, default: []].insert(Entry(label: entry.label, position: entry.position, encoded: shape.encoded))
        }
        byShape = index
        self.stringCount = stringCount
    }

    func matches(_ shape: ExactFingering) -> [Entry] {
        guard shape.strings.count == stringCount else { return [] }
        return (byShape[shape] ?? []).sorted {
            if $0.label != $1.label { return $0.label < $1.label }
            return $0.position < $1.position
        }
    }
}
