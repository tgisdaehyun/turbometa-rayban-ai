import XCTest
@testable import MeetingCore

final class MeetingLanguageTests: XCTestCase {
    func testOldMeetingAndTransferDecodeWithoutLanguage() throws {
        let meeting = Meeting(title: "기존 회의")
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(meeting)) as? [String: Any])
        object.removeValue(forKey: "sourceLanguage")
        let old = try JSONDecoder().decode(Meeting.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(old.sourceLanguage)
        XCTAssertEqual(old.language, .mandarin)
        var transfer = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(TransferMeeting(meeting))) as? [String: Any])
        transfer.removeValue(forKey: "sourceLanguage")
        XCTAssertNil(try JSONDecoder().decode(TransferMeeting.self, from: JSONSerialization.data(withJSONObject: transfer)).sourceLanguage)
    }

    func testLanguageSurvivesSaveAndUploadAndExport() throws {
        for language in MeetingLanguage.allCases {
            let original = Meeting(title: "Montréal 회의", language: language)
            let saved = try JSONDecoder().decode(Meeting.self, from: JSONEncoder().encode(original))
            XCTAssertEqual(saved.language, language)
            let upload = try JSONDecoder().decode(TransferMeeting.self, from: JSONEncoder().encode(TransferMeeting(saved)))
            XCTAssertEqual(upload.sourceLanguage, language.rawValue)
            XCTAssertTrue(saved.markdown.contains(language.title))
        }
    }

    func testQuebecPromptAndAutomaticModeDoNotAssumeMandarin() throws {
        func instruction(_ language: MeetingLanguage) throws -> String {
            let request = try GeminiClient.request(audio: WAV.header(byteCount: 0), duration: 5, model: "test-model", key: "test-key", glossary: "", language: language)
            let body = try XCTUnwrap(JSONSerialization.jsonObject(with: request.httpBody!) as? [String: Any])
            let system = try XCTUnwrap(body["systemInstruction"] as? [String: Any])
            let parts = try XCTUnwrap(system["parts"] as? [[String: String]])
            return try XCTUnwrap(parts.first?["text"])
        }
        let french = try instruction(.quebecFrench)
        XCTAssertTrue(french.contains("Quebec French"))
        XCTAssertTrue(french.contains("English code-switching"))
        XCTAssertFalse(french.contains("Mandarin"))
        XCTAssertTrue(french.contains("Silence, noise-only"))
        XCTAssertTrue(try instruction(.automatic).contains("without assuming a primary language"))
        XCTAssertTrue(try instruction(.mandarin).contains("expected meeting language is Mandarin"))
    }

    func testFrenchAccentsAndEnglishArePreserved() throws {
        let data = Data(#"{"segments":[{"start":0,"end":4,"speaker":"화자 A","original":"Ça marche pas, le firmware est déjà à jour.","korean":"작동하지 않아요. 펌웨어는 이미 최신이에요."}]}"#.utf8)
        let result = try TranscriptDecoder.decode(data, duration: 5)
        XCTAssertEqual(result.first?.original, "Ça marche pas, le firmware est déjà à jour.")
        XCTAssertEqual(result.first?.korean, "작동하지 않아요. 펌웨어는 이미 최신이에요.")
    }
}
