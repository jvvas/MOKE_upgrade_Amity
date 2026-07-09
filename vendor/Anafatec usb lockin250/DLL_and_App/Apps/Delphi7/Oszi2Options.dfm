object Oszi2OptionForm: TOszi2OptionForm
  Left = 794
  Top = 126
  HelpContext = 27
  BorderStyle = bsDialog
  Caption = 'Oszi-Options'
  ClientHeight = 303
  ClientWidth = 322
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -14
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  FormStyle = fsStayOnTop
  OldCreateOrder = False
  Position = poDefault
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 120
  TextHeight = 16
  object Pages: TPageControl
    Left = 0
    Top = 0
    Width = 322
    Height = 303
    ActivePage = SaveTabSheet
    Align = alClient
    ParentShowHint = False
    ShowHint = True
    TabOrder = 0
    object SaveTabSheet: TTabSheet
      Caption = 'Save'
      object Label3: TLabel
        Left = 239
        Top = 39
        Width = 3
        Height = 16
        Caption = '.'
      end
      object Label4: TLabel
        Left = 187
        Top = 69
        Width = 41
        Height = 16
        Caption = 'Label4'
        Visible = False
      end
      object Label2: TLabel
        Left = 30
        Top = 207
        Width = 51
        Height = 16
        Caption = 'delimiter'
      end
      object Label8: TLabel
        Left = 30
        Top = 10
        Width = 97
        Height = 16
        Caption = 'default file name'
      end
      object Label9: TLabel
        Left = 246
        Top = 10
        Width = 57
        Height = 16
        Caption = 'extension'
      end
      object Label10: TLabel
        Left = 30
        Top = 128
        Width = 55
        Height = 16
        Caption = 'comment'
      end
      object xAxisCheck: TCheckBox
        Left = 30
        Top = 177
        Width = 60
        Height = 21
        Hint = 'save with x-axis'
        Caption = 'x-axis'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBoxNumbered: TCheckBox
        Left = 30
        Top = 69
        Width = 119
        Height = 21
        Hint = 'use nuber to desting.. files'
        Caption = 'save numbered'
        TabOrder = 1
        Visible = False
        OnClick = UseOsziOptClick
      end
      object CheckBoxComment: TCheckBox
        Left = 30
        Top = 108
        Width = 139
        Height = 21
        Caption = 'comment each file'
        TabOrder = 2
        OnClick = UseOsziOptClick
      end
      object ComboBoxDelimiter: TComboBox
        Left = 94
        Top = 204
        Width = 60
        Height = 24
        ItemHeight = 16
        TabOrder = 3
        Text = 'Delimiter'
        OnChange = UseOsziOptClick
        Items.Strings = (
          'none'
          'TAB'
          'space'
          ','
          '.')
      end
      object EditFileName: TEdit
        Left = 30
        Top = 30
        Width = 208
        Height = 24
        TabOrder = 4
        Text = 'EditFileName'
        OnChange = UseOsziOptClick
      end
      object EditExtension: TEdit
        Left = 246
        Top = 30
        Width = 51
        Height = 24
        TabOrder = 5
        Text = 'EditExtension'
        OnChange = UseOsziOptClick
      end
      object EditComment: TEdit
        Left = 30
        Top = 148
        Width = 267
        Height = 24
        TabOrder = 6
        Text = 'EditComment'
        OnChange = UseOsziOptClick
      end
      object HeaderCheckBox: TCheckBox
        Left = 30
        Top = 89
        Width = 119
        Height = 21
        Caption = 'Save Header'
        TabOrder = 7
        OnClick = UseOsziOptClick
      end
      object y4AxisCheck: TCheckBox
        Left = 30
        Top = 233
        Width = 123
        Height = 21
        Hint = 'save with 4th y-axis'
        Caption = '4th channel'
        Checked = True
        State = cbChecked
        TabOrder = 8
        OnClick = UseOsziOptClick
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'Acquire'
      ImageIndex = 2
      object Label1: TLabel
        Left = 158
        Top = 102
        Width = 65
        Height = 16
        Caption = 'Datapoints'
      end
      object Label5: TLabel
        Left = 46
        Top = 102
        Width = 28
        Height = 16
        Caption = 'max.'
      end
      object AquFrameCheckBox: TCheckBox
        Left = 30
        Top = 39
        Width = 168
        Height = 21
        Caption = 'Stop after full frame'
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBox1: TCheckBox
        Left = 30
        Top = 69
        Width = 119
        Height = 21
        Caption = 'Long term data'
        TabOrder = 1
        OnClick = CheckBox1Click
      end
      object LongTermEdit: TEdit
        Left = 79
        Top = 98
        Width = 70
        Height = 24
        TabOrder = 2
        Text = 'LongTermEdit'
        OnChange = LongTermEditChange
        OnKeyPress = LongTermEditKeyPress
      end
      object GroupBox1: TGroupBox
        Left = 24
        Top = 144
        Width = 193
        Height = 105
        Caption = 'Use RefIn as  Trigger'
        TabOrder = 3
        object RefInLevelCheckBox: TCheckBox
          Left = 16
          Top = 24
          Width = 129
          Height = 17
          Caption = 'RefIn level high'
          TabOrder = 0
          OnClick = RefInLevelCheckBoxClick
        end
        object TiggerOnComboBox: TComboBox
          Left = 16
          Top = 56
          Width = 105
          Height = 24
          ItemHeight = 16
          TabOrder = 1
          OnChange = TiggerOnComboBoxChange
          Items.Strings = (
            'off'
            'Ref. In'
            'Internal Link')
        end
      end
    end
    object View: TTabSheet
      Caption = 'View'
      ImageIndex = 3
      object CheckBoxVectors: TCheckBox
        Left = 30
        Top = 39
        Width = 99
        Height = 21
        Caption = 'Draw Lines'
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBoxFFT: TCheckBox
        Left = 30
        Top = 69
        Width = 119
        Height = 21
        Caption = 'FFT in dB'
        TabOrder = 1
        Visible = False
        OnClick = UseOsziOptClick
      end
    end
  end
end
