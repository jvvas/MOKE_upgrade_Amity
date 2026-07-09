object InOutForm: TInOutForm
  Left = 876
  Top = 169
  Caption = 'InOutForm'
  ClientHeight = 180
  ClientWidth = 412
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 120
  TextHeight = 16
  object Memo1: TMemo
    Left = 30
    Top = 52
    Width = 365
    Height = 118
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    Lines.Strings = (
      'Memo1')
    TabOrder = 0
  end
  object ComboBox1: TComboBox
    Left = 30
    Top = 18
    Width = 89
    Height = 24
    Margins.Left = 4
    Margins.Top = 4
    Margins.Right = 4
    Margins.Bottom = 4
    TabOrder = 1
    Text = 'ComboBox1'
    OnChange = ComboBox1Change
    Items.Strings = (
      'X'
      'Y'
      'R'
      'Phi'
      'AUX1'
      'AUX2'
      'AUX3'
      'AUX4')
  end
  object TimerOszi: TTimer
    Enabled = False
    Interval = 100
    OnTimer = TimerOsziTimer
    Left = 120
    Top = 8
  end
end
