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

  TIOScale = class(TObject)
    IOPort : longint;
    Off  : single;
    Scale : single;
    Min  : LongInt;
    Max  : LongInt;
    Res  : LongInt;
    Inv  : boolean; //0 = not / else
    physUnit : String[4];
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
  

procedure OeffneIniDatei;

implementation

procedure OeffneIniDatei;
var pathToIni: string;
    i : integer;
begin
  PathToIni:=ParamStr(0);
  i:=length(PathToIni);
  repeat
    dec(i);
  until PathToIni[i]='\';
  delete(PathToIni,i+1,length(PathToIni));

  IniFile:= TIniFile.Create (PathToIni+'User.ini');
end;

begin

end.
