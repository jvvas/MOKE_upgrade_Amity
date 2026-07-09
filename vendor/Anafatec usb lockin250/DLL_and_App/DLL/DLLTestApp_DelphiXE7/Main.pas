unit Main;

// Copyright (C) 2007 Falk Mueller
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
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, UITypes, Vcl.Menus;

type
  TDisplay = record
    Channel : integer;
    PhysUnit : String;
    PhysGain : real;
    Precision: integer;
    Digits : integer;
    ActivMenuItem : integer;
  end;


type
  TForm1 = class(TForm)
    GroupBox1: TGroupBox;
    Label2: TLabel;
    Edit1: TEdit;
    GroupBox2: TGroupBox;
    Label3: TLabel;
    Edit3: TEdit;
    GroupBox3: TGroupBox;
    Label4: TLabel;
    Edit4: TEdit;
    GroupBox4: TGroupBox;
    Edit5: TEdit;
    GroupBox5: TGroupBox;
    ComboBox1: TComboBox;
    GroupBox6: TGroupBox;
    ComboBox2: TComboBox;
    RadioGroup1: TRadioGroup;
    InputRadio1: TRadioButton;
    InputRadio10: TRadioButton;
    InputRadio100: TRadioButton;
    Panel1: TPanel;
    Label1: TLabel;
    Label5: TLabel;
    ComboBox3: TComboBox;
    Timer1: TTimer;
    GroupBox7: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    PopupMenu1: TPopupMenu;
    N10V1: TMenuItem;
    N1V1: TMenuItem;
    ConnectEdit: TEdit;
    GroupBox8: TGroupBox;
    Edit2: TEdit;
    Label6: TLabel;
    GroupBox9: TGroupBox;
    Label7: TLabel;
    Edit6: TEdit;
    GroupBox10: TGroupBox;
    Edit7: TEdit;
    GroupBox11: TGroupBox;
    Label9: TLabel;
    Edit8: TEdit;
    GroupBox12: TGroupBox;
    ComboBox4: TComboBox;
    procedure Edit1KeyPress(Sender: TObject; var Key: Char);
    procedure FormCreate(Sender: TObject);
    procedure Edit3KeyPress(Sender: TObject; var Key: Char);
    procedure Edit4KeyPress(Sender: TObject; var Key: Char);
    procedure Edit5KeyPress(Sender: TObject; var Key: Char);
    procedure ComboBox1Change(Sender: TObject);
    procedure ComboBox2Change(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure ComboBox3Change(Sender: TObject);
    procedure InputRadio1Click(Sender: TObject);
    procedure InputRadio10Click(Sender: TObject);
    procedure InputRadio100Click(Sender: TObject);
    procedure RadioButtonAcClick(Sender: TObject);
    procedure RadioButtonDcClick(Sender: TObject);
    procedure N10V1Click(Sender: TObject);
    procedure N1V1Click(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure Label1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ConnectEditChange(Sender: TObject);
    procedure ConnectEditKeyPress(Sender: TObject; var Key: Char);
    procedure EditChange(Sender: TObject);
    procedure Edit2KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditPIDKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ComboBox4Change(Sender: TObject);
  private
    Display : array[0..3] of tDisplay;
    procedure FillComboBox1(); //FilterTime Feb. 18
    procedure Init_Lockin; // sep. function May 18
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

  function _SetLockInFreq   (freq : real) : real; cdecl;  external 'LockIn.dll';
  procedure _SetLockInAmpl  (Ampl : real);  cdecl;  external 'LockIn.dll';
  function  _SetLockInPhase (Phase : real): double; cdecl;  external 'LockIn.dll';
  function  _SetLockInHarm  (Harmonic : integer) : integer; cdecl;  external 'LockIn.dll';
  function  _SetLockInPllOn (PllOn : integer) : integer;cdecl;  external 'LockIn.dll';

  function  _SetLockInTimeConst (TimeConst : integer) : integer; cdecl;  external 'LockIn.dll';
  function  _SetLockInRollOff   (RollOff : integer) : integer; cdecl;  external 'LockIn.dll';
  function  _SetLockInHardGain  (Gain : integer) : integer; cdecl;  external 'LockIn.dll';

  function _GetLockInChannel (Channel : integer) : double; cdecl;  external 'LockIn.dll';
  function _GetLockInStatus : integer; cdecl;  external 'LockIn.dll';
  // new in Ver. 1.05
  function  _SetLockInCoupling  (Ac : integer) : integer; cdecl;  external 'LockIn.dll';
  // Ver. 1.06
  procedure _SetLockInAUX (Channel, Input: Longint; MaxRange : Double); cdecl;  external 'LockIn.dll';
  //Feb. 17
  function _IsUSBLockin () : integer; cdecl;  external 'LockIn.dll';
  //May 18
  function _GetVersion : PChar; cdecl;  external 'LockIn.dll';
  function _SetUsedDevice (FullName: PChar) : longbool; cdecl;  external 'LockIn.dll';
  function _SetLockInPID (Channel, Input : LongInt; Offset, Kp, Ti, Td: Double):boolean;  cdecl;  external 'LockIn.dll';

implementation

{$R *.dfm}

var
  USBLockin : boolean;

procedure TForm1.FormCreate(Sender: TObject);
begin
  Init_Lockin;
end;

procedure TForm1.Init_Lockin;
var
  Key : char;
  Gain : integer;
  SVersion : String;
begin
  FormatSettings.DecimalSeparator:='.'; // use english metrix
  //set default parameter
  ComboBox4.ItemIndex := 0; //add May 21

  Edit1.Text:='100000';  // Frequency
  Key:=#13;
  Edit1KeyPress(Edit1, Key);

  Edit3.Text:='0.1'; // Amplitude
  Key:=#13;
  Edit3KeyPress(Edit3, Key);

  Edit4.Text:='0'; // Phase
  Key:=#13;
  Edit4KeyPress(Edit4, Key);

  Edit5.Text:='1'; // Harmonic
  Key:=#13;
  Edit5KeyPress(Edit5, Key);

  try // Feb. 18
    FillComboBox1(); //FilterTime
  finally

  end;

  ComboBox1.ItemIndex:=3;  // Filter time
  ComboBox1.OnChange(ComboBox1);

  ComboBox2.ItemIndex:=1;   // RollOff
  ComboBox2.OnChange(ComboBox2);

  ComboBox3.ItemIndex:=2;      // Display R
  ComboBox3Change(ComboBox3);

  Gain:=1;
  _SetLockInHardGain(Gain);

  RadioButtonDcClick(Self); // dc

  //May 18
  SVersion:=_GetVersion();
  USBLockin:=boolean(_IsUSBLockin);
  if USBLockin then begin
    Caption:='USB lockin '+SVersion;
    Label1.OnMouseDown:=Label1MouseDown; // enable PopupMenu
    GroupBox8.Visible:=true; // Set AUX1 const Voltage
    Edit2.Text:='0';
    Edit6.Text:='0'; // PID Offset
    Edit7.Text:='1'; // PID Kp
    Edit8.Text:='inf'; // PID Ki
    ClientHeight := GroupBox9.Top + GroupBox9.Height + 10;
  end else begin
    Caption:='lockin '+SVersion;
    Label1.OnMouseDown:=nil;
    GroupBox8.Visible:=false; // Set AUX1 const Voltage
    ClientHeight := ConnectEdit.Top-10;
  end;

end;


procedure TForm1.Edit1KeyPress(Sender: TObject; var Key: Char);
var freq : real;
begin
  Edit1.Color:=clSilver;
  if Key=#13 then
    try
      freq:=StrToFloat(Edit1.Text);
      freq := _SetLockInFreq (freq); // calls dll, returns frequency
      Edit1.Text:=FloatToStrF(freq, ffGeneral, 8,2);
      Edit1.Color:=clWindow;
      Key:=#0; // avoid beep
    except
      Edit1.Color:=clRed;
    end;
end;


procedure TForm1.EditChange(Sender: TObject);
begin
  if Sender is TEdit then
    with Sender as TEdit do
      Color:=clSilver;
end;

//May 18
procedure TForm1.Edit2KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Val : real;
begin
  if Key=13 then begin // enter key then
    try
      Val:= StrToFloat(Edit2.Text);
      _SetLockInAUX (0, 1, Val); // 0->AUX1, 1-> const. Voltage as MaxRange
      Edit2.Color:=clWhite;

      Edit6.Color:=clSilver;
      Edit7.Color:=clSilver;
      Edit8.Color:=clSilver;

    except
      Edit2.Color:=clRed;
    end;
  end;
end;

procedure TForm1.ConnectEditChange(Sender: TObject);
begin
  ConnectEdit.Color:=clSilver;
end;

procedure TForm1.ConnectEditKeyPress(Sender: TObject; var Key: Char);

begin
  if Key =#13  then begin
    if _SetUsedDevice(PChar(ConnectEdit.Text)) then begin
      ConnectEdit.Color:=clWhite;

      Init_Lockin;
    end else
      ConnectEdit.Color:=clRed;
  end;
end;

procedure TForm1.Edit3KeyPress(Sender: TObject; var Key: Char);
var Ampl : real;
begin
  Edit3.Color:=clSilver;
  if Key=#13 then
    try
      Ampl:=StrToFloat(Edit3.Text);
      _SetLockInAmpl (Ampl); // calls dll
      Edit3.Text:=FloatToStrF(Ampl, ffGeneral, 5, 3);
      Edit3.Color:=clWindow;
      Key:=#0; // avoid beep
    except
      Edit3.Color:=clRed;
    end;
end;

procedure TForm1.Edit4KeyPress(Sender: TObject; var Key: Char);
var Phase : real;
begin
  Edit4.Color:=clSilver;
  if Key=#13 then
    try
      Phase:=StrToFloat(Edit4.Text);
      _SetLockInPhase (Phase); // calls dll, returns phase
      Edit4.Text:=FloatToStrF(Phase, ffGeneral, 5, 3);
      Edit4.Color:=clWindow;
      Key:=#0; // avoid beep
    except
      Edit4.Color:=clRed;
    end;

end;

procedure TForm1.Edit5KeyPress(Sender: TObject; var Key: Char);
var Harm : integer;
begin
  Edit5.Color:=clSilver;
  if Key=#13 then
    try
      Harm:=StrToInt(Edit5.Text);
      _SetLockInHarm (Harm); // calls dll, returns Harm
      Edit5.Text:=FloatToStrF(Harm, ffGeneral, 5, 3);
      Edit5.Color:=clWindow;
      Key:=#0; // avoid beep
    except
      Edit5.Color:=clRed;
    end;
end;

procedure TForm1.EditPIDKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  Offset, Kp, Ti : real;
begin
  if Key=13 then begin
    Edit2.Color:=clSilver; // Offset voltage disabled

    try
      Offset:=StrToFloat(Edit6.Text);
      Edit6.Color:=clWhite;
    except
      Edit6.Color:=clRed;
      exit;
    end;
    try
      Kp:=StrToFloat(Edit7.Text);
      Edit7.Color:=clWhite;
    except
      Edit7.Color:=clRed;
      exit;
    end;
    try
      if Pos('inf',Edit8.Text)>0  then
        Ti:=0  // inf is coded as 0
      else
        Ti:=StrToFloat(Edit8.Text);
      Edit8.Color:=clWhite;
    except
      Edit8.Color:=clRed;
      exit;
    end;

    // 0=AUX1 12=R
    if _SetLockInPID (0, 12, Offset, Kp, Ti, 0)then begin // succ
      GroupBox9.Color:=clBtnFace;
      GroupBox10.Color:=clBtnFace;
      GroupBox11.Color:=clBtnFace;
    end else begin // fail
      GroupBox9.Color:=clRed;
      GroupBox10.Color:=clRed;
      GroupBox11.Color:=clRed;
    end;


  end;
end;

procedure TForm1.ComboBox1Change(Sender: TObject);
var Index : integer;
begin
  Index:=ComboBox1.ItemIndex;
  _SetLockInTimeConst(Index);
  if Index<>ComboBox1.ItemIndex then
    MessageDlg('This TimeConstant is not supported!',mtError,[mbOK],0)
end;

procedure TForm1.ComboBox2Change(Sender: TObject);
var Index : integer;
begin
  Index:=ComboBox2.ItemIndex;
  _SetLockInRollOff(Index);
  if Index<>ComboBox2.ItemIndex then
    MessageDlg('This RollOff is not supported!',mtError,[mbOK],0)
end;

procedure TForm1.Timer1Timer(Sender: TObject);
var
  Contens : real;
  Channel, Status : integer;
  freq : real;
begin
  Channel:=ComboBox3.ItemIndex;
  Contens:=_GetLockInChannel(Channel);
  with Display[0] do
    Label1.Caption:=
      FloatToStrF(Contens*PhysGain, ffFixed, Precision, Digits)+' '+physUnit;

  Status:=_GetLockInStatus;
  if (Status and 2)<>0 then begin
    RadioGroup1.Color:=clRed;
  end else begin
    RadioGroup1.Color:=clBtnFace;
  end;
  //May 21
  if ComboBox4.ItemIndex>0 then begin // pll on
    freq:=_SetLockInFreq (-1); // calls dll, returns frequency
    Edit1.Text := FloatToStrF(freq, ffFixed, 6, 0);
  end;
end;

procedure TForm1.ComboBox3Change(Sender: TObject);
begin
  case ComboBox3.ItemIndex of
  0, 1, 2, 4 : begin//x, y, z, ADC=in
              Display[0].PhysUnit:='V';
              Display[0].Precision:=9;
              Display[0].Digits:=6;
              Display[0].PhysGain:=1; //can be used for m=1e-3(milli) k=1e3(kilo) M=1e6(Mega)
            end;
  3 : begin // phi
              Display[0].PhysUnit:='°';
              Display[0].Precision:=9;
              Display[0].Digits:=3;
              Display[0].PhysGain:=1; //

      end;
  else
    Display[0].PhysUnit:='off';
  end;

  //Test AUX
  case ComboBox3.ItemIndex of
  0, 1, 2 : //x, y, R
      //Channel, Input: Longint; MaxRange : Double);
    _SetLockInAUX (0, 10+ComboBox3.ItemIndex, 1.0);

  3 : // phi
    _SetLockInAUX (0, 13, 180);
  end;

end;

//add May 21
procedure TForm1.ComboBox4Change(Sender: TObject);
var
  Index : integer;
  freq : real;
begin
  index := ComboBox4.ItemIndex;
  _SetLockInPllOn(index);
  if Index=0 then begin
    freq:=StrToFloat(Edit1.Text);
    _SetLockInFreq (freq); // calls dll, returns frequency
  end;
end;

procedure TForm1.InputRadio1Click(Sender: TObject);
var Gain : integer;
begin
  Gain:=1;
  _SetLockInHardGain(Gain);
end;

procedure TForm1.Label1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (Button=mbRight) and (ComboBox3.ItemIndex<3) and UsbLockin then
    PopupMenu1.Popup(
      left+Panel1.Left+Label1.Left+x,
      Top+Panel1.Top+Label1.Top+y);

end;

//MaxRange =  10V
procedure TForm1.N10V1Click(Sender: TObject);
begin
  N10V1.Checked:=true;
  N1V1.Checked:=false;
  _SetLockInAUX (0, 10+ComboBox3.ItemIndex, 10.0);

  Edit2.Color:=clSilver; // const Voltage invalid
  Edit6.Color:=clSilver; // PID invalid
  Edit7.Color:=clSilver; // PID invalid
  Edit8.Color:=clSilver; // PID invalid
end;

//MaxRange = 1V
procedure TForm1.N1V1Click(Sender: TObject);
begin
  N10V1.Checked:=false;
  N1V1.Checked:=true;
  _SetLockInAUX (0, 10+ComboBox3.ItemIndex, 1.0);

  Edit2.Color:=clSilver; // const Voltage invalid
  Edit6.Color:=clSilver; // PID invalid
  Edit7.Color:=clSilver; // PID invalid
  Edit8.Color:=clSilver; // PID invalid
end;

procedure TForm1.PopupMenu1Popup(Sender: TObject);
begin
  if ComboBox3.ItemIndex=3 then // phi
    PopupMenu1.CloseMenu;
end;

procedure TForm1.InputRadio10Click(Sender: TObject);
var Gain : integer;
begin
  Gain:=10;
  _SetLockInHardGain(Gain);
end;

procedure TForm1.InputRadio100Click(Sender: TObject);
var Gain : integer;
begin
  Gain:=100;
  _SetLockInHardGain(Gain);
end;

procedure TForm1.RadioButtonAcClick(Sender: TObject);
var Ac : integer;
begin
  Ac:=1;
  _SetLockInCoupling(Ac);
end;

procedure TForm1.RadioButtonDcClick(Sender: TObject);
var Ac : integer;
begin
  Ac:=0;
  _SetLockInCoupling(Ac);
end;

procedure TForm1.FillComboBox1(); //FilterTime Feb. 18
begin
  ComboBox1.Items.Clear; // new July 13
  if USBLockin  then begin
    ComboBox1.Items.Add('10 µs');
    ComboBox1.Items.Add('20 µs');
    ComboBox1.Items.Add('50 µs');
    ComboBox1.Items.Add('0.1 ms');
  end;
  ComboBox1.Items.Add('0.2 ms');
  ComboBox1.Items.Add('0.5 ms');
  ComboBox1.Items.Add('1 ms');
  ComboBox1.Items.Add('2 ms');
  ComboBox1.Items.Add('5 ms');
  ComboBox1.Items.Add('10 ms');
  ComboBox1.Items.Add('20 ms');
  ComboBox1.Items.Add('50 ms');
  ComboBox1.Items.Add('100 ms');
  ComboBox1.Items.Add('200 ms');
  ComboBox1.Items.Add('500 ms');
  ComboBox1.Items.Add('1000 ms');
  ComboBox1.Items.Add('2000 ms');
  ComboBox1.Items.Add('5000 ms');
end;


end.
