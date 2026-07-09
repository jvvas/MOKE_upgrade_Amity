// Copyright (C) 2007 Falk Mueller
//
// mailbox@anfatec.de
// Falk Mueller
// Melanchthonstr. 28
// Oelsnitz
// D-08606
// Germany

// Terms and Condition look to gpl.txt

// LockIn.ini has to be in c:/windows directory
// if it is not there, there will we just a short message! Please take this seriose.

// lockin.dll best place is also in c:/windows

// function with receive arguments tries to echo this arguments
// if the arguments are in a usefull range, otherwise not.
// This is a way to check that everything is OK


  procedure SetLockInFreq (var freq : real); cdecl;  external 'LockIn.dll';
  // freq in Hz

  procedure SetLockInAmpl (var Ampl : real);  cdecl;  external 'LockIn.dll';
  // Ampl in V

  procedure SetLockInPhase (var Phase : real); cdecl;  external 'LockIn.dll';
  // Phase in deg

  procedure SetLockInHarm  (var Harmonic : integer); cdecl;  external 'LockIn.dll';
  // 2 ..15 for higher harmonics

  procedure SetLockInPllOn (var PllOn : integer);cdecl;  external 'LockIn.dll';
  // PLL_ON  ON=1  Off=0

  procedure SetLockInTimeConst (var TimeConst : integer); cdecl;  external 'LockIn.dll';
  // 0 =  0.2 ms
  // 1 =  0.5 ms
  // 2 =  1 ms
  // 3 =  2 ms
  // 4 =  5 ms
  // 5 =  10 ms
  // 6 =  20 ms
  // 7 =  50 ms
  // 8 =  100 ms
  // 9 =  200 ms
  // 10 =  500 ms
  // 11 =  1 s
  // 12 =  2 s
  // 13 =  5 s


  procedure SetLockInRollOff   (var RollOff : integer); cdecl;  external 'LockIn.dll';
  // 0 = 6 db/oct
  // 1 = 12 db/oct
  // 2 = 24  db/oct

  procedure SetLockInHardGain (var Gain : integer); cdecl;  external 'LockIn.dll';
  // 0 = less gain, highest dyn. reserve, large input span, for large or noisy signals
  // 1 = normal gain
  // 2 = highest gain, small dyn. reserve, small input span, for tiny signals


  procedure GetLockInChannel (var Channel : integer; var Value : real); cdecl;  external 'LockIn.dll';
  // 0 = X  in-phase signal in Volt
  // 1 = Y  90 deg. out of phase in Volt
  // 2 = R  amplitude in Volt
  // 3 = phi Phase between exitation and input signal in deg
