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

FilePath=get_absolute_file_path('Network_Analyzer.sce')
exec(FilePath+'DLLFunctions.sci', -1)

SetFrequency(1)
SetAmplitude(1)
SetPhase(0)
SetHarmonic(1)
// time constant (USB Lockin):
// PCI begins index 4!
// 0 = 10 µs     1 = 20 µs   2 = 50 µs    3 = 0.1 ms   4 = 0.2 ms
// 5 = 0.5 ms    6 = 1 ms    7 = 2 ms     8 = 5 ms     9 = 10 ms
// 10 = 20 ms    11 = 50 ms  12 = 100 ms  13 = 200 ms  14 = 500 ms
// 15 = 1 s      16 = 2 s    17 = 5 s  
Tau = SetTimeConstant(9)  // in ms

steps = 100
R = zeros(steps,1)     //array 
Phi = zeros(steps,1)     //array 
f = logspace(4,5.5,steps)

for i=1:steps
    SetFrequency(f(i))
    printf('%f\n',f(i));
    sleep(Tau)
    R(i) = GetLockinChannel(2)       //Channel R
    Phi(i) = GetLockinChannel(3)     //Channel Phi
end
 
plot(f,R,"b")    //blue
xlabel('frequency [Hz]')
ylabel('R [mV]')
a=gca();
a.log_flags="lln"
b = newaxes();
plot(f,Phi,"r")    //red
ylabel('Phase [°]')
b.y_location = "right"
b.filled = "off"        //transparent
b.axes_visible = ["off","on","off"]
b.log_flags="lnn"
b.axes_bounds = a.axes_bounds

