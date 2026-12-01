import Foundation

@main struct ReviewedLibraryTests {
    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let library = ChordLibrary.fromPinnedSnapshot(data)!
        precondition(library.positions.keys.sorted() == ["cuatro"])
        let slots = library.positions["cuatro"]!
        precondition(slots.count == 433)
        precondition(slots.values.reduce(0) { $0 + $1.count } == 1876)
        for (name, positions) in slots {
            for (slot, _) in positions {
                let shape = library.shape(instrument: "cuatro", chord: name, position: slot)!
                precondition(library.labels(instrument: "cuatro", fingering: shape.exact).contains(name))
                var loaded = ChordBoardState()
                precondition(loaded.load(name, position: slot, instrument: "cuatro", library: library))
                precondition(loaded.fingering(instrument: "cuatro", library: library) == shape.exact)
                for fret in shape.pressedFrets {
                    precondition((loaded.baseFret..<(loaded.baseFret + loaded.visibleFrets)).contains(fret))
                    precondition(shape.baseFret + shape.displayFret(for: fret) - 1 == fret)
                    precondition((1...shape.visibleFrets).contains(shape.displayFret(for: fret)))
                }
            }
            precondition(!library.numberedSlots(instrument: "cuatro", chord: name).contains("default"))
        }
        for name in ["D#dim7", "F#dim7"] {
            precondition(library.shape(instrument: "cuatro", chord: name, position: "default")?.exact.encoded == "0.1.0.1")
            precondition(library.shape(instrument: "cuatro", chord: name, position: "1st")?.exact.encoded == "3.4.3.4")
            precondition(library.shape(instrument: "cuatro", chord: name, position: "3rd")?.exact.encoded == "0.1.0.1")
        }
        let b = library.shape(instrument: "cuatro", chord: "Bdim", position: "1st")!
        precondition(b.baseFret + b.displayFret(for: 5) - 1 == 5 && b.displayFret(for: 5) <= b.visibleFrets)
        precondition(library.shape(instrument: "cuatro", chord: "A", position: "5th")?.exact.encoded == "4.2.3.5")
        precondition(library.shape(instrument: "guitar", chord: "D", position: "1st") == nil)
        precondition(ChordLibrary.fromPinnedSnapshot(Data("{}".utf8)) == nil)

        var board = ChordBoardState()
        precondition(board.load("D", instrument: "cuatro", library: library))
        precondition(board.numberedPosition(instrument: "cuatro", library: library) == "1st")
        board.select(.fret(1), string: 3, instrument: "cuatro", library: library)
        precondition(board.primaryLabel(instrument: "cuatro", library: library) == "D7")
        board.clear(instrument: "cuatro", library: library)
        precondition(board.fingering(instrument: "cuatro", library: library)?.encoded == "0.0.0.0")
        board.select(.fret(2), string: 1, instrument: "cuatro", library: library)
        board.select(.fret(3), string: 2, instrument: "cuatro", library: library)
        board.select(.fret(2), string: 3, instrument: "cuatro", library: library)
        precondition(board.primaryLabel(instrument: "cuatro", library: library) == "A")
        precondition(board.numberedPosition(instrument: "cuatro", library: library) == "1st")
        precondition(board.load("A", position: "5th", instrument: "cuatro", library: library))
        precondition(board.numberedPosition(instrument: "cuatro", library: library) == "5th")
        precondition(board.load("A", instrument: "cuatro", library: library))
        precondition(board.fingering(instrument: "cuatro", library: library)?.encoded == "0.2.3.2")
        precondition(board.load("C#dim", instrument: "cuatro", library: library))
        precondition(board.fingering(instrument: "cuatro", library: library)?.encoded == "4.2.1.x")
        board.select(.open, string: 3, instrument: "cuatro", library: library)
        precondition(board.primaryLabel(instrument: "cuatro", library: library) == nil)
        precondition(board.numberedPosition(instrument: "cuatro", library: library) == nil)
        precondition(board.load("Am9", instrument: "cuatro", library: library))
        precondition(board.numberedPosition(instrument: "cuatro", library: library) == nil)
        precondition(board.load("Bdim", instrument: "cuatro", library: library))
        precondition(board.baseFret == 2 && board.visibleFrets == 4)
        for _ in 0..<20 { board.moveWindow(1) }
        precondition(board.baseFret + board.visibleFrets - 1 == 24)
        for _ in 0..<20 { board.moveWindow(-1) }
        precondition(board.baseFret == 1)
        board.fitSelection(instrument: "cuatro", library: library)
        precondition(board.baseFret == 2 && board.visibleFrets == 4)
        precondition(board.fingering(instrument: "cuatro", library: library) == b.exact)
        board.clear(instrument: "cuatro", library: library)
        for _ in 0..<20 { board.moveWindow(1) }
        board.select(.fret(24), string: 3, instrument: "cuatro", library: library)
        board.fitSelection(instrument: "cuatro", library: library)
        precondition(board.baseFret == 21 && board.visibleFrets == 4)
        precondition(board.fingering(instrument: "cuatro", library: library)?.encoded == "0.0.0.24")
        board.moveWindow(-1)
        board.fitSelection(instrument: "cuatro", library: library)
        precondition(board.baseFret == 21 && board.visibleFrets == 4)
        print("PASS: canonical 1876 round trips, real numbered positions, D/D7/A direct editing, aliases/mute, unknown, clear and fret navigation")
    }
}
