unit InOut;

// Copyright (C) 2000.. 18 Falk Mueller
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
  Dialogs,
  Winsvc, StdCtrls, ExtCtrls,
  Menus,
  Registry,
  ExCh;

type tFilterCoeff = packed record a20, b21, b22, a201, a0, b1, b2, a01  : integer end;

type
  TInOutForm = class(TForm)
    TimerOszi: TTimer;
    Memo1: TMemo;
    ComboBox1: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure TimerOsziTimer(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    IOCTL_SET_FILTER :longint;
    IOCTL_GET_STATUS :longint;

    IOCTL_DO_SPEKT : longint;
    IOCTL_GET_SPEKT : longint;

    IOCTL_SET_O16 : longint;
    IOCTL_SET_O32 : longint;

    IOCTL_GET_Channel : longint;
    IOCTL_WAIT : longint;

    IOCTL_SET_OSZI : longint;
    IOCTL_SET_CPORT : longint;
    IOCTL_SET_REF_AMPL  : longint;
    IOCTL_SET_HARM_PHASE  : longint;

    IOCTL_INIT_OSZI2 : longint;
    IOCTL_GET_OSZI2 : longint;

    IOCTL_GET_Channel32 : longint;
    IOCTL_SET_Channel32 : longint;

    IOCTL_SET_MyDSP : longint;


    hDriver : THANDLE;
    cport : dword;

    FilterCoeff6  : array[0..20] of TFilterCoeff;
    FilterCoeff12 : array[0..20] of TFilterCoeff;
    FilterCoeff24 : array[0..20] of TFilterCoeff;
    TauArr        : array[0..20] of real;

    // Jun 12 OsziInitList : ^TOsziInitList;
    //not used SyncOn : boolean;

    function CTL_Code(DeviceType, Function_code, Method, Access :Longint) :Longint;
    Function StartDevice (DevName : String) : Cardinal; // May 18boolean;
    procedure LoadCalibration();
    procedure SetCaptureFreq ( Freq : real); // for USBLockin
    function FillFilterCoeff : boolean;
    function FillFilterCoeffUSB : boolean;
    procedure FillComboBox1;

    // new March 08
    function ReadI2C (addr: word) : real; //Single;
    procedure CopyIniToReg;
    procedure CopyPromToReg;
    function IsPromEqualReg : boolean;
    procedure FillPopup;
    procedure UpdateScaleFactors; // dec. 20
    procedure GetOsziDataFromDriver; // dec. 20
  public
    HardGain : real;
    DACornerFreq : real;
    ADCornerFreq : real;
    PhiScale : real;

    IORegistry : TRegistry;
    Tau : real;

    DevName : String;
    LIAVersion : integer; // May 18
    LIAModel : integer; // dec. 20 first used for LIA50/Model2
    StateTrigger : integer; // Jan. 21

    procedure Init;
    function InitADDA : boolean;
    function  GetChannel (Channel : integer; var Value : real): integer;
    procedure GetStatusLockIn(var Status : longint);
    function  GetChannelCorr (Channel : integer; var Value : real): integer;
    procedure ShortWaitTime(delayTime: dword);
    procedure SetLockInParameter;

    procedure SetLockInFreq (var freq : real);
    procedure GetPllFreq;
    procedure PllOnOff (OnOff : integer);
    procedure SetLockInAmpl (var Ampl : real);
//private    procedure SetLockInCPort (dataand, dataor : dword);
    procedure SetLockInHarmPhase (var Harmonic : integer; PllOn : integer; var Phase : real);
    function SetLockInFilter(Time, RollOff, Sync : integer) : boolean;
    procedure SetLockInBias (Bias : real);
    procedure SetChannel32(Addr, Cont : dword);
    function  GetChannel32(Addr : integer) : longint;
    procedure SetHardGain (Gain : integer);

    procedure Oszi2Init;
    procedure SetOszi2InAktiv;
    procedure SetOszi2Aktiv;

    procedure SetLockInCPort (dataand, dataor : dword);
    procedure SetAUX (Channel : integer); // for USB lockin

    procedure ReConnect(DevName : String);
    procedure SetMyDsp (DSPData : TDSPBuffer);
 end;

//dec. 20
type //
  TGetOsziDataThread = class(TThread)
  public
    Run : boolean;
  private
  protected
    procedure Execute; override;
  end;


var
  InOutForm : TInOutForm;
  GetOsziDataThread : TGetOsziDataThread; //dec. 20


implementation

uses Math, IniFiles,
     Oszi2,
     I2C,
     Main,
     DevPath, About, PID;

{$R *.dfm}
const  FILE_DEVICE_UNKNOWN   = $00000022;
       METHOD_BUFFERED       =         0;
       FILE_ANY_ACCESS       =         0;



//********************************************************************

function TInOutForm.StartDevice(DevName : String):Cardinal;
begin
  hDriver:=0;
  // Aug. 12 call with Argument
  //hDriver:=CreateFile('\\.\LockIn',   // for main card
  //hDriver:=CreateFile('\\.\LockIn1', // for 2nd card
 hDriver:=CreateFile(pchar(DevName),
        GENERIC_WRITE+ GENERIC_READ,                            //GENERIC_WRITE+ GENERIC_READ ,     //dwDesiredAccess
        0,             //FILE_SHARE_READ+FILE_SHARE_Write,       //share mode
        Nil,                                    //pointer to security attributes
        OPEN_EXISTING,                          //how to create
        0,                  //+FILE_FLAG_OVERLAPPED, // file attributes
        0);                                     // handle to file with attributes to copy

  if hDriver =INVALID_HANDLE_VALUE then begin
    Result:=GetLastError;
  end else begin
    Result:=NO_ERROR;
    InOutForm.DevName:=DevName;
  end;
end;

procedure TInOutForm.LoadCalibration();
var SerNr : integer;
    S : String;
    Status : integer;
begin
  if hDriver = INVALID_HANDLE_VALUE then begin
    MainForm.Caption:='Lockin not found';
    exit;
  end;

  USBLockin:=false;  // April 12
  GetStatusLockIn(Status);
  if (Status and $10000)=$10000 then
    USBLockin:=true;

  if USBLockin then begin // May 18 get ready for PCIe
    LIAVersion := 28;
  end else begin
    LIAVersion := GetChannel32(31);
    LIAModel   := GetChannel32(30);   // dec. 20
  end;

  SerNr:=round(ReadI2C(0)); // Result=0 if prom is virgin or not there
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);
  MainForm.Caption:='Lockin '+ Exch.ShortIniName+' '+IntToStr(SerNr);

  IORegistry:=TRegistry.Create;
  IORegistry.RootKey:=HKEY_LOCAL_MACHINE;  // KEY_ALL_ACCESS is default

   // USB lockin has SPI PROM with different interface and much faster
  if USBLockin then begin
    if not IsPromEqualReg then begin
      try
        CopyPromToReg;
      except
        MessageDlg('Registry access denied!'+#13+'Please try as Admin again.', mtError,[mbOk], 0);
        halt;
      end;
    end;
  end else begin
    if SerNr=0 then // very early version of LIA24 had no prom
      CopyIniToReg
    else begin
      if not IsPromEqualReg then // May 18
        CopyPromToReg;
    end;
  end;

  // May 19
  Exch.Support_AMinusB := false;
  if USBLockin and ((SerNr div 10000)=30) then
    Exch.Support_AMinusB := true;

  IORegistry.Access:=KEY_READ;
  IORegistry.OpenKey(S, true);
end;

procedure TInOutForm.Init;
var
  ErrCode : Cardinal;
  DevName : String;
  Row: integer;
begin
  IOCTL_SET_FILTER := CTL_CODE(FILE_DEVICE_UNKNOWN, $F01, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_STATUS := CTL_CODE(FILE_DEVICE_UNKNOWN, $F02, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_DO_SPEKT   := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0A, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_SPEKT  := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0B, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_O16    := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0C, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_O32    := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0F, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_GET_Channel  := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0D, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_WAIT       := CTL_CODE(FILE_DEVICE_UNKNOWN, $F0E, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_OSZI   := CTL_CODE(FILE_DEVICE_UNKNOWN, $F10, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_CPORT  := CTL_CODE(FILE_DEVICE_UNKNOWN, $F11, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_REF_AMPL  := CTL_CODE(FILE_DEVICE_UNKNOWN, $F12, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_INIT_OSZI2 := CTL_CODE(FILE_DEVICE_UNKNOWN, $F13, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_OSZI2  := CTL_CODE(FILE_DEVICE_UNKNOWN, $F14, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_HARM_PHASE   := CTL_CODE(FILE_DEVICE_UNKNOWN, $F16, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_GET_Channel32:= CTL_CODE(FILE_DEVICE_UNKNOWN, $F17, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_Channel32:= CTL_CODE(FILE_DEVICE_UNKNOWN, $F18, METHOD_BUFFERED, FILE_ANY_ACCESS);
  //May 18
  IOCTL_SET_MyDSP := CTL_CODE(FILE_DEVICE_UNKNOWN, $F19, METHOD_BUFFERED, FILE_ANY_ACCESS);


  cport:=$41; // $41;   DCB high!!!!Interrupt on

  //DevPath.GetDevicePath(); // Aug. 12
  DevPath.GetAllDevicePathes; // May 18
  if MainForm.StringGrid1.RowCount = 0 then begin  // no device found
    MessageDlg('No Lockin devices found!'+#13+'Program aboarded!', mtError, [mbOk], 0);
    HALT;
  end;

  DevName:=MainForm.StringGrid1.Cells[0,0]; //May 18
  if MainForm.StringGrid1.RowCount > 1 then begin  // more then 1 device
    if not MainForm.Devices1.Checked then     //
      MainForm.Devices1Click(Memo1);

    DevName:=IniFile.ReadString('device', 'Name', DevName); //May 18
  end;

  //if not StartDevice('\\.\LockIn') then begin // all devices support this name
  ErrCode:=StartDevice(DevName);
  If ErrCode=NO_ERROR  then begin
    LoadCalibration();
    MainForm.Timer1.Enabled:=true;

    for Row:=0 to Pred(MainForm.StringGrid1.RowCount) do
      if MainForm.StringGrid1.Cells[0, Row]=DevName then
        MainForm.SelectDevice (Row);

  end else begin
    if ErrCode=Error_Access_Denied then begin
      MessageDlg('Lockin already connected!', mtError, [mbOk], 0);
    end else
    if ErrCode=ERROR_FILE_NOT_FOUND then begin
      MessageDlg('DeviceDriver not Started!'+#13+'Program aboarded!', mtError, [mbOk], 0);
      HALT;
    end  else
      MessageDlg('Can`t Start device!', mtError, [mbOk], 0);


  end;
end;

function TInOutForm.CTL_Code(DeviceType, Function_code, Method, Access :Longint) :Longint;
begin
  result := (DeviceType shl 16 )or
            (Access shl 14) or
            (Function_code shl 2) or
            (Method);
end;


//********************************************************************

procedure TInOutForm.FormCreate(Sender: TObject);
var i : integer;
begin
  Init;

  for i:=0 to MaxCountDACWindow do
    DACScale[i]:=TIOScale.Create;
  for i:=0 to MaxCountADCWindow do
    ADCScale[i]:=TIOScale.Create;

  InitADDA;

  if USBLockin then FillFilterCoeffUSB
  else FillFilterCoeff;
  FillComboBox1;

  if USBLockin then begin
    FillPopup;// DAScale
    SetAUX(0);   SetAUX(1); // set defaults
  end;

  //Oszi
  for i:=0 to 4 do begin // Oszi2
    new(IDataarray[i]);
    IDataArray[i]^.length:=0;
  end;
  for i:=0 to 4 do begin // Oszi2
    new(RDataarray[i]);
    RDataArray[i]^.length:=0;
  end;
  //new(OsziInitList);

  if hDriver <>INVALID_HANDLE_VALUE then //May 18
    MainForm.Init;

  GetOsziDataThread := TGetOsziDataThread.Create(true);  // create suspended
  GetOsziDataThread.Priority:=tpNormal;

end;

function TInOutForm.InitADDA : boolean;
var temp :  real; //single;
    i : integer;
    Name : String;
begin
  Result:=true;
  for i:=0 to maxCountDACWindow do begin
    try
      with DACScale[i] do begin
        Name:='DAC'+IntToStr(i+1);
        IOPort:=IniFile.ReadInteger  ('Scale',Name+'Edit0',0);
//        Scale:=IniFile.ReadFloat  ('Scale',Name+'Edit2',0) / $8000;
        Scale:=IniFile.ReadFloat  ('Scale',Name+'Edit2',1);
        if Scale=0 then Scale:=1;
        Min :=-(1 shl 30);
        Max :=(1 shl 30);
//        Min :=IniFile.ReadInteger('Scale',Name+'Edit3',-32000) shl 15;
//        Max :=IniFile.ReadInteger('Scale',Name+'Edit4',32000) shl 15;
        Min :=round(IniFile.ReadFloat('Scale',Name+'Edit3',-32000));
        Max :=round(IniFile.ReadFloat('Scale',Name+'Edit4',32000));
        temp :=IniFile.ReadFloat('Scale',Name+'Edit5',0);
        Off :=round(temp/Scale);// 07/15/01   shl 15;
        Inv :=IniFile.ReadBool('Scale',Name+'CheckBox2',false);
        physUnit:=IniFile.ReadString('Scale',Name+'Edit1',Name);
      end;
    except
      Result:=false;
      MessageDlg('Error in '+Name+'-Scaling!'+#13+
      'Use Setup/Scale to correct the problem!', mtWarning, [mbOk], 0);
    end;
  end;

  for i:=0 to maxCountADCWindow do begin
    try
      with ADCScale[i] do begin
        Name:='ADC'+IntToStr(i+1);
        IOPort:=IniFile.ReadInteger  ('Scale',Name+'Edit0',i);
        //Scale:=IniFile.ReadFloat  ('Scale',Name+'Edit2',7.36);
        Scale:=IniFile.ReadFloat  ('Scale',Name+'Edit2',1);
        if Scale=0 then Scale:=1;
        Min:=-810000000;
        Max:= 810000000;
        if Name='ADC10' then begin Min:=-8; Max:=8; IOPort:=-3; end;   // ADCIn

        if Name='ADC11' then begin Min:=-8; Max:=8; IOPort:=-4; end;   // X
        if Name='ADC12' then begin Min:=-8; Max:=8; IOPort:=-5; end;
        if Name='ADC13' then begin Min:=-8; Max:=8; IOPort:=-6; end;
        if Name='ADC14' then begin Min:=-200; Max:=200; IOPort:=-7;  Scale:=0.001; end;
        //2nd set LIA50/model2
        if Name='ADC15' then begin Min:=-8; Max:=8; IOPort:=-8; end;
        if Name='ADC16' then begin Min:=-8; Max:=8; IOPort:=-9; end;
        if Name='ADC17' then begin Min:=-8; Max:=8; IOPort:=-10; end;
        if Name='ADC18' then begin Min:=-200; Max:=200; IOPort:=-11; Scale:=0.001; end;

        Min :=IniFile.ReadInteger('Scale',Name+'Edit3',Min);
        Max :=IniFile.ReadInteger('Scale',Name+'Edit4',Max);
        temp :=IniFile.ReadFloat('Scale',Name+'Edit5',0);
        Off :=round(temp/Scale);
        Inv :=IniFile.ReadBool('Scale',Name+'CheckBox2',false);
        physUnit:=IniFile.ReadString('Scale',Name+'Edit1','V');
        if (i=13) or (i=17) then
          physUnit:=IniFile.ReadString('Scale',Name+'Edit1','°');
      end;
    except
      Result:=false;
      MessageDlg('Error in '+Name+'-Scaling!'+#13+
      'Use Setup/Scale to correct the problem!', mtWarning, [mbOk], 0);
    end;
  end;
end;

procedure TInOutForm.SetLockInAmpl (var Ampl : real);
var IntAmpl : integer;
    nbitreturn : Dword;
    Scale : real;
    Corr : real;
    Mask : longint;
begin
  Mask:=$7ff;  // Default for LIA24
  if UsbLockin or (LIAVersion>24) then
    Mask :=$ffff; // for USB

  if Ampl<0 then Ampl:=0;
  if Ampl>100 then Ampl:=100; // keep Range with Sense

  cport:=(cport and (not $30)) or $30;  // /100
  Scale:=IORegistry.ReadFloat('DAScale3');
  DACornerFreq:=IORegistry.ReadFloat('LPDA3');
  //Corr :=sqrt(1+sqr(Lockin.Freq/DACornerFreq));
  Corr :=1;    // corr<>1 is better, but resolution is too bad
  IntAmpl:=round(Ampl * Scale * Corr);
  if IntAmpl>Mask then begin // Range wrong
    cport:=(cport and (not $30)) or $10;  // /10
    Scale:=IORegistry.ReadFloat('DAScale2');
    DACornerFreq:=IORegistry.ReadFloat('LPDA2');
    //Corr :=sqrt(1+sqr(Lockin.Freq/DACornerFreq));
    Corr :=1;
    IntAmpl:=round(Ampl * Scale * Corr);
  end;
  if IntAmpl>Mask then begin // Range wrong
    cport:=(cport and (not $30)) or $20;  // /10
    Scale:=IORegistry.ReadFloat('DAScale1');
    DACornerFreq:=IORegistry.ReadFloat('LPDA1');
    //Corr :=sqrt(1+sqr(Lockin.Freq/DACornerFreq));
    Corr :=1;
    IntAmpl:=round(Ampl * Scale * Corr);
  end;
  if IntAmpl>Mask then begin // Range wrong
    cport:=(cport and (not $30));        // /1
    Scale:=IORegistry.ReadFloat('DAScale0');
    DACornerFreq:=IORegistry.ReadFloat('LPDA0');
    //Corr :=sqrt(1+sqr(Lockin.Freq/DACornerFreq));
    Corr :=1;
    IntAmpl:=round(Ampl * Scale * Corr);
  end;
  if IntAmpl>Mask then begin // max. Ampl. reached
    IntAmpl:=Mask;
    LockIn.Amplitude:=IntAmpl/(Scale * Corr);
  end;

  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
  DeviceIOControl(hDriver,IOCTL_SET_REF_AMPL, @IntAmpl, 4 ,NIL,0 ,nbitreturn, NIL);
end;

procedure TInOutForm.SetLockInParameter;
begin     // Sets all, to be sure to be up to date
  SetLockInFreq (LockIn.Freq);
  SetLockInAmpl (LockIn.Amplitude);
  SetLockInHarmPhase (LockIn.Harm, LockIn.PllOn, LockIn.Phase);
  UpdateScaleFactors(); // dec. 20 scale for Oszi
end;

//function TInOutForm.GetChannel (Channel : integer): integer;
function  TInOutForm.GetChannel (Channel : integer; var Value : real): integer;
//   AD Channel 0..7
//   LockIn
//      AD, slowAD    = 8, 9
//      X, Y, R, Phi  = 11..14

//   Name    IOPort  Text
//   ADC11    0      X   harmonic * f
//      12    0      Y
//      13    0      R
//      14    0      Phi
//                  AngleStep  15  Freq from PLL ??
//      16     1       X1       @ f
//      17     1       Y1
//      18     1       R1
//      19     1      Phi1


var nbitreturn : dword;
    Data : packed array[0..1] of longint;
    Ch, ChOff : longint;
begin
  if (Channel>=0) and (Channel<10) then begin  // AUXin x 16 bit
    {dec. 20
    Ch:= Channel*2; // 16 bit
    DeviceIOControl(hDriver,IOCTL_GET_Channel, @Ch, 4,
        @Data,8,nbitreturn, NIL);    // in der WIn32sdk
    Value:=Data[0] * ADCScale[Channel].Scale;
    if (Channel= 8) or (Channel= 9) then Value:=Value*HardGain;
    }

    Ch:= Channel; // Ch=8 In=ADC
    DeviceIOControl(hDriver,IOCTL_GET_Channel32, @Ch, 4,
        @Data,4,nbitreturn, NIL);    // in der WIn32sdk
    Value:=-Data[0] * HardGain*0.3541; //Jul. 18

  end else  begin //Lockin channels  dec. 20 2nd set of lockin channels
    Ch:=0;               //default "old" channels
    ChOff := Channel-10; //default "old" channels
    if (Channel>=14)  then begin
      ChOff := Channel-14;
      Ch:=1;
    end;

    DeviceIOControl(hDriver,IOCTL_GET_Channel, @Ch, 4,
        @Data,8,nbitreturn, NIL);    // in der WIn32sdk

    Value:=0;
    if ChOff=1 then // X  !!!!!!! Apr. 08
      Value:=Data[0] * HardGain;
    if ChOff=0 then  // Y  !!!!!!! Apr. 08
      Value:=Data[1] * HardGain;
    if ChOff=2 then    // R
      Value:=sqrt( 1.0*Data[0]*Data[0]+ 1.0*Data[1]*Data[1] )  * HardGain;
    if ChOff=3 then begin
      Value:=arctan2( Data[0] , Data[1])*57.2957795; //*360/2/Pi
    end;
  end; // end of lockin channels

  Result:=0;
end;

procedure  TInOutForm.GetStatusLockIn(var Status : longint);
var nbitreturn : dword;
    Antwort : longint;
begin
  DeviceIOControl(hDriver,IOCTL_GET_STATUS, NIL, 0,
          @Antwort,sizeOf(Antwort),nbitreturn, NIL);    // in der WIn32sdk

  Status:=Antwort;   // bit 8 is Pll In on LIA50/model2
end;

function  TInOutForm.GetChannelCorr (Channel : integer; var Value : real): integer;
Var Scale, AnaFreq : real;
begin
  Result:=GetChannel (Channel, Value);
  if (Channel>=10) and (Channel<=12) then begin // X, Y & R on harmonic
    AnaFreq:=Lockin.Freq*Lockin.Harm; // freq of interest
    if ADCornerFreq>0 then
      Scale:=sqrt(1+sqr(AnaFreq/ADCornerFreq))
    else Scale:=1;
    Value:=Value*Scale;
  end else  if (Channel>=14) and (Channel<=16) then begin // 2nd set
    AnaFreq:=Lockin.Freq; // freq of interest
    if ADCornerFreq>0 then
      Scale:=sqrt(1+sqr(AnaFreq/ADCornerFreq))
    else Scale:=1;
    Value:=Value*Scale;
  end;
end;

procedure TInOutForm.SetLockInFreq (var freq : real);
// March 06 const quarz : real= 10e6;
var deltaphase : dword;
    nbitreturn : dword;
    Quarz : real;
begin
  if Freq<0 then Freq:=0;
  if Freq>2E6 then Freq:=2E6;

  Lockin.Freq:=Freq;
    //Quarz:=iniFile.ReadFloat('dnc','Quarz',10e6); // new // March 06
  Quarz:=IORegistry.ReadFloat('Quarz');
  deltaphase:=round(65536.0/quarz*65536.0*freq);
  DeviceIOControl(hDriver,IOCTL_SET_OSZI, @deltaphase, 4 ,NIL,0 ,nbitreturn, NIL);
  //  Lockin.Freq:=quarz*deltaphase/65536.0/65536.0;
end;

procedure TInOutForm.SetLockInCPort (dataand, dataor : dword);
var nBitreturn :dword;
begin
  cport:=(cport and (not dataand)) or dataor;
  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
end;

procedure TInOutForm.SetLockInBias (Bias : real);
var iBias : integer;
begin
  if Bias>10 then Bias:=10;
  if Bias<-10 then Bias:=-10;
  iBias:=round(Bias/10*32000*32000);
  SetChannel32(1+32, dword(iBias));

end;

procedure TInOutForm.SetLockInHarmPhase (var Harmonic : integer; PllOn : integer; var Phase : real);
var IntPhase : integer;
    HarmPhase : integer;
    nbitreturn : dword;
    Offset, AnaFreq : Real;
    PllLoc : integer;
    SWVer : integer; // 1 or 2
    Phase2 : real;
begin
  if Harmonic<1 then Harmonic:=1;
  if Harmonic>15 then Harmonic:=15;

  PllLoc:=0; // PLL=off default
  if PllOn=1 then PllLoc:=3; // PLL=on Ref=high
  if PllOn=2 then PllLoc:=1; // PLL=on Ref=Low
  //dec. 20if not USBLockin then
  if LIAVersion=24 then //Aug. 18
    PllLoc:= PllLoc and 1;
  if (PllLoc=0) and  Lockin.RefInLevelHigh then PllLoc:=2; // dec. 20 use as trigger?

  PllLoc:= PllLoc * 65536;

  if Phase<-10000 then Phase:=0;
  if Phase> 10000 then Phase:=0;

  SWVer:=IORegistry.ReadInteger('SWVersion');

  AnaFreq:=Lockin.Freq*Harmonic; // freq of interest
  Offset:=AnaFreq*PhiScale; // FPGA +AD delay
  if ADCornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/ADCornerFreq);// AD lowpass
  if DACornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/DACornerFreq);// DA lowpass
  //Offset:=round(180/360*8192);//round(270/360*8192);     //phase latency depends on frequency!!
  //IntPhase:=IntPhase-Offset;

   //Feb. 18
   //SWver=1 USBLockinVer1 & LIA 24
  if SWVer<=1 then begin
    IntPhase:= round((Phase+Offset)/360*8192);  // 44m° phase-resolution
    if IntPhase<$0 then IntPhase:=IntPhase+$2000;
    if IntPhase<$0 then IntPhase:=0;
    IntPhase:=IntPhase and $1fff;
  end;
  //SWver=2 USBLockinVer2 & LIA 50
  if SWVer>1 then begin
    IntPhase:= round((Phase+Offset)/360*65536);   // 5m° phase-resolution
    if IntPhase<$0 then IntPhase:=IntPhase+$10000;
    if IntPhase<$0 then IntPhase:=0;
    IntPhase:=IntPhase and $ffff;
  end;

  HarmPhase:=(Harmonic shl 28) or PLLLoc or IntPhase;

  DeviceIOControl(hDriver,IOCTL_SET_HARM_PHASE, @HarmPhase, 4 ,NIL,0 ,nbitreturn, NIL);

  if (LIAVersion=50) and (LIAModel=2) then begin
    AnaFreq:=Lockin.Freq; // freq of interest
    Offset:=AnaFreq*PhiScale; // FPGA +AD delay
    if ADCornerFreq>0 then
      Offset:=Offset+180/Pi*arctan(AnaFreq/ADCornerFreq);// AD lowpass
    if DACornerFreq>0 then
      Offset:=Offset+180/Pi*arctan(AnaFreq/DACornerFreq);// DA lowpass

    Phase2:=0; // user may change this
    IntPhase:= round((Phase2+Offset)/360*65536);   // 5m° phase-resolution
    if IntPhase<$0 then IntPhase:=IntPhase+$10000;
    if IntPhase<$0 then IntPhase:=0;
    IntPhase:=IntPhase and $ffff;
    SetChannel32(15 ,IntPhase);

  end;

end;

procedure TInOutForm.ShortWaitTime(DelayTime: DWORD);// µ sec
var i : integer;
    nbitreturn : dword;
    Data : longint;
begin
  if (DelayTime>3) and (DelayTime<51) then begin
    Data := DelayTime;
    DeviceIOControl(hDriver,IOCTL_WAIT, @Data, 4 ,NIL,0 ,nbitreturn, NIL);    // in der WIn32sdk
    // since 01/27/02          KeStallExecutionProcessor (<51 !!!!)
  end;
  if  (delayTime>=51) then begin
    for i:=1 to (delayTime div 50) do begin
      Data:= 50;
      DeviceIOControl(hDriver,IOCTL_WAIT, @Data, 4 ,NIL,0 ,nbitreturn, NIL);    // in der WIn32sdk
      // since 01/27/02          KeStallExecutionProcessor (<51 !!!!)
    end;
  end;
end;

function TInOutForm.SetLockInFilter(Time, RollOff, Sync : integer) : boolean;
var nbitreturn : dword;
    Filter : TFilterCoeff; // Jun 12 pointer;
    Freq : real;
begin
  Result:=false; // dafault

  if RollOff=3 then begin // Sync?
    if (not USBLockin) and (LIAVersion<>50) then exit;
    if (Sync<1) then exit;
    if (Sync>255) then exit;
    //not used SyncOn:=true;
    SetChannel32(16, Sync);
    // for any reasone we need ones a dummy access like this in sync mode
    DeviceIOControl(hDriver,IOCTL_SET_FILTER, @FilterCoeff6[0], sizeof(TFilterCoeff) ,NIL,0 ,nbitreturn, NIL);

    SetCaptureFreq(Lockin.Freq/Sync);

    Result:=true; // all is done
    exit;
  end;

  // LIAVersiom 50 has sync-filter
  // Jan. 21 LIAVersiom 50 Model 2 has prefilter now
  if USBLockin or ((LIAVersion=50) and (LiaModel>=2)) then begin // Switch Off default
    if Time = 0 then begin
      SetChannel32(16, $10000);// high speed prefilter  M=1
    end else if Time >= 9  then begin
      SetChannel32(16, $1000000); // @>=10ms 39kHz
    end else begin       // default filter sampling frequency 624 kHz
      SetChannel32(16, 0); // in case sync was on
    end;

    //not used SyncOn:=false;
  end;

  if (Time<0) then exit;
  if (Time>13) and (not USBLockin) then exit;
  if (Time>13+4) then exit;

  case RollOff of
  0 : Filter:=FilterCoeff6[Time];
  1 : Filter:=FilterCoeff12[Time];
  2 : Filter:=FilterCoeff24[Time];
  else
    Exit; // May 12 Filter:=@FilterCoeff6[Time];
  end;

  Result:=true; // all checks are done
  Tau :=TauArr[Time];
  if USBLockin then begin
    Freq:=100; // default 100Hz
    if Tau>0 then Freq:=1/Tau; // capture Frequency 1 Value per Tau
    SetCaptureFreq (Freq);
  end;

  DeviceIOControl(hDriver,IOCTL_SET_FILTER, @Filter, sizeof(TFilterCoeff) ,NIL,0 ,nbitreturn, NIL);
//  DeviceIOControl(hDriver,IOCTL_SET_FILTER, @FilterCoeff[Time], sizeof(TFilterCoeff) ,NIL,0 ,nbitreturn, NIL);
end;

// only for USBLockin
procedure TInOutForm.SetCaptureFreq ( Freq : real);
var Theta : integer;
    Quarz : real;
begin
  Quarz:=IORegistry.ReadFloat('Quarz');
  if Freq>2000 then Freq:=2000;  // can be changed
  if Freq<25 then Freq:=25;        // can be changed
  Theta:=round(65536.0/quarz*65536.0*freq);
  SetChannel32(3, Theta);    // Capture Generator
end;


function TInOutForm.FillFilterCoeff : boolean;
var i:integer;
begin
  // May 12
  TauArr[0] :=0.2e-3;
  TauArr[1] :=0.5e-3;
  TauArr[2] :=1e-3;
  TauArr[3] :=2e-3;
  TauArr[4] :=5e-3;
  TauArr[5] :=10e-3;
  TauArr[6] :=20e-3;
  TauArr[7] :=50e-3;
  TauArr[8] :=100e-3;
  TauArr[9] :=200e-3;
  TauArr[10]:=500e-3;
  TauArr[11]:=1;
  TauArr[12]:=2;
  TauArr[13]:=5;

  //6db
  for i:=0 to 13 do begin
    FilterCoeff6[i].b2 := 0;
  end;

  with  FilterCoeff6[0] do begin //0.2ms
    a0:=1570650788; a01:=1622451815; b1:=480418279;   end;
  with  FilterCoeff6[1] do begin  // 0.5ms
    a0:=1494720256; a01:=1530379570; b1:=541144208;   end;
  with  FilterCoeff6[2] do begin   //1ms
    a0:=787873039; a01:=1008014873; b1:=888830581; end;
  with  FilterCoeff6[3] do begin    //2ms
    a0:=604666118; a01:=611971627; b1:=987585520; end;
  with  FilterCoeff6[4] do begin    //5ms
    a0:=375349815; a01:=390874908; b1:=1039582117; end;
  with  FilterCoeff6[5] do begin    //10ms
    a0:=270563010; a01:=271971270; b1:=1056608896; end;
  with  FilterCoeff6[6] do begin    // 20ms
    a0:=192199457; a01:=192199458; b1:=1065140913; end;
  with  FilterCoeff6[7] do begin    // 50ms
    a0:=126113563; a01:=117449035; b1:=1070293156; end;
  with  FilterCoeff6[8] do begin    // 100ms
    a0:=95277062; a01:=77793281; b1:=1072016103; end;
  with  FilterCoeff6[9] do begin    // 200ms
    a0:=70969170; a01:=52240231; b1:=1072878617; end;
  with  FilterCoeff6[10] do begin   // 500ms
    a0:=157913551; a01:=9393340; b1:=1073396458; end;
  with  FilterCoeff6[11] do begin   //  1s
    a0:=29360128; a01:=25263104; b1:=1073569127; end;
  with  FilterCoeff6[12] do begin   // 2s
    a0:=22020096; a01:=16842752; b1:=1073655472; end;
  with  FilterCoeff6[13] do begin   // 5s
    a0:=12582912; a01:=11790336; b1:=1073707282; end;

  //new
  with  FilterCoeff12[0] do begin
    a0:=1129480801; a01:=1436403683; b1:=1051361987; b2:=355362360; end;
  with  FilterCoeff12[1] do begin
    a0:=834887854; a01:=860216075; b1:=1462691794; b2:=556165202; end;
  with  FilterCoeff12[2] do begin
    a0:=340666991; a01:=362951556; b1:=1884308634; b2:=839355298; end;
  with  FilterCoeff12[3] do begin
    a0:=170203136; a01:=171966464; b1:=2023086644; b2:=956159594; end;
  with  FilterCoeff12[4] do begin
    a0:=67108864; a01:=70201408; b1:=2098399976; b2:=1025755049; end;
  with  FilterCoeff12[5] do begin
    a0:=33554432; a01:=35156096; b1:=2123059951; b2:=1049592784; end;
  with  FilterCoeff12[6] do begin
    a0:=16777216; a01:=17678592; b1:=2135271309;b2:=1061598542; end;
  with  FilterCoeff12[7] do begin
    a0:=6770094; a01:=7033625; b1:=2142598657; b2:=1068867920; end;
  with  FilterCoeff12[8] do begin
    a0:=3390929; a01:=3513562; b1:=2145041149; b2:=1071302099; end;
  with  FilterCoeff12[9] do begin
    a0:=1421312; a01:=2097152; b1:=2146262398; b2:=1072521268; end;
  with  FilterCoeff12[10] do begin
    a0:=606208; a01:=786432; b1:=2146995148; b2:=1073253435; end;
  with  FilterCoeff12[11] do begin
    a0:=336998; a01:=356854; b1:=2147239398; b2:=1073497602; end;
  with  FilterCoeff12[12] do begin
    a0:=170943; a01:=175876; b1:=2147361523; b2:=1073619706; end;
  with  FilterCoeff12[13] do begin
    a0:=65536; a01:=65536; b1:=2147434798; b2:=1073692975; end;

  // new
  with  FilterCoeff24[0] do begin
    a0:=1409316113; a01:=1428615575; b1:=1195490604; b2:=590523234; a20:=1150322861; a201:=1232330755; b21:=997209670; b22:=253523500; end;
  with  FilterCoeff24[1] do begin
    a0:=739407943; a01:=795173001; b1:=1735855164; b2:=799007801; a20:=671972213; a201:=722552291; b21:=1486758082; b22:=526063699; end;
  with  FilterCoeff24[2] do begin
    a0:=340032925; a01:=355263040; b1:=1990345048; b2:=944729429; a20:=323597000; a201:=342127817; b21:=1836258170; b22:=788293384; end;
  with  FilterCoeff24[3] do begin
    a0:=163306666; a01:=180457165; b1:=2075917611; b2:=1009037273; a20:=167920578; a201:=168083473; b21:=1991301858; b22:=924131603; end;
  with  FilterCoeff24[4] do begin
    a0:=67487553; a01:=69843448; b1:=2120272675; b2:=1047628313; a20:=67108864; a201:=69033728; b21:=2084441904; b22:=1011778732; end;
  with  FilterCoeff24[5] do begin
    a0:=33554432; a01:=35339392; b1:=2134070015; b2:=1060604280; a20:=33554432; a201:=35034368; b21:=2115767045; b22:=1042298927; end;
  with  FilterCoeff24[6] do begin
    a0:=16777216; a01:=17724672; b1:=2140825369; b2:=1067152782; a20:=17113088; a201:=17301504; b21:=2131576324; b22:=1057903437; end;
  with  FilterCoeff24[7] do begin
    a0:=6863098; a01:=6945194; b1:=2144832059; b2:=1071101333; a20:=6291456; a201:=7563264; b21:=2141108942; b22:=1067378197; end;
  with  FilterCoeff24[8] do begin   // 100ms
    a0:=3351050; a01:=3559220; b1:=2146159813; b2:=1072420766; a20:=2840576; a201:=4194304; b21:=2144294331; b22:=1070555281; end;
  with  FilterCoeff24[9] do begin   // 200ms
    a0:=1624153; a01:=1835238; b1:=2146822221; b2:=1073081091; a20:=1700296; a201:=1753052; b21:=2145888499; b22:=1072147369; end;
  with  FilterCoeff24[10] do begin  // 500ms
    a0:=606208; a01:=786432; b1:=2147219195; b2:=1073477482; a20:=606208; a201:=786432; b21:=2146845470; b22:=1073103757; end;
  with  FilterCoeff24[11] do begin  // 1s
    a0:=336998; a01:=356854; b1:=2147351441; b2:=1073609645; a20:=294912; a201:=393216; b21:=2147164540; b22:=1073422743; end;
  with  FilterCoeff24[12] do begin  // 2s
    a0:=168499; a01:=178427; b1:=2147417549; b2:=1073675732; a20:=131072; a201:=229376; b21:=2147324089; b22:=1073582272; end;
  with  FilterCoeff24[13] do begin  // 5s
    a0:=65536;a01:=65536; b1:=2147457210; b2:=1073715387; a20:=65536; a201:=65536; b21:=2147419823; b22:=1073678000; end;


  //6db
  for i:=0 to 13 do begin
    FilterCoeff6[i].a20 := 2147483647;//8388608;
    FilterCoeff6[i].a201:= 2147483647;//8388608;
    FilterCoeff6[i].b21 := 0;
    FilterCoeff6[i].b22 := 0;
  end;
  //12db
  for i:=0 to 13 do begin
    FilterCoeff12[i].a20 := 2147483647;
    FilterCoeff12[i].a201:= 2147483647;
    FilterCoeff12[i].b21 := 0;
    FilterCoeff12[i].b22 := 0;
  end;

  Result:=true;
end;

function TInOutForm.FillFilterCoeffUSB : boolean;
var i:integer;
begin
  // May 12
  TauArr[0] :=10e-6;
  TauArr[1] :=20e-6;
  TauArr[2] :=50e-6;
  TauArr[3] :=0.1e-3;
  TauArr[4] :=0.2e-3;
  TauArr[5] :=0.5e-3;
  TauArr[6] :=1e-3;
  TauArr[7] :=2e-3;
  TauArr[8] :=5e-3;
  TauArr[9] :=10e-3;
  TauArr[10]:=20e-3;
  TauArr[11]:=50e-3;
  TauArr[12]:=100e-3;
  TauArr[13]:=200e-3;
  TauArr[14]:=500e-3;
  TauArr[15]:=1;
  TauArr[16]:=2;
  TauArr[17]:=5;

  //USB 6db  ///////////////////////////////////////
  for i:=0 to 20 do begin
    FilterCoeff6[i].b2 := 0;
  end;

  for i:=0 to 20 do begin
    FilterCoeff6[i].a20 := 2147483647;//8388608;
    FilterCoeff6[i].a201:= 2147483647;//8388608;
    FilterCoeff6[i].b21 := 0;
    FilterCoeff6[i].b22 := 0;
  end;

  with  FilterCoeff6[0] do begin //0.000020 
   a0:=1372713556; a01:=1372713556; b1:=635009145; end; 
  with  FilterCoeff6[1] do begin //0.000020 
   a0:=1372713556; a01:=1372713556; b1:=635009145; end; 
  with  FilterCoeff6[2] do begin //0.000050 
   a0:=919305445; a01:=919305445; b1:=876971408; end; 
  with  FilterCoeff6[3] do begin //0.000100 
   a0:=664667547; a01:=664667547; b1:=970881216; end; 
  with  FilterCoeff6[4] do begin //0.000200 
   a0:=475575363; a01:=475575363; b1:=1021082069; end; 
  with  FilterCoeff6[5] do begin //0.000500 
   a0:=302991144; a01:=302991144; b1:=1052367125; end; 
  with  FilterCoeff6[6] do begin //0.001000 
   a0:=214779510; a01:=214779510; b1:=1063001291; end; 
  with  FilterCoeff6[7] do begin //0.002000 
   a0:=152061824; a01:=152061824; b1:=1068358128; end; 
  with  FilterCoeff6[8] do begin //0.005000
   a0:=96244676; a01:=96244676; b1:=1071585105; end; 
  with  FilterCoeff6[9] do begin //0.010000
   a0:=271272029; a01:=271272029; b1:=1056608163; end; 
  with  FilterCoeff6[10] do begin //0.020000 
   a0:=192200497; a01:=192200497; b1:=1065140820; end; 
  with  FilterCoeff6[11] do begin //0.050000 
   a0:=121704305; a01:=121704305; b1:=1070293151; end; 
  with  FilterCoeff6[12] do begin //0.100000 
   a0:=86092481; a01:=86092481; b1:=1072016103; end; 
  with  FilterCoeff6[13] do begin //0.200000 
   a0:=60888799; a01:=60888799; b1:=1072878617; end; 
  with  FilterCoeff6[14] do begin //0.500000 
   a0:=38514097; a01:=38514097; b1:=1073396458; end; 
  with  FilterCoeff6[15] do begin //1.000000 
   a0:=27234683; a01:=27234683; b1:=1073569127; end; 
  with  FilterCoeff6[16] do begin //2.000000 
   a0:=19258219; a01:=19258219; b1:=1073655472; end; 
  with  FilterCoeff6[17] do begin //5.000000 
   a0:=12180179; a01:=12180179; b1:=1073707282; end;

  // USB 12db /////////////////////////////////////////////
  for i:=0 to 20 do begin
    FilterCoeff12[i].a20 := 2147483647;
    FilterCoeff12[i].a201:= 2147483647;
    FilterCoeff12[i].b21 := 0;
    FilterCoeff12[i].b22 := 0;
  end;

 with  FilterCoeff12[0] do begin //0.000020
   a0:=922486612; a01:=922486612; b1:=1403686611; b2:=528079369; end;
  with  FilterCoeff12[1] do begin //0.000020
   a0:=922486612; a01:=922486612; b1:=1403686611; b2:=528079369; end;
  with  FilterCoeff12[2] do begin //0.000050
   a0:=403500383; a01:=403500383; b1:=1843842168; b2:=808008097; end;
  with  FilterCoeff12[3] do begin //0.000100
   a0:=208525357; a01:=208525357; b1:=1995058801; b2:=931441111; end;
  with  FilterCoeff12[4] do begin //0.000200
   a0:=106065233; a01:=106065233; b1:=2071185984; b2:=1000063466; end;
  with  FilterCoeff12[5] do begin //0.000500
   a0:=42873319; a01:=42873319; b1:=2116954403; b2:=1043640550; end;
  with  FilterCoeff12[6] do begin //0.001000
   a0:=21512385; a01:=21512385; b1:=2132218273; b2:=1058584199; end;
  with  FilterCoeff12[7] do begin //0.002000
   a0:=10775242; a01:=10775242; b1:=2139850865; b2:=1066136074; end;
  with  FilterCoeff12[8] do begin //0.005000
   a0:=4314937; a01:=4314937; b1:=2144430524; b2:=1070693035; end;
  with  FilterCoeff12[9] do begin //0.010000
   a0:=34347054; a01:=34347054; b1:=2123059676; b2:=1049592527; end;
  with  FilterCoeff12[10] do begin //0.020000
   a0:=17222133; a01:=17222133; b1:=2135271275; b2:=1061598509; end;
  with  FilterCoeff12[11] do begin //0.050000
   a0:=6900602; a01:=6900602; b1:=2142598655; b2:=1068867918; end;
  with  FilterCoeff12[12] do begin //0.100000
   a0:=3452323; a01:=3452323; b1:=2145041148; b2:=1071302099; end;
  with  FilterCoeff12[13] do begin //0.200000
   a0:=1726473; a01:=1726473; b1:=2146262398; b2:=1072521268; end;
  with  FilterCoeff12[14] do begin //0.500000
   a0:=690465; a01:=690465; b1:=2146995148; b2:=1073253435; end;
  with  FilterCoeff12[15] do begin //1.000000
   a0:=346784; a01:=346784; b1:=2147239398; b2:=1073497602; end;
  with  FilterCoeff12[16] do begin //2.000000
   a0:=173392; a01:=173392; b1:=2147361523; b2:=1073619706; end;
  with  FilterCoeff12[17] do begin //5.000000
   a0:=65536; a01:=65536; b1:=2147434798; b2:=1073692975; end;


  // 24db /////////////////////////////////////////////
  // USB
  with  FilterCoeff24[0] do begin //0.000010
   a0:=1687156405; a01:=1687156405; b1:=980162902; b2:=569172745;
   a20:=1461697133; a201:=1461697133; b21:=735702722; b22:=159417191; end;
  with  FilterCoeff24[1] do begin //0.000020
   a0:=963357230; a01:=963357230; b1:=1602389291; b2:=744727611;
   a20:=873375228; a201:=873375228; b21:=1317028142; b22:=420885875; end;
  with  FilterCoeff24[2] do begin //0.000050
   a0:=414128430; a01:=414128430; b1:=1955550388; b2:=921739568;
   a20:=394837975; a201:=394837975; b21:=1777611073; b22:=740166854; end; 
  with  FilterCoeff24[3] do begin //0.000100 
   a0:=211594686; a01:=211594686; b1:=2057696037; b2:=994378579;
   a20:=206272975; a201:=206272975; b21:=1955493668; b22:=891658448; end;
  with  FilterCoeff24[4] do begin //0.000200 
   a0:=106887729; a01:=106887729; b1:=2104319771; b2:=1033238034;
   a20:=105490081; a201:=105490081; b21:=2049648376; b22:=978497528; end; 
  with  FilterCoeff24[5] do begin //0.000500 
   a0:=43010443; a01:=43010443; b1:=2130657347; b2:=1057346236;
   a20:=42780052; a201:=42780052; b21:=2107897900; b22:=1034582187; end; 
  with  FilterCoeff24[6] do begin //0.001000 
   a0:=21547296; a01:=21547296; b1:=2139145719; b2:=1065511995;
   a20:=21489014; a201:=21489014; b21:=2127614667; b22:=1053980359; end; 
  with  FilterCoeff24[7] do begin //0.002000 
   a0:=10784207; a01:=10784207; b1:=2143333678; b2:=1069618932;
   a20:=10769461; a201:=10769461; b21:=2137530052; b22:=1063815232; end; 
  with  FilterCoeff24[8] do begin //0.005000 
   a0:=4316928; a01:=4316928; b1:=2145828242; b2:=1072090757;
   a20:=4313942; a201:=4313942; b21:=2143497614; b22:=1069760123; end; 
  with  FilterCoeff24[9] do begin //0.010000
   a0:=34435348; a01:=34435348; b1:=2134070555; b2:=1060604820;
   a20:=34287230; a201:=34287230; b21:=2115766421; b22:=1042298316; end; 
  with  FilterCoeff24[10] do begin //0.020000 
   a0:=17244563; a01:=17244563; b1:=2140825437; b2:=1067152851;
   a20:=17207038; a201:=17207038; b21:=2131576246; b22:=1057903359; end;
  with  FilterCoeff24[11] do begin //0.050000 
   a0:=6904335; a01:=6904335; b1:=2144832063; b2:=1071101338;
   a20:=6898112; a201:=6898112; b21:=2141108937; b22:=1067378192; end; 
  with  FilterCoeff24[12] do begin //0.100000 
   a0:=3454189; a01:=3454189; b1:=2146159813; b2:=1072420767;
   a20:=3451079; a201:=3451079; b21:=2144294331; b22:=1070555280; end; 
  with  FilterCoeff24[13] do begin //0.200000 
   a0:=1727716; a01:=1727716; b1:=2146822221; b2:=1073081092;
   a20:=1726473; a201:=1726473; b21:=2145888498; b22:=1072147368; end; 
  with  FilterCoeff24[14] do begin //0.500000 
   a0:=693568; a01:=693568; b1:=2147219195; b2:=1073477483;
   a20:=690465; a201:=690465; b21:=2146845470; b22:=1073103757; end; 
  with  FilterCoeff24[15] do begin //1.000000 
   a0:=346784; a01:=346784; b1:=2147351441; b2:=1073609645;
   a20:=340535; a201:=340535; b21:=2147164540; b22:=1073422743; end; 
  with  FilterCoeff24[16] do begin //2.000000 
   a0:=185364; a01:=185364; b1:=2147417549; b2:=1073675733;
   a20:=173392; a201:=173392; b21:=2147324089; b22:=1073582272; end; 
  with  FilterCoeff24[17] do begin //5.000000
   a0:=92682; a01:=92682; b1:=2147457209; b2:=1073715387;
   a20:=65536; a201:=65536; b21:=2147419823; b22:=1073678000; end;

  Result:=true;
end;


procedure TInOutForm.SetChannel32(Addr, Cont : dword);
var nbitreturn : dword;
    Buffer : packed record Addresse, Contens : dword; end;
begin
  if Addr>(255+256) then exit; // +256 for calib data
  Buffer.Addresse:=Addr;
  Buffer.Contens:=Cont;
  DeviceIOControl(hDriver,IOCTL_SET_Channel32, @Buffer, sizeof(Buffer),
        nil,0,nbitreturn, NIL);    // in der WIn32sdk
end;

function TInOutForm.GetChannel32(Addr : integer) : longint;
var nbitreturn : dword;
    Addresse : integer;
    Answer : longint;
begin
  Addresse:=Addr; // and $0ff;
  DeviceIOControl(hDriver,IOCTL_GET_Channel32, @Addresse, sizeof(Addresse),
        @Answer,sizeOf(Answer),nbitreturn, NIL);    // in der WIn32sdk
  Result:=Answer;
end;

procedure TInOutForm.FillComboBox1;
begin
  ComboBox1.Items.Clear;

  ComboBox1.Items.Add('In');  //dec. 20

  ComboBox1.Items.Add('X');
  ComboBox1.Items.Add('Y');
  ComboBox1.Items.Add('R');
  ComboBox1.Items.Add('Phi');

  //dec. 20
  if (LIAVersion=50) and (LIAModel>=2) then begin
    ComboBox1.Items.Add('X1');
    ComboBox1.Items.Add('Y1');
    ComboBox1.Items.Add('R1');
    ComboBox1.Items.Add('Phi1');
  end;
end;

procedure TInOutForm.ComboBox1Change(Sender: TObject);
var
  ch : integer;
  Index: integer;
begin
  {with Sender as TComboBox do
    case ItemIndex of
      0: ch:=10;
      1: ch:=11;
      2: ch:=12;
      3: ch:=13;
    else
      ch:=12;
    end;}

  //dec. 20
  Index:=TComboBox(Sender).ItemIndex;
  Ch:=8; // ADC in
  if Index>0 then
    ch:=Index+9; // dec. 20 10..

  {
  if USBLockin then begin
    if Sender=MainForm.ComboBox1 then begin // left one
      if MainForm.ComboBox1.ItemIndex=0 then begin
        ch:=10;
        if MainForm.ComboBox4.ItemIndex<>0 then begin
          MainForm.ComboBox4.ItemIndex:=0;
          MainForm.ComboBoxDisplay1Change(MainForm.ComboBox4);
        end
      end else begin
        ch:=12;
        if MainForm.ComboBox4.ItemIndex<>1 then begin
          MainForm.ComboBox4.ItemIndex:=1;
          MainForm.ComboBoxDisplay1Change(MainForm.ComboBox4);
        end;
      end;
    end else begin // right one
      if MainForm.ComboBox4.ItemIndex=0 then begin
        ch:=11;
        if MainForm.ComboBox1.ItemIndex<>0 then begin
          MainForm.ComboBox1.ItemIndex:=0;
          MainForm.ComboBoxDisplay0Change(MainForm.ComboBox1);
        end;
      end else begin
        ch:=13;
        if MainForm.ComboBox1.ItemIndex<>1 then begin
          MainForm.ComboBox1.ItemIndex:=1;
          MainForm.ComboBoxDisplay1Change(MainForm.ComboBox1);
        end;
      end;

    end;
  end;
  }

  with Sender as TComboBox do
    Tag:=ch;

end;

procedure TInOutForm.SetHardGain (Gain : integer);
begin
  case Gain of
  1   : begin
          HardGain:=IORegistry.ReadFloat('ADScale0');
          SetLockInCPort (14, 14);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD0');
          PhiScale:=IORegistry.ReadFloat('Phi0');
          end;
  10  : begin
          HardGain:=IORegistry.ReadFloat('ADScale1');
          SetLockInCPort (14, 12);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD1');
          PhiScale:=IORegistry.ReadFloat('Phi1');
        end;
  100 : begin
          HardGain:=IORegistry.ReadFloat('ADScale2');
          SetLockInCPort (14, 8);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD2');
          PhiScale:=IORegistry.ReadFloat('Phi2');
        end;
  else
    MessageDlg('Gain does not exist!', mtInformation,  [mbOk], 0);
  end;

  Oszi2Init;
  if USBLockin then begin
    InOutForm.SetAUX(0);
    InOutForm.SetAUX(1);
  end;
end;

// ---------------------  Oszi -----------------------------
// dec. 20 divide into 2 procedures
procedure TInOutForm.TimerOsziTimer(Sender: TObject);
begin
  Oszi2Form.DataDraw;

  {  dec. 20
  if Rdataarray[1]^.length >= 512 then begin
    if Oszi2Form.LongTermData.Enable then begin
     //dec. 20      CopyLongTermData;  // 512 points
     //dec. 20      InOutForm.Oszi2Init; // restart
    end else begin
    // new May 12
      if IniFile.ReadBool('osziopt','AcqFrame',false) then begin
        // dec. 20 Oszi2Form.ScanButton.Down:=false;
        InOutForm.SetOszi2InAktiv;
      end;
    end;
  end;
  }

end;


procedure TInOutForm.GetOsziDataFromDriver; // dec. 20
var i, j : integer;
    nbitreturn : Dword; // oszi
    nLongintReturn : longint;
    Data : longint;
    Buffer : array[0..1023] of integer;  //
    ShiftVal: integer;
    TriggerAtIndex : integer; // Jan. 21
begin
  // 0 is time now and syncs all channels
  // 0..2 was Osz Channels,    Port 3 & 4 get X & Y
  // 0..2 is filled in Oszi2Form.ScaleFindMinMaxData again
  // for j:=0 to 4 do begin //j:=0 to 2 do

  //timestamp / ch=0..3
  for j:=0 to 4 do begin //j:=0 to 2 do

    // Data=0 is mandatory, rest may skiped
    //dec. 20 if j=1 then Continue;
    //dec. 20 if j=2 then Continue;

    Data:=j; //data channel
    //DeviceIOControl(hDriver,IOCTL_GET_OSZI2, @Data, 4,IDataArray[j],$804,nbitreturn, NIL);    // in der WIn32sdk
    DeviceIOControl(hDriver,IOCTL_GET_OSZI2, @Data, 4,@Buffer,sizeof(Buffer),nbitreturn, NIL);    // in der WIn32sdk
    nLongintReturn:=nbitreturn div 4; //  byte ->  nr. of integer values

    if nLongintReturn>=512 then begin  // computer slow ?
      IDataarray[j]^.length:=512; // Oszi2Form can handle just 512 datapoints, so skip Rest
      for i:=0 to 511 do          // copy first 512 datapoints
        IDataarray[j]^.data[i]:=Buffer[i];
      ShiftVal:=0;
    end else begin  // (slow mode) = fast computer, so append new data on old ones
      //if IDataarray[j]^.length+nLongintReturn>512 then  // old + new data fill screen?
      //  for i:= 1 to 512-nLongintReturn do  // yes, so shift old data left
      //    IDataarray[j]^.data[i]:=IDataarray[j]^.data[i-512+IDataarray[j]^.length+nLongintReturn];
      ShiftVal:=nLongintReturn+IDataarray[j]^.length -512;

      if (Lockin.TiggerOn>0)
      and (not Oszi2Form.LongTermData.Enable)
      and IniFile.ReadBool('osziopt','AcqFrame',false)
      then ShiftVal:=0;


      if ShiftVal > 0 then                           // old + new data fill screen?
        for i:= 0 to 511-nLongintReturn do              // yes, so shift old data left
          IDataarray[j]^.data[i]:=IDataarray[j]^.data[i+ShiftVal];

      Data:=IDataarray[j]^.length+nLongintReturn;
      if Data>511 then Data:=512;
      IDataarray[j]^.length:=Data;   // datapoints to draw

      //for i:=0 to pred(nbitreturn) do  // copy new data
      //  IDataarray[j]^.data[Data+1-nbitreturn+i]:=Buffer[i];
      //for i:=1 to nLongintReturn do  // copy new data            // pred(cardinal) is wrong for 0
      //  IDataarray[j]^.data[Data-nLongintReturn+i]:=Buffer[i-1];
      //dec. 20 ShiftVal:= Data-nLongintReturn+1;
      ShiftVal:= Data-nLongintReturn;
      for i:=0 to pred(nLongintReturn) do  // copy new data            // pred(cardinal) is wrong for 0
        IDataarray[j]^.data[ShiftVal+i]:=Buffer[i];

    end;
  end;

  // if Skiped reading  buffer 1&2 so set length here
  IDataarray[1]^.length:=IDataarray[3]^.length; // test
  IDataarray[2]^.length:=IDataarray[3]^.length; // test

  Oszi2Form.ScaleFindMinMaxData;

  if (Idataarray[1]^.length >= 512)
  and (not Oszi2Form.LongTermData.Enable)
  and IniFile.ReadBool('osziopt','AcqFrame',false)
  then begin
    GetOsziDataThread.Run:=false;
  end;

  //dec. 20
  if Oszi2Form.LongTermData.Enable
  and IniFile.ReadBool('osziopt','AcqFrame',false)
  and (StateTrigger=0)
  then
    Oszi2Form.CopyLongTermData(ShiftVal);

  //dec. 20 move Oszi2Form.DataDraw;
end;


procedure TInOutForm.Oszi2Init;

type TOsziInitList = packed record  // Oszi
  IdleCounts : integer;
  Port : array [0..4] of integer; // Jan. 21 3->4
end;

var
  i, ch : integer;
  nbitreturn : Dword; // oszi
  OsziInitList : TOsziInitList;
  succ : longbool; // Jan. 21
begin
//  if TimerOszi.Enabled then begin
//    TimerOszi.Enabled:=false;

    if exch.OsziPortList.TimeBase < 0 then exit; // do nothing
    try
      OsziInitList.IdleCounts:=round(IntFreqenz*exch.OsziPortList.TimeBase);
      if OsziInitList.IdleCounts=0 then OsziInitList.IdleCounts:=1;
//      exch.OsziPortList.TimeBase:= IntFreqenz/OsziInitList^.IdleCounts;
      exch.OsziPortList.TimeBase:= OsziInitList.IdleCounts/IntFreqenz;
    except
      exit;
    end;

  // May 12 here
  if TimerOszi.Enabled then begin
    TimerOszi.Enabled:=false;

    // Port[0] is used for sync and got NO timestamp
    // 3 & 4 will get X & Y  with driver <=8.0.2
    //for i:=1 to 3 do
      //OsziInitList.Port[i]:=OsziPortList.Port[i];

    //dec. 20 driver = 8.0.3 timestamp on Ch 0 / Ch 1..4
    //Jan. 21 time+4channels
    OsziPortList.Port[0] := -1; // timestamp
    OsziPortList.Port[4] :=IniFile.ReadInteger('osziopt','Ch4Port', 0); // Status
    IniFile.WriteInteger('osziopt','Ch4Port', OsziPortList.Port[4]);

    for i:=0 to 4 do begin
      ch :=OsziPortList.Port[i];
      if ch<-32 then ch:=-32;
      if ch>+32 then ch:=+32;
      OsziInitList.Port[i]:=OsziPortList.Port[i];
    end;

    if (LIAModel=2) and (LIAVersion=50) then begin //Jan. 21
      InOutForm.StateTrigger :=LockIn.TiggerOn;
      succ:=DeviceIOControl(hDriver,IOCTL_INIT_OSZI2, @OsziInitList,
          SizeOf(OsziInitList),NIL,0,nbitreturn, NIL);    // in der WIn32sdk
      if not Succ then begin
        // old driver? so dry with less channels
        OsziInitList.Port[2]:=10;
        OsziInitList.Port[3]:=11;
        succ:=DeviceIOControl(hDriver,IOCTL_INIT_OSZI2, @OsziInitList,
            SizeOf(OsziInitList)-4,NIL,0,nbitreturn, NIL);    // in der WIn32sdk
        MessageDlg('Wrong Driver Version!', mtError, [mbOK], 0);
        Oszi2Form.Color:=clRed;    
      end;
    end else
      succ:=DeviceIOControl(hDriver,IOCTL_INIT_OSZI2, @OsziInitList,
            SizeOf(longint)*5, NIL,0,nbitreturn, NIL);    // in der WIn32sdk

    if not Succ then begin // old driver? so dry with less channels
      Oszi2Form.Color:=clRed;
      MessageDlg('Wrong driver version!', mtError, [mbOK], 0);
    end;

    TimerOszi.Enabled:=true;
    for i:=0 to 4 do             // new May 08
      IDataarray[i]^.length:=0; // no Data valid

  end;
end;

procedure TInOutForm.SetOszi2Aktiv;  // and refresh
begin
  if Oszi2Form<>nil then Oszi2Form.ScanButton.Down:=true;

  Oszi2Form.LongTermData.Start:=0; // dec. 20
  Oszi2Form.LongTermData.Stop:=0;  // dec. 20
  Oszi2Form.LongTermData.Virgin:=true; // Jan. 21

  TimerOszi.Enabled:=true;
  Oszi2Init;
  GetOsziDataThread.Run:=true; // dec. 20
  GetOsziDataThread.Resume; // dec. 20
end;

procedure TInOutForm.SetOszi2InAktiv;
begin
  if Oszi2Form<>nil then Oszi2Form.ScanButton.Down:=false;

  TimerOszi.Enabled:=false;
  GetOsziDataThread.Run:=False; // dec. 20
end;

procedure TInOutForm.GetPllFreq;
const
  scale = 2.3283e-3;//2e6*129;
begin
  LockIn.Freq:=Scale*GetChannel32(-2) //  -2 = AngleStep
end;

procedure TInOutForm.PllOnOff (OnOff : Integer);
begin
  LockIn.PllOn:=OnOff;
  SetLockInParameter;
end;

function TInOutForm.ReadI2C (addr: word) : Real;
var x :  single;
    b : packed Array[0..3] of byte absolute x;
    l : longint absolute X;
begin
  if USBLockin then begin
    l := GetChannel32($100+addr);
    Result:=x;
    exit;
  end;

  SetLockInCPort ($40, 0);  // Interrupt off

  I2C.ReadI2C_SEQ(addr*4, 4, b);
  if isNan(x) then Result:=0
  else Result:=x;

  SetLockInCPort (0, $40);// 40=Interrupt on
end;

procedure TInOutForm.CopyIniToReg;
var i, SerNr : integer;
    Scale : real;
    OldCursor : TCursor;
    MyRegistry : TRegistry;
    MyLockinIni : TIniFile;
    S : String;
begin
  OldCursor:=Screen.Cursor;
  Screen.Cursor:=crHourGlass;

  SerNr:=round(ReadI2C(0));
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);
  MyRegistry:=TRegistry.Create;
  MyRegistry.Access:=KEY_ALL_ACCESS;
  MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
  MyRegistry.OpenKey(S, true);

  MyLockinIni:=IniFile;

  for i:=1 to 23 do begin
    //Scale:=I2C.ReadI2C(i); // for Prom
    case i of
    1 : begin
          Scale:=MyLockinIni.ReadFloat ('dnc','Scale0', 1);
          MyRegistry.WriteFloat('DAScale0', Scale);
        end;
    2 : begin  // DA
          Scale:=MyLockinIni.ReadFloat ('dnc','Scale1', 1);
          MyRegistry.WriteFloat('DAScale1', Scale);   // not used!!
        end;
    3 : begin
          Scale:=MyLockinIni.ReadFloat ('dnc','Scale2', 1);
          MyRegistry.WriteFloat('DAScale2', Scale);
        end;
    4 : begin
          Scale:=MyLockinIni.ReadFloat ('dnc','Scale3', 1);
          MyRegistry.WriteFloat('DAScale3', Scale);
        end;
    5 : begin
          Scale:=7.36E-9/MyLockinIni.ReadFloat('HardGain','one',1);
          MyRegistry.WriteFloat('ADScale0', Scale);
        end;
    6 : begin
          Scale:=7.36E-9/MyLockinIni.ReadFloat('HardGain','ten',10);
          MyRegistry.WriteFloat('ADScale1', Scale);
        end;
    7 : begin
          Scale:=7.36E-9/MyLockinIni.ReadFloat('HardGain','hundred',100);
          MyRegistry.WriteFloat('ADScale2', Scale);
        end;

    8 : MyRegistry.WriteFloat('Quarz', 1e7);
    9 : MyRegistry.WriteInteger('SWVersion', 1);
   10 : MyRegistry.WriteInteger('SNr', 240000);

   11 : MyRegistry.WriteFloat('LPDA0', 6e6);
   12 : MyRegistry.WriteFloat('LPDA1', 6e6);
   13 : MyRegistry.WriteFloat('LPDA2', 1e7);
   14 : MyRegistry.WriteFloat('LPDA3', 6e6);

   15 : MyRegistry.WriteFloat('LPAD0', 3.66476E6);
   16 : MyRegistry.WriteFloat('LPAD1', 3.89023E6);
   17 : MyRegistry.WriteFloat('LPAD2', 3.23916E6);

   18 : MyRegistry.WriteFloat('Phi0', 0.000189363);
   19 : MyRegistry.WriteFloat('Phi1', 0.000208668);
   20 : MyRegistry.WriteFloat('Phi2', 0.000207992);
   // USBLockin
   21 : MyRegistry.WriteFloat( 'IntFreq', 39062.5);
   22 : MyRegistry.WriteFloat( 'AUXOutScale0', 1);
   23 : MyRegistry.WriteFloat( 'AUXOutScale1', 1);
   end;

  end; // for ...
  MyRegistry.CloseKey;
 // MyLockinIni.Free;

  Screen.Cursor:=OldCursor;
end;

procedure TInOutForm.CopyPromToReg;
var i, SerNr : integer;
    Scale : real;
    OldCursor : TCursor;
    MyRegistry : TRegistry;
    S : String;
begin
  OldCursor:=Screen.Cursor;
  Screen.Cursor:=crHourGlass;

  SerNr:=round(ReadI2C(0));
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);

  //MyRegistry.Access:=KEY_ALL_ACCESS;
  MyRegistry:=TRegistry.Create;
  MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
  MyRegistry.OpenKey(S, true);


  for i:=1 to 23 do begin
    Scale:=ReadI2C(i);
    case i of
    1 : MyRegistry.WriteFloat('DAScale0', Scale);
    2 : begin  // DA
          //Scale:=StrToFloat(StringGrid1.Cells[2, 1]);
          MyRegistry.WriteFloat('DAScale1', Scale);   // not used!!
        end;
    3 : MyRegistry.WriteFloat('DAScale2', Scale);
    4 : MyRegistry.WriteFloat('DAScale3', Scale);

    5 : MyRegistry.WriteFloat('ADScale0', Scale);
    6 : MyRegistry.WriteFloat('ADScale1', Scale);
    7 : MyRegistry.WriteFloat('ADScale2', Scale);

    8 : MyRegistry.WriteFloat('Quarz', Scale);
    9 : MyRegistry.WriteInteger('SWVersion', round(Scale));
   10 : MyRegistry.WriteInteger('SNr', round(Scale));

   11 : MyRegistry.WriteFloat('LPDA0', Scale);
   12 : MyRegistry.WriteFloat('LPDA1', Scale);
   13 : MyRegistry.WriteFloat('LPDA2', Scale);
   14 : MyRegistry.WriteFloat('LPDA3', Scale);

   15 : MyRegistry.WriteFloat('LPAD0', Scale);
   16 : MyRegistry.WriteFloat('LPAD1', Scale);
   17 : MyRegistry.WriteFloat('LPAD2', Scale);

   18 : MyRegistry.WriteFloat('Phi0', Scale);
   19 : MyRegistry.WriteFloat('Phi1', Scale);
   20 : MyRegistry.WriteFloat('Phi2', Scale);

   21 : MyRegistry.WriteFloat( 'IntFreq', Scale);
   22 : MyRegistry.WriteFloat( 'AUXOutScale0', Scale);
   23 : MyRegistry.WriteFloat( 'AUXOutScale1', Scale);
   end;

  end; // for ...
  MyRegistry.CloseKey;

  Screen.Cursor:=OldCursor;
end;

function TInOutForm.IsPromEqualReg : boolean;
var i, SerNr : integer;
    Scale : real;
    OldCursor : TCursor;
    MyRegistry : TRegistry;
    S : String;
begin
  OldCursor:=Screen.Cursor;
  Screen.Cursor:=crHourGlass;

  Result:=true; // is equal
  try
    SerNr:=round(ReadI2C(0));
    S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);

    //MyRegistry.Access:=KEY_ALL_ACCESS;
    MyRegistry:=TRegistry.Create;
    MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
    MyRegistry.Access:=KEY_READ;
    MyRegistry.OpenKey(S, true);


    for i:=1 to 23 do begin
      case i of
      1 : Scale:=MyRegistry.ReadFloat('DAScale0');
      2 : Scale:=MyRegistry.ReadFloat('DAScale1');   // not used!!
      3 : Scale:=MyRegistry.ReadFloat('DAScale2');
      4 : Scale:=MyRegistry.ReadFloat('DAScale3');

      5 : Scale:=MyRegistry.ReadFloat('ADScale0');
      6 : Scale:=MyRegistry.ReadFloat('ADScale1');
      7 : Scale:=MyRegistry.ReadFloat('ADScale2');

      8 : Scale:=MyRegistry.ReadFloat('Quarz');
      9 : Scale:=MyRegistry.ReadInteger('SWVersion');
     10 : Scale:=MyRegistry.ReadInteger('SNr');

     11 : Scale:=MyRegistry.ReadFloat('LPDA0');
     12 : Scale:=MyRegistry.ReadFloat('LPDA1');
     13 : Scale:=MyRegistry.ReadFloat('LPDA2');
     14 : Scale:=MyRegistry.ReadFloat('LPDA3');

     15 : Scale:=MyRegistry.ReadFloat('LPAD0');
     16 : Scale:=MyRegistry.ReadFloat('LPAD1');
     17 : Scale:=MyRegistry.ReadFloat('LPAD2');

     18 : Scale:=MyRegistry.ReadFloat('Phi0');
     19 : Scale:=MyRegistry.ReadFloat('Phi1');
     20 : Scale:=MyRegistry.ReadFloat('Phi2');

     21 : Scale:=MyRegistry.ReadFloat( 'IntFreq');
     22 : Scale:=MyRegistry.ReadFloat( 'AUXOutScale0');
     23 : Scale:=MyRegistry.ReadFloat( 'AUXOutScale1');
     end;

     if Scale<>ReadI2C(i) then result:=false; // not equal
    end; // for ...
    MyRegistry.CloseKey;
  Except
    Result:=false; // error so not equal
  end;

  Screen.Cursor:=OldCursor;
end;


procedure TInOutForm.FillPopup;
var NewItem : TMenuItem;
    I : integer;

  procedure AddItem(s : String);
  begin
    NewItem := TMenuItem.Create(Self);
    NewItem.Caption := S;
    NewItem.Tag:=MainForm.PopupMenu2.Items.Count;
    NewItem.OnClick:=MainForm.Display1Click;
    MainForm.PopupMenu2.Items.Add(NewItem);
  end;
begin
  for i:=pred(MainForm.PopupMenu2.Items.Count) downto 0 do begin
    MainForm.PopupMenu2.Items[i].Free;
  end;

  AddItem('10 V');
  AddItem('5 V');
  AddItem('2 V');
  AddItem('1 V');
  AddItem('500 mV');
  AddItem('200 mV');
  AddItem('100 mV');
  AddItem('50 mV');
  AddItem('20 mV');
  AddItem('10 mV');
  AddItem('5 mV');
  AddItem('2 mV');
  AddItem('1 mV');

  AddItem('500 µV');
  AddItem('200 µV');
  AddItem('100 µV');
  AddItem('50 µV');
  AddItem('20 µV');
  AddItem('10 µV');
  AddItem('5 µV');
  AddItem('2 µV');
  AddItem('1 µV');

  AddItem('500 nV');
  AddItem('200 nV');
  AddItem('100 nV');
  AddItem('50 nV');
  AddItem('20 nV');
  AddItem('10 nV');
end;

procedure TInOutForm.SetAUX (Channel : integer);// AUX Channel
var BaseAddr : integer;
    Shift : integer;
    Scale : real;
    p1, p2, q0, q1, q2 : integer;
    LockinChannel : integer;
    MaxRange : real;
begin
  if not USBLockin then exit;

  if PidForm<>nil then
    PidForm.InvalidAllInputs; // May 18

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;

  LockinChannel := MainForm.Display[Channel].Channel;
  MaxRange:=MainForm.Display[Channel].MaxRange;

  // Source 0=AD 10=X, 11=Y, 12=R, 13=Phi
  SetChannel32(BaseAddr+0, LockinChannel);
  //SetChannel32(BaseAddr+0, 0);
  // Offset
  SetChannel32(BaseAddr+8, dword(-000000000));

  //Out Max
  SetChannel32(BaseAddr+7, dword(-1073740000) shr 1);

  // Gain
  if MaxRange=0 then exit; // avoid div 0

  Scale:=1/MaxRange*HardGain*(1 shl 30); //  // default x & Y
  if LockinChannel=12 then // R
    Scale:=1/MaxRange*HardGain*(1 shl 30)/1.646760258*2 ;
  if LockinChannel=13 then // Phi
    Scale:=180/MaxRange; // April 18 1;

  try
    if Channel=0 then
      Scale:=Scale * IORegistry.ReadFloat('AUXOutScale0');
    if Channel=1 then
      Scale:=Scale * IORegistry.ReadFloat('AUXOutScale1');
  except
    MessageDlg('Failed  to get Scale Factor for AuxOut.', mtInformation, [mbOk], 0);
  end;

  Shift:=0;
  while Scale > 2 do begin
    Scale:= Scale/4;
    inc(Shift);
   // if Shift>6 then break;
  end;

  Shift := Shift or (1 shl 18); //bit 18 = 1
  SetChannel32(BaseAddr+1, Shift );//Shift   8^X    x<=6

  Scale:=Scale*(1 shl 30);
  if Scale> 2147.48e6 then Scale:= 2147.48e6;
  if Scale<-2147.48e6 then Scale:=-2147.48e6;


  // e0:=(in - offset)* 2^Shift
  //u0:=e0*q0 + e1*q1 + e2*q2
  //   +u1*p1 + u2*p2
  // e2:=e1
  // e1:=e0
  // u2:=u1
  // u1:=u0

  q0:=round(Scale);
  q1:=0;
  q2:=0;
  p1:=0;
  p2:=0;

  SetChannel32(BaseAddr+2, q0);
  SetChannel32(BaseAddr+3, q1);
  SetChannel32(BaseAddr+4, q2);
  SetChannel32(BaseAddr+5, -p1);
  SetChannel32(BaseAddr+6, -p2);
end;

procedure TInOutForm.FormDestroy(Sender: TObject);
begin
  SetLockInCPort ($40, 0);// device almost off, Interrup off
  CloseHandle(hDriver);
end;

procedure TInOutForm.ReConnect(DevName : String);
var ErrCode : Cardinal;
begin
  //May 18  Interrup off
  //SetLockInCPort ($40, 0);
  //MainForm.Timer1.Enabled:=false;
  //TimerOszi.Enabled:=false;
  CloseHandle(hDriver);
  //hDriver:=0;

  ErrCode:=StartDevice(DevName);
  if ErrCode=No_Error then begin
    LoadCalibration(); //switch IRQ on
    TimerOszi.Enabled:=true;
    MainForm.Timer1.Enabled:=true;
    AboutBox.GetVersionInfo;
  end else begin
    if ErrCode=Error_Access_Denied then
      MessageDlg('Lockin already connected!', mtError, [mbOk], 0)
    else
      MessageDlg('Can`t Start device!', mtError, [mbOk], 0);
  end;
end;

///////////////////////////////////////////////////////
procedure TInOutForm.SetMyDsp (DSPData : TDSPBuffer);
var
  nbitreturn : dword;
  Buffer : TDSPBuffer;
  i : integer;
  succ : longbool;
begin
  // this way is too slow! so create new IOCTl
  //for i:=0 to 15 do
  //  SetChannel32(DSPData.Addr+i, cardinal(DSPData.Data[i]));

  // Stack-> Memory
  Buffer.Addr:=DSPData.Addr;
  for i:=0 to 15 do
    Buffer.Data[i]:=DSPData.Data[i];

  succ:=DeviceIOControl(hDriver,IOCTL_SET_MyDSP, @Buffer, sizeof(Buffer),
        nil,0,nbitreturn, NIL);    // in der WIn32sdk
  if not succ  then beep;
end;

///////////////////////////////////////////////////////
// Dec. 20
procedure TInOutForm.UpdateScaleFactors; // dec. 20
var
  MyIOPort, i : integer;
  AnaFreq : real;
  SCalef, ScaleNf : real;
begin
  // 1st order liw pass
  AnaFreq:=Lockin.Freq*Lockin.Harm; // freq of interest
  ScaleNF:=HardGain;
  if ADCornerFreq>0 then
    ScaleNF:=HardGain * sqrt(1+sqr(AnaFreq/ADCornerFreq));
  // 2nd set
  AnaFreq:=Lockin.Freq; // freq of interest
  ScaleF:=HardGain;
  if ADCornerFreq>0 then
    ScaleF:=HardGain * sqrt(1+sqr(AnaFreq/ADCornerFreq));

  for i:=0 to maxCountWindow do begin
    MyIOPort:=IOScale[i].IOPort;
    if MyIOPort=-3 then //ADC In
      IOScale[i].Scale := HardGain*0.3541;
    if (MyIOPort=-4) // x and y
    or (MyIOPort=-5) // @ harmonic * f
    then
      IOScale[i].Scale := Scalef;
    if (MyIOPort=-6) then // R
      IOScale[i].Scale := Scalef / 1.64676;

    // Phi scale is const.
    if (MyIOPort=-8) // x1 and y1
    or (MyIOPort=-9) // @ f
    then IOScale[i].Scale := ScaleNf;
    if (MyIOPort=-10) then // R1
      IOScale[i].Scale := ScaleNf / 1.64676;;

  end;
end;


// dec. 20
procedure TGetOsziDataThread.Execute;
begin
  if Terminated then exit;
  while not Terminated do begin // Feb. 06

    inoutform.GetOsziDataFromDriver(); // dec. 20
    if (not Oszi2Form.LongTermData.Enable) and (Lockin.TiggerOn=0) then
      sleep(10); //Arg in ms  win7/32 minimum timeslice is 15ms

   if not Run then begin
      Synchronize(InOutForm.SetOszi2InAktiv);
      Synchronize(Oszi2Form.DataDraw);
      Suspend;
    end;
  end;
end;

end.
