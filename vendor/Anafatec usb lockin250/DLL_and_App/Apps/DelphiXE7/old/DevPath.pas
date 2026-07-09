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

function GetDevicePath  : AnsiString;

implementation

uses Types,
     Windows,
     Main,
     InOut,
     StdCtrls,
     SysUtils;

function GetDevicePath  : AnsiString;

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
  MyMemo : TMemo;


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
  i : integer;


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
  MyMemo:=MainForm.Memo1;
  MyMemo.Clear;

  DllHandle:=LoadLibrary('SetupApi.dll');
  if DllHandle=0 then begin
    S:='Can´t load SetupApi.dll!';
    MyMemo.Lines.Add(S);
    exit;
  end;

  if not Init then begin
    FreeLibrary(DllHandle);
    S:='Can´t get ProcAddress in SetupApi.dll!';
    MyMemo.Lines.Add(S);
    exit;
  end;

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

  // returns a handle to a device information set
  HardwareDeviceInfo:=SetupDiGetClassDevs (
                             PGUID(@InterfaceGuid),
                             NIL,
                             0,
                             DIGCF_PRESENT or  DIGCF_DEVICEINTERFACE
                             );
  if (HardwareDeviceInfo = INVALID_HANDLE_VALUE) then begin
    S:='SetupDiGetClassDevs failed!';
    MyMemo.Lines.Add(S);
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
        MyMemo.Lines.Add(s);
      end else if MemberIndex=0 then begin
        S:='No Device found!';
        MyMemo.Lines.Add(s);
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

    if RequiredLength>=length(DeviceInterfaceDetailData.DevicePath) then begin
      MyMemo.Lines.Add('ReqLength'+IntToStr(RequiredLength));
      SetupDiDestroyDeviceInfoList(HardwareDeviceInfo);
      Goto Ende;
    end;

    // 5 for AnsiChar 6 for WideChar 8 for 64bit windows
    DeviceInterfaceDetailData.cbSize := 5;
    // need 4+Marshal.DefaultCharSize !
    // Jan. 18 try 5/6 and 8
    repeat
      bResult := SetupDiGetDeviceInterfaceDetail(
                    HardwareDeviceInfo,
                    @DeviceInterfaceData,
                    @DeviceInterfaceDetailData,
                    RequiredLength,
                    RequiredLength,
                    Nil);

      if (not bResult) then begin
        Err:=GetLastError;
        if Err= ERROR_INVALID_USER_BUFFER then begin
          if DeviceInterfaceDetailData.cbSize = 8 then
            DeviceInterfaceDetailData.cbSize := 10;  // stop
          if DeviceInterfaceDetailData.cbSize = 6 then
            DeviceInterfaceDetailData.cbSize := 8;  // 8 for Win64
          if DeviceInterfaceDetailData.cbSize = 5 then
            DeviceInterfaceDetailData.cbSize := 6; //6 for WideChar
        end;
      end;

    until bResult or (DeviceInterfaceDetailData.cbSize = 10);


    if bResult=false then begin
      Err:=GetLastError;
      S:='Error '+IntToStr(Err)+' ';
      if Err= ERROR_INSUFFICIENT_BUFFER then
         S:=S+'ERROR_INSUFFICIENT_BUFFER';
      if Err= ERROR_INVALID_USER_BUFFER then
        S:=S+'ERROR_INVALID_USER_BUFFER';
      MyMemo.Lines.Add(s);

      SetupDiDestroyDeviceInfoList(HardwareDeviceInfo);

      Goto Ende;
    end;

    S:=DeviceInterfaceDetailData.DevicePath;  // PChar -> String
    Result:=S;
    //MyMemo.Lines.Add(S);
    MainForm.StringGrid1.RowCount:=succ( MemberIndex);
    MainForm.StringGrid1.Cells[0,MemberIndex]:=S;

    inc(MemberIndex);
  end;

Ende:

  FreeLibrary(DllHandle);
end;

end.
