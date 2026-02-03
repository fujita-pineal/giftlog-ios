import Foundation
import SwiftUI

/// 贈り物データの永続化と管理を行うクラス
@MainActor
class GiftStore: ObservableObject {
    @Published var gifts: [Gift] = []
    @Published var searchText: String = ""
    @Published var selectedDirection: GiftDirection? = nil
    @Published var selectedEvent: GiftEvent? = nil
    
    private let saveKey = "GiftLogData"
    
    init() {
        loadGifts()
    }
    
    // MARK: - フィルタリング
    
    /// フィルタリングされた贈り物リスト
    var filteredGifts: [Gift] {
        var result = gifts
        
        // 検索テキストでフィルタ
        if !searchText.isEmpty {
            result = result.filter { gift in
                gift.name.localizedCaseInsensitiveContains(searchText) ||
                gift.personName.localizedCaseInsensitiveContains(searchText) ||
                gift.memo.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // 方向でフィルタ
        if let direction = selectedDirection {
            result = result.filter { $0.direction == direction }
        }
        
        // イベントでフィルタ
        if let event = selectedEvent {
            result = result.filter { $0.event == event }
        }
        
        // 日付の新しい順にソート
        return result.sorted { $0.date > $1.date }
    }
    
    /// ユニークな相手の名前リスト
    var uniquePersonNames: [String] {
        Array(Set(gifts.map { $0.personName })).sorted()
    }
    
    /// 特定の相手に関連する贈り物
    func gifts(for personName: String) -> [Gift] {
        gifts.filter { $0.personName == personName }.sorted { $0.date > $1.date }
    }
    
    // MARK: - CRUD操作
    
    /// 贈り物を追加
    func addGift(_ gift: Gift) {
        gifts.append(gift)
        saveGifts()
    }
    
    /// 贈り物を更新
    func updateGift(_ gift: Gift) {
        if let index = gifts.firstIndex(where: { $0.id == gift.id }) {
            var updatedGift = gift
            updatedGift.updatedAt = Date()
            gifts[index] = updatedGift
            saveGifts()
        }
    }
    
    /// 贈り物を削除
    func deleteGift(_ gift: Gift) {
        gifts.removeAll { $0.id == gift.id }
        saveGifts()
    }
    
    /// 複数の贈り物を削除
    func deleteGifts(at offsets: IndexSet) {
        let giftsToDelete = offsets.map { filteredGifts[$0] }
        for gift in giftsToDelete {
            gifts.removeAll { $0.id == gift.id }
        }
        saveGifts()
    }
    
    // MARK: - 永続化
    
    /// データを保存
    private func saveGifts() {
        do {
            let data = try JSONEncoder().encode(gifts)
            UserDefaults.standard.set(data, forKey: saveKey)
        } catch {
            print("Failed to save gifts: \(error)")
        }
    }
    
    /// データを読み込み
    private func loadGifts() {
        guard let data = UserDefaults.standard.data(forKey: saveKey) else {
            return
        }
        
        do {
            gifts = try JSONDecoder().decode([Gift].self, from: data)
        } catch {
            print("Failed to load gifts: \(error)")
        }
    }
    
    // MARK: - フィルタのリセット
    
    /// すべてのフィルタをリセット
    func resetFilters() {
        searchText = ""
        selectedDirection = nil
        selectedEvent = nil
    }
    
    /// フィルタが適用されているかどうか
    var hasActiveFilters: Bool {
        !searchText.isEmpty || selectedDirection != nil || selectedEvent != nil
    }
    
    // MARK: - 統計
    
    /// もらった贈り物の数
    var receivedCount: Int {
        gifts.filter { $0.direction == .received }.count
    }
    
    /// あげた贈り物の数
    var givenCount: Int {
        gifts.filter { $0.direction == .given }.count
    }
}
