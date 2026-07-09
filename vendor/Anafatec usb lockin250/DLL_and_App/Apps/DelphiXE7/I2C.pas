unit I2C;

// Copyright (C) 08 Falk Mueller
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

procedure ReadI2C_SEQ(addr: word; cnt: word; var result: array of byte);

implementation

uses  Math,
      InOut;


procedure warten;
begin
  InOutForm.ShortWaitTime(10);// µ sec 10 <=> 100kHz
end;

procedure SetSDA;
begin
  // SetLockInCPort (dataand, dataor : dword);
  // $1 = SDA  Bit$2 = drive 1=on
  InOutForm.SetLockInCPort (0, $30000);
  warten;
end;

procedure ResetSDA;
begin                 { $1 = SDA  Bit$2 = drive 1=on}
  InOutForm.SetLockInCPort ($10000, $20000);
  warten;
end;

procedure DisableWriteSDA;
begin
  // just works without interrupt
  //cporth:= cporth and (not $2);
  InOutForm.SetLockInCPort ($20000, 0);
  warten;
end;

procedure EnableWriteSDA;
begin
  //cporth:= cporth or $2;
  InOutForm.SetLockInCPort ($0, $20000);
end;

procedure SetSCL;
begin                 { $4 = SSCL}
  //cporth:= cporth or $4;
  InOutForm.SetLockInCPort ($0, $40000);
  warten;
end;

procedure ResetSCL;
begin                 { $4 = SSCL}
  //cporth:= cporth and (not $4);
  InOutForm.SetLockInCPort ($40000, 0);
  warten;
end;


function LeseI2CBit : byte;
var i : integer;
begin
  DisableWriteSDA;
  //i:=InOutForm.GetChannal32(0);
  // ReadPortDW (basis, highword, lowword);
  InOutForm.ShortWaitTime(100);
  // April 24
  // clear overload dword, but IRQ is off, so no need
  // for tqice
  InOutForm.GetStatusLockin(i); // twice ???
  //get data
  InOutForm.GetStatusLockIn(i); // twice ???
  LeseI2CBit:=(i and $8) shr 3;
end;

{*******************************************************}

{*******************************************************}

procedure WriteByte(b: byte);
var i, bit: byte;
    l : integer;
begin
  for i:=7 downto 0 do begin
    ResetSCL;

    bit:=(b shr i) and $1;
    if bit=1 then SetSDA else ResetSDA;

    SetSCL;
  end;

  ResetSCL;
  DisableWriteSDA;
  SetSCL;
  l:=0;
  while (LeseI2CBit<>0) and (l<10000) do inc(l);

  ResetSCL;
end;

function readbyte: byte;
var b, i: byte;
begin
  b:=0;

  for i:=7 downto 0 do begin
    SetSCL;

    b:=b+(LeseI2CBit shl i);
    warten;

    ReSetSCL;
  end;
  readbyte:=b;
end;


procedure StartConv;
begin
  ResetSCL;
  SetSDA;
  SetSCL;
  ResetSDA; {high -> low => start cont.}
end;

procedure StopConv;
begin
  ResetSDA;
  SetSCL;
  SetSDA;
end;

{*****************************************************}
procedure ReadI2C_SEQ(addr: word; cnt: word; var result: array of byte);
var
  eepromaddr: word;
  ee16: packed array[0..1] of byte absolute eepromaddr;
  i: word;
begin
  eepromaddr:=addr and $7FF;

  StartConv;
  WriteByte($A0+((ee16[1] and $7) shl 1)+0);
  WriteByte(ee16[0]);

  SetSDA;

  StartConv;
  WriteByte ($A0+((ee16[1] and $7) shl 1)+1);

  for i:=0 to cnt-2 do
  begin
    result[i]:=readbyte;

    ResetSDA;
    SetSCL;
    ResetSCL;

    DisableWriteSDA;
  end;

  result[cnt-1]:=readbyte;

  {No Ack Takt nachahmen}
  SetSCL;
  ResetSCL;
  ResetSDA;

  StopConv;
end;

function ReadI2C (addr: word) : Single;
var x : single;
    b : Array[0..3] of byte absolute x;
begin
  InOutForm.SetLockInCPort ($40, 0);  // Interrupt off

  ReadI2C_SEQ(addr*4, 4, b);
  if isNan(x) then Result:=0
  else Result:=x;

 // Result:=0;

  InOutForm.SetLockInCPort (0, $40);// 40=Interrupt on
end;


end.
