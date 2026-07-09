unit ExCh;

// Copyright (C) 2000..08 Falk Mueller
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
  maxCountLockinChannels = 6+4;//   fast : AD, slowAD
                             //   slow : X, Y, R, Phi
                             //   2nd  : X1, Y1, R1, Phi1 dec. 20 LIA50/model 2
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
       Phase : real;
       Harm : integer;
       PLLOn : integer;//1=On; 0=Off
       Switch : integer;
       RefInLevelHigh : boolean; //dec. 20 if pll ?off this level is used
       TiggerOn : integer;       //dec. 20 <1 = off
      end;

type
  tDisplay = record
    Channel : integer;
    Scale : real;
    Offset : real;
    PhysUnit : String[3];
  end;

  TIOScale = class(TObject)
    IOPort : longint;
    Off  : real;
    Scale : real; // single
    Min  : LongInt;
    Max  : LongInt;
    Res  : LongInt;
    Inv  : boolean; //0 = not / else
    physUnit : String[4];
  end;

  TSpektDaten = record
            X : real;
            Y0 : real;
            Y1 : real;
          end;
  TSpektDatenArr = array [0..1024] of TSpektDaten;
  TPSpektDatenArr = ^TSpektDatenArr;

type TIDataArray = packed record // Oszi
  length : Integer;
  data : Array[0..512] of integer; // de. 20 1->0
//  deltat : Real;
  end;

type TRDataArray = record // Oszi
  length : Integer;
  data : Array[0..512] of real;    // de. 20 1->0
end;

type TDSPBuffer = packed record
  Addr : longint;
  Data : Array[0..15] of cardinal;
end;


//type TOsziInitList = packed record  // Oszi
//  IdleCounts : integer;
//  Port : array [0..3] of integer;
//end;

var
  LockIn : TLockIn;
  IniFile : TIniFile;

  IOScale     : array[0..maxCountWindow] of TIOScale;
  DACScale    : array[0..maxCountDACWindow] of TIOScale absolute IOScale;
  ADCScale    : array[-MaxCountDACWindow-1..maxCountADCWindow] of TIOScale absolute IOScale;

  IDataArray : array [0..4] of ^TIDataArray; //Oszi2
  RDataArray : array [0..4] of ^TRDataArray; //[0] is time Jan.21 3->4
  OsziPortList : record TimeBase : real; Port : array [0..4] of integer; end; // Jan.21 3->4

  USBLockin : boolean;
  ShortIniName : string;
  Support_AMinusB : boolean; // May 19
  

procedure OeffneIniDatei;
function StrToFloat(S : String) : real;


implementation

uses SysUtils, Dialogs;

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
  if DecimalSeparator='.' then begin
    Index:=pos(',',S);
    if Index>0 then
      S[Index]:=char('.');
  end;
  if DecimalSeparator=',' then begin
    Index:=pos('.',S);
    if Index>0 then S[Index]:=',';
  end;
  Result:=SysUtils.StrToFloat(S);
end;


/////////////////////////////////////////////////////

begin

end.
