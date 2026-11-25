object DeckConstructionForm: TDeckConstructionForm
  Left = 164
  Top = 119
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Cyberterminal Construction'
  ClientHeight = 399
  ClientWidth = 500
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnClose = FormClose
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnKeyUp = FormKeyUp
  PixelsPerInch = 96
  TextHeight = 13
  object Button1: TButton
    Left = 416
    Top = 368
    Width = 75
    Height = 25
    Caption = 'Close'
    ModalResult = 1
    TabOrder = 0
  end
  object GroupBox1: TGroupBox
    Left = 8
    Top = 8
    Width = 153
    Height = 345
    Caption = 'Parts'
    TabOrder = 1
    object ListBox1: TListBox
      Left = 16
      Top = 24
      Width = 121
      Height = 305
      ItemHeight = 13
      TabOrder = 0
      OnClick = ListBox1Click
    end
  end
  object GroupBox2: TGroupBox
    Left = 168
    Top = 8
    Width = 321
    Height = 345
    Caption = 'Tasks'
    TabOrder = 2
    object ScrollBox1: TScrollBox
      Left = 18
      Top = 24
      Width = 287
      Height = 305
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BevelInner = bvNone
      BevelOuter = bvNone
      BorderStyle = bsNone
      TabOrder = 0
    end
  end
  object Button2: TButton
    Left = 336
    Top = 368
    Width = 75
    Height = 25
    Caption = 'Show Hints'
    TabOrder = 3
    OnClick = Button2Click
  end
end
