library Lockin;

{ Important note about DLL memory management: ShareMem must be the
  first unit in your library's USES clause AND your project's (select
  Project-View Source) USES clause if your DLL exports any procedures or
  functions that pass strings as parameters or function results. This
  applies to all strings passed to and from your DLL--even those that
  are nested in records and classes. ShareMem is the interface unit to
  the BORLNDMM.DLL shared memory manager, which must be deployed along
  with your DLL. To avoid using BORLNDMM.DLL, pass string information
  using PChar or ShortString parameters. }


// Copyright (C) 2007 .. 09 .. 12 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt

// arc tan 2
// LockIn.ini has to be in c:/windows directory
// if it is not there, there will we just a short message! Please take this serious.

// function with arguments tries to echo this arguments if the arguments are in a usefull range,
// otherwise not. This is a way to check that everything is OK

// PLL_ON  ON=1  Off=0

// adc scale
// the exported functions just are a sub-set of all functions

// in 1.06 SetLockInFreq returns pll freq if pll is on
// in 1.0.7.3 in SetLockInHardGain call to SetAUX(0 
uses
  SysUtils,
  Classes,
  Dialogs,
  Types,
  IniFiles,
  Windows,
  WinSvc,
  Math,
  Inout in 'Inout.pas',
  DevPath in 'DevPath.pas',
  I2C in 'I2C.pas';

{$R *.res}

// June 12
const
  maxDataPoints = 1024;

type TDArray = array[0..pred(maxDataPoints)] of Double;
type PDArray = ^TDArray;

var
    //save for later use
    HarmonicIntern : integer = 1;
    PllOnIntern : integer;
    FreqIntern : real;
    PhaseIntern : real;
    TimeIntern   : integer = 5; // 10ms
    RollOffIntern : integer = 1; // 12db/Oct
    HardGain : real; // scaling factors for gain 1, 10 & 100
    DACornerFreq : real;
    ADCornerFreq : real;
    PhiScale : real;
    SyncIntern: Integer = 1;
    gT0, gTI, gTD, gKP, gTf: Real;

    // old values for reference
    oldHarmonic: Integer = -1;
    oldPllOn: Integer = -1;
    oldFreq: Real = -1;
    oldAmpl: Real = -1;
    oldTimeConst: Integer = -1;
    oldRollOff: Integer = -1;
    oldGain: Integer = -1;
    oldAc: Integer = -1;
    oldSync: Integer = -1;
    oldChannelAUX0: Integer = -1;
    oldChannelAUX1: Integer = -1;
    oldMaxRangeAUX0: Real = 0;
    oldMaxRangeAUX1: Real = 0;

    InfoString : ShortString;

///////////////////////////////////////////////////////////////////////////
//not exported functions

procedure SetLockInHarmPhase (var Harmonic : integer; var PllOn : integer; var Phase : real);
var
  IntPhase : integer;
  HarmPhase : integer;
  nbitreturn : dword;
  Offset, AnaFreq : Real;
  PllLoc : integer;
begin
  if Harmonic<1 then Harmonic:=1;
  if Harmonic>15 then Harmonic:=15;

  PllLoc:=0; // PLL=off default
  if PllOn=1 then PllLoc:=3; // PLL=on Ref=high
  if PllOn=2 then PllLoc:=1; // PLL=on Ref=Low
  if not USBLockin then
    PllLoc:= PllLoc and 1;

  PllLoc:= PllLoc * 65536;

  if Phase<-10000 then Phase:=0;
  if Phase> 10000 then Phase:=0;

  AnaFreq:=FreqIntern*Harmonic; // freq of interest
  Offset:=AnaFreq*PhiScale; // FPGA +AD delay
  if ADCornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/ADCornerFreq);// AD lowpass
  if DACornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/DACornerFreq);// DA lowpass
  IntPhase:= round((Phase+Offset)/360*8192);

  if IntPhase<$0 then IntPhase:=IntPhase+$2000;
  if IntPhase<$0 then IntPhase:=0;
  IntPhase:=IntPhase and $1fff;

  // HarmPhase:=(Harmonic shl 28) + PLLOn + IntPhase;
  //HarmPhase:=(Harmonic shl 28) + (PLLOn shl 16) + IntPhase; // Ver. 1.05
  HarmPhase:=(Harmonic shl 28) or PLLLoc or IntPhase;

  DeviceIOControl(hDriver,IOCTL_SET_HARM_PHASE, @HarmPhase, 4 ,NIL,0 ,nbitreturn, NIL);
end;

procedure SetLockInCPort (dataand, dataor : dword);
var nBitreturn :dword;
begin
  cport:=(cport and (not dataand)) or dataor;
  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
end;

procedure SetCaptureFreq ( Freq : real);
var Theta : integer;
    Quarz : real;
begin
  Quarz:=IORegistry.ReadFloat('Quarz');
  if Freq>25000 then Freq:=25000;  // can be changed
  if Freq<25 then Freq:=25;        // can be changed
  Theta:=round(65536.0/quarz*65536.0*freq);
  SetChannel32(3, Theta);    // Capture Generator
end;

procedure SetLockInFilter(var Time, RollOff, Sync : integer);
var nbitreturn : dword;
    Filter : tFilterCoeff;
    Tau: Real;
    Freq : real;
begin
  if RollOff=3 then begin // Sync?
    if not USBLockin then exit;
    if (Sync<1) then exit;
    if (Sync>255) then exit;
    SyncOn:=true;
    SetChannel32(16, Sync);
    SetCaptureFreq(FreqIntern/Sync);

    exit;
  end;
  if USBLockin then begin // Switch Off default
    if Time =0 then
      SetChannel32(16, $10000)// high speed prefilter  M=1
    else if Time >= 9  then
      SetChannel32(16, $1000000) // @>=10ms 39kHz
    else begin       // default filter sampling frequency 624 kHz
      SetChannel32(16, 0); // in case sync was on
    end;

    SyncOn:=false;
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

  Tau :=TauArr[Time];
  if USBLockin then begin
    if Tau>0 then Freq:=1/Tau else Freq:=100; // capture Frequency 1 Value per Tau
    SetCaptureFreq (Freq);
  end;

  DeviceIOControl(hDriver,IOCTL_SET_FILTER, @Filter, sizeof(TFilterCoeff) ,NIL,0 ,nbitreturn, NIL);
end;

procedure SetAUX (Channel, DispChannel: integer; MaxRange: Real);// AUX Channel
var
  BaseAddr : integer;
  Shift, Offset : integer;
  Scale : real;
  p1, p2, q0, q1, q2 : integer;
begin
  if not USBLockin then exit;

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;

  // Source 10=X, 11=Y, 12=R, 13=Phi
  SetChannel32(BaseAddr+0, DispChannel);
  // Offset
  Offset:=0;
  if DispChannel=1 then begin
    Offset:=round(MaxRange/10*(1 shl 30));
    MaxRange:=1; // take care for div 0
  end;
  SetChannel32(BaseAddr+8, dword(-Offset));
  //Out Max
  SetChannel32(BaseAddr+7, dword(-1073740000) shr 1);

  // Gain
  Scale:=1; // default
  try
    if DispChannel=1 then Scale:=1;// just Offset, no Scale
    if (DispChannel=10) or (DispChannel=11) then // X & Y
      if (MaxRange<>0) then
        Scale:=1/MaxRange*HardGain*(1 shl 30); //  // x & Y
    if DispChannel=12 then // R
      if (MaxRange<>0) then
        Scale:=1/MaxRange*HardGain*(1 shl 30)/1.646760258*2 ;
    if DispChannel=13 then Scale:=1; //Phi
  except
    MessageDlg('Math Errorin Scaleing for AuxOut.', mtInformation, [mbOk], 0);
  end;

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
    Scale := Scale/4;
    inc(Shift);
   // if Shift>6 then break;
  end;

  Shift := Shift or (1 shl 18); // subtract 1 from Shift each time
  SetChannel32(BaseAddr+1, Shift );//Shift   8^X    x<=6

  Scale:=Scale*(1 shl 30);
  if Scale> 2147.483e6 then Scale:= 2147.483e6;
  if Scale<-2147.483e6 then Scale:=-2147.483e6;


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

procedure SetPID (Channel, DispChannel: integer); export; cdecl;
var
  BaseAddr : integer;
  Shift : integer;
  p1, p2, q0, q1, q2 : integer;
  nenner, kpMalTs, tfDivt0, kPt0DivtI, kPt0Div2tI: Real;
begin
  if not USBLockin then exit;

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;

  // Source 10=X, 11=Y, 12=R, 13=Phi
  SetChannel32(BaseAddr+0, DispChannel);
  // Offset
  SetChannel32(BaseAddr+8, dword(-000000000));
  //Out Max
  SetChannel32(BaseAddr+7, dword(-1070000000) shr 1);

  Shift:=3;
  SetChannel32(BaseAddr+1, Shift );//Shift   8^X    x<=6
       

  if (gT0=0) or (gTI=0) then exit; // avoid div 0

  // calculate parameter
  tfDivt0 := gTf / gT0;
  nenner := 2 * tfDivt0 + 1;
  kpMalTs := 2 * gKP * (gTf + gTD) / gT0;
  kPt0DivtI := gKP * gT0 / gTI;
  kPt0Div2tI := kPt0DivtI / 2;

  // p1 and p2
  p1 := round((-4 * tfDivt0) /
        nenner * 512);

  p2 := round((2 * tfDivt0 - 1) /
        nenner * 512);

  // q0, q1, q2
  q0 := round((gKP + kpMalTs + kPt0Div2tI * nenner) /
        nenner * 512);

  q1 := round((kPt0Div2tI - 2 * kpMalTs) /
        nenner * 512);

  q2 := round((tfDivt0 * (2 * gKP - kPt0DivtI) + 2 * gKP * gTD / gT0 + kPt0Div2tI - gKP) /
        nenner * 512);

  SetChannel32(BaseAddr+2, q0);
  SetChannel32(BaseAddr+3, q1);
  SetChannel32(BaseAddr+4, q2);
  SetChannel32(BaseAddr+5, -p1);
  SetChannel32(BaseAddr+6, -p2);
end;

///////////////////////////////////////////////////////////////////
// exported functions

function SetLockInPhase (Phase : double) : double; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  PhaseIntern:=Phase;
  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  Result := PhaseIntern;
end;

function SetLockInHarm  (Harmonic : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if Harmonic = oldHarmonic then begin
    Result := Harmonic;
    exit;
  end else
    oldHarmonic := Harmonic;

  HarmonicIntern:=Harmonic;
  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  Result:=HarmonicIntern;
end;

function SetLockInPllOn (PllOn : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if PllOn = oldPllOn then begin
    Result := PllOn;
    exit;
  end else
    oldPllOn := PllOn;

  PllOnIntern:=PllOn;
  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  Result:=PllOnIntern;

  if PllOn=0 then  // Pll off so set Freq next time
    oldFreq:=-1;

end;

function SetLockInFreq (freq : double) : double; export; cdecl;
var deltaphase : dword;
    nbitreturn : dword;
    Quarz : real;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if PllOnIntern=0 then begin // pll off
    if freq = oldFreq then begin
      Result := freq;
      exit;
    end else
      oldFreq := freq;

    if Freq<0   then Freq:=0;
    if Freq>2e6 then Freq:=2E6;
    Quarz:=IORegistry.ReadFloat('Quarz');
    deltaphase:=round(65536.0*65536.0/quarz*freq);
    DeviceIOControl(hDriver,IOCTL_SET_OSZI, @deltaphase, 4 ,NIL,0 ,nbitreturn, NIL);
    Result:=quarz*deltaphase/65536.0/65536.0;

    FreqIntern:=Freq;
    SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  end else    // new 1.06
    Result := GetPllFreq;
end;

procedure SetLockInAmpl_June  (Ampl : double); export; cdecl;
var IntAmpl : integer;
    nbitreturn : Dword;
    Scale : real;
    Corr : real;
    Mask : longint;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    exit;
  end;


  if Ampl = oldAmpl then begin
    exit;
  end else
    oldAmpl := Ampl;

  // June 12
  Mask:=$7ff;  // Default for LIA24
  if UsbLockin then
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
    //LockIn.Amplitude:=IntAmpl/(Scale * Corr);
  end;

  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
  DeviceIOControl(hDriver,IOCTL_SET_REF_AMPL, @IntAmpl, 4 ,NIL,0 ,nbitreturn, NIL);

  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
end;

function SetLockInTimeConst (TimeConst : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if TimeConst = oldTimeConst then begin
    Result := TimeConst;
    exit;
  end else
    oldTimeConst := TimeConst;

  TimeIntern:=TimeConst;
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);  // Sync not used
  Result:=TimeIntern;
end;

function SetLockInRollOff (RollOff : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if RollOff = oldRollOff then begin
    Result := RollOff;
    exit;
  end else
    oldRollOff := RollOff;

  RollOffIntern:=RollOff;
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);
  Result:=RollOffIntern;
end;

function  GetLockInChannel (Channel : integer) : double;  export; cdecl;
//   AD Channel 0..7
//   LockIn
//      AD, slowAD    = 8, 9
//      X, Y, R, Phi  = 11..14

//   Name    IOPort  Text Channel
//   ADC11    10      X     10
//      12    11      Y     11
//      13    12      R     12
//      14    13      Phi   13
var nbitreturn : dword;
    Ch : integer;
    Data : array[0..1] of integer;
    Value : double;
    AnaFreq, Scale : real;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if Channel<0 then Channel:=0;
  if Channel>5 then Channel:=5;

  case Channel of
  0..3 : Ch:=0;
  4, 5 : Ch:=Channel+4;
  else
    Ch:=0;
  end;

  Value:=0;// default

  DeviceIOControl(hDriver,IOCTL_GET_Channel, @Ch, 4,
        @Data,8,nbitreturn, NIL);    // in der WIn32sdk

  if channel=0 then    Value:=Data[1] * HardGain; //x
  if channel=1 then    Value:=Data[0] * HardGain; //y
  if channel=2 then    Value:=sqrt( 1.0*Data[0]*Data[0]+ 1.0*Data[1]*Data[1] )
                         * HardGain;              // R
  if channel=3 then begin
    if Data[1]=0 then inc(Data[1]);
    Value:=arctan2( Data[0], Data[1] )*57.3;      //*360/2/Pi
  end;

  if (Channel>=0) and (Channel<=2) then begin // X, Y & R
    AnaFreq:=FreqIntern*HarmonicIntern; // freq of interest
    if ADCornerFreq>0 then
      Scale:=sqrt(1+sqr(AnaFreq/ADCornerFreq))
    else Scale:=1;
    Value:=Value*Scale;
  end;

  Result:=Value;
end;

function  SetLockInHardGain (Gain : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if Gain = oldGain then begin
    Result := Gain;
    exit;
  end else
    oldGain := Gain;

  case Gain of
  1   : begin
          Result:=1;
          HardGain:=IORegistry.ReadFloat('ADScale0');
          SetLockInCPort (14, 14);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD0');
          PhiScale:=IORegistry.ReadFloat('Phi0');
        end;
  10, 2  : begin
          Result:=10;
          HardGain:=IORegistry.ReadFloat('ADScale1');
          SetLockInCPort (14, 12);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD1');
          PhiScale:=IORegistry.ReadFloat('Phi1');
        end;
  100, 3 : begin
          Result:=100;
          HardGain:=IORegistry.ReadFloat('ADScale2');
          SetLockInCPort (14, 8);
          ADCornerFreq:=IORegistry.ReadFloat('LPAD2');
          PhiScale:=IORegistry.ReadFloat('Phi2');
        end;
  else // default HardGain =1
    Result:=1;
    HardGain:=IORegistry.ReadFloat('ADScale0');
    SetLockInCPort (14, 14);
    ADCornerFreq:=IORegistry.ReadFloat('LPAD0');
    PhiScale:=IORegistry.ReadFloat('Phi0');
    MessageDlg('Gain does not exist!', mtInformation,  [mbOk], 0);
  end;

  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);

  //Nov. 13   1.0.7.3
  if oldChannelAUX0>=0 then
    SetAUX(0, oldChannelAUX0, oldMaxRangeAUX0);
  if oldChannelAUX1>=0 then
    SetAUX(1, oldChannelAUX1, oldMaxRangeAUX1);


end;

function GetLockInStatus : longint; export; cdecl;
var Status : longint;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=-1;
    exit;
  end;

  InOut.GetStatusLockIn(Status);
  Result := Status;
end;

function  SetLockInCoupling  (Ac : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;


  if Ac = oldAc then begin
    Result := Ac;
    exit;
  end else
    oldAc := Ac;

  ac := ac and 1; // 1 = ac , 0 = dc
  InOut.SetLockInCPort(128, 128 * ac);
  Result :=ac;
end;

function Test : integer;
begin
  Result := 1;
end;

function Test2 (Zahl: integer) : integer; //  export; cdecl;
begin
  Result := Zahl+2;
end;

// June 12
procedure FillDataArrays (pLength: PInteger; XData, YData, RData, PhiData: PDArray); export; cdecl;
var
  i: integer;
  nbitreturn, lLength: Dword; // oszi
  Data: longint;
  Buffer: array[0..1023] of integer;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    exit;
  end;

  // Port 3 & 4 get X and Y

  Data := 0;
  DeviceIOControl(hDriver, IOCTL_GET_OSZI2, @Data, 4,@Buffer,sizeof(Buffer),nbitreturn, NIL);    // in der WIn32sdk
  lLength := nbitreturn div 4; //  byte ->  nr. of integer values

  
  if lLength > 0 then begin
    // get Y-Data
    Data := 3;
    DeviceIOControl(hDriver,IOCTL_GET_OSZI2, @Data, 4,@Buffer,sizeof(Buffer),nbitreturn, NIL);    // in der WIn32sdk

    // fill Array with new points
    if lLength <= maxDataPoints then
      for i := 0 to pred(lLength) do   // copy all aquired datapoints
        YData^[i] := Buffer[i] * HardGain
    else
      for i := 0 to pred(maxDataPoints) do
        YData^[i] := Buffer[i] * HardGain;


    // get X-Data
    Data := 4;
    DeviceIOControl(hDriver,IOCTL_GET_OSZI2, @Data, 4,@Buffer,sizeof(Buffer),nbitreturn, NIL);    // in der WIn32sdk

    // fill Array with new points
    if lLength <= maxDataPoints then
      for i := 0 to pred(lLength) do   // copy all aquired datapoints
        XData^[i] := Buffer[i] * HardGain
    else
      for i := 0 to pred(maxDataPoints) do
        XData^[i] := Buffer[i] * HardGain;


    // get R-Data
    for i := 0 to pred(lLength) do
      RData^[i] := sqrt(sqr(YData^[i]) + sqr(XData^[i]));


    // get Phi-Data
    for i := 0 to pred(lLength) do
      PhiData^[i] := arctan2(YData^[i] , XData^[i]) * 57.2957795;  //*360/2/Pi;
  end;

  pLength^ := lLength;
end;

// June 12
// TimeBase in is requested time between two data points in sec.
// TimeBase out is used time between two data points in sec.
function SetLockInTimeBase(TimeBase: Double): double; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  Result := OsziInit(timeBase);
end;

// June 12
function IsLockInUSB: Longint; export; cdecl;  // 1 = USBLockin, 0 = Lockin
begin
  if USBLockin then
    Result := 1
  else
    Result := 0;
end;

// June 12
function SetLockInSync(Sync: Longint): Longint; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if oldSync = Sync then begin
    Result := Sync;
    exit;
  end else
    oldSync := Sync;

  SyncIntern := Sync;
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);
  Result := SyncIntern;
end;
                     // 0 or 1
procedure SetLockInAUX(Channel, Input: Longint; MaxRange : Double); export; cdecl;
begin
  if not USBLockin then exit;

  if Channel=0 then begin
    if (OldChannelAUX0 <> Input) or (OldMaxRangeAUX0 <> MaxRange) then begin
      if Input<0 Then exit;
      if Input>15 Then exit;
      SetAUX(0, Input, MaxRange);
      oldChannelAUX0 := Input;
      oldMaxRangeAUX0 := MaxRange;
    end;
  end;

  if Channel=1 then begin
    if (oldChannelAUX1 <> Input) or (OldMaxRangeAUX1 <> MaxRange) then begin
      if Input<0 Then exit;
      if Input>15 Then exit;
      SetAUX(1, Input, MaxRange);
      OldChannelAUX1 := Input;
      OldMaxRangeAUX1 := MaxRange;
    end;
  end;
end;

procedure SetLockInPID (Channel0, Channel1: LongInt; t0, tD, tI, kP: Double); export; cdecl;
var
  ch: Integer;
begin
  if not USBLockin then exit;

  if (Channel0 = oldChannelAUX0) and (Channel1 = oldChannelAUX1) and
     (t0 = gT0) and (tD = gTD) and (tI = gTI) and (kP = gKP) then
    exit;

  gT0 := t0;
  gTD := tD;
  gTI := tI;
  gKP := kP;
  gTf := gTD / 10;  // alpha = 10

  case Channel0 of
    0: ch:=10;
    1: ch:=11;
    2: ch:=12;
    3: ch:=13;
  else
    ch:=12;
  end;
  SetPID(0, ch);

  case Channel1 of
    0: ch:=10;
    1: ch:=11;
    2: ch:=12;
    3: ch:=13;
  else
    ch:=12;
  end;
  SetPID(1, ch);
end;

function GetVersion : PAnsiChar; export; cdecl;
var len : Cardinal;
    NotUsed : Cardinal;
    s : String;
    Handle : Cardinal;
    WBuffer : array of WideChar;
    Index : integer;
    CBuffer : array [0..1023] of Char;
    HWVersion  : String;
    //ExeVersion : String;
    SysVersion : String;
begin
  Result:=PAnsiChar(''); //  default
  {
  // exe Version
  S:=ParamStr(0);
  len:=GetFileVersionInfoSize(PChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PChar(S), Handle, Len, Buffer) then begin
    Index:=Pos('FileVersion', WideString(Buffer));
    if Index>0 then begin
      S := copy(WideString(Buffer), Index+13, 10);
      ExeVersion := 'exe: '+S;
    end;
  end;
  }

  HWVersion:='HW SerNr. :' + IntToStr(InOut.SerNr);

  // sys Version
  len:=GetWindowsDirectory(@CBuffer, 1024);
  if len=0 then begin
    exit;
  end;
  S:=String(CBuffer);
  if S[length(S)]='\' then
    S:=S+'system32\drivers\usblockin.sys'+#0
  else
    S:=S+'\system32\drivers\usblockin.sys'+#0;
  len:=GetFileVersionInfoSize(PAnsiChar(S) , NotUsed);
  setlength(WBuffer, len);
  Handle:=0;   // This parameter is ignored.
  if GetFileVersionInfo(PAnsiChar(S), Handle, Len, WBuffer) then begin
    Index:=Pos('FileVersion', WideString(WBuffer));
    if Index>0 then begin
      S := copy(WideString(WBuffer), Index+13, 10);
      Index:=Pos(' ', S);
      if Index>1 then S:=copy(S, 1, Index-1);
      SysVersion := 'sys: '+S;
    end;
  end;

  //S:=SysVersion + #$d+#$a+ EXEVersion;
  S:=HWVersion + #$d+#$a+ SysVersion + #$d+#$a+ 'dll: 1.0.6.3'+#0;
  InfoString:=S;
  Result:=@InfoString[1];
end;

function SetUsedDevice (FullName: PAnsiChar) : longbool; export; cdecl;
begin
  Result:=InOut.ReConnect(FullName);

  // old values for reference
  // each function call with !new! parameter does something
  oldHarmonic := -1;
  oldPllOn:= -1;
  oldFreq:= -1;
  oldAmpl:= -1;
  oldTimeConst:= -1;
  oldRollOff:= -1;
  oldGain:= -1;
  oldAc:= -1;
  oldSync:= -1;
  oldChannelAUX0:= -1;
  oldChannelAUX1:= -1;
  oldMaxRangeAUX0:= 0;
  oldMaxRangeAUX1:= 0;
end;

////////////////////////////////////////////////////////////////////////////////

exports SetLockInFreq            name '_SetLockInFreq',
        SetLockInAmpl_June       name '_SetLockInAmpl',
        SetLockInPhase           name '_SetLockInPhase',
        SetLockInHarm            name '_SetLockInHarm',
        SetLockInPllOn           name '_SetLockInPllOn',
        SetLockInTimeConst       name '_SetLockInTimeConst',
        SetLockInRollOff         name '_SetLockInRollOff',
        GetLockInChannel         name '_GetLockInChannel',
        GetLockInStatus          name '_GetLockInStatus',
        SetLockInHardGain        name '_SetLockInHardGain',
        SetLockInCoupling        name '_SetLockInCoupling',
        FillDataArrays           name '_FillDataArrays',     // June 12
        SetLockInTimeBase        name '_SetLockInTimeBase',  // June 12
        IsLockInUSB              name '_IsUSBLockin',        // June 12
        SetLockInSync            name '_SetLockInSync',      // June 12
        SetLockInAUX             name '_SetLockInAUX',       // June 12
        SetLockInPID             name '_SetLockInPID',       // June 12
        GetVersion               name '_GetVersion',         // August 12
        SetUsedDevice            name '_SetUsedDevice';      // August 12

begin
  DecimalSeparator:='.'; // english matrix

  InOut.Init;
  if hDriver=INVALID_HANDLE_VALUE then // Aug. 13
    exit;

  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);

end.
