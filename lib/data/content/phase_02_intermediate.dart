import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

const TopicModel _p2t1 = TopicModel(
  id: 'p2_t1',
  title: 'OOP - Classes & Objects',
  estimatedMinutes: 25,
  content: '''Object-Oriented Programming (OOP) lets you bundle data and the functions that work on that data into one unit called a class. A class is a blueprint; an object (or instance) is a real thing built from that blueprint.

Key parts of a class:
• __init__ — the constructor, runs automatically when you create an object
• self — refers to the current object, always the first parameter of a method
• attributes — data stored on the object, like self.name
• methods — functions defined inside the class, like def greet(self)

Samjho aise: you write the class once, then create as many objects as you need — each object keeps its own copy of the attributes.

Yaad rakho: class names use PascalCase (BankAccount), while methods and attributes use snake_case.''',
  analogy: 'A class is like the design of a car in a factory, and objects are the actual cars rolling out. Every car follows the same design, but each one has its own colour, owner and mileage.',
  whyImportant: '''Almost every big Python library is built with classes — from requests.Session to LangChain's ChatOpenAI. Understanding classes lets you read library code, organise your own projects cleanly, and model real things like users, orders and chatbots.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Define a Student class with attributes and a method, then create two objects.',
      code: r'''# Class banao - yeh blueprint hai (define a class)
class Student:
    # Constructor - object bante hi chalta hai
    def __init__(self, name, marks):
        # Object ke andar name save karo
        self.name = name
        # Marks bhi save karo
        self.marks = marks

    # Method - object ka apna function
    def is_pass(self):
        # 50 ya zyada marks = pass
        return self.marks >= 50

# Do alag objects banao (two instances)
ali = Student("Ali", 72)
# Doosra student
sara = Student("Sara", 45)

# Har object ka apna data hai
print(ali.name, ali.is_pass())    # Ali True
# Sara ka result
print(sara.name, sara.is_pass())  # Sara False''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Bank account',
      description: 'A simple bank account that protects its balance with deposit and withdraw methods.',
      code: r'''# Bank account ki class
class BankAccount:
    # Owner aur starting balance lo
    def __init__(self, owner, balance=0):
        # Account holder ka naam
        self.owner = owner
        # Shuru ka balance
        self.balance = balance

    # Paise jama karo (deposit)
    def deposit(self, amount):
        # Balance barhao
        self.balance += amount
        # Naya balance wapas do
        return self.balance

    # Paise nikalo (withdraw)
    def withdraw(self, amount):
        # Check karo ke balance kaafi hai
        if amount > self.balance:
            # Kam balance - error message
            return "Insufficient balance"
        # Balance kam karo
        self.balance -= amount
        # Naya balance wapas do
        return self.balance

    # print() ke liye readable text
    def __str__(self):
        # f-string se account info
        return f"{self.owner}: Rs {self.balance}"

# Account kholo 1000 ke saath
acc = BankAccount("Ahmed", 1000)
# 500 jama karo
acc.deposit(500)
# 2000 nikalne ki koshish
print(acc.withdraw(2000))  # Insufficient balance
# __str__ automatically use hota hai
print(acc)                 # Ahmed: Rs 1500''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting self in a method',
      wrongCode: r'''class Dog:
    def bark():          # self missing!
        return "Woof"

Dog().bark()   # TypeError: takes 0 positional arguments but 1 was given''',
      correctCode: r'''class Dog:
    def bark(self):      # self is always first
        return "Woof"

print(Dog().bark())''',
      explanation: 'Python automatically passes the object as the first argument to every instance method. If you do not accept it with self, Python raises a TypeError.',
    ),
    CommonMistake(
      title: 'Not saving values on self',
      wrongCode: r'''class User:
    def __init__(self, name):
        name = name      # only a local variable

u = User("Zara")
print(u.name)   # AttributeError''',
      correctCode: r'''class User:
    def __init__(self, name):
        self.name = name   # stored on the object

u = User("Zara")
print(u.name)   # Zara''',
      explanation: 'Inside __init__, a plain name = name just creates a local variable that disappears. Use self.name so the value lives on the object.',
    ),
    CommonMistake(
      title: 'Using a mutable class attribute for per-object data',
      wrongCode: r'''class Cart:
    items = []           # shared by ALL carts!
    def add(self, item):
        self.items.append(item)

a, b = Cart(), Cart()
a.add("pen")
print(b.items)   # ['pen']  - surprise!''',
      correctCode: r'''class Cart:
    def __init__(self):
        self.items = []  # each cart gets its own list
    def add(self, item):
        self.items.append(item)

a, b = Cart(), Cart()
a.add("pen")
print(b.items)   # []''',
      explanation: 'A list defined at class level is shared by every instance. Create per-object lists inside __init__ with self.',
    ),
  ],
  summary: [
    'A class is a blueprint; an object is an instance created from it.',
    '__init__ sets up a new object; self refers to that object.',
    'Store data with self.attribute and add behaviour with methods.',
    'Create mutable attributes (lists, dicts) inside __init__, not at class level.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the role of __init__ in a Python class?',
      options: [
        'It deletes the object',
        'It runs automatically to set up a new object',
        'It imports the class from another file',
        'It makes the class private',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about what happens the moment you write Student("Ali", 72).',
      explanation: '__init__ is the constructor: Python calls it right after creating a new object so you can set its starting attributes. It does not delete objects — that is the job of garbage collection.',
    ),
    QuizModel(
      question: 'What does self refer to inside a method?',
      options: [
        'The class itself',
        'The parent class',
        'The specific object the method was called on',
        'A global variable',
      ],
      correctAnswerIndex: 2,
      hint: 'When you call ali.is_pass(), which thing is passed in automatically?',
      explanation: 'self is the instance the method is called on, so ali.is_pass() passes ali as self. It is not the class — class-level access uses the class name or cls in classmethods.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''class Dog:
    def __init__(self, name):
        self.name = name
    def speak(self):
        return f"{self.name} says Woof"

d = Dog("Moti")
print(d.speak())''',
      options: [
        'Dog says Woof',
        'Moti says Woof',
        'name says Woof',
        'TypeError',
      ],
      correctAnswerIndex: 1,
      hint: 'Which value was stored in self.name?',
      explanation: 'The object was created with "Moti", which __init__ saved as self.name, so speak() returns "Moti says Woof". "Dog" is the class name, not the stored attribute.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''class Counter:
    count = 0
    def __init__(self):
        Counter.count += 1

a = Counter()
b = Counter()
print(Counter.count)''',
      options: ['0', '1', '2', 'AttributeError'],
      correctAnswerIndex: 2,
      hint: 'count belongs to the class and __init__ runs once per object.',
      explanation: 'count is a class attribute shared by all instances, and each new object adds 1 to it. Two objects were created, so it prints 2 — not 1, because the value is not reset per object.',
    ),
  ],
);

const TopicModel _p2t2 = TopicModel(
  id: 'p2_t2',
  title: 'Inheritance',
  estimatedMinutes: 20,
  content: '''Inheritance lets a new class (child) reuse the attributes and methods of an existing class (parent). You write class Child(Parent): and the child automatically gets everything the parent has.

The child can then:
• add new methods that the parent does not have
• override a parent method by defining one with the same name
• call the parent version with super()

Bilkul simple hai: put shared code in the parent once, and only write what is different in each child. Use isinstance(obj, Parent) to check if an object belongs to a class or any of its children.''',
  analogy: 'Inheritance is like a family recipe. The child inherits grandma\'s biryani recipe as-is, but can add extra spice (new method) or change one step (override) without rewriting the whole recipe.',
  whyImportant: '''Inheritance removes duplicate code and is everywhere in real frameworks — Django models, custom exceptions, and LangChain components all extend base classes. Knowing it helps you customise library classes instead of rewriting them.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'A parent Animal class and two children that override speak().',
      code: r'''# Parent class (base class)
class Animal:
    # Har animal ka naam hota hai
    def __init__(self, name):
        # Naam save karo
        self.name = name

    # Default awaaz
    def speak(self):
        # Generic sound
        return "..."

# Child class - Animal se inherit karti hai
class Cat(Animal):
    # speak ko override karo
    def speak(self):
        # Cat ki apni awaaz
        return f"{self.name} says Meow"

# Doosri child class
class Dog(Animal):
    # Dog ka apna speak
    def speak(self):
        # Dog ki awaaz
        return f"{self.name} says Woof"

# List mein dono animals rakho
pets = [Cat("Billo"), Dog("Moti")]
# Loop chalao - har object apna speak use karega
for pet in pets:
    # Billo says Meow / Moti says Woof
    print(pet.speak())''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Employee payroll',
      description: 'A Manager extends Employee, reuses its constructor with super() and adds a bonus.',
      code: r'''# Base class - har employee
class Employee:
    # Naam aur salary lo
    def __init__(self, name, salary):
        # Naam save karo
        self.name = name
        # Monthly salary save karo
        self.salary = salary

    # Total pay calculate karo
    def monthly_pay(self):
        # Simple employee ko sirf salary
        return self.salary

# Manager bhi Employee hai, lekin bonus milta hai
class Manager(Employee):
    # Extra parameter: bonus
    def __init__(self, name, salary, bonus):
        # Parent ka __init__ chalao (name, salary set)
        super().__init__(name, salary)
        # Sirf manager ka bonus
        self.bonus = bonus

    # Override: salary + bonus
    def monthly_pay(self):
        # Parent ka result + bonus
        return super().monthly_pay() + self.bonus

# Staff list banao
staff = [Employee("Hina", 80000), Manager("Usman", 150000, 30000)]
# Har ek ki pay print karo
for person in staff:
    # Hina: 80000 / Usman: 180000
    print(f"{person.name}: {person.monthly_pay()}")
# isinstance - Manager bhi Employee hai
print(isinstance(staff[1], Employee))  # True''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting super().__init__() in the child',
      wrongCode: r'''class Manager(Employee):
    def __init__(self, name, salary, bonus):
        self.bonus = bonus   # parent __init__ never runs

m = Manager("Usman", 150000, 30000)
print(m.name)   # AttributeError''',
      correctCode: r'''class Manager(Employee):
    def __init__(self, name, salary, bonus):
        super().__init__(name, salary)  # set name, salary
        self.bonus = bonus

m = Manager("Usman", 150000, 30000)
print(m.name)   # Usman''',
      explanation: 'When a child defines its own __init__, the parent __init__ is NOT called automatically. Call super().__init__(...) so the parent attributes get created.',
    ),
    CommonMistake(
      title: 'Misspelling the method you want to override',
      wrongCode: r'''class Cat(Animal):
    def speek(self):        # typo - new method
        return "Meow"

print(Cat("Billo").speak())   # "..." from parent''',
      correctCode: r'''class Cat(Animal):
    def speak(self):        # exact same name
        return "Meow"

print(Cat("Billo").speak())   # Meow''',
      explanation: 'Overriding only works when the method name matches exactly. A typo creates a brand-new method and the parent version still runs.',
    ),
    CommonMistake(
      title: 'Using type() == instead of isinstance()',
      wrongCode: r'''m = Manager("Usman", 150000, 30000)
if type(m) == Employee:    # False for subclasses
    print("Is an employee")''',
      correctCode: r'''m = Manager("Usman", 150000, 30000)
if isinstance(m, Employee):  # True for children too
    print("Is an employee")''',
      explanation: 'type() checks the exact class only, so a Manager is not equal to Employee. isinstance() respects inheritance and is the correct check.',
    ),
  ],
  summary: [
    'class Child(Parent): makes Child inherit everything from Parent.',
    'Override a method by defining it again with the same name.',
    'Use super() to call the parent version, especially super().__init__().',
    'isinstance() checks class membership including parent classes.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main benefit of inheritance?',
      options: [
        'It makes code run faster',
        'It reuses parent code so children only write what is different',
        'It hides all attributes from other classes',
        'It replaces the need for functions',
      ],
      correctAnswerIndex: 1,
      hint: 'Think of the family recipe analogy.',
      explanation: 'Inheritance lets child classes reuse the parent\'s attributes and methods, removing duplicate code. It does not make code faster — it is about organisation and reuse.',
    ),
    QuizModel(
      question: 'What does super() do inside a child class method?',
      options: [
        'Creates a new parent object',
        'Deletes the parent method',
        'Calls the parent class version of a method',
        'Makes the method run twice',
      ],
      correctAnswerIndex: 2,
      hint: 'Recall how Manager reused Employee\'s __init__.',
      explanation: 'super() gives access to the parent class, so super().__init__(...) runs the parent constructor on the same object. It does not create a separate parent object.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''class Animal:
    def speak(self):
        return "..."

class Cat(Animal):
    def speak(self):
        return "Meow"

print(Cat().speak())''',
      options: ['...', 'Meow', 'None', 'AttributeError'],
      correctAnswerIndex: 1,
      hint: 'Which speak() does Python find first for a Cat?',
      explanation: 'Cat overrides speak(), so Python uses the child version and prints Meow. The parent\'s "..." would only be used if Cat did not define speak().',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''class A:
    def __init__(self):
        self.x = 1

class B(A):
    def __init__(self):
        super().__init__()
        self.y = 2

b = B()
print(b.x + b.y)''',
      options: ['2', '12', 'AttributeError', '3'],
      correctAnswerIndex: 3,
      hint: 'super().__init__() runs first and sets x.',
      explanation: 'super().__init__() runs A\'s constructor so b.x = 1, then B sets b.y = 2, giving 3. There is no AttributeError because the parent constructor was called.',
    ),
  ],
);

const TopicModel _p2t3 = TopicModel(
  id: 'p2_t3',
  title: 'Modules & Packages',
  estimatedMinutes: 20,
  content: '''A module is simply a .py file containing functions, classes and variables. A package is a folder of modules (usually with an __init__.py file). Instead of writing everything in one giant file, you split code into modules and import what you need.

Ways to import:
• import math — use it as math.sqrt(16)
• from math import sqrt — use sqrt(16) directly
• import numpy as np — give a short alias
• from my_package.helpers import clean_text — import from your own package

Python ships with a huge standard library (math, json, datetime, os, pathlib, random, collections). Third-party packages like requests are installed with pip install requests.

Yaad rakho: code under if __name__ == "__main__": only runs when you execute that file directly, not when another file imports it.''',
  analogy: 'Modules are like the separate drawers in a kitchen — spoons in one, knives in another. A package is the whole cupboard. When you cook, you open only the drawer you need instead of dumping everything on the counter.',
  whyImportant: '''Real projects have dozens of files, and every AI project depends on packages like openai, pandas and langchain. Knowing how imports, pip and __name__ work lets you organise your code and use the entire Python ecosystem.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Use standard library modules with the three common import styles.',
      code: r'''# Poora module import karo
import math
# Sirf ek function import karo
from datetime import date
# Alias ke saath import (short naam)
import random as rnd

# math module ka function - prefix ke saath
print(math.sqrt(49))          # 7.0
# pi constant bhi module mein hai
print(round(math.pi, 2))      # 3.14
# date seedha use karo - prefix nahi chahiye
print(date.today().year)      # e.g. 2026
# Alias se random number (1 se 6 tak dice)
print(rnd.randint(1, 6))
# dir() batata hai module mein kya kya hai
print(len(dir(math)) > 10)    # True''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Your own helper module',
      description: 'Save the first part as text_tools.py and the second as main.py in the same folder, then run python main.py.',
      code: r'''# ===== File 1: text_tools.py (apna module) =====
# Text ko saaf karne ka function
def clean(text):
    # Extra spaces hatao aur lowercase karo
    return " ".join(text.split()).lower()

# Words count karne ka function
def word_count(text):
    # split() words ki list deta hai
    return len(text.split())

# Yeh sirf tab chalega jab text_tools.py khud run ho
if __name__ == "__main__":
    # Quick self-test
    print(clean("  Hello   WORLD "))

# ===== File 2: main.py (module use karo) =====
# Apne module se functions import karo
from text_tools import clean, word_count

# User ka messy input
raw = "  Learning   PYTHON is   FUN  "
# clean() function use karo
tidy = clean(raw)
# Result print karo
print(tidy)               # learning python is fun
# Words gino
print(word_count(tidy))   # 4''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Naming your file the same as a module',
      wrongCode: r'''# File saved as random.py
import random
print(random.randint(1, 6))
# AttributeError: module 'random' has no attribute 'randint' ''',
      correctCode: r'''# File saved as dice_game.py
import random
print(random.randint(1, 6))''',
      explanation: 'Python looks in your current folder first, so a file called random.py hides the real random module. Never name your files after standard or installed modules (random, json, requests, openai).',
    ),
    CommonMistake(
      title: 'Forgetting the module prefix',
      wrongCode: r'''import math
print(sqrt(25))   # NameError: name 'sqrt' is not defined''',
      correctCode: r'''import math
print(math.sqrt(25))      # use the prefix

from math import sqrt
print(sqrt(25))           # or import the name directly''',
      explanation: 'import math only brings in the name math. Either write math.sqrt or use from math import sqrt.',
    ),
    CommonMistake(
      title: 'Using from module import *',
      wrongCode: r'''from math import *
from numpy import *   # silently overwrites names like sqrt
print(sqrt(16))''',
      correctCode: r'''import math
import numpy as np
print(math.sqrt(16), np.sqrt(16))''',
      explanation: 'Star imports dump every name into your file, can overwrite each other, and make it unclear where a function came from. Import explicitly.',
    ),
  ],
  summary: [
    'A module is a .py file; a package is a folder of modules.',
    'Use import x, from x import y, or import x as alias.',
    'Install third-party packages with pip install package-name.',
    'if __name__ == "__main__": runs only when the file is executed directly.',
    'Never name your file after an existing module.',
  ],
  quiz: [
    QuizModel(
      question: 'What is a Python module?',
      options: [
        'A folder of images',
        'A single .py file with code you can import',
        'A special kind of loop',
        'A compiled .exe program',
      ],
      correctAnswerIndex: 1,
      hint: 'You created text_tools.py and imported it.',
      explanation: 'Any .py file is a module that other files can import. A folder of modules is a package, not a module.',
    ),
    QuizModel(
      question: 'Why do we use if __name__ == "__main__": in a module?',
      options: [
        'To make the code run faster',
        'To install the module with pip',
        'To make the file private',
        'So test code runs only when the file is executed directly, not when imported',
      ],
      correctAnswerIndex: 3,
      hint: 'What is __name__ set to when a file is imported versus run?',
      explanation: 'When run directly, __name__ is "__main__"; when imported, it is the module name, so the block is skipped. It has nothing to do with speed or privacy.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import math
print(math.sqrt(16))''',
      options: ['4', '4.0', '16', 'NameError'],
      correctAnswerIndex: 1,
      hint: 'math.sqrt always returns a float.',
      explanation: 'math.sqrt returns a float, so the result is 4.0, not the int 4. There is no NameError because the math prefix is used.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''from collections import Counter
c = Counter("banana")
print(c["a"])''',
      options: ['1', '2', '3', '6'],
      correctAnswerIndex: 2,
      hint: 'Count the letter a in banana.',
      explanation: 'Counter counts each character, and "banana" contains three a characters, so it prints 3. 6 is the total length, not the count of a.',
    ),
  ],
);

const TopicModel _p2t4 = TopicModel(
  id: 'p2_t4',
  title: 'List Comprehensions',
  estimatedMinutes: 15,
  content: '''A list comprehension builds a new list in one readable line: [expression for item in iterable if condition]. It replaces the common pattern of creating an empty list, looping, and appending.

The pieces:
• expression — what to put in the new list (n * 2, name.upper())
• for item in iterable — the loop
• if condition — optional filter, keeps only matching items

You can also put if/else in the expression part: [x if x > 0 else 0 for x in nums]. The same idea works for dicts {k: v for ...} and sets {x for ...}.

Samjho aise: if your comprehension needs more than one line to understand, use a normal for loop instead — readability comes first.''',
  analogy: 'A list comprehension is like telling a shopkeeper in one sentence: "Give me every red apple, washed." Instead of picking each apple yourself, checking it, washing it and putting it in a bag step by step.',
  whyImportant: '''Comprehensions are used everywhere in data and AI code — cleaning text, filtering records, extracting fields from API responses. They are shorter, usually faster than manual loops, and you will see them constantly in other people's code.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Compare a normal loop with a comprehension, then add a filter.',
      code: r'''# Numbers ki list
nums = [1, 2, 3, 4, 5, 6]

# Purana tareeqa - loop + append
squares_loop = []
# Har number pe loop
for n in nums:
    # Square add karo
    squares_loop.append(n * n)

# Naya tareeqa - ek line mein (comprehension)
squares = [n * n for n in nums]
# Dono same hain
print(squares == squares_loop)       # True

# Filter ke saath - sirf even numbers
evens = [n for n in nums if n % 2 == 0]
# Result
print(evens)                         # [2, 4, 6]

# if/else expression mein - even/odd label
labels = ["even" if n % 2 == 0 else "odd" for n in nums[:3]]
# Result
print(labels)                        # ['odd', 'even', 'odd']''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Cleaning API data',
      description: 'Filter and reshape a list of user dicts, like data returned from an API.',
      code: r'''# API se aaya hua data (list of dicts)
users = [
    # Pehla user
    {"name": "  ali ", "city": "Lahore", "active": True},
    # Doosra user (inactive)
    {"name": "SARA", "city": "Karachi", "active": False},
    # Teesra user
    {"name": "usman", "city": "Lahore", "active": True},
]

# Sirf active users ke saaf naam
names = [u["name"].strip().title() for u in users if u["active"]]
# Result
print(names)          # ['Ali', 'Usman']

# Dict comprehension - naam se city ka map
city_of = {u["name"].strip().title(): u["city"] for u in users}
# Result
print(city_of["Sara"])  # Karachi

# Set comprehension - unique cities
cities = {u["city"] for u in users}
# sorted() se order fix karo
print(sorted(cities))   # ['Karachi', 'Lahore']''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Putting if/else in the wrong place',
      wrongCode: r'''nums = [-2, 3, -1]
fixed = [n for n in nums if n > 0 else 0]   # SyntaxError''',
      correctCode: r'''nums = [-2, 3, -1]
fixed = [n if n > 0 else 0 for n in nums]   # [0, 3, 0]''',
      explanation: 'A filter-only if goes at the end. When you need if/else (transforming every item), it goes BEFORE the for, as part of the expression.',
    ),
    CommonMistake(
      title: 'Using a comprehension just for side effects',
      wrongCode: r'''names = ["Ali", "Sara"]
[print(n) for n in names]   # builds a useless list of None''',
      correctCode: r'''names = ["Ali", "Sara"]
for n in names:
    print(n)''',
      explanation: 'Comprehensions are for building new lists. If you only want to do something (print, save) for each item, a normal for loop is clearer.',
    ),
    CommonMistake(
      title: 'Using () and expecting a list',
      wrongCode: r'''squares = (n * n for n in range(3))
print(squares)   # <generator object ...>''',
      correctCode: r'''squares = [n * n for n in range(3)]
print(squares)   # [0, 1, 4]''',
      explanation: 'Round brackets create a generator, not a tuple or list. Use square brackets for a list (or wrap with list()).',
    ),
  ],
  summary: [
    'Syntax: [expression for item in iterable if condition].',
    'Filter if goes at the end; if/else for transforming goes before for.',
    'Dict and set comprehensions use {} the same way.',
    'Prefer a normal loop when the comprehension gets hard to read.',
  ],
  quiz: [
    QuizModel(
      question: 'What does a list comprehension produce?',
      options: [
        'A new list',
        'A modified version of the original list in place',
        'A string',
        'A for loop that prints values',
      ],
      correctAnswerIndex: 0,
      hint: 'Look at the square brackets around it.',
      explanation: 'A list comprehension always builds and returns a brand-new list. The original list is not changed in place.',
    ),
    QuizModel(
      question: 'Where does a filtering if (with no else) go in a list comprehension?',
      options: [
        'Before the expression',
        'Between the expression and for',
        'At the end, after the for clause',
        'Filtering is not allowed',
      ],
      correctAnswerIndex: 2,
      hint: 'Recall [n for n in nums if n % 2 == 0].',
      explanation: 'A filter goes after the for clause. Only the if/else expression form goes before for — mixing these up causes a SyntaxError.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''nums = [1, 2, 3, 4, 5]
print([n * n for n in nums if n % 2 == 1])''',
      options: ['[1, 4, 9, 16, 25]', '[4, 16]', '[1, 3, 5]', '[1, 9, 25]'],
      correctAnswerIndex: 3,
      hint: 'Keep only odd numbers, then square them.',
      explanation: 'The filter keeps 1, 3 and 5 (odd), then each is squared to give [1, 9, 25]. [1, 3, 5] forgets the squaring step.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''words = ["hi", "hello", "hey"]
print({w: len(w) for w in words})''',
      options: [
        "{'hi': 2, 'hello': 5, 'hey': 3}",
        "['hi', 'hello', 'hey']",
        '[2, 5, 3]',
        "{2, 5, 3}",
      ],
      correctAnswerIndex: 0,
      hint: 'Curly braces with key: value make a dict.',
      explanation: 'The key: value form inside {} is a dict comprehension mapping each word to its length. {2, 5, 3} would be a set comprehension without keys.',
    ),
  ],
);

const TopicModel _p2t5 = TopicModel(
  id: 'p2_t5',
  title: 'Lambda Functions',
  estimatedMinutes: 15,
  content: '''A lambda is a small, anonymous (nameless) function written in one line: lambda arguments: expression. It automatically returns the value of the expression — no return keyword needed.

Lambdas shine when you pass a quick function to another function:
• sorted(items, key=lambda x: x["price"]) — custom sort order
• map(lambda x: x * 2, nums) — transform each item
• filter(lambda x: x > 0, nums) — keep matching items
• max(users, key=lambda u: u["age"]) — find the biggest by a field

Limits: a lambda can hold only ONE expression — no loops, no multiple statements, no assignments.

Yaad rakho: if the logic is more than a short expression, or you reuse it in many places, write a normal def function with a proper name.''',
  analogy: 'A lambda is like a sticky note instruction you hand to someone for a single job — "sort these by price". A def function is a full instruction manual you file away and reuse.',
  whyImportant: '''Sorting and filtering data by a custom rule is one of the most common tasks in real code — ranking search results, sorting products by price, picking the best model score. Lambdas make these one-liners and appear often in pandas and data pipelines.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Compare a def function with a lambda, then use lambdas with map and filter.',
      code: r'''# Normal function - naam ke saath
def double(x):
    # Value ko 2 se multiply karo
    return x * 2

# Wahi kaam lambda se (one-line function)
double_l = lambda x: x * 2
# Dono same result dete hain
print(double(4), double_l(4))        # 8 8

# Numbers ki list
nums = [5, -3, 8, -1, 2]
# map - har number ko square karo, list() se list banao
print(list(map(lambda n: n * n, nums)))      # [25, 9, 64, 1, 4]
# filter - sirf positive numbers rakho
print(list(filter(lambda n: n > 0, nums)))   # [5, 8, 2]
# Do arguments wala lambda
add = lambda a, b: a + b
# Result
print(add(3, 7))                     # 10''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Sorting products',
      description:
          'Sort and rank products from an online store using key=lambda.',
      code: r'''# Store ke products (list of dicts)
products = [
    # Har product ka naam, price, rating
    {"name": "Headphones", "price": 4500, "rating": 4.2},
    # Doosra product
    {"name": "Keyboard", "price": 2500, "rating": 4.7},
    # Teesra product
    {"name": "Mouse", "price": 1200, "rating": 3.9},
]

# Sasta pehle - price se sort karo
cheap_first = sorted(products, key=lambda p: p["price"])
# Sirf naam print karo
print([p["name"] for p in cheap_first])   # ['Mouse', 'Keyboard', 'Headphones']

# Best rated product - max with key
best = max(products, key=lambda p: p["rating"])
# Result
print(best["name"])                        # Keyboard

# Rating high se low (reverse=True)
by_rating = sorted(products, key=lambda p: p["rating"], reverse=True)
# Pehle do products
print([p["name"] for p in by_rating[:2]])  # ['Keyboard', 'Headphones']''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Trying to write multiple statements in a lambda',
      wrongCode: r'''process = lambda x: y = x * 2; return y   # SyntaxError''',
      correctCode: r'''process = lambda x: x * 2      # single expression

def process_full(x):           # use def for more logic
    y = x * 2
    return y + 1''',
      explanation: 'A lambda body must be a single expression and it returns that value automatically. For assignments, loops or multiple steps, write a def function.',
    ),
    CommonMistake(
      title: 'Printing map() or filter() directly',
      wrongCode: r'''nums = [1, 2, 3]
print(map(lambda n: n * 10, nums))   # <map object at 0x...>''',
      correctCode: r'''nums = [1, 2, 3]
print(list(map(lambda n: n * 10, nums)))   # [10, 20, 30]''',
      explanation: 'map() and filter() return lazy iterators, not lists. Wrap them in list() to see the values.',
    ),
    CommonMistake(
      title: 'Calling the function instead of passing it as key',
      wrongCode: r'''words = ["banana", "kiwi", "apple"]
print(sorted(words, key=len("x")))   # TypeError: 'int' object is not callable''',
      correctCode: r'''words = ["banana", "kiwi", "apple"]
print(sorted(words, key=len))                 # pass the function
print(sorted(words, key=lambda w: w[-1]))     # or a lambda''',
      explanation: 'key expects a function that Python calls on each item. Pass len or a lambda — not the result of calling a function.',
    ),
  ],
  summary: [
    'Syntax: lambda args: expression — returns the expression automatically.',
    'Best used inline with sorted, max, min, map and filter.',
    'Only one expression allowed — use def for anything bigger.',
    'Wrap map() and filter() in list() to see the results.',
  ],
  quiz: [
    QuizModel(
      question: 'Which statement about lambda functions is true?',
      options: [
        'They can contain loops and many statements',
        'They must use the return keyword',
        'They contain a single expression whose value is returned automatically',
        'They cannot take any arguments',
      ],
      correctAnswerIndex: 2,
      hint: 'Look at lambda x: x * 2 — is there a return?',
      explanation: 'A lambda is limited to one expression, and its value is returned implicitly. Writing return inside a lambda is actually a SyntaxError, and lambdas can take any number of arguments.',
    ),
    QuizModel(
      question: 'When should you prefer def over a lambda?',
      options: [
        'Never, lambdas are always better',
        'When the logic is complex or the function is reused in many places',
        'Only when sorting a list',
        'When the function takes exactly one argument',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about readability and naming.',
      explanation: 'Named def functions are easier to read, test and reuse, and they allow multiple statements. Lambdas are best for short throwaway logic, not for anything complex.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''square = lambda x: x ** 2
print(square(5))''',
      options: ['10', '25', '<function <lambda>>', '7'],
      correctAnswerIndex: 1,
      hint: '** means power.',
      explanation: 'x ** 2 squares the number, so square(5) returns 25. 10 would be x * 2, which is multiplication, not power.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''pairs = [("a", 3), ("b", 1), ("c", 2)]
result = sorted(pairs, key=lambda p: p[1])
print(result[0])''',
      options: ["('a', 3)", "('c', 2)", "('b', 1)", "'b'"],
      correctAnswerIndex: 2,
      hint: 'The sort uses the second item of each tuple, smallest first.',
      explanation: 'Sorting by p[1] orders the tuples by 1, 2, 3, so the first one is (\'b\', 1). (\'a\', 3) would be first only if sorting by the letter.',
    ),
  ],
);

const TopicModel _p2t6 = TopicModel(
  id: 'p2_t6',
  title: 'Decorators (basic)',
  estimatedMinutes: 25,
  content: '''A decorator is a function that takes another function and returns a new function that adds extra behaviour — without changing the original code. You apply it with the @ symbol above a function.

How it works step by step:
1. Define decorator(func) that receives the original function.
2. Inside, define wrapper(*args, **kwargs) that does something extra and calls func(*args, **kwargs).
3. Return wrapper (not wrapper()).
4. Writing @decorator above def greet is the same as greet = decorator(greet).

This works because in Python functions are objects — you can pass them around and return them like any value.

Yaad rakho: use @functools.wraps(func) on the wrapper so the decorated function keeps its original name and docstring.''',
  analogy: 'A decorator is like gift wrapping. The gift (your function) stays exactly the same inside, but the wrapping adds something extra around it — a card, a ribbon, or in code: logging, timing or a login check.',
  whyImportant: '''Decorators are everywhere in real Python: @app.get in FastAPI, @login_required in Django, @tool in LangChain agents, @lru_cache for caching. Understanding them means you can read framework code and add logging, timing or retries to any function in one line.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A simple decorator that prints a message before and after a function runs.',
      code: r'''# Decorator banao - yeh function leta hai
def announce(func):
    # Wrapper - asal function ke gird extra kaam
    def wrapper(*args, **kwargs):
        # Function se pehle
        print(f"Calling {func.__name__}...")
        # Asal function chalao aur result rakho
        result = func(*args, **kwargs)
        # Function ke baad
        print("Done!")
        # Result wapas do
        return result
    # Wrapper return karo (call nahi karna)
    return wrapper

# @ se decorator lagao
@announce
def add(a, b):
    # Simple addition
    return a + b

# add ab wrapper ke through chalega
print(add(2, 3))
# Output:
# Calling add...
# Done!
# 5''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Timing slow functions',
      description: 'Measure how long any function takes, useful for spotting slow API or model calls.',
      code: r'''# Time measure karne ke liye
import time
# Original naam/docstring bachane ke liye
from functools import wraps

# Timer decorator
def timer(func):
    # wraps se func ka naam preserve hota hai
    @wraps(func)
    def wrapper(*args, **kwargs):
        # Start time note karo
        start = time.perf_counter()
        # Asal function chalao
        result = func(*args, **kwargs)
        # Kitna waqt laga
        elapsed = time.perf_counter() - start
        # Report print karo
        print(f"{func.__name__} took {elapsed:.2f}s")
        # Result wapas do
        return result
    # Wrapper return karo
    return wrapper

# Slow function pe timer lagao
@timer
def fetch_report(pages):
    """Simulate a slow report download."""
    # Har page pe 0.2 second ka wait (fake slow work)
    time.sleep(pages * 0.2)
    # Kuch result wapas do
    return f"{pages} pages downloaded"

# Function call karo
print(fetch_report(3))         # fetch_report took 0.60s
# wraps ki wajah se naam sahi hai
print(fetch_report.__name__)   # fetch_report''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting to return the wrapper',
      wrongCode: r'''def announce(func):
    def wrapper():
        print("Calling...")
        return func()
    # missing: return wrapper

@announce
def hello():
    return "hi"

hello()   # TypeError: 'NoneType' object is not callable''',
      correctCode: r'''def announce(func):
    def wrapper():
        print("Calling...")
        return func()
    return wrapper          # return the function itself

@announce
def hello():
    return "hi"

print(hello())''',
      explanation: 'The decorator replaces your function with whatever it returns. Without return wrapper it returns None, so calling hello() fails.',
    ),
    CommonMistake(
      title: 'Not returning the result inside wrapper',
      wrongCode: r'''def announce(func):
    def wrapper(*args, **kwargs):
        print("Calling...")
        func(*args, **kwargs)     # result thrown away
    return wrapper

@announce
def add(a, b):
    return a + b

print(add(2, 3))   # None''',
      correctCode: r'''def announce(func):
    def wrapper(*args, **kwargs):
        print("Calling...")
        return func(*args, **kwargs)   # pass result back
    return wrapper''',
      explanation: 'If the wrapper does not return the original function\'s result, every decorated function silently returns None.',
    ),
    CommonMistake(
      title: 'Wrapper that does not accept arguments',
      wrongCode: r'''def announce(func):
    def wrapper():               # no parameters
        return func()
    return wrapper

@announce
def add(a, b):
    return a + b

add(2, 3)   # TypeError: wrapper() takes 0 positional arguments''',
      correctCode: r'''def announce(func):
    def wrapper(*args, **kwargs):     # accept anything
        return func(*args, **kwargs)  # forward everything
    return wrapper''',
      explanation: 'The wrapper replaces the original function, so it must accept the same arguments. *args, **kwargs makes a decorator work with any function.',
    ),
  ],
  summary: [
    'A decorator takes a function and returns a new function with extra behaviour.',
    '@decorator above def f is the same as f = decorator(f).',
    'Use wrapper(*args, **kwargs) and return func(*args, **kwargs).',
    'Always return wrapper, and add @functools.wraps(func) to keep the name.',
  ],
  quiz: [
    QuizModel(
      question: 'What does @timer above def load(): actually do?',
      options: [
        'It runs load() immediately once',
        'It deletes the original load function',
        'It imports the timer module',
        'It is the same as writing load = timer(load)',
      ],
      correctAnswerIndex: 3,
      hint: 'The @ syntax is just a shortcut for reassignment.',
      explanation: 'The @ syntax passes the function to the decorator and rebinds the name to the returned wrapper. It does not run the function at definition time; the wrapper runs only when you call load().',
    ),
    QuizModel(
      question: 'Why is functools.wraps used inside decorators?',
      options: [
        'To keep the original function name and docstring on the wrapper',
        'To make the function run faster',
        'To allow the function to accept arguments',
        'It is required or Python raises an error',
      ],
      correctAnswerIndex: 0,
      hint: 'Check what fetch_report.__name__ printed in the example.',
      explanation: 'Without wraps, the decorated function\'s __name__ becomes "wrapper", which confuses debugging and frameworks. It is optional (no error without it) and has nothing to do with speed or arguments.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def shout(func):
    def wrapper():
        return func().upper()
    return wrapper

@shout
def greet():
    return "hello"

print(greet())''',
      options: ['hello', 'HELLO', 'None', 'Hello'],
      correctAnswerIndex: 1,
      hint: 'The wrapper changes the returned text before giving it back.',
      explanation: 'greet is replaced by wrapper, which calls the original greet and applies .upper(), giving HELLO. "hello" would print only without the decorator.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def add_one(func):
    def wrapper(n):
        return func(n) + 1
    return wrapper

@add_one
def double(n):
    return n * 2

print(double(5))''',
      options: ['10', '12', '6', '11'],
      correctAnswerIndex: 3,
      hint:
          'First the original function runs, then the wrapper adds something.',
      explanation: 'The original double(5) returns 10, then the wrapper adds 1, giving 11. 12 would mean adding 1 before doubling, which is not the order here.',
    ),
  ],
);

const TopicModel _p2t7 = TopicModel(
  id: 'p2_t7',
  title: 'Working with APIs (requests library)',
  estimatedMinutes: 25,
  content: '''An API (Application Programming Interface) lets your program talk to another service over the internet. You send an HTTP request to a URL (an endpoint) and get back a response — usually JSON data.

Common HTTP methods:
• GET — read data (get a user, list posts)
• POST — send new data (create a post, ask an AI model a question)
• PUT / PATCH — update data
• DELETE — remove data

The requests library makes this easy: install it with pip install requests, then call requests.get(url, params=..., timeout=10). The response has .status_code (200 = OK, 404 = not found, 500 = server error), .json() to turn the body into Python dicts/lists, and .raise_for_status() to raise an error for bad status codes.

Yaad rakho: always pass timeout= so your program never hangs forever, and call raise_for_status() before trusting the data.''',
  analogy: 'An API is like a waiter in a restaurant. You (the program) give your order (request) to the waiter, the waiter takes it to the kitchen (server), and brings back your food (response). You never go into the kitchen yourself.',
  whyImportant: '''Every AI engineer works with APIs — OpenAI, weather, payments, GitHub, your own backend. The OpenAI SDK itself is just a friendly wrapper around HTTP requests. Knowing requests, status codes and error handling is the foundation for everything in later phases.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Fetch a public GitHub profile (no API key needed) and read fields from the JSON.',
      code: r'''# pip install requests
# requests library import karo
import requests

# GitHub ka public endpoint - koi key nahi chahiye
url = "https://api.github.com/users/octocat"
# GET request bhejo, 10 second timeout ke saath
response = requests.get(url, timeout=10)
# Agar 4xx/5xx error ho to exception raise karo
response.raise_for_status()

# Status code check karo (200 = OK)
print(response.status_code)          # 200
# JSON body ko Python dict mein badlo
user = response.json()
# Dict se fields nikalo
print(user["login"])                 # octocat
# Public repos ki ginti
print(user["public_repos"])
# .get() - key na ho to default value
print(user.get("bio") or "No bio")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Blog posts client',
      description: 'Read posts with query params and create a new post with POST, with proper error handling.',
      code: r'''# pip install requests
# requests import karo
import requests

# Fake REST API - practice ke liye free
BASE = "https://jsonplaceholder.typicode.com"

# Error handling ke liye try/except
try:
    # GET with params - URL becomes /posts?userId=1
    r = requests.get(f"{BASE}/posts", params={"userId": 1}, timeout=10)
    # Bad status pe error
    r.raise_for_status()
    # List of dicts milegi
    posts = r.json()
    # Kitne posts aaye
    print(f"User 1 has {len(posts)} posts")
    # Pehle post ka title
    print("First:", posts[0]["title"])

    # Naya post bhejne ke liye data
    new_post = {"title": "Hello API", "body": "Learning requests", "userId": 1}
    # POST request - json= dict ko JSON bana deta hai
    r2 = requests.post(f"{BASE}/posts", json=new_post, timeout=10)
    # Error check
    r2.raise_for_status()
    # 201 = Created
    print(r2.status_code, r2.json()["id"])   # 201 101
# Network, timeout ya HTTP errors sab yahan pakre jayenge
except requests.exceptions.RequestException as err:
    # Friendly error message
    print("API request failed:", err)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'No timeout on the request',
      wrongCode: r'''import requests
r = requests.get("https://api.github.com/users/octocat")
# can hang forever if the server never answers''',
      correctCode: r'''import requests
r = requests.get("https://api.github.com/users/octocat", timeout=10)''',
      explanation: 'By default requests waits forever. Always pass timeout= (in seconds) so a slow or dead server cannot freeze your program.',
    ),
    CommonMistake(
      title: 'Not checking the status before using the data',
      wrongCode: r'''r = requests.get("https://api.github.com/users/no-such-user-xyz-123", timeout=10)
user = r.json()
print(user["login"])   # KeyError - the body is an error message''',
      correctCode: r'''r = requests.get("https://api.github.com/users/no-such-user-xyz-123", timeout=10)
r.raise_for_status()   # raises HTTPError for 404
user = r.json()
print(user["login"])''',
      explanation: 'A 404 or 500 response still has a body, so your code continues with the wrong data. raise_for_status() stops early with a clear HTTPError.',
    ),
    CommonMistake(
      title: 'Forgetting the parentheses on .json()',
      wrongCode: r'''r = requests.get("https://jsonplaceholder.typicode.com/todos/1", timeout=10)
data = r.json
print(data["title"])   # TypeError: 'method' object is not subscriptable''',
      correctCode: r'''r = requests.get("https://jsonplaceholder.typicode.com/todos/1", timeout=10)
data = r.json()        # call the method
print(data["title"])''',
      explanation: '.json is a method. Without () you get the method object itself instead of the parsed dict.',
    ),
  ],
  summary: [
    'APIs exchange data over HTTP; GET reads, POST sends new data.',
    'Use requests.get/post with params= or json= and always timeout=.',
    'Call raise_for_status() and then .json() to get Python data.',
    'Catch requests.exceptions.RequestException for network errors.',
  ],
  quiz: [
    QuizModel(
      question: 'What does a status code of 404 mean?',
      options: [
        'The request succeeded',
        'A new resource was created',
        'The requested resource was not found',
        'The server crashed',
      ],
      correctAnswerIndex: 2,
      hint: 'You have probably seen "404 Page Not Found" in a browser.',
      explanation: '4xx codes are client errors, and 404 specifically means the resource does not exist. Server crashes are 5xx codes like 500, and success is 200 or 201.',
    ),
    QuizModel(
      question: 'Why should you pass timeout= to requests.get()?',
      options: [
        'To make the response arrive faster',
        'So the program does not hang forever if the server does not respond',
        'It is needed to parse JSON',
        'To retry the request automatically',
      ],
      correctAnswerIndex: 1,
      hint: 'What is the default waiting time in requests?',
      explanation: 'Without a timeout, requests can wait indefinitely for a response. A timeout raises an error after the limit instead — it does not speed anything up or retry.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No network call is made — it only builds the URL.)',
      code: r'''import requests

req = requests.Request(
    "GET",
    "https://api.github.com/search/repositories",
    params={"q": "python"},
).prepare()
print(req.url)''',
      options: [
        'https://api.github.com/search/repositories',
        'https://api.github.com/search/repositories?q=python',
        'https://api.github.com/search/repositories/python',
        "{'q': 'python'}",
      ],
      correctAnswerIndex: 1,
      hint: 'params= becomes the query string after a ?.',
      explanation: 'requests encodes params as a query string, so the URL ends with ?q=python. It does not add the value as a path segment like /python.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''# Pretend this dict came from response.json()
data = {"name": "Ali", "skills": ["python", "sql", "git"]}
print(len(data["skills"]), data["skills"][1])''',
      options: ['3 python', '2 sql', '3 sql', '3 git'],
      correctAnswerIndex: 2,
      hint: 'List indexes start at 0.',
      explanation: 'The skills list has 3 items and index 1 is the second item, "sql". "python" is at index 0, which is the common off-by-one mistake.',
    ),
  ],
);

const TopicModel _p2t8 = TopicModel(
  id: 'p2_t8',
  title: 'JSON Handling',
  estimatedMinutes: 20,
  content: '''JSON (JavaScript Object Notation) is the most popular text format for exchanging data between programs — APIs, config files and AI model responses all use it. It looks very similar to Python dicts and lists.

Python's built-in json module converts between the two:
• json.loads(text) — JSON string to Python object
• json.dumps(obj) — Python object to JSON string
• json.load(file) — read JSON from a file
• json.dump(obj, file) — write JSON to a file

Type mapping: dict to object, list to array, str to string, True/False to true/false, None to null.

Yaad rakho: JSON keys and strings MUST use double quotes. Use indent=2 for readable output and ensure_ascii=False to keep Urdu or emoji text as-is.''',
  analogy: 'JSON is like a universal shipping box. Python, JavaScript and Java each pack their data differently, but they all agree on this box format, so any of them can open a box sent by another.',
  whyImportant: '''Every API response you get (GitHub, OpenAI, weather) is JSON, and LLMs are often asked to return JSON for structured output. Saving chat history, settings or results to disk is also usually done in JSON, so you will use this module daily.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Convert a JSON string to a dict and back again.',
      code: r'''# Built-in module - pip ki zaroorat nahi
import json

# JSON text (jaise API se aata hai)
text = '{"name": "Ali", "age": 21, "is_student": true, "city": null}'
# loads - string ko dict banao
data = json.loads(text)
# Ab yeh normal Python dict hai
print(type(data))           # <class 'dict'>
# true -> True, null -> None
print(data["is_student"], data["city"])   # True None

# Dict mein change karo
data["age"] += 1
# dumps - dict ko JSON string banao (indent se readable)
pretty = json.dumps(data, indent=2)
# Formatted JSON print karo
print(pretty)''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Saving chatbot history',
      description: 'Save a conversation to a file and load it back later, keeping Urdu text readable.',
      code: r'''# json aur file path ke liye modules
import json
from pathlib import Path

# File ka naam
history_file = Path("chat_history.json")

# Conversation - list of dicts (jaise LLM messages)
messages = [
    # User ka sawal
    {"role": "user", "content": "Assalam o Alaikum!"},
    # Bot ka jawab (Urdu text bhi)
    {"role": "assistant", "content": "وعلیکم السلام! How can I help?"},
]

# File mein likho - utf-8 encoding zaroori
with history_file.open("w", encoding="utf-8") as f:
    # ensure_ascii=False se Urdu sahi dikhega
    json.dump(messages, f, ensure_ascii=False, indent=2)

# Baad mein file se wapas parho
with history_file.open("r", encoding="utf-8") as f:
    # load - file se Python list
    loaded = json.load(f)

# Kitne messages save hue
print(len(loaded))                  # 2
# Aakhri message ka role
print(loaded[-1]["role"])           # assistant
# .get() se safe access - key na ho to default
print(loaded[0].get("time", "no timestamp"))   # no timestamp''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using single quotes in JSON text',
      wrongCode: r'''import json
data = json.loads("{'name': 'Ali'}")
# json.decoder.JSONDecodeError: Expecting property name enclosed in double quotes''',
      correctCode: r'''import json
data = json.loads('{"name": "Ali"}')
print(data["name"])''',
      explanation: 'JSON requires double quotes for keys and strings. A Python dict printed with single quotes is NOT valid JSON — use json.dumps to create proper JSON.',
    ),
    CommonMistake(
      title: 'Mixing up load/loads and dump/dumps',
      wrongCode: r'''import json
with open("data.json", encoding="utf-8") as f:
    data = json.loads(f)   # TypeError: expects str, not file''',
      correctCode: r'''import json
with open("data.json", encoding="utf-8") as f:
    data = json.load(f)    # load = from a file''',
      explanation: 'The "s" means string: loads/dumps work with strings, load/dump work with files.',
    ),
    CommonMistake(
      title: 'Assuming every key exists',
      wrongCode: r'''user = {"name": "Sara"}
print(user["email"])   # KeyError: 'email' ''',
      correctCode: r'''user = {"name": "Sara"}
print(user.get("email", "not provided"))''',
      explanation: 'API and file data often has missing fields. Use .get(key, default) to avoid crashing on a missing key.',
    ),
  ],
  summary: [
    'JSON is a text format for data, very similar to Python dicts and lists.',
    'loads/dumps work with strings; load/dump work with files.',
    'true/false/null in JSON become True/False/None in Python.',
    'JSON needs double quotes; use indent=2 and ensure_ascii=False when saving.',
  ],
  quiz: [
    QuizModel(
      question: 'What does json.dumps() do?',
      options: [
        'Reads JSON from a file',
        'Converts a Python object into a JSON string',
        'Deletes a JSON file',
        'Converts a JSON string into a Python dict',
      ],
      correctAnswerIndex: 1,
      hint: 'The "s" stands for string, and "dump" means sending data out.',
      explanation: 'dumps serialises a Python object into a JSON-formatted string. Converting a JSON string into a dict is the opposite direction, which is loads.',
    ),
    QuizModel(
      question: 'Which of these is valid JSON?',
      options: [
        "{'city': 'Lahore'}",
        '{"active": True}',
        '{"city": "Lahore", "active": true}',
        '{city: "Lahore"}',
      ],
      correctAnswerIndex: 2,
      hint: 'JSON uses double quotes everywhere and lowercase booleans.',
      explanation: 'Valid JSON needs double-quoted keys and strings and lowercase true/false. True with a capital T is Python syntax, and unquoted or single-quoted keys are invalid.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import json
text = '{"name": "Ali", "age": 21}'
data = json.loads(text)
print(data["age"] + 1)''',
      options: ['211', '22', 'TypeError', '"22"'],
      correctAnswerIndex: 1,
      hint: 'Is 21 inside the JSON a string or a number?',
      explanation: 'In the JSON, 21 has no quotes, so loads turns it into the int 21, and 21 + 1 = 22. "211" would only happen with string concatenation.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import json
print(json.dumps({"ok": True, "items": None}))''',
      options: [
        "{'ok': True, 'items': None}",
        '{"ok": True, "items": None}',
        '{"ok": "true", "items": "null"}',
        '{"ok": true, "items": null}',
      ],
      correctAnswerIndex: 3,
      hint: 'dumps converts Python values to their JSON equivalents.',
      explanation: 'dumps converts True to true and None to null with double-quoted keys. The single-quoted version is how print() shows a Python dict, not JSON.',
    ),
  ],
);

const PhaseModel phase2 = PhaseModel(
  id: 2,
  title: 'Python Intermediate',
  description: 'Write professional code with OOP, modules, comprehensions, lambdas, decorators, APIs and JSON.',
  icon: Icons.layers_rounded,
  topics: [_p2t1, _p2t2, _p2t3, _p2t4, _p2t5, _p2t6, _p2t7, _p2t8],
);
