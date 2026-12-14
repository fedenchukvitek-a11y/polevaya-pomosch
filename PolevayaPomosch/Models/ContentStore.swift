import Foundation
import Observation

@Observable
final class ContentStore {
    private(set) var modules: [Module] = []
    private(set) var quiz: [QuizQuestion] = []
    private(set) var loadError: String?

    init(bundle: Bundle = .main) {
        load(bundle: bundle)
    }

    var allLessons: [Lesson] {
        modules.flatMap(\.lessons)
    }

    var totalLessons: Int {
        allLessons.count
    }

    var totalMinutes: Int {
        modules.reduce(0) { $0 + $1.totalMinutes }
    }

    func module(forLesson lessonID: String) -> Module? {
        modules.first { module in
            module.lessons.contains { $0.id == lessonID }
        }
    }

    func lesson(withID id: String) -> Lesson? {
        allLessons.first { $0.id == id }
    }

    private func load(bundle: Bundle) {
        guard let url = bundle.url(forResource: "content", withExtension: "json") else {
            loadError = "В ресурсах приложения не найден файл content.json."
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(ContentBundle.self, from: data)
            modules = decoded.modules
            quiz = decoded.quiz
        } catch {
            loadError = "Не удалось прочитать content.json: \(error.localizedDescription)"
        }
    }
}
