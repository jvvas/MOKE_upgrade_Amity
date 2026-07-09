unit About;

// Copyright (C) 2000..06..08..12..14 Falk Mueller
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
    { Private declarations }
  public
    { Public declarations }
  end;

var
  AboutBox: TAboutBox;

implementation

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
var len : Cardinal;
    NotUsed : Cardinal;
    s : WideString;
    Handle : Cardinal;
    Buffer : array of WideChar;
    Index, i, Index2 : integer;
    VerValue : PVSFixedFileInfo;
    VerValueSize : DWord;

    CBuffer : array [0..1023] of Char;
begin
  // exe Version                           µ
  S:=ParamStr(0);
  len:=GetFileVersionInfoSize(PWideChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PWideChar(S), Handle, Len, Buffer) then begin
    VerQueryValue(Buffer, '\',Pointer(VerValue), VerValueSize);  // Jan. 18

    S:='exe-FileVersion: ';
    S:=S+ IntToStr(VerValue.dwFileVersionMS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionMS and $ffff)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS and $ffff);

    Version.Caption := S;
  end;

  // sys Version
  len:=GetWindowsDirectory(@CBuffer, 1024);
  if len=0 then begin
    exit;
  end;
  S:=String(CBuffer);
  if S[length(S)]='\' then
    S:=S+'system32\drivers\usblockin.sys'
  else
    S:=S+'\system32\drivers\usblockin.sys';
  len:=GetFileVersionInfoSize(PChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PChar(S), Handle, Len, Buffer) then begin

    VerQueryValue(Buffer, '\',Pointer(VerValue), VerValueSize);  // Jan. 18
    S:='sys-FileVersion: ';
    S:=S+ IntToStr(VerValue.dwFileVersionMS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionMS and $ffff)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS and $ffff);

    Label1.Caption := S;
  end;
end;

end.

