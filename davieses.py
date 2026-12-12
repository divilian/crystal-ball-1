import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import scipy.stats
import io

my_first_data_frame = pd.read_csv(io.StringIO('''
person,age,gender,height,instrument
Dad,56,M,73,piano
Mom,55,F,66,flute
Lizzy,25,F,63,guitar
TJ,23,M,71,trombone
Marina,21,F,72,euphonium
''')).set_index('person')

print(my_first_data_frame)
