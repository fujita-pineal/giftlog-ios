import SwiftUI

struct GiftListView: View {
    @EnvironmentObject var store: GiftStore
    @State private var showingAddGift = false
    @State private var showingFilters = false
    
    var body: some View {
        NavigationStack {
            Group {
                if store.gifts.isEmpty {
                    emptyStateView
                } else {
                    giftListContent
                }
            }
            .navigationTitle("ギフトログ")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !store.gifts.isEmpty {
                        filterButton
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    addButton
                }
            }
            .sheet(isPresented: $showingAddGift) {
                AddGiftView()
            }
            .sheet(isPresented: $showingFilters) {
                FilterView()
            }
        }
    }
    
    // MARK: - 空の状態
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "gift")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            Text("まだ記録がありません")
                .font(.title2)
                .fontWeight(.medium)
            
            Text("右上の＋ボタンから\n贈り物を記録しましょう")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showingAddGift = true }) {
                Label("最初の記録を追加", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.top, 10)
        }
        .padding()
    }
    
    // MARK: - リスト表示
    
    private var giftListContent: some View {
        VStack(spacing: 0) {
            // 統計バー
            statisticsBar
            
            // 検索バー
            searchBar
            
            // フィルタ表示
            if store.hasActiveFilters {
                activeFiltersView
            }
            
            // リスト
            List {
                ForEach(store.filteredGifts) { gift in
                    NavigationLink(destination: GiftDetailView(gift: gift)) {
                        GiftRowView(gift: gift)
                    }
                }
                .onDelete(perform: store.deleteGifts)
            }
            .listStyle(.plain)
        }
    }
    
    // MARK: - 統計バー
    
    private var statisticsBar: some View {
        HStack(spacing: 20) {
            HStack(spacing: 6) {
                Image(systemName: "arrow.down.circle.fill")
                    .foregroundColor(.blue)
                Text("もらった: \(store.receivedCount)")
                    .font(.subheadline)
            }
            
            HStack(spacing: 6) {
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(.orange)
                Text("あげた: \(store.givenCount)")
                    .font(.subheadline)
            }
            
            Spacer()
            
            Text("計 \(store.gifts.count)件")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - 検索バー
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("品名・相手・メモで検索", text: $store.searchText)
                .textFieldStyle(.plain)
            
            if !store.searchText.isEmpty {
                Button(action: { store.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    // MARK: - アクティブフィルタ表示
    
    private var activeFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let direction = store.selectedDirection {
                    filterChip(
                        text: direction.displayName,
                        color: direction.color
                    ) {
                        store.selectedDirection = nil
                    }
                }
                
                if let event = store.selectedEvent {
                    filterChip(
                        text: event.displayName,
                        color: .purple
                    ) {
                        store.selectedEvent = nil
                    }
                }
                
                Button("すべてクリア") {
                    store.resetFilters()
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
    
    private func filterChip(text: String, color: Color, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.caption)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.15))
        .foregroundColor(color)
        .cornerRadius(20)
    }
    
    // MARK: - ボタン
    
    private var filterButton: some View {
        Button(action: { showingFilters = true }) {
            Image(systemName: store.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
        }
    }
    
    private var addButton: some View {
        Button(action: { showingAddGift = true }) {
            Image(systemName: "plus")
        }
    }
}

// MARK: - フィルタービュー

struct FilterView: View {
    @EnvironmentObject var store: GiftStore
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("方向") {
                    ForEach(GiftDirection.allCases, id: \.self) { direction in
                        Button(action: {
                            if store.selectedDirection == direction {
                                store.selectedDirection = nil
                            } else {
                                store.selectedDirection = direction
                            }
                        }) {
                            HStack {
                                Image(systemName: direction.icon)
                                    .foregroundColor(direction.color)
                                Text(direction.displayName)
                                    .foregroundColor(.primary)
                                Spacer()
                                if store.selectedDirection == direction {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }
                
                Section("イベント") {
                    ForEach(GiftEvent.allCases, id: \.self) { event in
                        Button(action: {
                            if store.selectedEvent == event {
                                store.selectedEvent = nil
                            } else {
                                store.selectedEvent = event
                            }
                        }) {
                            HStack {
                                Image(systemName: event.icon)
                                    .foregroundColor(.purple)
                                Text(event.displayName)
                                    .foregroundColor(.primary)
                                Spacer()
                                if store.selectedEvent == event {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                }
                
                if store.hasActiveFilters {
                    Section {
                        Button("フィルタをリセット", role: .destructive) {
                            store.resetFilters()
                        }
                    }
                }
            }
            .navigationTitle("絞り込み")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    GiftListView()
        .environmentObject(GiftStore())
}
