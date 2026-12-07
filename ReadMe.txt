中文：
此說明適用於 1.5。

說明：
在記憶體中快速的將大型影像處理至螢幕大小，一系列的檔案會接連載入，可用於快速瀏覽多影像檔案。

支援的檔案：
*.bmp; *.jpg; *.jpeg; *.png; *.webp; *.tiff; *.gif, *.zip
額外的壓縮檔格式： *.7z; *.rar; *.xz; *.gzip; *.tar; *.lzh; *.lzma; *.iso; *.udf; *.z
要支援更多壓縮格式，需要具備以下條件的其一
1.你有安裝7Zip
2.你有一個完整功能的7z.dll位於本程式的工作路徑下。
3.您可以使用參數 "/7z" 指定7Zip函數庫檔名與路徑，如 ImagePackageViewer64_v1.5.0.exe /7z C:\123\7z.dll

存取的範圍：資料夾下但不包括子資料夾下的。
使用方式：用滑鼠將檔案或者資料夾拖曳至本程式的視窗中後放開。

鍵盤操作：
在圖形上雙擊滑鼠左鍵切換視窗大小/原始大小。
  *視窗大小為記憶體中的最佳化大小影像。
  *原始大小為原始檔案的影像，原始影像沒有快取，所以顯示原始影像將會再次讀取檔案。
ESC：關閉檔案
F2：最佳化視窗大小
F11：無框/有框 切換
左：上一個
右：下一個
Ctrl+X：剪下正在瀏覽的檔案至剪貼簿。
Ctrl+C：複製正在瀏覽的檔案至剪貼簿。
滑鼠操作：
Shift+滑鼠左鍵+滑鼠移動：拖動正在瀏覽的檔案至其他位置(移動)或程式。
Ctrl+滑鼠左鍵+滑鼠移動：拖動正在瀏覽的檔案至其他位置(複製)或程式。
[Shift 或 Ctrl]+滑鼠右鍵：將檔案拖至目標後放開[滑鼠右鍵]以顯示檔案操作選單。

**元件**
Skia
用途：支援多種格式可將影像資料直接解碼至顯示元件
https://github.com/skia4delphi/skia4delphi
Delphi似乎從12版開始就有包含Skia，如果是舊版Delphi沒有Skia，可以由這網址取得。

由於執行程式時需要sk4d.dll，記得要放在一起。
位於 \Binary\Shared\[Win64 或 Win32]

如果是使用Delphi12或更新的已經包含Skia：
Win64: [Delphi 或 RAD Studio 包含版本路徑]\Redist\win64\sk4d.dll"
Win32: [Delphi 或 RAD Studio 包含版本路徑]\Redist\win32\sk4d.dll"


DragAndDrop 元件包.
用途：OLE 資料拖放操作，檔案拖放。
https://github.com/landrix/The-Drag-and-Drop-Component-Suite-for-Delphi


English:
This description for version 1.5.

Description:
Quickly process large images to screen size in memory, series of files are loading for quick browsing of multi-image files.

Supported files: 
*.bmp; *.jpg; *.jpeg; *.png; *.webp; *.tiff; *.gif, *.zip
Additional Archive Formats: *.7z; *.rar; *.xz; *.gzip; *.tar; *.lzh; *.lzma; *.iso; *.udf; *.z
More compressed file support need to satisfy at least one of these conditions:
1. You have 7-Zip installed on your system.
2. A full-featured 7z.dll is located in the program's working directory.
3. You specify the 7-Zip library file name and path using the /7z parameter when launching the program.
  For example: ImagePackageViewer64_v1.5.0.exe /7z C:\123\7z.dll

Scope of access: under the folder but not under the subfolder.
How to use: Use the mouse to drag the file or folder to the window of this program and release it.

Key operation:
Double click the left mouse button on the graph to toggle the window size/original size.
  *Window size is the optimal size image in memory.
  *The original size is the image of the original file, the original image is not cached, so displaying the original image will read the file again.
ESC: close file
F2: optimize window size
F11: Toggle Windowed/Borderless Mode
Left: previous
Right: next
Ctrl+X: Cut the image file browsing to the clipboard.
Ctrl+C: Copy the image file browsing to the clipboard.
Mouse operation:
Shift+[Left mouse button]+[Move mouse]: Drag the file browsing to another folder (move) or program.
Ctrl+[Left mouse button]+[Move mouse]: Drag the file browsing to another folder (copy) or program.
[Shift or Ctrl]+[Right mouse button]+[Move mouse]: Drag the file to the target and release the [right mouse button] to display the file operation menu.

**Components**
Skia
Purpose: Supports multiple formats and allows decoding image data directly into display controls.
https://github.com/skia4delphi/skia4delphi
Delphi appears to include Skia starting from version 12. If you are using an older version of Delphi without Skia, you can obtain it from the URL above.

Since sk4d.dll is required when running the application, remember to place it in the same directory as the executable.
It is located in \Binary\Shared\[Win64 or Win32]

If you are using Delphi 12 or newer (which already includes Skia):
Win64: [Delphi or RAD Studio path]\Redist\win64\sk4d.dll
Win32: [Delphi or RAD Studio path]\Redist\win32\sk4d.dll


DragAndDrop component suite.
Purpose: OLE data drag-and-drop operation, file drag-and-drop.
https://github.com/landrix/The-Drag-and-Drop-Component-Suite-for-Delphi
