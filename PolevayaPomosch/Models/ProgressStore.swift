import Foundation
import Observation

@Observable
final class ProgressStore {
    private(set) var completedLessons: Set<String> = []
    private(set) var bookmarks: Set<String> = []
    private(set) var quizBestPercent: Int?
    private(set) var textScale: Double = 1.0

    private let fileURL: URL

    init() {
        let fileManager = FileManager.default
        let directory = (try? fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fileManager.temporaryDirectory
        fileURL = directory.appendingPathComponent("progress.json")
        load()
    }

    // MARK: - Чтение

    func isCompleted(_ lessonID: String) -> Bool {
        completedLessons.contains(lessonID)
    }

    func isBookmarked(_ lessonID: String) -> Bool {
        bookmarks.contains(lessonID)
    }

    func completedCount(in module: Module) -> Int {
        module.lessons.filter { completedLessons.contains($0.id) }.count
    }

    func fraction(in module: Module) -> Double {
        guard !module.lessons.isEmpty else { return 0 }
        return Double(completedCount(in: module)) / Double(module.lessons.count)
    }

    // MARK: - Изменение

    func setCompleted(_ lessonID: String, _ value: Bool) {
        if value {
            completedLessons.insert(lessonID)
        } else {
            completedLessons.remove(lessonID)
        }
        save()
    }

    func toggleBookmark(_ lessonID: String) {
        if bookmarks.contains(lessonID) {
            bookmarks.remove(lessonID)
        } else {
            bookmarks.insert(lessonID)
        }
        save()
    }

    func recordQuiz(percent: Int) {
        if quizBestPercent == nil || percent > (quizBestPercent ?? 0) {
            quizBestPercent = percent
            save()
        }
    }

    func setTextScale(_ value: Double) {
        guard value != textScale else { return }
        textScale = value
        save()
    }

    func reset() {
        completedLessons = []
        bookmarks = []
        quizBestPercent = nil
        save()
    }

    // MARK: - Хранение

    private struct Snapshot: Codable {
        var completed: [String]
        var bookmarks: [String]
        var quizBestPercent: Int?
        var textScale: Double
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            return
        }
        completedLessons = Set(snapshot.completed)
        bookmarks = Set(snapshot.bookmarks)
        quizBestPercent = snapshot.quizBestPercent
        textScale = snapshot.textScale
    }

    private func save() {
        let snapshot = Snapshot(
            completed: Array(completedLessons).sorted(),
            bookmarks: Array(bookmarks).sorted(),
            quizBestPercent: quizBestPercent,
            textScale: textScale
        )
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
