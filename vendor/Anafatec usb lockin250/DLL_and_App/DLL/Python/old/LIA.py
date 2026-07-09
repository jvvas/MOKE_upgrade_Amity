# Import Module
from tkinter import *
from datetime import datetime

import time
import DLLfunc  # dll functions
import matplotlib
import matplotlib.pyplot as plt

# create root window
root = Tk()

# root window title and dimension
root.title("Akenya Lockin Amplifier Data Collection Application")
# Set geometry(widthxheight)
root.geometry('700x400')

# labels in the first 2 rows
lbl = Label(root, text="Data Collection: ")
lbl.grid(column=1, row=1)
lbl2 = Label(root, text="Filename: ")
lbl2.grid(column=1, row=2)

# Entry Field in the second row to read in filename segment
name = Entry(root, width=20)
name.grid(column=2, row=2)

# Constants in the data collection

# time constant:
# 0 = 10 µs     1 = 20 µs   2 = 50 µs    3 = 0.1 ms   4 = 0.2 ms
# 5 = 0.5 ms    6 = 1 ms    7 = 2 ms     8 = 5 ms     9 = 10 ms
# 10 = 20 ms    11 = 50 ms  12 = 100 ms  13 = 200 ms  14 = 500 ms
# 15 = 1 s      16 = 2 s    17 = 5 s
tau = 11
nr_of_points = 100
freq_static = 10000
data_processing = 0

def plot_data(datafile):
    # Read in file and plot the file
    xx = [] * nr_of_points
    yy = [] * nr_of_points
    file2 = open(datafile, 'r')

    for line in file2:
        var1, var2 = line.split(", ")
        xx.append(float(var1))
        yy.append(float(var2))

    for i in range(0, nr_of_points):
        print(xx[i], ' ', yy[i])

    plt.plot(xx, yy)

    # plt.plot(f_, R_, f_, Phi_)
    #
    # plt.xlabel('frequency [Hz]')
    plt.xlabel('Count')
    plt.ylabel('R [V]')
    # plt.xscale('log')
    # plt.yscale('log')
    plt.show()
    file2.close()

def collect_data():

    # get current date and time
    current_datetime = datetime.now().strftime("%Y-%m-%d %H-%M-%S")
    print("Current date & time : ", current_datetime)

    # convert datetime obj to string
    str_current_datetime = str(current_datetime)

    # create a file object along with extension
    file_name1 = name.get() + "_" + str_current_datetime + ".txt"
    file_name = "Data\\" + file_name1
    file = open(file_name, 'w')
    print("File created : ", file.name)

    mydelay = DLLfunc.SetTimeConstant(tau)[1]
    DLLfunc.SetSlope(2)  # 0 .. 6dB    1 .. 12dB   2 .. 24dB
    DLLfunc.SetHarmonic(1)
    DLLfunc.SetAmplitude(1)  # in V
    DLLfunc.SetInputGain(10)  # high = 1    normal = 10     low = 100
    # DC -> AC switch needs 2s
    DLLfunc.SetLockinCoupling(0)  # 0 dc    1 ac
    time.sleep(10 * mydelay + 2)

    R_ = [] * nr_of_points

    # log sweep frequency
    # curr_freq = freq_start
    DLLfunc.SetFrequency(freq_static)
    for i in range(0, nr_of_points):
        time.sleep(mydelay)

        # Channels: 0 = X     1 = Y     2 = R     3 = Phi
        R = DLLfunc.GetLockinChannel(2)
        R_.append(R)
        print(str(i), ' ', R)
        file.write(str(i))
        file.write(", ")
        file.write(str(R))
        file.write("\n")

    DLLfunc.SetAmplitude(0)  # switch Uac off
    file.close()

    plot_data(file_name)

# function to display user text when button is clicked
def clicked():
    if btn["text"] == "Start":
        btn.configure(text="Collecting...")
        root.update()
        collect_data()
        #btn.configure(text="Start")
        #root.update()
    else:
        btn.configure(text="Start")
        root.update()

# button widget with red color text inside
btn = Button(root, text="Start",
             fg="blue", command=clicked)
# Set Button Grid
btn.grid(column=2, row=1)

# Execute Tkinter
root.mainloop()
