object CharacterEditForm: TCharacterEditForm
  Left = 102
  Top = 101
  BorderStyle = bsToolWindow
  Caption = 'Character edit'
  ClientHeight = 376
  ClientWidth = 531
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object Button1: TButton
    Left = 367
    Top = 340
    Width = 75
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 0
  end
  object Button2: TButton
    Left = 287
    Top = 340
    Width = 75
    Height = 25
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 1
    OnClick = Button2Click
  end
  object GroupBox1: TGroupBox
    Left = 8
    Top = 8
    Width = 511
    Height = 326
    Caption = 'Edit'
    TabOrder = 2
    object Label1: TLabel
      Left = 264
      Top = 176
      Width = 233
      Height = 137
      AutoSize = False
      WordWrap = True
    end
  end
  object Button3: TButton
    Left = 447
    Top = 340
    Width = 75
    Height = 25
    Hint = 'Import Skills from NSRCG character file'
    Caption = 'Import Skills'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 3
    OnClick = Button3Click
  end
  object OpenDialog1: TOpenDialog
    DefaultExt = 'sr3'
    Filter = 'NSRCG character files (*.sr3)|*.sr3|All Files (*.*)|*.*'
    Options = [ofHideReadOnly, ofPathMustExist, ofFileMustExist, ofEnableSizing]
    Title = 'Open NSRCG character'
    Left = 8
    Top = 344
  end
end
