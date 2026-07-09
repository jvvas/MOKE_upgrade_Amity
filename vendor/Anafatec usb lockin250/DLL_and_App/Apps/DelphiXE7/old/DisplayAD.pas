unit DisplayAD;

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
  Dialogs, ExtCtrls, StdCtrls;

type
  TDisplayADForm = class(TForm)
    Timer1: TTimer;
    procedure FormHide(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    ADLabel : array[0..8] of TLabel;
  public
    { Public declarations }
  end;

var
  DisplayADForm: TDisplayADForm;

implementation

uses InOut, ExCh;

{$R *.dfm}

procedure TDisplayADForm.FormHide(Sender: TObject);
begin
  Timer1.Enabled:=false;
end;

procedure TDisplayADForm.FormShow(Sender: TObject);
begin
  Timer1.Enabled:=true;
end;

procedure TDisplayADForm.Timer1Timer(Sender: TObject);
var i : integer;
    Value : double;
    S : string;
begin
//  for i:=0 to 6 do begin
  for i:=0 to 7 do begin
//    Value:=InoutForm.GetChannal32(i+1)*ADCScale[i].Scale;
    Value:=InoutForm.GetChannel32(i+32)*ADCScale[i].Scale;
    S:=FloatToStrF(Value,ffFixed,12,0);
    ADLabel[i].Caption:= S + ' '+ADCScale[i].physUnit ;
  end;
end;

procedure TDisplayADForm.FormCreate(Sender: TObject);
var i : integer;
begin
  Top:=IniFile.ReadInteger('DisplayAD','FormPosTop',10);
  Left:=IniFile.ReadInteger('DisplayAD','FormPosLeft',10);

//  for i:=0 to 6 do begin
  for i:=0 to 7 do begin
    ADLabel[i]:=TLabel.Create(DisplayADForm);
    ADLabel[i].Parent:= DisplayADForm;
    ADLabel[i].Name:='Label1'+IntToStr(i+7);
    ADLabel[i].Caption:='AUXin '+IntToStr(i+1)+' = ';
    ADLabel[i].Top:=20+i*20;
    ADLabel[i].Left:=20;
  end;
{  for i:=0 to 7 do begin
    ADLabel[i]:=TLabel.Create(DisplayADForm);
    ADLabel[i].Parent:= DisplayADForm;
    ADLabel[i].Name:='Label1'+IntToStr(i);
    ADLabel[i].Alignment:=taRightJustify;
    ADLabel[i].Top:=20+i*20;
    ADLabel[i].Left:=140;
    ADLabel[i].Caption:='-1';
  end;
}  
end;

procedure TDisplayADForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('DisplayAD','FormPosTop',Top);
  IniFile.WriteInteger('DisplayAD','FormPosLeft',Left);
end;

end.
