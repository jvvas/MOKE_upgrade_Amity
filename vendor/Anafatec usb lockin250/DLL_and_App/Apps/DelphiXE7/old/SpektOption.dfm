object SpektOptionForm: TSpektOptionForm
  Left = 267
  Top = 226
  BorderStyle = bsDialog
  Caption = 'Spectroscopy Options'
  ClientHeight = 224
  ClientWidth = 280
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  FormStyle = fsStayOnTop
  OldCreateOrder = False
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 13
  object CopyToPanel: TPanel
    Left = 0
    Top = 0
    Width = 280
    Height = 224
    Align = alClient
    BevelOuter = bvNone
    BorderWidth = 5
    Caption = 'CopyTo'
    ParentColor = True
    TabOrder = 0
    object Pages: TPageControl
      Left = 5
      Top = 5
      Width = 270
      Height = 214
      ActivePage = AquTabSheet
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
          Top = 136
          Width = 38
          Height = 13
          Caption = 'delimiter'
        end
        object Label8: TLabel
          Left = 24
          Top = 8
          Width = 42
          Height = 13
          Caption = 'file name'
        end
        object Label9: TLabel
          Left = 200
          Top = 8
          Width = 45
          Height = 13
          Caption = 'extension'
        end
        object xAxisCheck: TCheckBox
          Left = 24
          Top = 112
          Width = 49
          Height = 17
          Hint = 'save with x-axis'
          Caption = 'x-axis'
          Checked = True
          State = cbChecked
          TabOrder = 0
          OnClick = xAxisCheckClick
        end
        object CheckBoxNumbered: TCheckBox
          Left = 24
          Top = 56
          Width = 97
          Height = 17
          Hint = 'use nuber to desting.. files'
          Caption = 'save numbered'
          TabOrder = 1
          OnClick = CheckBoxNumberedClick
        end
        object CheckBoxComment: TCheckBox
          Left = 24
          Top = 88
          Width = 113
          Height = 17
          Caption = 'comment each file'
          TabOrder = 2
          OnClick = CheckBoxCommentClick
        end
        object ComboBoxDelimiter: TComboBox
          Left = 24
          Top = 152
          Width = 49
          Height = 21
          ItemHeight = 13
          TabOrder = 3
          Text = 'Delimiter'
          OnChange = ComboBoxDelimiterChange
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
          OnChange = EditFileNameChange
        end
        object EditExtension: TEdit
          Left = 200
          Top = 24
          Width = 41
          Height = 21
          TabOrder = 5
          Text = 'EditExtension'
          OnChange = EditExtensionChange
        end
        object CheckBoxAutoSave: TCheckBox
          Left = 24
          Top = 72
          Width = 113
          Height = 17
          Caption = 'auto save'
          TabOrder = 6
          OnClick = CheckBoxAutoSaveClick
        end
      end
      object AquTabSheet: TTabSheet
        Caption = 'Acquire'
        ImageIndex = 2
        object Label1: TLabel
          Left = 24
          Top = 96
          Width = 52
          Height = 13
          Caption = 'DataPoints'
        end
        object Label5: TLabel
          Left = 24
          Top = 16
          Width = 40
          Height = 13
          Caption = 'Average'
        end
        object ComboBoxDataPoints: TComboBox
          Left = 24
          Top = 96
          Width = 73
          Height = 21
          ItemHeight = 13
          TabOrder = 0
          Text = 'ComboBoxDataPoints'
          OnChange = ComboBoxDataPointsChange
          Items.Strings = (
            '256'
            '512'
            '1024'
            '2048'
            '4096')
        end
        object CheckBoxContin: TCheckBox
          Left = 96
          Top = 32
          Width = 73
          Height = 17
          Caption = 'continuous'
          TabOrder = 1
          OnClick = CheckBoxContinClick
        end
        object EditAverage: TEdit
          Left = 24
          Top = 32
          Width = 41
          Height = 21
          TabOrder = 2
          Text = 'EditAverage'
          OnChange = EditAverageChange
        end
      end
      object View: TTabSheet
        Caption = 'View'
        ImageIndex = 3
        object Label6: TLabel
          Left = 96
          Top = 24
          Width = 60
          Height = 13
          Caption = 'history depth'
        end
        object CheckBoxVectors: TCheckBox
          Left = 16
          Top = 80
          Width = 81
          Height = 17
          Caption = 'draw vectors'
          TabOrder = 0
          OnClick = CheckBoxVectorsClick
        end
        object EditHistory: TEdit
          Left = 16
          Top = 24
          Width = 49
          Height = 21
          TabOrder = 1
          Text = 'EditHistory'
          OnChange = EditHistoryChange
        end
      end
    end
  end
end
