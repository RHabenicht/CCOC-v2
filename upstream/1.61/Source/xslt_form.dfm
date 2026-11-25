object XSLTDialog: TXSLTDialog
  Left = 157
  Top = 86
  BorderStyle = bsSingle
  Caption = 'XSL Transformation'
  ClientHeight = 272
  ClientWidth = 574
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  Position = poDesktopCenter
  PixelsPerInch = 96
  TextHeight = 13
  object GroupBox1: TGroupBox
    Left = 8
    Top = 8
    Width = 553
    Height = 225
    Caption = 'Transformation settings'
    TabOrder = 0
    object GroupBox3: TGroupBox
      Left = 16
      Top = 112
      Width = 513
      Height = 81
      Caption = 'Target'
      TabOrder = 0
      object Label4: TLabel
        Left = 16
        Top = 24
        Width = 116
        Height = 13
        Caption = 'The resulting HTML file :'
      end
      object SpeedButton1: TSpeedButton
        Left = 432
        Top = 40
        Width = 67
        Height = 22
        Caption = 'Browse'
        Layout = blGlyphBottom
        OnClick = SpeedButton1Click
      end
      object HTMLEdit: TEdit
        Left = 16
        Top = 40
        Width = 409
        Height = 21
        TabOrder = 0
        Text = 'test.html'
      end
    end
    object GroupBox4: TGroupBox
      Left = 16
      Top = 24
      Width = 513
      Height = 81
      Caption = 'XSL Transformation'
      TabOrder = 1
      object Label5: TLabel
        Left = 16
        Top = 24
        Width = 71
        Height = 13
        Caption = 'The XSLT file :'
      end
      object SpeedButton2: TSpeedButton
        Left = 432
        Top = 40
        Width = 67
        Height = 22
        Caption = 'Browse'
        Layout = blGlyphBottom
        OnClick = SpeedButton2Click
      end
      object XSLTEdit: TEdit
        Left = 16
        Top = 40
        Width = 409
        Height = 21
        TabOrder = 0
        Text = '.\Transformations\first.xslt'
      end
    end
    object CheckBox1: TCheckBox
      Left = 16
      Top = 200
      Width = 161
      Height = 17
      Caption = 'Open result file after creation'
      TabOrder = 2
    end
  end
  object Button1: TButton
    Left = 488
    Top = 240
    Width = 75
    Height = 25
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 1
  end
  object Button2: TButton
    Left = 408
    Top = 240
    Width = 75
    Height = 25
    Caption = 'OK'
    Default = True
    TabOrder = 2
    OnClick = Button2Click
  end
  object OpenDialog1: TOpenDialog
    DefaultExt = 'xslt'
    FileName = 'first.xslt'
    Filter = 'XSL transformations (*.xslt)|*.xslt|All files (*.*)|*.*'
    Title = 'XSLT file'
    Left = 8
    Top = 240
  end
  object SaveDialog1: TSaveDialog
    DefaultExt = 'html'
    Filter = 'HTML files (*.htm;*.html)|*.htm;*.html|All files (*.*)|*.*'
    Title = 'Resulting HTML file'
    Left = 40
    Top = 240
  end
end
