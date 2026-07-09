unit MyDSP;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Grids, ExtCtrls,
  InOut, 
  IniFiles, ExCh, // for Ini
  StdCtrls;

type
  TMyDSPForm = class(TForm)
    Timer1: TTimer;
    StringGrid1: TStringGrid;
    Edit1: TEdit;
    Edit2: TEdit;
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Timer2: TTimer;
    Button7: TButton;
    procedure Timer1Timer(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Edit1KeyPress(Sender: TObject; var Key: Char);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button7Click(Sender: TObject);
  private
    OffData : integer;
  public
    { Public declarations }
  end;

var
  MyDSPForm: TMyDSPForm;

implementation

{$R *.dfm}

procedure TMyDSPForm.Timer1Timer(Sender: TObject);
var i, val : integer;
begin
  for i:=0 to 31 do begin
    val:=InOutForm.GetChannel32(i+$0c0);
    StringGrid1.Cells[1,i]:=IntToHex(Val,8);
  end;
end;

procedure TMyDSPForm.FormCreate(Sender: TObject);
var i : integer;
    Temp : integer;
begin
  for i:=0 to 31 do
    StringGrid1.Cells[0,i]:=IntToSTr(i);
  StringGrid1.ColWidths[0]:=50;

  Temp:=IniFile.ReadInteger('MyDSP','FormPosLeft',10);
  if (Temp+20)>Screen.DesktopWidth then Temp:=20;
  Left:=Temp;

  Top:=IniFile.ReadInteger('MyDSP','FormPosTop',1);

end;

procedure TMyDSPForm.Edit1KeyPress(Sender: TObject; var Key: Char);
var Val, Addr : integer;
begin
  if key=#13 then begin
    Val:=StrToInt(Edit1.Text);
    Addr:=StrToInt(Edit2.Text)+192;
    InOutForm.SetChannel32(Addr, Val);

  end;
end;

procedure TMyDSPForm.Button1Click(Sender: TObject);
begin
  InOutForm.SetChannel32(4, 8+5);  // June12 +5
  InOutForm.SetChannel32(5, dword($9f000000));
  sleep(10);
  InOutForm.SetChannel32(4, 5);  // June12 4);
end;

//Write
procedure TMyDSPForm.Button2Click(Sender: TObject);
var i, j : integer;
begin
  InOutForm.SetChannel32(4, 8+5);  // June12 +5
  // $84 Buffer 1 write
  // 15 don’t care bits and 9 buffer address bits
  InOutForm.SetChannel32(5, dword($84000000));
  sleep(1);
  for j:=0 to 31 do begin
    i:=j+1;
    InOutForm.SetChannel32(5, i+ (i shl 16));
    sleep(1);
  end;
  InOutForm.SetChannel32(4, 5);  // June12 4);
end;

//Read
procedure TMyDSPForm.Button3Click(Sender: TObject);
var i : integer;
    val : integer;
begin
  Timer1.Enabled:=False;
  InOutForm.SetChannel32(4, 8+5);  // June12 +5
  // $D4 Buffer read
  // three address bytes
  InOutForm.SetChannel32(5, dword($D4000000));
  sleep(100);
  InOutForm.SetChannel32(5, 0); // dummy
  for i:=0 to 31 do begin
    InOutForm.SetChannel32(5, 0); // Shift data
    sleep(100);
    val:=InOutForm.GetChannel32($10);
    StringGrid1.Cells[1,i]:=IntToHex(Val,8);
  end;

  InOutForm.SetChannel32(4, 5);  // June12 4);
end;

// buffer -> Page
procedure TMyDSPForm.Button5Click(Sender: TObject);
begin
  InOutForm.SetChannel32(4, 8+5);  // June12 +5
  // Buffer to Main Memory Page Program with Built-in Erase
  // $83 Buffer 1
  // three address bytes
  InOutForm.SetChannel32(5, dword($830ffe00));
  sleep(1);
  InOutForm.SetChannel32(4, 5);  // June12 4);
end;


// PageRead
procedure TMyDSPForm.Button4Click(Sender: TObject);
var i : integer;
    val : integer;
begin
  Timer1.Enabled:=False;
  InOutForm.SetChannel32(4, 8+5);  // June12 +5
  sleep(10);
  // $D2 Page read
  // three address bytes
  InOutForm.SetChannel32(5, dword($D20ffe00));
  sleep(100);
  // 4 don’t care bytes.
  InOutForm.SetChannel32(5, 0);
  for i:=0 to 31 do begin
    InOutForm.SetChannel32(5, 0); // Shift data
    sleep(100);
    val:=InOutForm.GetChannel32($10);
    StringGrid1.Cells[1,i]:=IntToHex(Val,8);
  end;

  InOutForm.SetChannel32(4, 5);  // June12 4);
end;


procedure TMyDSPForm.Button6Click(Sender: TObject);
var BaseAddr : longint;
begin
  Timer2.Enabled:=not Timer2.Enabled;
  if Timer2.Enabled then begin
    Button6.Caption:='Ramp is on';
  end else begin
    Button6.Caption:='Ramp is off';

      // Offset -> 0
    BaseAddr:=$40;
    InOutForm.SetChannel32(BaseAddr+8, 0);
    BaseAddr:=$50;
    InOutForm.SetChannel32(BaseAddr+8, 0);
  end;
end;

procedure TMyDSPForm.Timer2Timer(Sender: TObject);
var BaseAddr : longint;
begin
  OffData:=oFFData +   $10000;  // 1000
  OffData:=oFFData and $fff00;// f000

  // Offset
  BaseAddr:=$40; // default Channel 0
  InOutForm.SetChannel32(BaseAddr+8, OffData -  $7000);
  BaseAddr:=$50;
  InOutForm.SetChannel32(BaseAddr+8, OffData-  $7000);


end;

procedure TMyDSPForm.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('MyDSP','FormPosLeft', Left);
  IniFile.WriteInteger('MyDSP','FormPosTop', Top);
end;

procedure TMyDSPForm.Button7Click(Sender: TObject);
var i : integer;
    val : integer;
begin
  Timer1.Enabled:=False;
  for i:=0 to 31 do begin
    val:=InOutForm.GetChannel32($100+i);
    StringGrid1.Cells[1,i]:=IntToHex(Val,8);
  end;
end;

end.
