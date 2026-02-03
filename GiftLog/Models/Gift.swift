import Foundation
import SwiftUI

/// 贈り物の方向（もらった/あげた）
enum GiftDirection: String, Codable, CaseIterable {
    case received = "received"
    case given = "given"
    
    var displayName: String {
        switch self {
        case .received: return "もらった"
        case .given: return "あげた"
        }
    }
    
    var icon: String {
        switch self {
        case .received: return "arrow.down.circle.fill"
        case .given: return "arrow.up.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .received: return .blue
        case .given: return .orange
        }
    }
}

/// イベントの種類
enum GiftEvent: String, Codable, CaseIterable {
    case birthday = "birthday"
    case wedding = "wedding"
    case newYear = "newYear"
    case christmas = "christmas"
    case birth = "birth"
    case graduation = "graduation"
    case employment = "employment"
    case housewarming = "housewarming"
    case hospitalization = "hospitalization"
    case funeral = "funeral"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .birthday: return "誕生日"
        case .wedding: return "結婚祝い"
        case .newYear: return "お年玉・お歳暮"
        case .christmas: return "クリスマス"
        case .birth: return "出産祝い"
        case .graduation: return "卒業祝い"
        case .employment: return "就職祝い"
        case .housewarming: return "新築祝い"
        case .hospitalization: return "お見舞い"
        case .funeral: return "香典・お悔やみ"
        case .other: return "その他"
        }
    }
    
    var icon: String {
        switch self {
        case .birthday: return "birthday.cake"
        case .wedding: return "heart.fill"
        case .newYear: return "gift.fill"
        case .christmas: return "snowflake"
        case .birth: return "figure.and.child.holdinghands"
        case .graduation: return "graduationcap.fill"
        case .employment: return "briefcase.fill"
        case .housewarming: return "house.fill"
        case .hospitalization: return "cross.case.fill"
        case .funeral: return "leaf.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

/// 贈り物のデータモデル
struct Gift: Identifiable, Codable {
    var id: UUID
    var name: String
    var direction: GiftDirection
    var personName: String
    var date: Date
    var event: GiftEvent
    var memo: String
    var imageData: Data?
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        direction: GiftDirection,
        personName: String,
        date: Date,
        event: GiftEvent,
        memo: String = "",
        imageData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.direction = direction
        self.personName = personName
        self.date = date
        self.event = event
        self.memo = memo
        self.imageData = imageData
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    /// 画像をUIImageとして取得
    var image: UIImage? {
        guard let data = imageData else { return nil }
        return UIImage(data: data)
    }
    
    /// 日付を表示用にフォーマット
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    /// 年を取得
    var year: Int {
        Calendar.current.component(.year, from: date)
    }
}

// MARK: - サンプルデータ
extension Gift {
    static let sampleData: [Gift] = [
        Gift(
            name: "高級チョコレート詰め合わせ",
            direction: .received,
            personName: "田中さん",
            date: Calendar.current.date(byAdding: .day, value: -30, to: Date())!,
            event: .birthday,
            memo: "誕生日に頂いた。とても美味しかった！"
        ),
        Gift(
            name: "観葉植物",
            direction: .given,
            personName: "佐藤さん",
            date: Calendar.current.date(byAdding: .day, value: -60, to: Date())!,
            event: .housewarming,
            memo: "新居祝いとして贈った"
        ),
        Gift(
            name: "商品券 5,000円分",
            direction: .received,
            personName: "祖母",
            date: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
            event: .newYear,
            memo: "お年玉として"
        )
    ]
}
