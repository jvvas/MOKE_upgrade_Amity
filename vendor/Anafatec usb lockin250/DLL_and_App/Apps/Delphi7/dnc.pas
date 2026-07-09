unit dnc;

// Copyright (C) 2000..05..08 Falk Mueller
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
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls,
  IniFiles,
  exch, Menus, Buttons;

const MaxItemPopup = 3;//means 0..3 => 4
      ArrCount = 4096;// means 0..4096
      BufferCount = 1024;
      LimComputerSpeed = 10; //us

TYPE
  tBufferType =  single;
  tBuffer = ARRAY [0..ArrCount] OF tBufferType;
  ptBuffer = ^tBuffer;

type
  TdncForm = class(TForm)
    Image1: TImage;
    Edit1: TEdit;
    Edit2: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label4: TLabel;
    MyPopupMenu: TPopupMenu;
    Label5: TLabel;
    Panel1: TPanel;
    SaveDialog1: TSaveDialog;
    Memo1: TMemo;
    SaveButton: TSpeedButton;
    ScanButton: TSpeedButton;
    RepeatButton: TSpeedButton;
    ButtonCopy: TSpeedButton;
    SpeedButton1: TSpeedButton;
    SaveAsButton: TSpeedButton;
    Label8: TLabel;
    ComboBox1: TComboBox;
    Label6: TLabel;
    ComboBox2: TComboBox;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure Image1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure Image1MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure Image1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MyPopupHandler(Sender: TObject);
    procedure ItemSaveClick(Sender: TObject);
    procedure CopytoClipboard1Click(Sender: TObject);
    procedure OptionItemClick(Sender: TObject);
    procedure SaveButtonClick(Sender: TObject);
    procedure ScanButtonClick(Sender: TObject);
    procedure Edit1KeyPress(Sender: TObject; var Key: Char);
    procedure Edit2KeyPress(Sender: TObject; var Key: Char);
    procedure ComboBox1Change(Sender: TObject);
    procedure ComboBox2Change(Sender: TObject);
    procedure ComboBox2KeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ComboBox2KeyPress(Sender: TObject; var Key: Char);

  private
    ch : integer; //channel
    fStart, fStop, fStep, Freq : real;
    fStartZoom : integer;
    Stop : boolean;
    Buffer : array[0..BufferCount] of ptBuffer;
    GraphGain, GraphMin : real;
    Bitmap : TBitmap;
    MyPopUpItems : array[0..MaxItemPopup] of TMenuItem;
    History, Average, DataPoints, xScale : integer;
    Continuous : integer;
    ColorTable : array[0..14] of TColor;
    BitImage : TBitmap;
    DelimiterSave : string;
    procedure FreqCursor;
    procedure StartStopVal;
    procedure TakeSpectra;
    procedure DisplaySpectra;
    procedure PopupEntry;
    procedure SaveFile (BasisFilaName : string);
    procedure FillColorTable;
    procedure FillDelimiterSave;
    function TimeConstLockIn : real;
    function EvaDelayTime : real;
  public
    procedure UseLockInOptions;
  end;

var
  dncForm: TdncForm;

implementation

uses MAIN, inout, LockInOption;
{$R *.dfm}

const EnterKey = #13;


procedure TdncForm.FormCreate(Sender: TObject);
var i : integer;
    Temp : integer;
begin
  if (Screen.PixelsPerInch <> 96) then begin
    Self.ScaleBy(96, Screen.PixelsPerInch);
    Refresh;
  end;

  ComboBox1.Items:=InoutForm.ComboBox1.Items;

  fStep:=0; //means no spectra recorded up to now
  Edit1.Text:=IniFile.ReadString('dnc','Start','10000');
  Edit2.Text:=IniFile.ReadString('dnc','Stop','100000');
  //Edit3.Text:=MainForm.Edit1.Text;

  FreqCursor;

  //Left:=IniFile.ReadInteger('dnc','FormPosLeft',10);
  Temp:=IniFile.ReadInteger('dnc','FormPosLeft',10);
  if (Temp+20)>Screen.DesktopWidth then Temp:=20;
  Left:=Temp;
  Top:=IniFile.ReadInteger('dnc','FormPosTop',10);

  Image1.Width:= 256; // july 13
  Image1.Height:= Image1.Width; // july 13
  BitImage := TBitmap.Create;
  BitImage.Height:=Image1.Height;
  BitImage.Width:=Image1.Width;
  BitImage.PixelFormat:=pf8Bit;
  BitImage.Canvas.Brush.Color:=clWhite;
  BitImage.Canvas.FillRect(Rect(0,0,BitImage.Width,BitImage.Height));
  Image1.Canvas.Draw(0,0,BitImage);
//  Image1.Canvas.Brush.Color:=clWhite;
//  Image1.Canvas.FillRect(Rect(0,0,Image1.Width,Image1.Height));

  KeyPreview := True;
  MainForm.SpeedButton3.Down:=false; //true

  Bitmap:=TBitmap.Create;
  Bitmap.Height:=4;
  Bitmap.Width:=Image1.Width;
  Bitmap.PixelFormat:=pf8Bit;
  Bitmap.Canvas.Brush.Color:=clWhite;
  Bitmap.Canvas.FillRect(Rect(0,0,Bitmap.Width,Bitmap.Height));

  for i := 0 to MaxItemPopup do begin
    MyPopUpItems[i] := TMenuItem.Create(Self);
    MyPopUpItems[i].Caption := IniFile.ReadString('dnc','Popup'+IntToStr(i),'20k-400k');
    MyPopUpItems[i].OnClick := MyPopupHandler;
    MyPopUpMenu.Items.Add(MyPopUpItems[i]);
  end;

  Label4.Caption:='';
  FillColorTable;

  ComboBox1.ItemIndex:=IniFile.ReadInteger('dnc','ComboBox1',2);
  ComboBox1Change(ComboBox1);
  ComboBox2.ItemIndex:=IniFile.ReadInteger('dnc','ComboBox2',0);
  if ComboBox2.ItemIndex=-1 then
    ComboBox2.Text:=IniFile.ReadString('dnc','ComboBox2Text','1 ms');
  ComboBox2Change(ComboBox2);
end;

procedure TdncForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
  MainForm.SpeedButton3.Down:=false;
end;

procedure TdncForm.FormDestroy(Sender: TObject);
var i : integer;
begin
  IniFile.WriteInteger('dnc','FormPosLeft',Left);
  IniFile.WriteInteger('dnc','FormPosTop',Top);

  for i:=1 to MaxItemPopup do //never write on 0
    IniFile.WriteString('dnc','Popup'+IntToStr(i),MyPopUpMenu.Items[i].Caption);

  for i:=0 to BufferCount do
    FreeMem(Buffer[i]);

  IniFile.WriteInteger('dnc','ComboBox1',ComboBox1.ItemIndex);
  if ComboBox2.ItemIndex>=0 then
    IniFile.WriteInteger('dnc','ComboBox2',ComboBox2.ItemIndex)
  else
    if ComboBox2.Color=clWhite then
      IniFile.WriteString('dnc','ComboBox2Text',ComboBox2.Text);
end;

procedure TdncForm.Image1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var S : String;  
begin
  if ssLeft in Shift then begin
    Bitmap.Canvas.Brush.Color:=clWhite;
    Bitmap.Canvas.FillRect(Rect(0,0,Bitmap.Width,Bitmap.Height));

    Bitmap.Canvas.Pen.Color:=clGreen;
    Bitmap.Canvas.Pen.Width:=2;
    Bitmap.Canvas.MoveTo(fStartZoom, 1);
    if abs(fStartZoom-x)>3 then
      Bitmap.Canvas.LineTo(x, 1);
    Canvas.Draw(Image1.Left,Image1.Top-Bitmap.Height,Bitmap);
  end;
  try
    if (GraphGain<>0) and (fStep<>0) then begin
      S:=FloatToStrF( (250-y)/ GraphGain+GraphMin, ffFixed,9,6); // dec. 20 3->6
      S:=copy(s, 1, length(s)-3)+' '+copy(s, length(s)-2,3);
      Label4.Caption:='x: '+IntToStr(round( fStep* (x shl xScale) + fStart))+
        '  y: '+S; //FloatToStrF( (250-y)/ GraphGain+GraphMin, ffFixed,9,3);
    end;
  except
    Label4.Caption:='';
  end;
end;

procedure TdncForm.Image1MouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if (mbLeft = Button) and (fStep<>0) then
    try
      if abs(x-fStartZoom)>3 then begin
        Edit1.Text:=FloatToStrF(fStep * (fStartZoom shl xScale) + fStart,ffFixed,7,0 );
        Edit2.Text:=FloatToStrF(fStep * (x shl xScale)  + fStart, ffFixed,7,0);

        Continuous := -1;

        StartStopVal;
        TakeSpectra;
        DisplaySpectra;
        Image1.Canvas.Draw(0,0,BitImage);
        FreqCursor;
      end else begin
        Freq:=fStep * (x shl xScale) + fStart;
        //Edit3.Text:=FloatToStrF(Freq,ffFixed,7,0);

        InOutForm.SetLockInFreq(Freq);
        InOutForm.SetLockInParameter;
        MainForm.ShowFreq;
        FreqCursor;
      end;
    except
    end;
    Image1.Canvas.Draw(0,0,BitImage);
end;

procedure TdncForm.FreqCursor;
var  x, maxX, left : integer;
     maxAmp2 : tBufferType;
begin

  try
//    freq:=abs(StrToFloat(Edit3.Text));
    if MainForm.Edit1.Color<>clWindow then exit;//no valid data there

    //freq:=StrToFloat(MainForm.Edit1.Text);
    Freq:=Lockin.Freq;
    //InOutForm.SetLockInFreq (freq);
  except
  end;

  if fStep<>0 then begin
    Bitmap.Canvas.Brush.Color:=clWhite;
    Bitmap.Canvas.FillRect(Rect(0,0,Bitmap.Width,Bitmap.Height));

    Bitmap.Canvas.Pen.Color:=clRed;
    Bitmap.Canvas.Pen.Width:=2;
    x:=round((Freq-fStart)/fstep);
    if (x>0) and (x<=(256 shl xScale)) then begin
      x:=x shr xScale;
      Bitmap.Canvas.MoveTo(x, 0);
      Bitmap.Canvas.LineTo(x, 4);

      try
        maxX:=x shl xScale;
        maxAmp2:=Buffer[0]^[maxX] / 2;
        while (maxAmp2<Buffer[0]^[maxX-1]) and (maxX>1) do begin
          dec(maxX);
        end;
        left:=maxX;
        while (maxAmp2<Buffer[0]^[maxX+1]) and (maxX<pred(DataPoints)) do begin
          inc(maxX);
        end;
        if maxX<>left then
          Label5.Caption:='Q: '+FloatToStr(round(Freq/(maxX-left)/fstep));

        Bitmap.Canvas.Pen.Color:=clBlack;
        Bitmap.Canvas.MoveTo(left shr xScale, 0);
        Bitmap.Canvas.LineTo(maxX shr xScale, 0);
      except
        Label5.Caption:='';
      end;
      Canvas.Draw(Image1.Left,Image1.Top-Bitmap.Height,Bitmap);
    end; // if (x>=0) and ...
  end;
  LockIn.Freq:=freq;
  MainForm.ShowValues;
end;

procedure TdncForm.Image1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if mbLeft=Button then
    FStartZoom:=x;
  if mbRight=Button then begin
    MyPopUpMenu.Popup(dncForm.Left + Image1.Left +x, dncForm.Top + Image1.Top+y);
  end;

end;

procedure TdncForm.MyPopupHandler(Sender: TObject);
var iPos : integer;
    s : string;
begin
  with Sender as TMenuItem do begin
    iPos:=Pos('-', Caption);
    if iPos<>0 then begin
      s:= Copy(Caption,1,iPos-1);
      if Pos('&',s) <>0 then System.delete(s,Pos('&',s),1);
      Edit1.Text:=s;

      s:= Copy(Caption,iPos+1,length(Caption)-iPos);
      if Pos('&',s) <>0 then System.delete(s,Pos('&',s),1);
      Edit2.Text:=s;

      Continuous := -1;
      StartStopVal;
      TakeSpectra;
      DisplaySpectra;
      Image1.Canvas.Draw(0,0,BitImage);
      FreqCursor;
      PopupEntry;
    end;
  end;
end;

procedure TdncForm.StartStopVal;
var s, s2 : string;
    i, j : integer;
begin
  try
    Edit1.Color:=clRed;
    s:=Edit1.Text;
    if Pos('k',s)<>0 then begin
      s:=Copy(s,1,Pos('k',s)-1);
      fStart:=StrToFloat(s)*1000;
    end else
      fStart:=StrToFloat(s);
    Edit1.Text:=FloatToStr(fStart);
    Edit1.Color:=clWhite;

    Edit2.Color:=clRed;
    s:=Edit2.Text;
    if Pos('k',s)<>0 then begin
      s:=Copy(s,1,Pos('k',s)-1);
      fStop:=StrToFloat(s)*1000;
    end else
      fStop:=StrToFloat(s);
    Edit2.Text:=FloatToStr(fStop);
    Edit2.Color:=clWhite;

    s:=Edit1.Text+'-'+Edit2.Text;
    s2:=MyPopUpMenu.Items[MaxItemPopup].Caption;
    if Pos('&',s2)<>0 then delete(s2,Pos('&',s2),1);
    if s<>s2 then begin
      for i:=0 to pred(History) do
        for j:=0 to datapoints do
          Buffer[i]^[j]:=0;
      PopupEntry;
    end;

  except
  end;

  IniFile.WriteString('dnc','Start',Edit1.Text);
  IniFile.WriteString('dnc','Stop',Edit2.Text);
end;

procedure TdncForm.TakeSpectra;
var i, j, Points : integer;
    Save_Cursor:TCursor;
    p : pointer;
    mess : real;
    FreqOld :real;
    Value : real;
    OldFreq : Real;
begin
  if fStop<fStart then begin
    MessageDlg('Start frequency bigger than stop frequency!', mtInformation,
    [mbOk], 0);
    ScanButton.Down:=false;
    exit;
  end;

  Save_Cursor := Screen.Cursor;
  Screen.Cursor := crHourGlass;    { Show hourglass cursor }
  OldFreq:=Lockin.Freq;
  MainForm.Edit1.Enabled:=false;
  MainForm.Edit1.Text:='Sweep';

  try
    Freq:=fStart;
    InOutForm.SetLockInFreq (Freq);
    InOutForm.ShortWaitTime(30*6);
    InOutForm.ShortWaitTime(round(2*1e6*EvaDelayTime)); // May 12

    Stop:=false;

    if continuous<=0 then begin
      p:=Buffer[history];
      i:=history;
      while i>0 do begin
//        for i:=history downto 1 do begin
        Buffer[i]:=Buffer[i-1];
        dec(i);
      end;
      Buffer[0]:=p;
    end;

    fStep:=(fStop-FStart)/(256 shl xScale);

    if IniFile.ReadBool('dncopt','Wobbel',false) then begin
      FreqOld:=fStart;
      Freq:=fStart+fStep;
      for i:=0 to datapoints do begin
        Mess:=0;
        Points:=Average div 2;
        if points=0 then points:=1;
        for j:=1 to Points do begin
          InOutForm.SetLockInFreq (Freq);
          InOutForm.SetLockInParameter;
          InOutForm.ShortWaitTime(25-LimComputerSpeed);

          InOutForm.GetChannelCorr(ch, Value);
          Mess:=Mess+Value;
          InOutForm.SetLockInFreq (FreqOld);
          InOutForm.SetLockInParameter;

          InOutForm.ShortWaitTime(25-LimComputerSpeed);
          InOutForm.GetChannelCorr(ch, Value);
          Mess:=Mess+Value
        end;
        Mess:= Mess / Points / 2;
        if continuous<=0 then
// May '03  Buffer[0]^[i]:=Mess / (succ(Average shr 1) shl 1)
          Buffer[0]^[i]:=Mess
        else begin
          Buffer[0]^[i]:=
             (Buffer[0]^[i]*(1-1/continuous)+Mess /continuous);
        end;
        FreqOld:=Freq;
        Freq:=Freq+fStep;
        Application.ProcessMessages;
        if Stop then begin
          Screen.Cursor := Save_Cursor;
          exit;
        end;
      end;    //for i:=0 to datap..

    end else begin   //not wobbel

      for i:=0 to datapoints do begin
        InOutForm.SetLockInFreq (Freq);
        InOutForm.SetLockInParameter;
        Mess:=0;
        for j:=0 to Average do begin
          InOutForm.ShortWaitTime(25-LimComputerSpeed);
          InOutForm.GetChannelCorr(ch, Value);
          Mess:=Mess+Value;
        end;
        if continuous<=0 then
          Buffer[0]^[i]:=Mess / succ(Average)
        else begin
          Buffer[0]^[i]:=
             (Buffer[0]^[i]*(1-1/continuous)+Mess / succ(Average)/continuous);
        end;
        Freq:=Freq+fStep;
        Application.ProcessMessages;
        if Stop then begin
          Screen.Cursor := Save_Cursor;
          exit;
        end;
      end;    //for i:=0 to datap..
    end; //of not wobbel

    SaveButton.Enabled:=true;
    SaveAsButton.Enabled:=true;
    ButtonCopy.Enabled:=true;
  finally

    InOutForm.SetLockInFreq(OldFreq);
    InOutForm.SetLockInParameter;
    MainForm.Edit1.Enabled:=true;
    MainForm.ShowValues;

    Screen.Cursor := Save_Cursor;
  end;
end;

procedure TdncForm.DisplaySpectra;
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
    //min:=0;
    GraphMin:=Min;
    if max<>min then
      GraphGain:=245.0/(max-min)
    else
      GraphGain:=245;
  except
    GraphGain:=0;
  end;

  BitImage.Canvas.Brush.Color:=clWhite;
  BitImage.Canvas.FillRect(Rect(0,0,BitImage.Width,BitImage.Height));

  for j:=history downto 0 do begin
    if j<15 then Color:=ColorTable[j] else Color:=ColorTable[14];
    if IniFile.ReadBool('dncopt','vector',true) then begin
      BitImage.Canvas.Pen.Color:=Color;
      BitImage.Canvas.MoveTo(1, 250-round(GraphGain*(Buffer[j]^[1]-GraphMin)));
      try
        for i:=1 to datapoints do
          BitImage.Canvas.LineTo(i shr xScale, 250-round(GraphGain*(Buffer[j]^[i]-GraphMin)))
      except
      end;
    end else
      try
        for i:=1 to datapoints do
          BitImage.Canvas.Pixels[i shr xScale, 250-round(GraphGain*(Buffer[j]^[i]-GraphMin))]:=Color;
      except
      end;
  end;
//  Canvas.Draw(Image1.Left,Image1.Top,BitImage);
end;


procedure TdncForm.PopupEntry;
var found : boolean;
    s, s2 : string;
    i, j : integer;
begin
  found:=false;
  s:=Edit1.Text+'-'+Edit2.Text;
  for i:=1 to MaxItemPopup do begin
    s2:=MyPopUpMenu.Items[i].Caption;
    if Pos('&',s2)<>0 then delete(s2,Pos('&',s2),1);
    if s=s2 then begin
      found:=true;
      for j:=i to MaxItemPopup-1 do
        MyPopUpMenu.Items[j].Caption:=MyPopUpMenu.Items[j+1].Caption;
      MyPopUpMenu.Items[MaxItemPopup].Caption:=s;
      break;
    end;
  end;

  if not found then begin
    for i:=1 to MaxItemPopup-1 do
      MyPopUpMenu.Items[i].Caption:=MyPopUpMenu.Items[i+1].Caption;
    MyPopUpMenu.Items[MaxItemPopup].Caption:=Edit1.Text+'-'+Edit2.Text;
  end;

end;

procedure TdncForm.ItemSaveClick(Sender: TObject);
var s, ext : string;
    i : integer;
begin

  s:=IniFile.ReadString('dncopt','SaveExt','txt');
  SaveDialog1.Filter:='spectra (*.'+s+')|*.'+s;
  s:=IniFile.ReadString('dncopt','SaveName','c:\temp\noname');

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
        IniFile.WriteString('dncopt','SaveExt',ext);
        try  LockInOptionForm.EditExtension.Text:=ext; except end;
        s:=copy(s,0,i-1);
        break;
      end;

    IniFile.WriteString('dncopt','SaveName',s);
    try  LockInOptionForm.EditFileName.Text:=s; except end;

    IniFile.WriteInteger('dncopt','NextNumber',succ(0));
    try  LockInOptionForm.Label4.Caption:='next nr.: '+intToStr(succ(0)); except end;

    SaveFile (s);
  end else
    MessageDlg('File not saved!' , mtWarning, [mbOk], 0);
end;

procedure TdncForm.SaveFile(BasisFilaName : string);
var f : TextFile;
    i, j : integer;
    s, FileName : string;

begin
  if IniFile.ReadBool('dncopt','SaveNumbered',false) then begin
    i:=IniFile.ReadInteger('dncopt','NextNumber',0);
    IniFile.WriteInteger('dncopt','NextNumber',succ(i));
    try  LockInOptionForm.Label4.Caption:='next nr.: '+intToStr(succ(i)); except end;
    if i>9999 then i:=9999;
    str (i,s);
    if length(s)<4 then s:='0'+s;
    if length(s)<4 then s:='0'+s;
    if length(s)<4 then s:='0'+s;
    FileName:=BasisFilaName+s+'.'+IniFile.ReadString('dncopt','SaveExt','txt');
  end else
    FileName:=BasisFilaName+'.'+IniFile.ReadString('dncopt','SaveExt','txt');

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
      ItemSaveClick(self);
      exit;
    end;

    if IniFile.ReadBool('dncopt','SaveComment',false) then
      Writeln(f,IniFile.ReadString('dncopt','Comment',''));

    for i:=0 to datapoints do begin
      if IniFile.ReadBool('dncopt','xAxis',true) then
        write (f,FloatToStrF(fStart+fStep*i,ffFixed,9,3), DelimiterSave);
      for j:=0 to History do
        if j<>History then                  // ffFixed, 9, 3
          write(f, FloatToStrF(Buffer[j]^[i],ffExponent,9,2), DelimiterSave)
        else
          writeln(f, FloatToStrF(Buffer[j]^[i],ffExponent,9,3));
    end;

  finally
    CloseFile(F);
  end;
end;

procedure TdncForm.CopytoClipboard1Click(Sender: TObject);
var i : integer;
begin
  FillDelimiterSave;
  Memo1.Clear;
  for i:=0 to Datapoints do begin
    Memo1.Lines.Add (FloatToStrF(fStart+fStep*i,ffFixed,8,2)+DelimiterSave+FloatToStrF(Buffer[0]^[i],ffFixed,10,9));
  end;
  Memo1.SelectAll;
  Memo1.CopyToClipboard;
end;

procedure TdncForm.OptionItemClick(Sender: TObject);
begin
  LockInOptionForm.Visible:=true;
  LockInOptionForm.Show;
end;

procedure TdncForm.UseLockInOptions;
var i, j : integer;
begin
  for i:=0 to BufferCount do
    if Buffer[i]<>nil then begin
      FreeMem(Buffer[i]);
      Buffer[i]:=nil;
    end;
  try
    History := IniFile.ReadInteger('dncopt','history',0);
    //Average := IniFile.ReadInteger('dncopt','average',0);
    Average := IniFile.ReadInteger('dncopt','average',0); // back May 12
    Average := Average*round(EvaDelayTime  / 25e-6);
    DataPoints:= IniFile.ReadInteger('dncopt','datapoints',512);
    for i:=0 to History do begin
      GetMem(Buffer[i], sizeOf(integer) * succ(DataPoints));
      for j:=0 to datapoints do
        Buffer[i]^[j]:=0;
    end;
  except
    //never appear
    MessageDlg('ini-file with errors in dncopt section', mtInformation, [mbOk], 0);
  end;

  xScale:=0;
  if DataPoints>256 then xScale:=1;
  if DataPoints>512 then xScale:=2;
  if DataPoints>1024 then xScale:=3;
  if DataPoints>2048 then xScale:=4;
  if DataPoints>4096 then xScale:=5;

  fStep:=0;
  MyPopUpMenu.Items[0].Caption := IniFile.ReadString('dnc','Popup0','20k-400k');

  SaveButton.Enabled:=false;
  SaveAsButton.Enabled:=false;
  ButtonCopy.Enabled:=false;
  Continuous := IniFile.ReadInteger('dncopt','ContAverage',-1);
end;

procedure TdncForm.FillColorTable;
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


procedure TdncForm.SaveButtonClick(Sender: TObject);
var s : string;
begin
  s:=IniFile.ReadString('dncopt','SaveName','c:\temp\noname');
  SaveFile (s);
end;

procedure TdncForm.ScanButtonClick(Sender: TObject);
begin
  if ScanButton.Down then begin
    UseLockInOptions;

    Continuous := IniFile.ReadInteger('dncopt','ContAverage',-1);
    repeat
      StartStopVal;
      TakeSpectra;
      DisplaySpectra;
      Canvas.Draw(Image1.Left,Image1.Top,BitImage);
      if continuous>=0 then inc(continuous);
      Application.ProcessMessages;
    until (not RepeatButton.Down) or (not ScanButton.Down);
    FreqCursor;
    ScanButton.Down:=false;
    Image1.Canvas.Draw(0,0,BitImage);
  end else
    Stop:=true;
end;

procedure TdncForm.FillDelimiterSave;
begin
  case IniFile.ReadInteger('dncopt','DelimiterSave',0) of
  0 : DelimiterSave:='';
  1 : DelimiterSave:=#9;  //TAB
  2 : DelimiterSave:=' ';
  3 : DelimiterSave:=',';
  4 : DelimiterSave:='.';
  else
    DelimiterSave:='';
  end;
end;

procedure TdncForm.Edit1KeyPress(Sender: TObject; var Key: Char);
begin
  if key=#13 then Key:=#0; //avoid beep
end;

procedure TdncForm.Edit2KeyPress(Sender: TObject; var Key: Char);
begin
  if key=#13 then Key:=#0; //avoid beep
end;

procedure TdncForm.ComboBox1Change(Sender: TObject);
begin
  InOutForm.ComboBox1Change(Sender);
  with Sender as TComboBox do
    Ch:=ComboBox1.Tag;
end;

procedure TdncForm.ComboBox2Change(Sender: TObject);
begin
  if ComboBox2.ItemIndex>=0 then
    ComboBox2.Color:=clWhite;
end;

function TdncForm.TimeConstLockIn;
var S : String;
    Faktor, Value : real;
begin
  Result:=1;
  try
    S:=MainForm.ComboBox2.Text;
    if S='' then exit;
    Faktor :=1;
    if Pos('s',S)<>0 then S[Pos('s',S)]:=' ';
    if Pos('k',S)<>0 then begin S[Pos('k',S)]:=' '; Faktor:=1E3;  end;
    if Pos('m',S)<>0 then begin S[Pos('m',S)]:=' '; Faktor:=1E-3; end;
    if Pos('µ',S)<>0 then begin S[Pos('µ',S)]:=' '; Faktor:=1E-6; end;
    if Pos('u',S)<>0 then begin S[Pos('u',S)]:=' '; Faktor:=1E-6; end;

    if Pos('.',S)<>0 then S[Pos('.',S)]:=DecimalSeparator;
    if Pos(',',S)<>0 then S[Pos(',',S)]:=DecimalSeparator;
    Value:=StrToFloat(S);
    Result:=Value*Faktor;
  except
    Result:=1;
    MessageDlg('Coud not evaluate TimeConstant! ', mtInformation,  [mbOk], 0);
  end;
end;

function TdncForm.EvaDelayTime : real;
var temp : real;
    S : String;
    Faktor : real;
begin
  if ComboBox2.ItemIndex>=0 then begin
    case ComboBox2.ItemIndex of
    0: temp:=1;
    1: temp:=2;
    2: temp:=5;
    3: temp:=10;
    else
      ComboBox2.ItemIndex:=1;
      temp:=2;
    end;

    Result:=DNCForm.TimeConstLockIn* temp;
  end else begin
    try
      S:=ComboBox2.Text;
      Faktor :=1;
      if Pos('s',S)<>0 then S[Pos('s',S)]:=' ';
      if Pos('k',S)<>0 then begin S[Pos('k',S)]:=' '; Faktor:=1E3;  end;
      if Pos('m',S)<>0 then begin S[Pos('m',S)]:=' '; Faktor:=1E-3; end;
      if Pos('µ',S)<>0 then begin S[Pos('µ',S)]:=' '; Faktor:=1E-6; end;
      if Pos('u',S)<>0 then begin S[Pos('u',S)]:=' '; Faktor:=1E-6; end;

      if Pos('.',S)<>0 then S[Pos('.',S)]:=DecimalSeparator;
      if Pos(',',S)<>0 then S[Pos(',',S)]:=DecimalSeparator;
      Result:=StrToFloat(S) * Faktor;
    except
      ComboBox2.Color:=clRed;
      Result:=1;
      MessageDlg('Coud not evaluate delay time! ', mtInformation,  [mbOk], 0);
    end;

  end;
end;


procedure TdncForm.ComboBox2KeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if key=13 then begin
    try
      ComboBox2.Color:=clWhite;
      key:=0;
    except
      ComboBox2.Color:=clRed;
    end;
  end else
    if key>=$30 then ComboBox2.Color:=clSilver;

end;

procedure TdncForm.ComboBox2KeyPress(Sender: TObject; var Key: Char);
begin
  if key=#13 then key:=#0;
end;

end.


