unit Main;

// Copyright (C) 2000..08..18 Falk Mueller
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
  Classes, Graphics, Controls, Forms,
  Dialogs, Menus, ExtCtrls,
  StdCtrls,
  ExCh, Buttons, DdeMan, ComCtrls,
  IdSocketHandle, // dec. 20 for TCP Bindings
  DevPath, Grids, IdBaseComponent, IdComponent,
  IdTCPServer; // Ver. 9?


type
  TDisplay = record
    Channel : integer;
    PhysUnit : String;
    PhysGain : real;
    Precision: integer;
    Digits : integer;
    ActivMenuItem : integer;
    MaxRange : real; // for DAC scale e.g. 100 mV <=> 10V
    MyPopup : TPopupMenu;
  end;

  TInputStatus = record
    Status : integer;
    Beep : boolean;
    Red :  boolean;
  end;

  TMainForm = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    exit1: TMenuItem;
    Help1: TMenuItem;
    About1: TMenuItem;
    View1: TMenuItem;
    Meter1: TMenuItem;
    Meter2: TMenuItem;
    ComboBox1: TComboBox;
    Label1: TLabel;
    Timer1: TTimer;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    Edit1: TEdit;
    Label2: TLabel;
    Edit2: TEdit;
    Label3: TLabel;
    Edit3: TEdit;
    Label4: TLabel;
    GroupBox4: TGroupBox;
    Edit4: TEdit;
    RadioGroup1: TRadioGroup;
    InputRadio1: TRadioButton;
    InputRadio10: TRadioButton;
    InputRadio100: TRadioButton;
    PopupMenu1: TPopupMenu;
    dynmessage: TMenuItem;
    dyncolor: TMenuItem;
    Label5: TLabel;
    Option1: TMenuItem;
    Scale1: TMenuItem;
    AutoOffsetAUXIN1: TMenuItem;
    GroupBox5: TGroupBox;
    ComboBox2: TComboBox;
    GroupBox6: TGroupBox;
    ComboBox3: TComboBox;
    Panel3: TPanel;
    SpeedButton3: TSpeedButton;
    N1: TMenuItem;
    DDEClient1: TMenuItem;
    Label6: TLabel;
    Label7: TLabel;
    ComboBox4: TComboBox;
    PIDSpeedButton: TSpeedButton;
    PopupMenu2: TPopupMenu;
    N2: TMenuItem;
    mV1: TMenuItem;
    mV2: TMenuItem;
    mV3: TMenuItem;
    V1: TMenuItem;
    V2: TMenuItem;
    full1: TMenuItem;
    full2: TMenuItem;
    Oszi2Button: TSpeedButton;
    PopupMenu3: TPopupMenu;
    ItemExtInput: TMenuItem;
    ItemOverload: TMenuItem;
    extReferenz1: TMenuItem;
    GroupBox7: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    IntReference1: TMenuItem;
    extsinReference1: TMenuItem;
    PopupMenuUSB: TPopupMenu;
    GroupBox8: TGroupBox;
    ComboBox5: TComboBox;
    N3: TMenuItem;
    Devices1: TMenuItem;
    StringGrid1: TStringGrid;
    CopyPopupMenu: TPopupMenu;
    Copy1: TMenuItem;
    Memo1: TMemo;
    PopupMenu4: TPopupMenu;
    N1801: TMenuItem;
    N1001: TMenuItem;
    N501: TMenuItem;
    N201: TMenuItem;
    N101: TMenuItem;
    N51: TMenuItem;
    N21: TMenuItem;
    N11: TMenuItem;
    N051: TMenuItem;
    N021: TMenuItem;
    N011: TMenuItem;
    GroupBox9: TGroupBox;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    TCPServerItem: TMenuItem;
    TCPServer: TIdTCPServer;
    RemoteLabel: TLabel;
    procedure exit1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure About1Click(Sender: TObject);
    procedure Meter1Click(Sender: TObject);
    procedure Meter2Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure EditKeyPress(Sender: TObject; var Key: Char);
    procedure ComboBoxDisplay0Change(Sender: TObject);
    procedure Label2Click(Sender: TObject);
    procedure Label3Click(Sender: TObject);
    procedure SpeedButton3Click(Sender: TObject);
    procedure InputRadio1Click(Sender: TObject);
    procedure InputRadio10Click(Sender: TObject);
    procedure InputRadio100Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ComboBoxFilterChange(Sender: TObject);
    procedure Display1Click(Sender: TObject);
    procedure Panel1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Panel2MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PopupMenuPopup(Sender: TObject);
    procedure ComboBoxDisplay1Change(Sender: TObject);
    procedure StatusColorClick(Sender: TObject);
    procedure StatusBeepClick(Sender: TObject);
    procedure Oszi2ButtonClick(Sender: TObject);
    procedure ItemExtInputClick(Sender: TObject);
    procedure ItemOverloadClick(Sender: TObject);
    procedure extReferenz1Click(Sender: TObject);
    procedure ACDCClick(Sender: TObject);
    procedure Devices1Click(Sender: TObject);
    procedure StringGrid1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure StringGrid1MouseWheelDown(Sender: TObject;
      Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
    procedure StringGrid1MouseWheelUp(Sender: TObject; Shift: TShiftState;
      MousePos: TPoint; var Handled: Boolean);
    procedure Copy1Click(Sender: TObject);
    procedure PIDSpeedButtonClick(Sender: TObject);
    procedure Input_A_minus_B_Click(Sender: TObject);
    procedure Input_A_Click(Sender: TObject);
    procedure TCPServerItemClick(Sender: TObject);
    procedure TCPServerConnect(AThread: TIdPeerThread);
    procedure TCPServerDisconnect(AThread: TIdPeerThread);
    procedure TCPServerExecute(AThread: TIdPeerThread);
    procedure RemoteLabelClick(Sender: TObject);
  private
    PopupInDisplay : integer;
    InputStatus : TInputStatus;
    MyTCPThread: TIdPeerThread;   //dec. 20
    NrTCPOfLine : integer;        //dec. 20
    procedure FillComboTime;
    procedure FillComboRollOff;
    procedure InitDisplay;
    procedure SwitchTCPServerOn;  //dec. 20
    procedure HandleRemoteStr(Command : String);
    procedure Oszi2FormShow; //dec. 20 helper to show
    procedure StripPopup(Popup : TPopupMenu);
  public
    Display : array[0..3] of tDisplay;
    procedure ShowValues;
    procedure ShowFreq;
    procedure Init;
    function SelectDevice ( ARow : integer):String; // sep. function May 18
  end;

var
  MainForm: TMainForm;


implementation

uses About, InOut, dnc, Oszi2, PID, IniFiles;

{$R *.dfm}

procedure TMainForm.exit1Click(Sender: TObject);
begin
 Close;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose:=true;
end;

procedure TMainForm.About1Click(Sender: TObject);
begin
  AboutBox.Show;
end;

procedure TMainForm.Meter1Click(Sender: TObject);
begin
  Meter1.Checked:= not Meter1.Checked;
  Panel1.Visible:=Meter1.Checked;
end;

procedure TMainForm.Meter2Click(Sender: TObject);
begin
  Meter2.Checked:= not Meter2.Checked;
  Panel2.Visible:=Meter2.Checked;
end;

procedure TMainForm.Timer1Timer(Sender: TObject);
var Contens : real;
    status : longint;
begin
  InOutForm.GetChannelCorr(ComboBox1.Tag, Contens);
  with Display[0] do  begin
    if Contens>=MaxRange then Label1.Caption:='+OVLD'
    else if Contens<=-MaxRange then Label1.Caption:='-OVLD'
    else Label1.Caption:=
      FloatToStrF(Contens*PhysGain, ffFixed, Precision, Digits)+' '+physUnit;
  end;

  InOutForm.GetChannelCorr(ComboBox4.Tag,Contens);
  with Display[1] do begin
    if Contens>=MaxRange then Label6.Caption:='+OVLD'
    else if Contens<=-MaxRange then Label6.Caption:='-OVLD'
    else Label6.Caption:=
      FloatToStrF(Contens*PhysGain, ffFixed, Precision, Digits)+' '+physUnit;
  end;

  //PLL
  //if not Edit1.Enabled then begin
  if LockIn.PllOn>0 then begin
    InOutForm.GetPllFreq;
    ShowFreq;
  end;

  // check Status;
  InOutForm.GetStatusLockIn(Status);
  if InputStatus.Beep and ((Status and 2)<>0) then Beep;
  if InputStatus.Status <> Status then begin
    InputStatus.Status:=Status;

    if (Status and 4)<>0 then begin
      Beep;
      Timer1.Enabled:=false;
      MessageDlg('Problems with device driver - or no hardware found!', mtInformation,
        [mbOk], 0);
    end;

    if (Status and 6)=0 then begin
      InputRadio1.Color:=clBtnFace;
      InputRadio10.Color:=clBtnFace;
      InputRadio100.Color:=clBtnFace;
      InputStatus.Status:=0;
    end;

    if InputStatus.Red then    // change of Color?
      if (Status and (2+4))<>0 then begin//overload or no hardware
        if InputRadio1.Checked then   InputRadio1.Color:=clRed;
        if InputRadio10.Checked  then InputRadio10.Color:=clRed;
        if InputRadio100.Checked then InputRadio100.Color:=clRed;
      end;
  end;
end;

procedure TMainForm.FormCreate(Sender: TObject);
var Temp : integer;
begin
  if (Screen.PixelsPerInch <> 96) then begin
    Self.ScaleBy(96, Screen.PixelsPerInch);
    Refresh;
  end;

  DecimalSeparator:='.';

  ExCh.OeffneIniDatei;

  Top:=IniFile.ReadInteger('Main','FormPosTop',10);
  //Left:=IniFile.ReadInteger('Main','FormPosLeft',10);
  Temp:=IniFile.ReadInteger('Main','FormPosLeft',10);
  if (Temp+20)>Screen.DesktopWidth then Temp:=20;
  Left:=Temp;
  //july 13 Height:=329; // hide Memo
  //May 19   ClientHeight:=GroupBox7.Top+GroupBox7.Height+GroupBox7.Left; // hide Memo
  Height:=IniFile.ReadInteger('Main','FormHeight', Height); //May 19
  Width:=IniFile.ReadInteger('Main','FormWidth', Width);    //May 19

  // Sanc only for USBLockin
  GroupBox8.Left:=GroupBox5.Left;
  GroupBox8.Top:=GroupBox5.Top;
  //for win10 Jan. 21
  StripPopup(PopupMenu2);
  StripPopup(PopupMenu4);
end;

// for amy reson win10 has extra chars Jan. 21
procedure TMainForm.StripPopup(Popup : TPopupMenu);
var
  i, j : integer;
  S : String;
begin
  for j:=0 to pred(Popup.Items.Count) do begin
    S:=Popup.Items.Items[j].Caption;
    i:=Pos(#194,S);
    if i>0 then begin
      Delete(S, i, 1);
      Popup.Items.Items[j].Caption:=S;
    end;
  end;

end;

procedure TMainForm.Init;
begin
  if not IniFile.ReadBool('HardWare','CS2present',false) then begin
     Scale1.Visible:=false;
     AutoOffsetAUXIN1.Visible:=false;
  end;

  //May 18
  PIDSpeedButton.Visible:=USBLockin;
  if USBLockin then begin
    Label1.Hint:='Click to change Scaling for AUX1';
    Label6.Hint:='Click to change Scaling for AUX2';
  end;
  Label1.ShowHint:=USBLockin;
  Label6.ShowHint:=USBLockin;

  //May 19 July 19
  InOutForm.SetLockInCPort ( 3 shl 10, 0); // input A
  if Exch.Support_AMinusB then begin
    GroupBox9.Visible:=true;    // A / A-B
    RadioButton3.Checked:=false; //A
    RadioButton4.Checked:=false; //A-B
    if IniFile.ReadInteger('dnc','AminusB',0)=0 then begin //default A
      RadioButton3.Checked:=true; //A
      // Input_A_Click(Self);
    end else begin
      RadioButton4.Checked:=true; //A-B calls Input_A_minus_B_Click just if changed!
      // Input_A_minus_B_Click(Self); // better twice then never
    end;
  end else begin
    GroupBox9.Visible:=false;  // A / A-B
  end;

  //July 19
  RadioButton1.Checked:=false;
  RadioButton2.Checked:=false;
  if IniFile.ReadInteger('dnc','ACDC',0)=0 then begin //dc
    RadioButton2.Checked:=true; //dc
    //ACDCClick(RadioButton2);
  end else begin
    RadioButton1.Checked:=true; //AC
    //ACDCClick(RadioButton1);
  end;

  LockIn.Freq     :=IniFile.ReadFloat('LockIn','freq',10000);
  LockIn.Amplitude:=IniFile.ReadFloat('LockIn','Ampl',1);
  LockIn.Phase    :=IniFile.ReadFloat('LockIn','Phase',0);
  LockIn.PllOn    :=IniFile.ReadInteger('LockIn','PLLOn',0);
  LockIn.Harm     :=IniFile.ReadInteger('LockIn','Harm',1);

  LockIn.Switch   :=IniFile.ReadInteger('LockIn','Switch',0);

  InOutForm.SetLockInParameter;
  ShowValues;

{  if USBLockin then begin
    ComboBox1.Items.Clear;
    ComboBox1.Items.Add('X');
    ComboBox1.Items.Add('R');
  end else
}
  ComboBox1.Items:=InoutForm.ComboBox1.Items;
  ComboBox1.ItemIndex:=IniFile.ReadInteger('Display1','Channel',2);
  //  ComboBoxChannelChange(ComboBox1);
  ComboBoxDisplay0Change(ComboBox1);

{  if USBLockin then begin
    ComboBox4.Items.Clear;
    ComboBox4.Items.Add('Y');
    ComboBox4.Items.Add('Phi');
  end else
}
  ComboBox4.Items:=InoutForm.ComboBox1.Items;
  ComboBox4.ItemIndex:=IniFile.ReadInteger('Display2','Channel',3);
  //  ComboBoxChannelChange(ComboBox4);
  ComboBoxDisplay1Change(ComboBox4);


  FillComboTime;
  FillComboRollOff;
  ComboBox2.ItemIndex:=IniFile.ReadInteger('Main','TimeConst',5);
  ComboBox3.ItemIndex:=IniFile.ReadInteger('Main','RollOff',0);
  ComboBox5.Text:=IntToStr(IniFile.ReadInteger('Main','Sync',1));
  ComboBox5.Update;

  ComboBoxFilterChange(ComboBox3);

  if IniFile.ReadBool('dnc','InputRadio1',true) then begin
    InputRadio1.Checked:=true;
    InputRadio1Click(InputRadio1);
  end else
    if IniFile.ReadBool('dnc','InputRadio10',false) then begin
      InputRadio10.Checked:=true;
      InputRadio10Click(InputRadio10);
    end else begin // has to be InputRadio100
      //  if IniFile.ReadBool('dnc','InputRadio100',false) then begin
      InputRadio100.Checked:=true;
      InputRadio100Click(InputRadio100);
    end;

  DDEClient1.Checked:=IniFile.ReadBool('DDE','enabled',false);

  dyncolor.Checked:=IniFile.ReadBool('InputStatus','Red',true);
  InputStatus.Red:=dyncolor.Checked;
  dynmessage.Checked:=IniFile.ReadBool('InputStatus','Beep',true);
  InputStatus.Beep:=dynmessage.Checked;

  //Pll
  if USBLockin or (InOutForm.LIAVersion>24) then
    extsinReference1.Visible:=true
  else
    extsinReference1.Visible:=false;

  ItemExtInputClick(Nil);

  InOutForm.SetLockInParameter;

  //dec. 20
  TCPServerItem.Checked:=not IniFile.ReadBool('TCPServer','Active',false);
  TCPServerItemClick(Self); // inverts
end;

procedure TMainForm.EditKeyPress(Sender: TObject; var Key: Char);

function aTag ( Tag : integer) : real; // single;
begin
  case Tag of
 -1: Result:=1e-3;
  0: Result:=1;
  1: Result:=1E3;
  2: Result:=1E6;
  else Result:=1; end;
end;

begin
  with Sender as TEdit do
    if Key=#13 then begin
      //check for m, k, M
      if Pos('k',Text)>0 then begin
        Text:=copy(Text,0,Pos('k',Text)-1);
        Tag:=1;
      end;
      if Pos('m',Text)>0 then begin
        Text:=copy(Text,0,Pos('m',Text)-1);
        Tag:=-1;
      end;
      if Pos('M',Text)>0 then begin
        Text:=copy(Text,0,Pos('M',Text)-1);
        Tag:=2;
      end;
      try
        if Name='Edit1' then begin
          LockIn.Freq:=StrToFloat(Text)*aTag(Tag);
          IniFile.WriteFloat('LockIn','Freq',LockIn.Freq);
        end;
        if Name='Edit2' then begin
          LockIn.Amplitude:=StrToFloat(Text)*aTag(Tag);
          IniFile.WriteFloat('LockIn','Ampl',LockIn.Amplitude);
        end;
        if Name='Edit3' then begin
          LockIn.Phase:=StrToFloat(Text);
          IniFile.WriteFloat('LockIn','Phase',LockIn.Phase);
        end;
        if Name='Edit4' then begin
          LockIn.Harm:=StrToInt(Text);
          IniFile.WriteInteger('LockIn','Harm',LockIn.Harm);
        end;

        Color:=clWindow;
        InOutForm.SetLockInParameter;
        ShowValues;
        Key:=#0;
      except
        Color:=clRed;
      end;
    end else Color:=clSilver;
end;

procedure TMainForm.ShowFreq;
begin
  case Edit1.Tag of
  -1 : begin
        Edit1.Text:=FloatToStrF(LockIn.Freq*1000,ffFixed,6,0);
        Label2.Caption:='mHz';
      end;
  0 : begin
        Edit1.Text:=FloatToStrF(LockIn.Freq,ffFixed,9,3);
        Label2.Caption:='Hz';
      end;
  1 : begin
        Edit1.Text:=FloatToStrF(LockIn.Freq/1000,ffFixed,7,6);
        Label2.Caption:='kHz';
      end;
  2 : begin
        Edit1.Text:=FloatToStrF(LockIn.Freq/1E6,ffFixed,7,6);
        Label2.Caption:='MHz';
      end;
  else
    Label2.Tag:=0;
  end;
end;


procedure TMainForm.ShowValues;
begin
  ShowFreq;

  case Edit2.Tag of
  -1 : begin
        Label3.Caption:='mV';
        Edit2.Text:=FloatToStrF(LockIn.Amplitude*1000,ffFixed,4,0);
      end;
  0 : begin
        Label3.Caption:='V';
        Edit2.Text:=FloatToStrF(LockIn.Amplitude,ffFixed,4,3);
      end;
  else
    Edit2.Tag:=0;
  end;

  //March 18 Edit3.Text:=FloatToStrF(LockIn.Phase,ffFixed,4,1);
  Edit3.Text:=FloatToStrF(LockIn.Phase,ffFixed,6,2);
  Label4.Caption:='grd';

  Edit4.Text:=IntToStr(LockIn.Harm);
end;

procedure TMainForm.ComboBoxDisplay0Change(Sender: TObject);
//var Index : integer;
begin
  InOutForm.ComboBox1Change(Sender);

  Display[0].Channel:=ComboBox1.Tag;
  PopupInDisplay:=0;
  //April 18 Display[0].ActivMenuItem:=IniFile.ReadInteger('Display0', 'ActivMenuItem',0);
  //dec. 20 Display[0].ActivMenuItem:=0;
  Display[0].ActivMenuItem:=IniFile.ReadInteger('Display0', 'ActivMenuItem',0);

  PopupMenuPopup(Sender);//visible or not
  //April 18if PopupMenu2.Items[0].Visible then
    InitDisplay;
  //April 18else
  //April 18  Display[0].MaxRange:=360; // Phi 360°;

  if ComboBox1.ItemIndex>=0 then
    IniFile.WriteInteger('Display1','Channel',ComboBox1.ItemIndex);

  InOutForm.SetAUX(0);
end;

procedure TMainForm.ComboBoxDisplay1Change(Sender: TObject);
begin
  InOutForm.ComboBox1Change(Sender);

  Display[1].Channel:=ComboBox4.Tag;
  PopupInDisplay:=1;
  Display[1].ActivMenuItem:=IniFile.ReadInteger('Display1', 'ActivMenuItem',0);
  PopupMenuPopup(Sender);//visible or not
  if PopupMenu2.Items[1].Visible then
    InitDisplay
  else
    Display[1].MaxRange:=360; // Phi 360°;

  if ComboBox4.ItemIndex>=0 then
    IniFile.WriteInteger('Display2','Channel',ComboBox4.ItemIndex);

  InOutForm.SetAUX(1);
end;

procedure TMainForm.Label2Click(Sender: TObject);
begin
  Edit1.Tag:=Edit1.Tag+1;
  if Edit1.Tag>2 then Edit1.Tag:=-1;
  ShowValues;
end;

procedure TMainForm.Label3Click(Sender: TObject);
begin
  Edit2.Tag:=Edit2.Tag+1;
  if Edit2.Tag>0 then Edit2.Tag:=-1;
  ShowValues;
end;

procedure TMainForm.FillComboTime;
begin
  ComboBox2.Items.Clear; // new July 13
  if USBLockin  then begin
    ComboBox2.Items.Add('10 µs');
    ComboBox2.Items.Add('20 µs');
    ComboBox2.Items.Add('50 µs');
    ComboBox2.Items.Add('0.1 ms');
  end;
  ComboBox2.Items.Add('0.2 ms');
  ComboBox2.Items.Add('0.5 ms');
  ComboBox2.Items.Add('1 ms');
  ComboBox2.Items.Add('2 ms');
  ComboBox2.Items.Add('5 ms');
  ComboBox2.Items.Add('10 ms');
  ComboBox2.Items.Add('20 ms');
  ComboBox2.Items.Add('50 ms');
  ComboBox2.Items.Add('100 ms');
  ComboBox2.Items.Add('200 ms');
  ComboBox2.Items.Add('500 ms');
  ComboBox2.Items.Add('1000 ms');
  ComboBox2.Items.Add('2000 ms');
  ComboBox2.Items.Add('5000 ms');
  //MAy 12 ComboBox2.ItemIndex:=1;
  //MAy 12 ComboBoxFilterChange(ComboBox2);
end;

procedure TMainForm.FillComboRollOff;
begin
  ComboBox3.Items.Clear;  // new July 13
  ComboBox3.Items.Add('6db/oct');
  ComboBox3.Items.Add('12db/oct');
  ComboBox3.Items.Add('24db/oct');

  if USBLockin or (InOutForm.LIAVersion=50) then
    ComboBox3.Items.Add('Sync');

  //MAy 12   ComboBox3.ItemIndex:=0;
  //MAy 12 ComboBoxFilterChange(ComboBox2);
end;


procedure TMainForm.SpeedButton3Click(Sender: TObject);
begin
  dNCForm.Show;
end;

procedure TMainForm.InputRadio1Click(Sender: TObject);
begin
//  InOutForm.SetLockInCPort (14, 14);
  InOutForm.SetHardGain(1);
  IniFile.WriteBool('dnc','InputRadio1',InputRadio1.Checked);
  IniFile.WriteBool('dnc','InputRadio10',false);
  IniFile.WriteBool('dnc','InputRadio100',false);
//  LockIn.ScaleRR.Scale:=sqr(IniFile.ReadFloat('dnc','Input1Scale',1));
//  LockIn.ScaleAD.Scale:=IniFile.ReadFloat('dnc','Input1Scale',1);
  InOutForm.SetLockInParameter; // new May 09
end;

procedure TMainForm.InputRadio10Click(Sender: TObject);
begin
//  InOutForm.SetLockInCPort (14, 12);
  InOutForm.SetHardGain(10);
  IniFile.WriteBool('dnc','InputRadio1',false);
  IniFile.WriteBool('dnc','InputRadio10',InputRadio10.Checked);
  IniFile.WriteBool('dnc','InputRadio100',false);
//  LockIn.ScaleRR.Scale:=sqr(IniFile.ReadFloat('dnc','Input10Scale',0.1));
//  LockIn.ScaleAD.Scale:=IniFile.ReadFloat('dnc','Input10Scale',0.1);
  InOutForm.SetLockInParameter; // new May 09
end;

procedure TMainForm.InputRadio100Click(Sender: TObject);
begin
  InOutForm.SetHardGain(100);
  IniFile.WriteBool('dnc','InputRadio1',false);
  IniFile.WriteBool('dnc','InputRadio10',false);
  IniFile.WriteBool('dnc','InputRadio100',InputRadio100.Checked);
  InOutForm.SetLockInParameter; // new May 09
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  //IniFile.WriteInteger('Display1','Channel',ComboBox1.ItemIndex);
  //IniFile.WriteInteger('Display2','Channel',ComboBox4.ItemIndex);

  //IniFile.WriteInteger('Main','TimeConst',ComboBox2.ItemIndex);
  //IniFile.WriteInteger('Main','RollOff',  ComboBox3.ItemIndex);

  IniFile.WriteInteger('Main','FormPosTop',Top);
  IniFile.WriteInteger('Main','FormPosLeft',Left);

  IniFile.WriteInteger('Main','FormHeight', Height); //May 19
  IniFile.WriteInteger('Main','FormWidth', Width);    //May 19

end;

procedure TMainForm.ComboBoxFilterChange(Sender: TObject);
var Sync : integer;
begin
  Sync:=0;
  //Jan. 21 if USBLockin and (ComboBox3.ItemIndex=3) then begin// SyncOn
  // if sync not visible than ..
  if (ComboBox3.ItemIndex=3) then begin// SyncOn
    GroupBox8.Visible:=True;
    GroupBox5.Visible:=False;
    Try
      Sync:=StrToInt(ComboBox5.Text);
    except
      with Sender as TComboBox do Color:=clRed;
    end;
  end else begin
    GroupBox8.Visible:=False;
    GroupBox5.Visible:=True;
  end;

  if InOutForm.SetLockInFilter(ComboBox2.ItemIndex,ComboBox3.ItemIndex, Sync) then begin
    ComboBox2.Color:=clWindow;
    ComboBox3.Color:=clWindow;
    ComboBox5.Color:=clWindow;
    //with Sender as TComboBox do Color:=clWindow;
    IniFile.WriteInteger('Main','TimeConst',ComboBox2.ItemIndex);
    IniFile.WriteInteger('Main','RollOff',  ComboBox3.ItemIndex);
    if ComboBox3.ItemIndex=3 then
      IniFile.WriteInteger('Main','Sync',  Sync);
  end else
    with Sender as TComboBox do Color:=clRed;
end;

procedure TMainForm.Display1Click(Sender: TObject);
var i : integer;
begin
  for i:=0 to pred(PopupMenu2.Items.Count) do begin
    PopupMenu2.Items[i].Checked:=false;
  end;
  for i:=0 to pred(PopupMenu4.Items.Count) do begin
    PopupMenu4.Items[i].Checked:=false;
  end;

  with Sender as TMenuItem do begin
    Checked:=true;
    Display[PopupInDisplay].ActivMenuItem:=Tag;
  end;

  i:=PopupInDisplay;
  IniFile.WriteInteger('Display'+IntToStr(i), 'ActivMenuItem',Display[i].ActivMenuItem);

  InitDisplay;
end;

procedure TMainForm.InitDisplay;
var s, SVal : String;
    Index : integer;
    Range : real;
begin
  with Display[PopupInDisplay] do begin
    //April 18 if PopupMenu2.Items.Count<=ActivMenuItem then exit;
    if ActivMenuItem >= MyPopup.Items.Count then exit;

    //May 18 Range:=1; // default
    Range:=10; // default
    //April 18 S:=PopupMenu2.Items[ActivMenuItem].Caption;
    S:=MyPopup.Items[ActivMenuItem].Caption;
    // remove extra chars
    Index:=pos('&',S); if Index>0 then Delete(S,Index,1);
    //remove °
//dec. 20    Index:=pos('°',S); if Index>0 then Delete(S,Index,1);
    // after ' ' is phys. Unit
    Index:=pos(' ',S);
    if Index>0 then PhysUnit:=copy(S, Index+1, 2);

    if Index>0 then begin
      SVal:=copy(S, 1, Index-1);

      //dec. 20
      if length(SVal)>5 then begin
        if SVAl[4]='.' then Range:=1000;// ###.
        if SVAl[3]='.' then Range:=100;// ##.
        if SVAl[2]='.' then Range:=10;// #.
      end;

      try
        if SVAl[1]<>'#' then // May 18
          Range:=StrToFloat(SVAl);
      except
      end;
      
    end;

    PhysGain := 1.0; //default;
    if pos('m', S)>0 then PhysGain := 1e3;
    if pos('µ', S)>0 then PhysGain := 1e6;
    if pos('n', S)>0 then PhysGain := 1e9;

    MaxRange:=Range/PhysGain;

    Precision:=9;
    Digits:=9 - length(SVal);

{

    case ActivMenuItem of
    //The number of digits after the decimal point is given by the Digits
    0: begin PhysUnit:=' V'; PhysGain := 1e0; Precision:=6; Digits:=4; end;
    1: begin PhysUnit:='mV'; PhysGain := 1e3; Precision:=6; Digits:=2; end;
    2: begin PhysUnit:='mV'; PhysGain := 1e3; Precision:=6; Digits:=3; end;
    3: begin PhysUnit:='mV'; PhysGain := 1e3; Precision:=6; Digits:=4; end;
    4: begin PhysUnit:='µV'; PhysGain := 1e6; Precision:=6; Digits:=2; end;
    5: begin PhysUnit:='µV'; PhysGain := 1e6; Precision:=6; Digits:=3; end;
    6: begin PhysUnit:='µV'; PhysGain := 1e6; Precision:=5; Digits:=3; end;
    7: begin PhysUnit:='nV'; PhysGain := 1e9; Precision:=11; Digits:=0; end;
    else
      PhysUnit:=ADCScale[Display[PopupInDisplay].Channel].physUnit;
      PhysGain := 1;
      Precision:=11;
      Digits:=3;
    end;
}

  end;//with Display[PopupInDisplay] do begin

  InOutForm.SetAUX(PopupInDisplay);
end;

procedure TMainForm.Panel1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if mbRight = Button then begin
    PopupInDisplay:=0;
    if (Display[0].Channel=13)
    or (Display[0].Channel=17)
    then // April 18 phi
      PopupMenu4.Popup(Left+Panel1.Left+20,Top+Panel1.Top+Panel1.Height)
    else
      PopupMenu2.Popup(Left+Panel1.Left+20,Top+Panel1.Top+Panel1.Height);
  end;
end;

procedure TMainForm.Panel2MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if mbRight = Button then begin
    PopupInDisplay:=1;
    if (Display[1].Channel=13)
    or (Display[1].Channel=17) //2nd set
    then // April 18 phi
      PopupMenu4.Popup(Left+Panel2.Left+20,Top+Panel2.Top+Panel2.Height)
    else
      PopupMenu2.Popup(Left+Panel2.Left+20,Top+Panel2.Top+Panel2.Height);
  end;

end;

procedure TMainForm.PopupMenuPopup(Sender: TObject);
var i : integer;
begin
  if ADCScale[Display[PopupInDisplay].Channel].physUnit='V' then begin

    for i:=0 to PopupMenu2.Items.Count-1 do begin
      //April 18 PopupMenu2.Items[i].Visible:=True;
      PopupMenu2.Items[i].Checked:=false;
    end;
    if Display[PopupInDisplay].ActivMenuItem<PopupMenu2.Items.Count then //dec. 20 add if
      PopupMenu2.Items[Display[PopupInDisplay].ActivMenuItem].Checked:=true
    else
      PopupMenu2.Items[0].Checked:=true;

    Display[PopupInDisplay].MyPopup:=PopupMenu2; // April 18

  end else begin

    for i:=0 to PopupMenu2.Items.Count-1 do begin
      //April 18 PopupMenu2.Items[i].Visible:=false;
    end;

    //April 18
    for i:=0 to PopupMenu4.Items.Count-1 do begin
      PopupMenu4.Items[i].Checked:=false;
    end;
    PopupMenu4.Items[Display[PopupInDisplay].ActivMenuItem].Checked:=true;
    Display[PopupInDisplay].MyPopup:=PopupMenu4;


    with Display[PopupInDisplay] do begin
      PhysUnit:=ADCScale[Display[PopupInDisplay].Channel].physUnit;
      PhysGain := 1;
      Precision:=11;
      Digits:=4;
    end;
  end;
end;

procedure TMainForm.StatusColorClick(Sender: TObject);
begin
  with Sender as TMenuItem do begin
    Checked:=not Checked;
    InputStatus.Red:=Checked;
    IniFile.WriteBool('InputStatus','Red',Checked);
  end;
end;

procedure TMainForm.StatusBeepClick(Sender: TObject);
begin
  with Sender as TMenuItem do begin
    Checked:=not Checked;
    InputStatus.Beep:=Checked;
    IniFile.WriteBool('InputStatus','Beep',Checked);
  end;
end;

procedure TMainForm.Oszi2ButtonClick(Sender: TObject);
begin
  Oszi2Form.Show;
end;

procedure TMainForm.ItemExtInputClick(Sender: TObject);
var PllOn : integer;
begin
  // default all off
  IntReference1.Checked:=false;
  ItemExtInput.Checked:=false;
  ExtsinReference1.Checked:=false;
  PllOn:=Lockin.PLLOn;// 0=off, 1=TTL & 2=sin

  if PllOn=0 then // is or better was off
    IniFile.WriteInteger('LockIn','PLLOn',PllOn); // save old freq

  if Sender is TMenuItem then // FaomCreat calls also
    with Sender as TMenuItem do
      PllOn:=Tag;

  if PllOn = 0 then begin // off
    IntReference1.Checked:=true;
  end;
  if PllOn = 1 then begin // TTL
    ItemExtInput.Checked:=true;
  end;
  if PllOn = 2 then begin // Sin
    ExtsinReference1.Checked:=true;
  end;

  InOutForm.PllOnOff (PllOn);
  if PllOn=0 then begin // Off
    Edit1.Enabled:=true;
    LockIn.Freq:=IniFile.ReadFloat('LockIn','freq',10000);
    InOutForm.SetLockInParameter;
    ShowFreq;
  end else begin        // On
    Edit1.Enabled:=false;
  end;
end;

procedure TMainForm.ItemOverloadClick(Sender: TObject);
begin
  PopupMenu1.Popup(left+80, top+220);
end;

procedure TMainForm.extReferenz1Click(Sender: TObject);
begin
  PopupMenu3.Popup(left+510, top+100);
end;


procedure TMainForm.ACDCClick(Sender: TObject);
begin
  with Sender as TRadioButton do
    if Caption='dc' then begin
      InoutForm.SetLockInCPort (128, 0);
      IniFile.WriteInteger('dnc','ACDC',0); //july 19
    end else begin // ac
      InoutForm.SetLockInCPort (128, 128);
      IniFile.WriteInteger('dnc','ACDC',1); //july 19
    end;
end;

// View->Devices
procedure TMainForm.Devices1Click(Sender: TObject);
begin
  Devices1.Checked := not Devices1.Checked;
  if Devices1.Checked then begin
    // July 13 Height:=410;
    ClientHeight:=StringGrid1.Height+ StringGrid1.Top+StringGrid1.Left;
    DevPath.GetAllDevicePathes;
  end else
    // July 13 Height:=329;
    ClientHeight:=GroupBox7.Top+GroupBox7.Height+GroupBox7.Left; // hide Memo
end;

procedure TMainForm.StringGrid1MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ACol, ARow : integer;
  DevName : String;
begin
  StringGrid1.MouseToCell(X, Y, ACol, ARow);
  DevName:=SelectDevice(ARow);
  if DevName<>'' then begin
    InOutForm.ReConnect(DevName);
    Init;
    IniFile.WriteString('device', 'Name','"'+DevName+'"');
  end;
end;

function TMainForm.SelectDevice (ARow : integer) : String;
var
  MyRect : TGridRect;
begin
  myRect.Left := 0;
  myRect.Top := ARow;
  myRect.Right := 1;
  myRect.Bottom := ARow;
  StringGrid1.Selection:=myRect;
  Result:=''; // default
  if (ARow>=0) and (ARow<StringGrid1.RowCount) then // May 19
    Result:=StringGrid1.Cells [0, ARow];
end;

procedure TMainForm.StringGrid1MouseWheelDown(Sender: TObject;
  Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
begin
  Handled:=true;
end;

procedure TMainForm.StringGrid1MouseWheelUp(Sender: TObject;
  Shift: TShiftState; MousePos: TPoint; var Handled: Boolean);
begin
  Handled:=true;
end;

procedure TMainForm.Copy1Click(Sender: TObject);
var MyEdit : TCustomEdit;
begin
  MyEdit := TCustomEdit.Create(MainForm);
  MyEdit.Parent:=MainForm;
  MyEdit.Text := InOutForm.DevName;
  MyEdit.SelectAll;
  MyEdit.CopyToClipBoard;
  MyEdit.Free;
end;

procedure TMainForm.PIDSpeedButtonClick(Sender: TObject);
begin
  PIDForm.Show;
end;

//////////////////////////////////////////////////////////
//  --  iMode <= contr_port(11 downto 10);

//  --  ModeA       <= (not iMode(1)) and (not iMode(0));
//  --  ModeAMinusB <= (not iMode(1)) and (    iMode(0)); --A - B
//  --  ModeAandB   <= (    iMode(1)) and (not iMode(0)); -- A & B
//  --  ModeCurrA   <= (    iMode(1)) and (    iMode(0)); --


//May 19
procedure TMainForm.Input_A_Click(Sender: TObject);
begin
  InOutForm.SetLockInCPort ( 3 shl 10, 0);
  IniFile.WriteInteger('dnc','AminusB',0); //A
end;
//May 19
procedure TMainForm.Input_A_minus_B_Click(Sender: TObject);
begin
  InOutForm.SetLockInCPort ( 3 shl 10, 1 shl 10);
  IniFile.WriteInteger('dnc','AminusB',1); //A-B
end;

///////////////////////////////
// dec. 20
///////////////////////////////
procedure TMainForm.TCPServerItemClick(Sender: TObject);
begin
  TCPServerItem.Checked:= not TCPServerItem.Checked;
  IniFile.WriteBool('TCPServer','Active',TCPServerItem.Checked);

 if TCPServerItem.Checked then begin
   SwitchTCPServerOn();

 end else begin
   if TCPServer.Active then begin
     if MyTCPThread<>nil then begin
       MyTCPThread.Connection.Disconnect; //   TCPServer.Active ?
       while MyTCPThread<>nil do
         Application.ProcessMessages;
     end;
     TCPServer.Active := false;
   end;
 end;  


end;

procedure TMainForm.TCPServerConnect(AThread: TIdPeerThread);
begin
 RemoteLabel.Visible:=true;
 MyTCPThread:=AThread;
 NrTCPOfLine:=0;
end;

procedure TMainForm.TCPServerDisconnect(AThread: TIdPeerThread);
begin
  RemoteLabel.Visible:=false;
  MyTCPThread:=nil;
end;

procedure TMainForm.TCPServerExecute(AThread: TIdPeerThread);
var
  S : String;
  Index : integer;
begin
  S:=AThread.Connection.ReadLn(#13,25,-1);  // cr, timeout, length
  Memo1.Lines.Add('Execute '+S);
  if NrTCPOfLine=0 then begin
    Index:=pos(' ',s);
    if Index>0 then S:=Copy(S, Index+1, Length(S));
    Index:=pos(' ',s);
    if Index>1 then S:=Copy(S, 1, Index-1);
    RemoteLabel.Caption:=S;
    HandleRemoteStr(S);
  end;
  inc (NrTCPOfLine);
end;

procedure TMainForm.SwitchTCPServerOn(); //dec. 20
var
  Bindings : TIdSocketHandle;
begin
  TCPServer.MaxConnections  := 1;

  TCPServer.Bindings.Clear;
  Bindings:=TCPServer.Bindings.Add();
  Bindings.IP:=IniFile.ReadString('TCPServer','IP', '127.0.0.1');
  IniFile.WriteString('TCPServer','IP', Bindings.IP);
  Bindings.Port:=IniFile.ReadInteger('TCPServer','Port', 80);
  IniFile.WriteInteger('TCPServer','Port', Bindings.Port);
  TCPServer.Active := true;
end;

procedure TMainForm.RemoteLabelClick(Sender: TObject);
begin
  if MyTCPThread <> nil then
    MyTCPThread.Connection.Disconnect;
end;


procedure TMainForm.HandleRemoteStr(Command : String);
var
  ShortCommand : ShortString;
  Index : integer;
begin
  if length(Command)< 3 then exit; // too short
  if Command[1]='/' then //called from Browser?
    Command:=copy(Command, 2, length(Command));

  Command:=UpperCase(Command);
  ShortCommand :=copy(Command, 1, 4);
  if ShortCommand= 'OSZI' then begin
    Index:=Pos(':', Command);
    if Index>0 then begin
      Command:=copy(Command, Index+1, length(Command));
      ShortCommand :=copy(Command, 1, 4);
      if ShortCommand = 'ONOF' then begin
        Index:=Pos('%20', Command);
        if Index>0 then begin
          Command:=copy(Command, Index+3, length(Command));
          if Pos('0',Command) >0 then
            InOutForm.SetOszi2InAktiv;
          if Pos('1',Command) >0 then begin
            MyTCPThread.Synchronize (Oszi2FormShow);
          end;
        end;
      end;
      if ShortCommand = 'GETL' then begin // get longtermdata
        Oszi2Form.LongTerm2TCP (MyTCPThread);
      end;
    end;
  end;

  if MyTCPThread <> nil then
    MyTCPThread.Connection.Disconnect;

end;

procedure TMainForm.Oszi2FormShow; //dec. 20 helper to show
begin
  if not Oszi2Form.Visible then
    Oszi2Form.Show
  else
    InOutForm.SetOszi2Aktiv;  
end;



end.


