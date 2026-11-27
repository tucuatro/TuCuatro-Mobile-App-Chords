import Combine
import CryptoKit
import Foundation

@MainActor
final class ChordStore: ObservableObject {
    enum SyncState: Equatable { case idle, checking, current, updated, offline, failed(String) }
    @Published private(set) var library: ChordLibrary
    @Published private(set) var syncState: SyncState

    init() {
        // Never read legacy cache or the unreviewed public manifest in this scoped build.
        // Git's blob identifier covers the exact bytes and length; not an authentication scheme.
        if let url = Bundle.main.url(forResource: "chords-bundled", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           Self.gitBlobHash(data) == ChordLibrary.pinnedBlob,
           let candidate = ChordLibrary.fromPinnedSnapshot(data) {
            library = candidate
            syncState = .offline
        } else {
            library = .unavailable
            syncState = .failed("Reviewed offline library unavailable")
        }
    }

    private static func gitBlobHash(_ data: Data) -> String {
        var bytes = Data("blob \(data.count)\0".utf8)
        bytes.append(data)
        return Insecure.SHA1.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
    }

    var instruments: [String] { library.positions.keys.sorted() }

    func chords(for instrument: String) -> [String] {
        library.positions[instrument]?.keys.sorted { $0.localizedStandardCompare($1) == .orderedAscending } ?? []
    }

    func positions(for instrument: String, chord: String) -> [String] {
        let slots = library.positions[instrument]?[chord] ?? [:]
        return ChordLibrary.positionOrder.filter { slots[$0] != nil }
    }

    func refresh() async {
        // Offline candidate intentionally has no authorized remote-update trust contract yet.
        syncState = instruments.isEmpty ? .failed("Reviewed offline library unavailable") : .offline
    }
}
