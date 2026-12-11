import '../../domain/models/daily_challenge.dart';

/// Hand-written questions for the Code Reading and Bug Fix daily challenges.
class ChallengeBank {
  ChallengeBank._();

  /// "What does this code print?" questions. Every answer was checked by
  /// running the snippet with Python 3.
  static const List<ChallengeQuestion> codeReading = [
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
x = 5
y = x
x = x + 3
print(x, y)''',
      options: ['8 8', '8 5', '5 5', '8 3'],
      correctIndex: 1,
      explanation: 'y = x copies the value 5 into y. Changing x afterwards does not change y.',
      topicId: 'p1_t1',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
word = "Python"
print(word[1:4])
print(word[-2:])''',
      options: ['Pyt\non', 'ytho\non', 'yth\nho', 'yth\non'],
      correctIndex: 3,
      explanation: 'Slices include the start index but stop before the end index, so [1:4] is "yth". [-2:] takes the last two characters.',
      topicId: 'p1_t3',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
nums = [1, 2, 3]
nums.append(4)
nums.insert(0, 0)
print(nums[-1], len(nums))''',
      options: ['4 5', '3 5', '4 4', '0 5'],
      correctIndex: 0,
      explanation: 'The list becomes [0, 1, 2, 3, 4]. Index -1 is the last item (4) and the length is 5.',
      topicId: 'p1_t4',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
ages = {"ali": 20, "sara": 25}
print(ages.get("zain", 0) + ages["sara"])''',
      options: ['KeyError', 'None', '25', '0'],
      correctIndex: 2,
      explanation: 'get() returns the default 0 for a missing key instead of raising an error, so the result is 0 + 25.',
      topicId: 'p1_t6',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
scores = {"a": 1, "b": 2, "c": 3}
total = 0
for key, value in scores.items():
    if value > 1:
        total += value
print(total)''',
      options: ['6', '3', '5', '2'],
      correctIndex: 2,
      explanation: 'items() gives (key, value) pairs. Only the values 2 and 3 are greater than 1, so total = 5.',
      topicId: 'p1_t6',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
total = 0
for i in range(1, 5):
    total += i
print(total)''',
      options: ['10', '15', '9', '4'],
      correctIndex: 0,
      explanation: 'range(1, 5) gives 1, 2, 3, 4 (the end is excluded), and 1 + 2 + 3 + 4 = 10.',
      topicId: 'p1_t7',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
def greet(name, greeting="Hello"):
    return f"{greeting}, {name}!"

print(greet("Ali"))
print(greet("Sara", "Hi"))''',
      options: [
        'Hello, Ali!\nHello, Sara!',
        'Ali, Hello!\nSara, Hi!',
        'TypeError',
        'Hello, Ali!\nHi, Sara!',
      ],
      correctIndex: 3,
      explanation: 'The default "Hello" is used only when no greeting is passed. The second call passes "Hi", which replaces it.',
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
nums = [1, 2, 3, 4, 5, 6]
evens = [n * n for n in nums if n % 2 == 0]
print(evens)''',
      options: [
        '[2, 4, 6]',
        '[4, 16, 36]',
        '[1, 9, 25]',
        '[1, 4, 9, 16, 25, 36]',
      ],
      correctIndex: 1,
      explanation: 'The if keeps only the even numbers (2, 4, 6), and n * n squares each one.',
      topicId: 'p2_t4',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
a = {1, 2, 3, 3, 2}
b = {3, 4}
print(len(a), a & b)''',
      options: ['5 {3}', '3 {3}', '3 {1, 2, 3, 4}', '3 {4}'],
      correctIndex: 1,
      explanation: 'Sets remove duplicates, so a is {1, 2, 3} with length 3. The & operator gives the items in both sets: {3}.',
      topicId: 'p1_t5',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
a, b = 1, 2
a, b = b, a + b
print(a, b)''',
      options: ['2 4', '2 2', '1 3', '2 3'],
      correctIndex: 3,
      explanation: 'The right side is evaluated first using the old values (b = 2, a + b = 3), then both are assigned at once.',
      topicId: 'p1_t5',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
print(17 // 5, 17 % 5)
print(-7 // 2)''',
      options: ['3 2\n-4', '3 2\n-3', '3.4 2\n-4', '3 2\n-3.5'],
      correctIndex: 0,
      explanation: '// is floor division: 17 // 5 is 3 with remainder 2. Floor rounds down, so -7 // 2 is -4, not -3.',
      topicId: 'p1_t2',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
a = True
b = False
print(a and not b, a or b and False)
print(0 or "default")''',
      options: [
        'True False\ndefault',
        'False True\n0',
        'True True\ndefault',
        'True True\nTrue',
      ],
      correctIndex: 2,
      explanation: 'and binds tighter than or, so a or (b and False) is True. or returns the first truthy value, so 0 or "default" gives "default".',
      topicId: 'p1_t1',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
names = ["zara", "Ali", "bob"]
print(sorted(names))
print(len(names[0]))''',
      options: [
        '[\'Ali\', \'bob\', \'zara\']\n3',
        '[\'bob\', \'zara\', \'Ali\']\n4',
        '[\'Ali\', \'bob\', \'zara\']\n4',
        '[\'zara\', \'bob\', \'Ali\']\n4',
      ],
      correctIndex: 2,
      explanation: 'Uppercase letters sort before lowercase, so "Ali" comes first. sorted() returns a new list, so names[0] is still "zara" (length 4).',
      topicId: 'p1_t4',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
s = "  Hello World  "
print(s.strip().lower().replace("o", "0"))
print(s.count("l"))''',
      options: [
        'hell0 w0rld\n3',
        'Hell0 W0rld\n3',
        'hell0 w0rld\n2',
        'hello world\n3',
      ],
      correctIndex: 0,
      explanation: 'The methods run left to right: strip spaces, make lowercase, then replace every "o" with "0". Strings are immutable, so s still has three "l"s.',
      topicId: 'p1_t3',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
a = [1, 2, 3]
b = a
b.append(4)
c = a[:]
c.append(5)
print(a)''',
      options: ['[1, 2, 3]', '[1, 2, 3, 4, 5]', '[1, 2, 3, 5]', '[1, 2, 3, 4]'],
      correctIndex: 3,
      explanation: 'b = a makes b point to the same list, so appending to b changes a. a[:] makes a copy, so appending to c does not.',
      topicId: 'p1_t4',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
def add_item(item, items=[]):
    items.append(item)
    return items

add_item("a")
print(add_item("b"))''',
      options: ['[\'b\']', '[\'a\', \'b\']', '[\'a\']', '[\'b\', \'a\']'],
      correctIndex: 1,
      explanation: 'The default list is created once, when the function is defined, so every call without items shares the same list.',
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
x = 10

def change():
    x = 20
    return x

print(change(), x)''',
      options: ['20 20', '20 10', '10 10', 'UnboundLocalError'],
      correctIndex: 1,
      explanation: 'Assigning x inside the function creates a new local variable. The global x stays 10.',
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
fruits = ["apple", "banana", "cherry"]
for i, fruit in enumerate(fruits, start=1):
    if i == 2:
        print(i, fruit)''',
      options: ['2 cherry', '1 banana', '1 apple', '2 banana'],
      correctIndex: 3,
      explanation: 'enumerate with start=1 numbers the items 1, 2, 3, so number 2 is "banana".',
      topicId: 'p1_t7',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
names = ["Ali", "Sara", "Zain"]
marks = [80, 95]
for n, m in zip(names, marks):
    print(f"{n}: {m}")''',
      options: [
        'Ali: 80\nSara: 95',
        'Ali: 80\nSara: 95\nZain: None',
        'ValueError',
        'Ali: 80\nSara: 95\nZain: 0',
      ],
      correctIndex: 0,
      explanation: 'zip stops at the shortest list, so "Zain" is skipped without an error.',
      topicId: 'p1_t7',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
def safe_div(a, b):
    try:
        return a / b
    except ZeroDivisionError:
        return "oops"
    finally:
        print("done")
print(safe_div(6, 0))''',
      options: ['oops\ndone', 'oops', 'done\noops', 'ZeroDivisionError'],
      correctIndex: 2,
      explanation: 'The finally block runs before the function actually returns, so "done" prints first. Then the returned "oops" is printed.',
      topicId: 'p1_t10',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
class Dog:
    sound = "Woof"
    def __init__(self, name):
        self.name = name
    def speak(self):
        return f"{self.name} says {self.sound}"

print(Dog("Rex").speak())''',
      options: [
        'Dog says Woof',
        'Rex says sound',
        'Rex says Woof',
        'TypeError',
      ],
      correctIndex: 2,
      explanation: 'self.name is the instance attribute "Rex". self.sound finds the class attribute "Woof" because the instance has none of its own.',
      topicId: 'p2_t1',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
def total(*args):
    return sum(args), len(args)

print(total(1, 2, 3))
print(total())''',
      options: [
        '(6, 3)\n(0, 0)',
        '6 3\n0 0',
        '(6, 3)\nTypeError',
        '[6, 3]\n[0, 0]',
      ],
      correctIndex: 0,
      explanation: '*args collects the arguments into a tuple (empty if none are passed). Returning two values gives a tuple, which prints with parentheses.',
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
nums = [1, 2, 3, 4, 5]
doubled = list(map(lambda n: n * 2, nums))
big = list(filter(lambda n: n > 5, doubled))
print(big)''',
      options: ['[3, 4, 5]', '[2, 4, 6, 8, 10]', '[8, 10]', '[6, 8, 10]'],
      correctIndex: 3,
      explanation: 'map doubles every number to [2, 4, 6, 8, 10], then filter keeps only the values greater than 5.',
      topicId: 'p2_t5',
    ),
    ChallengeQuestion(
      prompt: 'What does this code print?',
      code: r'''
price = 49.5
qty = 3
print(f"Total: {price * qty:.2f}")
print(f"{'Hi':>5}|")''',
      options: [
        'Total: 148.5\n   Hi|',
        'Total: 148.50\n   Hi|',
        'Total: 148.50\nHi   |',
        'Total: 148.50\n{\'Hi\':>5}|',
      ],
      correctIndex: 1,
      explanation: ':.2f always shows two decimal places, and :>5 right-aligns the text in a field 5 characters wide.',
      topicId: 'p1_t3',
    ),
  ];

  /// "Spot the bug and pick the right fix" questions.
  static const List<ChallengeQuestion> bugFix = [
    ChallengeQuestion(
      prompt: 'This loop should print the numbers 1 to 5, but it stops at 4. Which fix is correct?',
      code: r'''
for i in range(1, 5):
    print(i)''',
      options: [
        'for i in range(5):',
        'for i in range(0, 5):',
        'for i in range(1, 6):',
        'for i in range(1, 5, 1):',
      ],
      correctIndex: 2,
      explanation: 'range() stops before its end value, so to include 5 the end must be 6.',
      optionsAreCode: true,
      topicId: 'p1_t7',
    ),
    ChallengeQuestion(
      prompt: 'This check should print "Admin" when role is "admin", but it is a SyntaxError. Which fix is correct?',
      code: r'''
role = "admin"
if role = "admin":
    print("Admin")''',
      options: [
        'if role := "admin":',
        'if (role = "admin"):',
        'if role == "admin":',
        'if role is = "admin":',
      ],
      correctIndex: 2,
      explanation: '= assigns a value; == compares two values. The := version runs but is always true because it assigns instead of comparing.',
      optionsAreCode: true,
    ),
    ChallengeQuestion(
      prompt: 'This function should return the square of n, but print shows None. Which line should be added at the end of the function?',
      code: r'''
def square(n):
    result = n * n

print(square(4))''',
      options: [
        '    return result',
        '    print(result)',
        '    yield result',
        '    result = result',
      ],
      correctIndex: 0,
      explanation: 'A function without a return statement returns None. Printing inside the function does not give the caller a value.',
      optionsAreCode: true,
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'This code should remove all even numbers, but it prints [1, 2, 3]. Which fix is correct?',
      code: r'''
nums = [1, 2, 2, 3, 4]
for n in nums:
    if n % 2 == 0:
        nums.remove(n)
print(nums)''',
      options: [
        'nums = [n for n in nums if n % 2 == 0]',
        'nums = [n % 2 != 0 for n in nums]',
        'nums = nums.remove(2)',
        'nums = [n for n in nums if n % 2 != 0]',
      ],
      correctIndex: 3,
      explanation: 'Removing items from a list while looping over it makes the loop skip elements. Building a new list with a comprehension avoids this.',
      optionsAreCode: true,
      topicId: 'p2_t4',
    ),
    ChallengeQuestion(
      prompt: 'This line should print "I am 25 years old", but it raises a TypeError. Which fix is correct?',
      code: r'''
age = 25
print("I am " + age + " years old")''',
      options: [
        'print("I am " + int(age) + " years old")',
        'print("I am " + str(age) + " years old")',
        'print("I am " + age.str() + " years old")',
        'print("I am " + [age] + " years old")',
      ],
      correctIndex: 1,
      explanation: 'Python will not add a str and an int. str(age) converts the number to text first (an f-string would also work).',
      optionsAreCode: true,
      topicId: 'p1_t3',
    ),
    ChallengeQuestion(
      prompt: 'This should print 0 when a fruit is not in stock, but it raises a KeyError. Which fix is correct?',
      code: r'''
stock = {"apple": 5, "mango": 2}
fruit = "banana"
print(stock[fruit])''',
      options: [
        'print(stock.get(0, fruit))',
        'print(stock.get(fruit, 0))',
        'print(stock[fruit] or 0)',
        'print(stock.fruit)',
      ],
      correctIndex: 1,
      explanation: 'dict.get(key, default) returns the default when the key is missing instead of raising KeyError. The key comes first, the default second.',
      optionsAreCode: true,
      topicId: 'p1_t6',
    ),
    ChallengeQuestion(
      prompt: 'This should print "Pass" for marks of 50 or more and "Fail" otherwise, but for 75 it prints both. Which replacement for the last line is correct?',
      code: r'''
marks = 75
if marks >= 50:
    print("Pass")
print("Fail")''',
      options: [
        '    print("Fail")',
        'elif marks >= 50:\n    print("Fail")',
        'if marks <= 50:\n    print("Fail")',
        'else:\n    print("Fail")',
      ],
      correctIndex: 3,
      explanation: 'The last print is not indented, so it always runs. Putting it under else makes it run only when the if condition is false.',
      optionsAreCode: true,
    ),
    ChallengeQuestion(
      prompt: 'Each call should return a new list with just one tag, but the second call returns [\'a\', \'b\']. Which fix is correct?',
      code: r'''
def add_tag(tag, tags=[]):
    tags.append(tag)
    return tags

print(add_tag("a"))
print(add_tag("b"))''',
      options: [
        'def add_tag(tag, tags=None):\n    tags = [] if tags is None else tags',
        'def add_tag(tag, tags=list()):',
        'def add_tag(tag, tags=()):',
        'def add_tag(tag, tags={}):',
      ],
      correctIndex: 0,
      explanation: 'A default value is created only once, so a list default is shared between calls. Use None and create a new list inside the function.',
      optionsAreCode: true,
      topicId: 'p1_t8',
    ),
    ChallengeQuestion(
      prompt: 'This function should return the exact average (2.5 here), but it returns 2. Which fix is correct?',
      code: r'''
def average(nums):
    return sum(nums) // len(nums)

print(average([1, 2, 3, 4]))''',
      options: [
        '    return float(sum(nums) // len(nums))',
        '    return int(sum(nums) / len(nums))',
        '    return sum(nums) / len(nums)',
        '    return sum(nums) % len(nums)',
      ],
      correctIndex: 2,
      explanation: '// is floor division and drops the decimal part. / is true division and returns 2.5.',
      optionsAreCode: true,
      topicId: 'p1_t2',
    ),
    ChallengeQuestion(
      prompt: 'Calling c.increment() raises "TypeError: takes 0 positional arguments but 1 was given". Which fix is correct?',
      code: r'''
class Counter:
    def __init__(self):
        self.count = 0
    def increment():
        self.count += 1

c = Counter()
c.increment()''',
      options: [
        '    def increment(count):',
        '    def increment(self.count):',
        '    def increment(self):',
        '    def increment(c):\n        c.count += 1\n        self.count += 1',
      ],
      correctIndex: 2,
      explanation: 'Python passes the object itself as the first argument of every method, so the method must accept it, by convention named self.',
      optionsAreCode: true,
      topicId: 'p2_t1',
    ),
    ChallengeQuestion(
      prompt: 'main() should print 42, but it prints <coroutine object get_data ...>. Which fix is correct?',
      code: r'''
import asyncio
async def get_data():
    return 42
async def main():
    result = get_data()
    print(result)
asyncio.run(main())''',
      options: [
        '    result = await get_data()',
        '    result = async get_data()',
        '    await result = get_data()',
        '    result = get_data().result()',
      ],
      correctIndex: 0,
      explanation: 'Calling an async function only creates a coroutine. You must await it to run it and get its return value.',
      optionsAreCode: true,
    ),
    ChallengeQuestion(
      prompt: 'This query is open to SQL injection (and breaks on names like O\'Brien). Which fix is correct?',
      code: r'''
import sqlite3
conn = sqlite3.connect("shop.db")
name = input("Name: ")
conn.execute(f"SELECT * FROM users WHERE name = '{name}'")''',
      options: [
        'conn.execute("SELECT * FROM users WHERE name = ?", name)',
        'conn.execute("SELECT * FROM users WHERE name = \'%s\'" % name)',
        'conn.execute("SELECT * FROM users WHERE name = \'" + name + "\'")',
        'conn.execute("SELECT * FROM users WHERE name = ?", (name,))',
      ],
      correctIndex: 3,
      explanation: 'A ? placeholder lets sqlite3 pass the value safely, separate from the SQL text. The parameters must be a tuple, so a single value needs (name,).',
      optionsAreCode: true,
      topicId: 'p3_t2',
    ),
    ChallengeQuestion(
      prompt: 'This loop should print 1 to 5, but it runs forever. Which line should be added at the end?',
      code: r'''
count = 1
while count <= 5:
    print(count)''',
      options: [
        'count += 1',
        '    count += 1',
        '    count =+ 1',
        '    count + 1',
      ],
      correctIndex: 1,
      explanation: 'The counter must change inside the loop body (indented) or the condition stays true forever. =+ 1 just sets count to 1 again.',
      optionsAreCode: true,
      topicId: 'p1_t7',
    ),
    ChallengeQuestion(
      prompt: 'The file is never closed, so the text may not be saved. Which fix is correct?',
      code: r'''
f = open("notes.txt", "w")
f.write("Hello")''',
      options: [
        'with open("notes.txt", "r") as f:\n    f.write("Hello")',
        'with open("notes.txt", "w") as f:\n    f.write("Hello")',
        'with open("notes.txt", "w"):\n    f.write("Hello")',
        'f = open("notes.txt", "w")\nf.close(f.write)',
      ],
      correctIndex: 1,
      explanation: 'A with block closes the file automatically, even if an error happens. The file must be opened in "w" mode and bound with as f.',
      optionsAreCode: true,
      topicId: 'p1_t9',
    ),
    ChallengeQuestion(
      prompt: 'value == None works here, but == can be overridden (NumPy arrays, for example, compare element by element). Which is the correct, idiomatic check?',
      code: r'''
def describe(value=None):
    if value == None:
        return "missing"
    return "ok"''',
      options: [
        '    if not value:',
        '    if value is \'None\':',
        '    if value = None:',
        '    if value is None:',
      ],
      correctIndex: 3,
      explanation: 'None is a single object, so is None checks identity and cannot be fooled. not value would wrongly treat 0 and "" as missing.',
      optionsAreCode: true,
      topicId: 'p1_t1',
    ),
    ChallengeQuestion(
      prompt: 'This should print each index with its name (0 Ali, 1 Sara, 2 Zain), but it raises IndexError. Which fix is correct?',
      code: r'''
names = ["Ali", "Sara", "Zain"]
for i in range(len(names)):
    print(i, names[i + 1])''',
      options: [
        '    print(i, names[i])',
        '    print(i, names[i - 1])',
        '    print(i + 1, names[i + 1])',
        '    print(i, names[len(names)])',
      ],
      correctIndex: 0,
      explanation: 'range(len(names)) already gives the valid indexes 0, 1, 2. Adding 1 goes past the end on the last item.',
      optionsAreCode: true,
      topicId: 'p1_t7',
    ),
  ];
}
