//
// Copyright (C) 2003..05 Falk Mueller
//        some parts are from Philipp
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt
//
//

unit Oszi2;

interface

uses
  windows , Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, WinProcs,
  WinTypes, ExtCtrls, StdCtrls, Menus, Buttons, ComCtrls, IniFiles,
  Exch,
  Math, //for min max function
  IdTCPServer; // dec. 20

type TDispScale = record
  Channel : Integer;
  Min, Max, OffsData : real;//Int64;
  //Mean : real;
  Gain : real;//single;
  OffsPixel : integer;
end;

type TLongTermData = record
  Start, Stop : integer;
  DataPoints : integer;
  Enable : boolean;
  Virgin : boolean;
  Datat : array of real;
  Data1 : array of real;
  Data2 : array of real;
  Data3 : array of real;
  Data4 : array of real; // Jan. 21
end;

type TMeasure = record
  RMS    : real;
  Mean   : real;
  StdDiv  : real;    //Standart diviation
  ItemNr : byte;
end;

type
  TOszi2Form = class(TForm)
    SaveDialog1: TSaveDialog;
    Image1: TImage;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Edit1: TEdit;
    GroupBox1: TGroupBox;
    GroupBox6: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    ScrollBar1: TScrollBar;
    Label5: TLabel;
    Label6: TLabel;
    ComboBox1: TComboBox;
    ScrollBar4: TScrollBar;
    GroupBox2: TGroupBox;
    Label1: TLabel;
    Label2: TLabel;
    GroupBox7: TGroupBox;
    RadioButton5: TRadioButton;
    RadioButton6: TRadioButton;
    RadioButton7: TRadioButton;
    RadioButton8: TRadioButton;
    ScrollBar2: TScrollBar;
    ComboBox2: TComboBox;
    ScrollBar5: TScrollBar;
    GroupBox5: TGroupBox;
    Label3: TLabel;
    Label4: TLabel;
    GroupBox8: TGroupBox;
    RadioButton9: TRadioButton;
    RadioButton10: TRadioButton;
    RadioButton11: TRadioButton;
    RadioButton12: TRadioButton;
    ScrollBar3: TScrollBar;
    ComboBox3: TComboBox;
    ScrollBar6: TScrollBar;
    ScanButton: TSpeedButton;
    SaveButton: TSpeedButton;
    SpeedButton1: TSpeedButton;
    PopupOSZIMenu1: TPopupMenu;
    RMSItem: TMenuItem;
    MeanItem: TMenuItem;
    StdDevItem: TMenuItem;
    TriggerLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ComboBoxEnter(Sender: TObject);
    procedure OnChangeOffs(Sender: TObject);
    procedure YScaleChange(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Scale1Change(Sender: TObject);
    procedure Scale2Change(Sender: TObject);
    procedure Scale3Change(Sender: TObject);
    procedure Edit1KeyPress(Sender: TObject; var Key: Char);
    procedure LabelMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure LabelMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure LabelMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ScanButtonClick(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure RMSItemClick(Sender: TObject);
    procedure MeanItemClick(Sender: TObject);
    procedure StdDevItemClick(Sender: TObject);
    procedure PopupOSZIMenu1Popup(Sender: TObject);
  public
    ChannelNr : Array[0..3] of integer;
//    DataArray : array [0..3] of ^TDataArray; //Oszi2
    LongTermData : TLongTermData;

    procedure ScaleFindMinMaxData;
    procedure DataDraw;
    procedure InitLongTermData;
    procedure CopyLongTermData (Start:integer);
    procedure LongTerm2TCP (MyTCPThread: TIdPeerThread);   //dec. 20
    function FindTrigger() : integer; // Jan. 21
  private
    SlideLabel : integer; // witch label is selected?
    Bitmap1, Bitmap4: Graphics.TBitmap;
    Scale : array[1..4] of TDispScale;
    MOC : integer; //MeasureOnChannel
    ChannelList : Array [0..maxCountWindow+1] of integer;
    //dec. 20 local PointArray : array [1..3,0..512] of integer;

    MeasuresCh : array[1..3] of TMeasure;
    procedure FillComboBoxes (Sender : TObject);
    procedure Measure;//(Sender: TObject);
    function  GiveScaledString (Val : real; Channel : integer) : String;
    procedure SaveAsTxt (FileType : integer; FileName : String ); //2=txt, 3=longterm
  end;

var   Oszi2Form : TOszi2Form;

implementation

uses MAIN, inout, Oszi2Options;

{$R *.DFM}
const MinSwing = 1e-9;


procedure TOszi2Form.FormCreate(Sender: TObject);
var j : integer;
    Key : char;
    Temp, Temp1 : integer;
begin
  if (Screen.PixelsPerInch <> 96) then begin
    Self.ScaleBy(96, Screen.PixelsPerInch);
    Refresh;
  end;

  for j:= 1 to 3 do
    MeasuresCh[j].ItemNr:= 2;// default mean

  MainForm.Oszi2Button.Down := true;
  for j:=0 to 3 do
    ChannelNr[j]:=0;

  MOC := 1;

  FillComboBoxes (Sender);

  //Bitmapdecleration
  Bitmap1 := Graphics.TBitmap.Create;
  Bitmap1.Height := 300;
  Bitmap1.Width := 512;
  Bitmap4 := Graphics.TBitmap.Create;
  Bitmap4.Height := 302;
  Bitmap4.Width := 514;

  //Imagedecleration
  Image1.Top:=12;
  Image1.Width := 514;
  Image1.Height := 302;

  //white Background
  Bitmap4.Canvas.Brush.Color:= clWhite;
  Bitmap4.Canvas.FillRect(Rect(0,0,Bitmap4.Width,Bitmap4.Height));

  //black frame
  Bitmap4.Canvas.Pen.Style := PSSOLID;
  Bitmap4.Canvas.Pen.Color:= clBlack;
  Bitmap4.Canvas.Rectangle(0,0,Bitmap4.Width,Bitmap4.Height);

  //x&y-axes
  Bitmap4.Canvas.Pen.Style := PSDOT;
  Bitmap4.Canvas.Pen.Color:= clGray;
  with Bitmap4.Canvas do begin
    for j:= 1 to 9 do begin
      MoveTo(0,j*30) ; LineTo(513,j*30);   //y-axes
    end;
    for j:= 1 to 7 do begin
      MoveTo(j*64,0) ; LineTo(j*64,300);   //x-axes
    end;
  end;

  //ini Channellegend
  Label13.Left:= 5;
  Label14.Left:= 5;
  Label15.Left:= 5;

  //copy bitmaps into image
  Image1.Canvas.CopyMode := cmSrcCopy;      // Bitmap4 is Background
  Image1.Canvas.CopyRect(Rect(0,0,514,302),Bitmap4.Canvas,Rect(0,0,514,302));

  //Left:=IniFile.ReadInteger('Oszi2','FormPosLeft',10);
  Temp:=IniFile.ReadInteger('Oszi2','FormPosLeft',10);
  if (Temp+20)>Screen.DesktopWidth then Temp:=20;
  Left:=Temp;

  Top:=IniFile.ReadInteger('Oszi2','FormPosTop',1);

  // jul.2013
  ClientHeight:=SaveButton.Top + SaveButton.Height+Image1.Top;
  // set width of form according to the most right outstanding poit
  // of it's objects
  Temp := SaveButton.Left + SaveButton.Width + Image1.Top;
  Temp1:= Image1.Left+ Image1.Width + Image1.Top;
  if Temp >= Temp1 then ClientWidth :=Temp
  else ClientWidth := Temp1;


  ScrollBar1.Position:=IniFile.ReadInteger('Oszi2','Offs1',50);
  ScrollBar2.Position:=IniFile.ReadInteger('Oszi2','Offs2',150);
  ScrollBar3.Position:=IniFile.ReadInteger('Oszi2','Offs3',250);

  RadioButton1.Checked:=IniFile.ReadBool('Oszi2','Radio1',true);
  RadioButton2.Checked:=IniFile.ReadBool('Oszi2','Radio2',false);
  RadioButton3.Checked:=IniFile.ReadBool('Oszi2','Radio3',false);
  RadioButton4.Checked:=IniFile.ReadBool('Oszi2','Radio4',false);
  RadioButton5.Checked:=IniFile.ReadBool('Oszi2','Radio5',true);
  RadioButton6.Checked:=IniFile.ReadBool('Oszi2','Radio6',false);
  RadioButton7.Checked:=IniFile.ReadBool('Oszi2','Radio7',false);
  RadioButton8.Checked:=IniFile.ReadBool('Oszi2','Radio8',false);
  RadioButton9.Checked:=IniFile.ReadBool('Oszi2','Radio9',true);
  RadioButton10.Checked:=IniFile.ReadBool('Oszi2','Radio10',false);
  RadioButton11.Checked:=IniFile.ReadBool('Oszi2','Radio11',false);
  RadioButton12.Checked:=IniFile.ReadBool('Oszi2','Radio12',false);

  Edit1.Text:=IniFile.ReadString('Oszi2','TimeBase','0.01');
  Key:=#13;
  Edit1KeyPress(Sender, Key);

  //show is called
end;

procedure TOszi2Form.FillComboBoxes (Sender : TObject);
var
  i, Lauf : integer;
  S : String;
  En2nd : boolean; // dec. 20
begin
  En2nd := false; // disable 2nd set
  if (InOutForm.LIAVersion=50) and (InOutForm.LIAModel=2) then
    En2nd := true; // enabkle 2nd set

  ComboBox1.Clear();
  ComboBox2.Clear();
  ComboBox3.Clear();

  ComboBox1.Items.Add('empty slot');
  ComboBox2.Items.Add('empty slot');
  ComboBox3.Items.Add('empty slot');

  ChannelList[0]:=0;  // set empty slot to DAC0  ??
  lauf:=1;

  if En2nd then begin // dec. 20  enable 2nd set
    for i:=0 to pred(InoutForm.ComboBox1.Items.Count) do begin
      S:=InoutForm.ComboBox1.Items[i];
      ComboBox1.Items.Add(S);
      ComboBox2.Items.Add(S);
      ComboBox3.Items.Add(S);
      ChannelList[i+1]:=i+maxCountDACWindow+10;
    end;
  end else begin
    for i:=0 to maxCountWindow do begin
      if i>maxCountDACWindow then
        Name:='ADC'+IntToStr(i-maxCountDACWindow)
      else
        Name:='DAC'+IntToStr(i+1);

      if IniFile.ReadBool('Scale',Name+'CheckBox1',false)
      or (Name='ADC11') or (Name='ADC12') or (Name='ADC13') or (Name='ADC14')
      then begin

        if Name='ADC11' then S:='X';
        if Name='ADC12' then S:='Y';
        if Name='ADC13' then S:='R';
        if Name='ADC14' then S:='Phi';

  //    if Name[1]='A' then begin //just for now
        Combobox1.Items.Add(IniFile.ReadString('Scale',Name+'Label2',S));
        Combobox2.Items.Add(IniFile.ReadString('Scale',Name+'Label2',S));
        Combobox3.Items.Add(IniFile.ReadString('Scale',Name+'Label2',S));
        ChannelList[Lauf]:=i;
        inc(lauf);
      end;
    end;
  end;

  ComboBox1.ItemIndex := 0;
  i:=IniFile.ReadInteger('Oszi2','Channel1',0);
  if ComboBox1.Items.Count>=i then
    ComboBox1.ItemIndex := i;

  ComboBox2.ItemIndex := 0;
  i:=IniFile.ReadInteger('Oszi2','Channel2',0);
  if ComboBox2.Items.Count>=i then
  ComboBox2.ItemIndex := i;

  ComboBox3.ItemIndex := 0;
  i:=IniFile.ReadInteger('Oszi2','Channel3',0);
  if ComboBox3.Items.Count>=i then
  ComboBox3.ItemIndex := i;
end;

// draw procedure for array-mod
procedure TOszi2Form.DataDraw;
var
  i, j : Integer;
  Swing : real;//Int64;
  PointArray : array [1..3]of array [0..512] of TPoint;
  len : array [0..3] of integer; // dec. 20
begin
 //clear bitmap
  Bitmap1.Canvas.Brush.Color:= clWhite;
  Bitmap1.Canvas.FillRect(Rect(0,0,Bitmap1.Width,Bitmap1.Height));

// first channel ///////////////////////////////////////
//  if Radiobutton1.Checked then begin   //0..max      nothing to do
//  if Radiobutton2.Checked then begin   //0..fixed    nothing to do
  for i:=1 to 3 do
    Scale[i].OffsData :=0;

  if Radiobutton3.Checked then begin    // 0..auto
    Swing := max (abs(Scale[1].Min),abs(Scale[1].Max));
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[1].Gain:=50/Swing;
  end;

  if Radiobutton4.Checked then begin    //auto .. auto
    Swing := abs(Scale[1].Max-Scale[1].Min);
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[1].Gain:=50/Swing;
    Scale[1].OffsData := (Scale[1].Min+Scale[1].Max) / 2;
  end;

  //second channel
  if Radiobutton7.Checked then begin    // 0..auto
    Swing := max (abs(Scale[2].Min),abs(Scale[2].Max));
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[2].Gain:=50/Swing;
  end;

  if Radiobutton8.Checked then begin    //auto .. auto
    Swing := abs(Scale[2].Max-Scale[2].Min);
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[2].Gain:=50/Swing;
    Scale[2].OffsData := (Scale[2].Min+Scale[2].Max) / 2;
  end;

  //thired channel
  if Radiobutton11.Checked then begin   // 0..auto
    Swing := max (abs(Scale[3].Min),abs(Scale[3].Max));
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[3].Gain:=50/Swing;
  end;

  if Radiobutton12.Checked then begin   //auto .. auto
    Swing := abs(Scale[3].Max-Scale[3].Min);
    if Swing < MinSwing then Swing:=MinSwing;
    Scale[3].Gain:=50/Swing;
    Scale[3].OffsData := (Scale[3].Min+Scale[3].Max) / 2;
  end;

  for j:=1 to 3 do begin
    len[j]:=pred(RDataArray[j]^.length); // thread save length
    for i:=0 to len[j] do
      try
        //PointArray[j][i] := -round((Rdataarray[j]^.data[i]-Scale[j].OffsData)*Scale[j].Gain)
        //                    +Scale[j].OffsPixel;
        PointArray[j][i] := Point(i,-round((Rdataarray[j]^.data[i]-Scale[j].OffsData)*Scale[j].Gain)
                                    +Scale[j].OffsPixel);

       except end;
  end;

  // y-Scale values
  if Scale[1].Gain>1e-9 then
    Label5.Caption:=GiveScaledString(30/Scale[1].Gain,1);
  if Scale[2].Gain>1e-9 then
    Label1.Caption:=GiveScaledString(30/Scale[2].Gain,2);
  if Scale[3].Gain>1e-9 then
    Label3.Caption:=GiveScaledString(30/Scale[3].Gain,3);

  // mean values
  // Label6.Caption:=GiveScaledString(Scale[1].Mean,1);
  // Label2.Caption:=GiveScaledString(Scale[2].Mean,2);
  // Label4.Caption:=GiveScaledString(Scale[3].Mean,3);
  // measure Values
  case MeasuresCh[1].ItemNr of
    1: Label6.Caption:=GiveScaledString(MeasuresCh[1].Mean,1);
    2: Label6.Caption:=GiveScaledString(MeasuresCh[1].RMS,1);
    3: Label6.Caption:=GiveScaledString(MeasuresCh[1].StdDiv,1);
  end;
  case MeasuresCh[2].ItemNr of
    1: Label2.Caption:=GiveScaledString(MeasuresCh[2].Mean,2);
    2: Label2.Caption:=GiveScaledString(MeasuresCh[2].RMS,2);
    3: Label2.Caption:=GiveScaledString(MeasuresCh[2].StdDiv,2);
  end;
  case MeasuresCh[3].ItemNr of
    1: Label4.Caption:=GiveScaledString(MeasuresCh[3].Mean,3);
    2: Label4.Caption:=GiveScaledString(MeasuresCh[3].RMS,3);
    3: Label4.Caption:=GiveScaledString(MeasuresCh[3].StdDiv,3);
  end;


  //draw pixels
  //if Radiobutton13.Checked then begin //pixel mode
  if not IniFile.ReadBool('osziopt','vector', true) then begin

    if Combobox1.ItemIndex <> 0 then
      for i := 0 to len[1] do begin
        Bitmap1.Canvas.Pixels
         [i, PointArray[1][i].Y] := clBlack;
      end;

    if Combobox2.ItemIndex <> 0 then
      for i := 0 to len[2] do
        Bitmap1.Canvas.Pixels[i,PointArray[2][i].Y] := clRed;

    if Combobox3.ItemIndex <> 0 then
      for i := 0 to len[3] do
        Bitmap1.Canvas.Pixels[i,PointArray[3][i].Y] := clGreen;

  end else begin // draw lines on bitmap
    //if Radiobutton14.Checked then begin

    { //faster is polyline
    if Combobox1.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clBlack;
      Bitmap1.Canvas.Moveto(1,PointArray[1][1]);
      for i := 2 to RDataarray[1]^.length do
        Bitmap1.Canvas.Lineto(i,PointArray[1][i]);
    end;

    if Combobox2.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clRed;
      Bitmap1.Canvas.Moveto(1,PointArray[2][1]);
      for i := 2 to RDataarray[2]^.length do
        Bitmap1.Canvas.LineTo(i,PointArray[2][i]);
    end;

    if Combobox3.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clGreen;
      Bitmap1.Canvas.Moveto(1,PointArray[3][1]);
      for i := 2 to RDataarray[3]^.length do
        Bitmap1.Canvas.Lineto(i,PointArray[3][i]);
    end;
    }

    if Combobox1.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clBlack;
      Bitmap1.Canvas.Polyline(Slice(PointArray[1],len[1]));
    end;

    if Combobox2.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clRed;
      Bitmap1.Canvas.Polyline(Slice(PointArray[2],len[2]));
    end;

    if Combobox3.ItemIndex <> 0 then begin
      Bitmap1.Canvas.Pen.Color:=clGreen;
      Bitmap1.Canvas.Polyline(Slice(PointArray[3],len[3]));
    end;
  end;   //draw lines on bitmap


  //copy bitmaps into image
  Image1.Canvas.CopyMode := cmSrcCopy;         // Bitmap4 is Background
  //if RDataarray[1]^.length>450 then  //nearly ready or ready
  if len[1]>450 then  //nearly ready or ready
    Image1.Canvas.CopyRect(Rect(0,0,514,302),Bitmap4.Canvas,Rect(0,0,514,302))
  else
    Image1.Canvas.CopyRect(Rect(0,0,RDataarray[1]^.length+50,302),Bitmap4.Canvas,Rect(0,0,RDataarray[1]^.length+50,302));

  Image1.Canvas.CopyMode := cmSrcAnd;
  Image1.Canvas.CopyRect(Rect(1,1,513,301),Bitmap1.Canvas,Rect(0,0,512,300));

  Measure;
end;

procedure TOszi2Form.InitLongTermData;
var Points : longint;
begin
  LongTermData.Enable:=false; // off is default
  if IniFile.ReadBool('Osziopt','LongTermEnable',false) then begin
    Points:=IniFile.ReadInteger('osziopt','LongTermDataPoints',10000)+1; // dec. 2ß +1
    LongTermData.Start:=0;
    LongTermData.Stop:=0;
    try
      setlength  (LongTermData.Datat, Points);
      setlength  (LongTermData.Data1, Points);
      setlength  (LongTermData.Data2, Points);
      setlength  (LongTermData.Data3, Points);
      setlength  (LongTermData.Data4, Points); /// Jan. 21
      LongTermData.DataPoints:=Points;
      LongTermData.Enable:=true; // on if no exception
    except // out of memory
      MessageDlg('Out of Memory!', mtInformation, [mbOk], 0);
      Oszi2OptionForm.CheckBox1.Checked:=false;
      Oszi2OptionForm.CheckBox1Click(Oszi2Form);
    end;
  end;
end;

// start -> just copy new data
procedure TOszi2Form.CopyLongTermData(Start:integer); // arg    dec. 20
var
  i, Index : integer;
begin

  if not GetOsziDataThread.Run then exit;// Jan. 21 already Stop recording
  if Oszi2Form.LongTermData.Virgin then // Jan. 21
    Start:=0; //cop< datapoints befire trigger
  Oszi2Form.LongTermData.Virgin:=false; // Jan. 21

  // dec. 20 1->start
  if LongTermData.Enable then begin
    for i := Start to pred(Rdataarray[1]^.length) do begin
      Index:=LongTermData.Stop;
      LongTermData.Datat[Index] := RDataarray[0]^.data[i];
      LongTermData.Data1[Index] := RDataarray[1]^.data[i];
      LongTermData.Data2[Index] := RDataarray[2]^.data[i];
      LongTermData.Data3[Index] := RDataarray[3]^.data[i];
      LongTermData.Data4[Index] := RDataarray[4]^.data[i];
      inc(Index);
      if Index>=LongTermData.DataPoints then
        Index:=0;
      if Index=LongTermData.Start then begin
        inc(LongTermData.Start);
        //Jan. 21 if LongTermData.Start>=LongTermData.DataPoints then begin
        //Jan. 21   LongTermData.Start:=0;

        if IniFile.ReadBool('osziopt','AcqFrame',false) then begin
          InOutForm.SetOszi2InAktiv;  // dec. 20
          break; // Jan. 21 Stop recording
        end;

        //1end;
      end;
      LongTermData.Stop:=Index;
    end;
  end;
end;

//////////////////////////////////////////////


//0..fixed - input of fixed-value
{
procedure TOszi2Form.Y1ScaleChange(Sender: TObject);
var Swing : integer;
begin
  Swing := max(abs(IOScale[Scale[1].Channel].Max),abs(IOScale[Scale[1].Channel].Min));
  try
    Scale[1].Gain:=Swing/150*(150-Scrollbar4.Position);
    if Scale[1].Gain>MinSwing then Scale[1].Gain := 50/Scale[1].Gain else Scale[1].Gain:=1;
  except
    Scale[1].Gain :=1;
  end;
end;
}
procedure TOszi2Form.YScaleChange(Sender: TObject);
var Swing : real; // Dec. 20 integer;
    ScaleNr : integer;
begin
  with Sender as TScrollBar do ScaleNr:= Tag;

  Swing := max(abs(IOScale[Scale[ScaleNr].Channel].Max),abs(IOScale[Scale[ScaleNr].Channel].Min));
  with Sender as TScrollBar do
    Scale[ScaleNr].Gain :=
       50.0*succ(Max)/((succ(Max)-Position)*Swing);
end;

//y-position
procedure TOszi2Form.OnChangeOffs(Sender: TObject);
begin
  Label13.Top:= Scrollbar1.Position + 5; //+5 for Image1.Top:=12
  Scale[1].OffsPixel:=Scrollbar1.Position;
  Label14.Top:= Scrollbar2.Position + 5;
  Scale[2].OffsPixel:=Scrollbar2.Position;
  Label15.Top:= Scrollbar3.Position + 5;
  Scale[3].OffsPixel:=Scrollbar3.Position;
  DataDraw;
end;

//channel management
procedure TOszi2Form.ComboBoxEnter(Sender: TObject);
begin
  with Sender as TComboBox do MOC := Tag;
  Measure;
end;

procedure TOszi2Form.Measure;
begin
  if Scale[MOC].Channel>=0 then begin
  end else begin
    Exit;
  end;

{
  try
    if Scale[MOC].Gain>0 then begin
      LabelTop.Caption   := GiveScaledString( Scale[MOC].OffsPixel
                              /Scale[MOC].Gain , MOC );
      LabelMid.Caption   := GiveScaledString( (Scale[MOC].OffsPixel-150)
                              /Scale[MOC].Gain , MOC );
      LabelBottom.Caption:= GiveScaledString( (Scale[MOC].OffsPixel-300)
                              /Scale[MOC].Gain , MOC );
     end;
  except end;
}
end;

procedure TOszi2Form.ScaleFindMinMaxData;
var i, j, N : integer;
    Max, Min : real;//integer;
    Sum : real;
    HardGain : real;
    Data, Sum2 : real;
  MyScale : real;
  MaxCh : integer;
begin
  // Jan. 21 test
  // for i := 0  to 511 do
  //   IDataarray[2]^.data[i] :=IDataarray[4]^.data[i];


  if InOutForm.StateTrigger<>0 then
    FindTrigger();

  // time Axis for longterm data
  for i := 0 to pred(IDataarray[0]^.length) do
    RDataarray[0]^.data[i] :=IDataarray[0]^.data[i]/IntFreqenz;

  HardGain := InOutForm.HardGain;//*1e-9;//*ADCScale[OsziPortList.Port[j]].Scale;
  MaxCh:=3;
  if IniFile.ReadBool('osziopt','Ch4On', false) then MaxCh:=4;
  for j:=1 to MaxCh do begin // Jan. 21 3->MaxCh

    case OsziPortList.Port[j] of
    11 : for i := 0 to pred(IDataarray[3]^.length) do // y
           RDataarray[j]^.data[i] :=IDataarray[3]^.data[i]*HardGain;
    10 : for i := 0 to pred(IDataarray[3]^.length) do // x
           RDataarray[j]^.data[i] :=IDataarray[4]^.data[i]*HardGain;
    12 : for i := 0 to pred(IDataarray[3]^.length) do // R
           RDataarray[j]^.data[i] :=
             Sqrt(1.0*IDataarray[3]^.data[i]*IDataarray[3]^.data[i]
                 +1.0*IDataarray[4]^.data[i]*IDataarray[4]^.data[i]) *HardGain;
    13 : for i := 0 to pred(IDataarray[3]^.length) do begin// phi
           RDataarray[j]^.data[i] :=arctan2( IDataarray[3]^.data[i],
                                    IDataarray[4]^.data[i] )*57.3; //*360/2/Pi
         end;
    else // of case
      MyScale:=IOScale[Scale[j].Channel].Scale; // dec. 20
      for i := 0 to pred(IDataarray[j]^.length) do
        RDataarray[j]^.data[i] :=IDataarray[j]^.data[i] * MyScale;
    end;

    RDataarray[j]^.length:=IDataarray[j]^.length;  // 1st data then length
  end;

  for j:=1 to 3 do begin
    Min:=RDataarray[j]^.data[0]; Max:=Min; Sum:=Min;
    Sum2:= sqr(Min);
    for i:= 1 to pred(RDataarray[j]^.length) do begin
      Data:=RDataarray[j]^.data[i];
      Sum:=Sum+Data;
      Sum2:= Sum2 + sqr(Data);

      if Max < Data then
        Max := Data;
      if Min > Data then
        Min := Data;
    end;
    Scale[j].Min:=Min; Scale[j].Max:=Max;
    N:=RDataarray[j]^.length;
    if N>1 then begin
      //Scale[j].Mean:=Sum/RDataarray[j]^.length;
      //Jul.2013 calculate Mean, RMS, Standard div
      MeasuresCh[j].Mean:= Sum/N;
      MeasuresCh[j].RMS:=sqrt(Sum2/N);
      MeasuresCh[j].StdDiv:= (Sum2 - sqr(Sum)/N)/Pred(N); // modified April 14
      MeasuresCh[j].StdDiv:=sqrt(abs(MeasuresCh[j].StdDiv)); // abs in case numerical error creates negative value
    end;
  end;

  { dec. 20 don't mix math with GUI, so move
  if Rdataarray[1]^.length >= 512 then begin
    if LongTermData.Enable then begin
     //dec. 20      CopyLongTermData;  // 512 points
     //dec. 20      InOutForm.Oszi2Init; // restart
    end;

    // new May 12
    if IniFile.ReadBool('osziopt','AcqFrame',false) then begin
      Oszi2Form.ScanButton.Down:=false;
      InOutForm.SetOszi2InAktiv;
    end;
  end;
  }
end;

procedure TOszi2Form.FormShow(Sender: TObject);
begin
  MainForm.Oszi2Button.Down := true;

  FillComboBoxes (Sender);
  OnChangeOffs(Sender);
  //Y1ScaleChange(Sender);
  YScaleChange(ScrollBar4);
  YScaleChange(ScrollBar5);
  YScaleChange(ScrollBar6);
  Scale1Change(Sender);
  Scale2Change(Sender);
  Scale3Change(Sender);

  InOutForm.SetOszi2Aktiv;
end;

procedure TOszi2Form.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  InOutForm.SetOszi2InAktiv;
  MainForm.Oszi2Button.Down := false;

  IniFile.WriteInteger('Oszi2','Channel1',ComboBox1.ItemIndex);
  IniFile.WriteInteger('Oszi2','Channel2',ComboBox2.ItemIndex);
  IniFile.WriteInteger('Oszi2','Channel3',ComboBox3.ItemIndex);

  Action:=caHide;
end;

procedure TOszi2Form.FormDestroy(Sender: TObject);
begin
  IniFile.WriteInteger('Oszi2','FormPosLeft',Left);
  IniFile.WriteInteger('Oszi2','FormPosTop',Top);

  IniFile.WriteInteger('Oszi2','Channel1',ComboBox1.ItemIndex);
  IniFile.WriteInteger('Oszi2','Channel2',ComboBox2.ItemIndex);
  IniFile.WriteInteger('Oszi2','Channel3',ComboBox3.ItemIndex);
  IniFile.WriteInteger('Oszi2','Offs1',ScrollBar1.Position);
  IniFile.WriteInteger('Oszi2','Offs2',ScrollBar2.Position);
  IniFile.WriteInteger('Oszi2','Offs3',ScrollBar3.Position);

  IniFile.WriteBool('Oszi2','Radio1',RadioButton1.Checked);
  IniFile.WriteBool('Oszi2','Radio2',RadioButton2.Checked);
  IniFile.WriteBool('Oszi2','Radio3',RadioButton3.Checked);
  IniFile.WriteBool('Oszi2','Radio4',RadioButton4.Checked);
  IniFile.WriteBool('Oszi2','Radio5',RadioButton5.Checked);
  IniFile.WriteBool('Oszi2','Radio6',RadioButton6.Checked);
  IniFile.WriteBool('Oszi2','Radio7',RadioButton7.Checked);
  IniFile.WriteBool('Oszi2','Radio8',RadioButton8.Checked);
  IniFile.WriteBool('Oszi2','Radio9',RadioButton9.Checked);
  IniFile.WriteBool('Oszi2','Radio10',RadioButton10.Checked);
  IniFile.WriteBool('Oszi2','Radio11',RadioButton11.Checked);
  IniFile.WriteBool('Oszi2','Radio12',RadioButton12.Checked);

  Bitmap1.Free;
  Bitmap4.Free;
end;

//save picture
procedure TOszi2Form.Button1Click(Sender: TObject);
var
  bm : Graphics.TBitmap;
begin
  InOutForm.SetOszi2InAktiv;
  //SaveDialog1.FileName:=IniFile.ReadString('osziopt','SaveName','c:\temp\noname');

  SaveDialog1.DefaultExt:=IniFile.ReadString('osziopt','SaveExt','dat');
  SaveDialog1.Filter:= 'Bitmap File (*.bmp)|*.bmp'
                     + '|Text-File (*.'+SaveDialog1.DefaultExt+')|*.'+SaveDialog1.DefaultExt
                     + '|Full Form (*.bmp)|*.bmp' ;
  if IniFile.ReadBool('Osziopt','LongTermEnable',false) then
    SaveDialog1.Filter:=SaveDialog1.Filter + '|Long Term Data-File |*.'
                       +SaveDialog1.DefaultExt;

  SaveDialog1.FilterIndex:=IniFile.ReadInteger('osziopt','FileType',1);
  //SaveDialog1.DefaultExt:=IniFile.ReadString('osziopt','SaveExt','dat');
  //SaveDialog1.Filter:= 'Bitmap File (*.bmp)|*.bmp|Text-File |*.'+SaveDialog1.DefaultExt;

  if SaveDialog1.Execute then begin
    IniFile.WriteInteger('osziopt','FileType',SaveDialog1.FilterIndex);

    if SaveDialog1.FilterIndex=1 then
      Image1.Picture.SaveToFile(SaveDialog1.Filename);
    if (SaveDialog1.FilterIndex=2)
    or (SaveDialog1.FilterIndex=4) // bugfix dec. 20
    then begin //2=txt, 4=longterm
      SaveAsTxt (SaveDialog1.FilterIndex, SaveDialog1.FileName);
    end;
    if SaveDialog1.FilterIndex=3 then begin// March 11
      //Dec. 20 GetFormImage.SaveToFile(SaveDialog1.Filename);
      //blank comboBox GetFormImage.SaveToFile(SaveDialog1.Filename);
      bm:=Graphics.TBitmap.Create;
      try
        bm.Width:=ClientWidth;
        bm.Height:=ClientHeight;
        Repaint;
        BitBlt(bm.Canvas.Handle, 0, 0, ClientWidth, ClientHeight, Canvas.Handle, 0, 0, SrcCopy);
        bm.SaveToFile(SaveDialog1.Filename);
      finally
        bm.Free;
      end;
    end;

  end;


end;

procedure TOszi2Form.Scale1Change(Sender: TObject);
var Swing : integer;
begin
  Scale[1].Channel:=ChannelList[ComboBox1.ItemIndex];
  if exch.OsziPortList.Port[1]<>IOScale[Scale[1].Channel].IOPort then begin
    exch.OsziPortList.Port[1]:=IOScale[Scale[1].Channel].IOPort;
    InOutForm.Oszi2Init;
  end;

  Scrollbar4.Visible := False;

  if ComboBox1.ItemIndex=0 then begin
    Label13.Visible := false;
    Scrollbar1.Visible := false;
    GroupBox6.Visible := false;
    Label5.Visible:=false;
    Label6.Visible:=false;
    DataDraw;
    Exit;
  end;

  Label13.Visible := true;
  Scrollbar1.Visible := true;
  GroupBox6.Visible:=true;
  Label5.Visible:=true;
  Label6.Visible:=true;

  if Radiobutton1.Checked then  begin   //0..max
    Swing:= max(abs(IOScale[Scale[1].Channel].Max),
                abs(IOScale[Scale[1].Channel].Min));
    Scale[1].Gain:=50/Swing;
  end;

  if Radiobutton2.Checked then begin    //0..fixed
    Scrollbar4.Visible := True;
    YScaleChange(ScrollBar4);
  end;

  DataDraw;
end;

procedure TOszi2Form.Scale2Change(Sender: TObject);
var Swing : integer;
begin
  Scale[2].Channel:=ChannelList[ComboBox2.ItemIndex];
  if exch.OsziPortList.Port[2]<>IOScale[Scale[2].Channel].IOPort then begin
    exch.OsziPortList.Port[2]:=IOScale[Scale[2].Channel].IOPort;
    InOutForm.Oszi2Init;
  end;

  Scrollbar5.Visible := false; // default

  if ComboBox2.ItemIndex=0 then begin
    Label14.Visible := false;
    Scrollbar2.Visible := false;
    GroupBox7.Visible := false;
    Label1.Visible:=false;
    Label2.Visible:=false;
    DataDraw;
    exit;
  end;

  Label14.Visible := true;
  Scrollbar2.Visible := true;
  GroupBox7.Visible:=true;
  Label1.Visible:=true;
  Label2.Visible:=true;

  if Radiobutton5.Checked then begin    //0..max
    Swing:= max(abs(IOScale[Scale[2].Channel].Max),
                abs(IOScale[Scale[2].Channel].Min));
    Scale[2].Gain:=50/Swing;
  end;

  if Radiobutton6.Checked then begin    //0..fixed
    Scrollbar5.Visible := True;
    YScaleChange(ScrollBar5);
  end;

  DataDraw;
end;

procedure TOszi2Form.Scale3Change(Sender: TObject);
var Swing : integer;
begin
  Scale[3].Channel:=ChannelList[ComboBox3.ItemIndex];
  if exch.OsziPortList.Port[3]<>IOScale[Scale[3].Channel].IOPort then begin
    exch.OsziPortList.Port[3]:=IOScale[Scale[3].Channel].IOPort;
    InOutForm.Oszi2Init;
  end;

  Scrollbar6.Visible := false; //default

  if ComboBox3.ItemIndex=0 then begin
    Label15.Visible := false;
    Scrollbar3.Visible := false;
    GroupBox8.Visible := false;
    Label3.Visible:=false;
    Label4.Visible:=false;
    DataDraw;
    exit;
  end;

  Label15.Visible := true;
  Scrollbar3.Visible := true;
  GroupBox8.Visible:=true;
  Label3.Visible:=true;
  Label4.Visible:=true;

  if Radiobutton9.Checked then begin    //0..max
    Swing:= max(abs(IOScale[Scale[3].Channel].Max),
                abs(IOScale[Scale[3].Channel].Min));
    Scale[3].Gain:=50/Swing;
  end;

  if Radiobutton10.Checked then begin    //0..fixed
    Scrollbar6.Visible := True;
    YScaleChange(ScrollBar6);
  end;

  DataDraw;
end;

function TOszi2Form.GiveScaledString (Val : real; Channel : integer) : String;
var S : string;
    ScaledVal : real;
begin
  if Scale[Channel].Channel<0 then begin
    Result:='';
    exit;
  end;

  ScaledVal:=Val;//*IOScale[Scale[Channel].Channel].Scale;

  if abs(ScaledVal)>=100000 then
    S:=FloatToStrF(ScaledVal,ffExponent,3,0)+' ' else
    if abs(ScaledVal)>=1000 then
      S:=' '+FloatToStrF(ScaledVal,ffFixed,5,0)+' ' else
      if abs(ScaledVal)>=1 then
        S:=' '+FloatToStrF(ScaledVal,ffFixed,5,2)+' ' else
          if abs(ScaledVal)>=1e-3 then
            S:=' '+FloatToStrF(ScaledVal*1000,ffFixed,5,2)+'m' else
              if abs(ScaledVal)>=1e-6 then
                S:=' '+FloatToStrF(ScaledVal/1e-6,ffFixed,5,2)+'µ' else
                  if abs(ScaledVal)>=1e-9 then
                    S:=' '+FloatToStrF(ScaledVal/1e-9,ffFixed,5,2)+'n' else
                      S:=FloatToStrF(ScaledVal,ffFixed,2,3);
  Result:=S +IOScale[Scale[Channel].Channel].PhysUnit;
end;

procedure TOszi2Form.Edit1KeyPress(Sender: TObject; var Key: Char);
var TimeBase : single;
    Index : integer;
    S : String;
begin
  with Edit1 do
    if Key=#13 then begin
      try
        S:=Text;
        Index:=Pos('.', S); if Index>0 then S[Index]:=DecimalSeparator;
        Index:=Pos(',', S);
          if Index>0 then S[Index]:=DecimalSeparator;

        if Text[length(S)]='m' then
          TimeBase:=StrToFloat( copy(S,0,length(S)-1)) / 1000
        else
          TimeBase:=StrToFloat(S);
        if TimeBase<0 then begin
          Color:=clRed;
          exit;
        end;

        IniFile.WriteFloat('Oszi2','TimeBase',TimeBase);
        exch.OsziPortList.TimeBase:=TimeBase/64;
        InOutForm.Oszi2Init;
//        InOutForm.SetOszi2Aktiv;
        TimeBase:=exch.OsziPortList.TimeBase*64;
        if TimeBase<1 then
          Text:=FloatToStrF(TimeBase*1000, ffFixed,3,1)+'m'
        else
          Text:=FloatToStrF(TimeBase, ffFixed,5,3);
        Color:=clWhite;
        Key:=#0;
      except
        Color:=clRed;
      end;
    end else begin
      Color:=clSilver;
    end;
end;

procedure TOszi2Form.LabelMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
var Y1 : integer;
begin
  y1:=Mouse.CursorPos.Y-Top-30-5;
  if (Y1>=0) and (Y1<300) then begin
    case SlideLabel of
    1 : Scrollbar1.Position:=y1;
    2 : Scrollbar2.Position:=y1;
    3 : Scrollbar3.Position:=y1;
    else exit end;
    OnChangeOffs(Sender);
  end;
end;

procedure TOszi2Form.LabelMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  with Sender as TLabel do begin
    SlideLabel:=Tag;
    Color:=clBtnHighlight;
  end;
end;

procedure TOszi2Form.LabelMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  SlideLabel:=0;

  with Sender as TLabel do
    Color:=clBtnFace;
end;

procedure TOszi2Form.ScanButtonClick(Sender: TObject);
begin
  if Oszi2Form.ScanButton.Down then begin
    InOutForm.SetOszi2Aktiv
  end else begin
    InOutForm.SetOszi2InAktiv;
  end;
end;

 //2=txt, 3=longterm
procedure TOszi2Form.SaveAsTxt (FileType : integer; FileName : String );
var f : TextFile;
    i : integer;
    DataPoints : integer;
    Scale1, Scale2, Scale3 : real;
    Scale4 : real; // Jan. 21
    DelimiterSave : String[2];
    OldCursor : TCursor;
    //Stop : integer;
    IndexX, Index1, Index2, Index3 : integer;
    Index4 : boolean; // Ján. 21

procedure FillDelimiterSave;
begin
  case IniFile.ReadInteger('osziopt','DelimiterSave', 1) of
  0 : DelimiterSave:='';
  1 : DelimiterSave:=#9;  //TAB
  2 : DelimiterSave:=' ';
  3 : DelimiterSave:=',';
  4 : DelimiterSave:='.';
  else
    DelimiterSave:='';
  end;
end;


begin
  try
    AssignFile(F, FileName);
    {$I-} rewrite(f) {$I-};
    if IOResult<>0 then begin
      MessageDlg('Can''t save file!', mtInformation, [mbOk], 0);
      exit;
    end;

    FillDelimiterSave;

    if IniFile.ReadBool('osziopt','SaveHeader',false) then begin
      if IniFile.ReadBool('osziopt','xAxis',true) then
        //write (f, 'Nr.'+DelimiterSave);
        write (f, 'Time'+DelimiterSave); // March 11
      if ComboBox1.ItemIndex>0 then
        write (f, ComboBox1.Text+DelimiterSave);
      if ComboBox2.ItemIndex>0 then
        write (f, ComboBox2.Text+DelimiterSave);
      if ComboBox3.ItemIndex>0 then
        write (f, ComboBox3.Text);
      writeln (f);
    end;

    if IniFile.ReadBool('osziopt','SaveComment',false) then
      writeln (f, IniFile.ReadString('osziopt','Comment',''));

    Scale1:=IOScale[Scale[1].Channel].Scale;
    Scale2:=IOScale[Scale[2].Channel].Scale;
    Scale3:=IOScale[Scale[3].Channel].Scale;
    Scale4:=IOScale[Scale[4].Channel].Scale;

    if FileType=2 then begin // short term data
      datapoints:=RDataArray[1].length;
      for i:=0 to pred(datapoints) do begin
        if IniFile.ReadBool('osziopt','xAxis',true) then
          //write   (f, IntToStr(i):3 , DelimiterSave);
          write   (f, FloatToStrF(i* exch.OsziPortList.TimeBase,ffGeneral ,9 ,0), DelimiterSave); // Match 11
        if ComboBox1.ItemIndex>0 then
          write   (f, FloatToStrF( Rdataarray[1]^.data[i]*Scale1, ffGeneral,6,0):8, DelimiterSave);
        if ComboBox2.ItemIndex>0 then
          write   (f, FloatToStrF( Rdataarray[2]^.data[i]*Scale2, ffGeneral,6,0):8, DelimiterSave);
        if ComboBox3.ItemIndex>0 then
          write   (f, FloatToStrF( Rdataarray[3]^.data[i]*Scale3, ffGeneral,6,0):8);
        writeln (f);
      end;
    end;
    if FileType=4 then begin // long term data
      OldCursor:=Screen.Cursor;

      if IniFile.ReadBool('osziopt','xAxis',true) then IndexX:=1 else IndexX:=0;
      Index1:=ComboBox1.ItemIndex;
      Index2:=ComboBox2.ItemIndex;
      Index3:=ComboBox3.ItemIndex;
      //Jan. 21
      Index4:=IniFile.ReadBool('osziopt','Ch4On', false);
      //IniFile.WriteBool('osziopt','Ch4On', Index4);

      i :=LongTermData.Start; // dec. 20 use i instead of LongTermData.Start
      while (i <> LongTermData.Stop) do begin
        //Index:=LongTermData.Start;
        if IndexX>0 then                       // dec. 20 :12:3
          write   (f, LongTermData.Datat[i]:12:5);
        if Index1>0 then
          write   (f, DelimiterSave, FloatToStrF( LongTermData.Data1[i], ffGeneral,6,0):8);
        if Index2>0 then
          write   (f, DelimiterSave, FloatToStrF( LongTermData.Data2[i], ffGeneral,6,0):8);
        if Index3>0 then
          write   (f, DelimiterSave, FloatToStrF( LongTermData.Data3[i], ffGeneral,6,0):8);
        if Index4 then
          write   (f, DelimiterSave, FloatToStrF( LongTermData.Data4[i], ffGeneral,6,0):8);
        writeln (f);

        inc(i);
        //dec. 20 if LongTermData.Start>=pred(LongTermData.DataPoints) then LongTermData.Start:=0;
        if i>=LongTermData.DataPoints then i:=0;
      end;

      Screen.Cursor:=OldCursor;
    end;



  finally
    CloseFile(F);
  end;

end;



procedure TOszi2Form.SpeedButton1Click(Sender: TObject);
begin
  Oszi2OptionForm.Visible:=true;
  Oszi2OptionForm.Show;
end;

procedure TOszi2Form.RMSItemClick(Sender: TObject);
var Acomponent  : TComponent;
    AParentMenu : TMenu;
    ALabel      : TLabel;
begin
  AParentMenu := TMenuItem(Sender).GetParentMenu;
  Acomponent  := TPopupMenu(AParentMenu).PopupComponent;
  ALabel:= TLabel(Acomponent) ;
  with ALabel do begin
    MeasuresCh[Tag].ItemNr:= 1;
    Hint:= 'RMS';
  end;
end;

procedure TOszi2Form.MeanItemClick(Sender: TObject);
var Acomponent  : TComponent;
    AParentMenu : TMenu;
    ALabel      : TLabel;
begin
  AParentMenu := TMenuItem(Sender).GetParentMenu;
  Acomponent  := TPopupMenu(AParentMenu).PopupComponent;
  ALabel:= TLabel(Acomponent) ;
  with ALabel do begin
    MeasuresCh[Tag].ItemNr:= 2;
    Hint:= 'Mean'
  end;
end;

procedure TOszi2Form.StdDevItemClick(Sender: TObject);
var Acomponent  : TComponent;
    AParentMenu : TMenu;
    ALabel      : TLabel;
begin
  AParentMenu := TMenuItem(Sender).GetParentMenu;
  Acomponent  := TPopupMenu(AParentMenu).PopupComponent;
  ALabel:= TLabel(Acomponent) ;
  with ALabel do begin
    MeasuresCh[Tag].ItemNr:= 3;
    Hint:= 'Standard Deviation'
  end;
end;

// measure menu pops up
procedure TOszi2Form.PopupOSZIMenu1Popup(Sender: TObject);
var Acomponent  : TComponent;
    ALabel      : TLabel;
    i: byte;
begin
  Acomponent  := TPopupMenu(Sender).PopupComponent;
  ALabel      := TLabel(Acomponent) ;
  with ALabel do
   for i := 0 to PopupMenu.Items.Count-1 do
     if succ(i) = MeasuresCh[Tag].ItemNr
       then PopupMenu.Items[i].Checked:= true
     else   PopupMenu.Items[i].Checked:= false;
end;


procedure TOszi2Form.LongTerm2TCP (MyTCPThread: TIdPeerThread);   //dec. 20
var
  i : integer;
  IndexX, Index1, Index2, Index3 : integer;
  DelimiterSave : String[2];
  Index4 : boolean;

procedure FillDelimiterSave;
begin
  case IniFile.ReadInteger('osziopt','DelimiterSave', 1) of
  0 : DelimiterSave:='';
  1 : DelimiterSave:=#9;  //TAB
  2 : DelimiterSave:=' ';
  3 : DelimiterSave:=',';
  4 : DelimiterSave:='.';
  else
    DelimiterSave:='';
  end;
end;


begin

  if IniFile.ReadBool('osziopt','xAxis',true) then IndexX:=1 else IndexX:=0;
  Index1:=ComboBox1.ItemIndex;
  Index2:=ComboBox2.ItemIndex;
  Index3:=ComboBox3.ItemIndex;
  Index4:=IniFile.ReadBool('osziopt','Ch4On', false);


  FillDelimiterSave;

  i :=LongTermData.Start; // dec. 20 use i instead of LongTermData.Start
  while (i <> LongTermData.Stop) do begin
      if IndexX>0 then                       // dec. 20 :12:3
        MyTCPThread.Connection.write ( FloatToStrF(LongTermData.Datat[i], ffGeneral,12,5));
      if Index1>0 then
        MyTCPThread.Connection.write ( DelimiterSave + FloatToStrF( LongTermData.Data1[i], ffGeneral,6,0));
      if Index2>0 then
        MyTCPThread.Connection.write ( DelimiterSave + FloatToStrF( LongTermData.Data2[i], ffGeneral,6,0));
      if Index3>0 then
        MyTCPThread.Connection.write ( DelimiterSave + FloatToStrF( LongTermData.Data3[i], ffGeneral,6,0));

      if Index4 then
        MyTCPThread.Connection.write ( DelimiterSave + FloatToStrF( LongTermData.Data4[i], ffGeneral,6,0));

      MyTCPThread.Connection.write (#$d+#$a);

      inc(i);
    if i>=LongTermData.DataPoints then i:=0;
  end;

end;
//Jan. 21
function TOszi2Form.FindTrigger() : integer;
var
  i, j : integer;
  len : integer;
  StartSearch, TriggerFoundAt : integer;
  Mask : integer;
begin
  if IDataarray[1]^.length<70 then exit; // too short

  Mask:=256;
  if Lockin.TiggerOn=2 then   Mask:=512;

  if InOutForm.StateTrigger>0 then begin // search for edge
    for i := 64  to (IDataarray[1]^.length-2) do begin
      if (IDataarray[4]^.data[i] and Mask)=0 then begin
        if (IDataarray[4]^.data[i+1] and Mask) <> 0 then begin
          InOutForm.StateTrigger:=0;
          TriggerFoundAt :=i;
          break;
        end;
      end;
    end;
  end;

  Result:=0;
  len:=IDataarray[1]^.length;
  if (InOutForm.StateTrigger>0) then begin
    for j:=0 to 4 do begin
      for i := 0  to 64 do
        IDataarray[j]^.data[i] :=IDataarray[j]^.data[len-65+i];
      IDataarray[j]^.length:=65;
    end;
  end else if InOutForm.StateTrigger=0 then begin
    for j:=0 to 4 do begin
      for i := 0  to 63 do
        IDataarray[j]^.data[i] :=IDataarray[j]^.data[+i+TriggerFoundAt-63];
      IDataarray[j]^.length:=64;
    end;
  end;

end;



end.



