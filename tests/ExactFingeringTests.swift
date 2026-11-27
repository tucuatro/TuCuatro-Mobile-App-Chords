import Foundation

@main struct ExactFingeringTests {
    static func main() {
        let fixtures: [ExactFingeringIndex.Entry] = [
            .init(label: "Bdim", position: "1st", encoded: "2.3.5.3"),
            .init(label: "C#dim", position: "1st", encoded: "4.2.1.x"),
            .init(label: "Dbdim", position: "1st", encoded: "4.2.1.X"),
            .init(label: "A", position: "5th", encoded: "4.2.3.5")
        ]
        let index = ExactFingeringIndex(stringCount: 4, verifiedEntries: fixtures)!
        for entry in fixtures {
            let shape = ExactFingering(encoded: entry.encoded, stringCount: 4)!
            precondition(index.matches(shape).contains { $0.label == entry.label && $0.position == entry.position })
        }
        var shape = ExactFingering(encoded: "4.2.1.X", stringCount: 4)!
        precondition(shape.encoded == "4.2.1.x")
        precondition(index.matches(shape).map(\.label) == ["C#dim", "Dbdim"])
        shape.select(.fret(5), string: 3)
        precondition(shape.encoded == "4.2.1.5" && index.matches(shape).isEmpty)
        shape.select(.fret(5), string: 3)
        precondition(shape.encoded == "4.2.1.0")
        shape.select(.muted, string: 3)
        precondition(index.matches(shape).count == 2)
        shape.select(.fret(2), string: 3)
        shape.select(.fret(7), string: 3)
        precondition(shape.encoded == "4.2.1.7")
        for invalid in ["0..2.3", "0.2.-1.3", "0.2.+1.3", "0.2.1", "0.2.1.3.4", "0.2.q.3", "0.2. 1.3"] {
            precondition(ExactFingering(encoded: invalid, stringCount: 4) == nil)
        }
        let six = ExactFingering(encoded: "x.0.2.2.2.0", stringCount: 6)!
        precondition(index.matches(six).isEmpty)
        precondition(ExactFingeringIndex(stringCount: 4, verifiedEntries: [.init(label: "bad", position: "1st", encoded: "0..2.3")]) == nil)
        print("PASS: exact round trips, aliases, fret 5, open/mute, replacement, unknown, strict parser and string counts")
    }
}
