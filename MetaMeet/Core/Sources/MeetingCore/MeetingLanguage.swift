import Foundation

public enum MeetingLanguage: String, CaseIterable, Codable, Sendable {
    case mandarin = "zh"
    case quebecFrench = "fr-CA"
    case automatic = "auto"

    public static func resolve(_ value: String?) -> Self { Self(rawValue: value ?? "") ?? .mandarin }
    public var title: String {
        switch self {
        case .mandarin: return "중국어"
        case .quebecFrench: return "퀘벡 프랑스어"
        case .automatic: return "자동 감지"
        }
    }
    public var transcriptionInstruction: String {
        switch self {
        case .mandarin:
            return "The expected meeting language is Mandarin Chinese. Retain other languages, including Korean and English, when actually spoken."
        case .quebecFrench:
            return "The expected meeting language is Quebec French (Canadian French, fr-CA). Recognize Quebec pronunciation, colloquial contractions and regional vocabulary. Preserve the spoken wording rather than rewriting it into metropolitan French. Retain English code-switching and technical identifiers as spoken. Translate Quebec expressions by their meaning in context into natural Korean, without inventing missing context. Do not assume an English word is French solely because French is expected."
        case .automatic:
            return "Identify the language from audible speech without assuming a primary language. Preserve language switches, including French, English, Mandarin Chinese and Korean."
        }
    }
}
