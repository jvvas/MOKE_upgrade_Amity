object Form1: TForm1
  Left = 426
  Top = 258
  Caption = 'LockIn'
  ClientHeight = 565
  ClientWidth = 489
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  PixelsPerInch = 120
  TextHeight = 16
  object GroupBox1: TGroupBox
    Left = 335
    Top = 62
    Width = 130
    Height = 50
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Frequency'
    TabOrder = 0
    object Label2: TLabel
      Left = 98
      Top = 23
      Width = 16
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taCenter
      Caption = 'Hz'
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
      OnKeyPress = Edit1KeyPress
    end
  end
  object GroupBox2: TGroupBox
    Left = 335
    Top = 114
    Width = 130
    Height = 50
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Ampitude'
    TabOrder = 1
    object Label3: TLabel
      Left = 102
      Top = 22
      Width = 9
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taCenter
      Caption = 'V'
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
      OnKeyPress = Edit3KeyPress
    end
  end
  object GroupBox3: TGroupBox
    Left = 335
    Top = 166
    Width = 130
    Height = 50
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Phase'
    TabOrder = 2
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
      OnKeyPress = Edit4KeyPress
    end
  end
  object GroupBox4: TGroupBox
    Left = 335
    Top = 218
    Width = 130
    Height = 50
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Harmonic'
    TabOrder = 3
    object Edit5: TEdit
      Left = 10
      Top = 20
      Width = 87
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'Edit5'
      OnKeyPress = Edit5KeyPress
    end
  end
  object GroupBox5: TGroupBox
    Left = 10
    Top = 12
    Width = 109
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'TimeConstant t'
    TabOrder = 4
    object ComboBox1: TComboBox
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
      OnChange = ComboBox1Change
      Items.Strings = (
        '0.2 ms'
        '0.5 ms'
        '1 ms'
        '2 ms'
        '5 ms'
        '10 ms'
        '20 ms'
        '50 ms'
        '100 ms'
        '200 ms'
        '500 ms'
        '1 s'
        '2 s'
        '5 s')
    end
  end
  object GroupBox6: TGroupBox
    Left = 10
    Top = 85
    Width = 109
    Height = 54
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'RollOff'
    TabOrder = 5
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
      OnChange = ComboBox2Change
      Items.Strings = (
        '6 db/oct'
        '12 db/oct'
        '24  db/oct')
    end
  end
  object RadioGroup1: TRadioGroup
    Left = 10
    Top = 158
    Width = 109
    Height = 89
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'Dynamic'
    TabOrder = 6
  end
  object InputRadio1: TRadioButton
    Left = 20
    Top = 177
    Width = 60
    Height = 21
    Hint = 'gain = 1'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'high'
    Checked = True
    ParentShowHint = False
    ShowHint = True
    TabOrder = 7
    TabStop = True
    OnClick = InputRadio1Click
  end
  object InputRadio10: TRadioButton
    Left = 20
    Top = 197
    Width = 70
    Height = 21
    Hint = 'gain = 10'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'normal'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 8
    OnClick = InputRadio10Click
  end
  object InputRadio100: TRadioButton
    Left = 20
    Top = 217
    Width = 60
    Height = 21
    Hint = 'gain = 100'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'low'
    ParentShowHint = False
    ShowHint = True
    TabOrder = 9
    OnClick = InputRadio100Click
  end
  object Panel1: TPanel
    Left = 127
    Top = 20
    Width = 189
    Height = 119
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    BorderStyle = bsSingle
    TabOrder = 10
    DesignSize = (
      185
      115)
    object Label1: TLabel
      Left = 111
      Top = 20
      Width = 64
      Height = 26
      Hint = 'Click to change MaxRange'
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Alignment = taRightJustify
      Anchors = [akLeft, akTop, akRight]
      Caption = 'Label1'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -23
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      ParentShowHint = False
      ShowHint = True
      OnMouseDown = Label1MouseDown
    end
    object Label5: TLabel
      Left = 10
      Top = 82
      Width = 49
      Height = 16
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      Caption = 'Channel'
    end
    object ComboBox3: TComboBox
      Tag = 1
      Left = 89
      Top = 79
      Width = 89
      Height = 24
      Margins.Left = 4
      Margins.Top = 4
      Margins.Right = 4
      Margins.Bottom = 4
      TabOrder = 0
      Text = 'ComboBox1'
      OnChange = ComboBox3Change
      Items.Strings = (
        'X'
        'Y'
        'R'
        'Phi'
        'In')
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
    TabOrder = 11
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
      OnClick = RadioButtonAcClick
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
      OnClick = RadioButtonDcClick
    end
  end
  object ConnectEdit: TEdit
    Left = 9
    Top = 345
    Width = 422
    Height = 24
    Hint = 'Connect to ..'
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Color = clSilver
    ParentShowHint = False
    ShowHint = True
    TabOrder = 12
    Text = 'Connect to ..'
    OnChange = ConnectEditChange
    OnKeyPress = ConnectEditKeyPress
  end
  object GroupBox8: TGroupBox
    Left = 8
    Top = 386
    Width = 145
    Height = 63
    Caption = 'Voltage on AUX 1'
    TabOrder = 13
    object Label6: TLabel
      Left = 119
      Top = 29
      Width = 9
      Height = 16
      Caption = 'V'
    end
    object Edit2: TEdit
      Left = 23
      Top = 24
      Width = 79
      Height = 24
      TabOrder = 0
      Text = 'Edit2'
      OnChange = EditChange
      OnKeyDown = Edit2KeyDown
    end
  end
  object GroupBox9: TGroupBox
    Left = 8
    Top = 463
    Width = 145
    Height = 63
    Caption = 'PID Offset'
    TabOrder = 14
    object Label7: TLabel
      Left = 119
      Top = 29
      Width = 9
      Height = 16
      Caption = 'V'
    end
    object Edit6: TEdit
      Left = 23
      Top = 24
      Width = 79
      Height = 24
      TabOrder = 0
      Text = 'Edit6'
      OnChange = EditChange
      OnKeyDown = EditPIDKeyDown
    end
  end
  object GroupBox10: TGroupBox
    Left = 171
    Top = 463
    Width = 145
    Height = 63
    Caption = 'PID Kp'
    TabOrder = 15
    object Edit7: TEdit
      Left = 23
      Top = 24
      Width = 79
      Height = 24
      TabOrder = 0
      Text = 'Edit7'
      OnChange = EditChange
      OnKeyDown = EditPIDKeyDown
    end
  end
  object GroupBox11: TGroupBox
    Left = 335
    Top = 463
    Width = 145
    Height = 63
    Caption = 'PID Ti'
    TabOrder = 16
    object Label9: TLabel
      Left = 119
      Top = 29
      Width = 7
      Height = 16
      Caption = 's'
    end
    object Edit8: TEdit
      Left = 23
      Top = 24
      Width = 79
      Height = 24
      TabOrder = 0
      Text = 'Edit8'
      OnChange = EditChange
      OnKeyDown = EditPIDKeyDown
    end
  end
  object GroupBox12: TGroupBox
    Left = 335
    Top = 10
    Width = 130
    Height = 50
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Caption = 'PLL'
    TabOrder = 17
    object ComboBox4: TComboBox
      Left = 32
      Top = 16
      Width = 65
      Height = 24
      TabOrder = 0
      Text = 'ComboBox4'
      OnChange = ComboBox4Change
      Items.Strings = (
        'Off'
        'TTL'
        'Sine')
    end
  end
  object Timer1: TTimer
    Interval = 100
    OnTimer = Timer1Timer
    Left = 144
    Top = 160
  end
  object PopupMenu1: TPopupMenu
    Left = 184
    Top = 160
    object N10V1: TMenuItem
      Caption = '10V'
      OnClick = N10V1Click
    end
    object N1V1: TMenuItem
      Caption = '1V'
      OnClick = N1V1Click
    end
  end
end
