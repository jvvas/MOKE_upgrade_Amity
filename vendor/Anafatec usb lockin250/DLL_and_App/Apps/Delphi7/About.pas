unit About;

// Copyright (C) 2000..06..08..12..18 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt
//
// in 1.05
// TInOutForm.TimerOsziTimer(Sender
//       pred(nbitreturn) changed
// in 1.06
//   Oszi draws faster
//   Screen fonts scaling
//   add ComboboxXX.clear 
// in 1.0.0.11
//   starting in sync mode some initialization was missing
// in 1.0.0.12
//    support USBLockin Sernr. >30000 for A-B
// in 1.0.0.13     July 19
//    *.ini for ac/dc and A-B
// in 1.0.1.0 dec. 20
//      2nd set X1,y1, R1 and Phi1 from LIA50 Model2
//      long term data bugfix/save
//      4 Channel Oszi
//            IniFile.ReadBool('osziopt','Ch4On', false);
//            IniFile.ReadInteger('osziopt','Ch4Port', 0); // Status 
//      single->real
interface

uses Windows, SysUtils, Classes, Graphics, Forms, Controls, StdCtrls,
  Buttons, ExtCtrls;

type
  TAboutBox = class(TForm)
    Panel1: TPanel;
    ProgramIcon: TImage;
    ProductName: TLabel;
    Version: TLabel;
    Copyright: TLabel;
    OKButton: TButton;
    Label1: TLabel;
    Label2: TLabel;
    procedure OKButtonClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
  private
  public
    procedure GetVersionInfo;
  end;

var
  AboutBox: TAboutBox;

implementation

uses Exch, InOut;

{$R *.dfm}

procedure TAboutBox.OKButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TAboutBox.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose:=true;
end;

procedure TAboutBox.FormCreate(Sender: TObject);
begin
  GetVersionInfo();
end;

procedure TAboutBox.GetVersionInfo;
var len : Cardinal;
    NotUsed : Cardinal;
    s : String;
    Handle : Cardinal;
    Buffer : array of WideChar;
    Index : integer;

    CBuffer : array [0..1023] of Char;
begin

  if USBLockin then begin
    ProductName.Caption := 'USB Lockin';
  end else begin
    ProductName.Caption := 'PCI Lockin LIA'
      +IntToStr(InOutForm.LiaVersion);
    if InOutForm.LiaVersion=50 then
      ProductName.Caption := ProductName.Caption
          +' Model ' + IntToStr(InOutForm.LiaModel);  //dec. 20
  end;

  // exe Version
  S:=ParamStr(0);
  len:=GetFileVersionInfoSize(PChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PChar(S), Handle, Len, Buffer) then begin
    Index:=Pos('FileVersion', WideString(Buffer));
    if Index>0 then begin
      S := copy(WideString(Buffer), Index+13, 10);
      Version.Caption := 'exe-Version: '+S;
    end;
  end;


  // sys Version
  //len:=GetWindowsDirectory(@CBuffer, 1024);
  len:=GetSystemDirectory(@CBuffer, 1024);
  if len=0 then begin
    exit;
  end;
  S:=String(CBuffer);
  if S[length(S)]<>'\' then S:=S+'\';

  if USBLockin then
    //S:=S+'system32\drivers\usblockin.sys'
    S:=S+'drivers\usblockin.sys'
  else
    //S:=S+'System32\drivers\LockinBoard.sys';
    S:=S+'drivers\LockinBoard.sys';

  len:=GetFileVersionInfoSize(PChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PChar(S), Handle, Len, Buffer) then begin
    Index:=Pos('FileVersion', WideString(Buffer));
    if Index>0 then begin
      S := copy(WideString(Buffer), Index+13, 10);
      Index:=Pos(' ', S);
      if Index>1 then S:=copy(S, 1, Index-1);
      Label1.Caption := 'sys-Version: '+S;
    end;
  end;
end;

end.

