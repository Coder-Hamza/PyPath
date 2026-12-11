import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

// ---------------------------------------------------------------------------
// Phase 1 — Python Foundations
// ---------------------------------------------------------------------------

const TopicModel _p1t1 = TopicModel(
  id: 'p1_t1',
  title: 'Variables & Data Types',
  estimatedMinutes: 15,
  content: '''A variable is a name that points to a value stored in memory. You create one by assigning a value with = — no type declaration needed.

Python figures out the type automatically:
• int — whole numbers like 42
• float — decimals like 3.14
• str — text in quotes like "hello"
• bool — True or False
• None — a special value meaning "nothing here yet"

You can convert between types with int(), float(), str() and bool(). This is called type casting, and you will use it all the time — for example, input() always gives you a str, even if the user types a number.

Yaad rakho: names are case-sensitive (age and Age are different), can't start with a digit, and should use snake_case like total_price.''',
  analogy: 'A variable is like a labelled box in your room. The label (name) tells you what is inside, and you can swap the contents anytime — today the box "age" holds 20, next year it holds 21.',
  whyImportant: 'Every program stores data — a user\'s name, a price, an API response. Variables are how you hold and reuse that data, and understanding types prevents bugs like adding text to numbers. Later, when you work with AI APIs, every response you get back is stored in variables of these exact types.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Create variables of different types and check them with type().',
      code: r'''# Variable banao - name ek string hai (text)
name = "Ali"
# Age integer hai (whole number)
age = 21
# Height float hai (decimal number)
height = 5.9
# Bool sirf True ya False hota hai
is_student = True
# None ka matlab "abhi kuch nahi"
middle_name = None

# type() batata hai ke value ka type kya hai
print(type(name))        # <class 'str'>
print(type(height))      # <class 'float'>
print(type(middle_name)) # <class 'NoneType'>
# f-string se sab ek line mein print karo
print(f"{name} is {age} years old, student: {is_student}")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Shopping bill',
      description: 'Calculate a bill total with tax, the way a small shop app would, including converting text input to numbers.',
      code: r'''# Item ki price (float) aur quantity (int)
price = 250.0
# Quantity text mein aayi (jaise input() se aati hai)
quantity_text = "3"
# String ko int mein convert karo (type casting)
quantity = int(quantity_text)
# Tax rate 17% (Pakistan GST)
tax_rate = 0.17

# Subtotal = price x quantity
subtotal = price * quantity
# Tax amount calculate karo
tax = subtotal * tax_rate
# Total = subtotal + tax, 2 decimal places tak round
total = round(subtotal + tax, 2)

# Bill print karo
print(f"Subtotal: Rs {subtotal}")   # Rs 750.0
print(f"Tax:      Rs {round(tax, 2)}")  # Rs 127.5
print(f"Total:    Rs {total}")      # Rs 877.5''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Adding a number to a string',
      wrongCode: r'''age = 21
print("Age: " + age)   # TypeError!''',
      correctCode: r'''age = 21
print("Age: " + str(age))   # convert first
print(f"Age: {age}")        # or use an f-string''',
      explanation: 'Python won\'t mix str and int with +. Convert with str() or use an f-string, which handles the conversion for you.',
    ),
    CommonMistake(
      title: 'Forgetting that input() returns a string',
      wrongCode: r'''num = input("Enter a number: ")
print(num * 2)   # "55" if user typed 5!''',
      correctCode: r'''num = int(input("Enter a number: "))
print(num * 2)   # 10 if user typed 5''',
      explanation: 'input() always returns text. Multiplying a string by 2 repeats it. Wrap input() with int() or float() when you need a number.',
    ),
    CommonMistake(
      title: 'Using invalid variable names',
      wrongCode: r'''2nd_place = "Sara"   # SyntaxError
my-score = 90        # SyntaxError
class = "A"          # SyntaxError (reserved word)''',
      correctCode: r'''second_place = "Sara"
my_score = 90
class_name = "A"''',
      explanation: 'Names cannot start with a digit, cannot contain hyphens, and cannot be Python keywords like class, if or for. Use letters, digits and underscores in snake_case.',
    ),
  ],
  summary: [
    'Create a variable with name = value — no type declaration needed.',
    'Main types: int, float, str, bool and None. Check with type().',
    'Convert types with int(), float(), str() — input() always returns str.',
    'Names are case-sensitive and use snake_case.',
  ],
  quiz: [
    QuizModel(
      question: 'What is a variable in Python?',
      options: [
        'A name that refers to a value in memory',
        'A fixed value that can never change',
        'A type of loop',
        'A built-in function',
      ],
      correctAnswerIndex: 0,
      hint: 'Think of the labelled box analogy.',
      explanation: 'A variable is a name bound to a value. It can be reassigned at any time, so "fixed value" describes a constant, not a variable.',
    ),
    QuizModel(
      question: 'Which of these is a valid Python variable name?',
      options: ['1st_name', 'first-name', 'first_name', 'for'],
      correctAnswerIndex: 2,
      hint: 'Only letters, digits and underscores — and no keywords.',
      explanation: 'first_name follows snake_case and uses only allowed characters. 1st_name starts with a digit, first-name contains a hyphen, and for is a reserved keyword.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''x = 5
y = "5"
print(type(x) == type(y))''',
      options: ['True', 'False', '10', 'TypeError'],
      correctAnswerIndex: 1,
      hint: 'Compare the type of 5 with the type of "5".',
      explanation: 'x is an int and y is a str, so their types differ and the comparison is False. No error occurs because comparing two type objects is allowed.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''a = "3"
b = int(a) + 2
print(b, a * 2)''',
      options: ['5 6', '32 33', '5 33', 'TypeError'],
      correctAnswerIndex: 2,
      hint: 'int(a) is a number, but a itself is still a string.',
      explanation: 'int("3") + 2 gives 5. a is still the string "3", and multiplying a string by 2 repeats it, giving "33". The tempting "5 6" forgets that a was never changed into a number.',
    ),
  ],
);

const TopicModel _p1t2 = TopicModel(
  id: 'p1_t2',
  title: 'Numbers & Math',
  estimatedMinutes: 15,
  content: '''Python works like a powerful calculator. The basic operators are:
• + add, - subtract, * multiply
• / divide (always gives a float, e.g. 10 / 2 = 5.0)
• // floor division (drops the decimal part, e.g. 7 // 2 = 3)
• % modulus (the remainder, e.g. 7 % 2 = 1)
• ** power (e.g. 2 ** 3 = 8)

Python follows normal math order (BODMAS/PEMDAS): brackets first, then powers, then * / // %, then + and -. Use brackets to make your intention clear.

Useful built-ins: round(x, 2) rounds to 2 decimals, abs(x) removes the minus sign, max() and min() find the largest and smallest. The math module adds more, like math.sqrt() and math.pi.

Samjho aise: floats are stored in binary, so 0.1 + 0.2 gives 0.30000000000000004. That is normal — use round() when showing money or results to users.''',
  analogy: 'Python\'s math operators are like the buttons on a calculator — but // and % are special buttons that answer "how many full packets?" and "how many pieces are left over?" when you share sweets among friends.',
  whyImportant: 'Almost every app does math — totals, averages, percentages, discounts. In AI work you will calculate token costs, accuracy scores and averages all the time. Knowing // and % also helps with things like pagination and checking even or odd numbers.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Try every arithmetic operator and a few math helpers.',
      code: r'''# math module import karo (sqrt, pi ke liye)
import math

# Do numbers lo
a = 17
b = 5   # doosra number

print(a + b)    # 22 - jama (addition)
print(a - b)    # 12 - minus
print(a * b)    # 85 - zarb (multiply)
print(a / b)    # 3.4 - normal division, hamesha float
print(a // b)   # 3 - floor division, decimal hata do
print(a % b)    # 2 - remainder (baqi)
print(a ** 2)   # 289 - power (square)

# Square root aur pi
print(math.sqrt(49))      # 7.0
# pi ko 2 decimal tak round karo
print(round(math.pi, 2))  # 3.14''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Exam result calculator',
      description:
          'Calculate total, average and percentage of a student\'s marks.',
      code: r'''# Paanch subjects ke marks
urdu = 78
english = 85     # English ke marks
maths = 92       # Maths ke marks
physics = 88     # Physics ke marks
chemistry = 81   # Chemistry ke marks

# Total marks jama karo
total = urdu + english + maths + physics + chemistry
# Average nikaalo (5 subjects)
average = total / 5
# Percentage (har subject 100 ka hai)
percentage = (total / 500) * 100

# Highest aur lowest marks
highest = max(urdu, english, maths, physics, chemistry)
lowest = min(urdu, english, maths, physics, chemistry)   # sab se kam

# Results print karo
print(f"Total: {total}/500")                # Total: 424/500
print(f"Average: {round(average, 1)}")     # Average: 84.8
print(f"Percentage: {percentage:.1f}%")    # Percentage: 84.8%
print(f"Highest: {highest}, Lowest: {lowest}")  # Highest: 92, Lowest: 78''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Expecting / to give a whole number',
      wrongCode: r'''pages = 10 / 2
print(pages)   # 5.0, not 5''',
      correctCode: r'''pages = 10 // 2
print(pages)   # 5''',
      explanation: 'The / operator always returns a float in Python 3. Use // when you need a whole-number result, such as counting items or pages.',
    ),
    CommonMistake(
      title: 'Ignoring operator precedence',
      wrongCode: r'''average = 80 + 90 / 2
print(average)   # 125.0 - wrong!''',
      correctCode: r'''average = (80 + 90) / 2
print(average)   # 85.0''',
      explanation: 'Division happens before addition. Wrap the sum in brackets so it is calculated first.',
    ),
    CommonMistake(
      title: 'Comparing floats with ==',
      wrongCode: r'''print(0.1 + 0.2 == 0.3)   # False!''',
      correctCode: r'''import math
print(math.isclose(0.1 + 0.2, 0.3))   # True
print(round(0.1 + 0.2, 2) == 0.3)     # True''',
      explanation: 'Floats have tiny rounding errors. Use math.isclose() or round() before comparing decimal numbers.',
    ),
  ],
  summary: [
    '/ always gives a float; // gives the floor (whole) result.',
    '% gives the remainder and ** raises to a power.',
    'Brackets control the order of operations (BODMAS).',
    'Use round(), abs(), max(), min() and the math module for common tasks.',
    'Never compare floats with == — use round() or math.isclose().',
  ],
  quiz: [
    QuizModel(
      question: 'Which operator gives the remainder of a division?',
      options: ['//', '%', '/', '**'],
      correctAnswerIndex: 1,
      hint: 'Think of what is "left over" after sharing equally.',
      explanation: '% (modulus) returns the remainder, e.g. 7 % 3 is 1. // is close but returns how many whole times the number fits, not what is left over.',
    ),
    QuizModel(
      question: 'Why does 0.1 + 0.2 not exactly equal 0.3 in Python?',
      options: [
        'Python has a bug in its addition',
        'Floats are stored in binary and cannot represent some decimals exactly',
        'You must import math before adding decimals',
        'Python rounds every float to one decimal place',
      ],
      correctAnswerIndex: 1,
      hint: 'Computers store numbers in base 2.',
      explanation: 'Numbers like 0.1 have no exact binary representation, so tiny errors appear. This is not a Python bug — every language using standard floats behaves the same way.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''print(17 // 5, 17 % 5)''',
      options: ['3.4 2', '3 2', '3 3', '2 3'],
      correctAnswerIndex: 1,
      hint: 'How many full 5s fit in 17, and what is left?',
      explanation: '5 fits into 17 three full times (15), so 17 // 5 is 3, and 17 - 15 leaves a remainder of 2. 3.4 would be the result of normal division with /.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''result = 2 + 3 * 2 ** 2
print(result)''',
      options: ['100', '20', '14', '36'],
      correctAnswerIndex: 2,
      hint: 'Powers first, then multiplication, then addition.',
      explanation: '2 ** 2 is 4, then 3 * 4 is 12, then 2 + 12 is 14. Answering 100 or 36 means doing addition before the higher-priority operators.',
    ),
  ],
);

const TopicModel _p1t3 = TopicModel(
  id: 'p1_t3',
  title: 'Strings',
  estimatedMinutes: 20,
  content: '''A string (str) is text inside quotes: "hello" or 'hello'. Use triple quotes """...""" for text that spans many lines.

Each character has a position called an index, starting at 0. You can grab parts with slicing:
• text[0] — first character
• text[-1] — last character
• text[0:4] — characters 0 to 3 (the end index is not included)

Strings come with many useful methods: .upper(), .lower(), .strip() (remove spaces at the edges), .replace(old, new), .split() (break into a list) and .join() (glue a list back together). Check if something is inside with the in keyword.

The best way to build text is an f-string: f"Hello {name}". Yaad rakho: strings are immutable — methods return a NEW string, they never change the original.''',
  analogy: 'A string is like a train of letter-carriages. Each carriage has a number starting from 0, and slicing is like uncoupling a few carriages to make a smaller train — the original train stays as it was.',
  whyImportant: 'Most real data is text: names, emails, messages, and every prompt you send to an AI model. Cleaning and formatting text with strip(), lower() and f-strings is a daily task for an AI engineer, because LLMs take strings in and give strings back.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Index, slice and transform a string with common methods.',
      code: r'''# Ek string banao
word = "Pakistan"

# Index 0 se shuru hota hai
print(word[0])       # P
# Negative index peeche se ginta hai
print(word[-1])      # n
# Slicing: index 0 se 3 tak (4 shamil nahi)
print(word[0:4])     # Paki
# len() total characters batata hai
print(len(word))     # 8

# Methods naya string return karte hain
print(word.upper())  # PAKISTAN
print(word.lower())  # pakistan
# replace se ek hissa badlo
print(word.replace("stan", "-land"))  # Paki-land
# in se check karo ke text andar hai ya nahi
print("kis" in word)  # True''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Cleaning user input for a sign-up form',
      description: 'Clean a messy name and email, then build a welcome message — exactly what apps do before saving data.',
      code: r'''# User ne extra spaces aur ajeeb capitals type kiye
raw_name = "   aLi   rAZA  "
raw_email = "  Ali.Raza@GMAIL.com "   # email bhi messy hai

# strip() kinaron se spaces hatata hai, title() har word capital karta hai
name = raw_name.strip().title()
# split() phir join() se beech ke extra spaces bhi khatam
name = " ".join(name.split())
# Email hamesha lowercase mein save karo
email = raw_email.strip().lower()

# Email ka username aur domain alag karo
username, domain = email.split("@")

# f-string se welcome message banao
print(f"Welcome, {name}!")          # Welcome, Ali Raza!
print(f"Email saved: {email}")      # Email saved: ali.raza@gmail.com
print(f"Domain: {domain}")          # Domain: gmail.com
# Simple validation: @ aur . dono hone chahiye
print("@" in email and "." in domain)  # True''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Trying to change a character directly',
      wrongCode: r'''name = "ali"
name[0] = "A"   # TypeError: str does not support item assignment''',
      correctCode: r'''name = "ali"
name = "A" + name[1:]   # build a new string
print(name)             # Ali''',
      explanation: 'Strings are immutable. You cannot change one character; create a new string instead and reassign it.',
    ),
    CommonMistake(
      title: 'Calling a method without saving the result',
      wrongCode: r'''city = "  lahore  "
city.strip()
print(city)   # still "  lahore  "''',
      correctCode: r'''city = "  lahore  "
city = city.strip()
print(city)   # "lahore"''',
      explanation: 'String methods return a new string. If you don\'t assign the result back to a variable, the change is lost.',
    ),
    CommonMistake(
      title: 'Forgetting the f in an f-string',
      wrongCode: r'''name = "Sara"
print("Hello {name}")   # Hello {name}''',
      correctCode: r'''name = "Sara"
print(f"Hello {name}")  # Hello Sara''',
      explanation: 'Without the f prefix, curly braces are printed as plain text. Add f before the opening quote to insert variable values.',
    ),
  ],
  summary: [
    'Strings are text in quotes; indexes start at 0 and -1 is the last character.',
    'Slicing text[start:end] excludes the end index.',
    'Methods like strip(), lower(), replace(), split() return NEW strings.',
    'Use f-strings to insert values: f"Hi {name}".',
  ],
  quiz: [
    QuizModel(
      question: 'What does it mean that strings are immutable?',
      options: [
        'They cannot be printed',
        'They cannot be changed in place; you create new strings instead',
        'They can only hold numbers',
        'They are deleted after one use',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about what happens when you try name[0] = "X".',
      explanation: 'Immutable means the existing string object cannot be modified. Methods like upper() give you a brand-new string, while the original stays the same — it is not deleted or locked from printing.',
    ),
    QuizModel(
      question: 'Which method breaks "a,b,c" into the list ["a", "b", "c"]?',
      options: [
        '"a,b,c".join(",")',
        '"a,b,c".strip(",")',
        '"a,b,c".replace(",", "")',
        '"a,b,c".split(",")',
      ],
      correctAnswerIndex: 3,
      hint: 'You want to "split" the text at each comma.',
      explanation: 'split(",") cuts the string at every comma and returns a list. join() does the opposite — it glues a list into one string.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''s = "Python"
print(s[1:4], s[-1])''',
      options: ['Pyt n', 'yth n', 'ytho n', 'yth P'],
      correctAnswerIndex: 1,
      hint: 'Index 1 is "y", and the end index 4 is not included.',
      explanation: 's[1:4] takes indexes 1, 2 and 3, which are "y", "t", "h". s[-1] is the last character "n". "ytho" would wrongly include index 4.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''text = "  Hello World  "
print(text.strip().lower().replace("world", "Pakistan"))''',
      options: [
        'hello pakistan',
        'Hello Pakistan',
        'hello Pakistan',
        '  hello Pakistan  ',
      ],
      correctAnswerIndex: 2,
      hint: 'Methods run left to right; replace() inserts exactly the text you give it.',
      explanation: 'strip() removes the outer spaces, lower() gives "hello world", then replace() swaps "world" for "Pakistan" with a capital P. The replacement text is not lowercased because lower() already ran before it.',
    ),
  ],
);

const TopicModel _p1t4 = TopicModel(
  id: 'p1_t4',
  title: 'Lists',
  estimatedMinutes: 20,
  content: '''A list is an ordered collection of items inside square brackets: fruits = ["apple", "mango", "banana"]. Lists can hold any type, even mixed types, and they can grow or shrink.

Lists are mutable, which means you can change them:
• .append(x) — add to the end
• .insert(i, x) — add at a position
• .remove(x) — remove the first matching value
• .pop() — remove and return the last item
• .sort() — sort in place; sorted(lst) returns a new sorted list

Indexing and slicing work exactly like strings: lst[0] is the first item, lst[-1] the last, lst[1:3] a slice. len(lst) gives the count.

A list comprehension builds a new list in one line: squares = [n * n for n in range(5)]. Bilkul simple hai once you practise it a few times.''',
  analogy: 'A list is like a shopping list on paper. Items are written in order, you can add new ones at the bottom, cross some out, or rearrange them — and each line has a number.',
  whyImportant: 'Lists are the most used data structure in Python. Chat messages sent to an AI model, rows from a CSV, search results, and batches of documents in RAG pipelines are all stored as lists.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create a list, add and remove items, sort it, and use a list comprehension.',
      code: r'''# List banao - yeh shopping list hai (create a list)
fruits = ["mango", "apple", "banana"]

# Aakhir mein naya item add karo
fruits.append("orange")
# Index 1 par item insert karo
fruits.insert(1, "grapes")
print(fruits)      # ['mango', 'grapes', 'apple', 'banana', 'orange']

# Value se item remove karo
fruits.remove("apple")
# pop() aakhri item nikaal kar return karta hai
last = fruits.pop()
print(last)        # orange

# List ko alphabetical order mein sort karo
fruits.sort()
print(fruits)      # ['banana', 'grapes', 'mango']
# len() se count
print(len(fruits)) # 3

# List comprehension: har number ka square
squares = [n * n for n in range(1, 6)]
print(squares)     # [1, 4, 9, 16, 25]''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Monthly expense tracker',
      description:
          'Store daily expenses in a list and get useful stats from it.',
      code: r'''# Is hafte ke kharche (rupees mein)
expenses = [450, 1200, 300, 2500, 800, 150, 950]

# Total kharcha sum() se
total = sum(expenses)
# Average = total / din
average = total / len(expenses)
# Sab se bara aur sab se chhota kharcha
biggest = max(expenses)
smallest = min(expenses)   # sab se kam kharcha

# Sirf 1000 se bare kharche filter karo (list comprehension)
big_spends = [e for e in expenses if e > 1000]
# Bara se chhota order (original list same rahegi)
sorted_desc = sorted(expenses, reverse=True)

# Report print karo
print(f"Total: Rs {total}")                 # Total: Rs 6350
print(f"Daily average: Rs {average:.0f}")   # Daily average: Rs 907
print(f"Biggest: Rs {biggest}, Smallest: Rs {smallest}")  # 2500, 150
print(f"Big spends: {big_spends}")          # [1200, 2500]
print(f"Top 3: {sorted_desc[:3]}")          # [2500, 1200, 950]''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Saving the result of .sort()',
      wrongCode: r'''nums = [3, 1, 2]
nums = nums.sort()
print(nums)   # None!''',
      correctCode: r'''nums = [3, 1, 2]
nums.sort()               # sorts in place
print(nums)               # [1, 2, 3]
# or: new_list = sorted(nums)''',
      explanation: '.sort() changes the list in place and returns None. Either call it on its own line, or use sorted() which returns a new list.',
    ),
    CommonMistake(
      title: 'Index out of range',
      wrongCode: r'''colors = ["red", "green", "blue"]
print(colors[3])   # IndexError''',
      correctCode: r'''colors = ["red", "green", "blue"]
print(colors[2])    # blue (last index is len - 1)
print(colors[-1])   # blue''',
      explanation: 'Indexes go from 0 to len(list) - 1. A list of 3 items has no index 3. Use -1 for the last item.',
    ),
    CommonMistake(
      title: 'Copying a list with =',
      wrongCode: r'''a = [1, 2, 3]
b = a
b.append(4)
print(a)   # [1, 2, 3, 4] - a changed too!''',
      correctCode: r'''a = [1, 2, 3]
b = a.copy()     # or list(a) or a[:]
b.append(4)
print(a)   # [1, 2, 3]''',
      explanation: 'b = a does not copy the list; both names point to the same list. Use .copy() to get an independent list.',
    ),
  ],
  summary: [
    'Lists are ordered, mutable collections in square brackets.',
    'Use append(), insert(), remove(), pop() to change a list.',
    '.sort() changes the list and returns None; sorted() returns a new list.',
    'List comprehensions build lists in one line: [x * 2 for x in nums].',
    'b = a shares the same list — use .copy() for a real copy.',
  ],
  quiz: [
    QuizModel(
      question:
          'What is the main difference between list.sort() and sorted(list)?',
      options: [
        'sort() returns a new list; sorted() changes the original',
        'There is no difference',
        'sort() changes the original list; sorted() returns a new list',
        'sorted() only works on numbers',
      ],
      correctAnswerIndex: 2,
      hint: 'One of them returns None.',
      explanation: 'list.sort() sorts in place and returns None, while sorted() leaves the original alone and returns a new sorted list. The first option has them exactly reversed.',
    ),
    QuizModel(
      question: 'Which method adds an item to the END of a list?',
      options: ['.insert()', '.add()', '.extend_one()', '.append()'],
      correctAnswerIndex: 3,
      hint: 'To "append" means to attach at the end.',
      explanation: '.append(x) adds x to the end of the list. .insert() needs a position, and .add() belongs to sets, not lists.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''nums = [3, 1, 2]
nums.append(5)
nums.sort()
print(nums)''',
      options: ['[1, 2, 3, 5]', '[3, 1, 2, 5]', '[5, 3, 2, 1]', 'None'],
      correctAnswerIndex: 0,
      hint: '5 is added at the end, then the whole list is sorted.',
      explanation: 'After append the list is [3, 1, 2, 5], and sort() arranges it in ascending order. None would only print if we had written nums = nums.sort().',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''a = [1, 2]
b = a
b.append(3)
print(a)''',
      options: ['[1, 2]', '[1, 2, 3]', '[3]', 'Error'],
      correctAnswerIndex: 1,
      hint: 'Does b = a make a copy, or another name for the same list?',
      explanation: 'b = a makes both names point to the same list object, so appending through b also changes a. To keep a unchanged you would need b = a.copy().',
    ),
  ],
);

const TopicModel _p1t5 = TopicModel(
  id: 'p1_t5',
  title: 'Tuples & Sets',
  estimatedMinutes: 15,
  content: '''A tuple is like a list that cannot be changed. You write it with round brackets: point = (10, 20). Once created, you cannot add, remove or change items — it is immutable. Tuples are great for fixed data like coordinates, RGB colours, or a (name, age) pair.

Tuple unpacking lets you split a tuple into variables in one line: x, y = point. Functions often return tuples this way. Note: a one-item tuple needs a comma — (5,) — because (5) is just the number 5.

A set is an unordered collection of UNIQUE items in curly braces: tags = {"python", "ai"}. Duplicates are removed automatically. Sets have no index, but they are super fast for checking membership with in.

Sets support math-style operations:
• a | b — union (everything in either)
• a & b — intersection (only common items)
• a - b — difference (in a but not in b)''',
  analogy: 'A tuple is like your CNIC card details — printed once and never edited. A set is like the guest list at a wedding gate: each name appears only once, and the guard only cares whether you are ON the list, not in which order.',
  whyImportant: 'Tuples protect data that should never change and make returning multiple values from a function easy. Sets are the quickest way to remove duplicates — for example, getting the unique words in a document or unique user IDs before sending data to an AI model.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Create tuples and sets, unpack a tuple and use set operations.',
      code: r'''# Tuple banao - yeh change nahi ho sakta
point = (10, 20)
# Unpacking: tuple ko do variables mein todo
x, y = point
print(x, y)          # 10 20

# Ek item wala tuple - comma zaroori hai
single = (5,)
print(type(single))  # <class 'tuple'>

# Set banao - duplicates khud hat jate hain
nums = {1, 2, 2, 3, 3, 3}
print(nums)          # {1, 2, 3}
# add() se naya item daalo
nums.add(4)

# Do sets ke operations
a = {1, 2, 3}
b = {2, 3, 4}   # doosra set
print(a | b)         # {1, 2, 3, 4} - union
print(a & b)         # {2, 3} - common items
print(a - b)         # {1} - sirf a mein''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Course enrolment analysis',
      description: 'Find unique students and overlaps between two courses using sets, and store fixed course info in tuples.',
      code: r'''# Course ki fixed info tuple mein (name, fee, weeks)
python_course = ("Python Basics", 5000, 8)
# Tuple unpacking se values nikaalo
title, fee, weeks = python_course
print(f"{title}: Rs {fee} for {weeks} weeks")  # Python Basics: Rs 5000 for 8 weeks

# Sign-up list mein kuch naam do baar aa gaye
python_signups = ["Ali", "Sara", "Ali", "Hina", "Usman", "Sara"]
ai_signups = ["Sara", "Bilal", "Usman", "Zara"]   # AI course ke sign-ups

# set() se duplicates hatao
python_students = set(python_signups)
ai_students = set(ai_signups)   # AI ke unique students
print(len(python_students))  # 4 unique students

# Dono courses mein kaun hai? (intersection)
both = python_students & ai_students
# Sirf Python wale (difference)
only_python = python_students - ai_students
# Total unique students (union)
everyone = python_students | ai_students

# sorted() se set ko order mein print karo
print("Both:", sorted(both))               # ['Sara', 'Usman']
print("Only Python:", sorted(only_python)) # ['Ali', 'Hina']
print("Total unique:", len(everyone))      # 6''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Trying to modify a tuple',
      wrongCode: r'''colors = ("red", "green")
colors[0] = "blue"   # TypeError''',
      correctCode: r'''colors = ("red", "green")
colors = ("blue",) + colors[1:]   # build a new tuple
print(colors)   # ('blue', 'green')''',
      explanation: 'Tuples are immutable. If you need to change items often, use a list; otherwise build a new tuple.',
    ),
    CommonMistake(
      title: 'Creating an empty set with {}',
      wrongCode: r'''seen = {}
seen.add("ali")   # AttributeError: dict has no add''',
      correctCode: r'''seen = set()
seen.add("ali")
print(seen)   # {'ali'}''',
      explanation: '{} creates an empty dictionary, not a set. Use set() for an empty set.',
    ),
    CommonMistake(
      title: 'Indexing a set',
      wrongCode: r'''tags = {"python", "ai", "ml"}
print(tags[0])   # TypeError: set is not subscriptable''',
      correctCode: r'''tags = {"python", "ai", "ml"}
print("ai" in tags)        # True - membership check
first = sorted(tags)[0]    # convert to a sorted list first
print(first)               # ai''',
      explanation: 'Sets have no order and no index. Check membership with in, or convert to a list if you need positions.',
    ),
  ],
  summary: [
    'Tuples use () and cannot be changed after creation.',
    'Unpack tuples into variables: x, y = point. One-item tuple needs a comma: (5,).',
    'Sets use {} with values, hold only unique items, and have no index.',
    'Set operations: | union, & intersection, - difference.',
    'Empty set is set(), not {} (that is an empty dict).',
  ],
  quiz: [
    QuizModel(
      question: 'When should you choose a tuple instead of a list?',
      options: [
        'When the data should never change, like coordinates',
        'When you need to add items often',
        'When you want duplicates removed',
        'When you need to sort the items in place',
      ],
      correctAnswerIndex: 0,
      hint: 'Think about the word "immutable".',
      explanation: 'Tuples are immutable, so they suit fixed data like coordinates or settings. Adding items or sorting in place requires a list, and removing duplicates is a job for sets.',
    ),
    QuizModel(
      question: 'What does {} create in Python?',
      options: [
        'An empty set',
        'An empty tuple',
        'An empty dictionary',
        'An empty list',
      ],
      correctAnswerIndex: 2,
      hint: 'Dictionaries existed in Python before set literals.',
      explanation: '{} is an empty dict. It is tempting to think it is an empty set because sets also use curly braces, but an empty set must be created with set().',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''s = {1, 2, 2, 3}
s.add(2)
s.add(4)
print(len(s))''',
      options: ['6', '5', '4', '3'],
      correctAnswerIndex: 2,
      hint: 'Sets silently ignore duplicates.',
      explanation: 'The set starts as {1, 2, 3}. Adding 2 again changes nothing, adding 4 makes it {1, 2, 3, 4}, so len is 4. Answering 6 counts every value written, ignoring that duplicates are dropped.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''person = ("Hina", 22, "Karachi")
name, age, city = person
print(city, age + 1)''',
      options: ['Karachi 23', 'Hina 22', 'Karachi 22', 'TypeError'],
      correctAnswerIndex: 0,
      hint: 'Unpacking assigns values in order.',
      explanation: 'Unpacking puts "Hina" in name, 22 in age and "Karachi" in city. age + 1 is 23 — the tuple itself is unchanged, but creating a new number from it is perfectly fine, so no error occurs.',
    ),
  ],
);

const TopicModel _p1t6 = TopicModel(
  id: 'p1_t6',
  title: 'Dictionaries',
  estimatedMinutes: 20,
  content: '''A dictionary (dict) stores data as key: value pairs inside curly braces: student = {"name": "Ali", "age": 21}. Instead of a number index, you look things up by key: student["name"].

Keys must be unique and immutable (strings, numbers or tuples). Values can be anything — even lists or other dicts.

Common operations:
• d[key] = value — add or update
• d.get(key, default) — safe lookup, no error if missing
• del d[key] or d.pop(key) — remove
• d.keys(), d.values(), d.items() — loop over keys, values or pairs
• key in d — check if a key exists

Yaad rakho: d["missing"] raises a KeyError, but d.get("missing") returns None. Dictionaries are exactly how JSON data looks in Python, so you will use them everywhere.''',
  analogy: 'A dictionary is like a phone contact list. You don\'t remember that Ammi is contact number 47 — you search by the name (key) and get the number (value).',
  whyImportant: 'APIs, including the OpenAI API, send and receive JSON, which becomes Python dictionaries. Chat messages are dicts like {"role": "user", "content": "Hi"}. Configs, user profiles and counts of words are all naturally dictionaries.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create, read, update and loop over a dictionary.',
      code: r'''# Dictionary banao - key: value pairs
student = {"name": "Ali", "age": 21, "city": "Lahore"}

# Key se value nikaalo
print(student["name"])           # Ali
# get() safe hai - key na ho to default deta hai
print(student.get("email", "N/A"))  # N/A

# Value update karo
student["age"] = 22
# Nayi key add karo
student["course"] = "Python"
# Key delete karo
del student["city"]

# Check karo key hai ya nahi
print("course" in student)       # True

# items() se key aur value dono loop mein
for key, value in student.items():
    # Har pair print karo
    print(f"{key} -> {value}")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Word counter for customer reviews',
      description: 'Count how often each word appears in reviews — the first step of many text-analysis and NLP tasks.',
      code: r'''# Customer reviews ka text
reviews = "good food good service bad parking good taste"

# Khaali dictionary - word: count
counts = {}

# Har word par loop chalao
for word in reviews.split():
    # get(word, 0) - pehli baar 0 se shuru
    counts[word] = counts.get(word, 0) + 1

# Poori dictionary print karo
print(counts)
# {'good': 3, 'food': 1, 'service': 1, 'bad': 1, 'parking': 1, 'taste': 1}

# Sab se zyada aane wala word dhoondo
top_word = max(counts, key=counts.get)
print(f"Most common: {top_word} ({counts[top_word]} times)")  # good (3 times)

# API style nested dict (jaise JSON response)
message = {"role": "user", "content": "Summarise the reviews"}
# Nested value access karo
print(message["role"])           # user''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Accessing a missing key with []',
      wrongCode: r'''user = {"name": "Sara"}
print(user["email"])   # KeyError: 'email' ''',
      correctCode: r'''user = {"name": "Sara"}
print(user.get("email", "no email"))   # no email''',
      explanation: 'Square brackets raise KeyError when the key is missing. Use .get() with a default when a key may not exist.',
    ),
    CommonMistake(
      title: 'Using a list as a key',
      wrongCode: r'''locations = {}
locations[[31.5, 74.3]] = "Lahore"   # TypeError: unhashable type''',
      correctCode: r'''locations = {}
locations[(31.5, 74.3)] = "Lahore"   # tuple works
print(locations)''',
      explanation: 'Keys must be immutable. Lists can change, so they cannot be keys — use a tuple instead.',
    ),
    CommonMistake(
      title: 'Looping and getting only keys',
      wrongCode: r'''prices = {"tea": 50, "samosa": 30}
for item, price in prices:   # ValueError
    print(item, price)''',
      correctCode: r'''prices = {"tea": 50, "samosa": 30}
for item, price in prices.items():
    print(item, price)''',
      explanation: 'Looping over a dict directly gives only keys. Use .items() to get key and value pairs together.',
    ),
  ],
  summary: [
    'Dictionaries store key: value pairs in {}; look up values by key.',
    'Keys are unique and immutable; values can be anything.',
    'Use .get(key, default) to avoid KeyError.',
    'Loop pairs with .items(); check keys with in.',
    'JSON from APIs becomes Python dictionaries.',
  ],
  quiz: [
    QuizModel(
      question:
          'What does student.get("phone") return if "phone" is not a key?',
      options: ['KeyError', 'None', 'An empty string', '0'],
      correctAnswerIndex: 1,
      hint: 'get() is the "safe" way to look up a key.',
      explanation: 'get() returns None (or the default you pass) when a key is missing. KeyError is what student["phone"] would raise — that is exactly what get() avoids.',
    ),
    QuizModel(
      question: 'Which of these can NOT be used as a dictionary key?',
      options: ['"name"', '42', '(1, 2)', '[1, 2]'],
      correctAnswerIndex: 3,
      hint: 'Keys must be immutable (hashable).',
      explanation: 'A list is mutable, so it cannot be a key and raises TypeError. Strings, numbers and tuples are immutable and work fine — a tuple may look similar to a list but it can be a key.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''d = {"a": 1}
d["b"] = 2
d["a"] = 5
print(d)''',
      options: [
        "{'a': 1, 'b': 2, 'a': 5}",
        "{'a': 5, 'b': 2}",
        "{'b': 2, 'a': 5}",
        "{'a': 1, 'b': 2}",
      ],
      correctAnswerIndex: 1,
      hint: 'Assigning to an existing key updates it rather than adding a new one.',
      explanation: 'Keys are unique, so d["a"] = 5 updates the existing key in its original position, and "b" is added after it. A dict can never show the same key twice.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''stock = {"pen": 10, "book": 0}
print(stock.get("pencil", 0) + stock["pen"])''',
      options: ['KeyError', 'None', '0', '10'],
      correctAnswerIndex: 3,
      hint: 'What default does get() return here?',
      explanation: '"pencil" is missing, so get() returns the default 0, and stock["pen"] is 10, giving 10. KeyError would only happen if we had used stock["pencil"].',
    ),
  ],
);

const TopicModel _p1t7 = TopicModel(
  id: 'p1_t7',
  title: 'Loops (for/while)',
  estimatedMinutes: 20,
  content: '''Loops let you repeat code without copy-pasting it. Python has two kinds.

A for loop goes through each item of a sequence (list, string, dict, range):
• for fruit in fruits: — every item in a list
• for i in range(5): — numbers 0, 1, 2, 3, 4
• for i, item in enumerate(items): — index and item together

A while loop keeps running as long as a condition is True. It is useful when you don't know in advance how many times to repeat — like asking for a password until it is correct. Make sure something inside the loop eventually makes the condition False, or it runs forever.'

Two control keywords:
• break — exit the loop immediately
• continue — skip the rest of this round and move to the next

Yaad rakho: the code inside a loop must be indented (4 spaces).''',
  analogy: 'A for loop is like a teacher taking attendance — going through the register one name at a time until the list ends. A while loop is like stirring chai until it boils — you don\'t know how many stirs it takes, you just keep going while it isn\'t ready.',
  whyImportant: 'Real programs process many things: every row in a file, every message in a chat, every document in a dataset. Loops let you handle 10 or 10 million items with the same few lines — and retrying an API call until it succeeds is a classic while loop.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Use for, range, enumerate, while, break and continue.',
      code: r'''# for loop - list ke har item par
cities = ["Lahore", "Karachi", "Quetta"]
for city in cities:  # har city ek ek kar ke
    # Har city print karo
    print(city)

# range(1, 6) = 1 se 5 tak
for n in range(1, 6):
    # continue: 3 ko skip karo
    if n == 3:
        continue   # agla number
    # Baqi numbers print honge: 1 2 4 5
    print(n, end=" ")
# Nayi line ke liye khaali print
print()

# enumerate se index aur item dono milte hain
for i, city in enumerate(cities, start=1):
    # 1. Lahore, 2. Karachi ...
    print(f"{i}. {city}")

# while loop - jab tak condition True hai
count = 3
while count > 0:  # 0 tak pohanchne tak chalao
    # Countdown print karo
    print("Countdown:", count)
    # Count kam karo warna loop kabhi khatam nahi hoga
    count -= 1''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — ATM PIN check with limited attempts',
      description: 'A while loop that allows 3 attempts, using break when the PIN is correct. The attempts are simulated with a list so it runs without typing.',
      code: r'''# Sahi PIN (asal app mein yeh database se aata)
correct_pin = "4321"
# User ki koshishen (input() ki jagah simulate kiya)
tries = ["1111", "1234", "4321"]

# Attempt counter aur max limit
attempts = 0
max_attempts = 3  # zyada se zyada 3 koshishen

# Jab tak attempts bache hain, loop chalao
while attempts < max_attempts:
    # Agla PIN lo
    pin = tries[attempts]
    # Attempt count barhao
    attempts += 1
    # PIN match hua to loop se bahar
    if pin == correct_pin:
        print(f"Access granted on attempt {attempts}")   # khush khabri
        break   # loop khatam
    # Galat PIN - kitni koshishen baqi hain
    print(f"Wrong PIN. {max_attempts - attempts} tries left")
# while ka else tab chalta hai jab break na hua ho
else:
    # Teeno galat - card block
    print("Card blocked!")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Infinite while loop',
      wrongCode: r'''i = 0
while i < 5:
    print(i)   # i never changes - runs forever!''',
      correctCode: r'''i = 0
while i < 5:
    print(i)
    i += 1   # update the condition variable''',
      explanation: 'If nothing inside the loop changes the condition, it never becomes False. Always update the variable you are testing. Press Ctrl + C to stop a stuck program.',
    ),
    CommonMistake(
      title: 'Expecting range() to include the end number',
      wrongCode: r'''for i in range(1, 5):
    print(i)   # prints 1 to 4, not 5''',
      correctCode: r'''for i in range(1, 6):
    print(i)   # prints 1 to 5''',
      explanation: 'range(start, stop) stops BEFORE stop. Add 1 to the stop value when you want it included.',
    ),
    CommonMistake(
      title: 'Changing a list while looping over it',
      wrongCode: r'''nums = [1, 2, 2, 3]
for n in nums:
    if n == 2:
        nums.remove(n)
print(nums)   # [1, 2, 3] - one 2 was skipped!''',
      correctCode: r'''nums = [1, 2, 2, 3]
nums = [n for n in nums if n != 2]
print(nums)   # [1, 3]''',
      explanation: 'Removing items while looping shifts positions, so the loop skips elements. Build a new list with a comprehension instead.',
    ),
  ],
  summary: [
    'for loops go through each item of a list, string, dict or range.',
    'while loops repeat as long as a condition is True — update the condition!',
    'range(a, b) goes from a up to b - 1.',
    'break exits the loop; continue skips to the next round.',
    'enumerate() gives the index and item together.',
  ],
  quiz: [
    QuizModel(
      question: 'When is a while loop a better choice than a for loop?',
      options: [
        'When you need to go through every item in a list',
        'When you don\'t know in advance how many times to repeat',
        'When you want to count from 1 to 10',
        'While loops are always faster',
      ],
      correctAnswerIndex: 1,
      hint: 'Think of retrying a password until it is correct.',
      explanation: 'while loops shine when repetition depends on a condition, such as retrying until success. Going through a list or a fixed range is cleaner with a for loop, and neither loop is automatically faster.',
    ),
    QuizModel(
      question: 'What does the continue keyword do inside a loop?',
      options: [
        'Stops the loop completely',
        'Restarts the loop from the first item',
        'Skips the rest of the current round and moves to the next one',
        'Pauses the program for a second',
      ],
      correctAnswerIndex: 2,
      hint: 'It is not the same as break.',
      explanation: 'continue jumps straight to the next iteration, skipping any remaining code in the current one. Stopping the loop completely is what break does.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''total = 0
for i in range(1, 5):
    total += i
print(total)''',
      options: ['15', '10', '4', '5'],
      correctAnswerIndex: 1,
      hint: 'range(1, 5) does not include 5.',
      explanation: 'The loop adds 1 + 2 + 3 + 4 = 10. Answering 15 means including 5, but range stops before its stop value.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''n = 0
while True:
    n += 3
    if n > 10:
        break
print(n)''',
      options: ['9', '10', '12', 'Runs forever'],
      correctAnswerIndex: 2,
      hint: 'Trace n: 3, 6, 9, ... and check the condition after each step.',
      explanation: 'n becomes 3, 6, 9, then 12. Only 12 is greater than 10, so break runs and 12 is printed. 9 is tempting, but 9 > 10 is False so the loop continues once more.',
    ),
  ],
);

const TopicModel _p1t8 = TopicModel(
  id: 'p1_t8',
  title: 'Functions',
  estimatedMinutes: 25,
  content: '''A function is a reusable block of code with a name. You define it once with def and call it as many times as you want.

def greet(name):
    return f"Hello, {name}!"

Key ideas:
• Parameters are the inputs listed in the definition (name).
• Arguments are the actual values you pass when calling: greet("Ali").
• return sends a value back. Without return, a function gives back None.
• Default parameters give a fallback value: def greet(name, greeting="Hello").
• Keyword arguments let you pass by name: greet(name="Sara").

Variables created inside a function are local — they don't exist outside it. Add a short docstring ("""...""") on the first line to explain what the function does, and type hints like def add(a: int, b: int) -> int to make your code clearer.'

Samjho aise: if you copy-paste the same code twice, it should probably be a function.''',
  analogy: 'A function is like a juice machine. You put in ingredients (arguments), it does the same steps every time inside, and gives you a glass of juice (the return value). You don\'t need to know how it works inside to use it.',
  whyImportant: 'Functions keep code organised, testable and reusable. In AI projects you will wrap things like "ask the model a question" or "clean this text" into functions so you can call them from anywhere — and frameworks like LangChain turn your functions into tools an AI agent can use.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Define functions with parameters, defaults, return values and docstrings.',
      code: r'''# Function define karo - do numbers jama karta hai
def add(a: int, b: int) -> int:
    """Return the sum of a and b."""
    # Result wapas bhejo
    return a + b


# Default parameter wala function
def greet(name, greeting="Assalam o Alaikum"):
    """Build a greeting message."""
    # f-string return karo
    return f"{greeting}, {name}!"


# Functions call karo
print(add(3, 4))                    # 7
# Default greeting use hogi
print(greet("Ali"))                 # Assalam o Alaikum, Ali!
# Keyword argument se greeting badlo
print(greet("Sara", greeting="Hi"))  # Hi, Sara!''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Electricity bill calculator',
      description: 'A function with slab-based pricing, returning multiple values as a tuple.',
      code: r'''# Bill calculate karne wala function
def calculate_bill(units, rate_low=20.0, rate_high=30.0):
    """Return (bill, tax) for the given units using two slabs."""
    # Pehle 100 units sasti rate par
    if units <= 100:
        bill = units * rate_low   # sirf low rate
    else:   # 100 se zyada units
        # 100 se upar wale units mehngi rate par
        bill = 100 * rate_low + (units - 100) * rate_high
    # 5% tax lagao
    tax = round(bill * 0.05, 2)
    # Do values ek saath return (tuple)
    return bill, tax


# Mukhtalif gharon ke units
for units in [80, 150, 300]:
    # Tuple unpacking se dono values lo
    bill, tax = calculate_bill(units)
    # Final bill print karo
    print(f"{units} units -> Rs {bill + tax:.2f} (tax Rs {tax})")
# 80 units -> Rs 1680.00 (tax Rs 80.0)
# 150 units -> Rs 3675.00 (tax Rs 175.0)
# 300 units -> Rs 8400.00 (tax Rs 400.0)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Printing instead of returning',
      wrongCode: r'''def square(x):
    print(x * x)

result = square(4)   # prints 16
print(result + 1)    # TypeError: None + 1''',
      correctCode: r'''def square(x):
    return x * x

result = square(4)
print(result + 1)    # 17''',
      explanation: 'print() only shows a value on screen; it does not give it back. Use return when the caller needs the result.',
    ),
    CommonMistake(
      title: 'Calling a function before defining it',
      wrongCode: r'''print(double(5))   # NameError

def double(x):
    return x * 2''',
      correctCode: r'''def double(x):
    return x * 2

print(double(5))   # 10''',
      explanation: 'Python runs top to bottom. The def must run before the function is called.',
    ),
    CommonMistake(
      title: 'Using a mutable default argument',
      wrongCode: r'''def add_item(item, cart=[]):
    cart.append(item)
    return cart

print(add_item("tea"))     # ['tea']
print(add_item("sugar"))   # ['tea', 'sugar'] - surprise!''',
      correctCode: r'''def add_item(item, cart=None):
    if cart is None:
        cart = []
    cart.append(item)
    return cart

print(add_item("tea"))     # ['tea']
print(add_item("sugar"))   # ['sugar']''',
      explanation: 'Default values are created once, so a default list is shared between calls. Use None as the default and create the list inside.',
    ),
  ],
  summary: [
    'Define with def name(params): and call with name(args).',
    'return sends a value back; without it the function returns None.',
    'Default and keyword arguments make functions flexible.',
    'Variables inside a function are local to it.',
    'Add docstrings and type hints to explain your functions.',
  ],
  quiz: [
    QuizModel(
      question: 'What does a function return if it has no return statement?',
      options: ['0', 'An empty string', 'None', 'An error'],
      correctAnswerIndex: 2,
      hint: 'Python has a special value meaning "nothing".',
      explanation: 'Every function returns something; without return it is None. It is not 0 or an empty string — those are real values you would have to return yourself.',
    ),
    QuizModel(
      question: 'In def greet(name):, what is name?',
      options: ['An argument', 'A parameter', 'A return value', 'A keyword'],
      correctAnswerIndex: 1,
      hint: 'It is part of the definition, not the call.',
      explanation: 'name in the definition is a parameter — a placeholder. The value passed during the call, like "Ali", is the argument. The two terms are often mixed up.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def greet(name, greeting="Hello"):
    return f"{greeting}, {name}!"

print(greet("Ali", "Salaam"))''',
      options: [
        'Hello, Ali!',
        'Salaam, Ali!',
        'Ali, Salaam!',
        'Hello, Salaam!',
      ],
      correctAnswerIndex: 1,
      hint: 'A passed argument overrides the default.',
      explanation: '"Salaam" is passed as the second argument, so it replaces the default "Hello". The f-string puts greeting first and name second, giving "Salaam, Ali!".',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def add(a, b):
    print(a + b)

result = add(2, 3)
print(result)''',
      options: ['5 then 5', '5 then None', 'None then 5', 'Only 5'],
      correctAnswerIndex: 1,
      hint: 'add() prints, but what does it return?',
      explanation: 'Calling add prints 5, but the function has no return, so result is None and the second print shows None. "5 then 5" assumes print() returns the value, which it does not.',
    ),
  ],
);

const TopicModel _p1t9 = TopicModel(
  id: 'p1_t9',
  title: 'File Handling',
  estimatedMinutes: 20,
  content: '''Programs forget everything when they stop — unless you save data to a file. Python opens files with open(filename, mode).

The common modes are:
• "r" — read (default). Error if the file doesn't exist.'
• "w" — write. Creates the file, or ERASES it if it exists.
• "a" — append. Adds to the end without erasing.

Always use the with statement: with open("notes.txt", "w") as f: ... It closes the file automatically, even if an error happens. Inside, use f.write(text) to write, f.read() to read everything, or loop for line in f: to read line by line. Add encoding="utf-8" so Urdu and emoji text works on every computer.

For structured data use the json module: json.dump(data, f) saves a dict or list, and json.load(f) brings it back. Yaad rakho: AI datasets, configs and chat histories are very often stored as JSON files.''',
  analogy: 'A file is like a diary. Opening in "r" mode is reading old pages, "a" mode is writing on the next empty page, and "w" mode is tearing out every page and starting fresh — so be careful with it!',
  whyImportant: 'Real apps need to remember things between runs: user settings, logs, saved chats. In AI engineering you will constantly read text documents for RAG, load JSON configs, and save model outputs to files for later analysis.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Write a file, append to it, then read it back line by line.',
      code: r'''# "w" mode - nayi file banao (purani ho to mita do)
with open("notes.txt", "w", encoding="utf-8") as f:
    # Pehli do lines likho (\n = nayi line)
    f.write("Learn Python\n")
    f.write("Practice daily\n")  # doosri line

# "a" mode - aakhir mein add karo, mitao nahi
with open("notes.txt", "a", encoding="utf-8") as f:
    # Teesri line add karo
    f.write("Build an AI app\n")

# "r" mode - file parho
with open("notes.txt", "r", encoding="utf-8") as f:
    # Har line par loop, enumerate se number bhi
    for number, line in enumerate(f, start=1):
        # strip() se aakhri \n hatao
        print(number, line.strip())
# 1 Learn Python
# 2 Practice daily
# 3 Build an AI app''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Saving chat history as JSON',
      description: 'Save a list of chat messages to a JSON file and load it back — the same format used by AI chat apps.',
      code: r'''# json module import karo
import json

# Chat messages - list of dictionaries (OpenAI format jaisa)
chat = [
    {"role": "user", "content": "Assalam o Alaikum!"},  # user ka message
    {"role": "assistant", "content": "Walaikum Salaam! How can I help?"},  # AI ka jawab
]

# File mein save karo - indent=2 se readable banti hai
with open("chat_history.json", "w", encoding="utf-8") as f:
    # ensure_ascii=False se Urdu/emoji sahi save hote hain
    json.dump(chat, f, indent=2, ensure_ascii=False)

# Baad mein file wapas load karo
with open("chat_history.json", "r", encoding="utf-8") as f:
    # json.load se wapas Python list mil jati hai
    loaded = json.load(f)

# Har message print karo
for msg in loaded:
    # role aur content dikhao
    print(f"{msg['role']}: {msg['content']}")
# Kitne messages save hue
print(f"{len(loaded)} messages loaded")   # 2 messages loaded''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using "w" when you meant "a"',
      wrongCode: r'''with open("log.txt", "w") as f:
    f.write("New entry\n")   # all old entries erased!''',
      correctCode: r'''with open("log.txt", "a") as f:
    f.write("New entry\n")   # added to the end''',
      explanation: '"w" mode wipes the file before writing. Use "a" to keep existing content and add to the end.',
    ),
    CommonMistake(
      title: 'Forgetting to close the file',
      wrongCode: r'''f = open("data.txt", "w")
f.write("hello")
# forgot f.close() - data may not be saved''',
      correctCode: r'''with open("data.txt", "w") as f:
    f.write("hello")
# file closed automatically here''',
      explanation: 'Unclosed files can lose data and lock resources. The with statement closes the file for you, even if an error occurs.',
    ),
    CommonMistake(
      title: 'Writing a non-string with write()',
      wrongCode: r'''scores = {"ali": 90}
with open("scores.txt", "w") as f:
    f.write(scores)   # TypeError: write() argument must be str''',
      correctCode: r'''import json
scores = {"ali": 90}
with open("scores.json", "w") as f:
    json.dump(scores, f)   # save dict as JSON''',
      explanation: 'write() only accepts strings. Convert with str(), or better, use json.dump() for dicts and lists so you can load them back later.',
    ),
  ],
  summary: [
    'Open files with open(name, mode); modes "r", "w", "a".',
    '"w" erases the file first — use "a" to append.',
    'Always use with open(...) as f: so the file closes automatically.',
    'Add encoding="utf-8" for Urdu and emoji text.',
    'Use json.dump() and json.load() for dicts and lists.',
  ],
  quiz: [
    QuizModel(
      question: 'Why is with open(...) as f: recommended?',
      options: [
        'It makes reading faster',
        'It automatically closes the file, even if an error happens',
        'It is the only way to open a file',
        'It encrypts the file contents',
      ],
      correctAnswerIndex: 1,
      hint: 'What happens to the file when the with block ends?',
      explanation: 'The with statement guarantees the file is closed when the block ends, even on errors. You can still use plain open() and close(), so it is not the only way — just the safest.',
    ),
    QuizModel(
      question: 'Which function saves a Python dictionary into a file as JSON?',
      options: ['json.load()', 'json.dump()', 'f.read()', 'json.open()'],
      correctAnswerIndex: 1,
      hint: 'You "dump" data into a file and "load" it back out.',
      explanation: 'json.dump(data, f) writes data as JSON. json.load(f) does the reverse — it reads JSON from a file into Python objects.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''with open("n.txt", "w") as f:
    f.write("one")
with open("n.txt", "w") as f:
    f.write("two")
with open("n.txt") as f:
    print(f.read())''',
      options: ['one', 'onetwo', 'two', 'one two'],
      correctAnswerIndex: 2,
      hint: 'What does "w" mode do to existing content?',
      explanation: 'The second open in "w" mode erases "one" before writing "two", so the file only contains "two". "onetwo" would be the result with "a" (append) mode.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''with open("demo.txt", "w") as f:
    f.write("Hi\n")
with open("demo.txt", "a") as f:
    f.write("Bye\n")
with open("demo.txt") as f:
    print(len(f.readlines()))''',
      options: ['1', '2', '3', '6'],
      correctAnswerIndex: 1,
      hint: 'readlines() returns a list with one item per line.',
      explanation: 'The file ends up with two lines, "Hi" and "Bye", because "a" mode adds without erasing. readlines() returns a list of 2 lines. 6 would be counting characters, not lines.',
    ),
  ],
);

const TopicModel _p1t10 = TopicModel(
  id: 'p1_t10',
  title: 'Error Handling',
  estimatedMinutes: 20,
  content: '''Errors (called exceptions) happen when something goes wrong while the program runs: dividing by zero, a missing file, bad user input, or a network failure. Without handling, your program crashes.

Use try / except to catch errors and respond calmly:
• try: — code that might fail
• except SomeError: — what to do if that error happens
• else: — runs only if NO error happened
• finally: — runs ALWAYS (good for cleanup)

Common built-in exceptions: ValueError (bad value, like int("abc")), ZeroDivisionError, KeyError, IndexError, TypeError and FileNotFoundError. Catch specific exceptions instead of a bare except:, so real bugs are not hidden. Use except ValueError as e: to see the error message.

You can raise your own errors with raise ValueError("Age must be positive"). Samjho aise: raise is how a function says "I can't do this with what you gave me".''',
  analogy: 'Error handling is like a safety net under a circus performer. The performer (your code) tries the trick; if they fall (an exception), the net (except) catches them and the show goes on instead of ending in disaster.',
  whyImportant: 'Real-world code talks to users, files and the internet — all of which fail sometimes. When you call AI APIs you will hit rate limits, timeouts and network errors regularly, and good error handling is what keeps your app running instead of crashing in front of users.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Catch specific errors and see how else and finally behave.',
      code: r'''# Kuch values jo int mein convert karni hain
values = ["10", "abc", "0"]

# Har value try karo
for v in values:
    try:  # risky code yahan
        # Yeh lines fail ho sakti hain
        number = int(v)
        result = 100 / number  # 0 ho to ZeroDivisionError
    except ValueError:  # number nahi tha
        # int("abc") yahan aayega
        print(f"'{v}' is not a number")
    except ZeroDivisionError:  # zero se divide
        # 100 / 0 yahan aayega
        print("Cannot divide by zero")
    else:  # koi error nahi aaya
        # Sirf tab chalega jab koi error na ho
        print(f"100 / {number} = {result}")
    finally:  # hamesha chalega
        # Yeh hamesha chalta hai
        print("-- checked", v)''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Safe config loader with retries',
      description: 'Load settings from a file with a fallback, validate them with raise, and retry a flaky operation — patterns you will reuse with AI APIs.',
      code: r'''# json aur random modules import karo
import json
import random  # random failure simulate karne ke liye


# Config load karo - file na mile to default use karo
def load_config(path):
    try:  # risky code yahan
        # File kholne ki koshish
        with open(path, encoding="utf-8") as f:
            return json.load(f)  # dict wapas karo
    except FileNotFoundError:  # file missing
        # File nahi mili - default settings
        print(f"{path} not found, using defaults")
        return {"model": "gpt-4o-mini", "max_retries": 3}  # default config


# Apna error raise karo jab value galat ho
def check_retries(n):
    # Negative ya zero allowed nahi
    if n <= 0:
        raise ValueError("max_retries must be positive")  # apna error
    # Sahi value wapas karo
    return n


# Flaky kaam - kabhi fail hota hai (jaise network call)
def flaky_task():
    # 50% chance of failure
    if random.random() < 0.5:
        raise ConnectionError("Network glitch")  # fake network error
    # Kamyabi
    return "Success!"


# Config lo aur retries check karo
config = load_config("settings.json")
retries = check_retries(config["max_retries"])  # validate karo

# Retry loop - har attempt try/except mein
for attempt in range(1, retries + 1):
    try:  # risky code yahan
        # Task chalao, kamyab hua to loop khatam
        print(f"Attempt {attempt}: {flaky_task()}")
        break  # kaam ho gaya, loop khatam
    except ConnectionError as e:  # network fail hua
        # Error message dikhao aur dobara koshish
        print(f"Attempt {attempt} failed: {e}")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using a bare except that hides bugs',
      wrongCode: r'''try:
    total = pric * 2   # typo: NameError
except:
    print("Something went wrong")   # hides the real bug''',
      correctCode: r'''price = 50
try:
    total = int(price) * 2
except ValueError as e:
    print(f"Bad price: {e}")''',
      explanation: 'A bare except: catches everything, including typos and Ctrl + C, so you never learn what really broke. Catch the specific exception you expect.',
    ),
    CommonMistake(
      title: 'Putting too much code inside try',
      wrongCode: r'''try:
    age = int(input("Age: "))
    print("Next year:", age + 1)
    save_to_database(age)
    send_email(age)
except ValueError:
    print("Invalid age")''',
      correctCode: r'''try:
    age = int(input("Age: "))
except ValueError:
    print("Invalid age")
else:
    print("Next year:", age + 1)''',
      explanation: 'Keep only the risky line in try. Otherwise a ValueError from somewhere else gets the wrong message. Put the follow-up code in else.',
    ),
    CommonMistake(
      title: 'Silently swallowing errors',
      wrongCode: r'''try:
    data = open("data.txt").read()
except FileNotFoundError:
    pass   # program continues, data is undefined!''',
      correctCode: r'''try:
    with open("data.txt") as f:
        data = f.read()
except FileNotFoundError:
    print("data.txt missing - using empty data")
    data = ""''',
      explanation: 'pass hides the problem and later code crashes in a confusing way. Log a message and set a sensible fallback value.',
    ),
  ],
  summary: [
    'Wrap risky code in try and handle failures in except.',
    'Catch specific exceptions like ValueError, never a bare except:.',
    'else runs when no error happened; finally always runs.',
    'Use raise to signal invalid input from your own functions.',
    'Retry loops with try/except are essential for network and API calls.',
  ],
  quiz: [
    QuizModel(
      question: 'When does the finally block run?',
      options: [
        'Only when an error happens',
        'Only when no error happens',
        'Always, whether or not an error happens',
        'Never, it is optional decoration',
      ],
      correctAnswerIndex: 2,
      hint: 'It is used for cleanup that must always happen.',
      explanation: 'finally runs in every case, which makes it ideal for cleanup like closing connections. "Only when no error happens" describes the else block instead.',
    ),
    QuizModel(
      question:
          'Why is catching a specific exception better than a bare except:?',
      options: [
        'It runs faster',
        'It avoids hiding unexpected bugs like typos',
        'Bare except is a syntax error',
        'Specific exceptions never happen',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about what a bare except: also catches.',
      explanation: 'A bare except: catches every error, including NameError from typos, so real bugs get hidden. It is valid syntax, which is exactly why it is a trap — Python won\'t warn you.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''try:
    x = int("abc")
    print("A")
except ValueError:
    print("B")
finally:
    print("C")''',
      options: ['A then C', 'B then C', 'A, B then C', 'Only B'],
      correctAnswerIndex: 1,
      hint: 'Does the line print("A") ever run?',
      explanation: 'int("abc") raises ValueError immediately, so print("A") is skipped and the except block prints B. finally always runs, so C is printed too. "Only B" forgets about finally.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def divide(a, b):
    try:
        return a / b
    except ZeroDivisionError:
        return "Cannot divide"

print(divide(10, 0))
print(divide(9, 3))''',
      options: [
        'ZeroDivisionError then 3.0',
        'Cannot divide then 3',
        'Cannot divide then 3.0',
        'None then 3.0',
      ],
      correctAnswerIndex: 2,
      hint: 'The error is caught inside the function, and / always returns a float.',
      explanation: 'divide(10, 0) raises ZeroDivisionError, which is caught and "Cannot divide" is returned. divide(9, 3) returns 3.0 because / always gives a float — so "3" without the decimal is wrong.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Phase definition
// ---------------------------------------------------------------------------

const PhaseModel phase1 = PhaseModel(
  id: 1,
  title: 'Python Foundations',
  description: 'Learn the building blocks: variables, types, strings, collections, loops, functions, files and errors.',
  icon: Icons.code_rounded,
  isLocked: false,
  topics: [
    _p1t1,
    _p1t2,
    _p1t3,
    _p1t4,
    _p1t5,
    _p1t6,
    _p1t7,
    _p1t8,
    _p1t9,
    _p1t10,
  ],
);
