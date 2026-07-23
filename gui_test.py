from tkinter import *
from tkinter import ttk

root = Tk()

root.title("MOKE Automation System")

root.geometry("1300x750")

# =====================================================
# SAMPLE INFORMATION
# =====================================================

sample_frame = LabelFrame(root,
                          text="Sample Information",
                          font=("Arial", 11, "bold"))

sample_frame.place(x=10,
                   y=10,
                   width=290,
                   height=180)

Label(sample_frame,
      text="Sample Name").grid(row=0,
                               column=0,
                               padx=5,
                               pady=5,
                               sticky="w")

sample_name = Entry(sample_frame, width=22)
sample_name.grid(row=0, column=1)

Label(sample_frame,
      text="Operator").grid(row=1,
                            column=0,
                            padx=5,
                            pady=5,
                            sticky="w")

operator = Entry(sample_frame, width=22)
operator.grid(row=1, column=1)

Label(sample_frame,
      text="Project").grid(row=2,
                           column=0,
                           padx=5,
                           pady=5,
                           sticky="w")

project = Entry(sample_frame, width=22)
project.grid(row=2, column=1)

Label(sample_frame,
      text="Thickness").grid(row=3,
                             column=0,
                             padx=5,
                             pady=5,
                             sticky="w")

thickness = Entry(sample_frame, width=22)
thickness.grid(row=3, column=1)

Label(sample_frame,
      text="Annealing").grid(row=4,
                             column=0,
                             padx=5,
                             pady=5,
                             sticky="w")

annealing = Entry(sample_frame, width=22)
annealing.grid(row=4, column=1)


# =====================================================
# MEASUREMENT PARAMETERS
# =====================================================

parameter_frame = LabelFrame(root,
                             text="Measurement Parameters",
                             font=("Arial",11,"bold"))

parameter_frame.place(x=10,
                      y=200,
                      width=290,
                      height=180)


# Maximum Current
Label(parameter_frame,
      text="Maximum Current (A)").grid(row=0,
                                       column=0,
                                       padx=5,
                                       pady=5,
                                       sticky="w")

current_entry = Entry(parameter_frame,width=15)
current_entry.insert(0,"0.20")
current_entry.grid(row=0,column=1)


# Current Step
Label(parameter_frame,
      text="Current Step (A)").grid(row=1,
                                    column=0,
                                    padx=5,
                                    pady=5,
                                    sticky="w")

step_entry = Entry(parameter_frame,width=15)
step_entry.insert(0,"0.02")
step_entry.grid(row=1,column=1)


# Points
Label(parameter_frame,
      text="Points").grid(row=2,
                          column=0,
                          padx=5,
                          pady=5,
                          sticky="w")

points_entry = Entry(parameter_frame,width=15)
points_entry.insert(0,"21")
points_entry.config(state="readonly")
points_entry.grid(row=2,column=1)


# Loops
Label(parameter_frame,
      text="Loops").grid(row=3,
                         column=0,
                         padx=5,
                         pady=5,
                         sticky="w")

loops_entry = Entry(parameter_frame,width=15)
loops_entry.insert(0,"5")
loops_entry.grid(row=3,column=1)


# Delay
Label(parameter_frame,
      text="Delay (s)").grid(row=4,
                             column=0,
                             padx=5,
                             pady=5,
                             sticky="w")

delay_entry = Entry(parameter_frame,width=15)
delay_entry.insert(0,"2")
delay_entry.grid(row=4,column=1)


# =====================================================
# LOCK-IN SETTINGS
# =====================================================

##lockin_frame = LabelFrame(root,
##                          text="Advanced Lock-In Settings",
##                          font=("Arial",11,"bold"))
##
##lockin_frame.place(x=700,
##                   y=10,
##                   width=570,
##                   height=250)
##
##Label(lockin_frame,text="Reference").grid(row=0,column=0,padx=5,pady=5,sticky="w")
##
##reference = StringVar()
##reference.set("Internal")
##
##OptionMenu(lockin_frame,
##           reference,
##           "Internal",
##           "External").grid(row=0,column=1)
##
##Label(lockin_frame,text="Frequency (Hz)").grid(row=1,column=0,padx=5,pady=5,sticky="w")
##
##frequency = Entry(lockin_frame,width=15)
##frequency.insert(0,"100")
##frequency.grid(row=1,column=1)
##
##Label(lockin_frame,text="Amplitude (V)").grid(row=2,column=0,padx=5,pady=5,sticky="w")
##
##amplitude = Entry(lockin_frame,width=15)
##amplitude.insert(0,"1")
##amplitude.grid(row=2,column=1)
##
##Label(lockin_frame,text="Phase (deg)").grid(row=3,column=0,padx=5,pady=5,sticky="w")
##
##phase = Entry(lockin_frame,width=15)
##phase.insert(0,"0")
##phase.grid(row=3,column=1)
##
##Label(lockin_frame,text="Sensitivity").grid(row=4,column=0,padx=5,pady=5,sticky="w")
##
##sensitivity = Entry(lockin_frame,width=15)
##sensitivity.insert(0,"10")
##sensitivity.grid(row=4,column=1)
##
##Label(lockin_frame,text="Time Constant").grid(row=5,column=0,padx=5,pady=5,sticky="w")
##
##time_constant = Entry(lockin_frame,width=15)
##time_constant.insert(0,"100 ms")
##time_constant.grid(row=5,column=1)
##
##Label(lockin_frame,text="Input Channel").grid(row=6,column=0,padx=5,pady=5,sticky="w")
##
##channel = StringVar()
##channel.set("1")
##
##OptionMenu(lockin_frame,
##           channel,
##           "1","2","3","4","5","6","7","8","9","10","11","12").grid(row=6,column=1)

# =====================================================
# INSTRUMENT STATUS
# =====================================================

status_frame = LabelFrame(root,
                          text="Instrument Status",
                          font=("Arial",11,"bold"))

status_frame.place(x=10,
                   y=390,
                   width=290,
                   height=150)

Label(status_frame,text="Power Supply").grid(row=0,column=0,padx=5,pady=5,sticky="w")
Label(status_frame,text="● Offline",fg="red").grid(row=0,column=1)

Label(status_frame,text="Lock-In").grid(row=1,column=0,padx=5,pady=5,sticky="w")
Label(status_frame,text="● Offline",fg="red").grid(row=1,column=1)

Label(status_frame,text="Relay").grid(row=2,column=0,padx=5,pady=5,sticky="w")
Label(status_frame,text="● Offline",fg="red").grid(row=2,column=1)

Label(status_frame,text="PEM").grid(row=3,column=0,padx=5,pady=5,sticky="w")
Label(status_frame,text="● Offline",fg="red").grid(row=3,column=1)


# =====================================================
# CONTROL PANEL
# =====================================================

control_frame = LabelFrame(root,
                           text="Measurement Control")

control_frame.place(x=310,
                    y=545,
                    width=550,
                    height=90)


#Start

start_button = Button(control_frame,
                      text="Start Measurement",
                      width=18,
                      height=2)

start_button.grid(row=0,
                  column=0,
                  padx=10,
                  pady=10)

#pause

pause_button = Button(control_frame,
                      text="Pause",
                      width=12,
                      height=2)

pause_button.grid(row=0,
                  column=1,
                  padx=10,
                  pady=10)

#Eergence stop

emergency_button = Button(control_frame,
                          text="EMERGENCY STOP",
                          bg="red",
                          fg="white",
                          width=18,
                          height=2)

emergency_button.grid(row=0,
                      column=2,
                      padx=10,
                      pady=10)


#Exit

exit_button = Button(control_frame,
                     text="Exit",
                     width=10,
                     height=2,
                     command=root.destroy)

exit_button.grid(row=0,
                 column=3,
                 padx=10,
                 pady=10)



# =====================================================
# MEASUREMENT LOG
# =====================================================

log_frame = LabelFrame(root,
                       text="Measurement Log")

log_frame.place(x=870,
                y=545,
                width=390,
                height=90)

# Scrollbar
log_scroll = Scrollbar(log_frame)
log_scroll.pack(side=RIGHT,
                fill=Y)

# Log Text Box
log_box = Text(log_frame,
               wrap="word",
               yscrollcommand=log_scroll.set,
               font=("Consolas", 9))

log_box.pack(side=LEFT,
             fill=BOTH,
             expand=True,
             padx=5,
             pady=5)

# Connect scrollbar with text box
log_scroll.config(command=log_box.yview)

# Initial Messages
log_box.insert(END, "=====================================\n")
log_box.insert(END, " MOKE Automation System Started\n")
log_box.insert(END, "=====================================\n")
log_box.insert(END, "Waiting for user...\n")

# Auto-scroll logging function
def write_log(message):
    log_box.insert(END, message + "\n")
    log_box.see(END)
# =====================================================
# PROGRESS
# =====================================================

progress_frame = LabelFrame(root,
                            text="Measurement Progress")

progress_frame.place(x=10,
                     y=545,
                     width=290,
                     height=90)

progress = ttk.Progressbar(progress_frame,
                           orient="horizontal",
                           length=700,
                           mode="determinate")



# Progress bar

progress = ttk.Progressbar(progress_frame,
                           orient="horizontal",
                           length=250,
                           mode="determinate")

progress.pack(pady=10)


# Progress percentage + loop + point information

progress_info = Frame(progress_frame)
progress_info.pack(pady=2)

progress_label = Label(progress_info,
                       text="0 %")
progress_label.pack(side=LEFT,
                    padx=2)

loop_label = Label(progress_info,
                   text="Loop: 0 / 0")
loop_label.pack(side=LEFT,
                padx=5)

point_label = Label(progress_info,
                    text="Point: 0 / 0")
point_label.pack(side=LEFT,
                 padx=5)

time_label = Label(progress_info,
                   text="Time: 00:00")
time_label.pack(side=LEFT,
                padx=10)



# =====================================================
# Loop
# =====================================================

graph_frame = LabelFrame(
    root,
    text="Live MOKE Graph",
    font=("Arial", 11, "bold")
)

graph_frame.place(
    x=310,
    y=10,
    width=950,
    height=530
)

##from matplotlib.figure import Figure
##from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg

root.mainloop()