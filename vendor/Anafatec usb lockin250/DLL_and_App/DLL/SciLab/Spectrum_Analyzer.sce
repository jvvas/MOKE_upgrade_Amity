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

FilePath=get_absolute_file_path('Spectrum_Analyzer.sce')
exec(FilePath+'DLLFunctions.sci', -1)

SetAmplitude(0)
// time constant (USB Lockin):
// PCI begins index 4!
// 0 = 10 µs     1 = 20 µs   2 = 50 µs    3 = 0.1 ms   4 = 0.2 ms
// 5 = 0.5 ms    6 = 1 ms    7 = 2 ms     8 = 5 ms     9 = 10 ms
// 10 = 20 ms    11 = 50 ms  12 = 100 ms  13 = 200 ms  14 = 500 ms
// 15 = 1 s      16 = 2 s    17 = 5 s  
Tau = SetTimeConstant(9)  // in ms

steps = 300 
R = zeros(steps,1)     //array 

//or use logspace
f = zeros(steps,1)
freq_start = 99000
freq_stop = 101000
f(1) = freq_start
df = (freq_stop/freq_start)**(1/(steps-1))

//f = logspace(3,5,steps)

//log. sweep
for i=2:steps
    f(i) = f(i-1)*df        //or use logspace
    SetFrequency(f(i))
    printf('%f\n',f(i));
    sleep(Tau)
    R(i) = GetLockinChannel(2)       //Channel R
end

xlabel('frequency [Hz]')
ylabel('R [mV]')
plot2d(f,R)
