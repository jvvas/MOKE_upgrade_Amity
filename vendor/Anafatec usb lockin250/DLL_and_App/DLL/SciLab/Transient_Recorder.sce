// (C) Copyright 04/2022 
//
// Anfatec Instruments AG 
// Melanchthonstr. 28 
// 08606 Oelsnitz/i.V.
// Germany
// https://www.anfatec.de/
//
// Feel free to use it.

clear
clf()

FilePath=get_absolute_file_path('Transient_Recorder.sce')
exec(FilePath+'DLLFunctions.sci', -1)

SetFrequency(1)
SetAmplitude(2)
SetPhase(0)
SetHarmonic(1)
// time constant (USB Lockin):
// PCI begins index 4!
// 0 = 10 µs     1 = 20 µs   2 = 50 µs    3 = 0.1 ms   4 = 0.2 ms
// 5 = 0.5 ms    6 = 1 ms    7 = 2 ms     8 = 5 ms     9 = 10 ms
// 10 = 20 ms    11 = 50 ms  12 = 100 ms  13 = 200 ms  14 = 500 ms
// 15 = 1 s      16 = 2 s    17 = 5 s  
Tau = SetTimeConstant(9)  // in ms
Tau = Tau / 1000          // in s

steps = 300
In = zeros(steps,1)     //array 
t = zeros(steps,1)

t(1) = 0
for i=2:steps
    t(i) = t(i-1) + Tau
    In(i) = GetLockinChannel(4)     //Channel In
    sleep(10)              
end
 
xlabel('time [s]')
ylabel('In [mV]')
plot2d(t,In)

