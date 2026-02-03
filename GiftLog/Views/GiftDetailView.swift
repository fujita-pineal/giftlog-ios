import SwiftUI

struct GiftDetailView: View {
    @EnvironmentObject var store: GiftStore
    @Environment(\.dismiss) var dismiss
    
    let gift: Gift
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 画像
                imageSection
                
                // 基本情報
                infoSection
                
                // メモ
                if !gift.memo.isEmpty {
                    memoSection
                }
            }
            .padding()
        }
        .navigationTitle("詳細")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditSheet = true }) {
                        Label("編集", systemImage: "pencil")
                    }
                    
                    Button(role: .destructive, action: { showingDeleteAlert = true }) {
                        Label("削除", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddGiftView(editingGift: gift)
        }
        .alert("この記録を削除しますか？", isPresented: $showingDeleteAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("削除", role: .destructive) {
                store.deleteGift(gift)
                dismiss()
            }
        } message: {
            Text("この操作は取り消せません。")
        }
    }
    
    // MARK: - 画像セクション
    
    private var imageSection: some View {
        Group {
            if let image = gift.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(12)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray5))
                        .frame(height: 200)
                    
                    VStack(spacing: 8) {
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("写真なし")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    // MARK: - 情報セクション
    
    private var infoSection: some View {
        VStack(spacing: 16) {
            // 品名
            HStack {
                Text(gift.name)
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }
            
            Divider()
            
            // 方向
            infoRow(
                icon: gift.direction.icon,
                iconColor: gift.direction.color,
                title: "種類",
                value: gift.direction.displayName
            )
            
            Divider()
            
            // 相手
            infoRow(
                icon: "person.fill",
                iconColor: .primary,
                title: "相手",
                value: gift.personName
            )
            
            Divider()
            
            // 日付
            infoRow(
                icon: "calendar",
                iconColor: .primary,
                title: "日付",
                value: gift.formattedDate
            )
            
            Divider()
            
            // イベント
            infoRow(
                icon: gift.event.icon,
                iconColor: .purple,
                title: "イベント",
                value: gift.event.displayName
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func infoRow(icon: String, iconColor: Color, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 24)
            
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.medium)
        }
    }
    
    // MARK: - メモセクション
    
    private var memoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "note.text")
                    .foregroundColor(.secondary)
                Text("メモ")
                    .font(.headline)
            }
            
            Text(gift.memo)
                .font(.body)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    NavigationStack {
        GiftDetailView(gift: Gift.sampleData[0])
            .environmentObject(GiftStore())
    }
}
