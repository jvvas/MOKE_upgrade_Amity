program LockIn;

// Copyright (C) 2000..05..8..12 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt
//

uses
  Forms,
  Main in 'Main.pas' {MainForm},
  About in 'About.pas' {AboutBox},
  InOut in 'InOut.pas' {InOutForm},
  ExCh in 'ExCh.pas',
  dnc in 'dnc.pas' {dncForm},
  LockInOption in 'LockInOption.pas' {LockInOptionForm},
  Spekt in 'Spekt.pas' {SpektForm},
  SpektOption in 'SpektOption.pas' {SpektOptionForm},
  generator in 'generator.pas' {GenForm},
  DisplayAD in 'DisplayAD.pas' {DisplayADForm},
  Oszi2 in 'Oszi2.pas' {Oszi2Form},
  I2C in 'I2C.pas',
  Oszi2Options in 'Oszi2Options.pas' {Oszi2OptionForm},
  PID in 'PID.pas' {PIDForm},
  DevPath in 'DevPath.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TInOutForm, InOutForm);
  Application.CreateForm(TAboutBox, AboutBox);
  Application.CreateForm(TdncForm, dncForm);
  Application.CreateForm(TLockInOptionForm, LockInOptionForm);
  Application.CreateForm(TSpektForm, SpektForm);
  Application.CreateForm(TSpektOptionForm, SpektOptionForm);
  Application.CreateForm(TGenForm, GenForm);
  Application.CreateForm(TDisplayADForm, DisplayADForm);
  Application.CreateForm(TOszi2Form, Oszi2Form);
  Application.CreateForm(TOszi2OptionForm, Oszi2OptionForm);
  Application.CreateForm(TPIDForm, PIDForm);
  Application.Run;
end.
