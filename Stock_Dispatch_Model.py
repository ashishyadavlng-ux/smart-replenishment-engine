# =========================
# STOCK DISPATCH MODEL
# =========================

from google.colab import files
import pandas as pd
import numpy as np

# =========================
# UPLOAD FILE
# =========================

uploaded = files.upload()

# uploaded file name auto detect
file_name = list(uploaded.keys())[0]

# read excel
df = pd.read_excel(file_name)

# =========================
# DATA CLEANING
# =========================

# replace dash with 0
df = df.replace('-', 0)

# remove commas
df = df.replace({',':''}, regex=True)

# numeric columns
cols = [
    'Request Qty',
    'Weighted AVG',
    'Hold Month',
    'On_Hand',
    'Depo Stock',
    'Pack Size',
    'GIT'
]

for c in cols:
    df[c] = pd.to_numeric(df[c], errors='coerce').fillna(0)

# =========================
# DEPOT STOCK MONTH
# =========================

df['Depot Stk M'] = (
    df['Depo Stock'] / df['Weighted AVG']
)

df['Depot Stk M'] = df['Depot Stk M'].replace(np.inf, 0)

# =========================
# DISPATCH LOGIC
# =========================

dispatch_list = []

for _, row in df.iterrows():

    req = row['Request Qty']
    avg = row['Weighted AVG']
    hold = row['Hold Month']
    depot_m = row['Depot Stk M']
    git = row['GIT']
    pack = row['Pack Size']

    # max logical stock
    max_allowed = avg * hold

    # Healthy depot
    if depot_m >= 4:

        dispatch = min(req, max_allowed)

    # Medium depot
    elif depot_m > 1:

        dispatch = min(req, max_allowed * 0.8)

    # Low depot but GIT available
    elif git > 0:

        dispatch = min(req, max_allowed * 0.5)

    # Critical shortage
    else:

        dispatch = min(req, max_allowed * 0.3)

    # pack rounding
    if pack > 0 and dispatch > 0:

        dispatch = np.ceil(dispatch / pack) * pack

    # request qty cross check
    dispatch = min(dispatch, req)

    dispatch_list.append(dispatch)

# final dispatch column
df['Final Dispatch'] = dispatch_list

# =========================
# REMOVE EXTRA COLUMNS
# =========================

final_df = df.drop(columns=[
    'Depot Stk M'
])

# =========================
# EXPORT FILE
# =========================

output_file = "Final_Dispatch.xlsx"

final_df.to_excel(output_file, index=False)

# auto download
files.download(output_file)

print("Model Completed Successfully")
