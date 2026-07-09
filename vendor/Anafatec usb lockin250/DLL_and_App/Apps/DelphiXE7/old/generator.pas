unit generator;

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

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Buttons;

type
  TGenForm = class(TForm)
    BitBtn1: TBitBtn;
    Panel1: TPanel;
    Edit1: TEdit;
    Label1: TLabel;
    Timer1: TTimer;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    Panel2: TPanel;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    CheckBox5: TCheckBox;
    CheckBox6: TCheckBox;
    CheckBox7: TCheckBox;
    CheckBox8: TCheckBox;
    Edit2: TEdit;
    Label2: TLabel;
    procedure BitBtn1Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Edit1KeyPress(Sender: TObject; var Key: Char);
    procedure FormDestroy(Sender: TObject);
    procedure Edit2KeyPress(Sender: TObject; var Key: Char);
  private
    square : integer;
    Ramp : integer;
    ampl : integer;
    CheckBox : array[0..7] of TCheckBox;
    DigitalOut : dword;
    Data : array[0..7] of dword;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  GenForm: TGenForm;

implementation

uses InOut, Exch;

{$R *.dfm}

procedure TGenForm.BitBtn1Click(Sender: TObject);
begin
  if BitBtn1.Caption='Start' then begin
    BitBtn1.Caption:='Stop';
    Timer1.Enabled:=true;
  end else begin
    BitBtn1.Caption:='Start';
    Timer1.Enabled:=false;
  end;
end;

procedure TGenForm.Timer1Timer(Sender: TObject);
var output : dword;
    tempOut : dword;
    i : integer;
begin
  Output:=0;
  if RadioButton1.Checked=true then begin
    square:=1-square;
    output:=Square*ampl;
  end;
  if RadioButton2.Checked=true then begin
    Ramp:=(Ramp+1) and $0f;
    Output:=Ramp*ampl;
  end;

  tempOut:=(Output and $0ffffff) shl 8;
  for i:=0 to 7 do begin
    Data[i]:=(Data[i] and $0ff) or tempOut;
    if CheckBox[i].Checked then
     InOutForm.SetChannel32(i+32, Data[i]);
  end;

end;

procedure TGenForm.FormCreate(Sender: TObject);
var Key : Char;
begin
  Top:=IniFile.ReadInteger('Generator','FormPosTop',10);
  Left:=IniFile.ReadInteger('Generator','FormPosLeft',10);

  square:=0;  Ramp:=0;

  Key:=#13;
  Edit1KeyPress(Edit1, Key);

  CheckBox[0]:=CheckBox1;
  CheckBox[1]:=CheckBox2;
  CheckBox[2]:=CheckBox3;
  CheckBox[3]:=CheckBox4;
  CheckBox[4]:=CheckBox5;
  CheckBox[5]:=CheckBox6;
  CheckBox[6]:=CheckBox7;
  CheckBox[7]:=CheckBox8;

end;

procedure TGenForm.Edit1KeyPress(Sender: TObject; var Key: Char);
begin
  with Sender as TEdit do begin
    Color:=clSilver;
    if key=#13 then
      try
        Ampl:=StrToInt(Text);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
        Beep;
      end;
  end;
end;

procedure TGenForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('Generator','FormPosTop',Top);
  IniFile.WriteInteger('Generator','FormPosLeft',Left);
end;

procedure TGenForm.Edit2KeyPress(Sender: TObject; var Key: Char);
begin
  with Sender as TEdit do begin
    Color:=clSilver;
    if key=#13 then
      try
//        DigitalOut:=StrToInt(Text) and $ff;
        DigitalOut:=StrToInt(Text);
        Text:=IntToStr(DigitalOut);

        //        Data[0]:=(Data[0] and $ffffff00) or DigitalOut;
        //InOutForm.SetChannel32(0, Data[0]);
        InOutForm.SetChannel32(32+8, DigitalOut);

        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
        Beep;
      end;
  end;
end;

end.
