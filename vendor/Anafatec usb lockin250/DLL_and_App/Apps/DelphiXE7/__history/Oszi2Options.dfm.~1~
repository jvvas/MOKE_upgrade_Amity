object Oszi2OptionForm: TOszi2OptionForm
  Left = 194
  Top = 0
  HelpContext = 27
  BorderStyle = bsDialog
  Caption = 'Oszi-Options'
  ClientHeight = 287
  ClientWidth = 350
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  FormStyle = fsStayOnTop
  OldCreateOrder = False
  Position = poDefault
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object Pages: TPageControl
    Left = 0
    Top = 0
    Width = 350
    Height = 287
    ActivePage = TabSheet1
    Align = alClient
    ParentShowHint = False
    ShowHint = True
    TabIndex = 1
    TabOrder = 0
    object SaveTabSheet: TTabSheet
      Caption = 'Save'
      object Label3: TLabel
        Left = 194
        Top = 32
        Width = 3
        Height = 13
        Caption = '.'
      end
      object Label4: TLabel
        Left = 152
        Top = 56
        Width = 32
        Height = 13
        Caption = 'Label4'
        Visible = False
      end
      object Label2: TLabel
        Left = 24
        Top = 168
        Width = 38
        Height = 13
        Caption = 'delimiter'
      end
      object Label8: TLabel
        Left = 24
        Top = 8
        Width = 77
        Height = 13
        Caption = 'default file name'
      end
      object Label9: TLabel
        Left = 200
        Top = 8
        Width = 45
        Height = 13
        Caption = 'extension'
      end
      object Label10: TLabel
        Left = 24
        Top = 104
        Width = 43
        Height = 13
        Caption = 'comment'
      end
      object xAxisCheck: TCheckBox
        Left = 24
        Top = 144
        Width = 49
        Height = 17
        Hint = 'save with x-axis'
        Caption = 'x-axis'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBoxNumbered: TCheckBox
        Left = 24
        Top = 56
        Width = 97
        Height = 17
        Hint = 'use nuber to desting.. files'
        Caption = 'save numbered'
        TabOrder = 1
        Visible = False
        OnClick = UseOsziOptClick
      end
      object CheckBoxComment: TCheckBox
        Left = 24
        Top = 88
        Width = 113
        Height = 17
        Caption = 'comment each file'
        TabOrder = 2
        OnClick = UseOsziOptClick
      end
      object ComboBoxDelimiter: TComboBox
        Left = 24
        Top = 184
        Width = 49
        Height = 21
        ItemHeight = 13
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
        Left = 24
        Top = 24
        Width = 169
        Height = 21
        TabOrder = 4
        Text = 'EditFileName'
        OnChange = UseOsziOptClick
      end
      object EditExtension: TEdit
        Left = 200
        Top = 24
        Width = 41
        Height = 21
        TabOrder = 5
        Text = 'EditExtension'
        OnChange = UseOsziOptClick
      end
      object EditComment: TEdit
        Left = 24
        Top = 120
        Width = 217
        Height = 21
        TabOrder = 6
        Text = 'EditComment'
        OnChange = UseOsziOptClick
      end
      object HeaderCheckBox: TCheckBox
        Left = 24
        Top = 72
        Width = 97
        Height = 17
        Caption = 'Save Header'
        TabOrder = 7
        OnClick = UseOsziOptClick
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'Acquire'
      ImageIndex = 2
      object Label1: TLabel
        Left = 128
        Top = 83
        Width = 51
        Height = 13
        Caption = 'Datapoints'
      end
      object Label5: TLabel
        Left = 37
        Top = 83
        Width = 22
        Height = 13
        Caption = 'max.'
      end
      object AquFrameCheckBox: TCheckBox
        Left = 24
        Top = 32
        Width = 137
        Height = 17
        Caption = 'Stop after full frame'
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBox1: TCheckBox
        Left = 24
        Top = 56
        Width = 97
        Height = 17
        Caption = 'Long term data'
        TabOrder = 1
        OnClick = CheckBox1Click
      end
      object LongTermEdit: TEdit
        Left = 64
        Top = 80
        Width = 57
        Height = 21
        TabOrder = 2
        Text = 'LongTermEdit'
        OnChange = LongTermEditChange
        OnKeyPress = LongTermEditKeyPress
      end
    end
    object View: TTabSheet
      Caption = 'View'
      ImageIndex = 3
      object CheckBoxVectors: TCheckBox
        Left = 24
        Top = 32
        Width = 81
        Height = 17
        Caption = 'Draw Lines'
        TabOrder = 0
        OnClick = UseOsziOptClick
      end
      object CheckBoxFFT: TCheckBox
        Left = 24
        Top = 56
        Width = 97
        Height = 17
        Caption = 'FFT in dB'
        TabOrder = 1
        Visible = False
        OnClick = UseOsziOptClick
      end
    end
  end
end
