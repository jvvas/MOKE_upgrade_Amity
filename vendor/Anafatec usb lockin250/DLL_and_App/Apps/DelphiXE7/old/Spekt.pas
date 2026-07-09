unit Spekt;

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
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls,
  Exch, Buttons;

const
  ArrCount = 4096;// means 0..4096
  BufferCount = 1024;

TYPE
  tBufferType = single;
  tBuffer = ARRAY [0..ArrCount] OF tBufferType;
  ptBuffer = ^tBuffer;

type
  TSpektForm = class(TForm)
    Panel1: TPanel;
    Edit3: TEdit;
    Edit4: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    Image1: TImage;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    ComboBox1: TComboBox;
    Label11: TLabel;
    Edit6: TEdit;
    Edit7: TEdit;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Edit5: TEdit;
    Edit8: TEdit;
    EditComment: TEdit;
    Label5: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Panel2: TPanel;
    SaveButton: TSpeedButton;
    ScanButton: TSpeedButton;
    RepeatButton: TSpeedButton;
    ButtonCopy: TSpeedButton;
    SpeedButton4: TSpeedButton;
    SaveAsButton: TSpeedButton;
    SaveDialog1: TSaveDialog;
    Memo1: TMemo;
    ComboBox2: TComboBox;
    Label1: TLabel;
    procedure EditChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure DisplayData (Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure CancelButton1Click(Sender: TObject);
    procedure DoButtonClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure Edit3KeyPress(Sender: TObject; var Key: Char);
    procedure Edit4KeyPress(Sender: TObject; var Key: Char);
    procedure Edit6KeyPress(Sender: TObject; var Key: Char);
    procedure Edit7KeyPress(Sender: TObject; var Key: Char);
    procedure SpeedButton4Click(Sender: TObject);
    procedure SaveAsButtonClick(Sender: TObject);
    procedure ButtonCopyClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure SaveButtonMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ComboBox2Change(Sender: TObject);
  private
    tempSingle : single;
    Save_Cursor : TCursor;
    DelimiterSave : string;
    SetDelayBeforAqu : single;
    SetSpektDelay : single;
    Ustart, UStep, UStop : single;
    Stop : boolean;
    gain : single;
    History, Average, DataPoints, xScale : integer;
    Buffer : array[0..BufferCount] of ptBuffer;
    ch : integer;
    BitImage : TBitmap;
    ColorTable : array[0..14] of TColor;
    procedure LoadNamesAndDefaults (ItemString : String);
    procedure FillDelimiterSave;
    procedure DoSpekt(kind : integer);
    procedure FillColorTable;
  public
    Daten : TPSpektDatenArr;
    XPhysUnit : string;
    YPhysUnit : string;
    Continuous : integer;
    procedure SaveFile(BasisFilaName : string);
    procedure UseSpektOptions;
    procedure DisplaySpectra;

  end;

var
  SpektForm: TSpektForm; // 08/24/01

implementation

uses inout, MAIN, SpektOption;

const EnterKey : char = #13;
{$R *.DFM}

procedure TSpektForm.FormCreate(Sender: TObject);
var Key: Char;
    i, j : integer;
begin
  new(Daten);

  Top:=IniFile.ReadInteger('Spekt','FormPosTop',10);
  Left:=IniFile.ReadInteger('Spekt','FormPosLeft',10);

  Edit3.Text:=IniFile.ReadString('Spekt','Edit3','0');
  Key:=EnterKey;
  Edit3KeyPress(Sender, Key);

  ComboBox2.Items:=InoutForm.ComboBox1.Items;
  ComboBox1.ItemIndex:=IniFile.ReadInteger('Spekt','ItemString',0);
  ComboBox1Change(Sender);

  Label11.Caption:='µs';
  Label12.Caption:='µs';
  Label17.Caption:='';
  Label18.Caption:='';
  Label19.Caption:='';
  Label20.Caption:='';
  Label21.Caption:='';
  Label22.Caption:='';

  Image1.Canvas.Brush.Color:=clWhite;
  Image1.Canvas.FillRect(Rect(0,0,Image1.Width,Image1.Width));

  History:=1; DataPoints:=2024;
  for i:=0 to History do begin
    GetMem(Buffer[i], sizeOf(integer) * succ(DataPoints));
    for j:=0 to datapoints do
      Buffer[i]^[j]:=0;
  end;

  UseSpektOptions;


  BitImage := TBitmap.Create;
  BitImage.Height:=Image1.Height;
  BitImage.Width:=Image1.Width;
  BitImage.PixelFormat:=pf8Bit;
  BitImage.Canvas.Brush.Color:=clWhite;
  BitImage.Canvas.FillRect(Rect(0,0,BitImage.Width,BitImage.Height));
  Image1.Canvas.Draw(0,0,BitImage);

  FillColorTable;

end;

procedure TSpektForm.EditChange(Sender: TObject);
begin
  with Sender as TEdit do
   Color:=clSilver;
end;


procedure TSpektForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caHide;
end;

procedure TSpektForm.CancelButton1Click(Sender: TObject);
begin
  Close;
end;

procedure TSpektForm.DoButtonClick(Sender: TObject);
begin
  if ScanButton.Down then begin

    if IniFile.ReadBool('SpektOpt','Contin',false) then
      Continuous := 0
    else
      Continuous := -1;

    repeat
      Save_Cursor := Screen.Cursor;
      Screen.Cursor := crHourglass;
      MainForm.Timer1.Enabled:=false;
      Application.ProcessMessages;

      DoSpekt(ComboBox1.ItemIndex);
      DisplaySpectra;
      
      repeat
        Application.ProcessMessages;
      until Screen.Cursor <> crHourglass; //wait for DisplaySpectra;
      if continuous>=0 then inc(continuous);

    until (not RepeatButton.Down) or (not ScanButton.Down);
    ScanButton.Down:=false;
  end else begin
    Screen.Cursor:=Save_Cursor;
  end;

  SaveButton.Enabled:=true;
  SaveAsButton.Enabled:=true;
  ButtonCopy.Enabled:=true;

//  Application.ProcessMessages;
end;

procedure TSpektForm.DisplayData (Sender: TObject);
var i : integer;
    XMin, YMin, XMax, YMax : single;
    XGain, YGain : single;
begin
  Image1.Canvas.Brush.Color:=clWhite;
  Image1.Canvas.FillRect(Rect(0,0,Image1.Width,Image1.Width));

  //   X
  XMin:=Daten^[0].X; XMax:=XMin;
  for i:=1 to 511 do begin
    if Daten^[i].X<XMin then XMin:=Daten^[i].X;
    if Daten^[i].X>XMax then XMax:=Daten^[i].X;
  end;
  try
    if XMin<>XMax then XGain:= 255 / (XMax-XMin)
    else XGain:=0;
  except
    XGain:=0;
  end;

  // Y
  YMin:=Daten^[1].Y0; YMax:=YMin;
  for i:=2 to 511 do begin
    if Daten^[i].Y0<YMin then YMin:=Daten^[i].Y0;
    if Daten^[i].Y0>YMax then YMax:=Daten^[i].Y0;
  end;
  try
    if YMin<>YMax then YGain:= 255 / abs(YMax-YMin) //abs
    else YGain:=0;
  except
    YGain:=0;
  end;

  Label17.Caption:=FloatToStrF(YMax,ffGeneral,5,0);
  Label18.Caption:=FloatToStrF(YMin,ffGeneral,5,0);
  Label19.Caption:=FloatToStrF(XMin,ffGeneral,5,0);
  Label20.Caption:=FloatToStrF(XMax,ffGeneral,5,0);
  Label21.Caption:=YPhysUnit;
  Label22.Caption:=XPhysUnit;

  case ComboBox1.ItemIndex of
  0 : begin //i_s
    for I:=1 to 255 do
      Image1.Canvas.Pixels [round((Daten^[i].X-XMin)*XGain),
        round((YMax-Daten^[i].Y0)*YGain)]:=clBlue;

    for I:=511 downto 256  do
      Image1.Canvas.Pixels [round((Daten^[i].X-XMin)*XGain),
        round((YMax-Daten^[i].Y0)*YGain)]:=clGreen;
  end;

  1,  3 : begin //I_U, SCM
    for I:=1 to 511 do
      Image1.Canvas.Pixels [round((Daten^[i].X-XMin)*XGain),
        round((YMax-Daten^[i].Y0)*YGain)]:=clBlue;
  end;

  2 : begin //regler
    for I:=1 to 511 do
      Image1.Canvas.Pixels [round((Daten^[i].X-XMin)*XGain),
        round((YMax-Daten^[i].Y0)*YGain)]:=clBlue;
    Canvas.Pen.Color := clLtGray;
    Image1.Canvas.MoveTo (50,0);
    Image1.Canvas.LineTo (50,256);
  end;

  end; //of case
  Screen.Cursor :=Save_Cursor;

  if IniFile.ReadBool('SpektOpt','AutoSave',false) then
    SaveFile(IniFile.ReadString('SpektOpt','SaveName','c:\temp\noname') );

end;

procedure TSpektForm.FormDestroy(Sender: TObject);
var i : integer;
begin
  for i:=0 to BufferCount do
    FreeMem(Buffer[i]);

  IniFile.WriteInteger('Spekt','FormPosTop',Top);
  IniFile.WriteInteger('Spekt','FormPosLeft',Left);

  Dispose (Daten);
end;

procedure TSpektForm.SaveFile(BasisFilaName : string);
var f : TextFile;
    i : integer;
    s, FileName : string;
begin

  if IniFile.ReadBool('SpektOpt','SaveNumbered',false) then begin
    i:=IniFile.ReadInteger('SpektOpt','NextNumber',0);
    IniFile.WriteInteger('SpektOpt','NextNumber',succ(i));
    try  SpektOptionForm.Label4.Caption:='next nr.: '+intToStr(succ(i)); except end;
    if i>9999 then i:=9999;
    str (i,s);
    if length(s)<4 then s:='0'+s;
    if length(s)<4 then s:='0'+s;
    if length(s)<4 then s:='0'+s;
    FileName:=BasisFilaName+s+'.'+IniFile.ReadString('SpektOpt','SaveExt','txt');
  end else
    FileName:=BasisFilaName+'.'+IniFile.ReadString('SpektOpt','SaveExt','txt');

  if FileExists(FileName) then begin
    MessageDlg('File already exists! - Choose file/save as/ with a new file name.',
       mtInformation,  [mbOk], 0);
    exit;
  end;

  FillDelimiterSave;

  try
    AssignFile(F, FileName);
    {$I-} rewrite(f) {$I-};
    if IOResult<>0 then begin
      SaveAsButtonClick(self);
      exit;
    end;

    if IniFile.ReadBool('SpektOpt','SaveComment',false) then
      Writeln(f,IniFile.ReadString('SpektOpt','Comment',''));

    Caption:=FileName;

    //header

//    WriteLn (f,';'+s+Delimiter);
//  With ScanForm do begin
//    WriteLn (f,'; SetPoint : '+Edit1.Text);
//    WriteLn (f,'; Voltage  :  '+Edit2.Text);
//    WriteLn (f,'; Ki : '+Edit5.Text);
//    WriteLn (f,'; Kp : '+Edit6.Text);
//  end;
//  WriteLn (f,'; x-Pos : '+Edit1.Text);
//  WriteLn (f,'; y-Pos : '+Edit2.Text);

    if EditComment.Visible then
      WriteLn (f,';'+ComboBox1.text +s+DelimiterSave+' comment : '+  EditComment.Text);


    case ComboBox1.ItemIndex of
    0 : begin //i_s
        for i:=1 to $100 do begin
          writeln (f,Daten^[i].X:12,DelimiterSave,Daten^[i].Y0:12,DelimiterSave,Daten^[$200-i].Y0:12);
        end;
      end;

    1, 2, 3 : begin   //I_U, regler, SCM
        for i:=1 to $1ff do begin
          writeln (f,Daten^[i].X:12,DelimiterSave,Daten^[i].Y0:16 );
        end;
      end;


    else begin
           for i:=1 to $1ff do begin
             writeln (f,Daten^[i].X:12,DelimiterSave,Daten^[i].Y0:14);
           end;
         end;
    end; //of case

  finally
    CloseFile(F);
  end;

end;

///////////////////////////////////////////////////////////////////////
//  create screen
////////////////////////////////////////////////////////////////////////
procedure TSpektForm.LoadNamesAndDefaults (ItemString : String);
var Key: Char;
    Sender: TObject;

procedure SwitchInvisible;
begin
  Label5.Visible:=false;
  Edit5.Visible:=false;
  Label13.Visible:=false;

  Label6.Visible:=false;
  Edit6.Visible:=false;
  Label14.Visible:=false;

  Label7.Visible:=false;
  Edit7.Visible:=false;
  Label15.Visible:=false;

  Label8.Visible:=false;
  Edit8.Visible:=false;
  Label16.Visible:=false;
end;

procedure UStartStop;
begin
   Label6.Visible:=true;
   Edit6.Visible:=true;
   Label14.Visible:=true;
   Label6.Caption:='U-Start';
   Edit6.Text:=IniFile.ReadString(ItemString,'Edit6','0');
   Label14.Caption:='V';

   Label7.Visible:=true;
   Edit7.Visible:=true;
   Label15.Visible:=true;
   Label7.Caption:='U-Stop';
   Edit7.Text:=IniFile.ReadString(ItemString,'Edit7','0');
   Key:=EnterKey;
   Edit6KeyPress(Sender, Key);
   Key:=EnterKey;
   Edit7KeyPress(Sender, Key);
   Label15.Caption:='V';
end;

procedure Kanal;
begin
  Label1.Caption:='Channel';
  Label1.Visible:=true;

  ComboBox2.Visible:=true;
  ComboBox2.ItemIndex:=IniFile.ReadInteger(ItemString,'Combo2',2);
  ComboBox2Change(ComboBox2);
end;

begin
  Application.ProcessMessages;
  IniFile.WriteInteger('Spekt','ItemString',ComboBox1.ItemIndex);

  Sender:=self;

//  case ComboBox1.ItemIndex of
//  0, 2 : begin  //i_s, regler

  Edit4.Text:=IniFile.ReadString(ItemString,'Edit4','0'); //delay2
  Key:=EnterKey;
  Edit4KeyPress(Sender, Key);

  SwitchInvisible;

  case ComboBox1.ItemIndex of
  3 : begin //SCM
        UStartStop;
        Kanal;
      end;
  end; //of case

end;

///////////////////////////////////////////////////////////////////////

procedure TSpektForm.ComboBox1Change(Sender: TObject);
begin
  LoadNamesAndDefaults (ComboBox1.Text);
end;

procedure TSpektForm.Edit3KeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then begin//enter
    With Edit3 do
      try
        tempSingle:=StrToFloat(Text);
        SetDelayBeforAqu:=tempSingle;
        Text:=FloatToStrF(tempSingle,ffGeneral,5,0);
        IniFile.WriteString('Spekt','Edit3',Text);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
      end;
  end;
end;

procedure TSpektForm.Edit4KeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then begin//enter
    With Edit4 do
      try
        tempSingle:=StrToFloat(Text);
        SetSpektDelay := (tempSingle);
        Text:=FloatToStrF(tempSingle,ffGeneral,5,0);
        IniFile.WriteString(ComboBox1.Text,'Edit4',Text);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
      end;
  end;
end;


procedure TSpektForm.Edit6KeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then begin//enter
    With Edit6 do
      try
        tempSingle:=StrToFloat(Text);
        UStart:= tempSingle;
        Text:=FloatToStrF(tempSingle,ffFixed,5,3);

        tempSingle:=StrToFloat(Edit7.Text);
        UStop := (tempSingle);
        Edit7.Text:=FloatToStrF(tempSingle,ffFixed,5,3);

        IniFile.WriteString(ComboBox1.Text,'Edit6',Text);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
      end;
  end;
end;

procedure TSpektForm.Edit7KeyPress(Sender: TObject; var Key: Char);
begin
  if Key=#13 then begin//enter
    With Edit7 do
      try
        tempSingle:=StrToFloat(Edit6.Text);
        UStart:= (tempSingle);
        Edit6.Text:=FloatToStrF(tempSingle,ffFixed,5,3);

        tempSingle:=StrToFloat(Text);
        UStop:=tempSingle;
        Text:=FloatToStrF(tempSingle,ffFixed,5,3);

        IniFile.WriteString(ComboBox1.Text,'Edit7',Text);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
      end;
  end;
end;

procedure TSpektForm.SpeedButton4Click(Sender: TObject);
begin
  SpektOptionForm.Visible:=true;
  SpektOptionForm.Show;
end;


procedure TSpektForm.FillDelimiterSave;
begin
  case IniFile.ReadInteger('SpektOpt','DelimiterSave',0) of
  0 : DelimiterSave:='';
  1 : DelimiterSave:=#9;  //TAB
  2 : DelimiterSave:=' ';
  3 : DelimiterSave:=',';
  4 : DelimiterSave:='.';
  else
    DelimiterSave:='';
  end;
end;

procedure TSpektForm.UseSpektOptions;
begin
  EditComment.Visible:= IniFile.ReadBool('SpektOpt','SaveComment',false);
  SaveButton.Down :=  IniFile.ReadBool('SpektOpt','AutoSave',false);
end;

procedure TSpektForm.SaveAsButtonClick(Sender: TObject);
var s, ext : string;
    i : integer;
begin
  s:=IniFile.ReadString('SpektOpt','SaveExt','txt');
  SaveDialog1.Filter:='spectra (*.'+s+')|*.'+s;
  s:=IniFile.ReadString('SpektOpt','SaveName','c:\temp\noname');

  for i:=length(s) downto 1 do
    if s[i]='\' then begin
      s:=copy(s,0,i-1);
      break;
    end;
  SaveDialog1.InitialDir:=s;

  if SaveDialog1.Execute then begin
    s:=SaveDialog1.FileName;
    for i:=length(s) downto 1 do
      if s[i]='.' then begin
        ext:=copy(s,i+1,length(s));
        IniFile.WriteString('SpektOpt','SaveExt',ext);
        try  SpektOptionForm.EditExtension.Text:=ext; except end;
        s:=copy(s,0,i-1);
        break;
      end;

    IniFile.WriteString('SpektOpt','SaveName',s);
    try  SpektOptionForm.EditFileName.Text:=s; except end;

    IniFile.WriteInteger('SpektOpt','NextNumber',succ(0));
    try  SpektOptionForm.Label4.Caption:='next nr.: '+intToStr(succ(0)); except end;

    SaveFile (s);
  end else
    MessageDlg('File not saved!' , mtWarning, [mbOk], 0);
end;



procedure TSpektForm.ButtonCopyClick(Sender: TObject);
var i : integer;
begin
  FillDelimiterSave;
  Memo1.Clear;
  for i:=0 to Datapoints do begin
    Memo1.Lines.Add (FloatToStrF(UStart+UStep*i,ffFixed,6,0)+DelimiterSave+FloatToStrF(Buffer[0]^[i],ffFixed,7,1));
  end;
  Memo1.SelectAll;
  Memo1.CopyToClipboard;
end;

procedure TSpektForm.SaveButtonClick(Sender: TObject);
begin
  SaveButton.Down:=IniFile.ReadBool('SpektOpt','AutoSave',false);
end;

procedure TSpektForm.SaveButtonMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button=mbLeft then
    if ssShift in Shift then begin
      if not IniFile.ReadBool('SpektOpt','AutoSave',false) then begin
        IniFile.WriteBool('SpektOpt','AutoSave',true);
        SpektOptionForm.CheckBoxAutoSave.Checked:=true;
      end else begin
        IniFile.WriteBool('SpektOpt','AutoSave',false);
        SpektOptionForm.CheckBoxAutoSave.Checked:=false;
      end;
    end else begin
      if not IniFile.ReadBool('SpektOpt','AutoSave',false) then
        SaveFile(IniFile.ReadString('SpektOpt','SaveName','c:\temp\noname') );
    end;
//  SpektForm.SaveButton.Down:=:=IniFile.ReadBool('SpektOpt','AutoSave',false);
end;

procedure TSpektForm.DoSpekt;
var Bias : single;
 //   Sign : integer;
    p : pointer;
    i, j : integer;
    Mess : single;
    pause1, pause2 : integer;
    Value : real;
begin
  try
    Average:=IniFile.ReadInteger('SpektOpt','CountAverage',1);
    datapoints:= IniFile.ReadInteger('SpektOpt','DataPoints',256);
    History:=IniFile.ReadInteger('SpektOpt','History',0);
    Pause1:=round(SetDelayBeforAqu);
    Pause2:=round(SetSpektDelay);

    Bias:=UStart;
    InoutForm.SetLockInBias (Bias);
    InOutForm.ShortWaitTime(30*6);

    Stop:=false;
    if datapoints<1 then DataPoints:=256;
    UStep:=(UStop-UStart)/datapoints;

    if continuous<=0 then begin
      p:=Buffer[history];
      i:=history;
      while i>0 do begin
        Buffer[i]:=Buffer[i-1];
        dec(i);
      end;
      Buffer[0]:=p;
    end;

    for i:=0 to pred(datapoints) do begin
      InoutForm.SetLockInBias (Bias);

      Application.ProcessMessages;
      InOutForm.ShortWaitTime(Pause1);

      Mess:=0;
      for j:=0 to pred(Average) do begin
        InOutForm.ShortWaitTime(Pause2);
        InOutForm.GetChannel(ch, Value);
        Mess:=Mess+ Value;
      end;

      if continuous<=0 then
//    may '03    Buffer[0]^[i]:=Mess / (succ(Average shr 1) shl 1)
        Buffer[0]^[i]:=Mess /Average
      else begin
        Buffer[0]^[i]:=
 //        (Buffer[0]^[i]*(1-1/continuous)+Mess / (succ(Average shr 1) shl 1)/continuous);
        (Buffer[0]^[i]*(1-1/continuous)+Mess / Average /continuous);
      end;

      Bias:=Bias+UStep;
      if Stop then exit;
    end;    //for i:=0 to datap..

    SaveButton.Enabled:=true;
    SaveAsButton.Enabled:=true;
    ButtonCopy.Enabled:=true;
  finally
    Screen.Cursor := Save_Cursor;
  end;

end;

procedure TSpektForm.ComboBox2Change(Sender: TObject);
begin
  InOutForm.ComboBox1Change(Sender);
  with Sender as TComboBox do
    Ch:=Tag;

  IniFile.WriteInteger(ComboBox1.Text,'Combo2',ComboBox2.ItemIndex);
end;

procedure TSpektForm.DisplaySpectra;
var i, j : integer;
    min, max : tBufferType;
    Color : TColor;
begin
  min:=Buffer[0]^[1]; max:=min;
  for i:=1 to datapoints do begin
    if min > Buffer[0]^[i] then min:=Buffer[0]^[i];
    if max < Buffer[0]^[i] then max:=Buffer[0]^[i];
  end;
  try
    min:=0;
    if max<>min then
      gain:=255.0/(max-min)
    else
      gain:=1;
  except
    gain:=1;
  end;

  BitImage.Canvas.Brush.Color:=clWhite;
  BitImage.Canvas.FillRect(Rect(0,0,BitImage.Width,BitImage.Height));

  for j:=history downto 0 do begin
    if j<15 then Color:=ColorTable[j] else Color:=ColorTable[14];
    if IniFile.ReadBool('dncopt','vector',true) then begin
      BitImage.Canvas.Pen.Color:=Color;
      BitImage.Canvas.MoveTo(1, 255-round(Gain*Buffer[j]^[1]));
      try
        for i:=1 to datapoints do
          BitImage.Canvas.LineTo(i shr xScale, 255-round(Gain*Buffer[j]^[i]))
      except
      end;
    end else
      try
        for i:=1 to datapoints do
          BitImage.Canvas.Pixels[i shr xScale, 255-round(Gain*Buffer[j]^[i])]:=Color;
      except
      end;
  end;
  Image1.Canvas.Draw(0,0,BitImage);
end;

procedure TSpektForm.FillColorTable;
begin
  ColorTable[0]:=IniFile.ReadInteger('dnc','Color0',$000000); //clBlack
  ColorTable[1]:=IniFile.ReadInteger('dnc','Color1',$000080); //clMaroon
  ColorTable[2]:=IniFile.ReadInteger('dnc','Color2',$008000); //clGreen
  ColorTable[3]:=IniFile.ReadInteger('dnc','Color3',$008080); //clOlive
  ColorTable[4]:=IniFile.ReadInteger('dnc','Color4',$800000); //clNavy
  ColorTable[5]:=IniFile.ReadInteger('dnc','Color5',$800080); //clPurple
  ColorTable[6]:=IniFile.ReadInteger('dnc','Color6',$808000); //clTeal
  ColorTable[7]:=IniFile.ReadInteger('dnc','Color7',$808080); //clGray
  ColorTable[8]:=IniFile.ReadInteger('dnc','Color8',$c0c0c0); //clSilver
  ColorTable[9]:=IniFile.ReadInteger('dnc','Color9',$0000ff); //clRed
  ColorTable[10]:=IniFile.ReadInteger('dnc','Color10',$00ff00); //clLime
  ColorTable[11]:=IniFile.ReadInteger('dnc','Color11',$00ffff); //clYellow
  ColorTable[12]:=IniFile.ReadInteger('dnc','Color12',$ff0000); //clBlue
  ColorTable[13]:=IniFile.ReadInteger('dnc','Color13',$ff00ff); //clFuchsia
  ColorTable[14]:=IniFile.ReadInteger('dnc','Color14',$ffff00); //clAqua
end;

end.
