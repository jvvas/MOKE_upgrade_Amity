// (C) Copyright 04/2022 
//
// Anfatec Instruments AG 
// Melanchthonstr. 28 
// 08606 Oelsnitz/i.V.
// Germany
// https://www.anfatec.de/
//
// Feel free to use it.

// Main test 

//Watch out: The library functions are case sensitive!
//example of calling a function:
//call(DLL function, input variable1, argument no.1, type specification1 ('i'..integer) ,input variable2, argument no.2, type specification2 ('i'..integer), ..., 'out', [1,1], output argument no.1, type specification1));
//'out' is needed before first output argument
//the size of the output arguments needs to be written in the form of a matrix , e.g.[,1]
//all input and output arguments in Scilab are treated as pointers
//e.g. TimeConstGet=call('SetLockInTimeConst' , TimeConstSet,1,'i','out',[1,1],1,'i');

clear;

// unlink previous linked *.dll(s) 
lst = link("show");
while (size(lst,1)>0) 
    ulink(lst(1));
    lst = link("show");
end


//specify path to DLL:
//path ='C:\user\Falk\USBLockin\DLL\\DLLSourceXE7\Win32';
path =get_absolute_file_path("Main_test.sce");
list_functions = ['SetLockInFreq','SetLockInAmpl','SetLockInPhase', 'SetLockInHarm','SetLockInPllOn','SetLockInTimeConst','SetLockInRollOff', 'GetLockInChannel', 'GetLockInStatus', 'SetLockInHardGain','SetLockInCoupling','IsUSBLockin', 'SetLockInTimeBase', 'SetUsedDevice', 'FillDataArrays', 'SetLockInSync', 'SetLockInAUX', 'SetLockInPID', 'GetVersion'];

//link all functions   \LockinSciLab.dll'
link(path+'\LockinSciLab.dll', list_functions);

text= call('GetVersion','out',[1,100],1,'c');
disp(text)

Freq=1;
Freq=call('SetLockInFreq' ,Freq, 1, 'd', 'out', [1,1],1,'d');
printf('Freq = %f\n',Freq);

Ampl=0.50;
Ampl=call('SetLockInAmpl' ,Ampl, 1, 'd', 'out', [1,1],1,'d');
printf('Ampl = %f\n', Ampl)

Phase=1.2;
Phase=call('SetLockInPhase' ,Phase,1,'d','out',[1,1],1,'d');
printf('Phase = %f\n', Phase)

Harmonic=1;
Harmonic=call('SetLockInHarm' , Harmonic,1,'i', 'out', [1,1],1,'i');
printf('Harmonic = %d\n', Harmonic)

Pll=0  // Pll = 0/1/2 Off/On Ref=high/ On Ref=low
// Lia24  just 0 or 1
Pll=call('SetLockInPllOn' , Pll,1,'i', 'out', [1,1],1,'i');
printf('Pll = %d\n', Pll)

//PCI: time 4=0.2 ms, 5=0.5 ms, 6=1 ms, 7 = 2 ms, 8=5 ms, 9 = 10 ms
TimeConst=8;
TimeConst=call('SetLockInTimeConst' , TimeConst,1,'i','out',[1,1],1,'i');
printf('TimeConst = %d\n', TimeConst)

//% 0->6db 1->12db 2->24db/oct
RollOff=2;
RollOff=call('SetLockInRollOff' , RollOff,1,'i','out',[1,1],1,'i');
printf('RollOff = %d\n', RollOff)

// set input gain 1,2 or 3    // or // 1, 10 or 100
HardGain=1;
HardGain=call('SetLockInHardGain' , HardGain,1,'i', 'out', [1,1],1,'i');
printf('HardGain = %d\n', HardGain)

//ac coupling=1 , dc coupling=0
AC=0;
AC=call('SetLockInCoupling',AC,1,'i','out',[1,1],1,'i');
printf('Input couple = %d\n', AC)

// Channel 0=x 1=y 2=R 3=Phi 4=in
InChannel=2 // R
Val=call('GetLockInChannel',InChannel,1,'i','out',[1,1],2,'d');
printf('Val = %f\n', Val)

// 0x10000=USBlockin 2=overload
// was there ones a overload since last call?
Status=call('GetLockInStatus','out',[1,1],1,'i');
printf('Status = 0x%x\n', Status)

// Just PCIe=LIA50 and USBLockin
//SyncFilter = 0 // number of periods 0=off 1..255
//SyncFilter=call('SetLockInSync',SyncFilter,1,'i','out',[1,1],1,'i');
//printf('SyncFilter = %d\n', SyncFilter)

//multiple Lockins 
// copy ID from lockin.exe
DevName='\\?\usb#vid_2697&pid_2000#6&2daf4f83&0&3#{172a36cd-2218-437b-94a9-ea69328af3c8}'
OK=call('SetUsedDevice',DevName,1,'c','out',[1,1],2,'i');
//OK=1 is succ
printf('Started with Status = %d\n', OK)

