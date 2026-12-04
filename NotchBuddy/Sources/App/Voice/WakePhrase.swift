import Foundation

// MARK: - WakePhrase
// Pure functions — no Speech or AVFoundation dependencies.
// Compiled into both the app and standalone test scripts.

enum WakePhrase {

    // MARK: - Public API

    struct SplitResult {
        let matched: Bool
        /// Words after the LAST wake phrase occurrence, extracted from the **original** transcript
        /// (original casing, apostrophes, hyphens, accents preserved).
        /// Leading punctuation on the first word is stripped.
        let command: String
    }

    /// Scans `raw` for a wake phrase at a word boundary (anywhere in the transcript,
    /// not just the start). Returns the text following the **last** occurrence as the command,
    /// preserving the original casing and punctuation of the command portion.
    ///
    /// Accepted patterns (case-insensitive, after phonetic normalisation):
    /// - "oye jesly" and variants: "oye jesse", "oye jess", "oye jessica", "oye jessie", "oye jesli", "oye yesly", "oye leslie", "oye lesly", "oye jessy", "oye coco" …
    /// - "hey jesly" / "hey jesse" / "hey leslie" / "hey lesly"
    /// - "ok jesly" (cubre "ok coucou", que respondía antes de la sesión 25)
    ///
    /// Word-boundary search means "oye jesly, pon música" matches and returns "pon música".
    /// Standalone "jesly" never matches (no preceding "oye"/"hey").
    static func split(_ raw: String) -> SplitResult {
        // Split original into whitespace-separated tokens (punctuation stays attached to words)
        let originalWords = raw.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        guard !originalWords.isEmpty else { return SplitResult(matched: false, command: "") }

        // Normalise each word independently for wake-phrase matching only
        let normWords = originalWords.map(normWord)

        // Wake phrase patterns (normalised).
        // Wake phrase patterns (normalised). Sesión 25: «Oye JESLY»
        // con sus variantes (las mismas del detector Vosk).
        let patterns: [[String]] = [
            ["oye", "jesly"],
            ["oye", "jesse"],
            ["oye", "jess"],
            ["oye", "jessica"],
            ["oye", "jessie"],
            ["oye", "jesli"],
            ["oye", "yesly"],
            ["oye", "leslie"],
            ["oye", "lesly"],
            ["oye", "lesley"],
            ["oye", "lesli"],
            ["oye", "leslee"],
            ["hey", "jesly"],
            ["hey", "jesse"],
            ["hey", "leslie"],
            ["hey", "lesly"],
            ["hey", "lesley"],
            ["hey", "lesli"],
            ["hey", "leslee"],
            ["ok", "jesly"],
        ]

        // Find LAST occurrence of any pattern
        var lastMatchEnd: Int? = nil   // word index immediately after the matched pattern

        for pattern in patterns {
            guard normWords.count >= pattern.count else { continue }
            var i = 0
            while i <= normWords.count - pattern.count {
                if Array(normWords[i ..< i + pattern.count]) == pattern {
                    let end = i + pattern.count
                    if lastMatchEnd == nil || end > lastMatchEnd! { lastMatchEnd = end }
                    i = end   // resume search after this match
                } else {
                    i += 1
                }
            }
        }

        guard let end = lastMatchEnd else { return SplitResult(matched: false, command: "") }

        let tail = Array(originalWords[end...])
        guard !tail.isEmpty else { return SplitResult(matched: true, command: "") }

        // Strip leading punctuation from the first command word
        var first = tail[0]
        while let c = first.first, !c.isLetter && !c.isNumber { first = String(first.dropFirst()) }

        let parts = ([first] + Array(tail.dropFirst())).filter { !$0.isEmpty }
        return SplitResult(matched: true, command: parts.joined(separator: " "))
    }

    /// Normalise a string for cancel-phrase comparison: lowercase + strip punctuation.
    static func normalise(_ s: String) -> String {
        s.lowercased()
         .components(separatedBy: .punctuationCharacters)
         .joined()
         .trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Private

    /// Normalise a single word token for wake-phrase matching.
    /// Comparación por PALABRA EXACTA (diccionario), nunca por
    /// subcadena: el `replacingOccurrences` anterior convertía
    /// «jessy» en «jeslyy» y «jessi» en «jeslyi», que no casan con
    /// ningún patrón y la llamada se perdía en silencio (log
    /// 2026-12-04 18:14-18:15: VAD y spotter sanos, 2 palabras por
    /// llamada, ningún wake). Sesión 25 fix 2026-12-04: JC lo
    /// pronuncia «Leslie» y además llama a la app «Coco» («OK
    /// Coucou» respondía antes) — «coco»/«coucou» y sus variantes
    /// fonéticas también se normalizan a «jesly», y «ok» vale como
    /// introductor igual que «oye»/«hey».
    private static func normWord(_ w: String) -> String {
        let t = normalise(w)
        switch t {
        case "jessica", "jessie", "jesse", "jesli", "yesly",
             "leslie", "lesley", "leslee", "lesli", "lesly",
             "jess", "jessy", "jessi",
             "coco", "coucou", "cuckoo", "kuku", "kucou", "koukou":
            return "jesly"
        default:
            return t
        }
    }
}
