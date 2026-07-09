unit PID;

// Copyright (C) 2000..18 Falk Mueller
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
  Dialogs, StdCtrls, ExtCtrls;

type
  TPIDForm = class(TForm)
    Image1: TImage;
    Panel1: TPanel;
    ComboBox1: TComboBox;
    Label1: TLabel;
    OffEdit: TEdit;
    Label2: TLabel;
    KPEdit: TEdit;
    KPLabel: TLabel;
    TIEdit: TEdit;
    TILabel: TLabel;
    TDEdit: TEdit;
    TDLabel: TLabel;
    SampleRateLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure SendBtn1Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure EditKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
  public
    { Public declarations }
    function SetPID_Analog(Channel: Integer; InCh : integer; Offset, TI, TD, kP: Real) : boolean;
    procedure InvalidAllInputs;
  end;

var
  PIDForm: TPIDForm;

implementation

uses Main, ExCh, InOut, Math, IniFiles;

{$R *.dfm}

procedure TPIDForm.FormCreate(Sender: TObject);
var
  Temp : integer;
  SCh, S : String;
begin
  Temp:=IniFile.ReadInteger('PID','FormPosLeft',10);
  if (Temp+20)>Screen.DesktopWidth then Temp:=20;
  Left:=Temp;
  Top:=IniFile.ReadInteger('PID','FormPosTop',10);
  Width:=IniFile.ReadInteger('PID','FormWidth',Width);
  Height:=IniFile.ReadInteger('PID','FormHeight',Height);

  SCh:='Ch'+IntToStr(0); // Aux1 or 2
  S:=IniFile.ReadString('PID', SCh+'_TI','0');
  if S='0' then S:='inf';
  TIEdit.Text:=S;
  TDEdit.Text:=IniFile.ReadString('PID', SCh+'_TD','0');
  KPEdit.Text:=IniFile.ReadString('PID', SCh+'_KP','1');
  OffEdit.Text:=IniFile.ReadString('PID', SCh+'_Off','0');

  ComboBox1.Items.Clear;
  ComboBox1.Items.Add('In');
  ComboBox1.Items.Add('0');//const 0
  ComboBox1.Items.Add('LiaX');
  ComboBox1.Items.Add('LiaY');
  ComboBox1.Items.Add('LiaR');
  ComboBox1.Items.Add('LiaPhi');
  Temp:=IniFile.ReadInteger('PID', SCh+'_InCh',0);
  if Temp < ComboBox1.Items.Count then
    ComboBox1.ItemIndex:=temp;

  InvalidAllInputs;
end;

////////////////////////////////////////////////////////////////////////////////

procedure TPIDForm.SendBtn1Click(Sender: TObject);
var
  kP, TD, TI, Offset: Real;
  Ch, InChannel : integer;
  SCh : String;
begin
  try
    kP := Exch.StrToFloat(KPEdit.Text);
    KPEdit.Color := clWhite;
  except
    KPEdit.Color := clRed;
    exit;
  end;

  // PID or PD
  if Pos('INF', Uppercase(TIEdit.Text))>0 then begin
    TIEdit.Color := clWhite;
    TI:=0;
  end else begin
    try
      TI := Exch.StrToFloat(TIEdit.Text);
      if abs(Ti)<1e-6 then begin // 1us
        TIEdit.Color := clRed;
        exit;
      end;
      TIEdit.Color := clWhite;
    except
      TIEdit.Color := clRed;
      exit;
    end;
  end;
  try
    TD := Exch.StrToFloat(TDEdit.Text);
    TDEdit.Color := clWhite;
  except
    TDEdit.Color := clRed;
    exit;
  end;
  try
    Offset := Exch.StrToFloat(OffEdit.Text);
    OffEdit.Color := clWhite;
  except
    OffEdit.Color := clRed;
    exit;
  end;

  InChannel:=ComboBox1.ItemIndex;
  ComboBox1.Color:=clWhite;

  Ch:=0;
  if SetPID_Analog(0, InChannel, Offset,  TI, TD, kP) then
    Panel1.Color:=clBtnFace else Panel1.Color:=clRed;
     
  //SetPID_Analog(1, TI, TD, kP);
  // save for later use
  SCh:='Ch'+IntToStr(Ch);
  IniFile.WriteFloat('PID', SCh+'_TI',TI);
  IniFile.WriteFloat('PID', SCh+'_TD',TD);
  IniFile.WriteFloat('PID', SCh+'_KP',KP);
  IniFile.WriteFloat('PID', SCh+'_Off',Offset);
  IniFile.WriteInteger('PID', SCh+'_InCh',ComboBox1.ItemIndex);
end;


////////////////////////////////////////////////////////////////////////////////

function TPIDForm.SetPID_Analog(Channel, InCh : integer; Offset, TI, TD, kP: Real) : boolean;
var
  BaseAddr : integer;
  Shift, RegShift : integer;
  LockinChannel : integer;
  T0, Tf: Real;
  tfDivt0, nenner, kpMalTs, kPt0DivtI: Real;
  p1, p2, q0, q1, q2 : Real;
  sendP1, sendP2: Cardinal;
  qdiff : Real;
  ScaleIn, ScaleP, ScaleQ, AUXScale : Real;
  Err : integer;

  DSPData : TDSPBuffer;

procedure bound ( var Data : real);
begin
  if Data>+1e9 then begin
    Data:=+1e9;
    inc(Err);
  end else if Data<-1e9 then begin
    Data:=-1e9;
    inc(Err);
  end;
end;

begin
  Err := 0; // no math error
  Result:=false; //default settings are impossible
  if not USBLockin then exit;

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;
  DSPData.Addr:=BaseAddr;

  //link to Display or LockinChannel := MainForm.Display[Channel].Channel; or
  // Source 0=IN(ADC) 1=0 10=X, 11=Y, 12=R, 13=Phi
  LockinChannel := InCh;
  if InCh>1 then LockinChannel := InCh + 8;

  ScaleIn:= InOutForm.HardGain;
  if InCh=1 then ScaleIn := 10/(int64(1) shl 29);  // Ch=1<=> 0 input
  if InCh=4 then ScaleIn := ScaleIn/1.646760258*2; // R
  if InCh=5 then ScaleIn := 180/(int64(1) shl 30);        //Phi


  // Offset = Setpoint
  Offset:=Offset / ScaleIn;
  bound(Offset);


  if TI=0 then begin
    //0 <=> inf, so just PD (no PID)
    T0 := 1 / 250E3;
    qdiff :=  kp * TD*2/T0;

    q0 := kP/3 / 1.25 +qdiff;  // 1.25 ???
    q1 := kP/3 / 1.25;
    q2 := kP/3 / 1.25 -qdiff;

    p1 := 0;
    p2 := 0;

  end else begin

    // calculate parameter
    T0 := 1 / 250E3;
    Tf := TD / 10;  // alpha = 10  //PID+lowpass


    //"Digital Self-tuning Controllers" eq. 4.36
    tfDivt0 := Tf / T0;
    nenner := 2 * tfDivt0 + 1;
    kpMalTs := 2 * kP * (Tf + TD) / T0;
    kPt0DivtI := kP * T0 / TI;
    //kPt0Div2tI := kPt0DivtI / 2;

    p1 := (-4 * tfDivt0) /
          nenner;

    p2 := (2 * tfDivt0 - 1) /
          nenner;

    q0 := (kP + kpMalTs + kPt0DivtI / 2 * nenner) /
          nenner;

    q1 := (kPt0DivtI / 2 - 2 * kpMalTs) /
          nenner;

    q2 := (tfDivt0 * (2 * kP - kPt0DivtI) + 2 * kP * TD / T0 + kPt0DivtI / 2 - kP) /
          nenner;
  end; // of PID

  // Scale Parameters
  AUXScale:=InOutForm.IORegistry.ReadFloat('AUXOutScale'+IntToStr(Channel));
  ScaleQ:=(int64(1) shl 26) *AUXScale;
  ScaleQ:=ScaleQ * (int64(1) shl 31)* ScaleIn;
  if InCh=0 then   ScaleQ:=-ScaleQ; // Adc is inverse

  q0 := q0 * ScaleQ;
  q1 := q1 * ScaleQ;
  q2 := q2 * ScaleQ;

  Shift:=0; // additional Gain 1 shl Shift
  while (abs(q0)>1e9) or (abs(q1)>1e9) or (abs(q2)>1e9) do begin
    q0 := q0/4;
    q1 := q1/4;
    q2 := q2/4;
    inc(Shift);
    if Shift>6 then inc(err);
  end;


  bound(q0);
  bound(q1);
  bound(q2);

  ScaleP:=(int64(1) shl 31) -1;
  sendP1 := cardinal(-round(p1 * ScaleP));
  sendP2 := cardinal(-round(p2 * ScaleP));

  if (Err=0) then Result:=true;

  RegShift := Shift or (1 shl 18); // need 1 in bit 18!

  {
  InOutForm.SetChannel32(BaseAddr+1, RegShift );//Shift   8^X    x<=6
  InOutForm.SetChannel32(BaseAddr+2, cardinal(round(Q0)));
  InOutForm.SetChannel32(BaseAddr+3, cardinal(round(Q1)));
  InOutForm.SetChannel32(BaseAddr+4, cardinal(round(Q2)));
  InOutForm.SetChannel32(BaseAddr+5, sendP1);
  InOutForm.SetChannel32(BaseAddr+6, sendP2);
  //Max, const. just depend on HW, don't change
  InOutForm.SetChannel32(BaseAddr+7, dword(-536870000) );
  InOutForm.SetChannel32(BaseAddr+8, Cardinal(round(offset)));
   }

  DSPData.Data[0]:=LockinChannel;  // input  ADC/0/liaX/liaY...
  DSPData.Data[1]:=RegShift;
  DSPData.Data[2]:=cardinal(round(Q0));
  DSPData.Data[3]:=cardinal(round(Q1));
  DSPData.Data[4]:=cardinal(round(Q2));
  DSPData.Data[5]:=sendP1;
  DSPData.Data[6]:=sendP2;
  DSPData.Data[7]:=dword(-536870000);   //Max, const. just depend on HW, don't change
  DSPData.Data[8]:=Cardinal(round(offset));

  InOutForm.SetMyDsp(DSPData);
end;

procedure TPIDForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('PID','FormPosLeft',Left);
  IniFile.WriteInteger('PID','FormPosTop',Top);
  IniFile.WriteInteger('PID','FormWidth',Width);
  IniFile.WriteInteger('PID','FormHeight',Height);
end;

procedure TPIDForm.EditChange(Sender: TObject);
begin
  SendBtn1Click(Sender)
end;

procedure TPIDForm.EditKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=13 then
    SendBtn1Click(Sender)
  else begin
    if Sender is TEdit then
      with Sender as TEdit do
        Color :=clSilver;
  end;
end;

procedure TPIDForm.InvalidAllInputs;
begin
  TIEdit.Color:=clSilver;;
  TDEdit.Color:=clSilver;;
  KPEdit.Color:=clSilver;;
  OffEdit.Color:=clSilver;
  ComboBox1.Color:=clSilver;;
end;

end.
