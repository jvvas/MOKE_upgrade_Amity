unit Oszi2Options;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls;

type
  TOszi2OptionForm = class(TForm)
    Pages: TPageControl;
    SaveTabSheet: TTabSheet;
    Label3: TLabel;
    Label4: TLabel;
    Label2: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    xAxisCheck: TCheckBox;
    CheckBoxNumbered: TCheckBox;
    CheckBoxComment: TCheckBox;
    ComboBoxDelimiter: TComboBox;
    EditFileName: TEdit;
    EditExtension: TEdit;
    EditComment: TEdit;
    View: TTabSheet;
    CheckBoxVectors: TCheckBox;
    TabSheet1: TTabSheet;
    AquFrameCheckBox: TCheckBox;
    HeaderCheckBox: TCheckBox;
    CheckBox1: TCheckBox;
    LongTermEdit: TEdit;
    Label1: TLabel;
    Label5: TLabel;
    CheckBoxFFT: TCheckBox;
    GroupBox1: TGroupBox;
    RefInLevelCheckBox: TCheckBox;
    TiggerOnComboBox: TComboBox;
    y4AxisCheck: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure UseOsziOptClick(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
    procedure LongTermEditKeyPress(Sender: TObject; var Key: Char);
    procedure LongTermEditChange(Sender: TObject);
    procedure RefInLevelCheckBoxClick(Sender: TObject);
    procedure TiggerOnComboBoxChange(Sender: TObject);
  private
    InitIsDone : boolean;
  public
    { Public declarations }
  end;

var
  Oszi2OptionForm: TOszi2OptionForm;

implementation

{$R *.dfm}

uses Exch, Oszi2, InOut;

procedure TOszi2OptionForm.FormCreate(Sender: TObject);
var Key : char;
begin
  Left:=IniFile.ReadInteger('osziopt','FormPosLeft',10);
  Top:=IniFile.ReadInteger('osziopt','FormPosTop',1);

  InitIsDone:=false;
  //save
  EditFileName.Text:=IniFile.ReadString('osziopt','SaveName','c:\temp\noname');
  EditExtension.Text:=IniFile.ReadString('osziopt','SaveExt','dat');
  ComboBoxDelimiter.ItemIndex:=IniFile.ReadInteger('osziopt','DelimiterSave',0);
  CheckBoxNumbered.Checked:=IniFile.ReadBool('osziopt','SaveNumbered',false);
  HeaderCheckBox.Checked:=IniFile.ReadBool('osziopt','SaveHeader',false);

  CheckBoxComment.Checked:=IniFile.ReadBool('osziopt','SaveComment',false);
  EditComment.Visible:=CheckBoxComment.Checked;
  Label10.Visible:=CheckBoxComment.Checked;
  EditComment.Text:=IniFile.ReadString('osziopt','Comment','');

  xAxisCheck.Checked:=IniFile.ReadBool('osziopt','xAxis',true);
  y4AxisCheck.Checked:=IniFile.ReadBool ('osziopt','Ch4On', false); // Jan. 21
  IniFile.WriteBool ('osziopt','Ch4On', y4AxisCheck.Checked); // Jan. 21

  //Acquire
  //dec. 20 if not USBLockin then TabSheet1.Visible:=false; // no longterm data
  AquFrameCheckBox.Checked:=IniFile.ReadBool('osziopt','AcqFrame',false);
  LongTermEdit.Text:=IniFile.ReadString('osziopt','LongTermDataPoints','10000');
  Key:=#13;
  LongTermEditKeyPress(LongTermEdit, Key);
  CheckBox1.Checked:=IniFile.ReadBool('Osziopt','LongTermEnable',false);
  CheckBox1Click(CheckBox1);
  //dec. 20  ItemIndex<1 _>off
  RefInLevelCheckBox.Checked:=IniFile.ReadBool('Osziopt','RefInLevelCheckBox',false);;
  TiggerOnComboBox.ItemIndex:=IniFile.ReadInteger('Osziopt','TiggerOnCombo',0);

  //view
  CheckBoxVectors.Checked:=IniFile.ReadBool('osziopt','vector',true);
  CheckBoxFFT.Checked:=    IniFile.ReadBool('osziopt','logFFT',false);


  InitIsDone:=true; // avoide calling UseOsziOptClick(Sender:...
  Application.ProcessMessages;
  UseOsziOptClick(Sender); // but call now

end;

procedure TOszi2OptionForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('osziopt','FormPosLeft',Left);
  IniFile.WriteInteger('osziopt','FormPosTop',Top);
end;

procedure TOszi2OptionForm.UseOsziOptClick(Sender: TObject);
var
  RefLevel : boolean;
begin
  if not InitIsDone then exit;
  //Save
  IniFile.WriteString('osziopt','SaveName','"'+EditFileName.Text+'"');
  IniFile.WriteString('osziopt','SaveExt','"'+EditExtension.Text+'"');

  IniFile.WriteBool('osziopt','SaveNumbered',CheckBoxNumbered.Checked);
  if CheckBoxNumbered.Checked then begin
    Label4.Visible:=true;
    Label4.Caption:='next nr.:'
       + IntToStr(IniFile.ReadInteger('osziopt','NextNumber',0));
  end else begin
    Label4.Visible:=false;
  end;

  IniFile.WriteBool('osziopt','SaveHeader',HeaderCheckBox.Checked);

  IniFile.WriteBool('osziopt','SaveComment',CheckBoxComment.Checked);
  Label10.Visible:=CheckBoxComment.Checked;
  EditComment.Visible:=CheckBoxComment.Checked;
  IniFile.WriteString('osziopt','Comment','"'+EditComment.Text+'"');

  IniFile.WriteBool('osziopt','xAxis', xAxisCheck.Checked);
  IniFile.WriteInteger('osziopt','DelimiterSave',ComboBoxDelimiter.ItemIndex);
  IniFile.WriteBool   ('osziopt','Ch4On', y4AxisCheck.Checked); // Jan. 21


  //Acquire
  IniFile.WriteBool('osziopt','AcqFrame',AquFrameCheckBox.Checked);
  Oszi2Form.InitLongTermData;
  RefLevel :=IniFile.ReadBool('Osziopt','RefInLevelCheckBox',false); // dec. 20
  //dec. 20
  Lockin.TiggerOn:=IniFile.ReadInteger('Osziopt','TiggerOnCombo',0);
  if RefLevel<> Lockin.RefInLevelHigh then begin
    Lockin.RefInLevelHigh:=RefLevel;
    InoutForm.SetLockInParameter;
  end;
  Oszi2Form.TriggerLabel.Visible:=boolean(Lockin.TiggerOn>=1);

  // view
  IniFile.WriteBool('osziopt','vector',CheckBoxVectors.Checked);
  if CheckBoxFFT.Visible then
    IniFile.WriteBool('osziopt','logFFT',CheckBoxFFT.Checked)
  else
  IniFile.WriteBool('osziopt','logFFT', false);
end;

procedure TOszi2OptionForm.CheckBox1Click(Sender: TObject);
begin
  LongTermEdit.Enabled:=CheckBox1.Checked;
  IniFile.WriteBool('Osziopt','LongTermEnable',CheckBox1.Checked);
  UseOsziOptClick(CheckBox1);
end;

procedure TOszi2OptionForm.LongTermEditKeyPress(Sender: TObject; var Key: Char);
var DataPoints : longint;
begin
  if Key=#13 then begin//enter
    With Sender as TEdit do
      try
        Color:=clWhite; // default
        DataPoints:=StrToInt(Text);
        IniFile.WriteInteger('Osziopt','LongTermDataPoints',DataPoints);
        Oszi2Form.InitLongTermData;
      except
        Color:=clRed;
      end;
    Key:=#0;
  end;
end;

procedure TOszi2OptionForm.LongTermEditChange(Sender: TObject);
begin
  with Sender as TEdit do
    Color:=clSilver;
end;

//dec. 20
procedure TOszi2OptionForm.RefInLevelCheckBoxClick(Sender: TObject);
begin
  IniFile.WriteBool('Osziopt','RefInLevelCheckBox',RefInLevelCheckBox.Checked);
  UseOsziOptClick (RefInLevelCheckBox);
end;

procedure TOszi2OptionForm.TiggerOnComboBoxChange(Sender: TObject);
begin
  IniFile.WriteInteger('Osziopt','TiggerOnCombo',TiggerOnComboBox.ItemIndex);
  UseOsziOptClick (TiggerOnComboBox);
end;

end.
