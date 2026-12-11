import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

const TopicModel _p6t1 = TopicModel(
  id: 'p6_t1',
  title: 'What is LangChain & Why',
  estimatedMinutes: 15,
  content: '''LangChain is an open-source Python framework for building apps powered by Large Language Models (LLMs). Calling the OpenAI API directly is fine for one question, but real apps need more: reusable prompts, conversation memory, connecting multiple steps, reading your documents and using tools.

LangChain gives you ready-made building blocks:
• Chat models — one common interface for OpenAI, Anthropic, Gemini, local models
• Prompt templates — reusable prompts with {placeholders}
• Output parsers — turn model replies into clean strings or JSON
• Runnables & LCEL — connect pieces with the | pipe: prompt | llm | parser
• Memory, retrievers (RAG) and agents — covered in later topics and phases

Modern LangChain is split into small packages: langchain-core (base pieces), langchain-openai (OpenAI models), langchain-community (third-party integrations).

Samjho aise: LangChain does not replace the LLM — it is the plumbing that connects the LLM to prompts, data and other steps.''',
  analogy: 'If an LLM is a powerful car engine, LangChain is the chassis, gearbox and steering. The engine alone is impressive, but you need the rest of the car to actually drive somewhere useful.',
  whyImportant: '''LangChain is one of the most requested skills in AI engineer job posts. It lets you switch model providers by changing one line, and its patterns (templates, chains, memory, RAG) are the foundation for chatbots, document Q&A systems and agents you will build in the next phases.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Your first LangChain call: send a message to an OpenAI chat model.',
      code: r'''# pip install langchain-openai
# Pehle env var set karo: OPENAI_API_KEY=sk-...
# OpenAI chat model ka LangChain wrapper
from langchain_openai import ChatOpenAI

# Model banao - temperature 0 = zyada consistent jawab
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)

# invoke() se sawal bhejo
reply = llm.invoke("Explain Python in one sentence.")

# reply ek AIMessage object hai
print(type(reply).__name__)    # AIMessage
# Asal text .content mein hota hai
print(reply.content)''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Reusable explainer chain',
      description: 'Combine a prompt template, model and parser into one reusable pipeline with LCEL.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var mein honi chahiye
from langchain_openai import ChatOpenAI
# Prompt template ke liye
from langchain_core.prompts import ChatPromptTemplate
# AIMessage se sirf text nikalne ke liye
from langchain_core.output_parsers import StrOutputParser

# Template - {concept} aur {level} placeholders hain
prompt = ChatPromptTemplate.from_messages([
    # System message - bot ka role
    ("system", "You are a friendly teacher. Answer in 2 sentences."),
    # User message - variables ke saath
    ("human", "Explain {concept} to a {level} student."),
])
# Chat model
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.3)
# Pipe se jodo: prompt -> model -> text (LCEL)
chain = prompt | llm | StrOutputParser()

# Dict mein variables do
answer = chain.invoke({"concept": "recursion", "level": "beginner"})
# Saaf string print karo
print(answer)
# Wahi chain doosre input ke saath reuse karo
print(chain.invoke({"concept": "APIs", "level": "school"}))''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using old import paths from tutorials',
      wrongCode: r'''from langchain.llms import OpenAI        # removed old path
llm = OpenAI()''',
      correctCode: r'''# pip install langchain-openai
from langchain_openai import ChatOpenAI
llm = ChatOpenAI(model="gpt-4o-mini")''',
      explanation: 'Many old blog posts use langchain.llms or langchain.chat_models imports that no longer work. Provider models now live in their own packages like langchain-openai.',
    ),
    CommonMistake(
      title: 'Hard-coding the API key in code',
      wrongCode:
          r'''llm = ChatOpenAI(model="gpt-4o-mini", api_key="sk-abc123...")
# key gets pushed to GitHub by mistake''',
      correctCode: r'''# set OPENAI_API_KEY in your environment or a .env file
from langchain_openai import ChatOpenAI
llm = ChatOpenAI(model="gpt-4o-mini")   # reads the env var''',
      explanation: 'Keys in code leak through Git and screenshots. ChatOpenAI reads OPENAI_API_KEY from the environment automatically.',
    ),
    CommonMistake(
      title: 'Printing the message object instead of its text',
      wrongCode: r'''reply = llm.invoke("Hi!")
print(reply)   # content='Hello! ...' additional_kwargs={...} ...''',
      correctCode: r'''reply = llm.invoke("Hi!")
print(reply.content)   # Hello! ...''',
      explanation: 'A chat model returns an AIMessage with metadata. Use .content, or add StrOutputParser() to your chain to get a plain string.',
    ),
  ],
  summary: [
    'LangChain is a framework for building LLM apps from reusable pieces.',
    'Core pieces: chat models, prompt templates, output parsers, runnables.',
    'Modern imports come from langchain_openai and langchain_core.',
    'LCEL connects steps with |, e.g. prompt | llm | parser.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main purpose of LangChain?',
      options: [
        'To train new LLMs from scratch',
        'To provide building blocks for connecting LLMs with prompts, data, memory and tools',
        'To replace Python with a new language',
        'To host websites',
      ],
      correctAnswerIndex: 1,
      hint: 'Remember the car engine and chassis analogy.',
      explanation: 'LangChain is an orchestration framework that wires LLMs into applications. It does not train models — it uses existing models like GPT through their APIs.',
    ),
    QuizModel(
      question: 'Which package provides ChatOpenAI in modern LangChain?',
      options: [
        'langchain.llms',
        'openai',
        'langchain_openai',
        'langchain_core.openai',
      ],
      correctAnswerIndex: 2,
      hint: 'Provider integrations live in their own langchain-<provider> packages.',
      explanation: 'ChatOpenAI is imported with from langchain_openai import ChatOpenAI after pip install langchain-openai. langchain.llms is the old, removed path, and openai is the raw SDK, not LangChain.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.prompts import ChatPromptTemplate

prompt = ChatPromptTemplate.from_template("Translate to Urdu: {text}")
print(prompt.input_variables)''',
      options: ["['text']", "['Translate', 'text']", "[]", "'text'"],
      correctAnswerIndex: 0,
      hint: 'Which words are inside curly braces?',
      explanation: 'LangChain detects {text} as the only placeholder, so input_variables is the list [\'text\']. Normal words in the template are not variables.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.runnables import RunnableLambda

add_three = RunnableLambda(lambda x: x + 3)
double = RunnableLambda(lambda x: x * 2)
chain = double | add_three
print(chain.invoke(5))''',
      options: ['16', '10', '8', '13'],
      correctAnswerIndex: 3,
      hint: 'The pipe runs left to right: output of the first becomes input of the second.',
      explanation: 'double runs first (5 * 2 = 10), then add_three gives 13. 16 would be the result if add_three ran first, but LCEL pipes always flow left to right.',
    ),
  ],
);

const TopicModel _p6t2 = TopicModel(
  id: 'p6_t2',
  title: 'LLMChain Basics',
  estimatedMinutes: 20,
  content: '''A "chain" is the simplest LangChain idea: take user input, fill a prompt template, send it to the LLM, and return the answer. In older LangChain this was done with the LLMChain class and chain.run(...).

Important: LLMChain is now legacy and deprecated. The modern way is LCEL (LangChain Expression Language), where you build the same chain with the pipe operator:
• Old: LLMChain(llm=llm, prompt=prompt).run(topic="AI")
• New: chain = prompt | llm | StrOutputParser() then chain.invoke({"topic": "AI"})

Every LCEL chain is a Runnable and gets these methods for free:
• invoke(input) — run once
• batch([input1, input2]) — run many inputs in parallel
• stream(input) — get the answer token by token

Yaad rakho: you will still see LLMChain in old tutorials — understand the idea, but write prompt | llm in your own code.''',
  analogy: 'A chain is like a juice machine assembly line: fruit goes in (input), gets cut (prompt template), squeezed (LLM) and poured into a glass (output parser). LLMChain was an old all-in-one machine; LCEL lets you snap the parts together yourself.',
  whyImportant: '''Almost every LangChain app starts with a prompt | llm | parser chain, so this is the pattern you will write most often. Knowing that LLMChain is deprecated saves you from copying broken tutorial code and shows interviewers you know current LangChain.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'The modern replacement for LLMChain: prompt | llm | parser, plus streaming.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var set honi chahiye
from langchain_openai import ChatOpenAI
# Prompt template
from langchain_core.prompts import ChatPromptTemplate
# Text output parser
from langchain_core.output_parsers import StrOutputParser

# Template - {topic} variable
prompt = ChatPromptTemplate.from_template("Give one fun fact about {topic}.")
# Model
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.7)
# LCEL chain (LLMChain ka modern replacement)
chain = prompt | llm | StrOutputParser()

# invoke - ek dafa chalao
print(chain.invoke({"topic": "Pakistan"}))

# stream - jawab tukron mein aata hai (ChatGPT jaisa typing effect)
for chunk in chain.stream({"topic": "Python"}):
    # Har chunk foran print karo, newline ke baghair
    print(chunk, end="", flush=True)
# Aakhir mein new line
print()''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Product description generator',
      description: 'Generate short descriptions for many products at once using batch().',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var zaroori hai
from langchain_openai import ChatOpenAI
# Chat prompt template
from langchain_core.prompts import ChatPromptTemplate
# String parser
from langchain_core.output_parsers import StrOutputParser

# Do variables wala prompt
prompt = ChatPromptTemplate.from_messages([
    # Copywriter ka role
    ("system", "You write catchy one-line product descriptions for an online store."),
    # Product aur price
    ("human", "Product: {product}. Price: Rs {price}."),
])
# Model - thori creativity ke saath
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.8)
# Chain banao
chain = prompt | llm | StrOutputParser()

# Store ke products
items = [
    # Har item ek dict hai
    {"product": "Cotton kurta", "price": 2500},
    # Doosra item
    {"product": "Wireless earbuds", "price": 6000},
    # Teesra item
    {"product": "Steel water bottle", "price": 1200},
]
# batch - sab inputs parallel mein process
descriptions = chain.batch(items)
# Product aur description saath print karo
for item, text in zip(items, descriptions):
    # Har line ek product
    print(f"{item['product']}: {text}")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using deprecated LLMChain and .run()',
      wrongCode: r'''from langchain.chains import LLMChain
chain = LLMChain(llm=llm, prompt=prompt)
print(chain.run(topic="AI"))   # deprecated - warnings / removed in new versions''',
      correctCode: r'''from langchain_core.output_parsers import StrOutputParser
chain = prompt | llm | StrOutputParser()
print(chain.invoke({"topic": "AI"}))''',
      explanation: 'LLMChain and .run() are legacy APIs that show deprecation warnings or are missing in newer versions. LCEL chains use invoke, batch and stream.',
    ),
    CommonMistake(
      title: 'Passing a plain string when the prompt has several variables',
      wrongCode: r'''prompt = ChatPromptTemplate.from_template("Describe {product} for Rs {price}")
chain = prompt | llm | StrOutputParser()
chain.invoke("Cotton kurta")   # error: expected dict with product and price''',
      correctCode: r'''prompt = ChatPromptTemplate.from_template("Describe {product} for Rs {price}")
chain = prompt | llm | StrOutputParser()
chain.invoke({"product": "Cotton kurta", "price": 2500})''',
      explanation: 'With more than one variable, invoke needs a dict whose keys match every placeholder name exactly.',
    ),
    CommonMistake(
      title: 'Putting the pieces in the wrong order',
      wrongCode: r'''chain = llm | prompt | StrOutputParser()   # model runs before the prompt is built''',
      correctCode: r'''chain = prompt | llm | StrOutputParser()   # input -> prompt -> model -> text''',
      explanation: 'Data flows left to right. The prompt must turn your dict into messages before the model can use them, and the parser comes last.',
    ),
  ],
  summary: [
    'A chain = input, prompt template, LLM, output.',
    'LLMChain and .run() are legacy — use prompt | llm | StrOutputParser().',
    'Every LCEL chain supports invoke, batch and stream.',
    'Pass a dict whose keys match the prompt variables.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the modern replacement for LLMChain?',
      options: [
        'An LCEL chain such as prompt | llm | StrOutputParser()',
        'LLMChain2',
        'Calling chain.run() instead of chain.invoke()',
        'Writing raw HTTP requests',
      ],
      correctAnswerIndex: 0,
      hint: 'It uses the pipe operator.',
      explanation: 'LangChain deprecated LLMChain in favour of composing runnables with LCEL pipes. .run() is part of the old API, not the replacement.',
    ),
    QuizModel(
      question: 'Which method processes many inputs to a chain in parallel?',
      options: ['invoke()', 'stream()', 'run()', 'batch()'],
      correctAnswerIndex: 3,
      hint: 'Recall the product description generator.',
      explanation: 'batch() takes a list of inputs and runs them concurrently, returning a list of outputs. invoke() runs one input, and stream() returns one answer piece by piece.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.prompts import PromptTemplate

prompt = PromptTemplate.from_template("Tell me about {city} in {year}")
print(prompt.invoke({"city": "Lahore", "year": 2025}).to_string())''',
      options: [
        'Tell me about {city} in {year}',
        'Tell me about Lahore in 2025',
        "{'city': 'Lahore', 'year': 2025}",
        'KeyError',
      ],
      correctAnswerIndex: 1,
      hint: 'invoke on a prompt fills in the placeholders.',
      explanation: 'Invoking a prompt template substitutes each variable and to_string() returns the final text. The raw template with braces is what you wrote, not what invoke returns.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.messages import AIMessage
from langchain_core.output_parsers import StrOutputParser

parser = StrOutputParser()
print(parser.invoke(AIMessage(content="Salam!")))''',
      options: [
        "AIMessage(content='Salam!')",
        "content='Salam!'",
        'Salam!',
        'None',
      ],
      correctAnswerIndex: 2,
      hint: 'The parser\'s whole job is to extract plain text.',
      explanation: 'StrOutputParser pulls the .content string out of the message, so it prints Salam!. Without the parser you would see the message object representation instead.',
    ),
  ],
);

const TopicModel _p6t3 = TopicModel(
  id: 'p6_t3',
  title: 'Prompt Templates',
  estimatedMinutes: 20,
  content: '''A prompt template is a reusable prompt with placeholders in {curly_braces}. Instead of building strings by hand each time, you define the template once and fill in the values at run time.

Two main types:
• PromptTemplate — a single text prompt: "Summarise this in {n} words: {text}"
• ChatPromptTemplate — a list of chat messages with roles: system, human, ai

Useful features:
• .format(...) / .format_messages(...) — fill the variables and see the result
• .invoke({...}) — fill variables inside a chain
• .partial(...) — fix some variables in advance (like a company name)
• MessagesPlaceholder("history") — a slot for a whole list of messages (used for memory)

Yaad rakho: the system message sets the bot's personality and rules, the human message carries the user's question. If you need literal curly braces (for example JSON in the prompt), write them doubled: {{ and }}.''',
  analogy: 'A prompt template is like a form letter: "Dear {name}, your order {order_id} has shipped." You write it once, and only the blanks change for each customer.',
  whyImportant: '''Prompts are the main way you control LLM behaviour, and in real apps the same prompt runs thousands of times with different inputs. Templates keep prompts consistent, testable and separate from code, and they plug straight into LCEL chains.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Build and fill both template types — runs locally, no API key needed.',
      code: r'''# pip install langchain-core
# Dono template types import karo
from langchain_core.prompts import PromptTemplate, ChatPromptTemplate

# Simple text template - do variables
text_prompt = PromptTemplate.from_template("Summarise in {n} words: {text}")
# Variables ki list dekho
print(text_prompt.input_variables)     # ['n', 'text']
# format() se final string banao
print(text_prompt.format(n=10, text="Python is a popular language..."))

# Chat template - roles ke saath messages
chat_prompt = ChatPromptTemplate.from_messages([
    # System - bot ki personality
    ("system", "You are a {style} tutor."),
    # Human - user ka sawal
    ("human", "What is {topic}?"),
])
# format_messages - message objects ki list
messages = chat_prompt.format_messages(style="patient", topic="a loop")
# Har message ka role aur text print karo
for m in messages:
    # system: You are a patient tutor. / human: What is a loop?
    print(f"{m.type}: {m.content}")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Customer support reply',
      description: 'A support template with a fixed company name (partial) and JSON-style rules, connected to a model.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var set karo
from langchain_openai import ChatOpenAI
# Chat template
from langchain_core.prompts import ChatPromptTemplate
# Text parser
from langchain_core.output_parsers import StrOutputParser

# Support template - {{ }} se literal braces likhe jaate hain
prompt = ChatPromptTemplate.from_messages([
    # System rules - company ka naam variable hai
    ("system", "You are a polite support agent for {company}. "
               "Reply in under 60 words. End with a tag like {{\"mood\": \"happy\"}}."),
    # Customer ka message
    ("human", "Customer {name} says: {complaint}"),
])
# partial - company ka naam pehle se fix kar do
support_prompt = prompt.partial(company="DarazMart")

# Model aur parser ke saath chain
chain = support_prompt | ChatOpenAI(model="gpt-4o-mini", temperature=0.2) | StrOutputParser()

# Ab sirf name aur complaint dena hai
reply = chain.invoke({
    # Customer ka naam
    "name": "Ayesha",
    # Shikayat
    "complaint": "My order is 5 days late!",
})
# Reply print karo
print(reply)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using an f-string instead of a template',
      wrongCode: r'''prompt = ChatPromptTemplate.from_template(f"Explain {topic} simply")
# NameError: name 'topic' is not defined''',
      correctCode: r'''prompt = ChatPromptTemplate.from_template("Explain {topic} simply")
prompt.invoke({"topic": "APIs"})''',
      explanation: 'An f-string fills the braces immediately using Python variables. Templates need a plain string so LangChain can fill {topic} later.',
    ),
    CommonMistake(
      title: 'Variable name mismatch',
      wrongCode: r'''prompt = PromptTemplate.from_template("Translate: {text}")
prompt.format(sentence="Good morning")   # KeyError: 'text' ''',
      correctCode:
          r'''prompt = PromptTemplate.from_template("Translate: {text}")
prompt.format(text="Good morning")''',
      explanation: 'The keys you pass must match the placeholder names exactly. Check prompt.input_variables if unsure.',
    ),
    CommonMistake(
      title: 'Single braces for literal JSON in the prompt',
      wrongCode: r'''prompt = PromptTemplate.from_template('Reply as {"answer": "..."} about {topic}')
# braces around "answer" are treated as a variable -> error''',
      correctCode: r'''prompt = PromptTemplate.from_template('Reply as {{"answer": "..."}} about {topic}')
print(prompt.format(topic="AI"))   # Reply as {"answer": "..."} about AI''',
      explanation: 'Every single {...} is treated as a variable. Double the braces to show literal { and } in the final prompt.',
    ),
  ],
  summary: [
    'Templates are reusable prompts with {placeholders}.',
    'PromptTemplate for plain text, ChatPromptTemplate for role-based messages.',
    'Use partial() to pre-fill fixed values like a company name.',
    'Write {{ }} for literal braces and never use f-strings for templates.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main advantage of ChatPromptTemplate over a plain PromptTemplate?',
      options: [
        'It runs without an LLM',
        'It is faster to type',
        'It supports separate role-based messages like system and human',
        'It does not need variables',
      ],
      correctAnswerIndex: 2,
      hint: 'Chat models understand roles.',
      explanation: 'ChatPromptTemplate builds a list of messages with roles, which chat models use to separate instructions from user input. Both template types can run without an LLM when you just format them.',
    ),
    QuizModel(
      question: 'What does prompt.partial(company="DarazMart") do?',
      options: [
        'Sends the prompt to the model',
        'Returns a new template with company already filled in',
        'Deletes the company variable from the text',
        'Splits the prompt into two parts',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about which variables are still needed afterwards.',
      explanation: 'partial() pre-fills some variables and returns a new template that only needs the remaining ones. It does not call the model or remove the text.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.prompts import ChatPromptTemplate

prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a {role}."),
    ("human", "{question}"),
])
msgs = prompt.format_messages(role="chef", question="Best biryani tip?")
print(len(msgs), msgs[0].content)''',
      options: [
        '2 You are a {role}.',
        '1 You are a chef.',
        '2 Best biryani tip?',
        '2 You are a chef.',
      ],
      correctAnswerIndex: 3,
      hint: 'Two message tuples were given; the first is the system message.',
      explanation: 'There are two messages and the first (system) becomes "You are a chef." after filling role. "Best biryani tip?" is the second message, at index 1.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.prompts import PromptTemplate

prompt = PromptTemplate.from_template("{greeting}, {name}!")
salam = prompt.partial(greeting="Salam")
print(salam.format(name="Ali"))''',
      options: ['Salam, Ali!', '{greeting}, Ali!', 'Ali, Salam!', 'KeyError'],
      correctAnswerIndex: 0,
      hint: 'greeting was already filled by partial().',
      explanation: 'partial() fixed greeting to "Salam", so format only needs name and returns "Salam, Ali!". There is no KeyError because the missing variable was pre-filled.',
    ),
  ],
);

const TopicModel _p6t4 = TopicModel(
  id: 'p6_t4',
  title: 'Memory in Chatbots',
  estimatedMinutes: 25,
  content: '''LLMs are stateless — they do not remember anything between calls. If you ask "My name is Ali" and then "What is my name?", the second call knows nothing about the first. A chatbot "remembers" only because we send the previous messages again with every new question.

In modern LangChain this is done with three pieces:
• MessagesPlaceholder("history") — a slot in the prompt where past messages go
• InMemoryChatMessageHistory — stores the messages of one conversation
• RunnableWithMessageHistory — wraps your chain, loads history before each call and saves the new messages after

Each conversation gets a session_id, passed as config={"configurable": {"session_id": "ali"}}, so different users have separate memories.

Yaad rakho: older classes like ConversationBufferMemory and ConversationChain are legacy. Also, history grows with every turn — long chats cost more tokens, so real apps trim or summarise old messages.''',
  analogy: 'An LLM is like a shopkeeper with no memory who meets thousands of customers. Memory is the notebook where you write the conversation so far and hand it to him each time you speak, so he can reply as if he remembers you.',
  whyImportant: '''Every real chatbot — customer support, tutors, assistants — needs memory, otherwise users must repeat themselves every message. Understanding that memory is just "resending history" also helps you control token costs and privacy in production.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Manual memory: keep a message history and send it with every call.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var set karo
from langchain_openai import ChatOpenAI
# Messages store karne ke liye
from langchain_core.chat_history import InMemoryChatMessageHistory

# Model banao
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)
# Khaali history (notebook)
history = InMemoryChatMessageHistory()

# Pehla message history mein daalo
history.add_user_message("Hi! My name is Ali and I live in Multan.")
# Poori history model ko bhejo
reply = llm.invoke(history.messages)
# Model ka jawab bhi history mein save karo
history.add_ai_message(reply.content)

# Doosra sawal - pichli baat yaad honi chahiye
history.add_user_message("Where do I live?")
# Dobara poori history bhejo
reply = llm.invoke(history.messages)
# Jawab mein Multan aana chahiye
print(reply.content)
# Ab history mein 3 messages hain
print(len(history.messages))    # 3''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Multi-user chatbot',
      description: 'RunnableWithMessageHistory keeps a separate memory for each session_id automatically.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var zaroori hai
from langchain_openai import ChatOpenAI
# Prompt aur history slot
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
# Text parser
from langchain_core.output_parsers import StrOutputParser
# History store aur wrapper
from langchain_core.chat_history import InMemoryChatMessageHistory
from langchain_core.runnables.history import RunnableWithMessageHistory

# Prompt - beech mein history ka slot
prompt = ChatPromptTemplate.from_messages([
    # Bot ka role
    ("system", "You are a friendly study buddy. Keep answers short."),
    # Purane messages yahan aayenge
    MessagesPlaceholder("history"),
    # Naya user message
    ("human", "{input}"),
])
# Basic chain
chain = prompt | ChatOpenAI(model="gpt-4o-mini") | StrOutputParser()

# Har session ki history is dict mein
store = {}

# session_id ke hisaab se history do (nahi hai to nayi banao)
def get_history(session_id):
    # Pehli dafa ho to khaali history banao
    if session_id not in store:
        # Nayi history store mein rakho
        store[session_id] = InMemoryChatMessageHistory()
    # Wahi history wapas do
    return store[session_id]

# Chain ko memory ke saath wrap karo
chatbot = RunnableWithMessageHistory(
    chain,                              # asal chain
    get_history,                        # history lane wala function
    input_messages_key="input",         # prompt ka user variable
    history_messages_key="history",     # MessagesPlaceholder ka naam
)

# Ali ka session config
ali = {"configurable": {"session_id": "ali"}}
# Pehla message
print(chatbot.invoke({"input": "I am learning LangChain."}, config=ali))
# Bot ko yaad hona chahiye
print(chatbot.invoke({"input": "What am I learning?"}, config=ali))
# Sara ka alag session - usse Ali ki baat nahi pata
print(chatbot.invoke({"input": "What am I learning?"},
                     config={"configurable": {"session_id": "sara"}}))''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Creating a new history on every call',
      wrongCode: r'''def get_history(session_id):
    return InMemoryChatMessageHistory()   # fresh & empty every time
# the bot forgets everything after each message''',
      correctCode: r'''store = {}

def get_history(session_id):
    if session_id not in store:
        store[session_id] = InMemoryChatMessageHistory()
    return store[session_id]              # same object each time''',
      explanation: 'RunnableWithMessageHistory saves messages into the object you return. If you return a new empty object every time, nothing is ever remembered.',
    ),
    CommonMistake(
      title: 'Forgetting the session_id config',
      wrongCode: r'''chatbot.invoke({"input": "Hello"})
# ValueError: Missing keys ['session_id'] in config''',
      correctCode: r'''chatbot.invoke(
    {"input": "Hello"},
    config={"configurable": {"session_id": "ali"}},
)''',
      explanation: 'The wrapper needs to know WHICH conversation to load. Always pass the session_id inside config["configurable"].',
    ),
    CommonMistake(
      title: 'Keys that do not match the prompt',
      wrongCode: r'''prompt = ChatPromptTemplate.from_messages([
    MessagesPlaceholder("chat_history"),
    ("human", "{question}"),
])
RunnableWithMessageHistory(chain, get_history,
    input_messages_key="input", history_messages_key="history")''',
      correctCode: r'''prompt = ChatPromptTemplate.from_messages([
    MessagesPlaceholder("chat_history"),
    ("human", "{question}"),
])
RunnableWithMessageHistory(chain, get_history,
    input_messages_key="question", history_messages_key="chat_history")''',
      explanation: 'input_messages_key must match the user variable and history_messages_key must match the MessagesPlaceholder name, or LangChain cannot fill the prompt.',
    ),
  ],
  summary: [
    'LLMs are stateless — memory means resending past messages each call.',
    'Use MessagesPlaceholder("history") in the prompt for past messages.',
    'RunnableWithMessageHistory + InMemoryChatMessageHistory manage memory per session_id.',
    'ConversationBufferMemory is legacy; long histories cost more tokens.',
  ],
  quiz: [
    QuizModel(
      question:
          'How does a chatbot built on an LLM "remember" earlier messages?',
      options: [
        'The model permanently learns from every chat',
        'The previous messages are sent again with each new request',
        'OpenAI stores your chat automatically for every API call',
        'The temperature setting controls memory',
      ],
      correctAnswerIndex: 1,
      hint: 'Remember the shopkeeper with the notebook.',
      explanation: 'LLM APIs are stateless, so the app resends the conversation history every time. The model is not retrained from your chats, and temperature only controls randomness.',
    ),
    QuizModel(
      question:
          'What is the purpose of session_id in RunnableWithMessageHistory?',
      options: [
        'It sets the model name',
        'It encrypts the messages',
        'It limits the number of tokens',
        'It identifies which conversation history to load and save',
      ],
      correctAnswerIndex: 3,
      hint: 'Ali and Sara had separate memories.',
      explanation: 'The session_id is passed to your get_history function so each user or chat gets its own history. It has nothing to do with the model name or encryption.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code:
          r'''from langchain_core.chat_history import InMemoryChatMessageHistory

h = InMemoryChatMessageHistory()
h.add_user_message("Hi, I am Ali")
h.add_ai_message("Hello Ali!")
print(len(h.messages), h.messages[0].type)''',
      options: ['2 human', '2 ai', '1 human', '2 user'],
      correctAnswerIndex: 0,
      hint: 'In LangChain, a user message has the type "human".',
      explanation: 'Two messages were added and the first is a HumanMessage, whose type is "human". LangChain uses "human" rather than "user" for the type field.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
from langchain_core.messages import HumanMessage, AIMessage

prompt = ChatPromptTemplate.from_messages([
    ("system", "Be helpful."),
    MessagesPlaceholder("history"),
    ("human", "{input}"),
])
value = prompt.invoke({
    "history": [HumanMessage(content="Hi"), AIMessage(content="Hello!")],
    "input": "How are you?",
})
print(len(value.to_messages()))''',
      options: ['3', '2', '4', '5'],
      correctAnswerIndex: 2,
      hint: 'Count the system message, every history message and the new human message.',
      explanation: 'The placeholder expands into the 2 history messages, plus 1 system and 1 human message, giving 4. 3 would be correct only if the placeholder counted as a single message.',
    ),
  ],
);

const TopicModel _p6t5 = TopicModel(
  id: 'p6_t5',
  title: 'Chains & Pipelines',
  estimatedMinutes: 25,
  content: '''Real AI apps rarely need just one LLM call. You might generate a title, then write a post from that title, then translate it. LCEL lets you connect these steps into one pipeline where the output of one step becomes the input of the next.

The key building blocks (all from langchain_core.runnables):
• | (pipe) — run steps in sequence, left to right
• RunnableParallel — run several steps at the same time on the same input and get a dict of results
• RunnablePassthrough — pass the input through unchanged (handy to keep the original question)
• RunnablePassthrough.assign(key=...) — keep the input dict and add a new computed key
• RunnableLambda — turn any normal Python function into a pipeline step

A plain dict inside a pipe, like {"title": chain1, "audience": itemgetter("audience")}, is automatically treated as a RunnableParallel.

Bilkul simple hai: each step must output exactly what the next step expects — usually a dict whose keys match the next prompt's variables.''',
  analogy: 'A pipeline is like a factory line. One station cuts the fabric, the next stitches, the next packs. RunnableParallel is like having three workers handle different parts of the same order at the same time to save time.',
  whyImportant: '''Multi-step pipelines are how production LLM apps work: RAG pipelines retrieve then answer, content tools draft then edit, and analysers summarise and extract keywords in parallel. LCEL also gives you streaming, batching and async for free across the whole pipeline.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A two-step sequential pipeline: generate a blog title, then write an intro for it.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var set karo
from operator import itemgetter
# LangChain pieces
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser

# Model aur parser
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0.7)
parser = StrOutputParser()

# Step 1 - topic se title banao
title_chain = (
    # Title ka prompt
    ChatPromptTemplate.from_template("Write one catchy blog title about {topic}. Only the title.")
    | llm | parser
)
# Step 2 prompt - title aur audience dono chahiye
intro_prompt = ChatPromptTemplate.from_template(
    # Intro likhne ki instruction
    "Write a 2-sentence intro for the blog '{title}' aimed at {audience}."
)
# Pipeline: dict step 1 ka output + audience next prompt ko deta hai
full_chain = (
    {"title": title_chain, "audience": itemgetter("audience")}
    | intro_prompt | llm | parser
)
# Ek hi invoke mein dono steps chalenge
print(full_chain.invoke({"topic": "learning Python", "audience": "students"}))''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Review analyser (parallel)',
      description: 'Summarise, rate the sentiment and translate a customer review at the same time.',
      code: r'''# pip install langchain-openai langchain-core
# OPENAI_API_KEY env var zaroori hai
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser
# Parallel aur passthrough runnables
from langchain_core.runnables import RunnableParallel, RunnablePassthrough

# Model - temperature 0 for consistent analysis
llm = ChatOpenAI(model="gpt-4o-mini", temperature=0)
# Chhota helper - prompt text se chain banao
def make_chain(instruction):
    # prompt -> model -> string
    return ChatPromptTemplate.from_template(instruction + "\n\nReview: {review}") | llm | StrOutputParser()

# Teeno kaam parallel mein
analyser = RunnableParallel(
    # Original review bhi saath rakho
    original=RunnablePassthrough(),
    # Ek line ka summary
    summary=make_chain("Summarise this review in one line."),
    # Sentiment label
    sentiment=make_chain("Reply with one word: positive, negative or neutral."),
    # Urdu translation
    urdu=make_chain("Translate this review to Urdu."),
)
# Input - review dict mein
result = analyser.invoke({"review": "Delivery was fast but the shirt size was too small."})
# Har result ki key print karo
for key in ["summary", "sentiment", "urdu"]:
    # key: value
    print(f"{key}: {result[key]}")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Piping a string into a prompt that needs a dict',
      wrongCode: r'''full_chain = title_chain | intro_prompt | llm | parser
full_chain.invoke({"topic": "AI", "audience": "students"})
# error: intro_prompt expects title AND audience, got a plain string''',
      correctCode: r'''from operator import itemgetter
full_chain = (
    {"title": title_chain, "audience": itemgetter("audience")}
    | intro_prompt | llm | parser
)''',
      explanation: 'title_chain outputs a string, but intro_prompt needs a dict with two keys. Build that dict with a mapping step before the prompt.',
    ),
    CommonMistake(
      title: 'Forgetting the parser between steps',
      wrongCode: r'''title_chain = title_prompt | llm      # outputs an AIMessage object
full_chain = {"title": title_chain} | intro_prompt | llm
# the next prompt gets "content='...' response_metadata=..." as the title''',
      correctCode: r'''title_chain = title_prompt | llm | StrOutputParser()   # plain string
full_chain = {"title": title_chain} | intro_prompt | llm | StrOutputParser()''',
      explanation: 'Without StrOutputParser, the message object (with metadata) is inserted into the next prompt. Parse to a string before reusing an output.',
    ),
    CommonMistake(
      title: 'Output keys that do not match the next prompt',
      wrongCode: r'''step = RunnableParallel(text=RunnablePassthrough())
chain = step | ChatPromptTemplate.from_template("Summarise: {review}")
chain.invoke("Great product")   # KeyError: missing variable review''',
      correctCode: r'''step = RunnableParallel(review=RunnablePassthrough())
chain = step | ChatPromptTemplate.from_template("Summarise: {review}")
chain.invoke("Great product")''',
      explanation: 'The dict keys produced by one step become the variables for the next prompt. Name them exactly as the prompt placeholders.',
    ),
  ],
  summary: [
    'The | pipe runs steps in sequence; output of one is input of the next.',
    'RunnableParallel (or a plain dict) runs branches at the same time.',
    'RunnablePassthrough keeps the input; .assign() adds new keys to it.',
    'Parse outputs to strings and match dict keys to prompt variables.',
  ],
  quiz: [
    QuizModel(
      question: 'What does RunnableParallel return?',
      options: [
        'Only the output of the fastest branch',
        'A single string joining all outputs',
        'A dict with one key per branch',
        'A list of prompts',
      ],
      correctAnswerIndex: 2,
      hint:
          'Look at how result["summary"] was accessed in the review analyser.',
      explanation: 'RunnableParallel runs every branch on the same input and collects the results in a dict keyed by branch name. It waits for all branches, not just the fastest one.',
    ),
    QuizModel(
      question: 'Why is RunnablePassthrough useful in a pipeline?',
      options: [
        'It passes the input along unchanged so later steps can still use it',
        'It skips the LLM to save money',
        'It converts AIMessage objects to strings',
        'It stores chat history',
      ],
      correctAnswerIndex: 0,
      hint: 'In the review analyser it was used for the "original" key.',
      explanation: 'RunnablePassthrough forwards its input as-is, which lets you keep the original question or text next to computed values. Converting messages to strings is StrOutputParser\'s job.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.runnables import RunnableParallel, RunnableLambda

p = RunnableParallel(
    upper=RunnableLambda(lambda s: s.upper()),
    length=RunnableLambda(len),
)
print(p.invoke("ai"))''',
      options: [
        "['AI', 2]",
        "{'upper': 'ai', 'length': 2}",
        "{'upper': 'AI'}",
        "{'upper': 'AI', 'length': 2}",
      ],
      correctAnswerIndex: 3,
      hint: 'Both branches receive the same input "ai".',
      explanation: 'Each branch runs on "ai": upper gives "AI" and len gives 2, collected in a dict. The result is a dict, not a list, and upper() changes the text to capitals.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.runnables import RunnablePassthrough

chain = RunnablePassthrough.assign(total=lambda d: d["a"] + d["b"])
print(chain.invoke({"a": 2, "b": 3}))''',
      options: [
        "{'total': 5}",
        "{'a': 2, 'b': 3, 'total': 5}",
        '5',
        "{'a': 2, 'b': 3}",
      ],
      correctAnswerIndex: 1,
      hint: 'assign keeps the original keys and adds a new one.',
      explanation: 'RunnablePassthrough.assign returns the input dict plus the new total key, so a and b remain. Only {\'total\': 5} would appear if the input were not passed through.',
    ),
  ],
);

const TopicModel _p6t6 = TopicModel(
  id: 'p6_t6',
  title: 'LangChain + OpenAI Project',
  estimatedMinutes: 30,
  content: '''Time to combine everything into a mini project: a "Study Buddy" terminal chatbot that explains programming topics, remembers the conversation, and streams answers like ChatGPT.

Project plan:
1. Set up a virtual environment and install langchain-openai, langchain-core and python-dotenv.
2. Put OPENAI_API_KEY in a .env file (and add .env to .gitignore).
3. Build a ChatPromptTemplate with a system role, MessagesPlaceholder("history") and the user input.
4. Create the chain: prompt | ChatOpenAI | StrOutputParser().
5. Wrap it with RunnableWithMessageHistory for memory per session.
6. Write a while loop that reads input, streams the reply, and exits on "quit".

Production touches: trim old messages so the history does not grow forever, catch API errors so the app does not crash, and keep the model name in one config variable so you can switch models easily.

Shabash! After this project you have built the core of most real chatbot products.''',
  analogy: 'This project is like assembling a bicycle from parts you already know: the frame (prompt), the wheels (model), the chain (LCEL pipes) and the bell (streaming). Each part was simple alone — together they make something you can actually ride.',
  whyImportant: '''Projects prove skills far better than certificates. A working memory chatbot with streaming and error handling is a strong portfolio piece and is the same architecture used by support bots, tutors and internal assistants at real companies.''',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Project setup: load the key from .env and verify the model works with a quick test chain.',
      code: r'''# Terminal: pip install langchain-openai langchain-core python-dotenv
# .env file mein likho: OPENAI_API_KEY=sk-...
# .env file se env vars load karne ke liye
from dotenv import load_dotenv
# LangChain pieces
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate
from langchain_core.output_parsers import StrOutputParser

# .env load karo - OPENAI_API_KEY ab environment mein hai
load_dotenv()

# Config ek jagah - model badalna asaan
MODEL_NAME = "gpt-4o-mini"

# Quick test chain
prompt = ChatPromptTemplate.from_template("Say hello to {name} in Urdu and English.")
# Model + parser jodo
chain = prompt | ChatOpenAI(model=MODEL_NAME, temperature=0) | StrOutputParser()

# Setup sahi hai to jawab aayega
print(chain.invoke({"name": "Ali"}))''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Study Buddy chatbot',
      description: 'Full terminal chatbot with memory, streaming replies and error handling. Run it and type quit to exit.',
      code: r'''# pip install langchain-openai langchain-core python-dotenv
# Env vars load karo (.env se key)
from dotenv import load_dotenv
from langchain_openai import ChatOpenAI
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder
from langchain_core.output_parsers import StrOutputParser
from langchain_core.chat_history import InMemoryChatMessageHistory
from langchain_core.runnables.history import RunnableWithMessageHistory

# Key load karo
load_dotenv()
# Prompt: role + history + naya sawal
prompt = ChatPromptTemplate.from_messages([
    # Bot ki personality
    ("system", "You are Study Buddy, a patient Python tutor. Use short examples."),
    # Purani baatein
    MessagesPlaceholder("history"),
    # User ka naya message
    ("human", "{input}"),
])
# Chain: prompt -> model -> text
chain = prompt | ChatOpenAI(model="gpt-4o-mini", temperature=0.3) | StrOutputParser()
# Sessions ki history
store = {}
# History lane wala function
def get_history(session_id):
    # Nayi session ho to khaali history
    return store.setdefault(session_id, InMemoryChatMessageHistory())

# Memory ke saath wrap karo
bot = RunnableWithMessageHistory(chain, get_history,
                                 input_messages_key="input", history_messages_key="history")
# Session config
config = {"configurable": {"session_id": "student-1"}}

# Welcome message
print("Study Buddy ready! Type 'quit' to exit.")
# Chat loop
while True:
    # User se input lo
    user_text = input("You: ").strip()
    # quit pe band karo
    if user_text.lower() == "quit":
        # Loop khatam
        break
    # API errors se app crash na ho
    try:
        # Jawab stream karo - typing effect
        print("Buddy: ", end="")
        # Har chunk foran print
        for chunk in bot.stream({"input": user_text}, config=config):
            # Bina newline ke print
            print(chunk, end="", flush=True)
        # Jawab ke baad new line
        print()
    # Network/rate-limit waghera
    except Exception as err:
        # Friendly error, loop chalta rahe
        print(f"\nSorry, something went wrong: {err}")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting load_dotenv() or committing .env',
      wrongCode: r'''# .env exists but is never loaded
from langchain_openai import ChatOpenAI
llm = ChatOpenAI(model="gpt-4o-mini")
# OpenAIError: The api_key client option must be set
# (and .env pushed to GitHub with the key inside)''',
      correctCode: r'''from dotenv import load_dotenv
from langchain_openai import ChatOpenAI
load_dotenv()                      # reads .env into the environment
llm = ChatOpenAI(model="gpt-4o-mini")
# .gitignore must contain: .env''',
      explanation: 'A .env file does nothing until load_dotenv() runs. Always add .env to .gitignore so your key never reaches GitHub.',
    ),
    CommonMistake(
      title: 'Letting the history grow forever',
      wrongCode: r'''# every turn is appended and resent - after 200 turns
# requests get slow, expensive and hit the context limit
chain = prompt | llm | StrOutputParser()''',
      correctCode: r'''from operator import itemgetter
from langchain_core.messages import trim_messages
from langchain_core.runnables import RunnablePassthrough

# keep only the last 10 messages (token_counter=len counts messages)
trimmer = trim_messages(max_tokens=10, strategy="last",
                        token_counter=len, start_on="human")
chain = (RunnablePassthrough.assign(history=itemgetter("history") | trimmer)
         | prompt | llm | StrOutputParser())''',
      explanation: 'Every stored message is sent again on each call, so cost and latency keep rising. trim_messages keeps only the most recent part of the conversation.',
    ),
    CommonMistake(
      title: 'No error handling around API calls',
      wrongCode: r'''while True:
    text = input("You: ")
    print(bot.invoke({"input": text}, config=config))
# one network error or rate limit crashes the whole chat''',
      correctCode: r'''while True:
    text = input("You: ")
    try:
        print(bot.invoke({"input": text}, config=config))
    except Exception as err:
        print("Sorry, please try again:", err)''',
      explanation: 'Network failures and rate limits happen in real use. Catch errors so the user sees a friendly message and the chat keeps running.',
    ),
  ],
  summary: [
    'Project = prompt + ChatOpenAI + StrOutputParser + memory + a chat loop.',
    'Load the key with python-dotenv and keep .env out of Git.',
    'Use stream() for a ChatGPT-style typing effect.',
    'Trim long histories and catch API errors for production quality.',
  ],
  quiz: [
    QuizModel(
      question: 'Why do we call load_dotenv() at the start of the project?',
      options: [
        'To install LangChain',
        'To load variables like OPENAI_API_KEY from the .env file into the environment',
        'To create a virtual environment',
        'To speed up the model',
      ],
      correctAnswerIndex: 1,
      hint: 'Where is the API key stored in this project?',
      explanation: 'load_dotenv() reads key=value pairs from .env and puts them in the environment, where ChatOpenAI looks for the key. It does not install packages or create virtual environments.',
    ),
    QuizModel(
      question: 'What is the main benefit of using stream() instead of invoke() in a chatbot?',
      options: [
        'The answer is cheaper',
        'The answer is more accurate',
        'Users see text appear immediately, piece by piece, instead of waiting for the full reply',
        'It saves the chat history automatically',
      ],
      correctAnswerIndex: 2,
      hint: 'Think about the ChatGPT typing effect.',
      explanation: 'Streaming sends tokens as they are generated, so the app feels fast and responsive. It costs the same and does not change accuracy — memory is handled by RunnableWithMessageHistory, not by stream().',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code: r'''from langchain_core.output_parsers import JsonOutputParser

parser = JsonOutputParser()
data = parser.parse('{"topic": "loops", "level": 2}')
print(data["level"] * 2)''',
      options: ['22', '"2""2"', '4', 'TypeError'],
      correctAnswerIndex: 2,
      hint: 'JsonOutputParser turns JSON text into a Python dict with real numbers.',
      explanation: 'The parser converts the JSON text into a dict where level is the int 2, so 2 * 2 = 4. "22" would only happen if level were the string "2".',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print? (No API call needed.)',
      code:
          r'''from langchain_core.chat_history import InMemoryChatMessageHistory

store = {}

def get_history(session_id):
    return store.setdefault(session_id, InMemoryChatMessageHistory())

get_history("ali").add_user_message("Hi")
get_history("sara").add_user_message("Salam")
get_history("ali").add_user_message("How are you?")
print(len(store), len(store["ali"].messages))''',
      options: ['3 3', '2 1', '3 2', '2 2'],
      correctAnswerIndex: 3,
      hint: 'setdefault creates a history only the first time a session_id is seen.',
      explanation: 'Only two sessions exist (ali and sara), and ali\'s history received two messages, so it prints 2 2. "3 3" assumes a new history is created on every call, which setdefault prevents.',
    ),
  ],
);

const PhaseModel phase6 = PhaseModel(
  id: 6,
  title: 'LangChain',
  description: 'Build LLM apps with LangChain: prompt templates, chains, pipelines and chatbot memory.',
  icon: Icons.link_rounded,
  topics: [_p6t1, _p6t2, _p6t3, _p6t4, _p6t5, _p6t6],
);
