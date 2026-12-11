import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

// ─────────────────────────────────────────────────────────────
// Phase 4 — Data Science
// ─────────────────────────────────────────────────────────────

const TopicModel _p4t1 = TopicModel(
  id: 'p4_t1',
  title: 'NumPy Arrays',
  estimatedMinutes: 20,
  content: '''NumPy (Numerical Python) is the foundation of data science in Python. Its main object is the ndarray — a grid of values that all share the same type, stored in one tight block of memory.

Why not just use a list? NumPy arrays support vectorized operations: you write a * 2 and the whole array is doubled at once, in fast C code, with no for loop.

Key ideas:
• shape — the size of each dimension, e.g. (2, 3) means 2 rows, 3 columns
• dtype — the type of every element, e.g. int64 or float64
• axis — axis=0 works down the rows (per column), axis=1 works across columns (per row)
• Boolean masks — a[a > 5] keeps only the values that pass the test

Samjho aise: install it once with pip install numpy, import it as np, and almost every library in this course (Pandas, Matplotlib, scikit-learn, PyTorch) will speak "NumPy" with you.''',
  analogy: 'A Python list is like a bag of mixed groceries — anything can go in, but you must pick items one by one. A NumPy array is like an egg tray: every slot holds the same thing in a neat grid, so you can process the whole tray in one go.',
  whyImportant: 'Pandas DataFrames, images, audio and machine learning model weights are all NumPy arrays under the hood. Vectorized NumPy code is often 10-100x faster than plain Python loops, which matters when your data has millions of rows.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create arrays, check their shape and dtype, and do vectorized maths without loops.',
      code: r'''# pip install numpy
import numpy as np  # NumPy ko np naam se import karo (standard convention)

# List se array banao (create a 1-D array)
marks = np.array([70, 85, 90, 60])
print(marks.shape)   # (4,) - 1 dimension, 4 elements
print(marks.dtype)   # int64 (Windows par kabhi int32)

# Vectorized maths - poore array par ek saath (no loop needed)
print(marks + 5)     # [75 90 95 65]
print(marks.mean())  # 76.25 - average

# 2-D array: 2 rows, 3 columns
grid = np.arange(6).reshape(2, 3)  # 0..5 ko 2x3 grid mein rakho
print(grid)          # [[0 1 2]
                     #  [3 4 5]]
print(grid.sum(axis=0))  # [3 5 7] - har column ka total
print(grid.sum(axis=1))  # [ 3 12] - har row ka total''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Weekly sales report',
      description: 'A small shop tracks daily sales for 2 branches; NumPy summarises the week instantly.',
      code: r'''import numpy as np  # NumPy import karo

# Rows = branches (Lahore, Karachi), columns = 7 days ki sales (Rs thousands)
sales = np.array([
    [12, 15, 11, 18, 20, 25, 22],  # Lahore branch
    [10, 9, 14, 16, 13, 30, 28],   # Karachi branch
])  # array khatam (end of array)

# Har branch ka weekly total (axis=1 = across the row)
weekly_total = sales.sum(axis=1)
print("Weekly totals:", weekly_total)   # [123 120]

# Har din dono branches ka combined total (axis=0 = down the column)
daily_total = sales.sum(axis=0)
print("Daily totals:", daily_total)     # [22 24 25 34 33 55 50]

# Boolean mask - kaun se din sales 20 se zyada thi?
good_days = sales[sales > 20]
print("Big sales:", good_days)          # [25 22 30 28]

# 10% discount lagao - poore array par ek line mein
print(np.round(sales * 0.9, 1)[0])      # Lahore ki discounted sales''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Expecting + to join arrays like lists',
      wrongCode: r'''import numpy as np
a = np.array([1, 2])
b = np.array([3, 4])
print(a + b)   # expecting [1 2 3 4] but gets [4 6]''',
      correctCode: r'''import numpy as np
a = np.array([1, 2])
b = np.array([3, 4])
print(np.concatenate([a, b]))   # [1 2 3 4]''',
      explanation: 'With NumPy arrays, + means element-wise addition, not joining. Use np.concatenate (or np.append) when you want to glue arrays together.',
    ),
    CommonMistake(
      title: 'Reshaping into an impossible shape',
      wrongCode: r'''import numpy as np
a = np.arange(10)
grid = a.reshape(3, 3)   # ValueError: 10 elements can't fit 3x3''',
      correctCode: r'''import numpy as np
a = np.arange(9)
grid = a.reshape(3, 3)   # 9 elements = 3 x 3, works
print(grid.shape)        # (3, 3)''',
      explanation: 'The total number of elements must stay the same after a reshape. 10 values cannot become a 3x3 (9 slot) grid; check that rows x columns equals a.size.',
    ),
    CommonMistake(
      title: 'Using "and" instead of & in masks',
      wrongCode: r'''import numpy as np
a = np.array([5, 12, 18, 25])
print(a[(a > 10) and (a < 20)])   # ValueError: truth value is ambiguous''',
      correctCode: r'''import numpy as np
a = np.array([5, 12, 18, 25])
print(a[(a > 10) & (a < 20)])     # [12 18]''',
      explanation: 'Python "and" / "or" work on single True/False values, not whole arrays. Use & (and), | (or), ~ (not) and always wrap each condition in brackets.',
    ),
  ],
  summary: [
    'NumPy arrays hold same-type values in a fast, fixed grid.',
    'Check .shape and .dtype first whenever you meet a new array.',
    'Operations are vectorized: a * 2 works on every element, no loop.',
    'axis=0 works down columns, axis=1 works across rows.',
    'Filter with Boolean masks and combine conditions with & and |.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main advantage of a NumPy array over a Python list for numbers?',
      options: [
        'It can store mixed types like text and numbers together',
        'It supports fast vectorized operations on all elements at once',
        'It never uses any memory',
        'It automatically sorts the values',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about what happens when you write a * 2.',
      explanation: 'NumPy runs element-wise maths in optimised C code, so whole-array operations are fast and need no loops. Mixed types are actually a list feature; NumPy arrays prefer a single dtype.',
    ),
    QuizModel(
      question: 'For a 2-D array, what does sum(axis=0) calculate?',
      options: [
        'The total of every row',
        'The total of the whole array as one number',
        'The total of every column',
        'The number of rows',
      ],
      correctAnswerIndex: 2,
      hint: 'axis=0 moves down the rows.',
      explanation: 'axis=0 collapses the rows, so you get one total per column. Row totals come from axis=1, and a single grand total comes from calling sum() with no axis.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import numpy as np
a = np.arange(6).reshape(2, 3)
print(a.shape, a.sum())''',
      options: ['(3, 2) 15', '(2, 3) 15', '(2, 3) 21', '(6,) 15'],
      correctAnswerIndex: 1,
      hint: 'np.arange(6) gives 0 to 5. Add them up.',
      explanation: 'np.arange(6) is [0 1 2 3 4 5], which sums to 15, and reshape(2, 3) gives 2 rows and 3 columns. The shape is (rows, columns), so (3, 2) is the tempting but wrong order.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import numpy as np
a = np.array([1, 2, 3])
print(a * 2)''',
      options: ['[1, 2, 3, 1, 2, 3]', '[2, 4, 6]', 'TypeError', '[2 4 6]'],
      correctAnswerIndex: 3,
      hint: 'NumPy multiplies element by element, and prints arrays without commas.',
      explanation: 'Multiplying an array by 2 doubles each element, and NumPy prints arrays with spaces, not commas: [2 4 6]. Repeating the sequence is what a plain Python list would do with * 2.',
    ),
  ],
);

const TopicModel _p4t2 = TopicModel(
  id: 'p4_t2',
  title: 'Pandas DataFrames',
  estimatedMinutes: 25,
  content: '''Pandas is the most popular Python library for working with tables of data. Its two main objects are:
• Series — a single labelled column of values
• DataFrame — a table of rows and columns, like an Excel sheet in Python

You can build a DataFrame from a dictionary, or load one from a file with pd.read_csv("file.csv"). First look at it with df.head(), df.shape, df.info() and df.columns.

Selecting data:
• df["col"] — one column (a Series)
• df[["a", "b"]] — several columns (a DataFrame)
• df.loc[row_label, "col"] — select by labels
• df.iloc[0, 1] — select by integer positions
• df[df["marks"] > 80] — filter rows with a condition

Yaad rakho: most Pandas methods return a NEW DataFrame. Save the result (df = df.sort_values("marks")) if you want to keep the change.''',
  analogy: 'A DataFrame is like a school register: each row is a student, each column is a detail (name, class, marks). Pandas lets you ask the register questions like "show me everyone above 80 marks" in one line.',
  whyImportant: 'Almost every data science and AI project starts by loading data into a DataFrame to explore, clean and prepare it. Pandas skills are asked in nearly every data analyst and ML engineer interview.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Build a DataFrame from a dictionary, inspect it and select columns and rows.',
      code: r'''# pip install pandas
import pandas as pd  # Pandas ko pd naam se import karo

# Dictionary se DataFrame banao - keys columns ban jati hain
df = pd.DataFrame({
    "name": ["Ali", "Sara", "Omar", "Hina"],  # student names
    "city": ["Lahore", "Karachi", "Lahore", "Multan"],  # cities
    "marks": [78, 92, 65, 88],  # exam marks
})  # DataFrame tayyar (table ready)

print(df.head())        # pehli 5 rows dikhao
print(df.shape)         # (4, 3) - 4 rows, 3 columns
print(df["marks"].mean())  # 80.75 - average marks

# Ek se zyada columns select karo (double brackets)
print(df[["name", "marks"]])

# loc = label se, iloc = position se
print(df.loc[1, "name"])   # Sara
print(df.iloc[0, 2])       # 78''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Online store orders',
      description: 'Filter, add a calculated column and sort orders like a small e-commerce dashboard.',
      code: r'''import pandas as pd  # Pandas import karo

# Orders ka table (normally pd.read_csv se aata hai)
orders = pd.DataFrame({
    "order_id": [101, 102, 103, 104, 105],  # order number
    "product": ["Shirt", "Shoes", "Watch", "Shirt", "Bag"],  # item
    "qty": [2, 1, 1, 3, 2],  # quantity
    "price": [1500, 4500, 8000, 1500, 3000],  # Rs per item
})  # DataFrame tayyar (table ready)

# Naya column: total = qty x price (vectorized, no loop)
orders["total"] = orders["qty"] * orders["price"]

# Sirf woh orders jinka total 4000 se zyada hai
big = orders[orders["total"] > 4000]
print(big[["order_id", "total"]])  # sirf 2 columns dikhao

# Total ke hisaab se sort karo (bara pehle)
top = orders.sort_values("total", ascending=False)
print(top.head(3))  # top 3 orders

# Har product ki total sale
print(orders.groupby("product")["total"].sum())''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Single brackets for multiple columns',
      wrongCode: r'''df["name", "marks"]   # KeyError - looks for ONE column named ("name", "marks")''',
      correctCode: r'''df[["name", "marks"]]   # outer [] = select, inner [] = list of columns''',
      explanation: 'To pick several columns you must pass a list, which means double brackets. Single brackets with a comma are treated as one tuple-shaped column name.',
    ),
    CommonMistake(
      title: 'Forgetting to save the result',
      wrongCode: r'''df.sort_values("marks")
print(df)   # still in the original order!''',
      correctCode: r'''df = df.sort_values("marks")
print(df)   # now sorted''',
      explanation: 'Most Pandas methods return a new DataFrame and leave the original untouched. Assign the result back to a variable to keep the change.',
    ),
    CommonMistake(
      title: 'Using and/or when filtering rows',
      wrongCode:
          r'''df[df["marks"] > 70 and df["city"] == "Lahore"]   # ValueError''',
      correctCode: r'''df[(df["marks"] > 70) & (df["city"] == "Lahore")]''',
      explanation: 'Row filters are Boolean Series, so use & and | instead of and/or. Wrap each condition in brackets because & binds tighter than > and ==.',
    ),
  ],
  summary: [
    'A DataFrame is a table; each column is a Series.',
    'Inspect new data with head(), shape, info() and columns.',
    'Select with df["col"], df[["a", "b"]], loc (labels) and iloc (positions).',
    'Filter rows with conditions joined by & and |.',
    'Save results back: most methods return a new DataFrame.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the difference between df.loc and df.iloc?',
      options: [
        'loc selects by labels, iloc selects by integer positions',
        'loc selects by positions, iloc selects by labels',
        'loc is for rows only, iloc is for columns only',
        'There is no difference; they are aliases',
      ],
      correctAnswerIndex: 0,
      hint: 'The "i" in iloc stands for integer.',
      explanation: 'loc uses row and column labels (like "name"), while iloc uses 0-based integer positions. Both can select rows and columns, so "rows only / columns only" is wrong.',
    ),
    QuizModel(
      question: 'What does df.shape return for a DataFrame?',
      options: [
        'The list of column names',
        'The first 5 rows',
        'The data type of each column',
        'A tuple of (number of rows, number of columns)',
      ],
      correctAnswerIndex: 3,
      hint: 'It is the same idea as a NumPy array shape.',
      explanation: 'shape is a tuple (rows, columns), just like NumPy. Column names come from df.columns and types from df.dtypes.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame({
    "name": ["Ali", "Sara", "Omar"],
    "marks": [80, 95, 70],
})  # DataFrame tayyar (table ready)
print(df.shape)''',
      options: ['(2, 3)', '(3, 2)', '6', '(3,)'],
      correctAnswerIndex: 1,
      hint: 'Count the rows (students) and the columns (keys).',
      explanation: 'There are 3 rows (one per student) and 2 columns (name and marks), so shape is (3, 2). Shape is always rows first, so (2, 3) is the swapped trap.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame({
    "name": ["Ali", "Sara", "Omar"],
    "marks": [80, 95, 70],
})  # DataFrame tayyar (table ready)
print(df[df["marks"] > 75]["name"].tolist())''',
      options: [
        "['Sara']",
        "['Ali', 'Sara', 'Omar']",
        "['Ali', 'Sara']",
        "['Omar']",
      ],
      correctAnswerIndex: 2,
      hint: 'Which marks are strictly greater than 75?',
      explanation: 'Ali (80) and Sara (95) pass the filter, so the name column becomes [\'Ali\', \'Sara\']. Omar has 70, which is below 75, and Ali is included because 80 is also above 75.',
    ),
  ],
);

const TopicModel _p4t3 = TopicModel(
  id: 'p4_t3',
  title: 'Data Cleaning',
  estimatedMinutes: 25,
  content: '''Real-world data is messy: missing values, duplicate rows, wrong types ("1,200" stored as text), extra spaces and inconsistent spelling ("lahore", "Lahore "). Data cleaning means fixing these problems before analysis or model training.

The usual cleaning checklist:
1. Find missing values with df.isna().sum()
2. Drop them (dropna) or fill them (fillna with mean, median or a default)
3. Remove duplicates with drop_duplicates()
4. Fix types with astype() or pd.to_numeric() / pd.to_datetime()
5. Standardise text with .str.strip(), .str.lower(), .str.title()
6. Rename confusing columns with rename()

Bilkul simple hai: always look at the data first (head, info, isna), then fix one problem at a time and check again.''',
  analogy: 'Cleaning data is like washing and cutting vegetables before cooking. Even the best recipe (model) tastes bad if you throw in mud and stones along with the potatoes.',
  whyImportant: 'Data scientists often say 60-80% of their time goes into cleaning. A model trained on dirty data gives wrong answers ("garbage in, garbage out"), and many Pandas errors come from wrong column types or hidden missing values.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Find and handle missing values and duplicate rows.',
      code: r'''import pandas as pd  # Pandas import karo
import numpy as np   # np.nan = missing value

# Messy data - kuch values missing hain, ek row duplicate hai
df = pd.DataFrame({
    "name": ["Ali", "Sara", "Omar", "Ali"],  # Ali do baar
    "age": [25, np.nan, 30, 25],  # Sara ki age missing
    "city": ["Lahore", "Karachi", None, "Lahore"],  # Omar ki city missing
})  # DataFrame tayyar (table ready)

# Har column mein kitni missing values hain
print(df.isna().sum())   # age 1, city 1

# Duplicate rows hatao
df = df.drop_duplicates()
print(len(df))           # 3

# Age ki missing value ko average se bharo
df["age"] = df["age"].fillna(df["age"].mean())
# City ki missing value ko "Unknown" se bharo
df["city"] = df["city"].fillna("Unknown")
print(df)                # ab koi missing value nahi''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Cleaning a property listing export',
      description: 'Fix messy text, numbers stored as strings and inconsistent city names from a scraped property site.',
      code: r'''import pandas as pd  # Pandas import karo

# Scraped data - prices text hain, cities ki spelling alag alag
raw = pd.DataFrame({
    " City ": ["lahore", "Lahore ", "KARACHI", "islamabad"],  # messy names
    "Price": ["1,200,000", "950,000", "2,500,000", "n/a"],  # text prices
    "Rooms": ["3", "2", "4", "3"],  # numbers as strings
})  # DataFrame tayyar (table ready)

# Column names saaf karo: spaces hatao, lowercase karo
raw.columns = raw.columns.str.strip().str.lower()

# City text saaf karo: spaces hatao aur Title Case banao
raw["city"] = raw["city"].str.strip().str.title()

# Commas hatao aur number banao; "n/a" NaN ban jayega
raw["price"] = pd.to_numeric(raw["price"].str.replace(",", ""), errors="coerce")

# Rooms ko integer type mein badlo
raw["rooms"] = raw["rooms"].astype(int)

# Jis row ki price missing ho usay drop karo
clean = raw.dropna(subset=["price"])
print(clean)  # saaf data dikhao
print(clean.dtypes)  # price float64, rooms int64''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Checking for missing values with == None',
      wrongCode:
          r'''print((df["age"] == None).sum())   # always 0, even with NaN''',
      correctCode:
          r'''print(df["age"].isna().sum())   # correctly counts NaN/None''',
      explanation: 'NaN is never equal to anything, not even itself, so == None or == np.nan finds nothing. Always use isna() / notna().',
    ),
    CommonMistake(
      title: 'Expecting fillna to change df in place',
      wrongCode: r'''df["age"].fillna(0)
print(df["age"].isna().sum())   # still not 0''',
      correctCode: r'''df["age"] = df["age"].fillna(0)
print(df["age"].isna().sum())   # 0''',
      explanation: 'fillna returns a new Series. Assign it back to the column; avoid inplace=True on a single column because newer Pandas versions warn that it may not update the original DataFrame.',
    ),
    CommonMistake(
      title: 'Converting text with commas using astype',
      wrongCode:
          r'''df["price"] = df["price"].astype(int)   # ValueError: "1,200"''',
      correctCode: r'''df["price"] = pd.to_numeric(
    df["price"].str.replace(",", ""), errors="coerce"
)''',
      explanation: 'astype(int) fails on text like "1,200" or "n/a". Remove the commas first, then use pd.to_numeric with errors="coerce" so bad values become NaN that you can handle.',
    ),
  ],
  summary: [
    'Always inspect first: head(), info(), isna().sum().',
    'Handle missing values with dropna() or fillna().',
    'Remove repeated rows with drop_duplicates().',
    'Fix types with astype(), pd.to_numeric() and pd.to_datetime().',
    'Clean text with .str.strip(), .str.lower() and .str.title().',
  ],
  quiz: [
    QuizModel(
      question: 'Why is data cleaning done before training a model?',
      options: [
        'Because models train faster on bigger files',
        'Because messy data (missing values, wrong types, duplicates) leads to wrong results',
        'Because Pandas cannot open files that are not clean',
        'Because cleaning adds more rows to the dataset',
      ],
      correctAnswerIndex: 1,
      hint: 'Remember "garbage in, garbage out".',
      explanation: 'A model learns from whatever you give it, so missing values, duplicates and wrong types produce misleading results. Pandas can open messy files fine; the problem is the quality of the analysis afterwards.',
    ),
    QuizModel(
      question: 'What does pd.to_numeric(s, errors="coerce") do with a value like "n/a"?',
      options: [
        'Raises a ValueError and stops',
        'Keeps it as the text "n/a"',
        'Converts it to 0',
        'Converts it to NaN (missing)',
      ],
      correctAnswerIndex: 3,
      hint: 'Coerce means "force it, and mark failures".',
      explanation: 'With errors="coerce", any value that cannot be converted becomes NaN, which you can then fill or drop. Raising an error is the default behaviour (errors="raise"), not coerce.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame({"city": ["Lahore", "Karachi", "Lahore", "Lahore"]})
print(len(df.drop_duplicates()))''',
      options: ['4', '3', '2', '1'],
      correctAnswerIndex: 2,
      hint: 'How many DIFFERENT rows are there?',
      explanation: 'Only two unique rows exist: Lahore and Karachi, so 2 rows remain. 3 would be the count of Lahore rows, not the number of unique rows.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame({"age": [20, None, 40]})
df["age"] = df["age"].fillna(df["age"].mean())
print(df["age"].tolist())''',
      options: [
        '[20.0, 30.0, 40.0]',
        '[20, 30, 40]',
        '[20.0, 20.0, 40.0]',
        '[20.0, 0.0, 40.0]',
      ],
      correctAnswerIndex: 0,
      hint: 'mean() skips missing values. A column with a missing value is stored as float.',
      explanation: 'The mean of 20 and 40 (ignoring the missing value) is 30.0, and the column is float64 because it held a NaN, so you get [20.0, 30.0, 40.0]. Ints without .0 would only appear if the column were int type.',
    ),
  ],
);

const TopicModel _p4t4 = TopicModel(
  id: 'p4_t4',
  title: 'Data Visualization (Matplotlib)',
  estimatedMinutes: 25,
  content: '''Matplotlib is the classic Python library for making charts. Install it with pip install matplotlib and import the plotting module as plt.

The recommended style is the object-oriented one:
1. fig, ax = plt.subplots() — create a figure (the canvas) and axes (the chart area)
2. Draw on the axes: ax.plot(), ax.bar(), ax.hist(), ax.scatter()
3. Label it: ax.set_title(), ax.set_xlabel(), ax.set_ylabel(), ax.legend()
4. Show or save: plt.show() or fig.savefig("chart.png")

Which chart when?
• Line — trends over time (monthly sales)
• Bar — compare categories (sales per city)
• Histogram — distribution of one number (ages)
• Scatter — relationship between two numbers (study hours vs marks)

Yaad rakho: a chart without a title and axis labels is a riddle. Always label your charts.''',
  analogy: 'Raw numbers are like a long WhatsApp voice note — the information is there, but slow to understand. A chart is like a clear photo: one glance and you see the story.',
  whyImportant: 'Charts help you spot trends, outliers and mistakes in data that tables hide. In jobs, you explain your findings to managers and clients with visuals, and plots are also how you check model training curves in AI work.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Draw a labelled line chart and save it as an image.',
      code: r'''# pip install matplotlib
import matplotlib.pyplot as plt  # plotting module ko plt naam do

# Data: mahine aur un ki sales (Rs thousands)
months = ["Jan", "Feb", "Mar", "Apr", "May"]
sales = [120, 135, 150, 145, 170]  # har mahine ki sale

# Figure (canvas) aur axes (chart area) banao
fig, ax = plt.subplots(figsize=(6, 4))

# Line chart draw karo, har point par marker
ax.plot(months, sales, marker="o", label="Sales")

# Title aur labels zaroor lagao
ax.set_title("Monthly Sales")
ax.set_xlabel("Month")  # x-axis label
ax.set_ylabel("Sales (Rs thousands)")  # y-axis label
ax.legend()  # label ko legend mein dikhao

fig.savefig("sales.png")  # image file save karo
plt.show()                # window mein chart dikhao''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Student results dashboard',
      description: 'Two charts side by side: average marks per subject (bar) and study hours vs marks (scatter).',
      code: r'''import matplotlib.pyplot as plt  # Matplotlib import karo
import pandas as pd              # data Pandas mein rakho

# Students ka data inline banao (no download needed)
df = pd.DataFrame({
    "hours": [1, 2, 3, 4, 5, 6, 7],  # roz parhai ke ghante
    "marks": [45, 50, 58, 65, 72, 80, 88],  # exam marks
})  # DataFrame tayyar (table ready)
subjects = ["Math", "English", "Physics"]  # subjects
averages = [72, 81, 66]                    # average marks

# 1 row, 2 charts side by side
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10, 4))

# Bar chart - subjects compare karo
ax1.bar(subjects, averages, color="teal")
ax1.set_title("Average Marks by Subject")  # chart title
ax1.set_ylabel("Marks")  # y-axis label

# Scatter chart - hours aur marks ka rishta dekho
ax2.scatter(df["hours"], df["marks"], color="orange")
ax2.set_title("Study Hours vs Marks")  # chart title
ax2.set_xlabel("Hours per day")  # x-axis label
ax2.set_ylabel("Marks")  # y-axis label

fig.tight_layout()  # charts overlap na hon
plt.show()          # dashboard dikhao''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Calling plt.show() before saving',
      wrongCode: r'''plt.plot([1, 2, 3])
plt.show()
plt.savefig("chart.png")   # saves a blank image!''',
      correctCode: r'''fig, ax = plt.subplots()
ax.plot([1, 2, 3])
fig.savefig("chart.png")   # save first
plt.show()''',
      explanation: 'After plt.show() closes the window, the current figure is cleared, so a later plt.savefig saves an empty image. Save first, or call fig.savefig on the figure object.',
    ),
    CommonMistake(
      title: 'Using plt-style function names on an Axes',
      wrongCode: r'''fig, ax = plt.subplots()
ax.title("Sales")    # TypeError: 'Text' object is not callable
ax.xlabel("Month")   # AttributeError''',
      correctCode: r'''fig, ax = plt.subplots()
ax.set_title("Sales")
ax.set_xlabel("Month")''',
      explanation: 'The plt module uses plt.title() and plt.xlabel(), but Axes objects use set_title() and set_xlabel(). Mixing the two styles is a very common beginner error.',
    ),
    CommonMistake(
      title: 'x and y of different lengths',
      wrongCode: r'''months = ["Jan", "Feb", "Mar"]
sales = [100, 120]
plt.plot(months, sales)   # ValueError: x and y must have same first dimension''',
      correctCode: r'''months = ["Jan", "Feb", "Mar"]
sales = [100, 120, 110]
plt.plot(months, sales)''',
      explanation: 'Every x value needs a matching y value. Check len(x) == len(y) (or clean missing rows) before plotting.',
    ),
  ],
  summary: [
    'Create a chart with fig, ax = plt.subplots(), then draw on ax.',
    'Line for trends, bar for categories, hist for distributions, scatter for relationships.',
    'Always add a title, axis labels and a legend when needed.',
    'Save with fig.savefig() before plt.show().',
  ],
  quiz: [
    QuizModel(
      question: 'Which chart is best to show how one numeric column (like age) is distributed?',
      options: ['Pie chart', 'Histogram', 'Line chart', 'Scatter plot'],
      correctAnswerIndex: 1,
      hint: 'You want to see how many values fall into each range (bin).',
      explanation: 'A histogram groups values into bins and shows how many fall in each, which is exactly a distribution. A scatter plot needs two numeric columns to compare.',
    ),
    QuizModel(
      question: 'In fig, ax = plt.subplots(), what is ax?',
      options: [
        'The image file that gets saved',
        'A list of all the data points',
        'The Axes — the area where the chart is drawn',
        'The colour of the chart',
      ],
      correctAnswerIndex: 2,
      hint: 'fig is the whole canvas; ax is a part of it.',
      explanation: 'fig is the Figure (the full canvas) and ax is an Axes object where you call plot, bar and set_title. The image file only exists after you call fig.savefig().',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import matplotlib.pyplot as plt
fig, axes = plt.subplots(2, 3)
print(axes.shape)''',
      options: ['(3, 2)', '6', '(2, 3)', '(1, 6)'],
      correctAnswerIndex: 2,
      hint: 'subplots(rows, columns) returns a NumPy array of Axes.',
      explanation: 'plt.subplots(2, 3) creates a 2-row, 3-column grid and returns the Axes as a NumPy array with shape (2, 3). It holds 6 Axes, but the shape is a tuple, not the number 6.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import matplotlib.pyplot as plt
fig, ax = plt.subplots()
ax.plot([1, 2, 3], [4, 5, 6])
ax.plot([1, 2, 3], [6, 5, 4])
print(len(ax.lines))''',
      options: ['1', '2', '3', '6'],
      correctAnswerIndex: 1,
      hint: 'Each ax.plot() call adds one line to the Axes.',
      explanation: 'Each call to ax.plot draws one new line, so the Axes holds 2 lines. 3 or 6 would be counting points, not lines.',
    ),
  ],
);

const TopicModel _p4t5 = TopicModel(
  id: 'p4_t5',
  title: 'Exploratory Data Analysis',
  estimatedMinutes: 30,
  content: '''Exploratory Data Analysis (EDA) is the detective work you do before building any model: you ask questions of the data and let numbers and charts answer.

A simple EDA routine:
1. Overview — df.shape, df.info(), df.head()
2. Summary statistics — df.describe() gives count, mean, std, min, quartiles and max
3. Categories — df["col"].value_counts() shows how often each category appears
4. Groups — df.groupby("col")["num"].mean() compares groups
5. Relationships — df.corr(numeric_only=True) shows how numeric columns move together (-1 to +1)
6. Visualise — histograms, bar charts and scatter plots

Samjho aise: EDA tells you what the data is saying, what is missing or strange (outliers), and which columns might be useful features for a model. Write down every finding as you go.''',
  analogy: 'EDA is like a doctor\'s check-up before treatment: temperature, blood pressure and a few tests first. Only after understanding the patient does the doctor decide the treatment (model).',
  whyImportant: 'Skipping EDA is how people train models on broken data or miss the real story. Good EDA finds outliers, imbalanced classes and strong features early, and the insights themselves (e.g. "weekend sales are 40% higher") are often what a business actually wants.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Summary statistics, category counts and group averages on a small inline dataset.',
      code: r'''import pandas as pd  # Pandas import karo

# Employees ka chhota dataset inline banao
df = pd.DataFrame({
    "dept": ["IT", "HR", "IT", "Sales", "Sales", "IT"],  # department
    "experience": [2, 5, 7, 1, 3, 10],  # saal ka tajurba
    "salary": [90, 70, 150, 50, 65, 220],  # Rs thousands per month
})  # DataFrame tayyar (table ready)

# Numeric columns ka summary (mean, min, max, quartiles)
print(df.describe())

# Har department mein kitne log hain
print(df["dept"].value_counts())   # IT 3, Sales 2, HR 1

# Department wise average salary
print(df.groupby("dept")["salary"].mean())

# Experience aur salary ka correlation (+1 ke qareeb = strong)
print(df["experience"].corr(df["salary"]))''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Restaurant tips analysis',
      description: 'Explore the classic "tips" dataset (loaded from the public seaborn-data repo) to find who tips more.',
      code: r'''import pandas as pd              # data load karne ke liye
import matplotlib.pyplot as plt  # charts ke liye

# Public CSV (internet chahiye) - 244 restaurant bills
url = "https://raw.githubusercontent.com/mwaskom/seaborn-data/master/tips.csv"
tips = pd.read_csv(url)  # URL se seedha CSV parho

# Overview - kitni rows/columns aur kaun se types
print(tips.shape)        # (244, 7)
tips.info()              # columns aur dtypes dikhao

# Naya column: tip kitne percent hai bill ka
tips["tip_pct"] = tips["tip"] / tips["total_bill"] * 100

# Kis din zyada customers aate hain
print(tips["day"].value_counts())

# Smokers vs non-smokers - average tip %
print(tips.groupby("smoker")["tip_pct"].mean().round(1))

# Bill aur tip ka rishta scatter plot se dekho
fig, ax = plt.subplots()
ax.scatter(tips["total_bill"], tips["tip"], alpha=0.6)  # thore transparent dots
ax.set_title("Total Bill vs Tip")  # chart title
ax.set_xlabel("Total bill ($)")  # x-axis label
ax.set_ylabel("Tip ($)")  # y-axis label
plt.show()  # chart dikhao''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Calling corr() on a DataFrame with text columns',
      wrongCode: r'''print(df.corr())   # ValueError in pandas 2.x: could not convert "IT" to float''',
      correctCode:
          r'''print(df.corr(numeric_only=True))   # only numeric columns''',
      explanation: 'Since Pandas 2.0, corr() no longer silently drops text columns. Pass numeric_only=True or select the numeric columns first.',
    ),
    CommonMistake(
      title: 'Trusting the mean when there are outliers',
      wrongCode: r'''salaries = pd.Series([50, 55, 60, 52, 2000])
print(salaries.mean())   # 443.4 - looks like everyone earns a lot''',
      correctCode: r'''salaries = pd.Series([50, 55, 60, 52, 2000])
print(salaries.median())   # 55.0 - the typical salary
print(salaries.describe()) # also check min/max/quartiles''',
      explanation: 'One extreme value drags the mean far away from the typical value. Look at the median and the min/max from describe() to spot outliers.',
    ),
    CommonMistake(
      title: 'Treating correlation as causation',
      wrongCode: r'''# corr between ice_cream_sales and drownings = 0.9
# "Ice cream causes drowning!"   # wrong conclusion''',
      correctCode: r'''# corr = 0.9 means they move together
# Hidden cause: hot weather increases BOTH
# Conclusion: related, not proof of cause''',
      explanation: 'A high correlation only says two columns rise and fall together. A third factor may drive both, so present correlations as relationships, not causes.',
    ),
  ],
  summary: [
    'EDA = understand the data before modelling it.',
    'Start with shape, info(), head() and describe().',
    'Use value_counts() for categories and groupby() to compare groups.',
    'corr(numeric_only=True) shows relationships; correlation is not causation.',
    'Watch for outliers: compare mean with median.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main goal of Exploratory Data Analysis?',
      options: [
        'To deploy the model to production',
        'To make the dataset larger',
        'To understand the data — patterns, problems and relationships — before modelling',
        'To delete all columns with text',
      ],
      correctAnswerIndex: 2,
      hint: 'The word "exploratory" is a clue.',
      explanation: 'EDA is about exploring and understanding the data: distributions, missing values, outliers and relationships. Deployment comes much later, after modelling.',
    ),
    QuizModel(
      question: 'A correlation of -0.85 between two columns means:',
      options: [
        'As one increases, the other tends to decrease strongly',
        'There is no relationship at all',
        'One column causes the other to decrease',
        'Both columns increase together strongly',
      ],
      correctAnswerIndex: 0,
      hint: 'Look at the sign and how close it is to -1.',
      explanation: 'A value near -1 means a strong negative relationship: when one goes up, the other usually goes down. It does not prove that one causes the other.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
s = pd.Series(["Lahore", "Karachi", "Lahore", "Islamabad", "Lahore"])
print(s.value_counts().iloc[0])''',
      options: ['1', '5', 'Lahore', '3'],
      correctAnswerIndex: 3,
      hint: 'value_counts() sorts from most to least frequent; iloc[0] takes the first count.',
      explanation: 'value_counts() returns counts sorted in descending order, so the first value is the count of Lahore, which is 3. The label "Lahore" would come from .index[0], not .iloc[0].',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame({
    "dept": ["IT", "HR", "IT"],
    "salary": [100, 60, 80],
})  # DataFrame tayyar (table ready)
print(df.groupby("dept")["salary"].mean()["IT"])''',
      options: ['180', '90.0', '80.0', '60.0'],
      correctAnswerIndex: 1,
      hint: 'Average the two IT salaries.',
      explanation: 'The IT rows have salaries 100 and 80, so the mean is 90.0 (mean always returns a float). 180 is the sum, which you would get with .sum() instead.',
    ),
  ],
);

const TopicModel _p4t6 = TopicModel(
  id: 'p4_t6',
  title: 'Working with Real Datasets (Kaggle)',
  estimatedMinutes: 25,
  content: '''Kaggle (kaggle.com) is a free platform with thousands of public datasets, notebooks and competitions. It is the best place to practise on real, messy data and to build portfolio projects.

Two ways to get data:
• Website — open a dataset page and click Download (you get a zip/CSV)
• Kaggle API/CLI — pip install kaggle, create an API token in your Kaggle account settings, then run kaggle datasets download -d owner/dataset-name --unzip

The token is usually saved as kaggle.json in a .kaggle folder in your home directory (or set as environment variables). It is a secret — never share it or push it to GitHub.

No Kaggle account yet? Many classic datasets (titanic, tips, iris, penguins) are available as public CSVs in the seaborn-data GitHub repo, and pd.read_csv can read them directly from a URL.

Yaad rakho: with a new dataset, first read its description (what each column means, the licence), then run your EDA routine: shape, info, isna, describe.''',
  analogy: 'Practising on toy data is like learning to drive in an empty parking lot. Kaggle datasets are the real Lahore traffic: messier and scarier, but that is where you actually become a driver.',
  whyImportant: 'Employers want to see that you can handle real data, not just textbook examples. A few well-documented Kaggle projects on GitHub (clean, analyse, visualise, explain) are one of the strongest portfolio pieces for a beginner data scientist.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Download a dataset with the Kaggle CLI (run these in a terminal, not in Python).',
      code: r'''# Kaggle CLI install karo
pip install kaggle

# Kaggle.com > Settings > API > "Create New Token" se kaggle.json milega
# Linux/Mac: file ko ~/.kaggle/ mein rakho aur sirf apne liye readable banao
mkdir -p ~/.kaggle
mv ~/Downloads/kaggle.json ~/.kaggle/   # token file move karo
chmod 600 ~/.kaggle/kaggle.json          # sirf aap parh sakein (private)
# Windows: file ko C:\Users\<YourName>\.kaggle\kaggle.json par rakho

# Datasets search karo (keyword se)
kaggle datasets list -s "iris"

# Dataset download karo aur zip khud extract ho jaye (--unzip)
kaggle datasets download -d uciml/iris -p data --unzip

# Download hui files dekho
ls data''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Titanic first look',
      description: 'Load the Titanic data (Kaggle file if present, else the public seaborn-data CSV) and do a quick health check.',
      code: r'''import os            # file check karne ke liye
import pandas as pd  # data load karne ke liye

# Kaggle se download ki hui file ho to woh use karo, warna public URL
local_path = "data/titanic.csv"
url = "https://raw.githubusercontent.com/mwaskom/seaborn-data/master/titanic.csv"  # fallback
source = local_path if os.path.exists(local_path) else url  # file hai to local
df = pd.read_csv(source)  # CSV load karo

# Health check - size, columns, missing values
print(df.shape)                    # rows, columns
print(df.columns.tolist())         # column names
print(df.isna().sum().sort_values(ascending=False).head())  # sab se zyada missing

# Survival rate - overall aur gender wise (survived 0/1 hai, mean = rate)
print(round(df["survived"].mean() * 100, 1), "% survived")
print(df.groupby("sex")["survived"].mean().round(2))  # gender wise rate

# Clean copy save karo taake baad mein dobara use ho
df.dropna(subset=["age"]).to_csv("titanic_clean.csv", index=False)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Committing kaggle.json to GitHub',
      wrongCode: r'''git add .
git commit -m "project"   # kaggle.json is inside the project folder!
git push''',
      correctCode: r'''# keep kaggle.json in ~/.kaggle/ (outside the project)
# and ignore data/secrets in .gitignore:
echo "kaggle.json" >> .gitignore
echo "data/" >> .gitignore''',
      explanation: 'kaggle.json contains your API key. Anyone who finds it in a public repo can use your account. Keep it in the home .kaggle folder and add secrets and large data files to .gitignore.',
    ),
    CommonMistake(
      title: 'Wrong dataset slug in the download command',
      wrongCode: r'''kaggle datasets download -d iris   # 404 - slug needs owner/name''',
      correctCode: r'''kaggle datasets download -d uciml/iris --unzip''',
      explanation: 'A dataset is identified by owner/dataset-name, exactly as shown in its URL (kaggle.com/datasets/uciml/iris). A bare name is not enough.',
    ),
    CommonMistake(
      title: 'Reading a CSV with the wrong encoding',
      wrongCode: r'''df = pd.read_csv("sales.csv")
# UnicodeDecodeError: 'utf-8' codec can't decode byte 0xe9''',
      correctCode: r'''df = pd.read_csv("sales.csv", encoding="latin-1")
# or try encoding="cp1252" for files saved by Excel on Windows''',
      explanation: 'Many real files are not saved in UTF-8. When you see UnicodeDecodeError, pass an encoding such as latin-1 or cp1252.',
    ),
  ],
  summary: [
    'Kaggle offers free real-world datasets for practice and portfolio projects.',
    'CLI: pip install kaggle, add your API token, then kaggle datasets download -d owner/name --unzip.',
    'Your API token is a secret: never commit kaggle.json.',
    'pd.read_csv can read public CSV URLs directly (e.g. seaborn-data).',
    'Always read the dataset description, then run shape, info, isna and describe.',
  ],
  quiz: [
    QuizModel(
      question:
          'In "kaggle datasets download -d uciml/iris", what is "uciml/iris"?',
      options: [
        'The folder where files will be saved',
        'The dataset slug: owner name / dataset name',
        'Your Kaggle username and password',
        'The file format to download',
      ],
      correctAnswerIndex: 1,
      hint: 'Compare it with the dataset page URL on kaggle.com.',
      explanation: 'The -d argument takes the dataset slug in the form owner/dataset-name, the same as in its URL. The download folder is set with -p, and credentials come from kaggle.json, never from the command.',
    ),
    QuizModel(
      question: 'What is the safest place to keep your kaggle.json API token?',
      options: [
        'In the project folder, committed to GitHub so it is backed up',
        'Pasted at the top of your notebook',
        'In the .kaggle folder in your home directory, never committed to Git',
        'In the README so teammates can use it',
      ],
      correctAnswerIndex: 2,
      hint: 'Treat it like a password.',
      explanation: 'The token is a secret key, so it belongs in ~/.kaggle (or environment variables), outside any repo. Committing it or pasting it in a notebook can leak it publicly.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import io
import pandas as pd
csv_text = "name,score\nAli,80\nSara,\nOmar,70"
df = pd.read_csv(io.StringIO(csv_text))
print(df.shape, df["score"].isna().sum())''',
      options: ['(4, 2) 1', '(3, 2) 0', '(3, 2) 1', '(3, 1) 1'],
      correctAnswerIndex: 2,
      hint: 'The first line is the header, not a data row. Sara has an empty score.',
      explanation: 'The header line becomes column names, leaving 3 data rows and 2 columns. Sara\'s empty score is read as NaN, so isna().sum() is 1; (4, 2) wrongly counts the header as a row.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import pandas as pd
df = pd.DataFrame(columns=[" Name", "Total Score ", "CITY"])
df.columns = df.columns.str.strip().str.lower().str.replace(" ", "_")
print(list(df.columns))''',
      options: [
        "['_name', 'total_score_', 'city']",
        "['name', 'total score', 'city']",
        "['Name', 'Total_Score', 'CITY']",
        "['name', 'total_score', 'city']",
      ],
      correctAnswerIndex: 3,
      hint: 'strip() runs first, before spaces are replaced.',
      explanation: 'strip() removes the outer spaces, lower() lowercases, and replace turns the inner space into an underscore, giving [\'name\', \'total_score\', \'city\']. The leading/trailing underscores would only appear if replace ran before strip.',
    ),
  ],
);

const PhaseModel phase4 = PhaseModel(
  id: 4,
  title: 'Data Science',
  description: 'Analyse, clean and visualise data with NumPy, Pandas and Matplotlib on real datasets.',
  icon: Icons.insights_rounded,
  topics: [_p4t1, _p4t2, _p4t3, _p4t4, _p4t5, _p4t6],
);
