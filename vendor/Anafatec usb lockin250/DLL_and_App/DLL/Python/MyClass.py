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


import sys
import time
import ctypes

delay = 0.1 # depends on USB/PC speed


class MyDevice(object):

    def __init__(self, device_id, dll_name):
        '''Return a object'''
        self.DLL_Load(dll_name)        
        self.SetUsedDevice(device_id)
        time.sleep(delay)
        #self.SetUsedDeviceByIndex(device_id)

    def DLL_Load(self,dll_name):
        # Get current filepath
        path = sys.path[0];
        print(path+"\\"+dll_name);
        self.DLL = ctypes.CDLL(path+"\\"+dll_name)
        time.sleep(delay);
        #print(self.DLL, ' ', path+"\\"+dll_name)
        
    def SetUsedDevice(self, ID):
        self.DLL._SetUsedDevice.argtype = ctypes.c_wchar_p;
        self.DLL._SetUsedDevice.restypes = ctypes.c_int32;
        ID2 = ctypes.c_wchar_p(ID);
        value = self.DLL._SetUsedDevice(ID2);
        time.sleep(delay);
        #print(value)

    # 12.01.24 not tested
    def SetUsedDeviceByIndex(self, Index):
        self.DLL._SetUsedDevice.argtype = ctypes.c_int32;
        self.DLL._SetUsedDevice.restypes = ctypes.c_int32;
        Index2 = ctypes.c_int32(Index);
        value = self.DLL._SetUsedDevicePerIndex(Index2);
        time.sleep(delay);
        #print(value)        

    def SetFrequency(self, f):
        self.DLL._SetLockInFreq.argtype = [ctypes.c_double];
        self.DLL._SetLockInFreq.restype = ctypes.c_double;
        f2 = ctypes.c_double(f);
        value = self.DLL._SetLockInFreq(f2);
        time.sleep(delay);
        return value;

    def SetAmplitude(self, Ampl):
        self.DLL._SetLockInAmpl.argtype = [ctypes.c_double];
        self.DLL._SetLockInAmpl.restype = ctypes.c_double;
        Ampl2 = ctypes.c_double(Ampl);
        value = self.DLL._SetLockInAmpl(Ampl2);
        time.sleep(delay);
        return value;

    def SetPhase(self, phase):
        self.DLL._SetLockInPhase.argtype = [ctypes.c_double];
        self.DLL._SetLockInPhase.restype = ctypes.c_double;
        phase2 = ctypes.c_double(phase);
        value = self.DLL._SetLockInPhase(phase2);
        time.sleep(delay);
        return value;

    def SetInputGain(self, gain):
        self.DLL._SetLockInHardGain.argtype = [ctypes.c_int32];
        self.DLL._SetLockInHardGain.restype = ctypes.c_int32;
        gain2 = ctypes.c_int32(gain);
        value = self.DLL._SetLockInHardGain(gain2);
        time.sleep(delay);
        return value;

    # 0, 1 off/on
    def SetPllOn(self, state):
        self.DLL._SetLockInPllOn.argtype = [ctypes.c_int32];
        self.DLL._SetLockInPllOn.restype = ctypes.c_int32;
        state2 = ctypes.c_int32(state);
        value = self.DLL._SetLockInPllOn(state2);
        time.sleep(delay);
        return value;

    # 0 ... 6dB      1 ... 12dB     2 ... 24dB
    def SetSlope(self, slope):
        self.DLL._SetLockInRollOff.argtype = [ctypes.c_int32];
        self.DLL._SetLockInRollOff.restype = ctypes.c_int32;
        slope2 = ctypes.c_int32(slope);
        value = self.DLL._SetLockInRollOff(slope2);
        time.sleep(delay);
        return value;

    # USB Lockin has other time constances -> other index than the PCI time constants index
    def SetTimeConstant(self, Tau):    
        Tau_ = [0.00001, 0.00002, 0.00005, 0.0001, 0.0002, 0.0005, 0.001, 0.002,
            0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5]    #in sek

        self.DLL._SetLockInTimeConst.argtype = [ctypes.c_int32];
        self.DLL._SetLockInTimeConst.restype = ctypes.c_int32;

        if self.IsUSBLockin()==0:   #PCI
            Tau = Tau - 4;      #PCI beginnt erst bei index 4

        Tau2 = ctypes.c_int32(Tau);
        value = self.DLL._SetLockInTimeConst(Tau2);
        time.sleep(delay);

        if self.IsUSBLockin()==0:   #PCI
            value = value + 4;      
            
        value2 = Tau_[value];
        return value, value2;

    def SetHarmonic(self, harm):
        self.DLL._SetLockInHarm.argtype = [ctypes.c_int32];
        self.DLL._SetLockInHarm.restype = ctypes.c_int32;
        harm2 = ctypes.c_int32(harm);
        value = self.DLL._SetLockInHarm(harm2);
        time.sleep(delay);
        return value;

    # 0 ... dc      1 ... ac
    def SetLockinCoupling(self, ac):
        self.DLL._SetLockInCoupling.argtype = [ctypes.c_int32];
        self.DLL._SetLockInCoupling.restype = ctypes.c_int32;
        ac2 = ctypes.c_int32(ac);
        value = self.DLL._SetLockInCoupling(ac2);
        time.sleep(delay);
        return value;

    def SetLockinTimeBase(self, timebase):
        self.DLL._SetLockInTimeBase.argtype = [ctypes.c_double];
        self.DLL._SetLockInTimeBase.restype = ctypes.c_double;
        timebase2 = ctypes.c_double(timebase);
        value = self.DLL._SetLockInTimeBase(timebase2);
        time.sleep(delay);
        return value;

    def SetLockinSync(self, Sync):
        self.DLL._SetLockInSync.argtype = [ctypes.c_int32];
        self.DLL._SetLockInSync.restype = ctypes.c_int32;
        Sync2 = ctypes.c_int32(Sync);
        value = self.DLL._SetLockInSync(Sync2);
        time.sleep(delay);
        return value;
    
    def SetLockinAUX(self, Channel, Input, MaxRange):
        self.DLL._SetLockInAUX.argtypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double];
        self.DLL._SetLockInAUX.restypes = ctypes.c_int32, ctypes.c_int32, ctypes.c_double;
        Channel2 = ctypes.c_int32(Channel);
        Input2 = ctypes.c_int32(Input);
        MaxRange2 = ctypes.c_double(MaxRange);
        self.DLL._SetLockInAUX(Channel2, Input2, MaxRange2);
        time.sleep(delay);

    def SetLockinPID(self, Channel, Input, Offset, Kp, Ti, Td):
        self.DLL._SetLockInPID.argtypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double, ctypes.c_double, ctypes.c_double];
        self.DLL._SetLockInPID.restypes = [ctypes.c_int32, ctypes.c_int32, ctypes.c_double, ctypes.c_double, ctypes.c_double];
        Channel2 = ctypes.c_int32(Channel);
        Input2 = ctypes.c_int32(Input);
        Offset2 = ctypes.c_double(Offset);
        Kp2 = ctypes.c_double(Kp);
        Ti2 = ctypes.c_double(Ti);
        Td2 = ctypes.c_double(Td);
        self.DLL._SetLockInPID(Channel2, Input2, Offset2, Kp2, Ti2, Td2);
        time.sleep(delay);
    
    ###################################################################
    
    def GetLockinChannel(self, Nr):
        self.DLL._GetLockInChannel.argtype = [ctypes.c_int32];
        self.DLL._GetLockInChannel.restype = ctypes.c_double;
        Nr2 = ctypes.c_int32(Nr);
        value = self.DLL._GetLockInChannel(Nr2);
        time.sleep(delay);
        return value;

    def GetVersion(self):
        self.DLL._GetVersion.argtypes = None;
        self.DLL._GetVersion.restype = ctypes.c_wchar_p;
        version = ctypes.c_wchar_p;
        version = self.DLL._GetVersion();
        time.sleep(delay);
        return version;

    def IsUSBLockin(self):
        self.DLL._IsUSBLockin.argtype = None;
        self.DLL._IsUSBLockin.restype = ctypes.c_int32;
        value = ctypes.c_int32;
        value = self.DLL._IsUSBLockin();
        time.sleep(delay);
        return value;

    def GetLockinStatus(self):
        self.DLL._GetLockInStatus.argtype = None;
        self.DLL._GetLockInStatus.restype = ctypes.c_int32;
        value = ctypes.c_int32;
        value = self.DLL._GetLockInStatus();
        time.sleep(delay);
        return value;
 
