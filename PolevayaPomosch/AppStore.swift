import Foundation
import Observation

@Observable
final class AppStore {
    let content: ContentStore
    let progress: ProgressStore
    let tourniquet: TourniquetStore

    init() {
        content = ContentStore()
        progress = ProgressStore()
        tourniquet = TourniquetStore()
    }
}
