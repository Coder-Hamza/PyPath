import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

const TopicModel _p10t1 = TopicModel(
  id: 'p10_t1',
  title: 'Building Your Portfolio',
  estimatedMinutes: 20,
  content: '''A portfolio is proof. Certificates say "I studied"; a portfolio says "I can build". For a beginner AI engineer, 3 to 5 solid projects beat 20 half-finished tutorials.

A strong beginner portfolio has variety:
• One Python automation tool (e.g. a file organiser or Excel report generator)
• One data project (cleaning + analysis + charts, e.g. Pakistani cricket or weather data)
• One LLM app (chatbot or summariser using the OpenAI API)
• One RAG or agent project (chat with PDFs, support agent with tools)
• Bonus: something deployed with a live link (Streamlit, Render, Hugging Face Spaces)

Every project needs:
1. A clear README — problem, solution, tech stack, how to run, screenshot or GIF
2. Clean code — good names, no API keys, a requirements.txt
3. A live demo or a short video if possible
4. A short "what I learned / what I would improve" section

Samjho aise: pick projects that solve a real problem — a Roman-Urdu customer-support bot for a local shop is more memorable than yet another Titanic notebook.''',
  analogy: 'A portfolio is like a tailor\'s shop window. Customers don\'t ask to see his diploma — they look at the finished suits on display and decide in seconds if they trust him.',
  whyImportant: 'Recruiters and freelance clients spend very little time on each candidate, and a live demo plus a clear README answers their main question fast: "can this person deliver?". For self-taught developers without a CS degree, the portfolio is often the single biggest factor in getting interviews.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A README template for one portfolio project. Copy it into README.md and fill in the parts in brackets.',
      code: r'''<!-- Title + one-line pitch: kya banaya aur kis ke liye -->
# Shop Support Bot - AI assistant for small online stores

<!-- Live link aur video sab se upar - recruiter pehle yahi dekhta hai -->
**Live demo:** [your-app-link] | **Video:** [2-minute walkthrough link]

<!-- Problem: real problem batao, numbers ho to aur acha -->
## Problem
Small shops answer the same order-status questions on WhatsApp all day.

<!-- Solution: aap ne kya banaya, simple words mein -->
## Solution
A chatbot that answers order questions in English and Roman Urdu, and asks a human before any refund.

<!-- Tech stack: keywords jo recruiters search karte hain -->
## Tech Stack
Python, OpenAI API (tool calling), FastAPI, SQLite, Docker

<!-- Screenshot ya GIF - ek tasveer hazaar lafzon ke barabar -->
![Demo screenshot](docs/demo.png)

<!-- How to run: copy-paste steps, key env variable mein -->
## Run Locally
1. pip install -r requirements.txt
2. Set OPENAI_API_KEY in a .env file  <!-- key code mein nahi, .env mein -->
3. uvicorn app:app --reload

<!-- Learnings: honesty + growth mindset dikhata hai -->
## What I Learned / Next Steps
Prompt-injection protection, logging tool calls. Next: add Urdu voice notes.''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Portfolio readiness checker',
      description: 'A small Python script that scores each project against a checklist so you know what to fix before applying.',
      code: r'''# Har project ke liye checklist - True matlab ho gaya
projects = {
    "Shop Support Bot": {"readme": True, "live_demo": True, "screenshot": True, "no_secrets": True},  # sab tayyar
    "Cricket Analysis": {"readme": True, "live_demo": False, "screenshot": True, "no_secrets": True},  # demo baqi
    "PDF Chat (RAG)": {"readme": False, "live_demo": False, "screenshot": False, "no_secrets": True},  # kaafi kaam baqi
}

# Har project ka score nikalo
for name, checks in projects.items():
    # True values ko gin lo (True = 1, False = 0)
    score = sum(checks.values())
    # Jo cheezein baqi hain unki list
    missing = [item for item, done in checks.items() if not done]
    # 4 mein se 4 ho to ready, warna kaam baqi
    status = "READY" if score == len(checks) else "TODO: " + ", ".join(missing)
    # Result print karo
    print(f"{name:<18} {score}/{len(checks)}  {status}")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Only tutorial clones in the portfolio',
      wrongCode: r'''Projects:
- Titanic survival prediction (Kaggle tutorial)
- To-do app (YouTube tutorial)
- Iris classifier''',
      correctCode: r'''Projects:
- Roman-Urdu support bot for a local clothing shop (RAG + tools)
- Lahore air-quality dashboard with live data (pandas + Streamlit)
- Invoice PDF extractor that saves an accountant 3 hours a week''',
      explanation: 'Recruiters have seen the classic tutorial projects hundreds of times. A project that solves a specific real problem shows initiative and makes you memorable.',
    ),
    CommonMistake(
      title: 'A repo with no README',
      wrongCode: r'''my-project/
  main.py
  test2_final_FINAL.py''',
      correctCode: r'''my-project/
  README.md          # problem, demo link, how to run
  requirements.txt
  app.py
  docs/demo.png''',
      explanation: 'Without a README nobody knows what the project does or how to run it, and most reviewers will simply move on. The README is the front door of every project.',
    ),
    CommonMistake(
      title: 'Pushing API keys with the project',
      wrongCode: r'''# app.py
client = OpenAI(api_key="sk-proj-...")''',
      correctCode: r'''# app.py
client = OpenAI()   # reads OPENAI_API_KEY from the environment
# .gitignore contains: .env''',
      explanation: 'A leaked key in a public portfolio repo can be abused within minutes and also tells reviewers you are careless with security. Use environment variables and .gitignore.',
    ),
  ],
  summary: [
    '3-5 real, finished projects beat many half-done tutorials.',
    'Mix: automation, data, LLM app, RAG/agent, plus one deployed demo.',
    'Every project needs a clear README with demo, stack and run steps.',
    'Solve real (often local) problems to stand out.',
  ],
  quiz: [
    QuizModel(
      question: 'Which project is most likely to impress a recruiter?',
      options: [
        'A copied Titanic notebook',
        'Twenty unfinished tutorial repos',
        'A deployed support bot for a real shop with a clear README and demo',
        'A list of online course certificates',
      ],
      correctAnswerIndex: 2,
      hint: 'Think "proof that you can deliver something real".',
      explanation: 'A deployed, documented project that solves a real problem proves you can build end to end. Certificates and tutorial clones show learning, but not that you can ship.',
    ),
    QuizModel(
      question: 'What should come near the top of a project README?',
      options: [
        'A live demo link or screenshot and a one-line description of the problem it solves',
        'Your full life story',
        'The complete source code pasted in',
        'Your API key so others can test it',
      ],
      correctAnswerIndex: 0,
      hint: 'Reviewers decide in seconds — what helps them most?',
      explanation: 'The pitch and the demo let a reviewer understand the project quickly. Pasting all the code makes it unreadable, and an API key must never be in a README.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''projects = [
    {"name": "A", "live": True, "readme": True},
    {"name": "B", "live": False, "readme": True},
    {"name": "C", "live": True, "readme": False},
]
ready = [p["name"] for p in projects if p["live"] and p["readme"]]
print(ready)''',
      options: ["['A', 'B', 'C']", "['A']", "['A', 'C']", "['B']"],
      correctAnswerIndex: 1,
      hint: '"and" needs BOTH conditions to be True.',
      explanation: 'Only project A is both live and has a README. C is live but has no README, so "and" filters it out — that is the tempting wrong answer.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''checks = {"readme": True, "demo": False, "tests": True, "deployed": True}
score = sum(checks.values())
print(f"{score}/{len(checks)}")''',
      options: ['4/4', '1/4', 'TypeError', '3/4'],
      correctAnswerIndex: 3,
      hint: 'In Python, True counts as 1 and False as 0.',
      explanation: 'sum adds True as 1 and False as 0, so three True values give 3, and there are 4 keys. No TypeError happens because bool is a subclass of int.',
    ),
  ],
);

const TopicModel _p10t2 = TopicModel(
  id: 'p10_t2',
  title: 'GitHub Profile Polish',
  estimatedMinutes: 15,
  content: '''Your GitHub profile is your developer CV. Recruiters and clients often open it before they read your resume.

Quick wins:
• A profile README — create a public repo with exactly your username; its README.md shows on your profile
• A clear photo and bio: "Python & AI Engineer | LLM apps, RAG, agents | Lahore, Pakistan"
• Pin your best 4-6 repos (Customize your pins on the profile page)
• Every pinned repo: description, topics/tags, README, and a live link in the "About" box

Repo hygiene:
1. A .gitignore (venv, __pycache__, .env)
2. A requirements.txt so others can install it
3. Meaningful commit messages: "Add retry logic to API client", not "update" or "asdf"
4. No secrets — if a key was ever pushed, revoke it immediately, then clean the history

Yaad rakho: the green contribution graph is nice, but quality beats streaks. A few well-documented repos are worth more than hundreds of empty commits.''',
  analogy: 'Your GitHub is like a restaurant\'s kitchen with a glass wall. Customers peek in — if it is clean and organised, they trust the food; if there are dirty dishes everywhere, they walk away.',
  whyImportant: 'For developers, GitHub is public proof of how you actually code — structure, naming, documentation and consistency. A polished profile can get you messages from recruiters and makes your resume links worth clicking.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A profile README template. Put it in a repo named exactly like your GitHub username.',
      code: r'''<!-- Heading: naam + ek line ka role -->
# Hi, I'm Ayesha - Python & AI Engineer

<!-- 2-3 lines: kya karti hoon aur kis cheez mein interest hai -->
I build LLM apps, RAG systems and AI agents with Python. Based in Karachi, open to remote work.

<!-- Current focus - dikhata hai ke aap active seekh rahe ho -->
## Currently
- Building a Roman-Urdu customer-support agent
- Learning LangGraph and evaluation of LLM apps  <!-- naya skill jo seekh rahe ho -->

<!-- Skills: short list, jhoot nahi - interview mein poocha jayega -->
## Tech
Python | SQL | pandas | OpenAI API | LangChain | FastAPI | Docker | Git

<!-- Best projects with links - pinned repos ke saath match karein -->
## Featured Projects
- [Shop Support Bot](https://github.com/your-username/shop-support-bot) - tool-calling agent with human approval
- [PDF Chat](https://github.com/your-username/pdf-chat) - RAG over Urdu and English PDFs

<!-- Contact: professional links only -->
## Contact
[LinkedIn](https://linkedin.com/in/your-name) | your.email@example.com''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Repo hygiene checker',
      description: 'A Python script that checks a project folder for the files every public repo should (and should not) have.',
      code: r'''from pathlib import Path   # files check karne ke liye

# Kis folder ko check karna hai ("." = current folder)
repo = Path(".")

# Yeh files honi chahiye
must_have = ["README.md", ".gitignore", "requirements.txt"]
# Yeh files kabhi push nahi honi chahiye
never_push = [".env", "credentials.json"]

# Missing zaroori files dhoondo
missing = [f for f in must_have if not (repo / f).exists()]
# Khatarnak files dhoondo
danger = [f for f in never_push if (repo / f).exists()]

# .gitignore mein .env hai ya nahi
ignore_text = (repo / ".gitignore").read_text() if (repo / ".gitignore").exists() else ""
# Report print karo
print("Missing files:", missing or "none")
# Agar secret file hai aur ignore nahi, to warning
if danger and ".env" not in ignore_text:
    print("WARNING: secret files present and not ignored:", danger)  # khatra - fauran theek karo
# Sab theek ho to shabash
if not missing and not danger:
    print("Repo looks clean!")  # sab theek''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Meaningless commit messages',
      wrongCode: r'''git commit -m "update"
git commit -m "fix"
git commit -m "asdfgh"''',
      correctCode: r'''git commit -m "Add PDF upload endpoint"
git commit -m "Fix crash when the OpenAI API times out"
git commit -m "Update README with deployment steps"''',
      explanation: 'Commit history shows how you work in a team. Clear messages describe WHAT changed and make your repos look professional.',
    ),
    CommonMistake(
      title: 'Pushing the virtual environment and caches',
      wrongCode: r'''my-app/
  venv/            # thousands of files
  __pycache__/
  .env''',
      correctCode: r'''# .gitignore
venv/
__pycache__/
.env''',
      explanation: 'venv and caches bloat the repo and .env leaks secrets. A .gitignore keeps the repo small, clean and safe.',
    ),
    CommonMistake(
      title: 'Just deleting a leaked key in a new commit',
      wrongCode: r'''# remove the key from app.py
git commit -m "remove key"   # key is still in the history!''',
      correctCode: r'''# 1. Revoke the key in your provider dashboard FIRST
# 2. Create a new key and keep it in .env
# 3. Optionally clean history (e.g. git filter-repo) and force-push''',
      explanation: 'Old commits keep the key visible to anyone. Revoking it is the only real fix — cleaning history is extra.',
    ),
  ],
  summary: [
    'Create a profile README (repo named exactly as your username).',
    'Pin 4-6 best repos, each with description, README and live link.',
    'Use .gitignore, requirements.txt and meaningful commit messages.',
    'Never push secrets; if leaked, revoke the key immediately.',
  ],
  quiz: [
    QuizModel(
      question: 'How do you make a README appear on your GitHub profile page?',
      options: [
        'Upload it in account settings',
        'Create a public repo with the same name as your username and add README.md',
        'Name any repo "profile"',
        'Email GitHub support',
      ],
      correctAnswerIndex: 1,
      hint: 'It is a special repository with a special name.',
      explanation: 'GitHub shows README.md from the public repo that matches your username on your profile. A repo named "profile" is just a normal repo.',
    ),
    QuizModel(
      question: 'You accidentally pushed an API key. What is the MOST important first step?',
      options: [
        'Make a new commit that deletes it',
        'Rename the file',
        'Make the repo private and forget about it',
        'Revoke the key in the provider dashboard',
      ],
      correctAnswerIndex: 3,
      hint: 'Assume someone has already copied it.',
      explanation: 'Once pushed, the key must be treated as stolen, so revoking it is the only safe fix. A deleting commit still leaves the key in the git history.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''commits = [3, 0, 5, 0, 2, 1, 0]
active = sum(1 for c in commits if c > 0)
print(active, max(commits))''',
      options: ['4 5', '11 5', '7 5', '4 3'],
      correctAnswerIndex: 0,
      hint: 'Count the days with at least one commit, not the commits themselves.',
      explanation: 'Four days have more than 0 commits (3, 5, 2, 1) and the maximum is 5. 11 would be the total number of commits, which is sum(commits).',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''files = ["app.py", "README.md", ".env"]
needed = ["README.md", ".gitignore", "requirements.txt"]
missing = [f for f in needed if f not in files]
print(missing)''',
      options: [
        "['.env']",
        "['README.md']",
        "['.gitignore', 'requirements.txt']",
        '[]',
      ],
      correctAnswerIndex: 2,
      hint: 'Loop over needed and keep the ones NOT found in files.',
      explanation: 'README.md exists, but .gitignore and requirements.txt do not, so both are missing. .env is in files but not in needed, so it is never checked.',
    ),
  ],
);

const TopicModel _p10t3 = TopicModel(
  id: 'p10_t3',
  title: 'LinkedIn for Developers',
  estimatedMinutes: 15,
  content: '''LinkedIn is where recruiters search for candidates — locally and internationally. A good profile makes them find YOU, even when you are not applying.

Profile essentials:
• Photo — clear face, plain background, professional but friendly
• Headline — not just "Student". Use: role + skills + value, e.g. "Python Developer | LLM Apps, RAG & AI Agents | Building chatbots for small businesses"
• About — 3 short paragraphs: who you are, what you build, what you are looking for
• Featured — links to your best projects, demo videos, GitHub
• Skills — add the keywords recruiters search: Python, SQL, OpenAI API, LangChain, FastAPI
• Open to Work — set the roles and locations (you can make it visible to recruiters only)

Being active matters:
1. Post about what you build — a short demo video plus "what I learned" works well
2. Comment thoughtfully on posts from people in your target field
3. Send connection requests with a short, personal note — not a copy-paste ask for a job

Yaad rakho: consistency beats perfection. One honest project post a week builds more trust than one viral post a year.''',
  analogy: 'LinkedIn is like a shop sign on a busy road. A blank board with "Student" gets ignored; a clear sign that says "Fresh chatbots made here — see samples inside" makes people stop and walk in.',
  whyImportant: 'Many tech jobs and freelance clients come through LinkedIn searches, referrals and posts rather than formal applications. A keyword-rich profile and regular project posts turn LinkedIn into an inbound lead machine instead of a place you only visit when job hunting.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A headline and About-section template. Replace the bracketed parts with your own details.',
      code: r'''<!-- HEADLINE: role | skills | value (LinkedIn caps the length, keep it short) -->
Python & AI Developer | LLM Apps, RAG, AI Agents | I build chatbots that save small businesses time

<!-- ABOUT para 1: aap kaun ho, ek line mein -->
I'm a self-taught Python developer from [city] focused on practical AI: chatbots, document Q&A and automation.

<!-- ABOUT para 2: kya banaya hai - proof with numbers -->
Recently I built [project], a [what it does] that [result, e.g. answers 80% of order questions automatically].

<!-- ABOUT para 3: kya dhoond rahe ho + contact -->
I'm open to junior AI/Python roles and freelance projects. Message me or email [your.email@example.com].

<!-- SKILLS: woh keywords jo recruiters search karte hain -->
Python, SQL, pandas, OpenAI API, LangChain, RAG, FastAPI, Docker, Git''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Headline and post helper',
      description: 'A Python helper that builds headline options from your skills, checks their length, and drafts a project post.',
      code: r'''# Aapki details - apni values daalo
role = "Python & AI Developer"
skills = ["LLM Apps", "RAG", "AI Agents", "FastAPI"]  # top skills
value = "I build chatbots for small businesses"  # aap kya value dete ho
# Headline ki safe length (LinkedIn limit se kam rakhna behtar)
MAX_LEN = 200

# Teen headline options banao
options = [
    f"{role} | {', '.join(skills[:3])}",                  # role + skills
    f"{role} | {' | '.join(skills[:2])} | {value}",       # role + skills + value
    f"{value} | {role}",                                  # value pehle
]
# Har option ki length check karo
for h in options:
    # Limit se lambi ho to warning
    flag = "OK" if len(h) <= MAX_LEN else "TOO LONG"
    print(f"[{flag}] ({len(h)} chars) {h}")  # option + length dikhao

# Project post ka draft - hook, kya banaya, seekha, call to action
post = (f"I just built a support chatbot using {skills[0]} and {skills[1]}!\n"
        "It answers order questions in English and Roman Urdu.\n"  # kya karta hai
        "Biggest lesson: always add human approval for risky actions.\n"  # kya seekha
        "Demo link in comments - feedback welcome!")  # call to action
# Draft print karo
print("\n" + post)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'A headline that says nothing',
      wrongCode: r'''Student at XYZ University''',
      correctCode: r'''CS Student | Python & AI Developer | Building RAG chatbots and AI agents''',
      explanation: 'Recruiters search by skills and role keywords. "Student" alone hides everything you can do; the headline appears in every search result and comment.',
    ),
    CommonMistake(
      title: 'Copy-paste connection requests asking for jobs',
      wrongCode:
          r'''Sir please give me job. I am fresher. Kindly check my CV.''',
      correctCode:
          r'''Hi Sana, I enjoyed your post on RAG evaluation. I'm building a
Roman-Urdu support bot and would love to follow your work. Thanks!''',
      explanation: 'A personal, specific note starts a relationship; a generic job request is usually ignored. Referrals come from relationships, not from cold demands.',
    ),
    CommonMistake(
      title: 'Listing skills you cannot defend',
      wrongCode:
          r'''Skills: Python, Java, C++, Rust, Kubernetes, TensorFlow, PyTorch,
Blockchain, Computer Vision, Quantum Computing''',
      correctCode:
          r'''Skills: Python, SQL, pandas, OpenAI API, LangChain, FastAPI, Git
(each one backed by a project you can show)''',
      explanation: 'Interviewers ask about anything on your profile. A focused list you can prove is far stronger than a long list that falls apart under one question.',
    ),
  ],
  summary: [
    'Headline = role + skills + value, not just "Student".',
    'About in 3 short paragraphs; add Featured projects and keyword skills.',
    'Post your builds regularly and comment thoughtfully.',
    'Send personal connection notes; relationships lead to referrals.',
  ],
  quiz: [
    QuizModel(
      question: 'Why should your LinkedIn headline include skill keywords like "Python" and "RAG"?',
      options: [
        'LinkedIn charges less for keyword headlines',
        'Recruiters search by keywords, so they help you appear in results',
        'Keywords hide your profile from spam',
        'It is required to create an account',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about how a recruiter finds candidates.',
      explanation: 'Recruiters type skills and job titles into search, and your headline is one of the strongest signals. Keywords have nothing to do with pricing or spam protection.',
    ),
    QuizModel(
      question: 'Which LinkedIn activity is most likely to bring opportunities over time?',
      options: [
        'Sending the same "please give me a job" message to 500 people',
        'Changing your profile photo every week',
        'Posting regular short demos of projects you built and what you learned',
        'Only logging in when you need a job',
      ],
      correctAnswerIndex: 2,
      hint: 'What builds trust and visibility at the same time?',
      explanation: 'Regular project posts show real skills and keep you visible to your network. Mass generic messages are usually ignored and can even look like spam.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''skills = ["Python", "SQL", "LangChain", "FastAPI"]
headline = " | ".join(skills[:3])
print(headline)''',
      options: [
        'Python | SQL | LangChain | FastAPI',
        'Python | SQL | LangChain',
        'Python | SQL',
        'Python SQL LangChain',
      ],
      correctAnswerIndex: 1,
      hint: 'skills[:3] takes items at index 0, 1 and 2.',
      explanation: 'The slice keeps the first three skills, and join puts " | " between them. FastAPI is at index 3, which [:3] excludes.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''headline = "AI Engineer"
print(len(headline) <= 220, headline.lower().count("ai"))''',
      options: ['True 2', 'False 1', '11 1', 'True 1'],
      correctAnswerIndex: 3,
      hint: 'Look for "ai" inside "ai engineer" carefully.',
      explanation: 'The headline has 11 characters, so the comparison is True, and "ai engineer" contains "ai" only once at the start. "engineer" does not contain "ai", so 2 is wrong.',
    ),
  ],
);

const TopicModel _p10t4 = TopicModel(
  id: 'p10_t4',
  title: 'Resume Writing (Tech)',
  estimatedMinutes: 20,
  content: '''A tech resume has one job: get you an interview. Recruiters skim it quickly, and many companies first pass it through an ATS (Applicant Tracking System) that searches for keywords.

Structure for a junior developer (1 page):
1. Header — name, email, phone, city, LinkedIn, GitHub, portfolio link
2. Summary — 2 lines: who you are and what you build
3. Skills — grouped: Languages, AI/ML, Tools
4. Projects — 3-4 best ones, each with 2-3 bullets and a link
5. Experience — internships, freelance, part-time (even non-tech, if relevant)
6. Education and certifications

Write bullets with the formula: Action verb + what you did + tech used + result (with a number). Example: "Built a RAG chatbot with LangChain and Chroma that answers 200+ policy questions, cutting HR email volume by ~30%".

Tips:
• Use a simple one-column layout — fancy tables and graphics can confuse ATS tools
• Match keywords from the job description (honestly)
• Save as PDF named like Ali_Khan_Python_Developer.pdf
• No photo, CNIC number, father's name or full home address needed for most tech jobs''',
  analogy: 'A resume is like a movie trailer. It doesn\'t show the whole film — just the best scenes, fast, so the viewer wants to buy a ticket (the interview).',
  whyImportant: 'Even skilled developers get rejected when their resume is vague or unreadable by ATS software. A focused, keyword-matched resume with measurable results dramatically increases how many interviews you get from the same number of applications.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A one-page resume template for a junior Python/AI developer, with notes in comments.',
      code: r'''<!-- HEADER: contact + links (GitHub aur portfolio zaroor) -->
ALI KHAN | Python & AI Developer
ali.khan@example.com | +92-3XX-XXXXXXX | Lahore | linkedin.com/in/alikhan | github.com/alikhan  <!-- contact + links ek line mein -->

<!-- SUMMARY: 2 lines, role + kya banate ho -->
Python developer building LLM apps, RAG systems and automation tools. Shipped 4 deployed projects.

<!-- SKILLS: groups mein, job description ke keywords -->
Languages: Python, SQL | AI: OpenAI API, LangChain, RAG, embeddings | Tools: FastAPI, Docker, Git

<!-- PROJECTS: Action verb + kya + tech + result (number) -->
Shop Support Agent (github.com/alikhan/shop-agent)
- Built a tool-calling agent with the OpenAI API that answers order-status questions in English and Roman Urdu  <!-- verb + tech + kya kiya -->
- Added human approval for refunds and logged 100% of tool calls for auditing  <!-- safety + number -->

<!-- EXPERIENCE: freelance bhi count hota hai -->
Freelance Python Developer, Upwork | 2025 - Present
- Automated Excel reporting for 3 clients with pandas, saving ~6 hours per week each  <!-- result with numbers -->

<!-- EDUCATION: short -->
BS Computer Science, [University], 2026''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Resume bullet checker',
      description: 'A Python script that flags weak bullets: no action verb, weak phrases, or no number.',
      code: r'''# Weak shuruaat jo recruiters ko pasand nahi
WEAK_STARTS = ("responsible for", "worked on", "helped with", "involved in")
# Kuch strong action verbs
STRONG_VERBS = {"built", "automated", "reduced", "designed", "deployed", "improved"}

# Aapke resume ke bullets
bullets = [
    "Responsible for testing the app",  # weak bullet
    "Built a RAG chatbot that answers 200+ HR questions",  # strong bullet
    "Worked on API integration",  # weak, no number
    "Automated weekly sales reports, saving 5 hours per week",  # strong, with result
]

# Har bullet ko check karo
for b in bullets:
    text = b.lower()                                    # case ignore
    problems = []                                       # masle yahan jama
    # Weak phrase se shuru to masla
    if text.startswith(WEAK_STARTS):
        problems.append("weak start")  # masla note karo
    # Pehla lafz strong verb nahi
    elif text.split()[0] not in STRONG_VERBS:
        problems.append("use an action verb")  # verb chahiye
    # Koi number nahi = result measurable nahi
    if not any(ch.isdigit() for ch in b):
        problems.append("add a number/result")  # number chahiye
    # Result print karo
    print("OK  " if not problems else "FIX ", b, problems or "")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Duty lists instead of results',
      wrongCode: r'''- Responsible for making APIs
- Worked on database''',
      correctCode:
          r'''- Built 6 FastAPI endpoints for an order system used by 2 shops
- Reduced report query time from 8s to 1s by adding SQL indexes''',
      explanation: 'Recruiters want impact, not duties. Action verb + tech + measurable result shows what you actually achieved.',
    ),
    CommonMistake(
      title: 'Fancy two-column design with graphics',
      wrongCode:
          r'''[photo] [skill bars: Python 90%] [icons] [text inside tables]''',
      correctCode: r'''Simple one-column layout, standard headings
(Summary, Skills, Projects, Experience, Education), saved as PDF''',
      explanation: 'Many ATS tools read columns, tables and graphics badly, and "Python 90%" bars mean nothing. Clean text is easier for both software and humans.',
    ),
    CommonMistake(
      title: 'One generic resume for every job',
      wrongCode: r'''Same resume sent to "Data Analyst", "Django Developer"
and "AI Engineer" roles''',
      correctCode: r'''Base resume + small tweaks per job:
- reorder projects (most relevant first)
- mirror honest keywords from the job description''',
      explanation: 'ATS and recruiters match your resume against the job description. Ten minutes of tailoring per application often doubles your response rate.',
    ),
  ],
  summary: [
    'One page, simple one-column layout, saved as PDF.',
    'Bullets: action verb + what + tech + measurable result.',
    'Projects with links matter most for juniors.',
    'Tailor keywords honestly to each job description.',
  ],
  quiz: [
    QuizModel(
      question: 'What is an ATS?',
      options: [
        'A coding test platform',
        'A type of Python package',
        'Software companies use to store and filter resumes, often by keywords',
        'A government job portal',
      ],
      correctAnswerIndex: 2,
      hint: 'It stands for Applicant Tracking System.',
      explanation: 'An ATS stores applications and helps recruiters search and filter them, often by keywords. It is not a coding test, which is why keyword matching and simple layouts matter.',
    ),
    QuizModel(
      question: 'Which resume bullet is strongest?',
      options: [
        'Automated invoice processing with Python, cutting manual work from 10 to 2 hours a week',
        'Responsible for Python tasks',
        'Worked on many projects',
        'Hard-working team player with passion',
      ],
      correctAnswerIndex: 0,
      hint: 'Look for an action verb, a tool and a number.',
      explanation: 'It has an action verb, the technology and a measurable result. "Responsible for Python tasks" describes a duty with no impact.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''bullet = "Built a RAG chatbot that cut support time by 40%"
has_number = any(ch.isdigit() for ch in bullet)
print(bullet.split()[0], has_number)''',
      options: ['Built True', 'Built False', 'B True', 'built True'],
      correctAnswerIndex: 0,
      hint: 'split() breaks the text into words; "40" contains digits.',
      explanation: 'The first word is "Built" (case is kept) and "40" has digits, so has_number is True. "built" in lowercase would need .lower() first.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''bullets = ["Responsible for testing", "Reduced load time by 2s", "Worked on API"]
weak = ("Responsible", "Worked", "Helped")
strong = [b for b in bullets if not b.startswith(weak)]
print(len(strong))''',
      options: ['3', '2', '1', '0'],
      correctAnswerIndex: 2,
      hint: 'startswith accepts a tuple and checks every prefix in it.',
      explanation: 'Two bullets start with a weak word, so only "Reduced load time by 2s" remains and the length is 1. 2 would mean only one bullet was filtered out.',
    ),
  ],
);

const TopicModel _p10t5 = TopicModel(
  id: 'p10_t5',
  title: 'Finding Jobs (Upwork/LinkedIn/Local)',
  estimatedMinutes: 20,
  content: '''There are three main roads to your first paid Python/AI work, and you can walk them at the same time:

• LinkedIn Jobs and posts — use filters (Remote, Entry level, Past week), turn on job alerts, and also search posts for "hiring Python" because many roles are shared only as posts
• Freelance platforms — Upwork, Fiverr and others. Start with small, well-defined jobs (scripts, scraping, automation, chatbot fixes) to build reviews
• Local market — software houses in Lahore, Karachi, Islamabad and other cities, Rozee.pk and company career pages, university job fairs, tech meetups and community groups

A smart weekly routine:
1. Apply to a focused number of good-fit jobs (quality over spamming)
2. Tailor your resume or proposal for each one
3. Track every application in a sheet or script
4. Follow up politely after about a week if you have not heard back
5. Keep building and posting one project update every week

Referrals are the fastest road: a message from someone inside the company gets your resume read. Build them by helping others, joining communities and staying in touch with classmates.

Yaad rakho: rejections and no-replies are normal for everyone. Job hunting is a numbers game plus a quality game — track, improve, repeat.''',
  analogy: 'Job hunting is like fishing with several lines in different ponds. LinkedIn, Upwork and local companies are different ponds; your tracker tells you which bait (resume version) is actually getting bites.',
  whyImportant: 'Most beginners apply randomly, forget where they applied, and give up after a few rejections. A tracked, multi-channel approach shows what works, keeps you consistent and makes follow-ups easy — which is what actually leads to offers.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A simple job-application tracker that saves applications to a CSV file and shows counts by status.',
      code: r'''import csv                        # CSV file mein save karne ke liye
from collections import Counter   # status ginne ke liye
from pathlib import Path          # file exist karti hai ya nahi

FILE = Path("applications.csv")   # tracker file ka naam
FIELDS = ["company", "role", "source", "date", "status"]   # columns

def add_application(**row):
    new_file = not FILE.exists()                       # pehli baar?
    with FILE.open("a", newline="", encoding="utf-8") as f:  # append mode mein kholo
        writer = csv.DictWriter(f, fieldnames=FIELDS)  # dict likhne wala
        if new_file:  # nayi file hai?
            writer.writeheader()                       # header sirf ek dafa
        writer.writerow(row)                           # nayi row add

# Kuch applications add karo (example data)
add_application(company="TechSoft", role="Junior Python Dev", source="LinkedIn", date="2026-03-01", status="applied")
add_application(company="Client A", role="Scraping script", source="Upwork", date="2026-03-02", status="interview")  # doosri application

# File parho aur status ke hisaab se gino
with FILE.open(encoding="utf-8") as f:
    rows = list(csv.DictReader(f))                     # har row ek dict
print("Total:", len(rows))                             # kul applications
print(Counter(r["status"] for r in rows))              # status summary''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Follow-up reminder',
      description: 'Find applications older than 7 days with no reply, so you know whom to follow up with today.',
      code: r'''from datetime import date   # dates compare karne ke liye

# Applications ki list (example data)
apps = [
    {"company": "TechSoft", "applied": date(2026, 3, 1), "status": "applied"},  # 9 din purani
    {"company": "DataWorks", "applied": date(2026, 3, 8), "status": "applied"},  # sirf 2 din
    {"company": "AI Labs", "applied": date(2026, 2, 25), "status": "interview"},  # interview mil gaya
]
# "Aaj" ki date fix rakhi taake output same aaye (asal mein date.today())
today = date(2026, 3, 10)
# Kitne din baad follow-up karna hai
FOLLOW_UP_DAYS = 7

# Har application check karo
for app in apps:
    waited = (today - app["applied"]).days            # kitne din guzar gaye
    # Sirf jinka jawab nahi aaya aur 7+ din ho gaye
    if app["status"] == "applied" and waited >= FOLLOW_UP_DAYS:
        print(f"Follow up with {app['company']} ({waited} days)")  # follow-up ka waqt
    else:  # warna intezar
        print(f"Wait: {app['company']} ({waited} days, {app['status']})")  # abhi ruko

# Polite follow-up message template
print("Hi, I applied for the Python Developer role on 1 March and remain very interested. Happy to share more work samples.")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Mass-applying with the same generic message',
      wrongCode: r'''for job in all_jobs:          # 200 jobs a day
    send(job, same_cv, "Dear Sir, I am interested.")''',
      correctCode: r'''for job in good_fit_jobs:     # 5-10 a day
    send(job, tailored_cv(job), personal_note(job))''',
      explanation: 'Generic applications get generic rejections. Fewer, tailored applications to roles that fit you get far more replies.',
    ),
    CommonMistake(
      title: 'Not tracking applications',
      wrongCode: r'''# "I think I applied there... maybe last month?"''',
      correctCode: r'''company,role,source,date,status
TechSoft,Junior Python Dev,LinkedIn,2026-03-01,applied''',
      explanation: 'Without tracking you can\'t follow up, can\'t see which source works, and may embarrassingly apply twice. A simple sheet or CSV fixes all three.',
    ),
    CommonMistake(
      title: 'Ignoring the local market',
      wrongCode: r'''Only applying to remote USD jobs on Upwork''',
      correctCode:
          r'''Mix: remote jobs + freelance gigs + local software houses,
meetups, university job fairs and referrals''',
      explanation: 'Local companies often hire juniors and train them, giving you team experience that makes later remote work easier to win.',
    ),
  ],
  summary: [
    'Use three channels: LinkedIn, freelance platforms and the local market.',
    'Apply to fewer, better-fitting jobs with tailored resumes/proposals.',
    'Track every application and follow up politely after about a week.',
    'Referrals and communities are the fastest road to interviews.',
  ],
  quiz: [
    QuizModel(
      question: 'Why should you track your job applications?',
      options: [
        'Because companies ask for your tracker',
        'To know when to follow up and which channels and resume versions work',
        'It is required by LinkedIn',
        'To apply to the same job many times',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about follow-ups and learning from results.',
      explanation: 'A tracker tells you whom to follow up with and which approach gets responses. Companies never ask for it, and applying to the same job repeatedly looks careless.',
    ),
    QuizModel(
      question:
          'What is usually the fastest way to get your resume actually read?',
      options: [
        'Applying at 3 AM',
        'Using a colourful resume template',
        'Sending your CV to every email you can find',
        'A referral from someone working at the company',
      ],
      correctAnswerIndex: 3,
      hint: 'Who does the hiring manager already trust?',
      explanation: 'A referral comes from someone the company trusts, so the resume is usually reviewed by a person quickly. Mass emailing CVs is often treated as spam.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''from collections import Counter
statuses = ["applied", "applied", "interview", "rejected", "applied"]
c = Counter(statuses)
print(c["applied"], c["offer"])''',
      options: ['3 0', '3 KeyError', '5 0', '3 None'],
      correctAnswerIndex: 0,
      hint: 'A Counter returns a default value for missing keys.',
      explanation: '"applied" appears 3 times, and a Counter returns 0 for keys it has never seen instead of raising KeyError. A normal dict would raise KeyError for "offer".',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''from datetime import date
applied = date(2026, 3, 1)
today = date(2026, 3, 10)
waited = (today - applied).days
print(waited, waited >= 7)''',
      options: ['10 True', '9 False', '9 True', '7 True'],
      correctAnswerIndex: 2,
      hint: 'Subtracting two dates gives a timedelta; 10 minus 1 is...',
      explanation: 'From 1 March to 10 March is 9 days, and 9 >= 7 is True. 10 is tempting if you count both start and end days, but date subtraction does not.',
    ),
  ],
);

const TopicModel _p10t6 = TopicModel(
  id: 'p10_t6',
  title: 'Interview Prep - Python',
  estimatedMinutes: 30,
  content: '''Python interviews for junior roles usually have three parts: concept questions, a live coding problem, and questions about your projects.

Concepts they love to ask:
• list vs tuple (mutable vs immutable), set vs dict
• Mutable default arguments (def f(x, items=[]) is a classic trap)
• Shallow vs deep copy, and variables as references (b = a does not copy a list)
• *args and **kwargs, list/dict comprehensions, generators and yield
• Exceptions (try/except/finally), with-statements, decorators
• Time complexity: dict/set lookup is O(1) on average, searching a list is O(n)

Classic coding problems to practise: FizzBuzz, reverse a string, palindrome check, anagram check, count characters, two-sum, first non-repeating character, remove duplicates while keeping order.

How to solve live:
1. Repeat the problem and ask about edge cases (empty input? duplicates?)
2. Explain a simple solution first, then improve it
3. Write clean code and talk while you write
4. Test it with 2-3 examples, including an edge case
5. Mention the time complexity

Yaad rakho: interviewers judge your thinking, not just the final answer. Thinking out loud is a skill — practise it.''',
  analogy: 'A coding interview is like a driving test. The examiner cares less about reaching the destination fast and more about whether you check mirrors (edge cases), signal (explain your plan) and drive safely (test your code).',
  whyImportant: 'Almost every developer job has a technical interview, and the same small set of Python concepts and problems appear again and again. Regular practice with these turns a scary interview into a familiar routine and directly affects whether you get the offer.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Three classic interview problems with clean, commented solutions: FizzBuzz, palindrome and anagram.',
      code: r'''# Problem 1: FizzBuzz - 3 se divide ho to Fizz, 5 se Buzz, dono se FizzBuzz
def fizzbuzz(n):
    result = []                                   # answers yahan jama
    for i in range(1, n + 1):                     # 1 se n tak
        if i % 15 == 0:                           # dono se divide (pehle check!)
            result.append("FizzBuzz")  # 15 ka multiple
        elif i % 3 == 0:                          # sirf 3 se
            result.append("Fizz")  # 3 ka multiple
        elif i % 5 == 0:                          # sirf 5 se
            result.append("Buzz")  # 5 ka multiple
        else:                                     # baaki number khud
            result.append(str(i))  # number string bana kar
    return result                                 # list wapas

# Problem 2: Palindrome - spaces/case ignore karke ulta seedha same?
def is_palindrome(text):
    clean = "".join(ch.lower() for ch in text if ch.isalnum())   # sirf letters/digits
    return clean == clean[::-1]                                  # ulta karke compare

# Problem 3: Anagram - same letters, alag order?
def is_anagram(a, b):
    return sorted(a.replace(" ", "").lower()) == sorted(b.replace(" ", "").lower())  # sorted letters compare

# Test karo - interview mein bhi zaroor test karein
print(fizzbuzz(15)[-5:])                          # ['11', 'Fizz', '13', '14', 'FizzBuzz']
print(is_palindrome("A man, a plan, a canal: Panama"))   # True
print(is_anagram("listen", "silent"))             # True''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Timed practice drill',
      description: 'Two very common problems (two-sum and first unique character) with efficient dict-based solutions and assert tests, like a mini self-made interview.',
      code:
          r'''import time                       # kitna time laga, napne ke liye
from collections import Counter   # characters ginne ke liye

# Two-sum: woh do indexes do jinka sum target ke barabar ho - O(n)
def two_sum(nums, target):
    seen = {}                                    # value -> index
    for i, n in enumerate(nums):                 # ek hi loop
        if target - n in seen:                   # jodi mil gayi?
            return [seen[target - n], i]         # dono indexes
        seen[n] = i                              # yaad rakho
    return []                                    # koi jodi nahi

# Pehla character jo sirf ek dafa aaye - O(n)
def first_unique(s):
    counts = Counter(s)                          # har char kitni dafa
    for ch in s:                                 # original order mein
        if counts[ch] == 1:  # sirf ek dafa aaya?
            return ch                            # pehla unique
    return None                                  # koi unique nahi

start = time.perf_counter()                      # timer shuru
# Tests - edge cases bhi shamil
assert two_sum([2, 7, 11, 15], 9) == [0, 1]
assert two_sum([3, 3], 6) == [0, 1]  # duplicate numbers
assert two_sum([1, 2], 10) == []  # koi jodi nahi
assert first_unique("pakistan") == "p"  # p sirf ek dafa
assert first_unique("aabb") is None  # sab repeat
# Sab tests pass hue to message
print(f"All tests passed in {time.perf_counter() - start:.4f}s")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Mutable default argument',
      wrongCode: r'''def add_skill(skill, skills=[]):
    skills.append(skill)
    return skills
add_skill("Python")
print(add_skill("SQL"))   # ['Python', 'SQL'] - surprise!''',
      correctCode: r'''def add_skill(skill, skills=None):
    if skills is None:
        skills = []          # fresh list every call
    skills.append(skill)
    return skills''',
      explanation: 'Default values are created once, when the function is defined, so the same list is shared between calls. Use None and create the list inside.',
    ),
    CommonMistake(
      title: 'Thinking b = a copies a list',
      wrongCode: r'''a = [1, 2, 3]
b = a
b.append(4)
print(a)   # [1, 2, 3, 4] - a changed too!''',
      correctCode: r'''a = [1, 2, 3]
b = a.copy()      # or list(a) / a[:]
b.append(4)
print(a)   # [1, 2, 3]''',
      explanation: 'Assignment only creates a second name for the same list. Use .copy() for a shallow copy (or copy.deepcopy for nested lists).',
    ),
    CommonMistake(
      title: 'Jumping into code without clarifying',
      wrongCode: r'''# Interviewer: "find duplicates"
# You: start typing immediately, assume sorted input,
# never test, never mention complexity''',
      correctCode: r'''# 1. Ask: sorted? keep order? return values or count?
# 2. Explain: "I'll use a set to track seen items, O(n)"
# 3. Code it, then test with [], [1,1], [1,2,1,3]''',
      explanation: 'Interviewers grade communication and process. Clarifying questions and quick tests often matter as much as the code itself.',
    ),
  ],
  summary: [
    'Know core concepts: mutability, references, comprehensions, *args/**kwargs, exceptions.',
    'Practise classic problems: FizzBuzz, palindrome, anagram, two-sum, first unique char.',
    'Use dicts/sets for O(1) lookups to turn O(n^2) solutions into O(n).',
    'Clarify, explain, code, test, and state complexity — out loud.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main difference between a list and a tuple?',
      options: [
        'Lists can hold only numbers',
        'Tuples are always faster to create from user input',
        'Lists are mutable (can change); tuples are immutable',
        'Tuples cannot be indexed',
      ],
      correctAnswerIndex: 2,
      hint: 'Can you append to a tuple?',
      explanation: 'Lists can be changed after creation, tuples cannot, which also makes tuples usable as dict keys. Both can hold any types and both support indexing.',
    ),
    QuizModel(
      question: 'Why is two-sum with a dict faster than checking every pair with two loops?',
      options: [
        'Dict lookups are O(1) on average, so one pass is O(n) instead of O(n^2)',
        'Dicts use less memory than lists',
        'Two loops are not allowed in Python',
        'Dicts sort the numbers automatically',
      ],
      correctAnswerIndex: 0,
      hint: 'Compare the cost of "is this value already seen?" in a dict vs a list.',
      explanation: 'A dict lets you check for the needed partner in constant time, so the whole solution is one linear pass. Dicts actually use more memory, and they do not sort anything.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''def add(item, box=[]):
    box.append(item)
    return box

add(1)
print(add(2))''',
      options: ['[2]', '[1]', '[]', '[1, 2]'],
      correctAnswerIndex: 3,
      hint: 'When is the default list created — once, or on every call?',
      explanation: 'The default list is created once when the function is defined, so both calls append to the same list, giving [1, 2]. [2] is what most people expect, which is exactly why this is a classic interview trap.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''a = [1, 2, 3]
b = a
b.append(4)
c = a[:]
c.append(5)
print(len(a), len(b), len(c))''',
      options: ['3 4 5', '4 4 5', '5 5 5', '4 4 4'],
      correctAnswerIndex: 1,
      hint: 'b is the same list as a, but a[:] makes a new list.',
      explanation: 'b points to the same list as a, so after appending 4 both have length 4. c is a copy made from that 4-item list, so appending 5 gives it length 5 without affecting a.',
    ),
  ],
);

const TopicModel _p10t7 = TopicModel(
  id: 'p10_t7',
  title: 'Interview Prep - AI/ML',
  estimatedMinutes: 30,
  content: '''AI/ML interviews for junior and AI-engineer roles mix classic ML basics with modern LLM questions. You don't need to derive formulas — you need to explain ideas clearly and connect them to projects.

Classic ML questions:
• Supervised vs unsupervised learning; classification vs regression
• Train/validation/test split and why we never evaluate on training data
• Overfitting vs underfitting, and fixes (more data, regularisation, simpler model, cross-validation)
• Precision, recall, F1 — and when each matters (fraud detection cares about recall)
• Data leakage — information from the test set sneaking into training

LLM / AI-engineering questions:
• Tokens, context window, temperature
• Embeddings and cosine similarity
• RAG vs fine-tuning — RAG adds fresh or private knowledge; fine-tuning changes style or behaviour
• Hallucinations and how to reduce them (grounding with RAG, citations, evaluation)
• Agents, tool calling and guardrails; prompt injection
• Cost and latency trade-offs (smaller models, caching, batching)

Samjho aise: for every concept, prepare a one-line definition, a simple example, and "where I used it in my project". That third part is what makes you stand out.''',
  analogy: 'Preparing for an AI interview is like preparing for a viva. The examiner doesn\'t want you to recite the book — they want to see that you understand it well enough to explain it simply and apply it to your own work.',
  whyImportant: 'AI roles are competitive, and interviewers quickly separate people who called an API once from people who understand evaluation, retrieval and failure modes. Clear answers to these standard questions, backed by your projects, signal that you can be trusted with real AI systems.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Compute precision, recall and F1 by hand from predictions — a common interview whiteboard task.',
      code: r'''# Asli labels (1 = spam) aur model ki predictions
actual    = [1, 0, 1, 1, 0, 1, 0, 0, 1, 0]
predicted = [1, 0, 0, 1, 0, 1, 1, 0, 1, 0]  # model ka andaza

# Pairs bana kar TP, FP, FN gino
pairs = list(zip(actual, predicted))
tp = sum(1 for a, p in pairs if a == 1 and p == 1)   # sahi pakda spam
fp = sum(1 for a, p in pairs if a == 0 and p == 1)   # ghalat alarm
fn = sum(1 for a, p in pairs if a == 1 and p == 0)   # spam chhoot gaya

# Precision: jo spam kaha, us mein se kitne sach mein spam
precision = tp / (tp + fp)
# Recall: asli spam mein se kitne pakde
recall = tp / (tp + fn)
# F1: dono ka balance (harmonic mean)
f1 = 2 * precision * recall / (precision + recall)

# Results print karo
print(f"TP={tp} FP={fp} FN={fn}")                     # TP=4 FP=1 FN=1
print(f"Precision={precision:.2f} Recall={recall:.2f} F1={f1:.2f}")   # 0.80 0.80 0.80''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Embeddings and a flashcard drill',
      description: 'Cosine similarity from scratch (the maths behind RAG search) plus a tiny random flashcard drill for interview questions.',
      code: r'''import math     # square root ke liye
import random   # random sawal chunne ke liye

# Cosine similarity: do vectors ki direction kitni milti hai (1 = same)
def cosine(a, b):
    dot = sum(x * y for x, y in zip(a, b))           # dot product
    norm_a = math.sqrt(sum(x * x for x in a))        # a ki length
    norm_b = math.sqrt(sum(y * y for y in b))        # b ki length
    return dot / (norm_a * norm_b)                   # similarity

# Chhote fake embeddings (asli mein 1000+ numbers hote hain)
query = [0.9, 0.1, 0.0]
docs = {"refund policy": [0.8, 0.2, 0.1], "office timings": [0.1, 0.1, 0.9]}  # do documents
# RAG retrieval: sab se milta julta document
best = max(docs, key=lambda d: cosine(query, docs[d]))
print("Best match:", best)                           # refund policy

# Flashcards: sawal -> short jawab
cards = {
    "RAG vs fine-tuning?": "RAG adds knowledge at query time; fine-tuning changes model behaviour.",  # card 1
    "What is overfitting?": "Model memorises training data and does badly on new data.",  # card 2
    "What does temperature do?": "Controls randomness: low = focused, high = creative.",  # card 3
}
# Ek random sawal poocho
question = random.choice(list(cards))
print("Q:", question)  # sawal dikhao
# Pehle khud jawab socho, phir yeh dekho
print("A:", cards[question])''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Reporting accuracy on an imbalanced dataset',
      wrongCode: r'''# 990 normal, 10 fraud transactions
# model predicts "normal" for everything
accuracy = 990 / 1000   # 99% - "great model!"''',
      correctCode: r'''# Check recall for the fraud class
tp, fn = 0, 10
recall = tp / (tp + fn)   # 0.0 - it catches no fraud at all''',
      explanation: 'With imbalanced data, accuracy hides failure. Interviewers expect you to mention precision, recall or F1 for the minority class.',
    ),
    CommonMistake(
      title: 'Saying "fine-tune it" for every knowledge problem',
      wrongCode: r'''Q: The bot doesn't know our new 2026 price list.
A: We should fine-tune the model on it.''',
      correctCode: r'''A: Use RAG - store the price list in a vector DB and retrieve it at
query time. It updates instantly when prices change and can cite sources.''',
      explanation: 'RAG is the usual answer for fresh or private facts; fine-tuning is better for style, format or behaviour. Mixing them up is a common red flag.',
    ),
    CommonMistake(
      title: 'Scaling data before splitting (data leakage)',
      wrongCode: r'''X_scaled = scaler.fit_transform(X)          # uses ALL data
X_train, X_test = train_test_split(X_scaled)''',
      correctCode: r'''X_train, X_test = train_test_split(X)
scaler.fit(X_train)                         # learn from train only
X_train = scaler.transform(X_train)
X_test = scaler.transform(X_test)''',
      explanation: 'Fitting on all data leaks test-set information into training, giving over-optimistic scores. Always split first, then fit preprocessing on the training set.',
    ),
  ],
  summary: [
    'Know ML basics: splits, overfitting, precision/recall/F1, data leakage.',
    'Know LLM basics: tokens, temperature, embeddings, RAG vs fine-tuning, hallucinations.',
    'Agents need tool calling plus guardrails against prompt injection.',
    'For every concept: definition, example, and where you used it.',
  ],
  quiz: [
    QuizModel(
      question: 'Your support bot must answer from a company policy PDF that changes monthly. What is the best first approach?',
      options: [
        'Fine-tune a new model every month',
        'Use RAG: retrieve relevant policy chunks at query time',
        'Increase the temperature',
        'Paste the policy into the model\'s training data',
      ],
      correctAnswerIndex: 1,
      hint: 'Which approach updates instantly when the document changes?',
      explanation: 'RAG retrieves the current document at question time, so updates are instant and answers can cite sources. Monthly fine-tuning is slow, costly and still poor at memorising exact facts.',
    ),
    QuizModel(
      question: 'A fraud model has 99% accuracy, but fraud is only 1% of the data. What should you check?',
      options: [
        'Nothing — 99% is excellent',
        'The model file size',
        'Training time',
        'Recall and precision for the fraud class',
      ],
      correctAnswerIndex: 3,
      hint: 'What accuracy would a model get by always saying "not fraud"?',
      explanation: 'A model that always predicts "not fraud" already gets 99% accuracy while catching zero fraud. Recall and precision on the fraud class reveal whether it is actually useful.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''tp, fp, fn = 8, 2, 4
precision = tp / (tp + fp)
recall = tp / (tp + fn)
print(round(precision, 2), round(recall, 2))''',
      options: ['0.67 0.8', '0.8 0.67', '0.8 0.8', '0.67 0.67'],
      correctAnswerIndex: 1,
      hint: 'Precision uses false positives; recall uses false negatives.',
      explanation: 'Precision is 8/10 = 0.8 and recall is 8/12 which rounds to 0.67. Swapping them (0.67 0.8) is the classic mix-up between FP and FN.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import math
a = [1, 2]
b = [2, 4]
dot = sum(x * y for x, y in zip(a, b))
sim = dot / (math.sqrt(sum(x * x for x in a)) * math.sqrt(sum(y * y for y in b)))
print(dot, round(sim, 2))''',
      options: ['10 0.5', '6 1.0', '10 1.0', '10 2.0'],
      correctAnswerIndex: 2,
      hint: 'b is just a scaled by 2 — same direction.',
      explanation: 'The dot product is 1*2 + 2*4 = 10, and since b points in exactly the same direction as a, cosine similarity is 1.0. 2.0 is impossible because cosine similarity never exceeds 1.',
    ),
  ],
);

const TopicModel _p10t8 = TopicModel(
  id: 'p10_t8',
  title: 'Salary Negotiation',
  estimatedMinutes: 20,
  content: '''Negotiation is a normal, expected part of getting a job offer — not rude. Companies usually have a salary range, and the first number is often not the top of it.

Before the conversation:
• Research the market range for the role, city and experience (job posts, Glassdoor-style sites, communities, seniors you trust). Numbers change fast, so use recent data
• Know your walk-away number — the minimum you can accept
• Compare the full package, not just the base: bonus, increments, health insurance for family, provident fund, laptop, remote days, learning budget, and paid in PKR vs USD

During the conversation:
1. Let them share a range first if you can ("What budget have you planned for this role?")
2. If you must give a number, give a researched range with your target near the bottom of it
3. Justify with value: projects, skills, results — not personal expenses
4. Be polite and enthusiastic: "I'm really excited about this role. Based on my research and my RAG project experience, I was hoping for something closer to X."
5. Get the final offer in writing

Yaad rakho: a calm, respectful counter-offer rarely loses a genuine offer. The worst case is usually "this is our final number" — and then you decide.''',
  analogy: 'Salary negotiation is like buying a car from a showroom: the sticker price is the starting point, not the final price. Polite bargaining with knowledge of market prices is expected — shouting or bluffing is not.',
  whyImportant: 'Your first salary becomes the base for future increments and the next employer\'s offer, so a small difference now compounds for years. Knowing how to compare full packages and counter politely is a career-long money skill.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A salary comparison calculator for multiple offers, including allowances and benefits. All numbers are made-up examples.',
      code: r'''# EXAMPLE numbers only - apni offers ki asli details daalo
offers = {
    "Software House A": {"monthly": 120000, "bonus_months": 1, "health_monthly": 5000, "fuel_monthly": 0},  # offer A
    "Startup B":        {"monthly": 140000, "bonus_months": 0, "health_monthly": 0,    "fuel_monthly": 8000},  # offer B
    "Remote Co C":      {"monthly": 130000, "bonus_months": 2, "health_monthly": 0,    "fuel_monthly": 0},  # offer C
}

# Har offer ka saal ka total value nikalo
def yearly_value(o):
    base = o["monthly"] * 12                         # 12 mahine ki salary
    bonus = o["monthly"] * o["bonus_months"]         # bonus (salary ke mahine)
    perks = (o["health_monthly"] + o["fuel_monthly"]) * 12   # benefits ki value
    return base + bonus + perks                      # kul

# Sab offers compare karo, zyada se kam
for name, o in sorted(offers.items(), key=lambda kv: yearly_value(kv[1]), reverse=True):
    print(f"{name:<18} Rs {yearly_value(o):>10,} per year")  # saaf table format

# Yaad rakho: growth, learning aur team bhi numbers jitne important hain
print("Also compare: learning, mentorship, remote days, increment policy.")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Counter-offer planner',
      description: 'Turn a researched market range into a polite counter-offer with a clear walk-away number. Example figures only.',
      code: r'''# EXAMPLE research data (PKR per month) - apni research se badlo
market_low, market_high = 100000, 160000
offer = 110000              # company ki offer
walk_away = 105000          # is se kam qubool nahi

# Target: range ka upper-middle hissa (75% point)
target = round(market_low + 0.75 * (market_high - market_low))
# Counter: target se thoda upar maango taake beech mein milo
counter = round(target * 1.05, -3)      # nearest 1000 tak round

# Offer walk-away se kam to pehle yeh batao
if offer < walk_away:
    print("Offer is below your walk-away number - negotiate or decline politely.")  # warning
# Plan print karo
print(f"Offer: Rs {offer:,} | Target: Rs {target:,} | Counter: Rs {counter:,.0f}")

# Polite script - value par focus, demand par nahi
print(f"Thank you for the offer - I'm excited about the role. Based on market research "
      f"and my experience shipping LLM projects, I was hoping for around Rs {counter:,.0f}. "  # value + number
      "Is there flexibility in the base salary or benefits?")  # open sawal''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Accepting the first number instantly',
      wrongCode: r'''HR: "We can offer 110,000."
You: "Yes! I accept!"''',
      correctCode:
          r'''You: "Thank you, I'm excited about this role. Could I have a day
to review the full offer? I'd also like to discuss the base salary."''',
      explanation: 'Asking for time and discussing the offer is normal and professional. Accepting instantly often leaves money on the table that you will feel at every future increment.',
    ),
    CommonMistake(
      title: 'Using personal expenses as the reason',
      wrongCode:
          r'''"I need more because my rent and bike installment are high."''',
      correctCode:
          r'''"Based on market data for this role and my experience building
two deployed RAG apps, I was hoping for something closer to X."''',
      explanation: 'Companies pay for value, not for your costs. Link your ask to market research and the skills and results you bring.',
    ),
    CommonMistake(
      title: 'Comparing only the base salary',
      wrongCode: r'''offer_a = 120000
offer_b = 125000
best = "B"   # ignores bonus, insurance, growth''',
      correctCode: r'''def yearly(monthly, bonus_months, perks_monthly):
    return monthly * 12 + monthly * bonus_months + perks_monthly * 12
print(yearly(120000, 2, 5000), yearly(125000, 0, 0))''',
      explanation: 'Bonuses, insurance and allowances can make a "lower" offer worth more per year. Always compare the full yearly package.',
    ),
  ],
  summary: [
    'Negotiating politely is normal and expected.',
    'Research recent market ranges; know your walk-away number.',
    'Compare the full yearly package, not just base salary.',
    'Justify with value and market data; get the final offer in writing.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the strongest justification when asking for a higher salary?',
      options: [
        'Your monthly expenses are high',
        'Market research for the role plus the value and results you bring',
        'A friend earns more',
        'You will leave immediately if they say no',
      ],
      correctAnswerIndex: 1,
      hint: 'What does the company actually pay for?',
      explanation: 'Companies pay for value, so market data plus your proven skills is persuasive. Personal expenses and threats shift focus away from what you offer.',
    ),
    QuizModel(
      question: 'Why compare the full yearly package instead of only the monthly base?',
      options: [
        'Because the base salary is usually fake',
        'Taxes only apply to bonuses',
        'Bonuses, insurance and allowances can change which offer is really worth more',
        'Companies are not allowed to discuss base salary',
      ],
      correctAnswerIndex: 2,
      hint: 'Think about two bonus months and family health insurance.',
      explanation: 'Benefits and bonuses add real value over a year and can make a lower base salary the better deal. Base salaries are real and negotiable — they are just not the whole picture.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''offers = {"A": 150000, "B": 170000}
best = max(offers, key=offers.get)
print(best, offers[best] * 12)''',
      options: ['B 170000', 'A 1800000', '170000 B', 'B 2040000'],
      correctAnswerIndex: 3,
      hint: 'max over a dict iterates keys; key=offers.get compares by value.',
      explanation: 'max returns the key with the highest value, "B", and 170000 * 12 is 2040000. Without key=offers.get, max would compare the key names instead.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''current = 100000
ask = current * 1.15
print(int(ask), round(ask))''',
      options: [
        '115000 115000',
        '114999 115000',
        '115000 114999',
        '114999 114999',
      ],
      correctAnswerIndex: 1,
      hint: 'Floating-point numbers like 1.15 cannot be stored exactly.',
      explanation: '100000 * 1.15 is actually 114999.99999999999 in floating point; int() chops the decimals to 114999 while round() gives 115000. That is why you should round money values instead of truncating them.',
    ),
  ],
);

const TopicModel _p10t9 = TopicModel(
  id: 'p10_t9',
  title: 'First 90 Days as a Dev',
  estimatedMinutes: 15,
  content: '''Congratulations — you got the job! The first 90 days decide how your team sees you. Nobody expects you to know everything; they expect you to learn fast, communicate clearly and be reliable.

A simple 30-60-90 plan:
• Days 1-30: Learn. Set up the project locally, read the docs and code, understand how deployments work, meet the team, fix small bugs
• Days 31-60: Contribute. Ship small features end to end, write tests, review others' code politely
• Days 61-90: Own. Take responsibility for a small module or process, suggest one improvement backed by evidence

Habits that make juniors shine:
1. Write things down — keep a work log of what you did, learned and are stuck on
2. Ask good questions: say what you tried, what you expected, and what happened — after about 30-60 minutes of honest effort
3. Give clear updates in stand-ups: yesterday, today, blockers
4. Make small pull requests with clear descriptions
5. Never push directly to main, and never commit secrets

Yaad rakho: being dependable ("I said Thursday, it's done Thursday — or I warned you on Tuesday") builds more trust than being the smartest person in the room.''',
  analogy: 'Starting a new job is like joining a new cricket team. You don\'t demand to open the batting on day one — you learn the team\'s plans, field well, take your chances in the nets, and soon the captain trusts you with bigger roles.',
  whyImportant: 'First impressions at work last a long time and often decide who gets interesting projects, good reviews and early increments. A clear plan and good communication habits help you avoid the most common junior mistakes: staying stuck silently and overpromising.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A 30-60-90 day plan template you can share with your manager in the first week.',
      code: r'''<!-- Title: plan ko manager ke saath share karo, feedback lo -->
# My 30-60-90 Day Plan - Junior Python Developer

<!-- Pehle 30 din: seekhna aur setup -->
## Days 1-30: Learn
- Run the project locally and document any setup steps that were missing
- Read the architecture docs and trace one request end to end  <!-- system samjho -->
- Fix 2-3 small bugs labelled "good first issue"  <!-- chhoti wins -->

<!-- 31-60 din: chhoti features khud ship karna -->
## Days 31-60: Contribute
- Ship one small feature end to end with tests
- Review teammates' pull requests (ask questions, learn the style)  <!-- team ka style seekho -->

<!-- 61-90 din: ownership lena -->
## Days 61-90: Own
- Own one module or process (e.g. the report-generation job)
- Propose one improvement with data (e.g. caching that cuts API cost)  <!-- data ke saath idea -->

<!-- Har hafte manager se check-in -->
## Weekly
- 1:1 with manager: progress, blockers, feedback''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Daily work log and stand-up generator',
      description: 'A small Python script that stores daily notes and prints a ready-made stand-up update.',
      code: r'''import json                 # log file JSON mein save hogi
from datetime import date   # aaj ki date
from pathlib import Path    # file handle karne ke liye

LOG_FILE = Path("worklog.json")   # log file ka naam

# Purana log load karo, warna khaali dict
log = json.loads(LOG_FILE.read_text()) if LOG_FILE.exists() else {}

# Aaj ki entry (apni details likho)
today = str(date.today())
log[today] = {  # aaj ki entry
    "done": ["Fixed date bug in invoice export", "Reviewed PR #42"],   # kya kiya
    "next": ["Add tests for invoice export"],                          # agla kaam
    "blockers": ["Need staging DB access"],                            # kahan phase
    "learned": "How our CI pipeline runs tests",                       # naya seekha
}
# File mein wapas save karo
LOG_FILE.write_text(json.dumps(log, indent=2))

# Stand-up update tayyar karo
entry = log[today]
print("Yesterday/Today done:", "; ".join(entry["done"]))  # kya kiya
print("Next:", "; ".join(entry["next"]))  # aage kya
# Blocker ho to saaf batao, chhupao mat
print("Blockers:", "; ".join(entry["blockers"]) or "None")''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Staying stuck silently for days',
      wrongCode: r'''Day 1: stuck on setup... (says nothing)
Day 3: still stuck... "everything is fine!"''',
      correctCode:
          r'''"I'm stuck on the DB setup. I tried X and Y, and got error Z
(screenshot attached). Could someone point me in the right direction?"''',
      explanation: 'Teams expect juniors to need help; they don\'t expect silence. Asking with context after honest effort saves everyone time and shows maturity.',
    ),
    CommonMistake(
      title: 'Huge pull requests',
      wrongCode: r'''PR #17: "changes"  - 46 files, 3,200 lines changed''',
      correctCode: r'''PR #17: "Add CSV export for invoices"
- 3 files, ~120 lines, tests included
- How to test: run pytest tests/test_export.py''',
      explanation: 'Small PRs with clear descriptions get reviewed faster and break less. Huge PRs hide bugs and frustrate reviewers.',
    ),
    CommonMistake(
      title: 'Overpromising deadlines',
      wrongCode: r'''Manager: "How long for the export feature?"
You: "Done by tonight!"   (without looking at the code)''',
      correctCode: r'''You: "Let me look at the code for 30 minutes and give you an estimate.
My first guess is 2-3 days including tests."''',
      explanation: 'Missed promises damage trust more than honest estimates. Look first, add buffer, and warn early if things slip.',
    ),
  ],
  summary: [
    'Follow a 30-60-90 plan: learn, contribute, own.',
    'Keep a work log and give clear stand-up updates.',
    'Ask for help with context after honest effort — never stay stuck silently.',
    'Small PRs, realistic estimates, and no secrets in commits.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the best way to ask for help when stuck?',
      options: [
        'Wait until someone notices',
        'Message "it\'s not working" with no details',
        'Explain what you tried, what you expected, what happened, and share the error',
        'Rewrite the whole module your own way',
      ],
      correctAnswerIndex: 2,
      hint: 'Make it easy for the helper to understand fast.',
      explanation: 'Sharing context, attempts and the exact error lets a teammate help in minutes. "It\'s not working" forces them to ask all those questions first.',
    ),
    QuizModel(
      question: 'In a 30-60-90 day plan, what is the main focus of the first 30 days?',
      options: [
        'Learning the codebase, tools and team while fixing small issues',
        'Rewriting the architecture',
        'Asking for a promotion',
        'Working alone without meetings',
      ],
      correctAnswerIndex: 0,
      hint: 'You can\'t improve what you don\'t understand yet.',
      explanation: 'The first month is about understanding the system and building trust through small wins. Proposing big rewrites before understanding the code is a classic junior mistake.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''plan = {30: "learn codebase", 60: "ship small features", 90: "own a module"}
print(plan[60], len(plan))''',
      options: [
        'ship small features 3',
        'learn codebase 3',
        'ship small features 90',
        'KeyError',
      ],
      correctAnswerIndex: 0,
      hint: 'Here 60 is a dict key, not a list index.',
      explanation: 'The key 60 maps to "ship small features" and the dict has 3 keys. No KeyError happens because 60 is an existing integer key, not a position.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''tasks = [("fix bug", 2), ("write docs", 1), ("review PR", 3)]
tasks.sort(key=lambda t: t[1])
print(tasks[0][0], tasks[-1][1])''',
      options: ['fix bug 3', 'write docs 1', 'write docs 3', 'review PR 1'],
      correctAnswerIndex: 2,
      hint: 'The list is sorted by the number (second item) from smallest to largest.',
      explanation: 'Sorting by the number gives write docs (1), fix bug (2), review PR (3), so the first name is "write docs" and the last number is 3. "fix bug" was first only before sorting.',
    ),
  ],
);

const TopicModel _p10t10 = TopicModel(
  id: 'p10_t10',
  title: 'Pakistani Freelance Market Guide',
  estimatedMinutes: 30,
  content: '''Pakistan has one of the largest freelancer communities in the world, and Python, automation, data and AI skills are in demand. Here is a practical roadmap. Rules, fees and payment options change often — always check the current official information before acting.

Platforms:
• Upwork — bigger, longer projects; you buy "Connects" to send proposals; strong profile and tailored proposals matter
• Fiverr — you post fixed "gigs" (e.g. "I will build a Python web scraper"); buyers come to you; the platform keeps a share of each order
• LinkedIn and direct clients — no platform fee, but you must handle contracts and payments yourself and be extra careful about trust

Getting the first reviews:
1. Narrow niche: "Python automation for Excel/Google Sheets" beats "I do everything"
2. Start with small, fast, well-defined jobs and over-deliver on communication
3. Write proposals that restate the client's problem and show a relevant sample
4. Ask happy clients for a review — early reviews unlock bigger work

Pricing: calculate your hourly target in PKR, convert at the current rate, and remember platform fees, withdrawal fees and taxes. Raise prices after every few good reviews.

Getting paid in Pakistan: common routes include Payoneer (withdraw to a Pakistani bank account), direct bank transfers to your Pakistani bank (some banks offer special freelancer accounts — ask your bank), and platform withdrawal options. Services like Wise have had limited availability for Pakistani residents — check their current status. Use official banking channels so your foreign income is documented.

Registration and tax (general info, not legal advice): freelancers can register with PSEB (Pakistan Software Export Board) as IT exporters, and IT export income received through banking channels has had special tax treatment. Being on FBR's Active Taxpayer List (filer) usually reduces withholding taxes. These rules change — check the latest PSEB/FBR guidance or ask a tax advisor.

Avoid scams: never pay to "apply" or "unlock" a job, never move to Telegram/WhatsApp before a contract, never accept cheques or "overpayments" to refund, and keep work and payments inside the platform until you trust the client.''',
  analogy: 'Freelancing is like opening a small dhaba on a busy highway. At first nobody knows you, so you serve a few customers really well; their good word (reviews) brings more travellers, and only then can you raise prices and expand the menu.',
  whyImportant: 'Freelancing lets Pakistani developers earn in foreign currency without leaving home, often long before landing a full-time remote job. Knowing how to price, get paid legally and avoid scams protects both your income and your reputation from day one.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A quote calculator: convert your PKR target into a USD price after fees. Rates and fees are clearly-labelled EXAMPLES — use current numbers.',
      code: r'''# EXAMPLE values only - current rate aur fees khud check karo
PKR_PER_USD = 280          # example exchange rate
PLATFORM_FEE = 0.10        # example platform fee (10%)
WITHDRAW_FEE_PCT = 0.02    # example withdrawal/conversion cost (2%)

# Aap haath mein kitne PKR chahte ho is project se
target_pkr = 50000
# Project kitne ghante ka hai (estimate)
hours = 10

# Fees ke baad jo bachta hai uska hissa
keep_ratio = (1 - PLATFORM_FEE) * (1 - WITHDRAW_FEE_PCT)
# Client ko kitne USD quote karne honge
quote_usd = target_pkr / PKR_PER_USD / keep_ratio
# Hourly rate bhi dekh lo
hourly_usd = quote_usd / hours

# Results print karo
print(f"Quote: {quote_usd:.0f} USD (about {hourly_usd:.1f} USD/hour)")
# Check: itna quote karne par haath mein kitna aayega
net_pkr = quote_usd * keep_ratio * PKR_PER_USD
print(f"You keep about Rs {net_pkr:,.0f}")  # haath mein kitna''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Scam red-flag checker',
      description: 'Scan a job message for common scam signs before you reply. It is a helper, not a guarantee — always use judgement.',
      code: r'''# Aam scam signs (lowercase mein)
RED_FLAGS = {
    "pay to apply": "Real clients never charge you to apply",  # fee scam
    "registration fee": "Paying a fee to get work is a classic scam",  # fee scam
    "telegram": "Moving off-platform early avoids platform protection",  # off-platform
    "whatsapp": "Moving off-platform early avoids platform protection",  # off-platform
    "send you a cheque": "Fake cheque / overpayment scam",  # cheque scam
    "refund the extra": "Overpayment scam - money will bounce later",  # overpayment
    "your cnic": "Don't share ID documents with unverified clients",  # ID chori
}

def check_message(msg):  # message scan karne wala function
    text = msg.lower()                                          # case ignore
    found = [(f, why) for f, why in RED_FLAGS.items() if f in text]   # flags dhoondo
    if not found:  # koi flag nahi mila?
        return "No obvious red flags - still verify the client."  # phir bhi ehtiyaat
    # Har flag ki wajah ke saath report
    lines = [f"- '{f}': {why}" for f, why in found]
    return f"{len(found)} red flag(s):\n" + "\n".join(lines)  # poori report

# Example message test karo
msg = "Easy data entry job! Pay to apply 2000 PKR, then contact us on Telegram."
print(check_message(msg))  # result dikhao''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Underpricing forever',
      wrongCode: r'''# 50 five-star reviews later...
hourly_rate_usd = 3   # same as the first job''',
      correctCode: r'''# Raise gradually as reviews grow (example numbers)
hourly_rate_usd = 5    # first 5 jobs
hourly_rate_usd = 10   # after ~10 good reviews
hourly_rate_usd = 15   # after a strong niche portfolio''',
      explanation: 'Low prices help win the first reviews, but staying cheap attracts difficult clients and burns you out. Raise prices step by step as your proof grows.',
    ),
    CommonMistake(
      title: 'Taking payment outside the platform too early',
      wrongCode: r'''Client: "Let's continue on WhatsApp, I'll pay you directly, cheaper for both!"
You: "OK!"''',
      correctCode:
          r'''You: "Happy to help! Let's keep the contract and payment on the
platform for now - it protects both of us."''',
      explanation: 'Off-platform deals remove payment protection and often break platform rules, which can get your account suspended. Many scams start exactly this way.',
    ),
    CommonMistake(
      title: 'Ignoring documentation and tax rules',
      wrongCode: r'''Receive money through random unofficial channels,
never register, never file returns''',
      correctCode:
          r'''Use official banking channels (e.g. Payoneer -> your bank),
check current PSEB registration and FBR filer rules,
keep invoices and records; ask a tax advisor if unsure''',
      explanation: 'Documented income through official channels helps with bank accounts, visas, loans and possible tax benefits. Rules change, so check current official guidance rather than relying on old forum posts.',
    ),
  ],
  summary: [
    'Pick a narrow niche and start with small jobs to earn first reviews.',
    'Price from a PKR target, including platform and withdrawal fees; raise rates over time.',
    'Get paid via official channels (e.g. Payoneer or bank transfer); check current Wise availability.',
    'PSEB/FBR registration can help — always check the current rules.',
    'Never pay to apply, avoid early off-platform moves, reject overpayment tricks.',
  ],
  quiz: [
    QuizModel(
      question: 'A "client" asks you to pay a registration fee before giving you a data-entry job. What should you do?',
      options: [
        'Pay quickly before someone else takes the job',
        'Pay half now and half later',
        'Ask them to deduct it from your first payment',
        'Decline — paying to get work is a common scam',
      ],
      correctAnswerIndex: 3,
      hint: 'In real freelancing, who pays whom?',
      explanation: 'Genuine clients pay you; they never charge you to apply or register. Splitting or deducting the fee still means sending money to a scammer.',
    ),
    QuizModel(
      question: 'What is the safest way to approach tax and registration as a Pakistani freelancer?',
      options: [
        'Ignore it — freelancers never pay tax',
        'Use official banking channels, keep records, and check current PSEB/FBR rules or ask a tax advisor',
        'Follow a 5-year-old forum post exactly',
        'Only use cash so there are no records',
      ],
      correctAnswerIndex: 1,
      hint: 'Rules change — which option stays correct even when they do?',
      explanation: 'Documented income and up-to-date official guidance keep you compliant and can unlock benefits. Old forum posts may describe rules that no longer apply.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''price_usd = 100
fee = 0.10
rate = 280  # example rate
print(price_usd * (1 - fee) * rate)''',
      options: ['28000', '25200.0', '27720.0', '2520.0'],
      correctAnswerIndex: 1,
      hint: 'First remove 10% of 100, then convert to PKR.',
      explanation: 'After a 10% fee you keep 90.0 USD, and 90.0 * 280 is 25200.0 — a float because 1 - fee is a float. 28000 ignores the fee completely.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''red_flags = ["pay to apply", "telegram", "advance fee"]
msg = "Pay to apply via Telegram"
hits = [f for f in red_flags if f in msg.lower()]
print(len(hits))''',
      options: ['0', '1', '2', '3'],
      correctAnswerIndex: 2,
      hint: 'lower() makes "Pay" and "Telegram" lowercase before checking.',
      explanation: 'After lower(), the message contains "pay to apply" and "telegram", but not "advance fee", so there are 2 hits. 0 would be the answer if lower() were missing.',
    ),
  ],
);

const PhaseModel phase10 = PhaseModel(
  id: 10,
  title: 'Job Ready',
  description: 'Turn skills into income: portfolio, GitHub, LinkedIn, resume, interviews, negotiation and freelancing.',
  icon: Icons.workspace_premium_rounded,
  topics: [
    _p10t1,
    _p10t2,
    _p10t3,
    _p10t4,
    _p10t5,
    _p10t6,
    _p10t7,
    _p10t8,
    _p10t9,
    _p10t10,
  ],
);
