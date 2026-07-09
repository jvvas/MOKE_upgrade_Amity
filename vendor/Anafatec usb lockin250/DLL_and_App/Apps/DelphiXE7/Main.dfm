object MainForm: TMainForm
  Left = 968
  Top = 223
  BorderIcons = [biSystemMenu, biMinimize]
  Caption = 'LockIn'
  ClientHeight = 626
  ClientWidth = 699
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  Menu = MainMenu1
  OldCreateOrder = False
  Visible = True
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 120
  TextHeight = 16
  object Panel1: TPanel
    Left = 140
    Top = 52
    Width = 189
    Height = 107
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    BorderStyle = bsSingle
    TabOrder = 0
    OnMouseDown = Panel1MouseDown
    object Label1: TLabel
      Left = 111
      Top = 18
      Width = 64
      Height = 26
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taRightJustify
      Caption = 'Label1'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -23
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      OnMouseDown = Panel1MouseDown
    end
    object Label5: TLabel
      Left = 10
      Top = 76
      Width = 49
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'Channel'
    end
    object ComboBox1: TComboBox
      Tag = 1
      Left = 86
      Top = 69
      Width = 90
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'ComboBox1'
      OnChange = ComboBoxDisplay0Change
    end
  end
  object Panel2: TPanel
    Left = 351
    Top = 52
    Width = 188
    Height = 107
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    BorderStyle = bsSingle
    TabOrder = 1
    OnMouseDown = Panel2MouseDown
    object Label6: TLabel
      Left = 111
      Top = 18
      Width = 64
      Height = 26
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taRightJustify
      Caption = 'Label6'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -23
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      OnMouseDown = Panel2MouseDown
    end
    object Label7: TLabel
      Left = 10
      Top = 76
      Width = 49
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'Channel'
    end
    object ComboBox4: TComboBox
      Tag = 2
      Left = 86
      Top = 69
      Width = 90
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'ComboBox1'
      OnChange = ComboBoxDisplay1Change
    end
  end
  object GroupBox1: TGroupBox
    Left = 561
    Top = 46
    Width = 129
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Frequency'
    PopupMenu = PopupMenu3
    TabOrder = 2
    object Label2: TLabel
      Left = 98
      Top = 23
      Width = 41
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taCenter
      Caption = 'Label2'
      OnClick = Label2Click
    end
    object Edit1: TEdit
      Left = 10
      Top = 20
      Width = 87
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'Edit1'
      OnKeyPress = EditKeyPress
    end
  end
  object GroupBox2: TGroupBox
    Left = 561
    Top = 105
    Width = 129
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Amplitude'
    TabOrder = 3
    object Label3: TLabel
      Left = 102
      Top = 22
      Width = 41
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taCenter
      Caption = 'Label3'
      OnClick = Label3Click
    end
    object Edit2: TEdit
      Left = 10
      Top = 20
      Width = 87
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'Edit2'
      OnKeyPress = EditKeyPress
    end
  end
  object GroupBox3: TGroupBox
    Left = 561
    Top = 164
    Width = 129
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Phase'
    TabOrder = 4
    object Label4: TLabel
      Left = 100
      Top = 22
      Width = 24
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'deg'
    end
    object Edit3: TEdit
      Left = 10
      Top = 20
      Width = 87
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'Edit3'
      OnKeyPress = EditKeyPress
    end
  end
  object GroupBox4: TGroupBox
    Left = 561
    Top = 223
    Width = 129
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Harmonic'
    TabOrder = 5
    object Edit4: TEdit
      Left = 10
      Top = 20
      Width = 87
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'Edit4'
      OnKeyPress = EditKeyPress
    end
  end
  object RadioGroup1: TRadioGroup
    Left = 9
    Top = 160
    Width = 109
    Height = 97
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Dynamic'
    Color = clBtnFace
    ParentColor = False
    PopupMenu = PopupMenu1
    TabOrder = 6
  end
  object InputRadio1: TRadioButton
    Left = 20
    Top = 179
    Width = 60
    Height = 21
    Hint = 'gain = 1'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'high'
    Checked = True
    Color = clBtnFace
    ParentColor = False
    ParentShowHint = False
    ShowHint = True
    TabOrder = 7
    TabStop = True
    OnClick = InputRadio1Click
  end
  object InputRadio10: TRadioButton
    Left = 20
    Top = 204
    Width = 70
    Height = 21
    Hint = 'gain = 10'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'normal'
    Color = clBtnFace
    ParentColor = False
    ParentShowHint = False
    ShowHint = True
    TabOrder = 8
    OnClick = InputRadio10Click
  end
  object InputRadio100: TRadioButton
    Left = 20
    Top = 229
    Width = 60
    Height = 21
    Hint = 'gain = 100'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'low'
    Color = clBtnFace
    ParentColor = False
    ParentShowHint = False
    ShowHint = True
    TabOrder = 9
    OnClick = InputRadio100Click
  end
  object GroupBox5: TGroupBox
    Left = 10
    Top = 46
    Width = 109
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'TimeConstant t'
    TabOrder = 10
    object ComboBox2: TComboBox
      Left = 10
      Top = 20
      Width = 90
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Style = csDropDownList
      TabOrder = 0
      OnChange = ComboBoxFilterChange
    end
  end
  object GroupBox6: TGroupBox
    Left = 10
    Top = 105
    Width = 109
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'RollOff'
    TabOrder = 11
    object ComboBox3: TComboBox
      Left = 10
      Top = 20
      Width = 90
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Style = csDropDownList
      TabOrder = 0
      OnChange = ComboBoxFilterChange
    end
  end
  object Panel3: TPanel
    Left = 0
    Top = 0
    Width = 699
    Height = 34
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Align = alTop
    Anchors = [akTop]
    TabOrder = 12
    object SpeedButton3: TSpeedButton
      Left = 10
      Top = 1
      Width = 90
      Height = 30
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'Sweep freq.'
      OnClick = SpeedButton3Click
    end
    object Oszi2Button: TSpeedButton
      Left = 111
      Top = 1
      Width = 90
      Height = 30
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'Oszi'
      OnClick = Oszi2ButtonClick
    end
    object PIDSpeedButton: TSpeedButton
      Left = 212
      Top = 1
      Width = 90
      Height = 30
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'PID'
      OnClick = PIDSpeedButtonClick
    end
  end
  object GroupBox7: TGroupBox
    Left = 10
    Top = 258
    Width = 109
    Height = 71
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Coupling'
    TabOrder = 13
    object RadioButton1: TRadioButton
      Left = 10
      Top = 20
      Width = 50
      Height = 21
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'ac'
      TabOrder = 0
      OnClick = ACDCClick
    end
    object RadioButton2: TRadioButton
      Left = 10
      Top = 39
      Width = 60
      Height = 21
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'dc'
      Checked = True
      TabOrder = 1
      TabStop = True
      OnClick = ACDCClick
    end
  end
  object GroupBox8: TGroupBox
    Left = 167
    Top = 272
    Width = 110
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Nr. of Periods'
    TabOrder = 14
    Visible = False
    object ComboBox5: TComboBox
      Left = 10
      Top = 20
      Width = 90
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = '1'
      OnChange = ComboBoxFilterChange
      Items.Strings = (
        '1'
        '2'
        '5'
        '10'
        '20'
        '50'
        '100'
        '200')
    end
  end
  object StringGrid1: TStringGrid
    Left = 9
    Top = 408
    Width = 690
    Height = 100
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    ColCount = 1
    DefaultColWidth = 553
    DefaultRowHeight = 20
    FixedCols = 0
    FixedRows = 0
    GridLineWidth = 0
    Options = [goDrawFocusSelected]
    PopupMenu = CopyPopupMenu
    ScrollBars = ssVertical
    TabOrder = 15
    OnMouseDown = StringGrid1MouseDown
    OnMouseWheelDown = StringGrid1MouseWheelDown
    OnMouseWheelUp = StringGrid1MouseWheelUp
  end
  object Memo1: TMemo
    Left = 9
    Top = 528
    Width = 690
    Height = 89
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Lines.Strings = (
      'Memo1')
    TabOrder = 16
  end
  object GroupBox9: TGroupBox
    Left = 10
    Top = 330
    Width = 109
    Height = 71
    Caption = 'Input'
    TabOrder = 17
    object RadioButton3: TRadioButton
      Left = 10
      Top = 20
      Width = 50
      Height = 21
      Caption = 'A'
      Checked = True
      TabOrder = 0
      TabStop = True
      OnClick = Input_A_Click
    end
    object RadioButton4: TRadioButton
      Left = 10
      Top = 39
      Width = 60
      Height = 21
      Caption = 'A - B'
      TabOrder = 1
      OnClick = Input_A_minus_B_Click
    end
  end
  object MainMenu1: TMainMenu
    Left = 432
    Top = 232
    object File1: TMenuItem
      Caption = 'File'
      object exit1: TMenuItem
        Caption = 'Exit'
        OnClick = exit1Click
      end
    end
    object Option1: TMenuItem
      Caption = 'Option'
      object Scale1: TMenuItem
        Caption = 'ScaleAUX'
      end
      object AutoOffsetAUXIN1: TMenuItem
        Caption = 'AutoOffsetAUXIN'
      end
      object N1: TMenuItem
        Caption = '-'
      end
      object DDEClient1: TMenuItem
        Caption = 'DDEClient'
        GroupIndex = 1
        Visible = False
      end
      object ItemOverload: TMenuItem
        Caption = 'Overload'
        GroupIndex = 1
        OnClick = ItemOverloadClick
      end
      object extReferenz1: TMenuItem
        Caption = 'ext. Referenz'
        GroupIndex = 1
        OnClick = extReferenz1Click
      end
    end
    object View1: TMenuItem
      Caption = 'View'
      object Meter1: TMenuItem
        Caption = 'Meter1'
        Checked = True
        OnClick = Meter1Click
      end
      object Meter2: TMenuItem
        Caption = 'Meter2'
        Checked = True
        OnClick = Meter2Click
      end
      object N3: TMenuItem
        Caption = '-'
      end
      object Devices1: TMenuItem
        Caption = 'Devices'
        OnClick = Devices1Click
      end
    end
    object Help1: TMenuItem
      Caption = 'Help'
      object About1: TMenuItem
        Caption = 'About'
        OnClick = About1Click
      end
    end
  end
  object Timer1: TTimer
    Enabled = False
    Interval = 100
    OnTimer = Timer1Timer
    Left = 368
    Top = 232
  end
  object PopupMenu1: TPopupMenu
    Left = 400
    Top = 232
    object dynmessage: TMenuItem
      Caption = 'on overload: beep'
      GroupIndex = 1
      OnClick = StatusBeepClick
    end
    object dyncolor: TMenuItem
      Caption = 'on overload: change color'
      GroupIndex = 1
      OnClick = StatusColorClick
    end
  end
  object PopupMenu2: TPopupMenu
    OnPopup = PopupMenuPopup
    Left = 216
    Top = 152
    object N2: TMenuItem
      Caption = '#.#### V'
      Checked = True
      OnClick = Display1Click
    end
    object mV1: TMenuItem
      Tag = 1
      Caption = '###.## mV'
      OnClick = Display1Click
    end
    object mV2: TMenuItem
      Tag = 2
      Caption = '##.### mV'
      OnClick = Display1Click
    end
    object mV3: TMenuItem
      Tag = 3
      Caption = '#.#### mV'
      OnClick = Display1Click
    end
    object V1: TMenuItem
      Tag = 4
      Caption = '###.## '#181'V'
      OnClick = Display1Click
    end
    object V2: TMenuItem
      Tag = 5
      Caption = '##.### '#181'V'
      OnClick = Display1Click
    end
    object full1: TMenuItem
      Tag = 6
      Caption = '#.### '#181'V'
      OnClick = Display1Click
    end
    object full2: TMenuItem
      Tag = 7
      Caption = 'full'
      OnClick = Display1Click
    end
  end
  object PopupMenu3: TPopupMenu
    Left = 496
    Top = 232
    object IntReference1: TMenuItem
      Caption = 'Int. Reference'
      OnClick = ItemExtInputClick
    end
    object ItemExtInput: TMenuItem
      Tag = 1
      Caption = 'ext.TTL Referenz'
      OnClick = ItemExtInputClick
    end
    object extsinReference1: TMenuItem
      Tag = 2
      Caption = 'ext. sin. Reference'
      OnClick = ItemExtInputClick
    end
  end
  object PopupMenuUSB: TPopupMenu
    Left = 536
    Top = 232
  end
  object CopyPopupMenu: TPopupMenu
    Left = 336
    Top = 232
    object Copy1: TMenuItem
      Caption = 'Copy'
      OnClick = Copy1Click
    end
  end
end
