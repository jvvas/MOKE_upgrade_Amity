'''
 * (C) Copyright 08/2024
 *
 * Anfatec Instruments AG 
 * Melanchthonstr. 28 
 * 08606 Oelsnitz/i.V.
 * Germany
 * https://www.anfatec.de/
 *
 * Feel free to use it.
 *

- 05.08.24 -> added delay

'''

# -*- coding: UTF-8 -*-
import sys
import time
import ctypes
import LoadDLL

# Load DLL
DLL = LoadDLL.DLL_Load()

delay = 0.1 # depends on USB/PC speed

# ---- INPUT -----

def SetFrequency(f):
    DLL._SetLockInFreq.argtype = [ctypes.c_double];
    DLL._SetLockInFreq.restype = ctypes.c_double;
    f2 = ctypes.c_double(f);
    value = DLL._SetLockInFreq(f2);
    time.sleep(delay);
    return value;
    
def SetAmplitude(Ampl):     # gibt immer 0 zurück???
    DLL._SetLockInAmpl.argtype = [ctypes.c_double];
    DLL._SetLockInAmpl.restype = ctypes.c_double;
    Ampl2 = ctypes.c_double(Ampl);
    value = DLL._SetLockInAmpl(Ampl2);
    time.sleep(delay);
    return value;

# in degrees
def SetPhase(phase):
    DLL._SetLockInPhase.argtype = [ctypes.c_double];
    DLL._SetLockInPhase.restype = ctypes.c_double;
    phase2 = ctypes.c_double(phase);
    value = DLL._SetLockInPhase(phase2);
    if value!=phase:
        print('  ')
    time.sleep(delay);
    return value;

def SetInputGain(gain):
    DLL._SetLockInHardGain.argtype = [ctypes.c_int32];
    DLL._SetLockInHardGain.restype = ctypes.c_int32;
    gain2 = ctypes.c_int32(gain);
    value = DLL._SetLockInHardGain(gain2);
    time.sleep(delay);
    return value;

# 0, 1 off/on
def SetPllOn(state):    
    DLL._SetLockInPllOn.argtype = [ctypes.c_int32];
    DLL._SetLockInPllOn.restype = ctypes.c_int32;
    state2 = ctypes.c_int32(state);
    value = DLL._SetLockInPllOn(state2);
    time.sleep(delay);
    return value;

# 0 ... 6dB      1 ... 12dB     2 ... 24dB
def SetSlope(slope):  
    DLL._SetLockInRollOff.argtype = [ctypes.c_int32];
    DLL._SetLockInRollOff.restype = ctypes.c_int32;
    slope2 = ctypes.c_int32(slope);
    value = DLL._SetLockInRollOff(slope2);
    time.sleep(delay);
    return value;
    
def SetTimeConstant(Tau):    
    Tau_ = [0.00001, 0.00002, 0.00005, 0.0001, 0.0002, 0.0005, 0.001, 0.002,
            0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5]    #in sek
    
    DLL._SetLockInTimeConst.argtype = [ctypes.c_int32];
    DLL._SetLockInTimeConst.restype = ctypes.c_int32;
    Tau2 = ctypes.c_int32(Tau);
    value = DLL._SetLockInTimeConst(Tau2);
    value2 = Tau_[value];
    time.sleep(delay);
    return value, value2;
    
def SetHarmonic(harm):
    DLL._SetLockInHarm.argtype = [ctypes.c_int32];
    DLL._SetLockInHarm.restype = ctypes.c_int32;
    harm2 = ctypes.c_int32(harm);
    value = DLL._SetLockInHarm(harm2);
    time.sleep(delay);
    return value;

# 0 ... dc      1 ... ac
def SetLockinCoupling(ac):
    DLL._SetLockInCoupling.argtype = [ctypes.c_int32];
    DLL._SetLockInCoupling.restype = ctypes.c_int32;
    ac2 = ctypes.c_int32(ac);
    value = DLL._SetLockInCoupling(ac2);
    time.sleep(delay);
    return value;

def SetLockinTimeBase(timebase):
    DLL._SetLockInTimeBase.argtype = [ctypes.c_double];
    DLL._SetLockInTimeBase.restype = ctypes.c_double;
    timebase2 = ctypes.c_double(timebase);
    value = DLL._SetLockInTimeBase(timebase2);
    time.sleep(delay);
    return value;

def SetLockinSync(Sync):
    DLL._SetLockInSync.argtype = [ctypes.c_int32];
    DLL._SetLockInSync.restype = ctypes.c_int32;
    Sync2 = ctypes.c_int32(Sync);
    value = DLL._SetLockInSync(Sync2);
    time.sleep(delay);
    return value;

def SetLockinAUX(Channel, Input, MaxRange):
    DLL._SetLockInAUX.argtypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double];
    DLL._SetLockInAUX.restypes = ctypes.c_int32, ctypes.c_int32, ctypes.c_double;
    Channel2 = ctypes.c_int32(Channel);
    Input2 = ctypes.c_int32(Input);
    MaxRange2 = ctypes.c_double(MaxRange);
    DLL._SetLockInAUX(Channel2, Input2, MaxRange2);
    time.sleep(delay);

def SetLockinPID(Channel, Input, Offset, Kp, Ti, Td):
    DLL._SetLockInPID.argtypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double, ctypes.c_double, ctypes.c_double];
    DLL._SetLockInPID.restypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double, ctypes.c_double, ctypes.c_double];
    Channel2 = ctypes.c_int32(Channel);
    Input2 = ctypes.c_int32(Input);
    Offset2 = ctypes.c_double(Offset);
    Kp2 = ctypes.c_double(Kp);
    Ti2 = ctypes.c_double(Ti);
    Td2 = ctypes.c_double(Td);
    DLL._SetLockInPID(Channel2, Input2, Offset2, Kp2, Ti2, Td2);
    time.sleep(delay);

    
# ----- OUTPUT -----

# 0 ... X       1 ... Y         2 ... R         3 ... Phi
def GetLockinChannel(Nr):
    DLL._GetLockInChannel.argtype = [ctypes.c_int32];
    DLL._GetLockInChannel.restype = ctypes.c_double;
    Nr2 = ctypes.c_int32(Nr);
    value = DLL._GetLockInChannel(Nr2);
    time.sleep(delay);
    return value;

def GetVersion():
    DLL._GetVersion.argtypes = None;
    DLL._GetVersion.restype = ctypes.c_wchar_p;
    version = ctypes.c_wchar_p;
    version = DLL._GetVersion();
    time.sleep(delay);
    return version;

def IsUSBLockin():
    DLL._IsUSBLockin.argtype = None;
    DLL._IsUSBLockin.restype = ctypes.c_int32;
    value = ctypes.c_int32;
    value = DLL._IsUSBLockin();
    time.sleep(delay);
    return value;

def GetLockinStatus():
    DLL._GetLockInStatus.argtype = None;
    DLL._GetLockInStatus.restype = ctypes.c_int32;
    value = ctypes.c_int32;
    value = DLL._GetLockInStatus();
    time.sleep(delay);
    return value;
