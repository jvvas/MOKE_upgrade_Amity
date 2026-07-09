unit ExCh;

// Copyright (C) 2000..05 Falk Mueller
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

uses IniFiles;
const
  maxCountLockinChannels = 6;//   fast : AD, slowAD
                             //   slow : X, Y, R, Phi
  maxCountADCWindow = 8+ maxCountLockinChannels -1; // first AD later! lockin
      //allways sub 1    cs2 = 4 => 2*cs2 = 8 ; cs24 = 8
  maxCountDACWindow = 8-1; //allways sub 1
  maxCountWindow = maxCountDACWindow+1   // 0..maxCount = Maxcount+1
                 + maxCountADCWindow+1
                 - 1;
  IntFreqenz = 39063;               

type TLockIn = record
       Freq : real;
       Amplitude : real;
       Phase : single;
       Harm : integer;
       PLLOn : integer;//1=On; 0=Off
       Switch : integer;
      end;

type
  tDisplay = record
    Channel : integer;
    Scale : single;
    Offset : single;
    PhysUnit : String[3];
  end;

  TMyPhysUnitString = String[4];

  TIOScale = class(TObject)
    IOPort : longint;
    Off  : single;
    Scale : single;
    Min  : LongInt;
    Max  : LongInt;
    Res  : LongInt;
    Inv  : boolean; //0 = not / else
    physUnit : TMyPhysUnitString;
  end;

  TSpektDaten = record
            X : single;
            Y0 : single;
            Y1 : single;
          end;
  TSpektDatenArr = array [0..1024] of TSpektDaten;
  TPSpektDatenArr = ^TSpektDatenArr;

type TIDataArray = packed record // Oszi
  length : Integer;
  data : Array[1..512] of integer;
//  deltat : Real;
  end;

type TRDataArray = record // Oszi
  length : Integer;
  data : Array[1..512] of real;
end;

//type TOsziInitList = packed record  // Oszi
//  IdleCounts : integer;
//  Port : array [0..3] of integer;
//end;

type TDSPBuffer = packed record
  Addr : cardinal;
  Data : Array[0..15] of cardinal;
end;



var
  LockIn : TLockIn;
  IniFile : TIniFile;

  IOScale     : array[0..maxCountWindow] of TIOScale;
  DACScale    : array[0..maxCountDACWindow] of TIOScale absolute IOScale;
  ADCScale    : array[-MaxCountDACWindow-1..maxCountADCWindow] of TIOScale absolute IOScale;

  IDataArray : array [0..4] of ^TIDataArray; //Oszi2
  RDataArray : array [0..3] of ^TRDataArray; //[0] is time
  OsziPortList : record TimeBase : single; Port : array [0..3] of integer; end;

  USBLockin : boolean;
  ShortIniName : string; // May 18
  Support_AMinusB : boolean; // May 19


procedure OeffneIniDatei;
function StrToFloat( S : String) : real; // Oct. 18

implementation

uses
  SysUtils, Dialogs,
  System.UITypes; // win64


//May 18 now argument at program start OK
procedure OeffneIniDatei;
var
  pathToIni, IniName: string;
begin
  PathToIni:=ExtractFilePath(ParamStr(0));
  if ParamCount=0 then begin // no Parameter
    ShortIniName:='User.ini';
    IniName:=PathToIni+ShortIniName;
  end else begin // May 18 may start with ini name as Argument
    ShortIniName:=ParamStr(1);
    IniName:=PathToIni+ShortIniName;
    if ExtractFileExt(IniName)<>'ini' then
      IniName:=IniName+'.ini';
    if not FileExists(IniName) then begin
      MessageDlg(IniName+' not found!'+#13+'File will be created.', mtInformation,
        [mbOk], 0);
    end;
  end;

  IniFile:= TIniFile.Create (IniName);
end;

/////////////////////////////////////////////////////
// May 18 now here
function StrToFloat( S : String) : real;
var
  Index : Integer;
begin
  if FormatSettings.DecimalSeparator='.' then begin
    Index:=pos(',',S);
    if Index>0 then
      S[Index]:=char('.');
  end;
  if FormatSettings.DecimalSeparator=',' then begin
    Index:=pos('.',S);
    if Index>0 then S[Index]:=',';
  end;
  Result:=SysUtils.StrToFloat(S);
end;



begin

end.
