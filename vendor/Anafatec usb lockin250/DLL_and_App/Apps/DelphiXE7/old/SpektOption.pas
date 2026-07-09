unit SpektOption;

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

uses
  Windows, Messages, SysUtils,
  // Variants,
  Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, ExtCtrls,
  Exch;

type
  TSpektOptionForm = class(TForm)
    CopyToPanel: TPanel;
    Pages: TPageControl;
    SaveTabSheet: TTabSheet;
    Label3: TLabel;
    Label4: TLabel;
    Label2: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    xAxisCheck: TCheckBox;
    CheckBoxNumbered: TCheckBox;
    CheckBoxComment: TCheckBox;
    ComboBoxDelimiter: TComboBox;
    EditFileName: TEdit;
    EditExtension: TEdit;
    AquTabSheet: TTabSheet;
    Label1: TLabel;
    Label5: TLabel;
    ComboBoxDataPoints: TComboBox;
    CheckBoxContin: TCheckBox;
    EditAverage: TEdit;
    View: TTabSheet;
    Label6: TLabel;
    CheckBoxVectors: TCheckBox;
    EditHistory: TEdit;
    CheckBoxAutoSave: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure CancelBtnClick(Sender: TObject);
    procedure CheckBoxCommentClick(Sender: TObject);
    procedure EditExtensionChange(Sender: TObject);
    procedure CheckBoxNumberedClick(Sender: TObject);
    procedure xAxisCheckClick(Sender: TObject);
    procedure ComboBoxDelimiterChange(Sender: TObject);
    procedure CheckBoxAutoSaveClick(Sender: TObject);
    procedure EditFileNameChange(Sender: TObject);
    procedure EditAverageChange(Sender: TObject);
    procedure CheckBoxContinClick(Sender: TObject);
    procedure ComboBoxDataPointsChange(Sender: TObject);
    procedure EditHistoryChange(Sender: TObject);
    procedure CheckBoxVectorsClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  SpektOptionForm: TSpektOptionForm;

implementation

uses Spekt;

{$R *.dfm}

procedure TSpektOptionForm.FormCreate(Sender: TObject);
begin
  Left:=IniFile.ReadInteger('FormPosLeft','SpektOpt',10);
  Top:=IniFile.ReadInteger('SpektOpt','FormPosTop',1);

    //save
  EditFileName.Text:=IniFile.ReadString('SpektOpt','SaveName','c:\temp\noname');
  EditExtension.Text:=IniFile.ReadString('SpektOpt','SaveExt','');
  CheckBoxNumbered.Checked:=IniFile.ReadBool('SpektOpt','SaveNumbered',false);
  CheckBoxAutoSave.Checked:=IniFile.ReadBool('SpektOpt','AutoSave',false);
  CheckBoxComment.Checked:=IniFile.ReadBool('SpektOpt','SaveComment',false);
  xAxisCheck.Checked:=IniFile.ReadBool('SpektOpt','xAxis',false);
  ComboBoxDelimiter.ItemIndex:=IniFile.ReadInteger('SpektOpt','DelimiterSave',0);
   //Acquire
  EditAverage.Text:=IniFile.ReadString('SpektOpt','CountAverage','1');
  CheckBoxContin.Checked:=IniFile.ReadBool('SpektOpt','Contin',false);
  ComboBoxDataPoints.Text:=IniFile.ReadString('SpektOpt','DataPoints','???');
  //View
  EditHistory.Text:=IniFile.ReadString('SpektOpt','History','0');
  CheckBoxVectors.Enabled:=IniFile.ReadBool('SpektOpt','Vectors',false);
end;

procedure TSpektOptionForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('SpektOpt','FormPosLeft',Left);
  IniFile.WriteInteger('SpektOpt','FormPosTop',Top);
end;

procedure TSpektOptionForm.CancelBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TSpektOptionForm.CheckBoxCommentClick(Sender: TObject);
begin
  IniFile.WriteBool('SpektOpt','SaveComment',CheckBoxComment.Checked);
  SpektForm.UseSpektOptions;
end;

procedure TSpektOptionForm.EditExtensionChange(Sender: TObject);
begin
  IniFile.WriteString('SpektOpt','SaveExt',EditExtension.Text);
end;

procedure TSpektOptionForm.EditFileNameChange(Sender: TObject);
begin
  IniFile.WriteString('SpektOpt','SaveName',EditFileName.Text);
end;


procedure TSpektOptionForm.CheckBoxNumberedClick(Sender: TObject);
begin
  IniFile.WriteBool('SpektOpt','SaveNumbered',CheckBoxNumbered.Checked );
  if CheckBoxNumbered.Checked then begin
    Label4.Visible:=true;
    Label4.Caption:='next nr.:'
       + IntToStr(IniFile.ReadInteger('SpektOpt','NextNumber',0));
  end else begin
    Label4.Visible:=false;
  end;

end;

procedure TSpektOptionForm.xAxisCheckClick(Sender: TObject);
begin
  IniFile.WriteBool('SpektOpt','xAxis',xAxisCheck.Checked);
end;

procedure TSpektOptionForm.ComboBoxDelimiterChange(Sender: TObject);
begin
  IniFile.WriteInteger('SpektOpt','DelimiterSave',ComboBoxDelimiter.ItemIndex);
end;

procedure TSpektOptionForm.CheckBoxAutoSaveClick(Sender: TObject);
begin
  IniFile.WriteBool('SpektOpt','AutoSave',CheckBoxAutoSave.Checked);
  SpektForm.UseSpektOptions;

end;


procedure TSpektOptionForm.EditAverageChange(Sender: TObject);
var i : integer;
begin
  with Sender as TEdit do begin
    try
      i:=StrToInt(Text);
      EditAverage.Text:=IntToStr(i);
      Color:=clWhite;
      IniFile.WriteString('SpektOpt','CountAverage','1');
    except
      Color:=clRed;
    end;
  end;
end;

procedure TSpektOptionForm.CheckBoxContinClick(Sender: TObject);
begin
  IniFile.WriteBool('SpektOpt','Contin',CheckBoxContin.Checked);
end;

procedure TSpektOptionForm.ComboBoxDataPointsChange(Sender: TObject);
begin
 IniFile.WriteString('SpektOpt','DataPoints',
    ComboBoxDataPoints.Items[ComboBoxDataPoints.ItemIndex]);
end;

procedure TSpektOptionForm.EditHistoryChange(Sender: TObject);
var i : integer;
begin
  with Sender as TEdit do begin
    try
      i:=StrToInt(Text);
      if i<>0 then
        ShowMessagePos ('Sorry doesn´t work!',300,200);
      i:=0;
      EditHistory.Text:=IntToStr(i);
      IniFile.WriteString('SpektOpt','History',EditHistory.Text);
      Color:=clWhite;
    except
      Color:=clRed;
    end;
  end;
end;

procedure TSpektOptionForm.CheckBoxVectorsClick(Sender: TObject);
begin
  ShowMessagePos ('Sorry allway pixels!',300,200);
  IniFile.ReadBool('SpektOpt','Vectors',CheckBoxVectors.Enabled);
end;

end.
