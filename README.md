# Pokémon｜把圖鑑和卡冊裝進口袋

## 功能亮點

- **圖鑑搜尋**：英文名稱或編號自動完成、依屬性或地區瀏覽
- **寶可夢詳情**：進化鏈、六項種族值、特性效果、特殊形態
- **卡牌系列**：左右滑動換頁，上方圖示同步切換
- **卡牌預覽**：長按開啟、左右滑動換卡、雙指縮放
- **個人化**：本機收藏、深淺色主題切換

## 畫面預覽

| 首頁 | 搜尋 | 屬性列表 |
| :---: | :---: | :---: |
| ![首頁的卡牌系列與屬性分類](docs/screenshots/home.png) | ![搜尋建議](docs/screenshots/search.png) | ![依屬性瀏覽寶可夢](docs/screenshots/by-type.png) |

| 寶可夢詳情 | 卡牌系列 | 卡牌預覽 |
| :---: | :---: | :---: |
| ![尼多力諾詳情](docs/screenshots/detail-nidorino.png) | ![Pokémon GO 卡牌清單](docs/screenshots/series.png) | ![Mewtwo V 卡牌預覽](docs/screenshots/card-preview.png) |

## 執行

安裝 [Flutter](https://docs.flutter.dev/get-started/install) 並連接裝置或啟動模擬器。使用 iOS 模擬器需安裝 [Xcode](https://developer.apple.com/xcode/)。

```bash
git clone https://github.com/johnddong/pokemon-flutter.git
cd pokemon-flutter
flutter pub get
flutter run
```

[CI](.github/workflows/test.yml)：`flutter analyze`、`flutter test`

## 專案結構

- [`lib/screens/`](lib/screens/)、[`lib/widgets/`](lib/widgets/)：頁面與共用元件
- [`lib/services/`](lib/services/)、[`lib/models/`](lib/models/)：API、本機收藏與資料模型
- [`lib/theme/`](lib/theme/)、[`lib/extensions/`](lib/extensions/)：配色、間距與字串擴充
- [`test/`](test/)：資料模型與畫面互動測試

## 資料來源

- [PokéAPI](https://pokeapi.co/)：寶可夢資料與圖片
- [TCGdex](https://tcgdex.dev/)：英文版卡牌資料與卡圖
