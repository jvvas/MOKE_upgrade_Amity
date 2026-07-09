unit About;

// Copyright (C) 2000..06..08..12..14..20 Falk Mueller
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
//   support A-B in 3xx devices
//  StartDvice more Error handlibg
// in 1.0.0.13
//   bugfix oszi longterm data, need new driver
// dnc fit SHO
// bugfix bugfix dnc, sweep length was wrong
// in 1.0.0.14
// dec. 20 bugfix sweep with <> 256 points

// Jan. 24 in 1.0.1.15
//       About with Model Nr. for PCI-Cards
//       LeseI2CBit with ShortWaitTime(100)

// 1.0.1.16   was used for x64

// Aug. 24 Timeconst. for  LIAVersion=50 Model>2
//       1.0.1.17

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
    procedure GetVersionInfo;
  end;

var
  AboutBox: TAboutBox;

implementation

{$R *.dfm}

uses Exch, InOut;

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

  // Jan. 24 from delphi 7 source
  if USBLockin then begin
    ProductName.Caption := 'USB Lockin';
  end else begin
    ProductName.Caption := 'PCI Lockin LIA'
      +IntToStr(InOutForm.LiaVersion);
    if InOutForm.LiaVersion=50 then
      ProductName.Caption := ProductName.Caption
          +' Model ' + IntToStr(InOutForm.LiaModel);  //dec. 20
  end;


  GetVersionInfo();
end;

procedure TAboutBox.GetVersionInfo;
var len : Cardinal;
    NotUsed : Cardinal;
    s : WideString;
    //Handle : Cardinal;
    Buffer : array of WideChar;
    VerValue : PVSFixedFileInfo;
    VerValueSize : DWord;

    CBuffer : array [0..1023] of Char;
begin
  // exe Version                           µ
  S:=ParamStr(0);
  len:=GetFileVersionInfoSize(PWideChar(S) , NotUsed);
  setlength(Buffer, len);
  if GetFileVersionInfo(PWideChar(S), 0, Len, Buffer) then begin
    VerQueryValue(Buffer, '\',Pointer(VerValue), VerValueSize);  // Jan. 18

    S:='exe-FileVersion: ';
    S:=S+ IntToStr(VerValue.dwFileVersionMS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionMS and $ffff)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS shr 16)+'.';
    S:=S+ IntToStr(VerValue.dwFileVersionLS and $ffff);
    Version.Caption := S;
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
  if GetFileVersionInfo(PChar(S), 0, Len, Buffer) then begin // May 18 handle is ignired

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

