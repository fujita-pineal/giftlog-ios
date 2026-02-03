import SwiftUI
import PhotosUI

struct AddGiftView: View {
    @EnvironmentObject var store: GiftStore
    @Environment(\.dismiss) var dismiss
    
    // 編集モードの場合
    var editingGift: Gift?
    
    // フォームの状態
    @State private var name: String = ""
    @State private var direction: GiftDirection = .received
    @State private var personName: String = ""
    @State private var date: Date = Date()
    @State private var event: GiftEvent = .birthday
    @State private var memo: String = ""
    @State private var selectedImage: UIImage?
    
    // UI状態
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingImageSourceActionSheet = false
    @State private var showingPersonSuggestions = false
    
    private var isEditing: Bool {
        editingGift != nil
    }
    
    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !personName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // 写真セクション
                photoSection
                
                // 基本情報セクション
                basicInfoSection
                
                // 相手セクション
                personSection
                
                // 日付・イベントセクション
                dateEventSection
                
                // メモセクション
                memoSection
            }
            .navigationTitle(isEditing ? "記録を編集" : "新しい記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "保存" : "追加") {
                        saveGift()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
            }
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: .photoLibrary)
            }
            .sheet(isPresented: $showingCamera) {
                ImagePicker(image: $selectedImage, sourceType: .camera)
            }
            .confirmationDialog("写真を選択", isPresented: $showingImageSourceActionSheet) {
                Button("カメラで撮影") {
                    showingCamera = true
                }
                Button("フォトライブラリから選択") {
                    showingImagePicker = true
                }
                if selectedImage != nil {
                    Button("写真を削除", role: .destructive) {
                        selectedImage = nil
                    }
                }
                Button("キャンセル", role: .cancel) { }
            }
            .onAppear {
                if let gift = editingGift {
                    loadGiftData(gift)
                }
            }
        }
    }
    
    // MARK: - 写真セクション
    
    private var photoSection: some View {
        Section {
            Button(action: { showingImageSourceActionSheet = true }) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .cornerRadius(8)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("写真を追加")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("タップして撮影または選択")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
            .buttonStyle(.plain)
        } header: {
            Text("写真")
        }
    }
    
    // MARK: - 基本情報セクション
    
    private var basicInfoSection: some View {
        Section {
            TextField("品名（必須）", text: $name)
            
            Picker("種類", selection: $direction) {
                ForEach(GiftDirection.allCases, id: \.self) { dir in
                    HStack {
                        Image(systemName: dir.icon)
                            .foregroundColor(dir.color)
                        Text(dir.displayName)
                    }
                    .tag(dir)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("基本情報")
        }
    }
    
    // MARK: - 相手セクション
    
    private var personSection: some View {
        Section {
            TextField("相手の名前（必須）", text: $personName)
                .autocorrectionDisabled()
            
            // 過去に入力した相手の候補
            if !store.uniquePersonNames.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(store.uniquePersonNames.filter { name in
                            personName.isEmpty || name.localizedCaseInsensitiveContains(personName)
                        }.prefix(5), id: \.self) { name in
                            Button(action: { personName = name }) {
                                Text(name)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color(.systemGray5))
                                    .cornerRadius(16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        } header: {
            Text("相手")
        } footer: {
            if !store.uniquePersonNames.isEmpty {
                Text("過去に記録した相手から選択できます")
            }
        }
    }
    
    // MARK: - 日付・イベントセクション
    
    private var dateEventSection: some View {
        Section {
            DatePicker("日付", selection: $date, displayedComponents: .date)
                .environment(\.locale, Locale(identifier: "ja_JP"))
            
            Picker("イベント", selection: $event) {
                ForEach(GiftEvent.allCases, id: \.self) { evt in
                    HStack {
                        Image(systemName: evt.icon)
                        Text(evt.displayName)
                    }
                    .tag(evt)
                }
            }
        } header: {
            Text("日付・イベント")
        }
    }
    
    // MARK: - メモセクション
    
    private var memoSection: some View {
        Section {
            TextEditor(text: $memo)
                .frame(minHeight: 100)
        } header: {
            Text("メモ")
        } footer: {
            Text("その時の気持ちやお返しのことなど、自由に記録できます")
        }
    }
    
    // MARK: - データ操作
    
    private func loadGiftData(_ gift: Gift) {
        name = gift.name
        direction = gift.direction
        personName = gift.personName
        date = gift.date
        event = gift.event
        memo = gift.memo
        selectedImage = gift.image
    }
    
    private func saveGift() {
        let imageData = selectedImage?.jpegData(compressionQuality: 0.8)
        
        if let existingGift = editingGift {
            // 編集モード
            var updatedGift = existingGift
            updatedGift.name = name.trimmingCharacters(in: .whitespaces)
            updatedGift.direction = direction
            updatedGift.personName = personName.trimmingCharacters(in: .whitespaces)
            updatedGift.date = date
            updatedGift.event = event
            updatedGift.memo = memo.trimmingCharacters(in: .whitespaces)
            updatedGift.imageData = imageData
            
            store.updateGift(updatedGift)
        } else {
            // 新規追加モード
            let newGift = Gift(
                name: name.trimmingCharacters(in: .whitespaces),
                direction: direction,
                personName: personName.trimmingCharacters(in: .whitespaces),
                date: date,
                event: event,
                memo: memo.trimmingCharacters(in: .whitespaces),
                imageData: imageData
            )
            
            store.addGift(newGift)
        }
        
        dismiss()
    }
}

#Preview {
    AddGiftView()
        .environmentObject(GiftStore())
}
