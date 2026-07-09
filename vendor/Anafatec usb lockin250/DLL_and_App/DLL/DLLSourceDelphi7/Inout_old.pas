unit Inout_old;

// Copyright (C) 2007/ 08 / 09 Falk Mueller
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

uses Types, Registry;

type tFilterCoeff = packed record a20, b21, b22, a201, a0, b1, b2, a01  : integer end;
        
const
  IntFreq = 39063;

var
  hDriver : THANDLE;  // for DeviceIOControl
  cport : dword;

  FilterCoeff6 : array[0..20] of TFilterCoeff;
  FilterCoeff12 : array[0..20] of TFilterCoeff;
  FilterCoeff24 : array[0..20] of TFilterCoeff;
  TauArr        : array[0..20] of real;  // June 12

  AmplScale : array[0..3] of single;
  AmplSwitch : array[0..3] of single;

  IOCTL_SET_FILTER :longint;
  IOCTL_GET_STATUS :longint;

  IOCTL_DO_SPEKT : longint;
  IOCTL_GET_SPEKT : longint;

  IOCTL_SET_O16 : longint;
  IOCTL_SET_O32 : longint;

  IOCTL_GET_Channel : longint;  // Renamed June 12
  IOCTL_WAIT : longint;

  IOCTL_SET_OSZI : longint;
  IOCTL_SET_CPORT : longint;
  IOCTL_SET_REF_AMPL  : longint;
  IOCTL_SET_HARM_PHASE  : longint;

  IOCTL_INIT_OSZI2 : longint;
  IOCTL_GET_OSZI2 : longint;

  // Renamed June 12
  IOCTL_GET_Channel32 : longint;
  IOCTL_SET_Channel32 : longint;

  IORegistry : TRegistry;

  function Init_June : boolean;
  function OsziInit(timeBase: Real; PtPerDiv: Integer): Integer;
  procedure ShortWaitTime(delayTime: dword);
  procedure SetLockInCPort (dataand, dataor : dword);
  procedure GetStatusLockIn(var Status : longint);

  // for Start
  function ReadI2C (addr: word) : Single;
  procedure CopyIniToReg;
  procedure CopyPromToReg;

  function GetPllFreq : real;  // new in  1.06
  function GetChannel32_June(Addr : integer) : longint;// new in  1.06

implementation

uses
  SysUtils,
  Classes,
  Dialogs,
  Windows,
  WinSvc,
  Math,
  IniFiles,
  I2C;

function StartDevice : boolean;
begin
  Result:=false;

  hDriver:=CreateFile('\\.\LockIn',    // LockIn1 for 2nd board
        //GENERIC_WRITE+
        GENERIC_READ ,            //dwDesiredAccess
        FILE_SHARE_READ,             //+FILE_SHARE_Write,       //hare mode
        Nil,                                    //pointer to security attributes
        OPEN_EXISTING,                          //how to create
        FILE_ATTRIBUTE_NORMAL,                  //+FILE_FLAG_OVERLAPPED, // file attributes
        0);                                     // handle to file with attributes to copy

  if hDriver <> INVALID_HANDLE_VALUE then Result:=true;
end;

function CTL_Code(DeviceType, Function_code, Method, Access :Longint) :Longint;
begin
  result := (DeviceType shl 16 )or
            (Access shl 14) or
            (Function_code shl 2) or
            (Method);
end;

// June 12 - procedure FillFilterCoeff;
function FillFilterCoeff_June: boolean;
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
           
function Init_June : boolean;
const  FILE_DEVICE_UNKNOWN   = $00000022;
       METHOD_BUFFERED       =         0;
       FILE_ANY_ACCESS       =         0;
var nbitreturn : dword;
    SerNr : integer;
    S : String;
begin
  IOCTL_SET_FILTER := CTL_Code(FILE_DEVICE_UNKNOWN, $F01, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_STATUS := CTL_Code(FILE_DEVICE_UNKNOWN, $F02, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_DO_SPEKT   := CTL_Code(FILE_DEVICE_UNKNOWN, $F0A, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_SPEKT  := CTL_Code(FILE_DEVICE_UNKNOWN, $F0B, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_O16    := CTL_Code(FILE_DEVICE_UNKNOWN, $F0C, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_O32    := CTL_Code(FILE_DEVICE_UNKNOWN, $F0F, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_GET_Channel  := CTL_Code(FILE_DEVICE_UNKNOWN, $F0D, METHOD_BUFFERED, FILE_ANY_ACCESS);  // Renamed June 12
  IOCTL_WAIT       := CTL_Code(FILE_DEVICE_UNKNOWN, $F0E, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_OSZI   := CTL_Code(FILE_DEVICE_UNKNOWN, $F10, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_CPORT  := CTL_Code(FILE_DEVICE_UNKNOWN, $F11, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_REF_AMPL  := CTL_Code(FILE_DEVICE_UNKNOWN, $F12, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_INIT_OSZI2 := CTL_Code(FILE_DEVICE_UNKNOWN, $F13, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_GET_OSZI2  := CTL_Code(FILE_DEVICE_UNKNOWN, $F14, METHOD_BUFFERED, FILE_ANY_ACCESS);

  IOCTL_SET_HARM_PHASE   := CTL_Code(FILE_DEVICE_UNKNOWN, $F16, METHOD_BUFFERED, FILE_ANY_ACCESS);

  // Renamed June 12
  IOCTL_GET_Channel32:= CTL_Code(FILE_DEVICE_UNKNOWN, $F17, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_Channel32:= CTL_Code(FILE_DEVICE_UNKNOWN, $F18, METHOD_BUFFERED, FILE_ANY_ACCESS);

  cport:=$41; // June 12 - $1; // $41;   1=DCB high!!!!40=Interrupt on
  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
  FillFilterCoeff_June;

//  $F10 is last!!!!!

  if not StartDevice then begin
    MessageDlg('DeviceDriver not Started!'+#13+'Program aboarded!', mtError, [mbOk], 0);
    Halt;
  end; 

  SerNr:=round(ReadI2C(0)); // Result=0 if prom is virgin or not there
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);

  IORegistry:=TRegistry.Create;
  IORegistry.RootKey:=HKEY_LOCAL_MACHINE;

  if (not IORegistry.KeyExists(S)) or (SerNr=0) then begin  // June 12
    if SerNr<>0 then
      CopyPromToReg
    else
      CopyIniToReg;
  end;

  IORegistry.Access:=KEY_READ;
  IORegistry.OpenKey(S, true);   

  // June 12
  OsziInit(1, 64);

  Result := true;  // June 12
end;

procedure ShortWaitTime(DelayTime: DWORD);// µ sec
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

procedure SetLockInCPort (dataand, dataor : dword);
var nBitreturn :dword;
begin
  cport:=(cport and (not dataand)) or dataor;
  DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);
end;

procedure  GetStatusLockIn(var Status : longint);
var nbitreturn : dword;
    Antwort : longint;
begin
  DeviceIOControl(hDriver,IOCTL_GET_STATUS, NIL, 0,
          @Antwort,sizeOf(Antwort),nbitreturn, NIL);    // in der WIn32sdk

  Status:=Antwort;
end;

function ReadI2C (addr: word) : Single;
var x : single;
    b : packed Array[0..3] of byte absolute x;
begin
  SetLockInCPort ($40, 0);  // Interrupt off

  I2C.ReadI2C_SEQ(addr*4, 4, b);
  if isNan(x) then Result:=0
  else Result:=x;

  SetLockInCPort (0, $40);// 40=Interrupt on
end;

procedure CopyIniToReg;
var i, SerNr : integer;
    Scale : real;
    MyRegistry : TRegistry;
    MyLockinIni : TIniFile;
    PathToIni, S : String;
begin
  SerNr:=round(ReadI2C(0));
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);
  MyRegistry:=TRegistry.Create;
  MyRegistry.Access:=KEY_ALL_ACCESS;
  MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
  MyRegistry.OpenKey(S, true);

  PathToIni:='';
  MyLockinIni:= TIniFile.Create (PathToIni+'LockIn.ini');
  if MyLockinIni.ReadInteger('Filter6','a0_0' ,-1)=-1 then begin
    MessageDlg('LockIn.ini not found!', mtError, [mbOk],0);
  end;

  for i:=1 to 20 do begin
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

   15 : MyRegistry.WriteFloat('LPAD0', 1e8);
   16 : MyRegistry.WriteFloat('LPAD1', 5e6);
   17 : MyRegistry.WriteFloat('LPAD2', 2e6);

   18 : MyRegistry.WriteFloat('Phi0', 0.000157);
   19 : MyRegistry.WriteFloat('Phi1', 0.000162);
   20 : MyRegistry.WriteFloat('Phi2', 0.0001828);
   end;

  end; // for ...
  MyRegistry.CloseKey;
  MyLockinIni.Free;
end;

procedure CopyPromToReg;
var i, SerNr : integer;
    Scale : real;
    MyRegistry : TRegistry;
    S : String;
begin
  SerNr:=round(ReadI2C(0));
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);

  //MyRegistry.Access:=KEY_ALL_ACCESS;
  MyRegistry:=TRegistry.Create;
  MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
  MyRegistry.OpenKey(S, true);


  for i:=1 to 20 do begin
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
   end;

  end; // for ...
  MyRegistry.CloseKey;
end;

// new 1.06 in Sep. 09 ///////////////////////////

function GetPllFreq : real;
const scale = 2.3283e-3;//2e6*129;
begin
  Result:=Scale*GetChannel32_June(-2);//  -2 = AngleStep
end;

function GetChannel32_June(Addr : integer) : longint;
var nbitreturn : dword;
    Addresse : integer;
    Answer : longint;
begin
  Addresse:=Addr; // and $0ff;
  DeviceIOControl(hDriver,IOCTL_GET_Channel32, @Addresse, sizeof(Addresse),  // June 12
        @Answer,sizeOf(Answer),nbitreturn, NIL);    // in der WIn32sdk
  Result:=Answer;
end;

// June 12
function OsziInit(timeBase: Real; PtPerDiv: Integer): Integer;

type TOsziInitList = packed record  // Oszi
  IdleCounts : integer;
  Port : array [0..3] of integer;
end;

var
  i: integer;
  nbitreturn: Dword; // oszi
  OsziInitList: TOsziInitList;
begin
  OsziInitList.IdleCounts := round(IntFreq * timeBase/PtPerDiv);

  // Port[0] not used
  for i := 1 to 3 do
    OsziInitList.Port[i] := 0;

  DeviceIOControl(hDriver,IOCTL_INIT_OSZI2, @OsziInitList,
    SizeOf(OsziInitList),NIL,0,nbitreturn, NIL);    // in der WIn32sdk

  Result := OsziInitList.IdleCounts;
end;


end.
