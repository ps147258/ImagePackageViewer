object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 412
  ClientWidth = 474
  Color = clBtnFace
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  OnClose = FormClose
  OnCreate = FormCreate
  OnDblClick = FormDblClick
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  DesignSize = (
    474
    412)
  TextHeight = 13
  object Splitter1: TSplitter
    Left = 318
    Top = 0
    Height = 412
    Align = alRight
    Beveled = True
    OnCanResize = Splitter1CanResize
    OnMoved = Splitter1Moved
    ExplicitLeft = 340
    ExplicitHeight = 480
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 0
    Width = 318
    Height = 412
    HorzScrollBar.Tracking = True
    VertScrollBar.Tracking = True
    Align = alClient
    BorderStyle = bsNone
    Constraints.MinHeight = 380
    Constraints.MinWidth = 270
    PopupMenu = PopupMenu1
    TabOrder = 0
    OnDblClick = ScrollBox1DblClick
    OnResize = ScrollBox1Resize
    ExplicitWidth = 312
    ExplicitHeight = 395
    object Button1: TButton
      Left = 223
      Top = 3
      Width = 108
      Height = 25
      Caption = 'SplitterMinTest'
      TabOrder = 0
      Visible = False
      OnClick = Button1Click
    end
    object Button2: TButton
      Left = 223
      Top = 34
      Width = 108
      Height = 25
      Caption = 'NextImageTest'
      TabOrder = 1
      Visible = False
    end
    object SkAnimatedImage1: TSkAnimatedImage
      Left = 0
      Top = 0
      Width = 217
      Height = 177
      OnDblClick = SkAnimatedImage1DblClick
      OnMouseDown = SkAnimatedImage1MouseDown
      OnMouseMove = SkAnimatedImage1MouseMove
      OnMouseUp = SkAnimatedImage1MouseUp
    end
  end
  object ListView1: TListView
    Left = 321
    Top = 0
    Width = 153
    Height = 412
    Margins.Left = 0
    Margins.Top = 0
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alRight
    Columns = <>
    DoubleBuffered = True
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Cascadia Code'
    Font.Style = []
    HideSelection = False
    LargeImages = ImageList1
    ReadOnly = True
    RowSelect = True
    ParentDoubleBuffered = False
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    SmallImages = ImageList1
    SortType = stData
    TabOrder = 2
    ViewStyle = vsSmallIcon
    OnCompare = ListView1Compare
    OnInfoTip = ListView1InfoTip
    OnSelectItem = ListView1SelectItem
  end
  object StaticText1: TStaticText
    Left = 392
    Top = 389
    Width = 58
    Height = 17
    Alignment = taRightJustify
    Anchors = [akRight, akBottom]
    Caption = 'StaticText1'
    TabOrder = 1
    Visible = False
    ExplicitLeft = 386
    ExplicitTop = 372
  end
  object JvThread1: TJvThread
    Exclusive = True
    MaxCount = 0
    RunOnCreate = False
    FreeOnTerminate = True
    OnBegin = JvThread1Begin
    OnExecute = JvThread1Execute
    OnFinishAll = JvThread1FinishAll
    Left = 16
    Top = 8
  end
  object Timer1: TTimer
    Enabled = False
    Interval = 100
    OnTimer = Timer1Timer
    Left = 8
    Top = 56
  end
  object Timer2: TTimer
    OnTimer = Timer2Timer
    Left = 56
    Top = 56
  end
  object PopupMenu1: TPopupMenu
    OnPopup = PopupMenu1Popup
    Left = 168
    Top = 56
    object N8: TMenuItem
      Caption = 'Toggle Full Screen/Windowed Mode (F11)'
      OnClick = N8Click
    end
    object N1: TMenuItem
      Caption = 'Toggle Original/Optimal Size (Double-click)'
      OnClick = N1Click
    end
    object N2: TMenuItem
      Caption = 'Resize Window to Image (F2)'
      OnClick = N2Click
    end
    object N3: TMenuItem
      Caption = '-'
    end
    object N4: TMenuItem
      Caption = 'Open in Explorer... (Ctrl+E)'
      OnClick = N4Click
    end
    object N5: TMenuItem
      Caption = '-'
    end
    object N6: TMenuItem
      Caption = 'Copy File to... (Ctrl+C or Ctrl+Left-click Drag)'
      OnClick = N6Click
    end
    object N7: TMenuItem
      Caption = 'Move File to... (Ctrl+X or Shift+Left-click Drag)'
      OnClick = N7Click
    end
  end
  object ImageList1: TImageList
    BlendColor = clWhite
    BkColor = clWhite
    Height = 80
    Width = 80
    Left = 176
    Top = 8
  end
  object DropFileTarget1: TDropFileTarget
    DragTypes = [dtCopy, dtMove, dtLink]
    OnDragOver = DropFileTarget1DragOver
    OnDrop = DropFileTarget1Drop
    Target = ScrollBox1
    OptimizedMove = True
    Left = 32
    Top = 112
  end
  object DropFileSource1: TDropFileSource
    DragTypes = [dtCopy, dtMove]
    OnAfterDrop = DropFileSource1AfterDrop
    OnGetDragImage = DropFileSource1GetDragImage
    ShowImage = True
    Left = 128
    Top = 112
  end
  object JvBalloonHint1: TJvBalloonHint
    CustomAnimationTime = 0
    Left = 96
    Top = 8
  end
end
