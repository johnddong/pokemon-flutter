# Pokémon｜把圖鑑和卡冊裝進口袋

## 功能亮點

<table>
<tr>
<td width="60%">

**圖鑑搜尋**  
英文名稱或編號自動完成、依屬性或地區瀏覽

**寶可夢詳情**  
進化鏈、六項種族值、特性效果、特殊形態

**卡牌系列**  
左右滑動換頁，上方圖示同步切換

**卡牌預覽**  
長按開啟、左右滑動換卡、雙指縮放

**個人化**  
本機收藏、深淺色主題切換

</td>
<td width="40%" align="center">
<video src="https://github.com/user-attachments/assets/11a879e0-b400-48f7-800b-63284ab9eaae" width="240" controls></video>
</td>
</tr>
</table>

## 畫面預覽

| 首頁 | 搜尋 | 屬性列表 |
| :---: | :---: | :---: |
| ![首頁的卡牌系列與屬性分類](docs/screenshots/home.png) | ![搜尋建議](docs/screenshots/search.png) | ![依屬性瀏覽寶可夢](docs/screenshots/by-type.png) |

| 寶可夢詳情 | 卡牌系列 | 卡牌預覽 |
| :---: | :---: | :---: |
| ![尼多力諾詳情](docs/screenshots/detail-nidorino.png) | ![Pokémon GO 卡牌清單](docs/screenshots/series.png) | ![Mewtwo V 卡牌預覽](docs/screenshots/card-preview.png) |

## 環境需求

- [Flutter](https://docs.flutter.dev/get-started/install)
- [Xcode](https://developer.apple.com/xcode/)：iOS 模擬器

## 執行

```bash
git clone https://github.com/johnddong/pokemon-flutter.git
cd pokemon-flutter
flutter pub get
flutter run
```

[CI](.github/workflows/test.yml)：`flutter analyze`、`flutter test`

## 專案結構

```text
lib/
├── main.dart
├── screens/      # 頁面
├── widgets/      # 共用元件
├── services/     # API 與本機收藏
├── models/       # 資料模型
├── theme/        # 配色與間距
└── extensions/   # 字串擴充
test/             # 單元與 Widget 測試
```

## 資料來源

- [PokéAPI](https://pokeapi.co/)：寶可夢資料
- [TCGdex](https://tcgdex.dev/)：卡牌資料
