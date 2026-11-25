object AboutForm: TAboutForm
  Left = 27
  Top = 83
  ActiveControl = Button1
  BorderStyle = bsNone
  Caption = 'About'
  ClientHeight = 566
  ClientWidth = 448
  Color = clWhite
  ParentFont = True
  OldCreateOrder = False
  Position = poDesktopCenter
  Scaled = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnPaint = FormPaint
  PixelsPerInch = 96
  TextHeight = 13
  object Label7: TLabel
    Left = 504
    Top = 120
    Width = 72
    Height = 13
    Cursor = crHandPoint
    Hint = 'http://www.icq.com/29159180'
    Caption = 'ICQ: 29159180'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlue
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsUnderline]
    ParentFont = False
    PopupMenu = PopupMenu1
    OnClick = Label3Click
  end
  object Label1: TLabel
    Left = 504
    Top = 64
    Width = 114
    Height = 13
    Caption = 'Version 2.0 (11/8/2002)'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = []
    ParentFont = False
  end
  object Label2: TLabel
    Left = 504
    Top = 80
    Width = 158
    Height = 13
    Caption = 'Copyright (c) 2002 Carmi Grushko'
  end
  object Label3: TLabel
    Left = 504
    Top = 104
    Width = 171
    Height = 13
    Cursor = crHandPoint
    Hint = 'mailto:sf_yourshadow@bezeqint.net'
    Caption = 'Email: sf_yourshadow@bezeqint.net'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlue
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsUnderline]
    ParentFont = False
    PopupMenu = PopupMenu1
    OnClick = Label3Click
  end
  object Label6: TLabel
    Left = 504
    Top = 144
    Width = 186
    Height = 13
    Cursor = crHandPoint
    Hint = 'http://valkyrie-module.sourceforge.net/'
    Caption = 'http://valkyrie-module.sourceforge.net/'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlue
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsUnderline]
    ParentFont = False
    PopupMenu = PopupMenu1
    OnClick = Label3Click
  end
  object Button1: TButton
    Left = 353
    Top = 527
    Width = 75
    Height = 25
    Cancel = True
    Caption = 'OK'
    Default = True
    ModalResult = 1
    TabOrder = 0
  end
  object FadingCredits1: TFadingCredits
    Left = 15
    Top = 272
    Width = 415
    Height = 255
    Cursor = -128
    Lines.Strings = (
      'History'
      '-----------'
      '=> (Version 1.61, 24/6/2004) <='
      '*From bugs:'
      '8) WolfJack - Smart Frames should have a Pilot rating'
      '9) WolfJack - Frame cores should have the Squeeze option instead'
      '    of Sensitive.'
      '10) Options for IC Construct were incorrect.'
      ''
      '=> (Version 1.6, 10/6/2004) <='
      '*From 2do:'
      '61) Add Laser Link'
      '*From bugs:'
      '4) Crash when requesting Tasks on item loaded from file'
      '5) HTML does not show R-Increase and Hardening'
      '6) HTML reports "error on pages" (Karl Kendricks)'
      
        '7) Setting MPCP to 8, saving, loading then changing to 0, then s' +
        'aving.'
      '    It doesn'#39't save. (and in other places in CCOC)'
      '*From xslt-2do:'
      '9) Show R.Filter (Metaphor and User) and Masking (SASS)'
      ''
      ''
      ''
      '=> (Version 1.5, 19/4/2004) <='
      '29) SIFF compliance'
      '30) CCOC now uses TurboPower XMLPartner'
      '41) Throw off "paydata"'
      '43) Add a "Render" method to the Interface'
      '44) An Icon'
      '45) An About Box'
      '47) Splash screen'
      ''
      ''
      ''
      '=> (Version 1.4, 19/4/2004) <='
      '1) Task Descriptions now available'
      '2) Menu Bar -> Settings -> Character'
      ''
      ''
      ''
      '=> (Version 1.31, 3/4/2004) <='
      '1) Finished the XSLT page.'
      '2) Minor fixes to the XSLT-dialog'
      '3) New "Open Old" option to load old xml files'
      ''
      ''
      ''
      '=> (Version 1.3, 15/3/2004) <='
      '1) Finished the XSLT-dialog'
      '2) Hobgoblin - deleting raises an AV'
      '3) Misc. Components - Dishes - "Lage" changed into "Large".'
      '4) XSLT page covers most of CCOC'#39's output'
      ''
      ''
      '=> (Version 1.2, 3/1/2004) <='
      'More bug fixes, reported by Desonanse and'
      'Spotlite.'
      ''
      'XSLT page for Cyberterminal tags.'
      ''
      ''
      '=> (Version 1.11, 22/2/2004) <='
      'Mainly fixes from the Matrix sourcebook '
      'errata, as well as the single (!) memory-leak'
      'found in CCOC.'
      ''
      'CCOC is now released in 2 versions, each '
      'using a different XML engine - XDOM (an'
      'open-source Delphi component) or MSXML.'
      ''
      ''
      '=> (Version 1.1, 20/2/2004) <='
      'Lots of small fixes (as usual), found'
      'while sparing 15 minutes to actually test'
      'the program.'
      ''
      'Maximum memory in decks and CCs is no more'
      'limited to 9999.'
      ''
      'Page cost is now displayed, as well as total'
      'cost.'
      ''
      'The whole thing is now resizeable.')
    TextColor = clBlack
    BgColor = clWhite
    Margin = 50
    Indent = 10
    Interval = 40
  end
  object Panel1: TPanel
    Left = 281
    Top = 226
    Width = 158
    Height = 148
    AutoSize = True
    BevelOuter = bvNone
    Color = clWhite
    TabOrder = 2
    object VersionLabel: TLabel
      Left = 0
      Top = 0
      Width = 3
      Height = 13
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object Label5: TLabel
      Left = 0
      Top = 16
      Width = 158
      Height = 13
      Caption = 'Copyright (c) 2004 Carmi Grushko'
    end
    object Label8: TLabel
      Left = 0
      Top = 56
      Width = 120
      Height = 13
      Cursor = crHandPoint
      Hint = 'mailto:venndigram@users.sf.net'
      Caption = 'venndigram@users.sf.net'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlue
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsUnderline]
      ParentFont = False
      PopupMenu = PopupMenu1
      OnClick = Label3Click
    end
    object Label9: TLabel
      Left = 0
      Top = 135
      Width = 137
      Height = 13
      Cursor = crHandPoint
      Hint = 'http://ccoc.sourceforge.net/'
      Caption = 'http://ccoc.sourceforge.net/'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlue
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsUnderline]
      ParentFont = False
      PopupMenu = PopupMenu1
      OnClick = Label3Click
    end
    object Label10: TLabel
      Left = 0
      Top = 96
      Width = 48
      Height = 13
      Cursor = crHandPoint
      Hint = 'http://www.icq.com/29159180'
      Caption = '29159180'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clBlue
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsUnderline]
      ParentFont = False
      PopupMenu = PopupMenu1
      OnClick = Label3Click
    end
    object Label11: TLabel
      Left = 0
      Top = 120
      Width = 55
      Height = 13
      Caption = 'Homepage:'
    end
    object Label12: TLabel
      Left = 0
      Top = 40
      Width = 28
      Height = 13
      Caption = 'Email:'
    end
    object Label13: TLabel
      Left = 0
      Top = 80
      Width = 21
      Height = 13
      Caption = 'ICQ:'
    end
  end
  object PopupMenu1: TPopupMenu
    Left = 528
    Top = 200
    object Copyaddress1: TMenuItem
      Caption = 'Copy address'
      OnClick = Copyaddress1Click
    end
  end
end
