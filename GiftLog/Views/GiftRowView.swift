import SwiftUI

struct GiftRowView: View {
    let gift: Gift
    
    var body: some View {
        HStack(spacing: 12) {
            // サムネイル画像
            thumbnailView
            
            // 情報
            VStack(alignment: .leading, spacing: 4) {
                // 品名
                Text(gift.name)
                    .font(.headline)
                    .lineLimit(1)
                
                // 相手と方向
                HStack(spacing: 6) {
                    Image(systemName: gift.direction.icon)
                        .font(.caption)
                        .foregroundColor(gift.direction.color)
                    
                    Text(gift.personName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("・")
                        .foregroundColor(.secondary)
                    
                    Text(gift.direction.displayName)
                        .font(.caption)
                        .foregroundColor(gift.direction.color)
                }
                
                // 日付とイベント
                HStack(spacing: 6) {
                    Text(gift.formattedDate)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("・")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 2) {
                        Image(systemName: gift.event.icon)
                            .font(.caption2)
                        Text(gift.event.displayName)
                            .font(.caption)
                    }
                    .foregroundColor(.purple)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - サムネイル
    
    private var thumbnailView: some View {
        Group {
            if let image = gift.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color(.systemGray5)
                    Image(systemName: "gift")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(width: 60, height: 60)
        .cornerRadius(8)
        .clipped()
    }
}

#Preview {
    List {
        GiftRowView(gift: Gift.sampleData[0])
        GiftRowView(gift: Gift.sampleData[1])
        GiftRowView(gift: Gift.sampleData[2])
    }
    .listStyle(.plain)
}
