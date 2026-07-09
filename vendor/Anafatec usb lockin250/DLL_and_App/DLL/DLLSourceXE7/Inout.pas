unit Inout;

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

uses
  System.UITypes,
  Types, Registry,
  System.Classes, // Jan. 20
  VCL.Forms;      // Jan. 20

type tFilterCoeff = packed record a20, b21, b22, a201, a0, b1, b2, a01  : integer end;

type TDSPBuffer = packed record
  Addr : longint;
  Data : Array[0..15] of cardinal;
end;


const
  IntFreq = 39062.5;

// Jan. 20
type
  TMyThread = class (TThread)
  private
  protected
    procedure Execute; override;
  end;
var
  MyThread : TMyThread;
  StoppedApp : boolean;


var
  hDriver : THANDLE;  // for DeviceIOControl
  cport : dword;

  USBLockin: Boolean;
  LIAVersion : integer; // Aug. 18
  LIAModel : integer;   // Aug. 24

  FilterCoeff6 : array[0..20] of TFilterCoeff;
  FilterCoeff12 : array[0..20] of TFilterCoeff;
  FilterCoeff24 : array[0..20] of TFilterCoeff;
  TauArr        : array[0..20] of real;  // June 12

  SyncOn : boolean;

  AmplScale : array[0..3] of single;
  AmplSwitch : array[0..3] of single;

  IOCTL_SET_FILTER :longint;
  IOCTL_GET_STATUS :longint;

  IOCTL_DO_SPEKT : longint;
  IOCTL_GET_SPEKT : longint;

  IOCTL_SET_O16 : longint;
  IOCTL_SET_O32 : longint;

  IOCTL_GET_Channel : longint;  // for X&Y->R and Phi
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
  //May 18
  IOCTL_SET_MyDSP : longint;

  IORegistry : TRegistry;
  SerNr : Integer;

  HardGain : real; // scaling factors for gain 1, 10 & 100 May 18 herre


  function InitDevice : boolean; // rename May 18
  function  OsziInit(TimeBase: double):  double;
  procedure ShortWaitTime(delayTime: dword);
  procedure SetLockInCPort (dataand, dataor : dword);
  procedure GetStatusLockIn(var Status : longint);

  // for Start
  function ReadI2C (addr: word) : Single;
  procedure CopyIniToReg;
  procedure CopyPromToReg;

  function GetPllFreq : real;  // new in  1.06
  function GetChannel32(Addr : integer) : longint;// new in  1.06
  procedure SetChannel32(Addr, Cont : dword);  // June 12

  function ReConnect(DevName : PChar) : boolean;
  //May 18
  function SetMyDsp (DSPData : TDSPBuffer) : boolean;
  function SetPID_Analog(Channel, InCh : integer; Offset, TI, TD, kP: Real) : boolean;


implementation

uses
  SysUtils,
  //Jan. 20Classes,
//  System.Classes,  //Jan. 20
  VCL.Dialogs,
  Windows,
  WinSvc,
  Math,
  IniFiles,
  I2C,
  DevPath;

function StartDevice (DevName : String) : boolean;
var
  nbitreturn : dword;
  Err : cardinal;
begin
  Result:=false; //= fail

  //hDriver:=CreateFile('\\.\LockIn',    // LockIn1 for 2nd board
  //  hDriver:=CreateFile(pWidechar(WideString(DevNameAnsi)),    // LockIn1 for 2nd board

  hDriver:=CreateFile(PChar(DevName),    // LockIn1 for 2nd board
        //GENERIC_WRITE+
        GENERIC_READ ,            //dwDesiredAccess
        // FILE_SHARE_Write+       //hare mode
        FILE_SHARE_READ,
        Nil,                                    //pointer to security attributes
        OPEN_EXISTING,                          //how to create
        FILE_ATTRIBUTE_NORMAL,                  //+FILE_FLAG_OVERLAPPED, // file attributes
        0);                                     // handle to file with attributes to copy

  if hDriver <> INVALID_HANDLE_VALUE then begin
    cport:=$41; // June 12 - $1; // $41;   1=DCB high!!!!40=Interrupt on
    DeviceIOControl(hDriver,IOCTL_SET_CPORT, @cport, 4 ,NIL,0 ,nbitreturn, NIL);

    Result:=true;   //=OK
  end else begin // so invalid
    Err:=GetLastError;
    if Err=2 then  //FILE_NOT_FOUND  then ;
      MessageDlg('Lockin Name not found!'+#13+DevName, mtError, [mbOk], 0)
    //Nov. 19
    else if Err=Error_Access_Denied then    // Err=5 ERROR_ACCESS_DENIED
      MessageDlg('Lockin already connected!', mtInformation, [mbOk], 0)
    else
      MessageDlg('Error number '+IntToStr(Err)+'!', mtError, [mbOk], 0);

  end;
  // Aug. 13 else begin
  //MessageDlg('Device Driver not Started!'+#13+'Program aboarded!', mtError, [mbOk], 0);
  //Halt;
  //end;
end;

function CTL_Code(DeviceType, Function_code, Method, Access :Longint) :Longint;
begin
  result := (DeviceType shl 16 )or
            (Access shl 14) or
            (Function_code shl 2) or
            (Method);
end;

// June 12 - procedure FillFilterCoeff;
function FillFilterCoeff : boolean;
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

// June 12
function FillFilterCoeffUSB : boolean;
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

procedure  LoadCalibration();
var
  SerNr : integer;
  S : String;
  Status : integer;
begin
  USBLockin:=false;  // April 12
  GetStatusLockIn(Status);
  if (Status and $10000)=$10000 then
    USBLockin:=true;

  if USBLockin then begin // May 18 get ready for PCIe
    LIAVersion := 28;
    LIAModel   := 0; // not supported
  end else begin
    LIAVersion := GetChannel32(31);
    LIAModel   := GetChannel32(30);// Aug. 24
  end;

  SerNr:=round(ReadI2C(0)); // Result=0 if prom is virgin or not there
  S:='Software\Anfatec\Lockin\'+IntToStr(SerNr);
  InOut.SerNr:=SerNr;

  IORegistry:=TRegistry.Create(KEY_READ); // Key_READ Jan. 18
  IORegistry.RootKey:=HKEY_LOCAL_MACHINE;

  if (not IORegistry.KeyExists(S)) then begin // or (SerNr=0) then begin  // June 12
    if SerNr<>0 then begin
      try
        CopyPromToReg;
      except
        VCL.Dialogs.MessageDlg('Lockin not installed!'+#13
             +'Please start lockin.exe as Admin once!',
                    mtError, [mbOk], 0);
        //CopyIniToReg;
        Halt;
      end;
    end;
  end;

  IORegistry.Access:=KEY_READ;
  if not IORegistry.OpenKey(S, false) then // false = don't write here change May 18
    VCL.DIALOGs.MessageDlg('open '+S  , mtError, [mbOk], 0);

  if USBLockin then
    FillFilterCoeffUSB
  else
    FillFilterCoeff;

  OsziInit(0.01);  // June 12
end;


function InitDevice : boolean;
const
  FILE_DEVICE_UNKNOWN   = $00000022;
  METHOD_BUFFERED       =         0;
  FILE_ANY_ACCESS       =         0;
var
  S : String;
  UsedIndex : integer;
  Found : boolean; // Jan. 23
begin
  Result := false;  // Jan. 18   = not started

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

  IOCTL_GET_Channel32:= CTL_Code(FILE_DEVICE_UNKNOWN, $F17, METHOD_BUFFERED, FILE_ANY_ACCESS);
  IOCTL_SET_Channel32:= CTL_Code(FILE_DEVICE_UNKNOWN, $F18, METHOD_BUFFERED, FILE_ANY_ACCESS);
  //May 18
  IOCTL_SET_MyDSP:= CTL_Code(FILE_DEVICE_UNKNOWN, $F19, METHOD_BUFFERED, FILE_ANY_ACCESS);

  //if not StartDevice('\\.\LockIn') then begin
  UsedIndex := -1;  // -1= don't use index
  S:=GetDevicePath(1, UsedIndex, Found); //  1=USBlockin  -1= don't use index
  if S='' then begin// = no device found
    UsedIndex := -1;  // -1= don't use index
    S:=GetDevicePath(0, UsedIndex, Found); // 0=PCI lockin
  end;

  if S='' then begin
    S:='\\.\LockIn'; // is there a PCI lockin ?
  end;
  if not StartDevice(S) then begin
    //Nov. 19 MessageDlg('Lockin Device Driver not Started!'+#13+S, mtError, [mbOk], 0);

     //June 22
     S:='Device '+ S + ' not found!';
     MessageDlg(S, mtInformation, [mbOk], 0); // only for test

    exit; // Aug. 13
    // Halt;
  end;

  Result := true;  // succ June 12

  LoadCalibration();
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
    Succ : Boolean; // jan. 23
begin
  Succ := DeviceIOControl(hDriver,IOCTL_GET_STATUS, NIL, 0,
          @Antwort,sizeOf(Antwort),nbitreturn, NIL);    // in der WIn32sdk

  Status:=Antwort;
  if (not succ) or (sizeOf(Antwort)<>nbitreturn) then
    Status:=4; // device driver not responding Jan. 23

end;

function ReadI2C (addr: word) : Single;
var x : single;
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
  if MyLockinIni.ReadFloat('dnc','Scale0' ,-1)=-1 then begin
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

   15 : MyRegistry.WriteFloat('LPAD0', 3.66476E6);
   16 : MyRegistry.WriteFloat('LPAD1', 3.89023E6);
   17 : MyRegistry.WriteFloat('LPAD2', 3.23916E6);

   18 : MyRegistry.WriteFloat('Phi0', 0.000189363);
   19 : MyRegistry.WriteFloat('Phi1', 0.000208668);
   20 : MyRegistry.WriteFloat('Phi2', 0.000207992);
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

  MyRegistry:=TRegistry.Create(KEY_ALL_ACCESS); // KEY_ALL_ACCESS;  Jan. 18
  MyRegistry.RootKey:=HKEY_LOCAL_MACHINE;
  MyRegistry.OpenKey(S, true);


  for i:=1 to 20+3 do begin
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

   21 : MyRegistry.WriteFloat( 'IntFreq', Scale);       //Jan. 18
   22 : MyRegistry.WriteFloat( 'AUXOutScale0', Scale);  //Jan. 18
   23 : MyRegistry.WriteFloat( 'AUXOutScale1', Scale);  //Jan. 18

   end;

  end; // for ...
  MyRegistry.CloseKey;
  MyRegistry.Free; // Jan. 18
end;

// new 1.06 in Sep. 09 ///////////////////////////

function GetPllFreq : real;
const scale = 2.3283e-3;//2e6*129;
begin
  Result:=Scale*GetChannel32(-2);//  -2 = AngleStep
end;

function GetChannel32(Addr : integer) : longint;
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
procedure SetChannel32(Addr, Cont : dword);
var nbitreturn : dword;
    Buffer : packed record Addresse, Contens : dword; end;
begin
  if Addr>255 then exit;
  Buffer.Addresse:=Addr;
  Buffer.Contens:=Cont;
  DeviceIOControl(hDriver,IOCTL_SET_Channel32, @Buffer, sizeof(Buffer),
        nil,0,nbitreturn, NIL);    // in der WIn32sdk
end;

function OsziInit(TimeBase : double): double;

type TOsziInitList = packed record  // Oszi
  IdleCounts : integer;
  Port : array [0..3] of integer;
end;

var
  i: integer;
  nbitreturn: Dword; // oszi
  OsziInitList: TOsziInitList;
begin
  OsziInitList.IdleCounts := 0;
  //Result:=0;
  try
    OsziInitList.IdleCounts := round(IntFreq * timeBase)-1;
  except
  end;

  if OsziInitList.IdleCounts<0 then OsziInitList.IdleCounts:=0;

  // Port[0] not used
  for i := 1 to 3 do
    OsziInitList.Port[i] := 0;

  DeviceIOControl(hDriver,IOCTL_INIT_OSZI2, @OsziInitList,
    SizeOf(OsziInitList),NIL,0,nbitreturn, NIL);    // in der WIn32sdk

  if IntFreq>1 then begin
    Result := (OsziInitList.IdleCounts+1)/IntFreq;
  end;
end;

function ReConnect(DevName : PChar) : boolean;
begin
  CloseHandle(hDriver);

  Result:=StartDevice(String(DevName));
  if Result then // May 18 just if succ
    LoadCalibration();
end;


///////////////////////////////////////////////////////
//May 18
function SetMyDsp (DSPData : TDSPBuffer) : boolean;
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
  result:= succ;
end;


function SetPID_Analog(Channel, InCh : integer; Offset, TI, TD, kP: Real) : boolean;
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
  //if InCh>1 then LockinChannel := InCh + 8;

  ScaleIn:= HardGain;
  if InCh=1 then ScaleIn := 10/(int64(1) shl 29);  // Ch=1<=> 0 input
  if InCh=12 then ScaleIn := ScaleIn/1.646760258*2; // R
  if InCh=13 then ScaleIn := 180/(int64(1) shl 30);        //Phi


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
  AUXScale:=IORegistry.ReadFloat('AUXOutScale'+IntToStr(Channel));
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

  DSPData.Data[0]:=LockinChannel;  // input  ADC/0/liaX/liaY...
  DSPData.Data[1]:=RegShift;
  DSPData.Data[2]:=cardinal(round(Q0));
  DSPData.Data[3]:=cardinal(round(Q1));
  DSPData.Data[4]:=cardinal(round(Q2));
  DSPData.Data[5]:=sendP1;
  DSPData.Data[6]:=sendP2;
  DSPData.Data[7]:=dword(-536870000);   //Max, const. just depend on HW, don't change
  DSPData.Data[8]:=Cardinal(round(offset));

  SetMyDsp(DSPData);
end;


////////////////////////////////////////////////
////////////////////////////////////////////////
// Jan. 20
procedure TMyThread.Execute;
var
  Msg : TMsg;
begin
  //CreateForms();

  while (not Terminated) do begin
    if integer(GetMessage(Msg,0,0,0))=-1 then
      break // close
    else begin
      TranslateMessage(Msg);
      DispatchMessage(Msg);
    end;
    sleep(1);
  end;

  //FreeForms();
  Application.Terminate;
  sleep(10);
  StoppedApp:=true;

end;

procedure DllMain (Reason : DWord);
begin
  case Reason of
  DLL_PROCESS_ATTACH : begin
    DisableThreadLibraryCalls(HInstance);
    //MyThread := TMyThread.Create(false);
    //MyThread.Priority := tpNormal;
    // //MyThread.Resume;
  end;

  DLL_THREAD_ATTACH : begin
    sleep(1);
  end;
  DLL_THREAD_DETACH : begin
    sleep(1);
  end;
  DLL_PROCESS_DETACH : begin
    StoppedApp:=false;
    // MyThread.Terminate;
    Application.Terminate;
    //   repeat
      sleep(100);
    //   until StoppedApp;
  end;
  end;
end;


///////////////////////////////////////////////////////////////////////////



initialization
  //Jan. 20 close dll automaticaly
  DllProc:=@DllMain; // don't forget to patch system.dcu in delphi 6
  DllMain(DLL_PROCESS_ATTACH);


finalization
  CloseHandle(hDriver); // Aug. 18
end.
