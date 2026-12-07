unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ActiveX, Winapi.MMSystem, Winapi.CommCtrl,
  Winapi.ShellAPI,
  System.SysUtils, System.Variants, System.Classes, System.Types, System.UITypes,
  System.IOUtils, System.Generics.Defaults, System.Generics.Collections,
  System.Zip, System.ImageList, System.IniFiles, System.WideStrUtils,
  System.Win.Registry,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.Clipbrd,
  Vcl.StdCtrls, Vcl.Menus, Vcl.ComCtrls, Vcl.ImgList, Vcl.Imaging.GIFImg,
  Vcl.ImageCollection,

  // 新版 Delphi 中應包含 Skia，如果沒有在這裡可以找到
  // https://github.com/skia4delphi/skia4delphi
  System.Skia, Vcl.Skia,

  // JEDI
  // https://github.com/project-jedi
  sevenzip, JclCompression,
  JvComponentBase, JvThread, JvBalloonHint,

  Vcl.Clipboard.Files,
//  Vcl.DragFiles, // 以 Sven Harazim 的 DragAndDrop 元件取代，支援檔案拖入拖出
//  Vcl.PositionControl,

  // DragAndDrop component suite.
  // © 1997-2010 Anders Melander
  // © 2011-2023 Sven Harazim
  // https://github.com/landrix/The-Drag-and-Drop-Component-Suite-for-Delphi
  DragDrop, DropSource, DropTarget, DragDropFile;

type
  TForm1 = class(TForm)
    ImageList1: TImageList;
    JvThread1: TJvThread;
    Timer1: TTimer; // 延遲載入
    Timer2: TTimer; // 多圖動態顯示
    DropFileTarget1: TDropFileTarget;
    DropFileSource1: TDropFileSource;
    PopupMenu1: TPopupMenu;
      N1: TMenuItem;
      N2: TMenuItem;
      N3: TMenuItem;
      N4: TMenuItem;
      N5: TMenuItem;
      N6: TMenuItem;
      N7: TMenuItem;
      N8: TMenuItem;
    ScrollBox1: TScrollBox;
      SkAnimatedImage1: TSkAnimatedImage;
      StaticText1: TStaticText;
    Splitter1: TSplitter;
    ListView1: TListView;
    Button1: TButton;
    Button2: TButton;
    JvBalloonHint1: TJvBalloonHint;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormDblClick(Sender: TObject);
    procedure Splitter1CanResize(Sender: TObject; var NewSize: Integer; var Accept: Boolean);
    procedure Splitter1Moved(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure JvThread1Begin(Sender: TObject);
    procedure JvThread1Execute(Sender: TObject; Params: Pointer);
    procedure JvThread1FinishAll(Sender: TObject);
    procedure ScrollBox1Resize(Sender: TObject);
    procedure ScrollBox1DblClick(Sender: TObject);
    procedure ListView1Compare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
    procedure ListView1InfoTip(Sender: TObject; Item: TListItem; var InfoTip: string);
    procedure ListView1SelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure SkAnimatedImage1DblClick(Sender: TObject);
    procedure SkAnimatedImage1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SkAnimatedImage1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SkAnimatedImage1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure DropFileTarget1Drop(Sender: TObject; ShiftState: TShiftState; APoint: TPoint; var Effect: Integer);
    procedure DropFileTarget1DragOver(Sender: TObject; ShiftState: TShiftState; APoint: TPoint; var Effect: Integer);
    procedure DropFileSource1GetDragImage(Sender: TObject; const DragSourceHelper: IDragSourceHelper; var Handled: Boolean);
    procedure DropFileSource1AfterDrop(Sender: TObject; DragResult: TDragResult; Optimized: Boolean);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure N1Click(Sender: TObject);
    procedure N2Click(Sender: TObject);
    procedure N4Click(Sender: TObject);
    procedure N6Click(Sender: TObject);
    procedure N7Click(Sender: TObject);
    procedure N8Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private type
    TViewState = set of (_VS_Resizing, _VS_SizeChanged, _VS_Turning, _VS_Selecting, _VS_ImageWating);
    TDisplayMode = (_DM_Suitable, _DM_Original);
    TOpenType = (_OT_Non, _OT_Files, _OT_Compressed);
    TTurnPage = (_TP_First, _TP_Last, _TP_Prev, _TP_Next);
    TImageType = (
      _PIT_Effective, // 影像資訊有效
      _PIT_Buffered,  // 資料已載入記憶體
      _PIT_Optimized, // 已最佳化大小影像
      _PIT_Animation  // 多畫格影像，目前設計保持原始影像(無 _PIT_Optimized)
    );
    TImageTypes = set of TImageType;
    TFileLoadMode = (_LM_Original, _LM_AdjustInScreen);

    PImageItem = ^TImageItem;
    TImageItem = record
      Status: TImageTypes;           // Data type of Slot.
      Format: TSkEncodedImageFormat; // Data format of Slot.
      OriginalDimensions: TSize;     // Image size of Slot.
      StreamDimensions: TSize;       // Image size of Slot.
      Stream: TMemoryStream;         // File data of image.
      function Loaded: Boolean; inline;
      procedure Close(JustClear: Boolean = False); inline;
    end;
    PPictureItem = ^TPictureItem;
    TPictureItem = record
      ID: Integer;
      Name: string;
      Image: TImageItem;
      iThumb: Integer;
      ThumbItem: TListItem;
    end;
    TPictureList = class(TList<TPictureItem>)
    private
      procedure SetId(Index: Integer; Id: Integer);
      function GetId(Index: Integer): Integer;
      procedure SetName(Index: Integer; const Name: string);
      function GetName(Index: Integer): string;
      procedure SetThumbIndex(Index: Integer; iThumb: Integer);
      function GetThumbIndex(Index: Integer): Integer;
    protected
      procedure Notify(const Value: TPictureItem; Action: TCollectionNotification); override;
    public
      function Add(ID: Integer; const Name: string): Integer; overload; inline;

//      procedure SetImage(Index: Integer; Mode: TImageType; Image: TObject; Thumb: TListItem = nil);
//      procedure SetImageItem(Index: Integer; const Item: TImageItem);

      procedure SetThumbItem(Index: Integer; Item: TListItem);
      function GetThumbItem(Index: Integer): TListItem;

      function GetImage(Index: Integer; out Image: TImageItem; out Thumb: TListItem): Boolean; overload;
      function GetImage(Index: Integer; out Image: TImageItem): Boolean; overload;
      function GetImageItem(Index: Integer; out Thumb: TListItem): TImageItem; overload;
      function GetImageItem(Index: Integer): TImageItem; overload;

      property Id[Index: Integer]: Integer read GetId write SetId;
      property Names[Index: Integer]: string read GetName write SetName;
      property ThumbItem[Index: Integer]: TListItem read GetThumbItem write SetThumbItem;
      property iThumb[Index: Integer]: Integer read GetThumbIndex write SetThumbIndex;
    end;
    TGifFrameBuffer = record
      iFrame: Integer;
      Pic: TPictureItem;
      WIC: TWICImage;
      Frame: TGIFFrame;
    end;
    PGifFrameBuffer = ^TGifFrameBuffer;
    TItemIndex = type Integer;
    TPictureIndex = type Integer;
  private
    ThreadsLimit: DWORD;        // 執行續限制(最低為1)，暫時未使用，
    // 因為傳統硬碟物理限制，多執行續反而可能更慢，就算邊讀邊解碼也是受到讀取速度限制，意義不大。
    // 目前影像大小轉換似乎耗時不多，因此暫不改成讀取、轉換並行。

    SettingChanged: Boolean;    // 用於表示設定是否有變動
    SplitterMin: Integer;
    SplitterMax: Integer;
    Closeing: Boolean;          // 程式是否處於關閉程序中
    ViewState: TViewState;
    CursorTracking: Boolean;    // 是否開始處理游標追蹤
    IsLoading: Boolean;         // 是否正在處理清單檔案的載入
    LastCursor: TPoint;         // 游標位置暫存
    Loading: string;            // 同步載入處理的提示訊息
    ThumbSize: TSize;           // 縮圖大小，在此介面建立時以 ImageList1 的圖形大小作為設定。
    ThumbBkColor: TAlphaColor;  // 瀏覽清單縮圖背景色，在此介面建立時以 ImageList1 的 ImageList1.BkColor 色彩作為設定。
    DirPath: string;
    Title: string;
    OpenType: TOpenType;        // 檔案的開啟模式
    FileStream: TFileStream;
    Zip: TZipFile;              // Zip
    Decompressor: TJclSevenzipDecompressArchive; // 7Zip
    DecompressorCS: TRTLCriticalSection;         // 防止被同時存取。
    MemBuf: TMemoryStream;      // 緩衝區，用來減少記憶體碎片產生的可能，雖機率應不大。
    Pictures: TPictureList;     // 來源影像資訊的清單

    iThumbItem: TItemIndex;     // 瀏覽清單索引

    iPicture: TPictureIndex;    // 主影像索引
    iPictureOld: TPictureIndex; // 主影像索引變更前的索引
    ScreenSize: TSize;          // 影像在介面中可顯示全圖的最大大小
    OriginalImage: TImageItem;  // 目前已最佳化的影像
    DisplayMode: TDisplayMode;  // 顯示影像大小的方式
    BaseThread: TJvBaseThread;  // 處理影像載入的執行續
    OldAppMessage: TMessageEvent;
    procedure OnAppMessage(var Msg: TMsg; var Handled: Boolean);
    procedure SettingChange; inline;
    procedure UpdateSplitterMax;
    function GetSplitterCurr: Integer;
    procedure SplitterTo(X, Y: Integer); overload;
    procedure SplitterTo(Value: Integer); overload;
    procedure ViewTipMode(bBlatant: Boolean);
    procedure ViewTipAdjust(bCentral: Boolean = False);
    procedure ViewSizeTip;
    procedure FocusWindows;
    procedure SetLayoutSize(Size: TSize);
    procedure CloseImages;
    function ComparePictureItem(const Left, Right: TPictureItem): Integer;
    procedure OpenImagesFormFiles(const Directory: string);
    procedure OpenImagesFormCompressed(const Path: string);
    function PictureIndexOfFileName(const FileName: string): Integer;
    function GetPictureIndex(ThumbItem: TListItem): TPictureIndex; overload; inline;
    function GetPictureIndex(ThumbItemIndex: TItemIndex): TPictureIndex; overload;
    function GetThumbItemIndex(PictureIndex: TPictureIndex): TItemIndex;
    procedure DoCopyFileToClipboard(bMove: Boolean);
    procedure ShowTip(const Text: string; Seconds: Byte = 1; Color: TColor = clWindowText);
    procedure ShowLoadingInfo;
    function SaveFileToTempPath(const PictureItem: TPictureItem): string;

    // 目前 SkiaResizeImage 僅設計於轉換單影像(單畫格)，
    // 若輸入的是多畫格資料，一般會只取第一張畫格的影像做轉換。
    function SkiaResizeImage(const ASource, ADest: TStream; ANewSize: TSize; AEncoded: TSkEncodedImageFormat; AQuality: Integer): Boolean; overload;
    function SkiaResizeImage(const ASource, ADest: TStream; ANewSize: TSize): Boolean; overload; inline;

    function SkiaResizeToBitmap(const ASource: TStream; var ADestBitmap: TBitmap; ANewSize: TSize;  ABackgroundColor: TAlphaColor): Boolean; overload;
    function SkiaResizeToBitmap(const ASource: TStream; var ADestBitmap: TBitmap; ANewSize: TSize): Boolean; overload; inline;

    function LoadImage(var ImageItem: TImageItem; Source: TStream; Mode: TFileLoadMode): Boolean;
    function LoadFile(const FileItem: TPictureItem; var ImageItem: TImageItem; Mode: TFileLoadMode; Buffer: TStream = nil): Boolean;
    function LoadPicture(Index: Integer): Boolean;
    procedure SetTimerImageWating;
    function ShowImage(Index: TPictureIndex; Mode: TDisplayMode = _DM_Suitable): Boolean; overload;
    function ShowImage(Index: TItemIndex; Mode: TDisplayMode = _DM_Suitable): Boolean; overload;
    function ShowImage(Mode: TDisplayMode): Boolean; overload; inline;
    function ShowImage: Boolean; overload; inline;
    procedure ViewOriginal(const Point: TPoint); overload;
    procedure ViewOriginal; overload;
    procedure TurnPage(Turn: TTurnPage);
    function GetCurrentImageSize(out Size: TSize): Boolean;

    // GetReduceSize 回傳表示大小有變動。
    // Inward：True 表示大小完全限制在範圍內，False 表示只限制最小大小在範圍內。
    function GetReduceSize(MaxWidth, MaxHeight, Width, Height: Integer; Inward: Boolean; out Size: TSize): Boolean; overload;
    function GetReduceSize(MaxSize, CurrSize: TSize; Inward: Boolean; out Size: TSize): Boolean; overload;
    function GetReduceSize(Width, Height: Integer; out Size: TSize): Boolean; overload; inline;
    function GetReduceSize(CurrSize: TSize; out Size: TSize): Boolean; overload; inline;
    function GetReduceInView(const PicItem: TPictureItem; Inward: Boolean; out Size: TSize): Boolean;

    procedure SetPopupMenuString;
    procedure LoadSetting;
    procedure SaveSetting;

  public
    { Public declarations }
    procedure WndProc(var Message: TMessage); override;
  end;

  TCommand = (
    Cmd_7z // 指定 7Zip 動態函數庫的位置
  );

const
  CommandPrefix = '/';
  Commands: array[TCommand] of string = (
    '7z'
  );

  // 可支援的壓縮格式副檔名，完整版的 7-Zip 動態函數庫不只這些，但我只需要常見格式就夠了
  CompressedExtNames: array[0..10] of string = (
    '.zip', // 此項為基本，系統支援
    '.7z',  // 由此開始為 7-Zip 支援
    '.rar',
    '.xz',
    '.gzip',
    '.tar',
    '.lzh',
    '.lzma',
    '.iso',
    '.udf',
    '.z'
  );

  // 一像素最小影像資料長度為 GIF 26 byte 與 WebP 26 byte，因此至少要 26 或以上。
  MinimumRawDataBytes = 26; // 不預讀檔案類型的最小影像檔資料長度

  // 支援的影像格式副檔名
  ImageExtNames: array[0..6] of string = (
    '.bmp',
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.tiff',
    '.gif');

  DefaultOptimalEncoded: TSkEncodedImageFormat = TSkEncodedImageFormat.WEBP;
  DefaultOptimalQuality: Integer = 90;

resourcestring
  errFileNotExist = 'File or folder does not exist!';
  errFolderNotExist = 'Folder does not exist!';
  errPathAndParentNotExist = 'The path does not exist, and neither does the parent path!';

  msgUnableLoadImage = 'Unable to load image: '+sLineBreak+'%s';
  msgUnableOpenFile = 'Unable to open file!';

  hintCopyFile = 'Copy File';
  hintMoveFile = 'Move File';
  hintExtractFiles = 'Extract Files';
  hintSource = 'Source: ';
  hintExtract = 'Extract: ';

  tipMovedFiles = 'Moved files';
  tipFilesCopied = 'Files copied';
  tipExtractedFiles = 'Extracted files';


//  errFileNotExist = '檔案或資料夾不存在！';
//  errFolderNotExist = '資料夾不存在！';
//  errPathAndParentNotExist = '路徑不存在，也不存在上層路徑！';
//
//  msgLoadImage = '無法載入影像：'+sLineBreak+'%s';
//  msgOpenFile = '無法開啟檔案！';
//
//  hintCopyFile = '複製檔案';
//  hintMoveFile = '移動檔案';
//  hintExtractFiles = '提取檔案';
//  hintSource = '來源：';
//  hintExtract = '提取：';
//
//  tipMovedFiles = '已移動檔案';
//  tipFilesCopied = '已複製檔案';
//  tipExtractedFiles = '已提取檔案';

var
  Form1: TForm1;

implementation

{$IFDEF DEBUG}
uses
  Winapi.PsAPI,
  Debug;

procedure DebugShowMemoryStatus;
var
//  Status: TMemoryManagerState;
//  SmallBlock: TSmallBlockTypeState;
//  Size, SmallBlockSize: NativeUInt;
//  I: Integer;
  ProcessMemory: TProcessMemoryCountersEx;
begin
  if not GetProcessMemoryInfo(GetCurrentProcess, @ProcessMemory, SizeOf(ProcessMemory)) then
    Exit;

  DbgMsg('PageFaultCount            : %u'     , [ProcessMemory.PageFaultCount]);
  DbgMsg('PeakWorkingSetSize        : %ubytes', [ProcessMemory.PeakWorkingSetSize]);
  DbgMsg('WorkingSetSize            : %ubytes', [ProcessMemory.WorkingSetSize]);
  DbgMsg('QuotaPeakPagedPoolUsage   : %ubytes', [ProcessMemory.QuotaPeakPagedPoolUsage]);
  DbgMsg('QuotaPagedPoolUsage       : %ubytes', [ProcessMemory.QuotaPagedPoolUsage]);
  DbgMsg('QuotaPeakNonPagedPoolUsage: %ubytes', [ProcessMemory.QuotaPeakNonPagedPoolUsage]);
  DbgMsg('QuotaNonPagedPoolUsage    : %ubytes', [ProcessMemory.QuotaNonPagedPoolUsage]);
  DbgMsg('PagefileUsage             : %ubytes', [ProcessMemory.PagefileUsage]);
  DbgMsg('PeakPagefileUsage         : %ubytes', [ProcessMemory.PeakPagefileUsage]);
  DbgMsg('PrivateUsge               : %ubytes', [ProcessMemory.PrivateUsage]);

//  GetMemoryManagerState(Status);
{
  + Small block type states
    SmallBlockTypeStates: TSmallBlockTypeStates;
      + The internal size of the block type
        InternalBlockSize: Cardinal;
      + Useable block size: The number of non-reserved bytes inside the block.
        UseableBlockSize: Cardinal;
      + The number of allocated blocks
        AllocatedBlockCount: NativeUInt;
      + The total address space reserved for this block type (both allocated and free blocks)
        ReservedAddressSpace: NativeUInt;
  + Medium block stats
    AllocatedMediumBlockCount: Cardinal;
    TotalAllocatedMediumBlockSize: NativeUInt;
    ReservedMediumBlockAddressSpace: NativeUInt;
  + Large block stats
    AllocatedLargeBlockCount: Cardinal;
    TotalAllocatedLargeBlockSize: NativeUInt;
    ReservedLargeBlockAddressSpace: NativeUInt;
}

//  Size := 0;
//  for I := Low(Status.SmallBlockTypeStates) to High(Status.SmallBlockTypeStates) do
//  begin
//    SmallBlock := Status.SmallBlockTypeStates[I];
//    DbgMsg('InternalBlockSize   : %ubytes', [SmallBlock.InternalBlockSize]);
//    DbgMsg('UseableBlockSize    : %ubytes', [SmallBlock.UseableBlockSize]);
//    DbgMsg('AllocatedBlockCount : %u', [SmallBlock.AllocatedBlockCount]);
//    DbgMsg('ReservedAddressSpace: %u', [SmallBlock.ReservedAddressSpace]);
//    SmallBlockSize := SmallBlock.UseableBlockSize * SmallBlock.AllocatedBlockCount;
//    DbgMsg('SmallBlockSize: %u', [SmallBlockSize]);
//    Inc(Size, SmallBlockSize);
//  end;
//
//  DbgMsg('');
//  DbgMsg('AllocatedMediumBlockCount      : %u'     , [Status.AllocatedMediumBlockCount]);
//  DbgMsg('TotalAllocatedMediumBlockSize  : %ubytes', [Status.TotalAllocatedMediumBlockSize]);
//  DbgMsg('ReservedMediumBlockAddressSpace: %ubytes', [Status.ReservedMediumBlockAddressSpace]);
//  Inc(Size, Status.TotalAllocatedMediumBlockSize);
//  DbgMsg('');
//  DbgMsg('AllocatedLargeBlockCount       : %u     ', [Status.AllocatedLargeBlockCount]);
//  DbgMsg('TotalAllocatedLargeBlockSize   : %ubytes', [Status.TotalAllocatedLargeBlockSize]);
//  DbgMsg('ReservedLargeBlockAddressSpace : %ubytes', [Status.ReservedLargeBlockAddressSpace]);
//  Inc(Size, Status.TotalAllocatedLargeBlockSize);
//  DbgMsg('');
//  DbgMsg('TotalSize: %ubytes', [Size]);
end;
{$ENDIF DEBUG}

type
  TSetting = (_AS_Layout);
  TSettingLayout = (_ASL_ThumbnailList, _ASL_ThumbnailMargin, _ASL_ThumbnailName);

const
  SettingSection: array[TSetting] of string = (
    'Layout'
  );
  SettingIdent: array[TSettingLayout] of string = (
    'ThumbnailList',
    'ThumbnailMargin',
    'ThumbnailName'
  );

{$R *.dfm}

var
  gExplorerPath: string = '';
  gTempDir: string = '';

function GetExplorerPath: string;
const
  ExplorerFileName = 'explorer.exe';
var
  I, J: Integer;
begin
  if gExplorerPath <> '' then Exit(gExplorerPath);

  SetLength(Result, MAX_PATH);
  I := GetWindowsDirectory(PChar(Result), MAX_PATH);

  if (I > 0) and (Result[I] <> PathDelim) then
  begin
    Inc(I);
    Result[I] := PathDelim;
  end;

  Inc(I);
  J := ExplorerFileName.Length;
  Move(ExplorerFileName, Result[I], (J + 1) * SizeOf(Char));
  Inc(I, J);
//  Result[I] := #0;
  SetLength(Result, I);
end;

function GetAppTempDir: string;
begin
  if gTempDir <> '' then Exit(gTempDir);

  gTempDir := IncludeTrailingPathDelimiter(TPath.GetTempPath) +
              ChangeFileExt(ExtractFileName(Application.ExeName), '') + PathDelim;
  Result := gTempDir
end;

function Load7ZipDll: Boolean;
const
  Default7zDll = '7z.dll';
var
  Path: string;
  Reg: TRegistry;
begin
  if Is7ZipLoaded then
    Exit(True);

  //
  // 嘗試使用參數指定的函數庫
  //
  if FindCmdLineSwitch(Commands[Cmd_7z], Path, True) then
  begin
    if FileExists(Path, False) then
    begin
      SevenzipLibraryName := Path;
      Exit(Load7Zip);
    end;
  end;

  //
  // 嘗試使用工作路徑下的函數庫
  //
  Path := IncludeTrailingPathDelimiter(GetCurrentDir) + Default7zDll;
  if FileExists(Path, False) then
  begin
    SevenzipLibraryName := Path;
    Exit(Load7Zip);
  end;

  //
  // 嘗試使用已安裝 7Zip 的函數庫
  //
  Reg := TRegistry.Create(KEY_QUERY_VALUE or KEY_ENUMERATE_SUB_KEYS);
  try
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKeyReadOnly('SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\7-Zip') then
    begin
      Path := IncludeTrailingPathDelimiter(Reg.ReadString('InstallLocation')) + Default7zDll;
      if FileExists(Path, False) then
      begin
        SevenzipLibraryName := Path;
        Exit(Load7Zip);
      end;
    end;
  finally
    Reg.Free;
  end;

  Result := False;
end;

procedure Unload7ZipDll;
begin
  Unload7Zip;
end;

function CheckExtensionOfCompressed(const Extension: string): Boolean;
var
  s: string;
begin
  for s in CompressedExtNames do
    if CompareText(s, Extension) = 0 then
      Exit(True);

  Result := False;
end;

function GetNearestDir(const Directory: string): string;
var
  I: Integer;
begin
  Result := Directory;
  if Result[Result.Length] = PathDelim then
    SetLength(Result, Result.Length - 1);
  while not DirectoryExists(Result, False) do
  begin
    I := Result.LastIndexOf(PathDelim);
    if I < 0 then Exit('');
    SetLength(Result, I - 1);
  end;
end;

type
  TExplorerOpenMode = (_FEO_All, _FEO_Dir, _FEO_Nearest);

function GetShellExecuteMessage(Code: HINST): string;
begin
  case Code of
    SE_ERR_FNF:             Result := 'File not found.';
    SE_ERR_PNF:             Result := 'Path not found.';
    SE_ERR_ACCESSDENIED:    Result := 'Access denied.';
    SE_ERR_OOM:             Result := 'Out of memory.';
    SE_ERR_DLLNOTFOUND:     Result := 'Dynamic-link library not found.';
    SE_ERR_SHARE:           Result := 'Cannot share an open file.';
    SE_ERR_ASSOCINCOMPLETE: Result := 'File association information not complete.';
    SE_ERR_DDETIMEOUT:      Result := 'DDE operation timeout.';
    SE_ERR_DDEFAIL:         Result := 'DDE operation fail.';
    SE_ERR_DDEBUSY:         Result := 'DDE operation is busy.';
    SE_ERR_NOASSOC:         Result := 'File association not available.';
  else if Code <= 32 then Result := Format('Error(%d).', [Code]) else Result := '';
  end;
//  case Code of
//    SE_ERR_FNF:             Result := '檔案不存在。';
//    SE_ERR_PNF:             Result := '路徑不存在。';
//    SE_ERR_ACCESSDENIED:    Result := '無法存取。';
//    SE_ERR_OOM:             Result := '記憶體不足。';
//    SE_ERR_DLLNOTFOUND:     Result := '找不到動態連接庫(DLL)。';
//    SE_ERR_SHARE:           Result := '無法共用開啟的檔案。';
//    SE_ERR_ASSOCINCOMPLETE: Result := '檔案關聯資訊不完整。';
//    SE_ERR_DDETIMEOUT:      Result := 'DDE 操作逾時。';
//    SE_ERR_DDEFAIL:         Result := 'DDE 操作失敗。';
//    SE_ERR_DDEBUSY:         Result := 'DDE 操作忙碌。';
//    SE_ERR_NOASSOC:         Result := '檔案關聯無法使用。';
//  else if Code <= 32 then Result := Format('Error(%d).', [Code]) else Result := '';
//  end;
end;

function ExplorerSucceed(Code: HINST): Boolean; inline;
begin
  Result := Code > 32;
end;

function OpenInExplorer(const Path: string; AsFolder: Boolean): HINST;
var
  s: string;
begin
// 使用 GetExplorerPath 以取得明確的 Exlporer 路徑，減少路徑搜索的步驟，
// 這只是個人需求，因沒必要搜尋系統變數路徑而已。
// 但不防止被 IFEO(Image File Execution Options) 變更實際執行映像位置。
//
// Image File Execution Options
// https://learn.microsoft.com/en-us/previous-versions/windows/desktop/xperf/image-file-execution-options
//
// HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\taskmgr.exe
//
  if AsFolder then s := '/e,"'+Path+'"' else s := '/select,"'+Path+'"';
    Result := ShellExecute(Application.Handle, 'open', PChar(GetExplorerPath), PChar(s), nil, SW_NORMAL)
//
// 或使用預設 explore 開啟方式
//  Result := ShellExecute(Application.Handle, 'explore', PChar(Path), nil, nil, SW_NORMAL);
end;

function BrowseByExplorer(Directory: string; Filename: string = ''; Mode: TExplorerOpenMode = _FEO_All): Boolean;
var
  Path: string;
  hInstApp: HINST;
begin
  if Filename.IsEmpty then
  begin
    if Directory.IsEmpty then Exit(True);
  end
  else
  begin
    if Directory.IsEmpty then
      Directory := ExcludeTrailingPathDelimiter(GetCurrentDir);

    Path := IncludeTrailingPathDelimiter(Directory) + Filename;
    if FileExists(Path, False) then
    begin
      hInstApp := OpenInExplorer(Path, False);
//      hInstApp := ShellExecute(Application.Handle, 'open', PChar(GetExplorerPath),
//        PChar('/select,"'+Path+'"'), nil, SW_NORMAL);

      if ExplorerSucceed(hInstApp) then Exit(True);
    end
    else
      hInstApp := SE_ERR_FNF;
    if Mode = _FEO_All then
    begin
      Application.MessageBox(PChar(Path + sLineBreak +
        GetShellExecuteMessage(hInstApp)), PChar(errFileNotExist), MB_OK or MB_ICONHAND);
      Exit(False);
    end;
  end;

  if DirectoryExists(Directory, False) then
  begin
    hInstApp := OpenInExplorer(Path, True);
    if ExplorerSucceed(hInstApp) then Exit(True);
  end
  else
    hInstApp := SE_ERR_PNF;

  case Mode of
    _FEO_All, _FEO_Dir:
    begin
      Application.MessageBox(PChar(Path + sLineBreak +
        GetShellExecuteMessage(hInstApp)), PChar(errFolderNotExist), MB_OK or MB_ICONHAND);
      Exit(False);
    end;
  end;

  if Mode = _FEO_Nearest then
  begin
    Path := GetNearestDir(Directory);
    hInstApp := OpenInExplorer(Path, True);
//    hInstApp := ShellExecute(Application.Handle, 'open', PChar(GetExplorerPath),
//      PChar('/e,"'+Path+'"'), nil, SW_NORMAL);
    if ExplorerSucceed(hInstApp) then Exit(True);

    Application.MessageBox(PChar(Directory + sLineBreak +
      GetShellExecuteMessage(hInstApp)), PChar(errPathAndParentNotExist), MB_OK or MB_ICONHAND);
  end;

  Result := False;
end;

function AppName: string; inline;
begin
  Result := Application.ExeName;
end;

var
  IniNameBuffer: string;

function IniName: string; inline;
begin
  if IniNameBuffer.IsEmpty then
    Result := ChangeFileExt(AppName, '.ini')
  else
    Result := IniNameBuffer;
end;

function CheckExt(const s: string): Boolean; inline;
var
  I: Integer;
begin
  for I := 0 to Length(ImageExtNames) - 1 do
    if s.EndsWith(ImageExtNames[I], True) then
      Exit(True);
  Result := False;
end;

type
  TFindFileNameProc = reference to procedure(const FileName: string);

procedure EnumFiles(const Path: string; AProc: TFindFileNameProc);
var
  hFind: THandle;
  FindData: TWIN32FindData;
  FileName: string;
begin
  hFind := Winapi.Windows.FindFirstFile(PChar(Path + '*'), FindData);
  if hFind = INVALID_HANDLE_VALUE then Exit;
  try
    repeat
      if FindData.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY = 0 then
      begin
        FileName := WideCharToString(FindData.cFileName);
        AProc(FileName);
      end;
    until not FindNextFile(hFind, FindData);
  finally
    Winapi.Windows.FindClose(hFind);
  end;
end;

function CompareName(const Left, Right: string): Integer; inline;
var
  sL, sR: string;
  iA, iB: Integer;
begin
  sR := ChangeFileExt(Right, '');
  sL := ChangeFileExt(Left, '');
  if TryStrToInt(sR, iB) then
    if TryStrToInt(sL, iA) then Result := iA - iB else Result := 1
  else
    if TryStrToInt(sL, iA) then Result := -1 else Result := CompareStr(sL, sR);
end;

//
// GetItemRect、GetHeaderHeight、CtlScrollTo
// 從 Vcl.PositionControl 中複製的一部份
//

// 取得 ListView 指定索引的矩形座標
function GetItemRect(ListView: TCustomListView; Index: Integer; out Rect: TRect): LRESULT;
begin
  Rect.left := LVIR_BOUNDS;
  Result := ListView.Perform(LVM_GETITEMRECT, Index, LPARAM(@Rect));
end;

// 取得 ListView 標題列高度，一般在 Report 模式為大於 0，否則通常為 0。
function GetHeaderHeight(LV: TCustomListView): Integer;
var
  h: THandle;
  R: TRect;
begin
  h := LV.Perform(LVM_GETHEADER, 0, 0);
  if h <> 0 then
    if GetWindowRect(h, R) then
      Exit(R.Height);
  Result := 0;
end;

// 捲動 ListView 並置中至指定索引的物件，如有捲動回傳 True，否則 False。
function CtlScrollTo(ListView: TCustomListView; Index: Integer): Boolean;
var
  si: TScrollInfo;
  TopR, ItemR: TRect;
  ClientRect: TRect;
begin
  Result := False;

  si.cbSize := SizeOf(si);
  si.fMask := SIF_ALL;
  if not GetScrollInfo(ListView.Handle, SB_VERT, si) then Exit;

  GetItemRect(ListView, si.nPos, TopR);
  GetItemRect(ListView, Index, ItemR);

  ClientRect := ListView.ClientRect;

  // 取得標題列高度 (雖 GetHeaderHeight 實際未使用，但為介面靈活性因此保留)
  ClientRect.Top := GetHeaderHeight(ListView);

  if ItemR.Height >= ClientRect.Height then
    ListView.Scroll(0, ItemR.Top - ClientRect.Top)
  else
    ListView.Scroll(0, ItemR.Top + (ItemR.Height div 2) - (ClientRect.Height div 2) + ClientRect.Top);
  Result := True;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  I: Integer;
  N: Integer;
  M: TMonitor;
  SI: TSystemInfo;
begin
  IsLoading := False;
  Closeing := False;
  ViewState := [];
  BaseThread := nil;
  FileStream := nil;
  Zip := nil;
  Decompressor := nil;
  OpenType := _OT_Non;

  ThumbBkColor := Cardinal(ImageList1.BkColor) or $FF000000;

  FillChar(SI, SizeOf(SI), 0);
  GetNativeSystemInfo(SI);
//  Processors := SI.dwNumberOfProcessors;
  ThreadsLimit := GetActiveProcessorCount(ALL_PROCESSOR_GROUPS);
  if ThreadsLimit < 1 then ThreadsLimit := 1;

  ScreenSize.Width  := 0;
  ScreenSize.Height := 0;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    M := Screen.Monitors[I];
    N := M.Width;
    if N > ScreenSize.Width  then ScreenSize.Width  := N;
    N := M.Height;
    if N > ScreenSize.Height then ScreenSize.Height := N;
  end;

  MemBuf := nil;
  Pictures := TPictureList.Create(TComparer<TPictureItem>.Construct(ComparePictureItem));

//  DropFiles := TDropFiles.Create(Self, OnDropFiles);
  ViewTipAdjust;
  ThumbSize := TSize.Create(ImageList1.Width, ImageList1.Height);
  Load7ZipDll;
  InitializeCriticalSection(DecompressorCS);

//  SetPopupMenuString;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  JvThread1.TerminateWaitFor(False);

  if Assigned(Pictures)       then FreeAndNil(Pictures);
  if Assigned(MemBuf)         then FreeAndNil(MemBuf);
  if Assigned(Zip)            then FreeAndNil(Zip);
  if Assigned(Decompressor)   then FreeAndNil(Decompressor);

  DeleteCriticalSection(DecompressorCS);
  Unload7ZipDll;

  if Assigned(FileStream)     then FreeAndNil(FileStream);
  OriginalImage.Close();
end;

procedure TForm1.FormShow(Sender: TObject);
begin
  SplitterMin := Splitter1.MinSize;
  UpdateSplitterMax;
  LoadSetting;
  OldAppMessage := Application.OnMessage;
  Application.OnMessage := OnAppMessage;
end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Timer2.Enabled:= False;
  Timer1.Enabled:= False;
  CloseImages;
  Application.OnMessage := OldAppMessage;
  SaveSetting;
end;

procedure TForm1.OnAppMessage(var Msg: TMsg; var Handled: Boolean);
type
  PCMMouseWheel = ^TCMMouseWheel;
var
  WheelDelta: SmallInt;
begin
  if Assigned(OldAppMessage) then
    OldAppMessage(Msg, Handled);

  if Msg.message <> WM_MOUSEWHEEL then Exit;
  if ListView1.MouseInClient      then Exit;

  WheelDelta := PCMMouseWheel(@Msg.message).WheelDelta;

  if WheelDelta > 0 then
  begin
    TurnPage(_TP_Prev);
    Handled := True;
  end
  else
  if WheelDelta < 0 then
  begin
    TurnPage(_TP_Next);
    Handled := True;
  end;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Shift = [] then
  begin
    case Key of
      VK_ESCAPE: CloseImages;        // Close image.
      VK_LEFT  : TurnPage(_TP_Prev); // Prev image.
      VK_RIGHT : TurnPage(_TP_Next); // Next image.
      VK_F2    : N2.Click;           // Enlarge window by image.
      VK_F3:
      begin
        N1.Click;
//        P := Pictures.Items[iPicture];
//        if P.Image.Status = [] then Exit;
//
//        S := P.Image.Stream;
//        if not Assigned(S)  then Exit;
//
//        ShowImage(_DM_Original);
      end;
      VK_F11:
        N8.Click;
    end;
  end
  else if [ssCtrl] = Shift then
  begin
    case Chr(Key) of
      'E': N4.Click;
      'C': N6.Click;
      'X': N7.Click;
    end;
  end;
end;

procedure TForm1.FormDblClick(Sender: TObject);
begin
  if DisplayMode = _DM_Original then
    ShowImage(_DM_Suitable)
  else
    ShowImage(_DM_Original);
end;

procedure TForm1.ScrollBox1Resize(Sender: TObject);
begin
  ViewSizeTip;
  ViewTipAdjust;
  if not (_VS_SizeChanged in ViewState) then
  begin
    Include(ViewState, _VS_SizeChanged);
    StaticText1.Visible := True;
    Timer1.Enabled := True;
    Timer2.Enabled := True;
  end;
end;

procedure TForm1.ScrollBox1DblClick(Sender: TObject);
begin
  if DisplayMode = _DM_Original then
    ShowImage(_DM_Suitable)
  else
    ShowImage(_DM_Original);
end;

procedure TForm1.SkAnimatedImage1DblClick(Sender: TObject);
begin
  ViewOriginal;
end;

procedure TForm1.ListView1Compare(Sender: TObject; Item1, Item2: TListItem; Data: Integer; var Compare: Integer);
begin
  Compare := Integer(Item1.Data) - Integer(Item2.Data);
end;

procedure TForm1.ListView1InfoTip(Sender: TObject; Item: TListItem; var InfoTip: string);
begin
  if Item.SubItems.Count <= 0 then Exit;

  InfoTip := Item.SubItems.Strings[0];
end;

procedure TForm1.ListView1SelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
begin
  Include(ViewState, _VS_Selecting);
  try
    if Selected and (Item.Index <> iThumbItem) and not (_VS_Turning in ViewState)then
    begin
      iThumbItem := Item.Index;
      iPicture := GetPictureIndex(Item);
      ShowImage;
    end;
  finally
    Exclude(ViewState, _VS_Selecting);
  end;
end;

procedure TForm1.SkAnimatedImage1MouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
label
  NoDrag;
var
  s: string;
begin
  if not ((ssShift in Shift) xor (ssCtrl in Shift)) then
    goto NoDrag;

//  // Check mouse button, if mouse left button only.
//  if not (ssLeft in Shift) or (ssRight in Shift) or (ssMiddle in Shift) then
//    goto NoDrag;

  if iPicture < 0 then                     goto NoDrag;
  if iPicture >= Pictures.Count then       goto NoDrag;
  if DropFileSource1.DragInProgress then   goto NoDrag;
  if DropFileSource1.Files.Count <> 0 then goto NoDrag;

  LastCursor := Mouse.CursorPos;
  if not DragDetectPlus(ScrollBox1.Handle, LastCursor) then goto NoDrag;

  case OpenType of
    _OT_Files:
    begin
      s := DirPath + Pictures.Items[iPicture].Name;
      DropFileSource1.DragTypes := [dtCopy, dtMove];
    end;
    _OT_Compressed:
    begin
      s := SaveFileToTempPath(Pictures.Items[iPicture]);
      DropFileSource1.DragTypes := [dtCopy];
    end
    else goto NoDrag;
  end;

  if s.IsEmpty or not FileExists(s, False) then goto NoDrag;

  DropFileTarget1.Target := nil;
  DropFileSource1.Files.Add(s);
  DropFileSource1.Execute;
  Exit;

NoDrag:
  if (Button = mbLeft) and (DisplayMode = _DM_Original) then
  begin
    LastCursor := Mouse.CursorPos;
    CursorTracking := True;
  end;
end;

procedure TForm1.SkAnimatedImage1MouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    CursorTracking := False;
  end;
  DropFileSource1.Files.Clear;
end;

procedure TForm1.SkAnimatedImage1MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
  Distance: TPoint;
begin
  if CursorTracking then
  begin
    P := Mouse.CursorPos;
    if P <> LastCursor then
    begin
      Distance := LastCursor - P;
      LastCursor := P;

      if Distance.X <> 0 then
        ScrollBox1.HorzScrollBar.Position := ScrollBox1.HorzScrollBar.Position + Distance.X;
      if Distance.Y <> 0 then
        ScrollBox1.VertScrollBar.Position := ScrollBox1.VertScrollBar.Position + Distance.Y;
    end;
  end;
end;

procedure TForm1.DropFileTarget1Drop(Sender: TObject; ShiftState: TShiftState; APoint: TPoint; var Effect: Integer);
begin
  try
    TThread.Synchronize(nil, procedure
    var
      FilePath, Ext: string;
    begin
      if DropFileSource1.DragInProgress   then Exit;
      if DropFileSource1.Files.Count  > 0 then Exit;
      if DropFileTarget1.Files.Count <> 1 then Exit;
      CloseImages;

      FilePath := DropFileTarget1.Files[0];
      if FileExists(FilePath, False) then
      begin
        Ext := ExtractFileExt(FilePath);
        if CheckExtensionOfCompressed(Ext) then
        begin
          DirPath := FilePath;
          if Is7ZipLoaded or (CompareText(Ext, CompressedExtNames[0]) = 0) then
            OpenImagesFormCompressed(FilePath);
        end
        else
        begin
          DirPath := ExtractFilePath(FilePath);
          OpenImagesFormFiles(DirPath);
        end;
      end
      else
      begin
        if not DirectoryExists(FilePath, False) then Exit;

        DirPath := IncludeTrailingPathDelimiter(FilePath);
        FilePath := '';
        OpenImagesFormFiles(DirPath);
      end;

      if Pictures.Count = 0 then Exit;

      iThumbItem := -1;
      iPictureOld := -1;
      iPicture := PictureIndexOfFileName(ExtractFileName(FilePath));

      BaseThread := JvThread1.Execute(nil);
      BaseThread.Start;

      ShowImage(iPicture);
      FocusWindows;
    end);
  finally
    if (Effect = DROPEFFECT_MOVE) then Effect := DROPEFFECT_NONE;
  end;
end;

procedure TForm1.DropFileTarget1DragOver(Sender: TObject; ShiftState: TShiftState; APoint: TPoint; var Effect: Integer);
begin
  TThread.Synchronize(nil, procedure
  begin
    DropFileTarget1.Files.Clear;
  end);
end;

procedure TForm1.DropFileSource1GetDragImage(Sender: TObject;
  const DragSourceHelper: IDragSourceHelper; var Handled: Boolean);
var
  Pt: TPoint;
  h: HWND;
begin
  if GetCursorPos(Pt) then
  begin
    TThread.Synchronize(nil, procedure
    begin
      h := ScrollBox1.Handle;
    end);
    Handled:= Succeeded(DragSourceHelper.InitializeFromWindow(
      h, Pt, TCustomDropSource(Sender) as IDataObject));
  end;
end;

procedure TForm1.DropFileSource1AfterDrop(Sender: TObject; DragResult: TDragResult; Optimized: Boolean);
begin
  TThread.Synchronize(nil, procedure
  var
    Filename: string;
    HintTitle, HintMsg: string;
  begin
    if DropFileSource1.Files.Count <= 0 then Exit;

    Filename := DropFileSource1.Files[0];

    case OpenType of
      _OT_Compressed:
        if string.StartsText(GetAppTempDir, Filename) then
          if FileExists(Filename, False) then
            DeleteFile(Filename);
    end;

    case DragResult of
      drDropCopy, drDropMove: ;
      else Exit;
    end;

    case OpenType of
      _OT_Files:
      case DragResult of
        drDropCopy:   HintTitle := hintCopyFile;
        drDropMove:   HintTitle := hintMoveFile;
      end;
      _OT_Compressed: HintTitle := hintExtractFiles;
      else Exit;
    end;
    JvBalloonHint1.UseBalloonAsApplicationHint := True;
    try
      case OpenType of
      _OT_Files:      HintMsg := hintSource + sLineBreak + IncludeTrailingPathDelimiter(DirPath) + Filename;
      _OT_Compressed: HintMsg := hintSource + DirPath + sLineBreak +
                                 hintExtract + ExtractFileName(Filename);
      end;
      JvBalloonHint1.ActivateHintPos(nil, LastCursor, HintTitle, HintMsg, 2000);
    finally
      JvBalloonHint1.UseBalloonAsApplicationHint := False;
    end;
    DropFileSource1.Files.Clear;
    DropFileTarget1.Target := ScrollBox1;
  end);
end;

procedure TForm1.Splitter1CanResize(Sender: TObject; var NewSize: Integer; var Accept: Boolean);
var
  Splitter: TSplitter ABSOLUTE Sender;
  N: Integer;
begin
  if NewSize > SplitterMax then Accept := False;

  N := GetSplitterCurr;
  if (NewSize > SplitterMin) and (N < SplitterMin) then
    if Splitter.MinSize > SplitterMin then Splitter.MinSize := SplitterMin;
end;

procedure TForm1.Splitter1Moved(Sender: TObject);
var
  Splitter: TSplitter ABSOLUTE Sender;
begin
  if ListView1.Width > SplitterMin then
  begin
    Splitter.MinSize := SplitterMin;
    Splitter.Tag := ListView1.Width;
  end
  else
  begin
    Splitter.MinSize := TSplitter(Sender).Tag;
  end;

  SettingChange;
end;

procedure TForm1.SettingChange;
begin
  if Self.Showing then SettingChanged := True;
end;

procedure TForm1.UpdateSplitterMax;
begin
  SplitterMax := Self.ClientWidth - ScrollBox1.Constraints.MinWidth -
                 (ScrollBox1.Width - ScrollBox1.ClientWidth) - Splitter1.Width;
end;

function TForm1.GetSplitterCurr: Integer;
begin
  Result := Splitter1.Parent.ClientWidth - Splitter1.Left - Splitter1.Width;
end;

procedure TForm1.SplitterTo(X, Y: Integer);
var
  A, B: Cardinal;
  function GetPointCode(X, Y: Integer): Cardinal; inline;
  begin
    Result := (Y shl 16) or X;
  end;
begin
  A := GetPointCode(Splitter1.Left, Splitter1.Top);
  Splitter1.Perform(WM_LBUTTONDOWN, MK_LBUTTON, A);

  B := GetPointCode(X, Y);
  if A <> B then Splitter1.Perform(WM_MOUSEMOVE, MK_LBUTTON, B);
  Splitter1.Perform(WM_LBUTTONUP, MK_LBUTTON, B);
end;

procedure TForm1.SplitterTo(Value: Integer);
begin
  if Splitter1.Align in [alLeft, alRight] then
    SplitterTo(Value, 0)
  else
    SplitterTo(0, Value);
end;

procedure TForm1.Timer1Timer(Sender: TObject);
var
  b: Boolean;
begin
  b := False;
  if _VS_ImageWating in ViewState then
  begin
    Exclude(ViewState, _VS_ImageWating);
    if iPicture <> iPictureOld then
      Caption := Format('Wating %s [%d/%d] ...', [Loading, iPicture + 1, Pictures.Count])
    else
      Caption := Format('Loading %s [%d/%d] ...', [Loading, iPicture + 1, Pictures.Count]);

    b := True;
  end;

  if _VS_SizeChanged in ViewState then
  begin
    Exclude(ViewState, _VS_SizeChanged);
    b := True;
  end;

  if b then Exit;

  if ListView1.Items.Count = 0 then
  begin
    Exit;
  end;

  TTimer(Sender).Enabled := False;
  if ListView1.ItemIndex < 0 then
    ListView1.ItemIndex := 0
  else
    ShowImage;
end;

procedure TForm1.Timer2Timer(Sender: TObject);
begin
  if not (_VS_Resizing in ViewState) then
  begin
    StaticText1.Visible := False;
    TTimer(Sender).Enabled := False;
  end;
end;

procedure TForm1.PopupMenu1Popup(Sender: TObject);
begin
  N4.Enabled := OpenType <> _OT_Non;
  N6.Enabled := OpenType <> _OT_Non;
  N7.Enabled := OpenType = _OT_Files;
end;

// 切換 原始/最佳 大小
// Toggle original/best size.
procedure TForm1.N1Click(Sender: TObject);
var
  Size: TSize;
  Point: TPoint;
begin
  if not GetCurrentImageSize(Size) then Exit;

  Point := PopupMenu1.PopupPoint;
  if (Point.X < 0) or (Point.X > Size.Width)  then Point.X := 0;
  if (Point.Y < 0) or (Point.Y > Size.Height) then Point.Y := 0;

  ViewOriginal(Point);
end;

// 依影像放大視窗
// Enlarge window by image.
procedure TForm1.N2Click(Sender: TObject);
var
  SizeF, SizeI, Size: TSize;
  R, M: TRect;
begin
  if not GetCurrentImageSize(SizeI) then Exit;

  SizeF := TSize.Create(Self.Width - Self.ClientWidth, Self.Height - Self.ClientHeight);
  M := Monitor.BoundsRect;
  GetReduceSize(M.Width - SizeF.Width, M.Height - SizeF.Height, SizeI.Width, SizeI.Height, True, Size);

  Size := Size + SizeF;
  Size.Width := Size.Width + Splitter1.Width + ListView1.Width;
  if Size.Width  > Monitor.Width  then Size.Width  := M.Width;
  if Size.Height > M.Height then Size.Height := M.Height;

  R := TRect.Create(Self.Left, Self.Top, Size.Width + Self.Left, Size.Height + Self.Top);

  if R.Right > M.Right then
  begin
    R.Left := R.Left - (R.Right - M.Right);
    R.Right := M.Right;
  end;

  if R.Left < M.Left then
  begin
    R.Right := R.Right + (M.Left - R.Left);
    R.Left := M.Left;
  end;

  if R.Bottom > M.Bottom then
  begin
    R.Top := R.Top - (R.Bottom - M.Bottom);
    R.Bottom := M.Bottom;
  end;

  if R.Top < M.Top then
  begin
    R.Bottom := R.Bottom + (M.Top - R.Top);
    R.Top := M.Top;
  end;

  Self.SetBounds(R.Left, R.Top, R.Width, R.Height);
end;

procedure TForm1.N4Click(Sender: TObject);
begin
  case OpenType of
    _OT_Files:
    begin
      if (iPicture >= 0) and (iPicture < Pictures.Count) then
        BrowseByExplorer(DirPath, Pictures.Items[iPicture].Name, _FEO_All);
    end;
    _OT_Compressed:
      BrowseByExplorer(ExtractFileDir(DirPath), ExtractFileName(DirPath), _FEO_All);
  end;
end;

procedure TForm1.N6Click(Sender: TObject);
begin
  case OpenType of
    _OT_Files, _OT_Compressed: DoCopyFileToClipboard(False);
  end;
end;

procedure TForm1.N7Click(Sender: TObject);
begin
  case OpenType of
    _OT_Files: DoCopyFileToClipboard(True);
  end;
end;

procedure TForm1.N8Click(Sender: TObject);
begin
  if Self.BorderStyle = bsNone then
    Self.BorderStyle := bsSizeable
  else
    Self.BorderStyle := bsNone;
end;

procedure TForm1.ViewTipMode(bBlatant: Boolean);
begin
  if bBlatant then
    StaticText1.BorderStyle := sbsSingle
  else
    StaticText1.BorderStyle := sbsNone;
end;

procedure TForm1.ViewTipAdjust(bCentral: Boolean);
begin
  if bCentral then
  begin
    StaticText1.Left := ScrollBox1.Left + (ScrollBox1.ClientWidth - StaticText1.Width) div 2;
    StaticText1.Top := ScrollBox1.Top + (ScrollBox1.ClientHeight - StaticText1.Height) div 2;
  end
  else
  begin
    StaticText1.Left := ScrollBox1.Left + ScrollBox1.ClientWidth - StaticText1.Width;
    StaticText1.Top := ScrollBox1.Top + ScrollBox1.ClientHeight - StaticText1.Height;
  end;
end;

procedure TForm1.ViewSizeTip;
begin
  StaticText1.Caption := Format('%u x %u ', [Self.ClientWidth, Self.ClientHeight]);
end;

procedure TForm1.WndProc(var Message: TMessage);
begin
  inherited;
  case Message.Msg of
    WM_ENTERSIZEMOVE:
    begin
      Include(ViewState, _VS_Resizing);
    end;
    WM_EXITSIZEMOVE:
    begin
      Exclude(ViewState, _VS_Resizing);
      UpdateSplitterMax;
      Timer2.Enabled := True;
    end;
  end;
end;

procedure TForm1.FocusWindows;
var
  Param: Integer;
begin
  if IsIconic(Application.Handle) then
    ShowWindow(Application.Handle, SW_RESTORE)
  else
  begin
    Param := 0;
    SystemParametersInfo(SPI_SETFOREGROUNDLOCKTIMEOUT, 0, Param, SPIF_SENDCHANGE);
    SetForegroundWindow(Application.MainForm.Handle);
  end;
end;

procedure TForm1.SetLayoutSize(Size: TSize);
var
  P: TPoint;
begin
  P.X := ScrollBox1.ClientWidth  - Size.Width;
  P.Y := ScrollBox1.ClientHeight - Size.Height;
  if P.X < 0 then P.X := 0;
  if P.Y < 0 then P.Y := 0;

  SkAnimatedImage1.SetBounds(
    P.X shr 1 - ScrollBox1.HorzScrollBar.Position,
    P.Y shr 1 - ScrollBox1.VertScrollBar.Position,
    Size.Width, Size.Height);
//  ScrollBox1.Update;
end;

procedure TForm1.ShowTip(const Text: string; Seconds: Byte; Color: TColor);
begin
  StaticText1.Caption := Text;
  ViewTipMode(True);
  ViewTipAdjust(True);
  StaticText1.Show;
  Timer2.Interval := Seconds * 1000;
  Timer2.Enabled := True;
end;

procedure TForm1.ShowLoadingInfo;
var
  I: Integer;
begin
  I := iPicture;
  Caption := Format('%s[%u/%u] %s << %s', [Loading, I + 1, Pictures.Count, Pictures.Names[I], Title]);
end;

// 取得目前影像的大小
function TForm1.GetCurrentImageSize(out Size: TSize): Boolean;
var
  Image: TImageItem;
begin
  if (Pictures.Count <= 0) or (iPicture < 0) or (iPicture >= Pictures.Count) then
    Exit(False);

  Image := Pictures.GetImageItem(iPicture);
  Size := Image.OriginalDimensions;
  Result := True;
end;

function TForm1.GetReduceSize(MaxWidth, MaxHeight, Width, Height: Integer; Inward: Boolean; out Size: TSize): Boolean;
var
  Scaling: TSizeF;
  Straight: Boolean;
begin
  Result := (Width > MaxWidth) or (Height > MaxHeight);
  if Result then
  begin
    Scaling.cx := MaxWidth  / Width;
    Scaling.cy := MaxHeight / Height;

    Straight := Inward xor (Scaling.cx > Scaling.cy);
    if Straight then
    begin
      if Scaling.cx < 1.0 then
      begin
        Size.Width := MaxWidth;
        Size.Height := Trunc(Scaling.cx * Height);
        Exit(True);
      end;
    end
    else
    begin
      if Scaling.cy < 1.0 then
      begin
        Size.Width := Trunc(Scaling.cy * Width);
        Size.Height := MaxHeight;
        Exit(True);
      end;
    end;
  end;

  Size.cx := Width;
  Size.cy := Height;
  Result := False;
end;

function TForm1.GetReduceSize(MaxSize, CurrSize: TSize; Inward: Boolean; out Size: TSize): Boolean;
begin
  Result := GetReduceSize(MaxSize.Width, MaxSize.Height, CurrSize.Width, CurrSize.Height, Inward, Size);
end;

function TForm1.GetReduceSize(Width, Height: Integer; out Size: TSize): Boolean;
begin
  Result := GetReduceSize(ScreenSize.Width, ScreenSize.Height, Width, Height, False, Size);
end;

function TForm1.GetReduceSize(CurrSize: TSize; out Size: TSize): Boolean;
begin
  Result := GetReduceSize(ScreenSize, CurrSize, False, Size);
end;

function TForm1.GetReduceInView(const PicItem: TPictureItem; Inward: Boolean; out Size: TSize): Boolean;
begin
  Result := GetReduceSize(ScrollBox1.ClientWidth, ScrollBox1.ClientHeight,
              PicItem.Image.StreamDimensions.Width,
              PicItem.Image.StreamDimensions.Height,
              True, Size);
end;

function TForm1.SaveFileToTempPath(const PictureItem: TPictureItem): string;
var
  TempDir, Filename: string;
  Stream: TFileStream;
  ImageItem: TImageItem;
begin
  Result := '';
  TempDir := GetAppTempDir;
  if not DirectoryExists(TempDir, False) then
    TDirectory.CreateDirectory(TempDir);

  Filename := TempDir + ExtractFileName(Pictures.Items[iPicture].Name);

  // Create a file, if the file exists, open it in write mode to override the file.
  Stream := TFileStream.Create(Filename, fmCreate, fmShareDenyWrite);
  if not Assigned(Stream) then Exit;
  try
    Stream.Seek(0, soBeginning);
    FillChar(ImageItem, SizeOf(TImageItem), 0);
    if LoadFile(PictureItem, ImageItem, _LM_Original, Stream) then
      Result := Filename;
  finally
    Stream.Free;
  end;
end;

procedure CopyStream(Source, Target: TStream; Size: UInt32); inline;
begin
  Target.Size := Size;
  Target.Position := 0;
  Target.CopyFrom(Source, Size);
end;

procedure LoadGifFromStream(Source: TStream; Gif: TGIFImage); inline;
begin
  Source.Position := 0;
  Gif.LoadFromStream(Source);
end;

function TForm1.SkiaResizeImage(const ASource, ADest: TStream; ANewSize: TSize; AEncoded: TSkEncodedImageFormat; AQuality: Integer): Boolean;
var
  SourceImage: ISkImage;
  Surface   : ISkSurface;
  ImageCanvas: ISkCanvas;
  ResizedImg: ISkImage;
begin
  Result := False;

  if not Assigned(ASource) or not Assigned(ADest) then
    Exit;

  ASource.Position := 0;
  SourceImage := TSkImage.MakeFromEncodedStream(ASource);

  // 建立新畫布
  Surface := TSkSurface.MakeRaster(ANewSize.Width, ANewSize.Height);
  if Surface = nil then
    Exit;
  try
    ImageCanvas := Surface.Canvas;
    try
      ImageCanvas.Clear(TAlphaColors.Null); // 清除畫布

      // 轉繪
      ImageCanvas.DrawImageRect(
        SourceImage,
        TRectF.Create(0, 0, SourceImage.Width, SourceImage.Height), // 來源大小
        TRectF.Create(0, 0, ANewSize.Width, ANewSize.Height),       // 目標大小
        TSkSamplingOptions.High                                     // 品質
      );
    finally
      ImageCanvas := nil;
    end;

    ResizedImg := Surface.MakeImageSnapshot; // 獲得畫布影像
    try
      // 編碼成指定格式
      Result := ResizedImg.EncodeToStream(ADest, AEncoded, AQuality);
    finally
      ResizedImg := nil;
    end;
  finally
    Surface := nil;
  end;
end;

function TForm1.SkiaResizeImage(const ASource, ADest: TStream; ANewSize: TSize): Boolean;
begin
  Result := SkiaResizeImage(ASource, ADest, ANewSize, DefaultOptimalEncoded, DefaultOptimalQuality);
end;

function TForm1.SkiaResizeToBitmap(const ASource: TStream; var ADestBitmap: TBitmap; ANewSize: TSize; ABackgroundColor: TAlphaColor): Boolean;
var
  SourceImage: ISkImage;
  Surface    : ISkSurface;
  ImageCanvas: ISkCanvas;
  ResizedImg : ISkImage;
  ImageInfo  : TSkImageInfo;
  TargetSize : TSize;
  Offset: TPoint;
  b : Boolean;
  I: Integer;
begin
  Result := False;

  if not Assigned(ASource) then
    Exit;

  if Assigned(ADestBitmap) then
    Exit;

//  if (ANewSize.Width <= 0) or (ANewSize.Height <= 0) then
//    Exit;

  ASource.Position := 0;
  SourceImage := TSkImage.MakeFromEncodedStream(ASource);
  if SourceImage = nil then
    Exit;

  // 建立畫布
  Surface := TSkSurface.MakeRaster(ANewSize.Width, ANewSize.Height);
  if Surface = nil then
    Exit;

  ImageCanvas := Surface.Canvas;
  ImageCanvas.Clear(ABackgroundColor);

  // 計算目標尺寸（不超出畫布）
  b := GetReduceSize(
    ANewSize.Width,
    ANewSize.Height,
    SourceImage.Width,
    SourceImage.Height,
    True,
    TargetSize
  );

  // 計算畫布上的整數置中座標
  Offset.X := (ANewSize.Width - TargetSize.Width) div 2;
  Offset.Y := (ANewSize.Height - TargetSize.Height) div 2;

  // 根據是否需要縮放選擇最佳繪製方式
  if b then
  begin
    // 大於目標尺寸，進行高品質縮小繪製
    ImageCanvas.DrawImageRect(
      SourceImage,
      TRectF.Create(0, 0, SourceImage.Width, SourceImage.Height),
      TRectF.Create(Offset.X, Offset.Y, Offset.X + TargetSize.Width, Offset.Y + TargetSize.Height),
      TSkSamplingOptions.High
    );
  end
  else
  begin
    // 小於或等於目標尺寸，直接繪製原圖
    ImageCanvas.DrawImage(SourceImage, Offset.X, Offset.Y);
  end;

  ResizedImg := Surface.MakeImageSnapshot;
  if ResizedImg = nil then
    Exit;

  // 輸出為 32 位元預乘 Alpha 的 TBitmap
  ADestBitmap := TBitmap.Create(ANewSize.Width, ANewSize.Height);
  try
    ADestBitmap.Canvas.Lock;
    try
      ADestBitmap.PixelFormat := pf32bit;
      ADestBitmap.AlphaFormat := afPremultiplied;

      ImageInfo := TSkImageInfo.Create(ANewSize.Width, 1,
                                       TSkColorType.BGRA8888, TSkAlphaType.Premul);
      for I := 0 to ANewSize.Height - 1 do
      begin
        b := ResizedImg.ReadPixels(ImageInfo, ADestBitmap.ScanLine[I],
                                   ANewSize.Width * 4, 0, I);
        if not b then Exit;
      end;
      Result := True;
    finally
      ADestBitmap.Canvas.Unlock;
    end;
  except on E: Exception do
    if Assigned(ADestBitmap) then
      ADestBitmap.Free;
  end;
end;

function TForm1.SkiaResizeToBitmap(const ASource: TStream; var ADestBitmap: TBitmap; ANewSize: TSize): Boolean;
begin
  Result := SkiaResizeToBitmap(ASource, ADestBitmap, ANewSize, ThumbBkColor);
end;

function TForm1.LoadImage(var ImageItem: TImageItem; Source: TStream; Mode: TFileLoadMode): Boolean;
var
  Data: TMemoryStream;
  OptimalImage: TMemoryStream;
  Codec: ISkCodec;
  Animation: ISkAnimationCodecPlayer;
  Size: TSize;
begin
  Result := False;

  if not Assigned(Source) then
  begin
{$IFDEF DEBUG}
    DbgMsg('TForm1.TImageItem.Load(nil).');
{$ENDIF DEBUG}
    Exit;
  end;
  if ImageItem.Loaded then
  begin
{$IFDEF DEBUG}
    DbgMsg('TImageItem does not appear to be empty.');
{$ENDIF DEBUG}
    Exit;
  end;
  if Source.Size < MinimumRawDataBytes then
  begin
{$IFDEF DEBUG}
    DbgMsg('AStream[%u byte] does not meet the minimum length %u byte requirement.', [Source.Size, MinimumRawDataBytes]);
{$ENDIF DEBUG}
    Exit;
  end;

  try
    Data := ImageItem.Stream;
    if not (Data is TMemoryStream) then
      FreeAndNil(Data);
    if not Assigned(Data) then
      Data := TMemoryStream.Create;

    Data.LoadFromStream(Source);
    try
      Data.Position := 0;
      Codec := TSkCodec.MakeFromStream(Data);
    except on E: Exception do
      Codec := nil;
    end;
    if Codec = nil then
      Exit;

    ImageItem.Status := [_PIT_Effective];
    ImageItem.Format := Codec.EncodedImageFormat;
    ImageItem.OriginalDimensions := Codec.Dimensions;

    case Codec.EncodedImageFormat of
      TSkEncodedImageFormat.GIF,
      TSkEncodedImageFormat.WEBP,
      TSkEncodedImageFormat.KTX,
      TSkEncodedImageFormat.HEIF:
      begin
        try
          Data.Position := 0;
          Animation := TSkAnimationCodecPlayer.MakeFromStream(Data);
        except on E: Exception do
          Animation := nil;
        end;
        if Animation <> nil then
          if Animation.Duration > 0 then
            Include(ImageItem.Status, _PIT_Animation);
      end;
    end;

    if Mode = _LM_AdjustInScreen then
    begin
      // 當圖檔 非多畫格 並且 大於最大螢幕大小 時縮小至最大螢幕大小。
      if not (_PIT_Animation in ImageItem.Status) and GetReduceSize(ImageItem.OriginalDimensions, Size) then
      begin
        OptimalImage := TMemoryStream.Create;
        try
          if SkiaResizeImage(Data, OptimalImage, Size) then
          begin
            FreeAndNil(Data);
            Data := OptimalImage;
            OptimalImage := nil;
            ImageItem.StreamDimensions := Size;
            Include(ImageItem.Status, _PIT_Buffered);
            Include(ImageItem.Status, _PIT_Optimized);
          end;
        finally
          if Assigned(OptimalImage) then
            FreeAndNil(OptimalImage);
        end;
      end;
    end;

    if Assigned(Data) and (ImageItem.Stream <> Data) then
    begin
      ImageItem.Stream := Data;
      if ImageItem.StreamDimensions.IsZero then
        ImageItem.StreamDimensions := ImageItem.OriginalDimensions;
      Include(ImageItem.Status, _PIT_Buffered);
    end;
    Result := True;
  finally
    Codec := nil;
    Animation := nil;

    // 當資訊無法取得時 Self.Stream 不會設定為 Data，表示 Data 不會輸出，
    // 因此需要退出函數前釋放已不需要的 Data。
    if ImageItem.Stream <> Data then
      Data.Free;
  end;
end;


function TForm1.LoadFile(const FileItem: TPictureItem; var ImageItem: TImageItem; Mode: TFileLoadMode; Buffer: TStream): Boolean;
var
  Stream: TStream;
  DataStream: TStream;
  Header: TZipHeader;
  CompressionItem: TJclCompressionItem;
begin
  Result := False;
  if Assigned(Buffer) and (Buffer is TMemoryStream) then
    DataStream := Buffer
  else
    DataStream := TMemoryStream.Create;
  try
    try
      case OpenType of
        _OT_Files:
        begin
          if (not Assigned(Buffer)) or (Buffer is TMemoryStream) then
            TMemoryStream(DataStream).LoadFromFile(DirPath + FileItem.Name)
          else if Buffer is TFileStream then
          begin // 當類別是 TFileStream 時則表示是輸出至檔案，所以這裡是複製。
            // 這裡在其他部分完成後應要再次檢視是否有必要留存，
            // 因為有違程式讀入與儲存運作邏輯清晰度，就是在 Load 函數中卻執行存檔。
            TMemoryStream(DataStream).LoadFromFile(DirPath + FileItem.Name);
            Buffer.Write(TMemoryStream(DataStream).Memory^, DataStream.Size);
          end
          else
            raise Exception.CreateFmt('Unknown stream class "%s".', [DataStream.ClassName]);
        end;
        _OT_Compressed:
        begin
          EnterCriticalSection(DecompressorCS);
          try
            if Is7ZipLoaded then
            begin // 當 7Zip 函數庫已載入，使用 7Zip 解壓縮介面
              DataStream.Size := 0;
              DataStream.Position := 0;

              CompressionItem := Decompressor.Items[FileItem.ID];
              try
                CompressionItem.Stream := DataStream;
                CompressionItem.Selected := True;

                Decompressor.ExtractSelected();
              finally
                CompressionItem.Stream := nil;
                CompressionItem.Selected := False;
              end;
            end
            else
            begin // 當沒有 7Zip 函數庫時，使用系統 Zip 解壓縮介面
              try
                Zip.Read(FileItem.ID, Stream, Header); // 取得壓縮檔中目標資料串流
                CopyStream(Stream, DataStream, Header.UncompressedSize); // 解碼(解壓縮)資料
              finally
                // 由 Zip.Read 中建立傳出的 Stream 是一個包裝著解碼介面的 Object class，
                // 雖不是資料本身，但仍然是 Object class 有占用記憶體空間，也是需要釋放的。
                if Assigned(Stream) then FreeAndNil(Stream);
              end;
            end;
          finally
            LeaveCriticalSection(DecompressorCS);
          end;
        end;
        else
        begin
          Exit;
        end;
      end;
      if DataStream is TMemoryStream then
        if not LoadImage(ImageItem, DataStream, Mode) then
          Exit;
      Result := True;
    except
      on E: Exception do
      begin
{$IFDEF DEBUG}
        DbgMsg('Load [%d] failure: %s' + sLineBreak + '%s', [FileItem.ID, FileItem.Name, E.Message]);
{$ENDIF DEBUG}
        Exit;
      end;
    end;
  finally
    if Assigned(Buffer) then
    begin
      if Buffer is TMemoryStream then
        TMemoryStream(Buffer).SetSize(0);
    end
    else
      FreeAndNil(DataStream);
  end;
//  Result := (ImageItem.Mode <> _PIT_OBJ) and Assigned(ImageItem.Slot.Obj);
end;

function TForm1.LoadPicture(Index: Integer): Boolean;
var
  PicItem: TPictureItem;
  Image: TImageItem;
  Thumbnail: TBitmap;
  iThumbnail: Integer;
  Item: TListItem;
  B: Boolean;
begin
  Result := False;

  FillChar(Image, SizeOf(TImageItem), 0);

  TThread.Synchronize(BaseThread, procedure
  begin
    ShowLoadingInfo;
    PicItem := Pictures.Items[Index];
  end);

  if PicItem.Image.Loaded then
  begin
{$IFDEF DEBUG}
    DbgMsg('Image field %d is occupied.', [PicItem.ID]);
{$ENDIF DEBUG}
    Exit;
//    raise Exception.CreateFmt('Image field %d is occupied.', [PicItem.ID]);
  end;

  if not LoadFile(PicItem, Image, _LM_AdjustInScreen, MemBuf) then
  begin
{$IFDEF DEBUG}
    DbgMsg('Image[%d]: %s loading failed.', [PicItem.ID, PicItem.Name]);
{$ENDIF DEBUG}
    Exit;
//    raise Exception.CreateFmt('Image[%d]: %s loading failed.', [PicItem.ID, PicItem.Name]);
  end;

  Thumbnail := nil;
  iThumbnail := -1;
  try
    B := SkiaResizeToBitmap(Image.Stream, Thumbnail, ThumbSize);
    if B and Assigned(Thumbnail) then
    begin
      iThumbnail := ImageList_Add(ImageList1.Handle, Thumbnail.Handle, 0);
    end
    else
    begin
{$IFDEF DEBUG}
      DbgMsg('Image[%d]: %s thumbnail failed.', [PicItem.ID, PicItem.Name]);
{$ENDIF DEBUG}
    end;

    TThread.Synchronize(BaseThread, procedure
    begin
      PicItem.Image := Image;
      Pictures.Items[Index]:= PicItem;
      FillChar(Image, SizeOf(TImageItem), 0);

      ListView1.Items.BeginUpdate;
      try
        Item := ListView1.Items.Add;
        Item.Data := Pointer(NativeInt(Index));
        Pictures.ThumbItem[Index] := Item;
        Item.ImageIndex := iThumbnail;
        Item.Caption := IntToStr(Index + 1);
        Item.SubItems.Add(PicItem.Name);
  //      DbgMsg('Add thumbnail[%d]: ImageList %d, ListView %d', [Index, iThumbnail, Item.Index]);
      finally
        ListView1.Items.EndUpdate;
      end;
    end);

    Result := True;
  finally
    if Assigned(Thumbnail) then
      FreeAndNil(Thumbnail);

    if Image.Loaded then
      Image.Close();
  end;
end;

procedure TForm1.SetTimerImageWating;
begin
  Include(ViewState, _VS_ImageWating);
  Timer1.Enabled := True;
end;

function TForm1.ShowImage(Index: TPictureIndex; Mode: TDisplayMode): Boolean;
var
  Size: TSize;
  b: Boolean;
  PicItem: TPictureItem;
begin
  Result := False;
  if Index <> iPicture then Exit;
  if Index < 0 then Exit;
  if Closeing  then Exit;

  try
    FillChar(PicItem, SizeOf(PicItem), 0);
    PicItem := Pictures.Items[Index];
  except on E: Exception do
    begin
{$IFDEF DEBUG}
      DbgMsg('Item[%d/%d]: ' + sLineBreak + '%s', [Index + 1, Pictures.Count, E.Message]);
{$ENDIF DEBUG}
      Exit;
    end;
  end;

  if not PicItem.Image.Loaded then
  begin
    SetTimerImageWating;
    Exit;
  end;

  if ListView1.Items.Count = 0 then Exit;

  OriginalImage.Close();

  SkAnimatedImage1.LockDrawing;
  try
    if (Mode = _DM_Original) and not(_PIT_Animation in PicItem.Image.Status) then
    begin
      if LoadFile(PicItem, OriginalImage, _LM_Original, nil) then
      begin
        DisplayMode := Mode;
      end
      else
      begin
        case OpenType of
          _OT_Files, _OT_Compressed:
          begin
            ShowMessageFmt(msgUnableLoadImage, [IncludeTrailingPathDelimiter(DirPath) + PicItem.Name]);
          end;
          else ShowMessage(msgUnableOpenFile);
        end;
        Exit;
      end;

      SkAnimatedImage1.Source := nil;
      SetLayoutSize(OriginalImage.OriginalDimensions);

      OriginalImage.Stream.Position := 0;
      SkAnimatedImage1.LoadFromStream(OriginalImage.Stream);

      ShowLoadingInfo;
      Exit(True);
    end;

    GetReduceInView(PicItem, True, Size);
    SkAnimatedImage1.Source := nil;
    SetLayoutSize(Size);

    PicItem.Image.Stream.Position := 0;
    SkAnimatedImage1.LoadFromStream(PicItem.Image.Stream);
  finally
    SkAnimatedImage1.UnlockDrawing(True);
    ScrollBox1.Refresh;
  end;

  if SkAnimatedImage1.Animation <> nil then
  begin
    SkAnimatedImage1.Animation.Enabled := True;
    SkAnimatedImage1.Animation.Start;
  end;

  DisplayMode := Mode;
  ShowLoadingInfo;
  iPictureOld := Index;
  Result := True;
end;

function TForm1.ShowImage(Index: TItemIndex; Mode: TDisplayMode): Boolean;
begin
  Result := ShowImage(GetPictureIndex(Index), Mode);
end;

function TForm1.ShowImage(Mode: TDisplayMode): Boolean;
begin
  if Assigned(Pictures) then
    Result := ShowImage(iPicture, Mode)
  else
    Result := False;
end;

function TForm1.ShowImage: Boolean;
begin
  Result := ShowImage(DisplayMode);
end;

procedure TForm1.ViewOriginal(const Point: TPoint);
var
  RP: TPoint;
  W, H: Integer;
  Scale: Single;
  ScrollClient: TSize;
begin
  W := SkAnimatedImage1.Width;
  H := SkAnimatedImage1.Height;

  if DisplayMode = _DM_Original then
    ShowImage(_DM_Suitable)
  else
    ShowImage(_DM_Original);

  if W > H then
    Scale := SkAnimatedImage1.Width / W
  else
    Scale := SkAnimatedImage1.Height / H;

  ScrollClient := ScrollBox1.ClientRect.Size;

  RP.X := Round(Point.X * Scale) - (ScrollClient.Width shr 1);
  RP.Y := Round(Point.Y * Scale) - (ScrollClient.Height shr 1);

  ScrollBox1.HorzScrollBar.Position := RP.X;
  ScrollBox1.VertScrollBar.Position := RP.Y;
end;

procedure TForm1.ViewOriginal;
begin
  ViewOriginal(SkAnimatedImage1.ScreenToClient(Mouse.CursorPos));
end;

procedure TForm1.TurnPage(Turn: TTurnPage);
var
  ListCount: Integer;
  I, J: Integer;
  ThumbItem: TListItem;
  LVItem: TLVItem;
begin
  Include(ViewState, _VS_Turning);
  try
    ListCount := ListView1.Items.Count;
    I := iThumbItem;
{$IFDEF DEBUG}
    DbgMsg('Scroll %d/%d.', [I, ListCount]);
{$ENDIF DEBUG}
    if ListCount < 1  then Exit;
//    if I >= ListCount then Exit;
    case Turn of
      _TP_First: I := 0;
      _TP_Last: I := ListCount - 1;
      _TP_Prev: if I < 1 then I := ListCount - 1 else Dec(I);
      _TP_Next: if I >= (ListCount - 1) then I := 0 else Inc(I);
      else Exit;
    end;
    J := GetPictureIndex(I);
    ThumbItem := Pictures.ThumbItem[J];
    if not Assigned(ThumbItem) then
      Exit
    else
      if ListView1.Items.IndexOf(ThumbItem) < 0 then Exit;
    iThumbItem := I;
    IPicture := J;
{$IFDEF DEBUG}
    DbgMsg('Scroll to %d.', [iThumbItem]);
{$ENDIF DEBUG}
    CtlScrollTo(ListView1, I);
    LVItem.stateMask := LVIS_SELECTED or LVIS_FOCUSED;
    LVItem.state     := LVIS_SELECTED or LVIS_FOCUSED;
    ListView1.Perform(LVM_SETITEMSTATE, I, LPARAM(@LVItem));
    ShowImage;
  finally
    Exclude(ViewState, _VS_Turning);
  end;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  SplitterTo(Self.ClientWidth - Splitter1.Width);
end;

procedure TForm1.CloseImages;
begin
  Caption := 'Closing...';
  Application.ProcessMessages;

  JvThread1.TerminateWaitFor(False);

  SkAnimatedImage1.Source := nil;

  OriginalImage.Close();

  if Assigned(Pictures) then Pictures.Clear;

  ListView1.Clear;
  ImageList1.Clear;

  if Assigned(Zip) then
    FreeAndNil(Zip);

  if Assigned(Decompressor) then
    FreeAndNil(Decompressor);

  if Assigned(FileStream) then
    FreeAndNil(FileStream);

//  if Image1.Picture.Graphic is TGIFImage then
//    TGIFImage(Image1.Picture.Graphic).Animate := False;

  Caption := 'Closed.';
end;

function TForm1.ComparePictureItem(const Left, Right: TPictureItem): Integer;
begin
  Result := CompareName(Left.Name, Right.Name);
  if Result = 0 then
    Result := Left.ID - Right.ID;
end;

procedure TForm1.OpenImagesFormFiles(const Directory: string);
var
  I: Integer;
  function GetLastFolderName(str: string): string; inline;
  var
    iChar: Integer;
  begin
    Result := ExtractFileName(str);
    while Result.IsEmpty do
    begin
      iChar := str.LastIndexOf('\');
      SetLength(str, iChar);
      Result := ExtractFileName(str);
    end;
  end;
begin
  Title := GetLastFolderName(Directory);
  I := 0;
  EnumFiles(Directory,
    procedure(const FileName: string)
    begin
      if CheckExt(FileName) then
      begin
        Pictures.Add(I, FileName);
        Inc(I);
      end;
    end);
  Pictures.Sort;
  OpenType := _OT_Files;
end;

procedure TForm1.OpenImagesFormCompressed(const Path: string);
var
  b: Boolean;
  ExtFormats: Integer;

  CompressionFormats: TJclCompressionArchiveFormats;
  DecompressList: TJclDecompressArchiveClassArray;
  Decompress: TJclDecompressArchiveClass;
  CompressionItem: TJclCompressionItem;
  LastError: string;

  Infos: TArray<TZipHeader>;
  Count: Integer;
  I, J: Integer;
  Item: TPictureItem;
  FileName: string;
begin
  if Assigned(Zip) then
    FreeAndNil(Zip);

  if Assigned(Decompressor) then
    FreeAndNil(Decompressor);

  if Assigned(FileStream) then
    FreeAndNil(FileStream);

  Title := ChangeFileExt(ExtractFileName(Path), '');

  J := 0;
  if Is7ZipLoaded then
  begin
    try
      CompressionFormats := GetArchiveFormats;
      FileStream := TFileStream.Create(Path, fmOpenRead or fmShareDenyWrite);
      DecompressList := CompressionFormats.FindDecompressFormats(Path);
      ExtFormats := Length(DecompressList);
      SetLength(DecompressList, CompressionFormats.DecompressFormatCount);

      Count := ExtFormats;
      for I := 0 to CompressionFormats.DecompressFormatCount - 1 do
      begin
        Decompress := CompressionFormats.DecompressFormats[I];

        b := True;
        for J := 0 to ExtFormats - 1 do
        begin
          if DecompressList[J] = Decompress then
          begin
            b := False;
            Break;
          end;
        end;

        if b then
        begin
          DecompressList[Count] := Decompress;
          Inc(Count);
        end;
      end;

      for I := 0 to Length(DecompressList) - 1 do
      begin
        Decompress := DecompressList[I];
        try
          Decompressor := TJclSevenzipDecompressArchive(Decompress.NewInstance).Create(FileStream, 0, False);
          Decompressor.ListFiles;
          LastError := '';
          Break;
        except on E: Exception do
          begin
            LastError := E.Message;
            if Assigned(Decompressor) then
              FreeAndNil(Decompressor);
          end;
        end;
      end;

      if not LastError.IsEmpty then
        raise Exception.Create(LastError);

      Count := Decompressor.ItemCount;
      Pictures.Count := Count;
      Item.Image.Status := [];
      Item.Image.Stream := nil;

      J := 0;
      for I := 0 to Count - 1 do
      begin
        CompressionItem := Decompressor.Items[I];

        if CompressionItem.Directory then
          Continue;

        FileName := CompressionItem.PackedName;
        FileName := FileName.Replace('/', PathDelim);

        if CheckExt(FileName) then
        begin
          Item.ID := I;
          Item.Name := FileName;
          Pictures.Items[J] := Item;
          Inc(J);
        end;
      end;
    except
      on E: Exception do
      begin
        if Assigned(Decompressor) then
          FreeAndNil(Decompressor);
        ShowMessage(E.Message);
      end;
    end;
  end
  else
  begin
    Zip := TZipFile.Create;
    Zip.Open(Path, zmRead);
    Infos := Zip.FileInfos;
    Count := Length(Infos);
    Pictures.Count := Count;
    Item.Image.Status := [];
    Item.Image.Stream := nil;

    for I := 0 to Count - 1 do
    begin
      if Infos[I].ExternalAttributes and FILE_ATTRIBUTE_DIRECTORY = 0 then
      begin
        if Infos[I].UTF8Support then
          FileName := TEncoding.UTF8.GetString(Infos[I].FileName)
        else if Zip.Encoding.CodePage = 437 then
          FileName := UTF8ArrayToString(Infos[I].FileName)
        else
          FileName := Zip.Encoding.GetString(Infos[I].FileName);

        FileName := FileName.Replace('/', PathDelim);

        if CheckExt(FileName) then
        begin
          Item.ID := I;
          Item.Name := FileName;
          Pictures.Items[J] := Item;
          Inc(J);
        end;
      end;
    end;
  end;

  Pictures.Count := J;
  Pictures.Sort;
  OpenType := _OT_Compressed;
end;

function TForm1.PictureIndexOfFileName(const FileName: string): Integer;
var
  Count: Integer;
  I: Integer;
begin
  Count := Pictures.Count;
  if Count = 0 then Exit(-1);

  if not FileName.IsEmpty then
    for I := 0 to Count - 1 do
      if CompareText(Pictures.Names[I], FileName) = 0 then
        Exit(I);
  Result := 0;
end;

function TForm1.GetPictureIndex(ThumbItem: TListItem): TPictureIndex;
begin
  Result := Integer(NativeInt(ThumbItem.Data));
end;

function TForm1.GetPictureIndex(ThumbItemIndex: TItemIndex): TPictureIndex;
begin
  if (ThumbItemIndex >= 0) and (ThumbItemIndex < ListView1.Items.Count) then
    Result := GetPictureIndex(ListView1.Items[ThumbItemIndex])
  else
    Result := -1;
end;

function TForm1.GetThumbItemIndex(PictureIndex: TPictureIndex): TItemIndex;
var
  Item: TListItem;
begin
  if (PictureIndex >= 0) and (PictureIndex < Pictures.Count) then
  begin
    Item := Pictures.List[PictureIndex].ThumbItem;
    if Assigned(Item) then
      Exit(Item.Index);
  end;
  Result := -1;
end;

procedure TForm1.DoCopyFileToClipboard(bMove: Boolean);
var
  s: string;
begin
  if iPicture < 0 then Exit;
  if iPicture >= Pictures.Count then Exit;

  SaveFileToTempPath(Pictures.Items[iPicture]);
  case OpenType of
    _OT_Files:
    begin
      s := DirPath + Pictures.Items[iPicture].Name;
      CopyFileToClipboard(s, bMove);
      if bMove then ShowTip(tipMovedFiles) else ShowTip(tipFilesCopied);
    end;
    _OT_Compressed:
    begin
      s := SaveFileToTempPath(Pictures.Items[iPicture]);
      CopyFileToClipboard(s, True);
      ShowTip(tipExtractedFiles);
    end;
  end;
end;

procedure TForm1.JvThread1Begin(Sender: TObject);
begin
  IsLoading := True;

{$IFDEF DEBUG}
  DbgMsg('Thread Begin = = = = = = = = = = = = = = = = = = = =');
  DebugShowMemoryStatus;
{$ENDIF DEBUG}
end;

procedure TForm1.JvThread1Execute(Sender: TObject; Params: Pointer);
var
  Max: Integer;
  Count: Integer;
  I: Integer;
  procedure Load(iStart, iEnd: Integer);
  var
    I: Integer;
  begin
    for I := iStart to iEnd do
    begin
      Loading := IntToStr((Count * 100) div Max) + '%';
      if BaseThread.Terminated then
        Exit;
      LoadPicture(I);
      Inc(Count);
    end;
  end;
begin
  TThread.Synchronize(BaseThread, procedure
  begin
    Max :=  Pictures.Count;
    I := iPicture;
  end);

  CoInitializeEx(nil, COINIT_MULTITHREADED or COINIT_SPEED_OVER_MEMORY);
  try
    if not Assigned(MemBuf) then MemBuf := TMemoryStream.Create;
    try
      Count := 0;
      Load(I, Max - 1);
      Load(0, I - 1);
    finally
      MemBuf.SetSize(0);
    end;
  finally
    CoUninitialize;
  end;
end;

procedure TForm1.JvThread1FinishAll(Sender: TObject);
begin
  IsLoading := False;
  Loading := '';
  ShowLoadingInfo;

{$IFDEF DEBUG}
  DbgMsg('Thread Finish = = = = = = = = = = = = = = = = = = = =');
  DebugShowMemoryStatus;
{$ENDIF DEBUG}
end;

procedure TForm1.SetPopupMenuString;
begin
  N8.Caption := '切換 全螢幕/視窗 模式 (F11)';
  N1.Caption := '切換 原始/最佳 大小 (滑鼠點兩下)';
  N2.Caption := '依影像放大視窗 (F2)';
  N4.Caption := '在 Explorer 中開啟... (Ctrl+E)';
  N6.Caption := '複製檔案到... (Ctrl+C 或 Ctrl+滑鼠左鍵拖動)';
  N7.Caption := '移動檔案到... (Ctrl+X 或 Shift+滑鼠左鍵拖動)';
end;

procedure TForm1.LoadSetting;
var
  FileName: string;
  Ini: TMemIniFile;
  N: Integer;
  b: Boolean;
begin
  SettingChanged := False;
  FileName := IniName;
  Splitter1.Tag := ListView1.Width;
  if not FileExists(FileName, False) then Exit;

  Ini := TMemIniFile.Create(FileName);
  try
    b := Ini.ReadBool(SettingSection[_AS_Layout], SettingIdent[_ASL_ThumbnailList], True);
    N :=  Ini.ReadInteger(SettingSection[_AS_Layout], SettingIdent[_ASL_ThumbnailMargin], -1);

    if N >  SplitterMax then N := SplitterMax;
    if N <= SplitterMin then N := ListView1.Width;

    Splitter1.Tag := N;
    if b then
      SplitterTo(Splitter1.Parent.ClientWidth - Splitter1.Width - N)
    else
      SplitterTo(Splitter1.Parent.ClientWidth - Splitter1.Width);
  finally
    Ini.Free;
  end;
end;

procedure TForm1.SaveSetting;
var
  FileName: string;
  Ini: TMemIniFile;
  N: Integer;
  b: Boolean;
begin
  if not SettingChanged then Exit;

  FileName := IniName;
  Ini := TMemIniFile.Create(FileName);
  try
    N := GetSplitterCurr;
    b := N > SplitterMin;
    Ini.WriteBool(SettingSection[_AS_Layout], SettingIdent[_ASL_ThumbnailList], b);
    if not b then            N := Splitter1.Tag;
    if N <= SplitterMin then N := -1;
    Ini.WriteInteger(SettingSection[_AS_Layout], SettingIdent[_ASL_ThumbnailMargin], N);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

{ TForm1.TImageItem }

function TForm1.TImageItem.Loaded: Boolean;
begin
  Result := (Self.Status <> []) and
            System.Assigned(Self.Stream) and
            (Self.Stream.Size > 0);
end;

procedure TForm1.TImageItem.Close(JustClear: Boolean);
begin
  Self.Status := [];
  Self.Format := TSkEncodedImageFormat.BMP;
  Self.OriginalDimensions := TSize.Zero;
  Self.StreamDimensions := TSize.Zero;

  if Assigned(Self.Stream) then
    if JustClear then
      Self.Stream.Clear
    else
      FreeAndNil(Self.Stream);
end;

{ TForm1.TPictureList }

procedure TForm1.TPictureList.Notify(const Value: TPictureItem; Action: TCollectionNotification);
begin
  if Action = cnRemoved then
  begin
    if Assigned(Value.Image.Stream) then Value.Image.Stream.Free;
  end;
  inherited;
end;

procedure TForm1.TPictureList.SetId(Index, Id: Integer);
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  List[Index].ID := Id;
end;

function TForm1.TPictureList.GetId(Index: Integer): Integer;
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  Result := List[Index].ID;
end;

procedure TForm1.TPictureList.SetName(Index: Integer; const Name: string);
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  List[Index].Name := Name;
end;

function TForm1.TPictureList.GetName(Index: Integer): string;
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  Result := List[Index].Name;
end;

procedure TForm1.TPictureList.SetThumbIndex(Index, iThumb: Integer);
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  List[Index].iThumb := iThumb;
end;

function TForm1.TPictureList.GetThumbIndex(Index: Integer): Integer;
begin
  if (Index < 0) or (Index >= Count) then ErrorArgumentOutOfRange;
  Result := List[Index].iThumb
end;

//procedure TForm1.TPictureList.SetImage(Index: Integer; Mode: TImageType; Image: TObject; Thumb: TListItem);
//var
//  PicItem: TPictureItem;
//begin
//  if (Index < 0) or (Index >= Count) then
//    ErrorArgumentOutOfRange;
//  PicItem := List[Index];
//  PicItem.ThumbItem := Thumb;
//
//  if PicItem.Image.Loaded then
//    raise Exception.Create('Image already exists.');
//
//  PicItem.Image.Slot.Obj := Image;
//  PicItem.Image.Mode := Mode;
//
//  List[Index] := PicItem;
//end;
//
//procedure TForm1.TPictureList.SetImageItem(Index: Integer; const Item: TImageItem);
//begin
//  SetImage(Index, Item.Mode, Item.Slot.Obj);
//end;

function TForm1.TPictureList.GetImage(Index: Integer; out Image: TImageItem; out Thumb: TListItem): Boolean;
var
  PicItem: TPictureItem;
begin
  if (Index < 0) or (Index >= Count) then
    ErrorArgumentOutOfRange;

  PicItem := List[Index];
  Image := PicItem.Image;
  Thumb := PicItem.ThumbItem;
  Result := Image.Loaded;
end;

function TForm1.TPictureList.GetImage(Index: Integer; out Image: TImageItem): Boolean;
var
  PicItem: TPictureItem;
begin
  if (Index < 0) or (Index >= Count) then
    ErrorArgumentOutOfRange;

  PicItem := List[Index];
  Image := PicItem.Image;
  Result := Image.Loaded;
end;

function TForm1.TPictureList.GetImageItem(Index: Integer; out Thumb: TListItem): TImageItem;
begin
  if not GetImage(Index, Result, Thumb) then
    FillChar(Result, SizeOf(Result), 0);
end;

function TForm1.TPictureList.GetImageItem(Index: Integer): TImageItem;
begin
  if not GetImage(Index, Result) then
    FillChar(Result, SizeOf(Result), 0);
end;

procedure TForm1.TPictureList.SetThumbItem(Index: Integer; Item: TListItem);
begin
  if (Index < 0) or (Index >= Count) then
    ErrorArgumentOutOfRange;

  List[Index].ThumbItem := Item;
end;

function TForm1.TPictureList.GetThumbItem(Index: Integer): TListItem;
begin
  if (Index < 0) or (Index >= Count) then
    ErrorArgumentOutOfRange;

  Result := List[Index].ThumbItem;
end;

function TForm1.TPictureList.Add(ID: Integer; const Name: string): Integer;
var
  AItem: TPictureItem;
begin
  AItem.ID := ID;
  AItem.Name := Name;
  AItem.iThumb := -1;
  AItem.Image.Status := [];
  AItem.Image.Stream := nil;
  AItem.ThumbItem := nil;
  Result := inherited Add(AItem);
end;

initialization
  CoInitializeEx(nil, COINIT_APARTMENTTHREADED or COINIT_DISABLE_OLE1DDE);

finalization
  CoUninitialize;

end.
