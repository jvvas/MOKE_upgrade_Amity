// (C) Copyright 04/2022 
//
// Anfatec Instruments AG 
// Melanchthonstr. 28 
// 08606 Oelsnitz/i.V.
// Germany
// https://www.anfatec.de/
//
// Feel free to use it.

FilePath =get_absolute_file_path("DLLFunctions.sci");
DLL_Name = 'LockinSciLab.dll'

// unlink previous linked *.dll(s) 
lst = link("show");
while (size(lst,1)>0) 
    ulink(lst(1));
    lst = link("show");
end

list_functions = ['SetLockInFreq','SetLockInAmpl','SetLockInPhase', 'SetLockInHarm','SetLockInPllOn','SetLockInTimeConst','SetLockInRollOff', 'GetLockInChannel', 'GetLockInStatus', 'SetLockInHardGain','SetLockInCoupling','IsUSBLockin', 'SetLockInTimeBase', 'SetUsedDevice', 'FillDataArrays', 'SetLockInSync', 'SetLockInAUX', 'SetLockInPID', 'GetVersion'];

//link all functions, DLL einbinden
link(FilePath+'\'+DLL_Name, list_functions);

// ~~~~~~~~~~~~~~  DLL Functions  ~~~~~~~~~~~~~~~

//set frequency
function[]=SetFrequency(Freq)
    Freq=call('SetLockInFreq' ,Freq, 1, 'd', 'out', [1,1],1,'d');
    sleep(30)
endfunction

//set Amplitude
function[]=SetAmplitude(Ampl)
    Ampl=call('SetLockInAmpl', Ampl, 1, 'd', 'out', [1,1],1,'d');
    sleep(30)
endfunction

//set Phase
function[]=SetPhase(Phi)
    Phi=call('SetLockInPhase', Phi, 1, 'd', 'out', [1,1],1,'d');
    sleep(30)
endfunction

//set Harmonic
function[]=SetHarmonic(Harm)
    Harm=call('SetLockInHarm', Harm, 1, 'i', 'out', [1,1],1,'i');
    sleep(30)
endfunction

//set PLL   0 off, 1 high ref., 2 low ref.
function[]=SetPLLOn(PLL_state)
    PLL_state=call('SetLockInPllOn', PLL_state, 1, 'i', 'out', [1,1],1,'i');
    sleep(30)
endfunction

//set Time constant Tau
function[Tau_in_ms]=SetTimeConstant(Index)
    Tau = [0.00001, 0.00002, 0.00005, 0.0001, 0.0002, 0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5]  //in s
    //in ms umrechnen
    Tau_in_ms = Tau(Index+1)*1000       //geht in scilab bei 1 los  
    Index=call('SetLockInTimeConst', Index, 1, 'i', 'out', [1,1],1,'i');
    sleep(Tau_in_ms)
endfunction

//set RollOff   0 = 6 dB, 1 = 12 dB, 2 = 24 dB
function[]=SetRollOff(Slope)
    Slope=call('SetLockInHarm', Slope, 1, 'i', 'out', [1,1],1,'i');
    sleep(30)
endfunction

//Get Lockin Channel
//0 = X, 1 = Y, 2 = R, 3 = Phi, 4 = In
function[Value]=GetLockinChannel(Channel)
    Value=call('GetLockInChannel', Channel, 1, 'i', 'out', [1,1],2,'d');
    sleep(30)
endfunction

//Get Lockin Status (Overload)
function[Status]=GetLockinStatus()
    Status=call('GetLockInStatus','out',[1,1],1,'i');
    sleep(30)
    printf('Status = 0x%x\n', Status)
endfunction

//Set Lockin Gain (Dynamic)
//1 = high, 10 = normal, 100 = low
function[]=SetLockinGain(Gain)
    Gain=call('SetLockInHardGain', Gain, 1, 'i', 'out', [1,1],1,'i');
    sleep(30)
endfunction

//Set Lockin Coupling
//dc = 0, ac = 1
function[]=SetACCoupling(State)
    State=call('SetLockInCoupling', State, 1, 'i', 'out', [1,1],1,'i');
    sleep(30)
endfunction

//Is USB Lockin ? --> returns 1
function[State]=IsUSBLockin()
    State=call('IsUSBLockIn','out', [1,1],1,'i');
    sleep(30)
endfunction

//set TimeBase
function[]=SetTimeBase(TimeBase)
    TimeBase=call('SetLockInTimeBase', TimeBase, 1, 'd', 'out', [1,1],1,'d');
    sleep(30)
endfunction

//set Device
//get device ID from Lockin.exe
function[]=SetUsedDevice(DevID, DLLName)
    OK=call('SetUsedDevice',DevID,1,'c','out',[1,1],2,'i');
    sleep(30)
endfunction

//fill Data Arrays 'FillDataArrays'
function[len,x,y,r,phi]=FillDataArrays()
    [len,x,y,r,phi]=call('FillDataArrays','out',[1,1],1,'i', [1024,1],2,'d' ,[1024,1],3,'d'  ,[1024,1],4,'d',[1024,1],5,'d' );
endfunction

//set Lockin Sync 'SetLockInSync'
function[]=SetLockinSync(Sync)
    Sync=call('SetLockInSync', Sync, 1, 'i', 'out')
endfunction

//set Lockin AUX 'SetLockInAUX'
function[]=SetLockinAUX(Channel, Input, MaxRange)
    call('SetLockInAUX',Channel,1,'i', Input,2,'i',MaxRange,3,'d','out')
    sleep(30)
endfunction

//set Lockin PID 'SetLockInPID'
function []=SetLockinPID(Channel, Input, Offset, Kp, Ti, Td)
    call('SetLockInPID', Channel, 1, 'i',Input, 2, 'i',Offset, 3, 'i', Kp, 4, 'd',Ti, 5, 'd',Td, 6, 'd', 'out')
endfunction

//Get Version
function[Version]=GetVersion()
    Version=call('GetVersion','out',[1,100],1,'c');
    sleep(30)
endfunction




