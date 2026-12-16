[中文](#中文) | [English](#English)

# 中文
此說明適用於 1.5。

## 說明：
在記憶體中快速的將大型影像處理至螢幕大小，一系列的檔案會接連載入，可用於快速瀏覽多影像檔案。

由於目前多數硬體有限的記憶體，與處理器速度的提升，此版改變影像資料於記憶體中存在的方式。
將 TImage 替換成 TSkAnimatedImage，影像使用檔案編碼方式快取在記憶中 TSkAnimatedImage 可以直接讀入解碼，使影像資料大小與檔案大小相同，且只在顯示時解碼。
TSkAnimatedImage 也支援多畫格動態圖檔，不須再另行寫如 .webp 之類的多畫格圖檔處理與顯示。

好處是使用的記憶體通常較少當清單中的圖像越多與1.5版之前的版本相比就越明顯，因為 1.5 版會將最佳化大小的影像重新編碼為 WEBP 格式在記憶體中快取，但這也導致了在舊處理器與效能不佳的處理器上的處理時間多增加可能約 1 至 2 倍時間。
雖然有考慮可以增加使用BMP編碼的選項，但不會近期立即改動，因為目前軟體處於簡易版本，所以沒有規劃設定介面以進行細部設定。。

因此在舊電腦上快速載入與瀏覽，如果您的隨機存取記憶體(RAM)足夠，目前建議使用 1.5 之前的版本，而非 1.5 版。

## 支援的檔案：
*.bmp; *.jpg; *.jpeg; *.png; *.webp; *.tiff; *.gif, *.zip\
額外的壓縮檔格式： *.7z; *.rar; *.xz; *.gzip; *.tar; *.lzh; *.lzma; *.iso; *.udf; *.z\
要支援更多壓縮格式，需要具備以下條件的其一
1. 你有安裝 7Zip
2. 你有一個完整功能的 7z.dll 位於本程式的工作路徑下。
3. 您可以使用參數 "/7z" 指定7Zip函數庫檔名與路徑，如```ImagePackageViewer64_v1.5.0.exe /7z C:\123\7z.dll```

存取的範圍：資料夾下但不包括子資料夾下的。\
使用方式：用滑鼠將檔案或者資料夾拖曳至本程式的視窗中後放開。

## 操作
### 鍵盤：
| 按鍵 | 功能 |
| --- | --- |
| ESC | 關閉檔案 |
| F2 | 最佳化視窗大小 |
| F11 | 無框/有框 切換 |
| 左 | 上一個 |
| 右 | 下一個 |
| Ctrl+X | 剪下正在瀏覽的檔案至剪貼簿。 |
| Ctrl+C | 複製正在瀏覽的檔案至剪貼簿。 |

### 滑鼠：
在圖形上雙擊滑鼠左鍵切換視窗大小/原始大小。
* 視窗大小為記憶體中的最佳化大小影像。
* 原始大小為原始檔案的影像，原始影像沒有快取，所以顯示原始影像將會再次讀取檔案。

| 操作 | 功能 |
| --- | --- |
| Shift+滑鼠左鍵+滑鼠移動 | 拖動正在瀏覽的檔案至其他位置(移動)或程式。 |
| Ctrl+滑鼠左鍵+滑鼠移動 | 拖動正在瀏覽的檔案至其他位置(複製)或程式。 |
| [Shift 或 Ctrl]+滑鼠右鍵 | 將檔案拖至目標後放開[滑鼠右鍵]以顯示檔案操作選單。 |

## 元件
### Skia
用途：支援多種格式可將影像資料直接解碼至顯示元件\
https://github.com/skia4delphi/skia4delphi  
Delphi 似乎從 12 版開始就有包含 Skia，如果是舊版 Delphi 沒有 Skia，可以由這網址取得。

由於執行程式時需要 sk4d.dll，記得要放在一起。\
位於 \Binary\Shared\[Win64 或 Win32]

如果是使用 Delphi 12 或更新的已經包含 Skia：\
Win64: [Delphi 或 RAD Studio 包含版本路徑]\Redist\win64\sk4d.dll"\
Win32: [Delphi 或 RAD Studio 包含版本路徑]\Redist\win32\sk4d.dll"

### DragAndDrop 元件包.
用途：OLE 資料拖放操作，檔案拖放。\
https://github.com/landrix/The-Drag-and-Drop-Component-Suite-for-Delphi


# English
This description for version 1.5.

## Description:
Quickly process large images to screen size in memory, series of files are loading for quick browsing of multi-image files.

It quickly processes large images down to screen size in memory and loads a series of files sequentially, making it ideal for rapidly browsing multiple image files.
Due to the limited memory of most current hardware and the increase in processor speeds, this version changes how image data is stored in memory.
TImage has been replaced with TSkAnimatedImage. Images are now cached in memory in their original file-encoded format, which TSkAnimatedImage can directly read and decode. This keeps the image data size identical to the file size, and decoding only occurs when the image is displayed. Furthermore, TSkAnimatedImage natively supports multi-frame animated images, eliminating the need to write custom code to process and display formats like .webp.
The advantage is lower overall memory usage—a benefit that becomes more noticeable as the number of images in the list grows, especially compared to versions prior to 1.5. Version 1.5 re-encoded optimized-sized images into WebP format for memory caching, which could increase processing time by roughly 1x to 2x on older or lower-end processors.
While adding an option for BMP encoding has been considered, it will not be implemented in the immediate future. Because the software is currently a simplified version, there are no plans to add a settings interface for detailed configurations.

Therefore, for fast loading and browsing on older computers—provided you have sufficient RAM—it is currently recommended to use a version prior to 1.5, rather than version 1.5 itself.

## Supported files:
*.bmp; *.jpg; *.jpeg; *.png; *.webp; *.tiff; *.gif, *.zip\
Additional Archive Formats: *.7z; *.rar; *.xz; *.gzip; *.tar; *.lzh; *.lzma; *.iso; *.udf; *.z\
More compressed file support need to satisfy at least one of these conditions:
1. You have 7-Zip installed on your system.
2. A full-featured 7z.dll is located in the program's working directory.
3. You specify the 7-Zip library file name and path using the /7z parameter when launching the program.\
  For example: ```ImagePackageViewer64_v1.5.0.exe /7z C:\123\7z.dll```

Scope of access: under the folder but not under the subfolder.\
How to use: Use the mouse to drag the file or folder to the window of this program and release it.

## Operation
### Key:
| Key | Function |
| --- | --- |
| ESC | close file |
| F2 | optimize window size |
| F11 | Toggle Windowed/Borderless Mode |
| Left | previous |
| Right | next |
| Ctrl+X | Cut the image file browsing to the clipboard. |
| Ctrl+C | Copy the image file browsing to the clipboard. |

### Mouse:
Double click the left mouse button on the graph to toggle the window size/original size.
* Window size is the optimal size image in memory.
* The original size is the image of the original file, the original image is not cached, so displaying the original image will read the file again.

| Operation | Function |
| --- | --- |
| Shift+[Left mouse button]+[Move mouse] | Drag the file browsing to another folder (move) or program. |
| Ctrl+[Left mouse button]+[Move mouse] | Drag the file browsing to another folder (copy) or program. |
| [Shift or Ctrl]+[Right mouse button]+[Move mouse] | Drag the file to the target and release the [right mouse button] to display the file operation menu. |

## Components
### Skia
Purpose: Supports multiple formats and allows decoding image data directly into display controls.\
https://github.com/skia4delphi/skia4delphi  
Delphi appears to include Skia starting from version 12. If you are using an older version of Delphi without Skia, you can obtain it from the URL above.

Since sk4d.dll is required when running the application, remember to place it in the same directory as the executable.\
It is located in \Binary\Shared\[Win64 or Win32]

If you are using Delphi 12 or newer (which already includes Skia):
* Win64: [Delphi or RAD Studio path]\Redist\win64\sk4d.dll
* Win32: [Delphi or RAD Studio path]\Redist\win32\sk4d.dll

### DragAndDrop component suite
Purpose: OLE data drag-and-drop operation, file drag-and-drop.\
https://github.com/landrix/The-Drag-and-Drop-Component-Suite-for-Delphi
