import '../../domain/models/glossary_term.dart';

/// Python / AI glossary (alphabetical).
class GlossaryData {
  GlossaryData._();

  static const List<GlossaryTerm> terms = [
    GlossaryTerm(
      id: 'agent',
      term: 'Agent',
      definition: 'An AI program that uses an LLM to decide which steps to take and which tools to call to finish a goal on its own.',
      example: 'Like an assistant who reads your request, searches the web, uses a calculator, then gives you the final answer.',
      phaseId: 8,
      topicId: 'p8_t1',
      aliases: ['ai agent', 'autonomous agent', 'tool use', 'react'],
    ),
    GlossaryTerm(
      id: 'algorithm',
      term: 'Algorithm',
      definition: 'A clear, step-by-step set of instructions for solving a problem or doing a task.',
      example: r'''nums = [4, 9, 2]
biggest = nums[0]
for n in nums:
    if n > biggest:
        biggest = n
print(biggest)  # 9''',
      exampleIsCode: true,
      phaseId: 10,
      topicId: 'p10_t6',
      aliases: ['algo', 'steps', 'logic'],
    ),
    GlossaryTerm(
      id: 'api',
      term: 'API',
      definition: 'Application Programming Interface: a set of rules that lets one program ask another program for data or actions.',
      example: r'''import requests
r = requests.get("https://api.github.com")
print(r.status_code)  # 200''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t7',
      aliases: ['application programming interface', 'web api', 'requests'],
    ),
    GlossaryTerm(
      id: 'array',
      term: 'Array',
      definition: 'An ordered collection of items of the same type stored together. In data science, NumPy arrays make math on many numbers fast.',
      example: r'''import numpy as np
a = np.array([1, 2, 3])
print(a * 2)  # [2 4 6]''',
      exampleIsCode: true,
      phaseId: 4,
      topicId: 'p4_t1',
      aliases: ['numpy', 'ndarray', 'np.array'],
    ),
    GlossaryTerm(
      id: 'async',
      term: 'Async',
      definition: 'Asynchronous code can pause while waiting (e.g. for a network call) and let other work run meanwhile. Defined with "async def".',
      example: r'''import asyncio

async def greet():
    await asyncio.sleep(1)
    return "Hi"
print(asyncio.run(greet()))  # Hi''',
      exampleIsCode: true,
      phaseId: 7,
      topicId: 'p7_t7',
      aliases: ['asynchronous', 'async def', 'asyncio', 'coroutine'],
    ),
    GlossaryTerm(
      id: 'await',
      term: 'Await',
      definition: 'A keyword used inside an async function to wait for a slow task to finish without blocking the rest of the program.',
      example: r'''import asyncio

async def main():
    await asyncio.sleep(0.5)
    print("Done waiting")
asyncio.run(main())  # Done waiting''',
      exampleIsCode: true,
      phaseId: 7,
      topicId: 'p7_t7',
      aliases: ['asyncio', 'coroutine'],
    ),
    GlossaryTerm(
      id: 'boolean',
      term: 'Boolean',
      definition: 'A data type with only two values: True or False. Used for yes/no decisions in if statements.',
      example: r'''is_adult = 20 >= 18
print(is_adult)  # True
print(type(is_adult))  # <class 'bool'>''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t1',
      aliases: ['bool', 'true', 'false'],
    ),
    GlossaryTerm(
      id: 'chain',
      term: 'Chain',
      definition: 'In LangChain, a chain links steps together (prompt, LLM, output parser) so the output of one step feeds the next.',
      example: 'Like an assembly line: a template builds the prompt, the LLM answers, and a parser cleans up the result.',
      phaseId: 6,
      topicId: 'p6_t5',
      aliases: ['langchain', 'pipeline', 'llmchain', 'lcel'],
    ),
    GlossaryTerm(
      id: 'ci-cd',
      term: 'CI/CD',
      definition: 'Continuous Integration / Continuous Deployment: automatically testing and deploying your code every time you push changes.',
      example: 'You push to GitHub, GitHub Actions runs your tests, and if they pass your app is deployed automatically.',
      phaseId: 9,
      topicId: 'p9_t8',
      aliases: [
        'ci',
        'cd',
        'continuous integration',
        'continuous deployment',
        'github actions',
      ],
    ),
    GlossaryTerm(
      id: 'class',
      term: 'Class',
      definition: 'A blueprint for creating objects. It groups data (attributes) and behaviour (methods) together.',
      example: r'''class Dog:
    def __init__(self, name):
        self.name = name

d = Dog("Moti")
print(d.name)  # Moti''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t1',
      aliases: ['oop', 'blueprint', '__init__'],
    ),
    GlossaryTerm(
      id: 'cloud',
      term: 'Cloud',
      definition: 'Computers, storage and services you rent over the internet (e.g. AWS) instead of buying and running your own servers.',
      example: 'Like renting a car when you need it instead of buying one: you pay only for what you use.',
      phaseId: 9,
      topicId: 'p9_t1',
      aliases: ['cloud computing', 'aws', 'azure', 'gcp'],
    ),
    GlossaryTerm(
      id: 'container',
      term: 'Container',
      definition: 'A lightweight, isolated package that holds your app plus everything it needs to run, so it works the same on any machine.',
      example: r'''docker ps  # list running containers''',
      exampleIsCode: true,
      phaseId: 9,
      topicId: 'p9_t6',
      aliases: ['docker container', 'image'],
    ),
    GlossaryTerm(
      id: 'data-structure',
      term: 'Data Structure',
      definition: 'A way of organizing and storing data so it can be used efficiently, such as a list, tuple, set or dictionary.',
      example: r'''fruits = ["apple", "mango"]   # list
point = (3, 4)                 # tuple
ages = {"Ali": 25}             # dict
print(len(fruits), point[0], ages["Ali"])  # 2 3 25''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t4',
      aliases: ['ds', 'collection', 'list', 'set', 'dict'],
    ),
    GlossaryTerm(
      id: 'database',
      term: 'Database',
      definition: 'An organized collection of data stored so it can be easily saved, searched and updated, e.g. PostgreSQL or SQLite.',
      example: r'''import sqlite3
con = sqlite3.connect(":memory:")
con.execute("CREATE TABLE users (name TEXT)")
con.execute("INSERT INTO users VALUES ('Ali')")
print(con.execute("SELECT * FROM users").fetchall())  # [('Ali',)]''',
      exampleIsCode: true,
      phaseId: 3,
      topicId: 'p3_t1',
      aliases: ['db', 'postgresql', 'postgres', 'sqlite', 'table'],
    ),
    GlossaryTerm(
      id: 'dataframe',
      term: 'DataFrame',
      definition: 'A Pandas table with rows and labeled columns, like an Excel sheet inside Python.',
      example: r'''import pandas as pd
df = pd.DataFrame({"name": ["Ali", "Sara"], "age": [25, 30]})
print(df["age"].mean())  # 27.5''',
      exampleIsCode: true,
      phaseId: 4,
      topicId: 'p4_t2',
      aliases: ['pandas', 'df', 'table'],
    ),
    GlossaryTerm(
      id: 'debug',
      term: 'Debug',
      definition: 'Finding and fixing mistakes (bugs) in your code, for example by reading error messages or printing values.',
      example: r'''price = "100"
# print(price + 5)  -> TypeError
print(type(price))  # <class 'str'>
print(int(price) + 5)  # 105''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t10',
      aliases: ['debugging', 'bug', 'fix', 'traceback'],
    ),
    GlossaryTerm(
      id: 'decorator',
      term: 'Decorator',
      definition: 'A function that wraps another function to add extra behaviour without changing its code. Used with the @ symbol.',
      example: r'''def shout(func):
    return lambda: func().upper()

@shout
def hello(): return "hi"
print(hello())  # HI''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t6',
      aliases: ['@', 'wrapper', 'decorators'],
    ),
    GlossaryTerm(
      id: 'deployment',
      term: 'Deployment',
      definition: 'Putting your app on a server (often in the cloud) so real users can access it over the internet.',
      example: 'Like moving a dish from your home kitchen to a restaurant menu, so anyone can order it.',
      phaseId: 9,
      topicId: 'p9_t7',
      aliases: ['deploy', 'hosting', 'production', 'release'],
    ),
    GlossaryTerm(
      id: 'dictionary',
      term: 'Dictionary',
      definition: 'A collection of key-value pairs. You look up a value by its key, like finding a word in a real dictionary.',
      example: r'''student = {"name": "Ali", "age": 21}
print(student["name"])  # Ali
student["city"] = "Lahore"
print(len(student))  # 3''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t6',
      aliases: ['dict', 'key-value', 'hash map', 'map'],
    ),
    GlossaryTerm(
      id: 'docker',
      term: 'Docker',
      definition: 'A tool that packages your app and its dependencies into containers so it runs the same everywhere.',
      example: r'''docker build -t myapp . && docker run -p 8000:8000 myapp''',
      exampleIsCode: true,
      phaseId: 9,
      topicId: 'p9_t6',
      aliases: ['dockerfile', 'container', 'image'],
    ),
    GlossaryTerm(
      id: 'embedding',
      term: 'Embedding',
      definition: 'A list of numbers that represents the meaning of text. Texts with similar meaning get similar numbers.',
      example: '"cat" and "kitten" get embeddings close together; "cat" and "car" end up far apart.',
      phaseId: 7,
      topicId: 'p7_t3',
      aliases: ['embeddings', 'vector', 'text embedding'],
    ),
    GlossaryTerm(
      id: 'endpoint',
      term: 'Endpoint',
      definition: 'A specific URL of an API that does one job, like /users or /chat. You send requests to it and get responses back.',
      example: r'''from fastapi import FastAPI
app = FastAPI()

@app.get("/hello")
def hello():
    return {"msg": "Hi"}''',
      exampleIsCode: true,
      phaseId: 7,
      topicId: 'p7_t7',
      aliases: ['route', 'url', 'api endpoint'],
    ),
    GlossaryTerm(
      id: 'exception',
      term: 'Exception',
      definition: 'An error that happens while the program runs. You can catch it with try/except so the program does not crash.',
      example: r'''try:
    print(10 / 0)
except ZeroDivisionError:
    print("Cannot divide by zero")  # Cannot divide by zero''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t10',
      aliases: ['error', 'try', 'except', 'error handling'],
    ),
    GlossaryTerm(
      id: 'framework',
      term: 'Framework',
      definition: 'A ready-made structure for building apps. It controls the overall flow and you fill in your own code (e.g. FastAPI, LangChain).',
      example: 'A library is a toolbox you pick from; a framework is a house frame you build your rooms inside.',
      phaseId: 6,
      topicId: 'p6_t1',
      aliases: ['fastapi', 'django', 'flask', 'langchain'],
    ),
    GlossaryTerm(
      id: 'function',
      term: 'Function',
      definition: 'A named, reusable block of code that does one job. It can take inputs (parameters) and return a result.',
      example: r'''def add(a, b):
    return a + b

print(add(2, 3))  # 5''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t8',
      aliases: ['def', 'method', 'func', 'return'],
    ),
    GlossaryTerm(
      id: 'generator',
      term: 'Generator',
      definition: 'A function that uses yield to produce values one at a time, saving memory instead of building a whole list.',
      example: r'''def count_up(n):
    for i in range(1, n + 1):
        yield i

print(list(count_up(3)))  # [1, 2, 3]''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t4',
      aliases: ['yield', 'lazy'],
    ),
    GlossaryTerm(
      id: 'git',
      term: 'Git',
      definition: 'A version control tool that tracks changes to your code, so you can go back in time and work with others safely.',
      example: r'''git add . && git commit -m "Add login page" && git push''',
      exampleIsCode: true,
      phaseId: 10,
      topicId: 'p10_t2',
      aliases: ['version control', 'commit', 'github', 'vcs'],
    ),
    GlossaryTerm(
      id: 'inheritance',
      term: 'Inheritance',
      definition: 'When a class reuses the attributes and methods of another (parent) class, and can add or change its own.',
      example: r'''class Animal:
    def speak(self): return "..."
class Cat(Animal):
    def speak(self): return "Meow"

print(Cat().speak())  # Meow''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t2',
      aliases: ['parent class', 'child class', 'subclass', 'super'],
    ),
    GlossaryTerm(
      id: 'iterator',
      term: 'Iterator',
      definition: 'An object that gives you items one by one with next(). Lists, strings and files can be turned into iterators.',
      example: r'''it = iter([10, 20])
print(next(it))  # 10
print(next(it))  # 20''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t4',
      aliases: ['iter', 'next', 'iterable'],
    ),
    GlossaryTerm(
      id: 'json',
      term: 'JSON',
      definition: 'JavaScript Object Notation: a simple text format for sending data, used by almost every web API.',
      example: r'''import json
data = json.loads('{"name": "Ali", "age": 25}')
print(data["age"])  # 25''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t8',
      aliases: ['javascript object notation', 'json.loads', 'json.dumps'],
    ),
    GlossaryTerm(
      id: 'lambda',
      term: 'Lambda',
      definition: 'A small, one-line function without a name. Handy for short tasks like sorting keys. (AWS Lambda is a different thing: serverless.)',
      example: r'''square = lambda x: x * x
print(square(4))  # 16
print(sorted(["bb", "a"], key=lambda s: len(s)))  # ['a', 'bb']''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t5',
      aliases: ['anonymous function', 'lambda function'],
    ),
    GlossaryTerm(
      id: 'library',
      term: 'Library',
      definition: 'A collection of ready-made code you can import and use, like requests, pandas or numpy.',
      example: r'''import math
print(math.sqrt(16))  # 4.0''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t3',
      aliases: ['lib', 'import', 'third-party'],
    ),
    GlossaryTerm(
      id: 'list',
      term: 'List',
      definition: 'An ordered, changeable collection of items written in square brackets. Items are accessed by index starting at 0.',
      example: r'''fruits = ["apple", "mango"]
fruits.append("banana")
print(fruits[0], len(fruits))  # apple 3''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t4',
      aliases: ['array', 'append', 'index'],
    ),
    GlossaryTerm(
      id: 'llm',
      term: 'LLM',
      definition: 'Large Language Model: an AI trained on huge amounts of text that can understand and generate human-like language, e.g. GPT.',
      example: 'ChatGPT is an app built on an LLM: you type a question, the model predicts a helpful answer word by word.',
      phaseId: 5,
      topicId: 'p5_t1',
      aliases: ['large language model', 'gpt', 'chatgpt', 'model'],
    ),
    GlossaryTerm(
      id: 'loop',
      term: 'Loop',
      definition: 'Code that repeats. A for loop goes over each item; a while loop repeats as long as a condition is true.',
      example: r'''for i in range(3):
    print(i)  # 0, 1, 2 (each on its own line)''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t7',
      aliases: ['for', 'while', 'iteration', 'range'],
    ),
    GlossaryTerm(
      id: 'machine-learning',
      term: 'Machine Learning',
      definition: 'A branch of AI where computers learn patterns from data instead of being given exact rules.',
      example: 'Show a model thousands of spam and normal emails, and it learns to flag new spam emails by itself.',
      phaseId: 5,
      topicId: 'p5_t1',
      aliases: ['ml', 'ai', 'model training'],
    ),
    GlossaryTerm(
      id: 'module',
      term: 'Module',
      definition: 'A single Python file (.py) containing code you can import into other files.',
      example: r'''# helpers.py:  def greet(): return "Hi"
# main.py:
from helpers import greet
print(greet())  # Hi''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t3',
      aliases: ['import', '.py', 'file'],
    ),
    GlossaryTerm(
      id: 'neural-network',
      term: 'Neural Network',
      definition: 'A machine learning model made of layers of connected "neurons" that learn from data. LLMs are very large neural networks.',
      example: 'Like many tiny decision-makers passing signals forward, each layer spotting more complex patterns.',
      phaseId: 5,
      topicId: 'p5_t1',
      aliases: ['nn', 'deep learning', 'neurons', 'layers'],
    ),
    GlossaryTerm(
      id: 'object',
      term: 'Object',
      definition: 'A specific thing created from a class, with its own data. In Python, almost everything is an object.',
      example: r'''class Car:
    def __init__(self, color):
        self.color = color

my_car = Car("red")
print(my_car.color)  # red''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t1',
      aliases: ['instance', 'oop'],
    ),
    GlossaryTerm(
      id: 'orm',
      term: 'ORM',
      definition: 'Object Relational Mapper: lets you work with database tables as Python classes instead of writing raw SQL.',
      example: 'With SQLAlchemy, session.query(User).all() replaces SELECT * FROM users.',
      phaseId: 3,
      topicId: 'p3_t6',
      aliases: ['object relational mapper', 'sqlalchemy', 'model'],
    ),
    GlossaryTerm(
      id: 'package',
      term: 'Package',
      definition: 'A folder of related modules that can be installed and imported together, e.g. pandas or langchain.',
      example: r'''pip install pandas''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t3',
      aliases: ['pip', 'pypi', '__init__.py'],
    ),
    GlossaryTerm(
      id: 'pip',
      term: 'pip',
      definition: 'Python\'s package installer. It downloads and installs libraries from PyPI.',
      example: r'''pip install requests''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t3',
      aliases: ['pypi', 'install', 'requirements.txt'],
    ),
    GlossaryTerm(
      id: 'prompt',
      term: 'Prompt',
      definition: 'The text instruction or question you send to an LLM. The model\'s answer depends heavily on it.',
      example: '"Explain Python lists to a 10-year-old in 3 short sentences."',
      phaseId: 5,
      topicId: 'p5_t4',
      aliases: ['instruction', 'input', 'system prompt'],
    ),
    GlossaryTerm(
      id: 'prompt-engineering',
      term: 'Prompt Engineering',
      definition: 'The skill of writing clear prompts (role, context, format, examples) to get better and more reliable answers from an LLM.',
      example: 'Instead of "write code", say: "You are a Python tutor. Write a function that reverses a string, with comments."',
      phaseId: 5,
      topicId: 'p5_t4',
      aliases: ['prompting', 'few-shot', 'prompt design'],
    ),
    GlossaryTerm(
      id: 'rag',
      term: 'RAG',
      definition: 'Retrieval Augmented Generation: first find relevant pieces of your documents, then give them to the LLM so it answers from your data.',
      example: 'Like an open-book exam: the LLM looks up the right pages of your PDF before answering.',
      phaseId: 7,
      topicId: 'p7_t1',
      aliases: ['retrieval augmented generation', 'retrieval', 'pdf chatbot'],
    ),
    GlossaryTerm(
      id: 'repository',
      term: 'Repository',
      definition: 'A project folder tracked by Git, including all files and their history. Often hosted on GitHub.',
      example: r'''git clone https://github.com/user/project.git''',
      exampleIsCode: true,
      phaseId: 10,
      topicId: 'p10_t2',
      aliases: ['repo', 'github', 'git'],
    ),
    GlossaryTerm(
      id: 'rest',
      term: 'REST',
      definition: 'A common style for web APIs that uses URLs for resources and HTTP methods like GET, POST, PUT and DELETE.',
      example: 'GET /users/5 reads user 5; POST /users creates a new user; DELETE /users/5 removes it.',
      phaseId: 2,
      topicId: 'p2_t7',
      aliases: ['rest api', 'restful', 'http', 'get', 'post'],
    ),
    GlossaryTerm(
      id: 'sql',
      term: 'SQL',
      definition: 'Structured Query Language: the language used to read and change data stored in relational databases.',
      example: r'''SELECT name, age FROM users WHERE age > 18;''',
      exampleIsCode: true,
      phaseId: 3,
      topicId: 'p3_t1',
      aliases: ['structured query language', 'query', 'select', 'postgresql'],
    ),
    GlossaryTerm(
      id: 'string',
      term: 'String',
      definition: 'Text data written inside quotes, like "hello". Strings have handy methods such as upper(), split() and replace().',
      example: r'''name = "python"
print(name.upper())  # PYTHON
print(f"I love {name}")  # I love python''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t3',
      aliases: ['str', 'text', 'f-string'],
    ),
    GlossaryTerm(
      id: 'token',
      term: 'Token',
      definition: 'A small piece of text (a word or part of a word) that an LLM reads and writes. API usage and limits are counted in tokens.',
      example: '"ChatGPT is great" is about 4-5 tokens; roughly 1 token is about 4 English characters.',
      phaseId: 5,
      topicId: 'p5_t5',
      aliases: ['tokens', 'tokenizer', 'context window'],
    ),
    GlossaryTerm(
      id: 'tuple',
      term: 'Tuple',
      definition: 'An ordered collection like a list, but it cannot be changed after creation. Written with round brackets.',
      example: r'''point = (3, 4)
x, y = point
print(x + y)  # 7''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t5',
      aliases: ['immutable', 'unpacking'],
    ),
    GlossaryTerm(
      id: 'variable',
      term: 'Variable',
      definition: 'A name that stores a value so you can use it later. In Python you create one just by assigning with =.',
      example: r'''name = "Ali"
age = 25
print(name, age)  # Ali 25''',
      exampleIsCode: true,
      phaseId: 1,
      topicId: 'p1_t1',
      aliases: ['var', 'assignment'],
    ),
    GlossaryTerm(
      id: 'vector-database',
      term: 'Vector Database',
      definition: 'A database that stores embeddings and quickly finds the ones most similar in meaning to your query, e.g. ChromaDB.',
      example: 'Ask "refund policy?" and it returns the PDF chunks closest in meaning, even if they say "money back".',
      phaseId: 7,
      topicId: 'p7_t2',
      aliases: ['vector db', 'vector store', 'chromadb', 'chroma', 'pinecone'],
    ),
    GlossaryTerm(
      id: 'virtual-environment',
      term: 'Virtual Environment',
      definition: 'An isolated folder with its own Python and packages, so each project\'s libraries do not clash with others.',
      example: r'''python -m venv venv''',
      exampleIsCode: true,
      phaseId: 2,
      topicId: 'p2_t3',
      aliases: ['venv', 'virtualenv', 'env', 'conda'],
    ),
  ];
}
