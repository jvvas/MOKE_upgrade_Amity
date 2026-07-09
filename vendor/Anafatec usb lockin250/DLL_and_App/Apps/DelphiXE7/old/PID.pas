unit PID;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls;

type
  TPIDForm = class(TForm)
    RadioGroup1: TRadioGroup;
    AnalogRadioBtn: TRadioButton;
    DigitalRadioBtn: TRadioButton;
    Panel1: TPanel;
    Image1: TImage;
    KPEdit: TEdit;
    KPLabel: TLabel;
    TDLabel: TLabel;
    TDEdit: TEdit;
    TILabel: TLabel;
    TIEdit: TEdit;
    Panel2: TPanel;
    Image2: TImage;
    Q0Label: TLabel;
    Q1Label: TLabel;
    Q2Label: TLabel;
    Q0Edit: TEdit;
    Q1Edit: TEdit;
    Q2Edit: TEdit;
    P1Label: TLabel;
    P1Edit: TEdit;
    P2Label: TLabel;
    P2Edit: TEdit;
    SendBtn1: TButton;
    SendBtn2: TButton;
    procedure FormCreate(Sender: TObject);
    procedure AnalogRadioBtnClick(Sender: TObject);
    procedure DigitalRadioBtnClick(Sender: TObject);
    procedure SendBtn1Click(Sender: TObject);
    procedure SendBtn2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure SetPID_Analog(Channel: Integer; TI, TD, kP: Real);
    procedure SetPID_Digital(Channel: Integer; q0, q1, q2, p1, p2: Real);
  end;

var
  PIDForm: TPIDForm;

implementation  

uses Main, ExCh, InOut, Math;

{$R *.dfm}

procedure TPIDForm.FormCreate(Sender: TObject);
begin
  Width := 602;
  Panel2.Left := Panel1.Left;
end;

////////////////////////////////////////////////////////////////////////////////

procedure TPIDForm.AnalogRadioBtnClick(Sender: TObject);
begin
  Panel2.Visible := false;
  Panel1.Visible := true;
end;       

procedure TPIDForm.DigitalRadioBtnClick(Sender: TObject);
begin             
  Panel1.Visible := false;
  Panel2.Visible := true;
end; 
               
////////////////////////////////////////////////////////////////////////////////

procedure TPIDForm.SendBtn1Click(Sender: TObject);
var
  kP, TD, TI: Real;
begin
  try
    kP := StrToFloat(KPEdit.Text);
    KPEdit.Color := clWhite;
  except
    KPEdit.Color := clRed;
    exit;
  end;
  try
    TI := StrToFloat(TIEdit.Text);
    TIEdit.Color := clWhite;
  except
    TIEdit.Color := clRed;  
    exit;
  end;
  try
    TD := StrToFloat(TDEdit.Text);
    TDEdit.Color := clWhite;
  except
    TDEdit.Color := clRed; 
    exit;
  end;

  SetPID_Analog(0, TI, TD, kP);
  SetPID_Analog(1, TI, TD, kP);
end;

procedure TPIDForm.SendBtn2Click(Sender: TObject);
var
  p1, p2, q0, q1, q2: Real;
begin
  try
    q0 := StrToFloat(Q0Edit.Text);
    Q0Edit.Color := clWhite;
  except
    Q0Edit.Color := clRed; 
    exit;
  end;
  try
    q1 := StrToFloat(Q1Edit.Text);
    Q1Edit.Color := clWhite;
  except
    Q1Edit.Color := clRed;
    exit;
  end;
  try
    q2 := StrToFloat(Q2Edit.Text);
    Q2Edit.Color := clWhite;
  except
    Q2Edit.Color := clRed;
    exit;
  end;
  try
    p1 := StrToFloat(P1Edit.Text);
    P1Edit.Color := clWhite;
  except
    P1Edit.Color := clRed; 
    exit;
  end;
  try
    p2 := StrToFloat(P2Edit.Text);
    P2Edit.Color := clWhite;
  except
    P2Edit.Color := clRed; 
    exit;
  end; 

  SetPID_Digital(0, q0, q1, q2, p1, p2);
  SetPID_Digital(1, q0, q1, q2, p1, p2);
end;

////////////////////////////////////////////////////////////////////////////////

procedure TPIDForm.SetPID_Analog(Channel: Integer; TI, TD, kP: Real);
var
  BaseAddr : integer;
  Shift : integer;  
  LockinChannel : integer;
  T0, Tf: Real;
  tfDivt0, nenner, kpMalTs, kPt0DivtI, kPt0Div2tI: Real;
  p1, p2, q0, q1, q2 : Real;
  sendQ0, sendQ1, sendQ2, sendP1, sendP2: Cardinal;
begin
  if not USBLockin then exit;
  if TI=0 then exit; // avoid div 0

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;

  LockinChannel := MainForm.Display[Channel].Channel;

  // Source 10=X, 11=Y, 12=R, 13=Phi
  InOutForm.SetChannel32(BaseAddr+0, LockinChannel);
  // Offset
  InOutForm.SetChannel32(BaseAddr+8, dword(-000000000));
  //Out Max
  InOutForm.SetChannel32(BaseAddr+7, dword(-1070000000) shr 1);

  Shift:=3;
  InOutForm.SetChannel32(BaseAddr+1, Shift );//Shift   8^X    x<=6


  // calculate parameter
  T0 := 1 / LockIn.Freq;
  Tf := TD / 10;  // alpha = 10

  tfDivt0 := Tf / T0;
  nenner := 2 * tfDivt0 + 1;
  kpMalTs := 2 * kP * (Tf + TD) / T0;
  kPt0DivtI := kP * T0 / TI;
  kPt0Div2tI := kPt0DivtI / 2;

  p1 := (-4 * tfDivt0) /
        nenner;

  p2 := (2 * tfDivt0 - 1) /
        nenner;

  q0 := (kP + kpMalTs + kPt0Div2tI * nenner) /
        nenner;

  q1 := (kPt0Div2tI - 2 * kpMalTs) /
        nenner;

  q2 := (tfDivt0 * (2 * kP - kPt0DivtI) + 2 * kP * TD / T0 + kPt0Div2tI - kP) /
        nenner;

  // Set Parameters
  sendQ0 := round(q0 * power(8,Shift));
  sendQ1 := round(q1 * power(8,Shift));
  sendQ2 := round(q2 * power(8,Shift));
  sendP1 := round(p1 * power(8,Shift));
  sendP2 := round(p2 * power(8,Shift));

  InOutForm.SetChannel32(BaseAddr+2, sendQ0);
  InOutForm.SetChannel32(BaseAddr+3, sendQ1);
  InOutForm.SetChannel32(BaseAddr+4, sendQ2);
  InOutForm.SetChannel32(BaseAddr+5, -sendP1);
  InOutForm.SetChannel32(BaseAddr+6, -sendP2);
end;

procedure TPIDForm.SetPID_Digital(Channel: Integer; q0, q1, q2, p1, p2: Real);
var BaseAddr : integer;
    Shift : integer;
    LockinChannel : integer;
    sendQ0, sendQ1, sendQ2, sendP1, sendP2: Cardinal;
begin
  if not USBLockin then exit;

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;  

  LockinChannel := MainForm.Display[Channel].Channel;

  // Source 10=X, 11=Y, 12=R, 13=Phi
  InOutForm.SetChannel32(BaseAddr+0, LockinChannel);
  // Offset
  InOutForm.SetChannel32(BaseAddr+8, dword(-000000000));
  //Out Max
  InOutForm.SetChannel32(BaseAddr+7, dword(-1070000000) shr 1);

  Shift:=3;
  InOutForm.SetChannel32(BaseAddr+1, Shift );//Shift   8^X    x<=6

  // Set Parameters
  sendQ0 := round(q0 * power(8,Shift));
  sendQ1 := round(q1 * power(8,Shift));
  sendQ2 := round(q2 * power(8,Shift));
  sendP1 := round(p1 * power(8,Shift));
  sendP2 := round(p2 * power(8,Shift));

  InOutForm.SetChannel32(BaseAddr+2, sendQ0);
  InOutForm.SetChannel32(BaseAddr+3, sendQ1);
  InOutForm.SetChannel32(BaseAddr+4, sendQ2);
  InOutForm.SetChannel32(BaseAddr+5, -sendP1);
  InOutForm.SetChannel32(BaseAddr+6, -sendP2);
end;

end.
