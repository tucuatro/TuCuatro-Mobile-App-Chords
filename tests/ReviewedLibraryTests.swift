import Foundation

@main struct ReviewedLibraryTests {
    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let library = ChordLibrary.fromPinnedSnapshot(data)!
        precondition(library.positions.keys.sorted() == ["cuatro"])
        for (name, slots) in library.positions["cuatro"]! {
            for (slot, _) in slots {
                let shape = library.shape(instrument: "cuatro", chord: name, position: slot)!
                precondition(library.labels(instrument: "cuatro", fingering: shape.exact).contains(name))
            }
        }
        for name in ["D#dim7", "F#dim7"] {
            precondition(library.shape(instrument: "cuatro", chord: name, position: "default")?.exact.encoded == "0.1.0.1")
            precondition(library.shape(instrument: "cuatro", chord: name, position: "1st")?.exact.encoded == "3.4.3.4")
            precondition(library.shape(instrument: "cuatro", chord: name, position: "3rd")?.exact.encoded == "0.1.0.1")
        }
        let b = library.shape(instrument: "cuatro", chord: "Bdim", position: "1st")!
        precondition(b.baseFret + b.displayFret(for: 5) - 1 == 5 && b.displayFret(for: 5) <= b.visibleFrets)
        let a = ChordShape(exact: ExactFingering(encoded: "4.2.3.5", stringCount: 4)!)
        precondition(a.baseFret + a.displayFret(for: 5) - 1 == 5)
        precondition(library.shape(instrument: "cuatro", chord: "A", position: "1st") == nil)
        precondition(library.shape(instrument: "guitar", chord: "D", position: "1st") == nil)
        precondition(ChordLibrary.fromPinnedSnapshot(Data("{}".utf8)) == nil)
        print("PASS: pinned reviewed library round trips, default vs numbered slots, absolute fret 5, unavailable and invalid data")
    }
}
