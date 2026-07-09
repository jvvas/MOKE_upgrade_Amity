unit LockInOption;

// Copyright (C) 2000..05 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt
//

interface

uses Windows, SysUtils, Classes, Graphics, Forms, Controls, StdCtrls,
  Buttons, ComCtrls, ExtCtrls,
  Exch;

type
  TLockInOptionForm = class(TForm)
    CopyToPanel: TPanel;
    Pages: TPageControl;
    SaveTabSheet: TTabSheet;
    xAxisCheck: TCheckBox;
    AquTabSheet: TTabSheet;
    CheckBoxNumbered: TCheckBox;
    CheckBoxComment: TCheckBox;
    ComboBoxDataPoints: TComboBox;
    Label1: TLabel;
    View: TTabSheet;
    CheckBoxVectors: TCheckBox;
    Label3: TLabel;
    Label4: TLabel;
    CheckBoxContin: TCheckBox;
    CheckBoxWobbel: TCheckBox;
    ComboBoxDelimiter: TComboBox;
    Label2: TLabel;
    EditAverage: TEdit;
    Label5: TLabel;
    Label6: TLabel;
    EditHistory: TEdit;
    Label7: TLabel;
    EditFRange: TEdit;
    Label8: TLabel;
    EditFileName: TEdit;
    Label9: TLabel;
    EditExtension: TEdit;
    Label10: TLabel;
    EditComment: TEdit;
    CheckBoxlogSweep: TCheckBox;
    TabFit: TTabSheet;
    fitSHOalwaysCheck: TCheckBox;
    Label16: TLabel;
    FitWidthEdit: TEdit;
    Label17: TLabel;
    FitColorClrBox: TColorBox;
    procedure CancelBtnClick(Sender: TObject);
    procedure xAxisCheckClick(Sender: TObject);
    procedure EditHistoryChange(Sender: TObject);
    procedure CheckBoxVectorsClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure EditAverageChange(Sender: TObject);
    procedure ComboBoxDataPointsChange(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure EditFRangeChange(Sender: TObject);
    procedure CheckBoxNumberedClick(Sender: TObject);
    procedure CheckBoxCommentClick(Sender: TObject);
    procedure EditCommentChange(Sender: TObject);
    procedure EditExtensionChange(Sender: TObject);
    procedure CheckBoxContinClick(Sender: TObject);
    procedure CheckBoxWobbelClick(Sender: TObject);
    procedure ComboBoxDelimiterChange(Sender: TObject);
    procedure EditFileNameChange(Sender: TObject);
    procedure CheckBoxlogSweepClick(Sender: TObject);
    procedure fitSHOalwaysCheckClick(Sender: TObject);
    procedure FitWidthEditKeyPress(Sender: TObject; var Key: Char);
    procedure FitWidthEditChange(Sender: TObject);
    procedure FitColorClrBoxChange(Sender: TObject);
  private
  public
  end;

var
  LockInOptionForm: TLockInOptionForm;

implementation

uses dnc;

{$R *.dfm}

procedure TLockInOptionForm.CancelBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TLockInOptionForm.xAxisCheckClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','xAxis',xAxisCheck.Checked);

  EditFRange.Enabled    :=xAxisCheck.Checked;
  EditFRange.ReadOnly   :=not xAxisCheck.Checked;
end;

procedure TLockInOptionForm.EditHistoryChange(Sender: TObject);
var i : integer;

begin
  try
    i:=StrToInt(EditHistory.Text);
    if i<0 then
      i:=0;
    if i>100 then i:=100;
    EditHistory.Text:=IntToStr(i);
    EditHistory.Color:=clWindow;
    IniFile.WriteString('dncopt','history',EditHistory.Text);
    dncForm.UseLockInOptions;
  except
    EditHistory.Color:=clRed;
  end;
end;

procedure TLockInOptionForm.FitColorClrBoxChange(Sender: TObject);
begin
  IniFile.WriteInteger('dncopt', 'fitSHOcolor', FitColorClrBox.ItemIndex);
  dncForm.DisplaySpectra;
end;

procedure TLockInOptionForm.fitSHOalwaysCheckClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt', 'fitSHOalways', fitSHOalwaysCheck.Checked);
  dncForm.DisplaySpectra;
end;

procedure TLockInOptionForm.CheckBoxVectorsClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','vector',CheckBoxVectors.Checked);
end;

procedure TLockInOptionForm.FitWidthEditChange(Sender: TObject);
var
  Key: Char;
begin
  Key := #13;
  FitWidthEditKeyPress(FitWidthEdit, Key);
end;

procedure TLockInOptionForm.FitWidthEditKeyPress(Sender: TObject;
  var Key: Char);
var
  lVal: Integer;
begin
  if Key = #13 then begin
    try
      lVal := StrToInt(FitWidthEdit.Text);
      IniFile.WriteInteger('dncopt', 'fitSHOwidth', lVal);
      dncForm.DisplaySpectra;
      FitWidthEdit.Color := clWhite;
    except
      FitWidthEdit.Color := clRed;
    end;
  end else
    FitWidthEdit.Color := clSilver;
end;

procedure TLockInOptionForm.FormCreate(Sender: TObject);
begin
  Top:=IniFile.ReadInteger('dncopt','FormPosTop',1);
  Left:=IniFile.ReadInteger('dncopt','FormPosLeft', 10);

  //save
  EditFileName.Text:=IniFile.ReadString('dncopt','SaveName','c:\temp\noname');
  EditExtension.Text:=IniFile.ReadString('dncopt','SaveExt','txt');
  ComboBoxDelimiter.ItemIndex:=IniFile.ReadInteger('dncopt','DelimiterSave',0);
  CheckBoxNumbered.Checked:=IniFile.ReadBool('dncopt','SaveNumbered',false);
  EditComment.Visible:=IniFile.ReadBool('dncopt','SaveComment',false);
  EditComment.Text:=IniFile.ReadString('dncopt','Comment','');
  CheckBoxComment.Checked:=IniFile.ReadBool('dncopt','SaveComment',false);
  xAxisCheck.Checked:=IniFile.ReadBool('dncopt','xAxis',true);

  //aquire
  EditAverage.Text:=IniFile.ReadString('dncopt','average','0');
  ComboBoxDataPoints.Text:=IniFile.ReadString('dncopt','datapoints','512');
  EditFRange.Text:=IniFile.ReadString('dnc','Popup0','20k-400k');
  CheckBoxlogSweep.Checked:=IniFile.ReadBool('dncopt','LogSweep', false);

  if IniFile.ReadInteger('dncopt','ContAverage',-1)<0 then
    CheckBoxContin.Checked:=false
  else
    CheckBoxContin.Checked:=true;
  CheckBoxWobbel.Checked:=IniFile.ReadBool('dncopt','Wobbel',false);

  //view
  CheckBoxVectors.Checked:=IniFile.ReadBool('dncopt','vector',true);
  EditHistory.Text:=IniFile.ReadString('dncopt','history','0');

  //Fit March 20
  fitSHOalwaysCheck.Checked := IniFile.ReadBool('dncopt', 'fitSHOalways', false);
  FitWidthEdit.Text := IniFile.ReadString('dncopt', 'fitSHOwidth', '1');
  FitColorClrBox.ItemIndex := IniFile.ReadInteger('dncopt', 'fitSHOcolor', 1);

  dncForm.UseLockInOptions;
end;

procedure TLockInOptionForm.EditAverageChange(Sender: TObject);
var i : integer;
begin
  try
    i:=StrToInt(EditAverage.Text);
    if i<1 then i:=1;
    if i>3000 then i:=3000;
    EditAverage.Text:=IntToStr(i);
    EditAverage.Color:=clWindow;
    IniFile.WriteString('dncopt','average',EditAverage.Text);
    dncForm.UseLockInOptions;
  except
    EditAverage.Color:=clRed;
  end;
end;

procedure TLockInOptionForm.ComboBoxDataPointsChange(Sender: TObject);
begin
  IniFile.WriteString('dncopt','datapoints',ComboBoxDataPoints.Text);
  dncForm.UseLockInOptions;
end;

procedure TLockInOptionForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('dncopt','FormPosLeft',Left);
  IniFile.WriteInteger('dncopt','FormPosTop',Top);
end;

procedure TLockInOptionForm.EditFRangeChange(Sender: TObject);
begin
  if pos('-',EditFRange.Text)<>0 then begin
    EditFRange.Color:=clWindow;
    IniFile.WriteString('dnc','Popup0',EditFRange.Text);
    dncForm.UseLockInOptions;
  end else
    EditFRange.Color:=clRed;
end;

procedure TLockInOptionForm.CheckBoxNumberedClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','SaveNumbered',CheckBoxNumbered.Checked );
  if CheckBoxNumbered.Checked then begin
    Label4.Visible:=true;
    Label4.Caption:='next nr.:'
       + IntToStr(IniFile.ReadInteger('dncopt','NextNumber',0));
  end else begin
    Label4.Visible:=false;
  end;
end;

procedure TLockInOptionForm.CheckBoxCommentClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','SaveComment',CheckBoxComment.Checked);
  EditComment.Visible:=CheckBoxComment.Checked;
end;

procedure TLockInOptionForm.EditCommentChange(Sender: TObject);
begin
  IniFile.WriteString('dncopt','Comment',EditComment.Text);
end;

procedure TLockInOptionForm.EditExtensionChange(Sender: TObject);
begin
  IniFile.WriteString('dncopt','SaveExt',EditExtension.Text);
end;

procedure TLockInOptionForm.EditFileNameChange(Sender: TObject);
begin
  IniFile.WriteString('dncopt','SaveName',EditFileName.Text);
end;

procedure TLockInOptionForm.CheckBoxContinClick(Sender: TObject);
begin
  if CheckBoxContin.Checked then
    IniFile.WriteInteger('dncopt','ContAverage',0)
  else
    IniFile.WriteInteger('dncopt','ContAverage',-1);

  dncForm.UseLockInOptions;
end;

procedure TLockInOptionForm.CheckBoxlogSweepClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','LogSweep',CheckBoxlogSweep.Checked);
end;

procedure TLockInOptionForm.CheckBoxWobbelClick(Sender: TObject);
begin
  IniFile.WriteBool('dncopt','Wobbel',CheckBoxWobbel.Checked);
end;

procedure TLockInOptionForm.ComboBoxDelimiterChange(Sender: TObject);
begin
  IniFile.WriteInteger('dncopt','DelimiterSave',ComboBoxDelimiter.ItemIndex);
end;

end.

