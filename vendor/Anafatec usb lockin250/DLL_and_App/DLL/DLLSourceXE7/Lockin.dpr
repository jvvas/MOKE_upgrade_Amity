{ $define scilab}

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
// 1.0.8.0 Init HardGain was missing DevPath now for PCI-Lockin as well May 18
// SetLockInHarmPhase gives used Phase back
// SetLockInAmpl gives Ampl back
// add SetUsedDevicePerIndex
// more warnings / error messages
// 1.0.8.1 // Oct. 19
// 1.0.8.2 // Jan. 20 add procedure DllMain (Reason : DWord); to terminate dll
// 1.0.8.3 // June 22 remove 'no device found' in DevPath
           // add similar in StsrtDevice
// 1.0.8.4 // Jan. 24 SetUsedDevicePerIndex for PCI cards
// 1.0.8.5 Aug. 24 SetFilter ANU50 model 2

uses
  SysUtils,
  Classes,
  VCL.Dialogs,
  Types,
  IniFiles,
  Windows,
  WinSvc,
  System.UITypes, // Jan. 18
  Math,
  Inout in 'Inout.pas',
  DevPath in 'DevPath.pas';

{$R *.res}

// June 12
const
  maxDataPoints = 1024;

type TDArray = array[0..pred(maxDataPoints)] of Double;
type PDArray = ^TDArray;
type TD_4_1024_Array =array[0..pred(maxDataPoints), 0..3] of Double;
type PD_4_1024_Array = ^TD_4_1024_Array;

type     // for ScuLab
  tpDouble = ^double;
  tpInteger = ^integer;
  tplongint = ^longint;
  tpbool    = ^boolean;
  tpArray = ^TDArray;


var
    //save for later use
    HarmonicIntern : integer = 1;
    PllOnIntern : integer =0;
    FreqIntern : real;
    PhaseIntern : real =0;
    TimeIntern   : integer = 5; // 10ms
    RollOffIntern : integer = 1; // 12db/Oct
    DACornerFreq : real;
    ADCornerFreq : real;
    PhiScale : real;
    SyncIntern: Integer = 1;

    // old values for reference
    oldHarmonic: Integer = -1;
    oldPllOn: Integer = -1;
    oldFreq: Real = -1;
    oldAmpl: Real = -1;
    oldTimeConst: Integer = -1;
    oldRollOff: Integer = -1;
    oldGain: Integer = -1;
    oldAc: Integer = -1;
    oldInputMode : integer = 0; // Oct. 19 default Input mode A
    oldSync: Integer = -1;
    oldChannelAUX0: Integer = -1;
    oldChannelAUX1: Integer = -1;
    oldMaxRangeAUX0: Real = 0;
    oldMaxRangeAUX1: Real = 0;

    //Jun. 18InfoString : RawByteString;//szring Jun 18
    //May 18
    oldInputAUX1 : integer = -1; // -1 never set
    oldOffsetlAUX1, oldKpAUX1, oldTIAUX1, oldTDAUX1 : real;
    oldInputAUX2 : integer = -1; // -1 never set
    oldOffsetlAUX2, oldKpAUX2, oldTIAUX2, oldTDAUX2 : real;



///////////////////////////////////////////////////////////////////////////
//not exported functions

procedure SetLockInHarmPhase (var Harmonic : integer; var PllOn : integer; var Phase : real);
var
  IntPhase : integer;
  HarmPhase : integer;
  nbitreturn : dword;
  Offset, AnaFreq : Real;
  PllLoc : integer;
  SWVer : integer; // 1 or 2 (Feb. 18)
begin
  if Harmonic<1 then Harmonic:=1;
  if Harmonic>15 then Harmonic:=15;

  PllLoc:=0; // PLL=off default    Pll = 0/1/2 Off/On Ref=high/ On Ref=low
  if PllOn=1 then PllLoc:=3; // PLL=on Ref=high
  if PllOn=2 then PllLoc:=1; // PLL=on Ref=Low
  if LIAVersion=24 then
    PllLoc:= PllLoc and 1;

  PllLoc:= PllLoc * 65536;

  if Phase<-10000 then Phase:=0;
  if Phase> 10000 then Phase:=0;

  SWVer:=IORegistry.ReadInteger('SWVersion');

  AnaFreq:=FreqIntern*Harmonic; // freq of interest
  Offset:=AnaFreq*PhiScale; // FPGA +AD delay
  if ADCornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/ADCornerFreq);// AD lowpass
  if DACornerFreq>0 then
    Offset:=Offset+180/Pi*arctan(AnaFreq/DACornerFreq);// DA lowpass

  //IntPhase:= round((Phase+Offset)/360*8192);
  //if IntPhase<$0 then IntPhase:=IntPhase+$2000;
  //if IntPhase<$0 then IntPhase:=0;
  //IntPhase:=IntPhase and $1fff;
   //Feb. 18
  if SWVer<=1 then begin
    IntPhase:= round((Phase+Offset)/360*8192);  // 44m° phase-resolution
    if IntPhase<$0 then IntPhase:=IntPhase+$2000;
    if IntPhase<$0 then IntPhase:=0;
    IntPhase:=IntPhase and $1fff;
    Phase:=IntPhase*360/8192-Offset; // add Jun. 18
  end else begin
  //May 18 if SWVer>1 then begin
    IntPhase:= round((Phase+Offset)/360*65536);   // 5m° phase-resolution
    if IntPhase<$0 then IntPhase:=IntPhase+$10000;
    if IntPhase<$0 then IntPhase:=0;
    IntPhase:=IntPhase and $ffff;

    Phase:=IntPhase*360/65536-Offset; // add Jun. 18
  end;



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
    //Aug. 18 if not USBLockin then exit;
    if (LIAVersion=24) then exit;
    //Aug. 18 if (Sync<1) then exit;
    //Aug. 18 if (Sync>255) then exit;
    if (Sync<1) then Sync:=1;
    if (Sync>255) then Sync:=255;
    SyncOn:=true;
    SetChannel32(16, Sync);
    SetCaptureFreq(FreqIntern/Sync);

    exit;
  end;
  if USBLockin or (LiaVersion>24) then begin // Switch Off default
    if Time =0 then
      SetChannel32(16, $10000)// high speed prefilter  M=1
    else if Time >= 9  then
      SetChannel32(16, $1000000) // @>=10ms 39kHz
    else begin       // default filter sampling frequency 624 kHz
      SetChannel32(16, 0); // in case sync was on
    end;

    SyncOn:=false;
  end;

  // Aug. 24 in XE7  // Dec. 23 in delphi 7
  //  sampling frequency 624 kHz creates artefacts (mixing with 39kHz!)
  // so stay with 39kHz
  if ((LIAVersion=50) and (LiaModel>2)) then begin // Switch Off default
    if Time = 0 then begin  // >0 may changed to your needs
      SetChannel32(16, $1010000);// high speed prefilter  M=1
    end else
      SetChannel32(16, $1000000); // 39kHz   M=2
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

// Channel 0=AUX1, 1=AUX2
// DispChannel 0=In, 1= 0,  10=X, 11=Y, 12=R, 13=Phi
procedure SetAUX (Channel, DispChannel: integer; MaxRange: Real);// AUX Channel
var
  BaseAddr : integer;
  Shift, Offset : integer;
  Scale : real;
  p1, p2, q0, q1, q2 : integer;
  dOffs : real;
begin
  if not USBLockin then exit;

  BaseAddr:=$40; // default Channel 0
  if Channel=1 then BaseAddr:=$50;

  // Source 10=X, 11=Y, 12=R, 13=Phi
  SetChannel32(BaseAddr+0, DispChannel);
  // Offset
  Offset:=0;
  if DispChannel=1 then begin
    //May 18 Offset:=round(MaxRange/10*(1 shl 30));
    dOffs:=MaxRange/10*(Int64(1) shl 30);
    if dOffs>+2e9 then dOffs:=2e9;
    if dOffs<-2e9 then dOffs:=-2e9;
    Offset:=round(dOffs);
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

// Pll = 0/1/2 Off/On Ref=high/ On Ref=low
// LIA 24 has no Ref level shift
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

//procedure SetLockInAmpl_June  (Ampl : double); export; cdecl;
function SetLockInAmpl  (Ampl : double) : double; export; cdecl;
var IntAmpl : integer;
    nbitreturn : Dword;
    Scale : real;
    Corr : real;
    Mask : longint;
begin
  Result:=Ampl; //Jun. 18

  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    exit;
  end;

  if Ampl = oldAmpl then begin
    exit;
  end else
    oldAmpl := Ampl;

  // June 12
  Mask:=$7ff;  // Default for LIA24
  if UsbLockin or (InOut.LIAVersion>24) then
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

  try
    Result := IntAmpl / Scale / Corr;;
  Except
    Result:=0;
  end;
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

// Channel 0=x 1=y 2=R 3=Phi 4=in
function  GetLockInChannel (Channel : integer) : double;  export; cdecl;
//   AD Channel 0..7
//   LockIn
//      AD    = 8  working since Jul. 18
//      slowAD  = 9 not working USB lockin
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
  0..3 : Ch:=0;    // x,y, R & phi
  4, 5 : Ch:=Channel+4;
  else
    Ch:=0;
  end;

  Value:=0;// default

  if channel<4  then // Jul. 18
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

  if channel=4 then begin //In=ADC -> Ch=8
    DeviceIOControl(hDriver,IOCTL_GET_Channel32, @Ch, 4,
        @Data,4,nbitreturn, NIL);    // in der WIn32sdk
    Value:=-Data[0] * HardGain*0.3541; //Jul. 18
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

function  GetLockInStatus : longint;  export; cdecl;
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

//Oct. 19
function  SetLockInInputConf  (InputMode : integer) : integer; export; cdecl;
begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    Result:=0;
    exit;
  end;

  if InputMode = oldInputMode then begin
    Result := InputMode;
    exit;
  end else
    oldInputMode := InputMode;

  InputMode := InputMode and 3; // 0=A   1= A-B
  InOut.SetLockInCPort(3 shl 10, InputMode shl 10);
  Result :=InputMode;
end;

///////////////////////////////////////////////////////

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
//procedure FillDataArrays (pLength: PInteger; ArrData: PD_4_1024_Array); export; cdecl;

var
  i: integer;
  nbitreturn, lLength: Dword; // oszi
  Data: longint;
  Buffer: array[0..1023] of integer;
//  XData, yData, RData, PhiData : PDArray;

begin
  if hDriver=INVALID_HANDLE_VALUE then begin // Aug. 13
    exit;
  end;

  // test for i := 0 to 1023 do   // copy all aquired datapoints
  // test   XData[i]:=i;
  // test pLength^ := 100;
  // test exit;


  // Port 3 & 4 get X and Y

  Data := 0;
  DeviceIOControl(hDriver, IOCTL_GET_OSZI2, @Data, 4,@Buffer,sizeof(Buffer),nbitreturn, NIL);    // in der WIn32sdk
  lLength := nbitreturn div 4; //  byte ->  nr. of integer values

  if (lLength > 0 )then begin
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
// Channel 0 or 1
// Input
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

//May 18 procedure SetLockInPID (Channel0, Channel1: LongInt; t0, tD, tI, kP: Double); export; cdecl;
function SetLockInPID (Channel, Input : LongInt; Offset, Kp, Ti, Td: Double):boolean; export; cdecl;
begin
  Result:=true;
  if not USBLockin then exit;

  if Channel=0 then begin // AUX1

    // something to change?
    if (Input = oldInputAUX1) and (Offset = oldOffsetlAUX1) and
     (Kp = oldKpAUX1) and (TI = oldTIAUX1) and (Td = oldTDAUX1) then
    exit;

    Result:=SetPID_Analog(0, Input, Offset, TI, TD, kP);

    oldInputAUX1 := Input;
    oldOffsetlAUX1 := Offset;
    oldKpAUX1 := Kp;
    oldTIAUX1 := TI;
    oldTDAUX1 := TD;
  end;

  if Channel=1 then begin // AUX2

    // something to change?
    if (Input = oldInputAUX2) and (Offset = oldOffsetlAUX2) and
     (Kp = oldKpAUX2) and (TI = oldTIAUX2) and (Td = oldTDAUX2) then
    exit;

    Result:=SetPID_Analog(1, Input, Offset, TI, TD, kP);

    oldInputAUX2 := Input;
    oldOffsetlAUX2 := Offset;
    oldKpAUX2 := Kp;
    oldTIAUX2 := TI;
    oldTDAUX2 := TD;
  end;


end;

{$ifdef scilab}
procedure GetVersion(version : PAnsiChar);export; cdecl;
{$else}
function GetVersion : PChar; export; cdecl;
{$endif}

var len : Cardinal;
    NotUsed : Cardinal;
  //  s : AnsiString;
    s : WideString;
    Handle : Cardinal;
    WBuffer :  Pointer; //array of WideChar;
    //Index : integer;
    CBuffer : array [0..1023] of Char;
    HWVersion  : String;
    //ExeVersion : String;
    SysVersion : AnsiString;
    InfoString : AnsiString;
    //pValue: PChar;    // jul 18
    //uiLen : Cardinal; // jul 18
    VersionValue: AnsiString;             // jul 18
    VersionInfoSize, VerInfoSize: DWORD;  // jul 18
    Translation, InfoPointer: Pointer;    // jul 18
begin
  //jun. 18 Result:=PChar(''); //  default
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
  SysVersion:='';
  //len:=GetWindowsDirectory(@CBuffer, 1024);
  //len:=
  GetSystemDirectory(@CBuffer, 1024);
  //JUn. 18 0if len=0 then begin exit; end;

  S:=String(CBuffer);
  if S[length(S)]<>'\' then S:=S+'\';

  if USBLockin then
    //Jul. 18 S:=S+'system32\drivers\usblockin.sys'
    S:=S+'drivers\usblockin.sys'
  else
    //Jul. 18 S:=S+'System32\drivers\LockinBoard.sys';
    S:=S+'drivers\LockinBoard.sys';
  { May 18
  S:=AnsiString(CBuffer);
  if S[length(S)]='\' then
    S:=S+'system32\drivers\usblockin.sys'+#0
  else
    S:=S+'\system32\drivers\usblockin.sys'+#0;
  }
  len:=GetFileVersionInfoSize(PChar(S) , NotUsed);

  //setlength(WBuffer, len+4);
  GetMem(WBuffer, (len+1)*sizeof(Char));

  Handle:=0;   // This parameter is ignored.
  if GetFileVersionInfo(PChar(S), Handle, Len, WBuffer) then begin

    { Jul. 18
    Index:=Pos(AnsiString('FileVersion'), WideString(WBuffer));
    if Index>0 then begin
      S := copy(WideString(WBuffer), Index+13, 10);
      //Jun. 18 Index:=Pos(AnsiString(' '), S);
      Index:=Pos(#0, S);
      if Index>1 then S:=copy(S, 1, Index-1);
      SysVersion := 'sys: '+String(S);
    end;                   }

    VerQueryValue(
        WBuffer, '\\VarFileInfo\\Translation', Translation, VerInfoSize
      );
    VersionValue :=
        '\\StringFileInfo\\'
        + AnsiString(IntToHex(LoWord(LongInt(Translation^)), 4))
        + AnsiString(IntToHex(HiWord(LongInt(Translation^)), 4))
        + '\\';

    VersionInfoSize := 0;
    if VerQueryValueA(
        WBuffer, PAnsiChar(VersionValue + 'FileVersion'), InfoPointer,
        VersionInfoSize )
    then begin
      SysVersion := PAnsiChar(InfoPointer);
      SysVersion := 'sys: '+SysVersion;
    end;


    {not working
    LCID := 'StringFileInfo\' + IntToHex(GetUserDefaultLCID, 4) + IntToHex(GetACP, 4) + '\';
    if (VerQueryValueA(WBuffer, PAnsiChar(LCID+ItemList[2]), Pointer(pValue), uiLen)) then begin
      SysVersion:=pValue;
    end;        }

  end;


  //S:=SysVersion + #$d+#$a+ EXEVersion;
  S:=HWVersion + #$d+#$a+ String(SysVersion) + #$d+#$a+ 'dll: 1.0.8.1'+#0;
  //Jun. 18 InfoString:=UTF8Encode (S);      // ?????????
  //Jun. 18Result:=@InfoString[1];
  InfoString:=AnsiString(S)+#0;

{$ifdef SciLab}
  for Index:=1 to length(S) do
    version[Index-1] := InfoString[Index] ;
{$else}
  Result:=@S[1];  // 2 bytes per char
{$endif}
end;

function SetUsedDevice (FullName: PChar) : longbool; export; cdecl;
begin
  Result:=InOut.ReConnect(FullName);
  if not Result then exit; //Nov. 19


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

  // May 18
  HarmonicIntern := 1;
  PllOnIntern := 0;
  PhaseIntern := 0;
  TimeIntern   := 5; // 10ms
  RollOffIntern := 1; // 12db/Oct
  SyncIntern := 1; // RollOff=1-> sync off
  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);
  SetLockInHardGain (1); // May 18
end;


function SetUsedDevicePerIndex (Index : integer) : longbool; export; cdecl;
var
  FullName: String;
  InterfaceType : integer;
  UsedIndex : integer; // Jan. 24
  Found : boolean;     // Jan. 24
begin
  Result:=false;
  // InterfaceType:=1; // USB
  // FullName:= GetDevicePath (InterfaceType, Index);
  // if FullName<>'' then
  //   Result := SetUsedDevice (PChar(FullName));

  // Jan. 24   dll version 1.0.8.4
  InterfaceType:=0; // PCI Card
  UsedIndex := Index;
  FullName:= GetDevicePath (InterfaceType, UsedIndex, Found);
  if not Found then begin
    UsedIndex := Index-UsedIndex;
    InterfaceType:=1; // USB
    FullName:= GetDevicePath (InterfaceType, UsedIndex, Found);
    if not Found then FullName:='';

  end;
  if FullName<>'' then
    Result := SetUsedDevice (PChar(FullName));


end;


//////////////////////////////////////////////////////////////////////
// wrapper for SciLab
{$ifdef scilab}

procedure SetLockInFreqSci (Freq : tpdouble);cdecl;
begin
  Freq^:=SetLockInFreq (Freq^);
end;
procedure SetLockInAmplSci (Ampl : tpdouble);cdecl;
begin
  Ampl^:=SetLockInAmpl (Ampl^);
end;
procedure SetLockInPhaseSci (Phase : tpdouble);  cdecl;
begin
  Phase^:=SetLockInPhase(Phase^);
end;
procedure SetLockInHarmSci  (Harmonic : tpinteger); cdecl;
begin
  Harmonic^:=SetLockInHarm(Harmonic^);
end;
procedure SetLockInPllOnSci (PllOn : tpinteger); cdecl;
begin
  PllOn^:=SetLockInPllOn(PllOn^);
end;
procedure SetLockInTimeConstSci (TimeConst : tpinteger); cdecl;
begin
  TimeConst^:=SetLockInTimeConst(TimeConst^);
end;
procedure SetLockInRollOffSci (RollOff : tpinteger); cdecl;
begin
  RollOff^:=SetLockInRollOff(RollOff^);
end;
procedure  GetLockInChannelSci (Channel : tpinteger; ValueOut:tpdouble); cdecl;
begin
  ValueOut^:=GetLockInChannel(Channel^);
end;
procedure GetLockInStatusSci (state: tplongint); cdecl;
begin
  state^:=GetLockInStatus;
end;
procedure  SetLockInHardGainSci (Gain : tpinteger); cdecl;
begin
  SetLockInHardGain(Gain^);
end;
procedure  SetLockInCouplingSci  (Ac : tpinteger) ; cdecl;
begin
  AC^:=SetLockInCoupling(AC^);
end;
//Oct. 19
procedure  SetLockinInputConfSci  (Mode : tpinteger) ; cdecl;
begin
  Mode^:=SetLockInInputConf(Mode^);
end;

//FillDataArrays
//procedure FillDataArraysSci (pLength: TPdouble); cdecl;        //; XData: TpArray, YData, RData, PhiData
procedure SetLockInTimeBaseSci(TimeBase: tpDouble); cdecl;
begin
  TimeBase^:=SetLockInTimeBase(TimeBase^);
end;
procedure IsLockInUSBSci(IsIt: tpLongint); cdecl;  // 1 = USBLockin, 0 = Lockin
begin
  IsIt^:=IsLockInUSB();
end;
procedure SetLockInSyncSci(Sync: tpLongint); cdecl;
begin
  Sync^:=SetLockInSync(Sync^);
end;
procedure SetLockInAUXSci(Channel, Input: tpinteger; MaxRange : tpDouble); cdecl;
begin
  SetLockInAUX(Channel^, Input^, MaxRange^);
end;
procedure SetLockInPIDSci (Channel, Input: tpLongInt; Offset, Kp, Ti, Td: tpDouble; worked:tpbool); cdecl;
begin
  worked^:= SetLockInPID (Channel^, Input^, Offset^, Kp^, Ti^, Td^);
end;
procedure SetUsedDeviceSci (FullName: PAnsiChar; worked:tpbool); cdecl;
var WString : String;
begin
  WString :=WideString(FullName);
  worked^:=SetUsedDevice (PWideChar(WString));
end;

procedure SetUsedDevicePerIndexSci (Index : tpinteger; worked:tpbool); cdecl;
begin
  worked^:=SetUsedDevicePerIndex (Index^);
end;

{$endif}
////////////////////////////////////////////////////////////////////////////////
{$ifdef scilab}
exports SetLockInFreqSci         name 'SetLockInFreq_',
        SetLockInAmplSci         name 'SetLockInAmpl_',
        SetLockInPhaseSci        name 'SetLockInPhase_',
        SetLockInHarmSci         name 'SetLockInHarm_',
        SetLockInPllOnSci        name 'SetLockInPllOn_',
        SetLockInTimeConstSci    name 'SetLockInTimeConst_',
        SetLockInRollOffSci      name 'SetLockInRollOff_',
        GetLockInChannelSci      name 'GetLockInChannel_',
        GetLockInStatusSci       name 'GetLockInStatus_',
        SetLockInHardGainSci     name 'SetLockInHardGain_',
        SetLockInCouplingSci     name 'SetLockInCoupling_',
        FillDataArrays           name 'FillDataArrays_',     // June 12
        SetLockInTimeBaseSci     name 'SetLockInTimeBase_',  // June 12
        IsLockInUSBSci           name 'IsUSBLockin_',        // June 12
        SetLockInSyncSci         name 'SetLockInSync_',      // June 12
        SetLockInAUXSci          name 'SetLockInAUX_',       // June 12
        SetLockInPIDSci          name 'SetLockInPID_',       // June 12
        GetVersion               name 'GetVersion_',         // August 12
        SetUsedDeviceSci         name 'SetUsedDevice_',      // August 12
        SetLockinInputConfSci    name 'SetLockInInputConf_',      // Oct. 19
        SetUsedDevicePerIndexSci name 'SetUsedDevicePerIndex_';   // Oct. 19


{$ELSE}

exports SetLockInFreq            name '_SetLockInFreq',
        SetLockInAmpl            name '_SetLockInAmpl',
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
        SetUsedDevice            name '_SetUsedDevice',      // August 12
        SetLockinInputConf       name '_SetLockInInputConf',      // Oct. 19
        SetUsedDevicePerIndex    name '_SetUsedDevicePerIndex';     // Oct. 19
        // maximum fct. name length should be 63 cahrs??


{$ENDIF}




begin

  FormatSettings.DecimalSeparator:='.'; // english matrix

  InOut.InitDevice;
  if hDriver=INVALID_HANDLE_VALUE then // Aug. 13
    exit;

  // May 18
  HarmonicIntern := 1;
  PllOnIntern := 0;
  PhaseIntern := 0;
  TimeIntern   := 5; // 10ms
  RollOffIntern := 1; // 12db/Oct
  SyncIntern := 1; // RollOff=1-> sync off

  SetLockInHarmPhase (HarmonicIntern, PllOnIntern, PhaseIntern);
  SetLockInFilter(TimeIntern, RollOffIntern, SyncIntern);
  SetLockInHardGain (1); // May 18

end.
