object GenForm: TGenForm
  Left = 310
  Top = 225
  BorderStyle = bsDialog
  Caption = 'Generator'
  ClientHeight = 165
  ClientWidth = 318
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 16
    Top = 66
    Width = 25
    Height = 13
    Caption = 'ampl.'
  end
  object Label2: TLabel
    Left = 248
    Top = 16
    Width = 49
    Height = 13
    Caption = 'Digital Out'
  end
  object BitBtn1: TBitBtn
    Left = 32
    Top = 16
    Width = 75
    Height = 25
    Caption = 'Start'
    TabOrder = 0
    OnClick = BitBtn1Click
  end
  object Panel1: TPanel
    Left = 8
    Top = 104
    Width = 113
    Height = 49
    TabOrder = 1
    object RadioButton1: TRadioButton
      Left = 8
      Top = 8
      Width = 80
      Height = 17
      Caption = 'Square'
      Checked = True
      TabOrder = 0
      TabStop = True
    end
    object RadioButton2: TRadioButton
      Left = 8
      Top = 24
      Width = 80
      Height = 17
      Caption = 'Ramp 0..15'
      TabOrder = 1
    end
  end
  object Edit1: TEdit
    Left = 48
    Top = 64
    Width = 73
    Height = 21
    TabOrder = 2
    Text = '256'
    OnKeyPress = Edit1KeyPress
  end
  object Panel2: TPanel
    Left = 144
    Top = 8
    Width = 89
    Height = 145
    TabOrder = 3
    object CheckBox1: TCheckBox
      Left = 16
      Top = 8
      Width = 60
      Height = 17
      Caption = 'D/A 0'
      TabOrder = 0
    end
    object CheckBox2: TCheckBox
      Left = 16
      Top = 24
      Width = 60
      Height = 17
      Caption = 'D/A 1'
      TabOrder = 1
    end
    object CheckBox3: TCheckBox
      Left = 16
      Top = 40
      Width = 60
      Height = 17
      Caption = 'D/A 2'
      TabOrder = 2
    end
    object CheckBox4: TCheckBox
      Left = 16
      Top = 56
      Width = 60
      Height = 17
      Caption = 'D/A 3'
      TabOrder = 3
    end
    object CheckBox5: TCheckBox
      Left = 16
      Top = 72
      Width = 60
      Height = 17
      Caption = 'D/A 4'
      TabOrder = 4
    end
    object CheckBox6: TCheckBox
      Left = 16
      Top = 88
      Width = 60
      Height = 17
      Caption = 'D/A 5'
      TabOrder = 5
    end
    object CheckBox7: TCheckBox
      Left = 16
      Top = 104
      Width = 60
      Height = 17
      Caption = 'D/A 6'
      TabOrder = 6
    end
    object CheckBox8: TCheckBox
      Left = 16
      Top = 120
      Width = 60
      Height = 17
      Caption = 'D/A 7'
      TabOrder = 7
    end
  end
  object Edit2: TEdit
    Left = 248
    Top = 34
    Width = 65
    Height = 21
    TabOrder = 4
    Text = '0'
    OnKeyPress = Edit2KeyPress
  end
  object Timer1: TTimer
    Enabled = False
    Interval = 25
    OnTimer = Timer1Timer
    Top = 32
  end
end
