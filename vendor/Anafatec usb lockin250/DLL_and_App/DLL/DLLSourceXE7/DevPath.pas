// Copyright (C) 2012 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt

// CreateFile (FileName);
// C:\WinDDK\7600.16385.1\src\usb\osrusbfx2\kmdf\exe\testapp.c

unit DevPath;

interface

//May 18 function GetDevicePath  : AnsiString;
// InterfaceType 0=PCI lockin // Arg 1=USBlockin
// Jan. 24 function GetDevicePath (InterfaceType, Index : integer) : String;
function GetDevicePath (InterfaceType: integer;
   var Index  : integer; var Found : boolean) : String;



implementation

uses System.UITypes,
     Windows,
     VCL.StdCtrls,
     SysUtils,
     VCL.Dialogs;

//May 18 function GetDevicePath  : AnsiString;
// InterfaceType 0=PCI lockin // Arg 1=USBlockin
// Jan. 24 function GetDevicePath (InterfaceType, Index : integer) : String;
function GetDevicePath (InterfaceType: integer;
  var Index  : integer; var Found : boolean) : String;


type HDEVINFO = THandle;

type TSPDevInfoData = packed record
    cbSize: DWORD;
    ClassGuid: TGUID;
    DevInst: DWORD; // DEVINST handle
    Reserved: Pointer; //ULONG_PTR;
  end;
type PSPDevInfoData = ^TSPDevInfoData;

type TSPDeviceInterfaceData = packed record
    cbSize: DWORD;
    InterfaceClassGuid: TGUID;
    Flags: DWORD;
    Reserved: Pointer;
  end;
type PSPDeviceInterfaceData = ^TSPDeviceInterfaceData;

type TSPDeviceInterfaceDetailDataA = packed record
    cbSize: DWORD;
    DevicePath: array [0..255] of AnsiChar;
  end;
type PSPDeviceInterfaceDetailDataA = ^TSPDeviceInterfaceDetailDataA;

////////////////////////////////////////////////////////////////////

type TSetupDiGetClassDevsA =
  function (ClassGuid: PGUID;
    const Enumerator: PAnsiChar;
    hwndParent: HWND;
    Flags: DWORD): HDEVINFO; stdcall;

type TSetupDiDestroyDeviceInfoList =
  function (DeviceInfoSet: HDEVINFO): BOOL; stdcall;

type TSetupDiEnumDeviceInterfaces =
  function (DeviceInfoSet: HDEVINFO;
    DeviceInfoData: PSPDevInfoData;
    const InterfaceClassGuid: TGUID;
    MemberIndex: DWORD;
    var DeviceInterfaceData: TSPDevInfoData): BOOL; stdcall;

type TSetupDiGetDeviceInterfaceDetail =
  function (DeviceInfoSet: HDEVINFO;
    DeviceInterfaceData: PSPDeviceInterfaceData;
    DeviceInterfaceDetailData: PSPDeviceInterfaceDetailDataA;
    DeviceInterfaceDetailDataSize: DWORD;
    var RequiredSize: DWORD;
    Device: PSPDevInfoData): BOOL; stdcall;

const
  DIGCF_DEFAULT         = $00000001; // only valid with DIGCF_DEVICEINTERFACE
  DIGCF_PRESENT         = $00000002;
  DIGCF_ALLCLASSES      = $00000004;
  DIGCF_PROFILE         = $00000008;
  DIGCF_DEVICEINTERFACE = $00000010;

Label Ende;

var
  Err : integer;
  //MyMemo : TMemo;

  InterfaceGuid : TGUID;
  HardwareDeviceInfo : HDEVINFO;
  DllHandle : THandle;
  PSetupDiGetClassDevs : TFarProc;
  SetupDiGetClassDevs : TSetupDiGetClassDevsA;
  PSetupDiDestroyDeviceInfoList : TFarProc;
  SetupDiDestroyDeviceInfoList : TSetupDiDestroyDeviceInfoList;

  // 2nd part
  MemberIndex : integer;
  DeviceInterfaceData : TSPDevInfoData;
  bResult : boolean;
  PSetupDiEnumDeviceInterfaces : TFarProc;
  SetupDiEnumDeviceInterfaces : TSetupDiEnumDeviceInterfaces;

  // 3th
  PSetupDiGetDeviceInterfaceDetail : TFarProc;
  SetupDiGetDeviceInterfaceDetail : TSetupDiGetDeviceInterfaceDetail;
  RequiredLength : DWORD;

  // 4th
  DeviceInterfaceDetailData : TSPDeviceInterfaceDetailDataA;
  S : String;
  AnsiS : AnsiString;

function Init : boolean; // false = error
begin
  Result :=false;

  PSetupDiGetClassDevs:=GetProcAddress(DllHandle, 'SetupDiGetClassDevsA');
  if PSetupDiGetClassDevs=nil then exit;
  @SetupDiGetClassDevs:=PSetupDiGetClassDevs;

  // free list later
  PSetupDiDestroyDeviceInfoList:=GetProcAddress(DllHandle, 'SetupDiDestroyDeviceInfoList');
  if PSetupDiDestroyDeviceInfoList=nil then exit;
  @SetupDiDestroyDeviceInfoList:=PSetupDiDestroyDeviceInfoList;

  PSetupDiEnumDeviceInterfaces:=GetProcAddress(DllHandle, 'SetupDiEnumDeviceInterfaces');
  if PSetupDiEnumDeviceInterfaces=nil then exit;
  @SetupDiEnumDeviceInterfaces:=PSetupDiEnumDeviceInterfaces;

  PSetupDiGetDeviceInterfaceDetail:=GetProcAddress(DllHandle, 'SetupDiGetDeviceInterfaceDetailA');
  if PSetupDiGetDeviceInterfaceDetail=nil then exit;
  @SetupDiGetDeviceInterfaceDetail:=PSetupDiGetDeviceInterfaceDetail;

  Result:=true;
end;


begin
  Result:='';
  Found :=false; // Jan. 24
  MemberIndex:=0;

  //MyMemo:=TMemo.Create();

  DllHandle:=LoadLibrary('SetupApi.dll');
  if DllHandle=0 then begin
    S:='Can´t load SetupApi.dll!';
    //MyMemo.Lines.Add(S);
    MessageDlg(S, mtError, [mbOk], 0);
    exit;
  end;

  if Not Init then begin
    FreeLibrary(DllHandle);
    S:='Can´t get ProcAddress in SetupApi.dll!';
    //MyMemo.Lines.Add(S);
    MessageDlg(S, mtError, [mbOk], 0);
    exit;
  end;

  // defaul USB lockin
  //172a36cd-2218-437b-94a9-ea69328af3c8
  InterfaceGuid.D1 :=$172a36cd;
  InterfaceGuid.D2 :=$2218;
  InterfaceGuid.D3 :=$437b;
  InterfaceGuid.D4[0] :=$94;
  InterfaceGuid.D4[1] :=$a9;
  InterfaceGuid.D4[2] :=$ea;
  InterfaceGuid.D4[3] :=$69;
  InterfaceGuid.D4[4] :=$32;
  InterfaceGuid.D4[5] :=$8a;
  InterfaceGuid.D4[6] :=$f3;
  InterfaceGuid.D4[7] :=$c8;


  // InterfaceType 0=PCI lockin // Arg 1=USBlockin
  if InterfaceType=0 then begin
    // {A925FDCB-F1FA-4881-BE23-E735C03BFB68} lockinBoard
    //	0xa925fdcb, 0xf1fa, 0x4881, 0xbe, 0x23, 0xe7, 0x35, 0xc0, 0x3b, 0xfb, 0x68);
    InterfaceGuid.D1 :=$a925fdcb;
    InterfaceGuid.D2 :=$f1fa;
    InterfaceGuid.D3 :=$4881;
    InterfaceGuid.D4[0] :=$be;
    InterfaceGuid.D4[1] :=$23;
    InterfaceGuid.D4[2] :=$e7;
    InterfaceGuid.D4[3] :=$35;
    InterfaceGuid.D4[4] :=$c0;
    InterfaceGuid.D4[5] :=$3b;
    InterfaceGuid.D4[6] :=$fb;
    InterfaceGuid.D4[7] :=$68;
  end;


  // returns a handle to a device information set
  HardwareDeviceInfo:=SetupDiGetClassDevs (
                             PGUID(@InterfaceGuid),
                             NIL,
                             0,
                             DIGCF_PRESENT or  DIGCF_DEVICEINTERFACE
                             );
  if (HardwareDeviceInfo = INVALID_HANDLE_VALUE) then begin
    S:='SetupDiGetClassDevs failed!';
    //MyMemo.Lines.Add(S);
    MessageDlg(S, mtError, [mbOk], 0);
    Goto Ende;
  end;

  MemberIndex:=0;
  while true do begin
    // 2nd part /////////////////////////////////////////////////////////
    DeviceInterfaceData.cbSize := sizeof(TSPDevInfoData);
    bResult := SetupDiEnumDeviceInterfaces(HardwareDeviceInfo,
                                                NIL,
                                                InterfaceGuid,
                                                MemberIndex,
                                                DeviceInterfaceData);

    if (bResult = FALSE) then begin
      Err :=GetLastError();
      SetupDiDestroyDeviceInfoList(HardwareDeviceInfo);
      if Err <> ERROR_NO_MORE_ITEMS then begin
        S:='Error '+IntToStr(Err);
        //MyMemo.Lines.Add(s);
        MessageDlg(S, mtError, [mbOk], 0);
      end else if MemberIndex=0 then begin
        // June 22 S:='No Device found!';
        //MyMemo.Lines.Add(s);
        //Aug. 13 MessageDlg(S, mtError, [mbOk], 0);
        // June 22 MessageDlg(S, mtInformation, [mbOk], 0); // only for test
      end;
      Goto Ende;
    end;

    // 3th
    // result is 'ERROR_INSUFFICIENT_BUFFER'
    SetupDiGetDeviceInterfaceDetail(
          HardwareDeviceInfo,
          @DeviceInterfaceData,
          Nil,
          0,
          RequiredLength,
          Nil
          );

    // 4th
    DeviceInterfaceDetailData.cbSize := 0; // will cause an error
    if RequiredLength<cardinal(length(DeviceInterfaceDetailData.DevicePath)) then
      DeviceInterfaceDetailData.cbSize := 5;   // 5 for AnsiChar 6 for WideChar

    //sep. 20  = win64
    if sizeof(Nil)=8 then
      DeviceInterfaceDetailData.cbSize := 8;


    bResult := SetupDiGetDeviceInterfaceDetail(
                    HardwareDeviceInfo,
                    @DeviceInterfaceData,
                    @DeviceInterfaceDetailData,
                    RequiredLength,
                    RequiredLength,
                    Nil);

    if bResult=false then begin
      Err:=GetLastError;
      S:='Error '+IntToStr(Err);
      if Err= ERROR_INSUFFICIENT_BUFFER then
         S:=S+'ERROR_INSUFFICIENT_BUFFER';
      if Err= ERROR_INVALID_USER_BUFFER then
        S:=S+'ERROR_INVALID_USER_BUFFER';
      SetupDiDestroyDeviceInfoList(HardwareDeviceInfo);
      Goto Ende;
    end;

    AnsiS:=DeviceInterfaceDetailData.DevicePath;  // PChar -> String
    Result:=String(AnsiS);
    if (Index<0) then  break;// Index -1 = not used
    if (Index=MemberIndex) then begin
      Found := true; // Jan. 24
      break;//Index found! succ! ready
    end;
    //MyMemo.Lines.Add(S);
    //MainForm.StringGrid1.RowCount:=succ( MemberIndex);
    //MainForm.StringGrid1.Cells[0,MemberIndex]:=S;

    inc(MemberIndex);
  end;

Ende:

  FreeLibrary(DllHandle);

  // Jan. 24
  if Index <> MemberIndex then // = not found
   Index := MemberIndex; // give back nr. devices found

end;

end.
