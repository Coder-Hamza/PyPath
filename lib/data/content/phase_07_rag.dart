import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

// ─────────────────────────────────────────────────────────────
// Phase 7 — RAG Systems
// ─────────────────────────────────────────────────────────────

const TopicModel _p7t1 = TopicModel(
  id: 'p7_t1',
  title: 'What is RAG (simple explanation)',
  estimatedMinutes: 15,
  content: '''RAG stands for Retrieval-Augmented Generation. An LLM like GPT only knows what it saw during training — it has never read your company policy, your notes or yesterday's PDF. RAG fixes this by giving the model the right information at question time.

It works in three steps:
1. Retrieve — search your own documents for the pieces most related to the question.
2. Augment — paste those pieces into the prompt as "context".
3. Generate — the LLM answers using that context.

Behind the scenes there is also an indexing step done once in advance: split documents into small chunks, turn each chunk into an embedding (a list of numbers that captures meaning) and store them in a vector database. At question time the question is embedded too, and the closest chunks are retrieved.

Samjho aise: RAG does not retrain the model. It is like an open-book exam — the model stays the same, you just hand it the right pages. This means fewer made-up answers (hallucinations), up-to-date knowledge and answers you can trace back to a source.''',
  analogy: 'RAG is like an open-book exam. The student (LLM) is smart but cannot remember your textbook. Before each question, a helper (the retriever) finds the 3 most relevant pages and puts them on the desk, so the student answers from those pages instead of guessing.',
  whyImportant: 'Most real-world LLM products — customer support bots, "chat with your PDF", internal company assistants — are RAG systems. It is cheaper and faster than fine-tuning, keeps answers grounded in your data, and is one of the most in-demand AI engineering skills right now.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'The three RAG steps with a tiny keyword retriever and the OpenAI chat API.',
      code: r'''# pip install openai   (set OPENAI_API_KEY env variable)
from openai import OpenAI  # OpenAI SDK v1

# Client banao - key env se khud parh leta hai
client = OpenAI()

# Hamare "documents" (asli app mein yeh PDF se aayenge)
docs = [
    "Our shop delivers in Lahore within 2 days.",  # delivery info
    "Refunds are allowed within 7 days with a receipt.",  # refund policy
    "Support is open 9am to 6pm, Monday to Saturday.",  # timings
]  # list khatam

# User ka sawal
question = "Can I get a refund after 5 days?"

# 1. Retrieve: woh doc chuno jis mein sawal ke sab se zyada words hon
q_words = set(question.lower().split())  # sawal ke words
best = max(docs, key=lambda d: len(q_words & set(d.lower().split())))  # best match

# 2. Augment: context ko prompt mein daalo
prompt = f"Answer using only this context:\n{best}\n\nQuestion: {question}"

# 3. Generate: LLM se jawab lo
reply = client.chat.completions.create(
    model="gpt-4o-mini",  # sasta aur tez model
    messages=[{"role": "user", "content": prompt}],  # hamara augmented prompt
)  # API call khatam
# Jawab print karo
print(reply.choices[0].message.content)''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — HR policy assistant',
      description: 'Retrieve the top 2 policy snippets, build a grounded prompt with a system rule, and ask the model.',
      code: r'''# pip install openai   (set OPENAI_API_KEY env variable)
from openai import OpenAI  # OpenAI SDK v1

# OpenAI client
client = OpenAI()

# Company ki HR policy ke chunks
policy = [
    "Employees get 20 paid annual leaves per year.",  # annual leave
    "Sick leave is 10 days and needs a medical certificate after 2 days.",  # sick leave
    "Office timings are 9am to 5pm; Friday ends at 1pm.",  # timings
    "Remote work is allowed 2 days a week with manager approval.",  # remote work
]  # policy list khatam

# Simple retriever: common words count karke top-k chunks do
def retrieve(question: str, k: int = 2) -> list[str]:
    words = set(question.lower().split())  # sawal ke words
    ranked = sorted(policy, key=lambda c: len(words & set(c.lower().split())), reverse=True)  # zyada match pehle
    return ranked[:k]  # sirf top k

# Sawal + context se jawab banwao
def ask(question: str) -> str:
    context = "\n".join(retrieve(question))  # chunks ko jodo
    response = client.chat.completions.create(  # LLM ko call karo
        model="gpt-4o-mini",  # model ka naam
        messages=[  # system rule + user prompt
            {"role": "system", "content": "Answer ONLY from the context. If it is not there, say you don't know."},  # rule
            {"role": "user", "content": f"Context:\n{context}\n\nQuestion: {question}"},  # augmented prompt
        ],  # messages khatam
    )  # call khatam
    return response.choices[0].message.content  # sirf text wapas

# Test karo
print(ask("How many sick leave days do I get?"))''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Thinking RAG retrains the model',
      wrongCode: r'''# "I added my PDF to RAG, so now GPT knows it forever"
answer = client.chat.completions.create(model="gpt-4o-mini",
    messages=[{"role": "user", "content": question}])  # no context!''',
      correctCode:
          r'''context = "\n".join(retrieve(question))  # fetch every time
answer = client.chat.completions.create(model="gpt-4o-mini",
    messages=[{"role": "user", "content": f"Context:\n{context}\n\nQuestion: {question}"}])''',
      explanation: 'RAG never changes the model\'s weights. Retrieval must run on every question and the context must be sent in every prompt, otherwise the model knows nothing about your documents.',
    ),
    CommonMistake(
      title: 'Stuffing the whole document into the prompt',
      wrongCode: r'''whole_book = open("handbook.txt").read()   # 300 pages
prompt = f"Context:\n{whole_book}\n\nQuestion: {question}"''',
      correctCode:
          r'''top_chunks = retrieve(question, k=4)   # only the relevant parts
prompt = f"Context:\n{chr(10).join(top_chunks)}\n\nQuestion: {question}"''',
      explanation: 'Huge prompts are slow, expensive and can exceed the context window — and the model may miss the important line. Retrieve only the few most relevant chunks.',
    ),
    CommonMistake(
      title: 'Not telling the model to stick to the context',
      wrongCode: r'''prompt = f"{context}\n\n{question}"
# model happily mixes in made-up facts''',
      correctCode: r'''prompt = (
    "Answer ONLY using the context below. "
    "If the answer is not in the context, say \"I don't know\".\n\n"
    f"Context:\n{context}\n\nQuestion: {question}"
)''',
      explanation: 'Without a clear instruction the LLM may fall back on its own memory and hallucinate. Tell it to use only the context and to admit when the answer is missing.',
    ),
  ],
  summary: [
    'RAG = Retrieve relevant chunks + Augment the prompt + Generate the answer.',
    'It gives an LLM knowledge of your own, private or fresh documents.',
    'The model is not retrained — context is sent with every question.',
    'Documents are chunked, embedded and stored in a vector DB ahead of time.',
  ],
  quiz: [
    QuizModel(
      question: 'What does the "R" in RAG do?',
      options: [
        'Retrains the LLM on your documents',
        'Retrieves relevant pieces of your documents for the question',
        'Removes wrong answers from the output',
        'Repeats the question to the model',
      ],
      correctAnswerIndex: 1,
      hint: 'It happens before the model generates anything.',
      explanation: 'R stands for Retrieval: finding the chunks most related to the question. RAG does not retrain the model — that would be fine-tuning, a completely different process.',
    ),
    QuizModel(
      question: 'Why do companies often choose RAG instead of fine-tuning for a document Q&A bot?',
      options: [
        'RAG makes the model smaller',
        'Fine-tuning is illegal for company data',
        'RAG needs no internet connection at all',
        'RAG is cheaper, easy to update with new documents and can show its sources',
      ],
      correctAnswerIndex: 3,
      hint: 'What happens when a policy document changes next week?',
      explanation: 'With RAG you just re-index the new document, with no training cost, and you can cite the chunks used. Fine-tuning is legal but expensive, slow to update and does not give you sources.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this simple keyword retriever print?',
      code: r'''docs = ["Refunds within 7 days.", "Shipping takes 3 days.", "Support: 9am-5pm."]
question = "How long does shipping take?"

words = set(question.lower().replace("?", "").split())
scores = [len(words & set(d.lower().replace(".", "").split())) for d in docs]
print(scores)''',
      options: ['[0, 2, 0]', '[1, 1, 0]', '[0, 1, 0]', '[0, 0, 0]'],
      correctAnswerIndex: 2,
      hint:
          'Compare exact lowercase words — is "take" the same word as "takes"?',
      explanation: 'Only "shipping" appears in both the question and the second doc, so the scores are [0, 1, 0]. "take" and "takes" are different strings, which is why keyword search is weak and RAG uses embeddings instead.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''retrieved = ["Refunds within 7 days.", "Keep your receipt."]
context = "\n".join(retrieved)
prompt = f"Context:\n{context}\n\nQuestion: Can I get a refund?"
print(prompt.count("\n"))''',
      options: ['3', '4', '2', '5'],
      correctAnswerIndex: 1,
      hint: 'Count the newline after "Context:", the one from join(), and the two before "Question".',
      explanation: 'There is 1 newline after "Context:", 1 added by join() between the two docs and 2 before "Question", so 4 in total. join() only puts newlines BETWEEN items, not after the last one, so 5 is wrong.',
    ),
  ],
);

const TopicModel _p7t2 = TopicModel(
  id: 'p7_t2',
  title: 'Vector Databases',
  estimatedMinutes: 20,
  content: '''A vector database stores embeddings (lists of numbers that capture meaning) together with the original text and some metadata, and it can quickly find the vectors closest to a query vector. That "find the nearest" operation is called similarity search, and it is the heart of RAG retrieval.

Each record usually holds:
• id — a unique key like "policy_p3_c2"
• vector — e.g. 1536 numbers from an embedding model
• document — the original text chunk
• metadata — extra info like {"source": "hr.pdf", "page": 3} for filtering and citations

Searching millions of vectors one by one would be slow, so vector databases use ANN (Approximate Nearest Neighbour) indexes such as HNSW. They give almost-perfect results very fast.

Popular choices:
• ChromaDB — easy, local, great for learning and small apps
• pgvector — adds vectors to PostgreSQL (reuse your SQL skills)
• Pinecone, Qdrant, Weaviate, Milvus — managed or scalable options
• FAISS — a fast similarity-search library (not a full database)

Yaad rakho: a normal SQL WHERE finds exact matches; a vector database finds "similar meaning" matches.''',
  analogy: 'A vector database is like a librarian who arranges books by topic on a giant map: cooking books in one corner, cricket books in another. When you ask about "biryani recipes", she walks straight to the cooking corner and hands you the closest books — she does not read every book in the library.',
  whyImportant: 'Every RAG system needs a fast way to find relevant chunks among thousands or millions. Choosing and using a vector database well (good metadata, right top-k, filters) directly decides whether your chatbot finds the correct answer or a random paragraph.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A tiny in-memory "vector database" with numpy: store vectors and find the top-k nearest by cosine similarity.',
      code: r'''# pip install numpy
import numpy as np  # vectors ke liye

# Chhote 3-number "embeddings" (asli mein 1536 numbers hote hain)
texts = ["cricket match", "biryani recipe", "football score", "karahi recipe"]
# Har text ka vector (sports aur food alag direction mein)
vectors = np.array([[0.9, 0.1, 0.0], [0.1, 0.9, 0.1], [0.8, 0.2, 0.1], [0.0, 0.8, 0.3]])

# Query ka vector: "how to cook chicken" (food side)
query = np.array([0.1, 0.9, 0.2])

# Cosine similarity: dot product / (lengths ka product)
sims = vectors @ query / (np.linalg.norm(vectors, axis=1) * np.linalg.norm(query))

# Sab se zyada similar 2 indexes (argsort chhote se bade, isliye ulta karo)
top_k = np.argsort(sims)[::-1][:2]
# Results print karo
for i in top_k:
    print(texts[i], round(float(sims[i]), 3))  # dono recipes upar aayengi''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Product search with metadata filter',
      description: 'A mini vector store class with add() and query() plus a metadata filter, the same shape real vector DBs use.',
      code: r'''# pip install numpy
import numpy as np  # math ke liye

# Mini vector store - ChromaDB jaisa interface
class MiniVectorStore:
    def __init__(self):  # constructor: store khali shuru hota hai
        self.ids, self.vectors, self.docs, self.metas = [], [], [], []  # khali lists

    # Naya record add karo
    def add(self, id_, vector, doc, meta):
        self.ids.append(id_)  # unique id
        self.vectors.append(np.array(vector) / np.linalg.norm(vector))  # normalize karke rakho
        self.docs.append(doc)  # asli text
        self.metas.append(meta)  # metadata dict

    # Query: metadata filter + top-k similarity
    def query(self, vector, k=2, where=None):
        q = np.array(vector) / np.linalg.norm(vector)  # query bhi normalize
        hits = []  # (score, doc) pairs
        for v, d, m in zip(self.vectors, self.docs, self.metas):  # har record check karo
            if where and any(m.get(key) != val for key, val in where.items()):  # filter match nahi
                continue  # skip karo
            hits.append((float(v @ q), d))  # normalized vectors ka dot = cosine
        return sorted(hits, reverse=True)[:k]  # best k wapas

# Shop ke products daalo
store = MiniVectorStore()
store.add("p1", [0.9, 0.1], "Red lawn kurta", {"category": "clothes"})  # kapre
store.add("p2", [0.8, 0.3], "Red coffee mug", {"category": "kitchen"})  # bartan
store.add("p3", [0.7, 0.6], "Blue cotton kurta", {"category": "clothes"})  # kapre

# "red kurta" jaisa vector, sirf clothes category mein
print(store.query([0.95, 0.2], k=2, where={"category": "clothes"}))''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Expecting exact keyword matching',
      wrongCode:
          r'''# "Why did a search for 'car' return a doc about 'vehicle'?"
results = collection.query(query_texts=["car"], n_results=3)''',
      correctCode: r'''# That is the point: similar MEANING, not same words.
# Combine with a metadata filter when you need exact rules:
results = collection.query(query_texts=["car"], n_results=3, where={"category": "auto"})''',
      explanation: 'Vector search finds semantically similar text, so synonyms match. When you need exact constraints (category, date, user), add a metadata filter instead of fighting the similarity search.',
    ),
    CommonMistake(
      title: 'Storing vectors without the text or metadata',
      wrongCode: r'''store.add(id_="c1", vector=emb)
# later: "which page did this come from?"''',
      correctCode: r'''store.add(id_="c1", vector=emb, doc=chunk_text,
          meta={"source": "hr.pdf", "page": 3})''',
      explanation: 'A vector alone is just numbers. Keep the original chunk text to send to the LLM, and metadata like source and page for filtering and citations.',
    ),
    CommonMistake(
      title: 'Mixing vectors from different embedding models',
      wrongCode: r'''# indexed with text-embedding-3-small (1536 dims)
# querying with another model (384 dims)
collection.query(query_embeddings=[other_model_vector])''',
      correctCode: r'''# use the SAME model for indexing and querying
q_vec = embed_with_text_embedding_3_small(question)
collection.query(query_embeddings=[q_vec])''',
      explanation: 'Different models create different "maps" of meaning (often with different sizes). Comparing vectors from two models gives errors or meaningless results — always embed queries with the same model used for the documents.',
    ),
  ],
  summary: [
    'A vector DB stores embeddings plus text and metadata, and finds the nearest ones.',
    'Similarity search finds meaning, not exact words.',
    'ANN indexes like HNSW make search fast at large scale.',
    'Popular options: ChromaDB, pgvector, Pinecone, Qdrant, FAISS.',
    'Always use the same embedding model for documents and queries.',
  ],
  quiz: [
    QuizModel(
      question:
          'What is the main operation a vector database is optimised for?',
      options: [
        'Exact text matching with LIKE',
        'Finding the stored vectors most similar to a query vector',
        'Running GROUP BY on large tables',
        'Training embedding models',
      ],
      correctAnswerIndex: 1,
      hint: 'Think "nearest neighbour".',
      explanation: 'Vector databases are built for fast similarity (nearest-neighbour) search. Exact LIKE matching and GROUP BY are classic SQL jobs, and they do not train embedding models — they only store and search the vectors.',
    ),
    QuizModel(
      question: 'Why do we store metadata like {"source": "hr.pdf", "page": 3} with each vector?',
      options: [
        'To make the vectors shorter',
        'Because embeddings cannot be stored without it',
        'To filter results and show citations to the user',
        'To change the embedding model automatically',
      ],
      correctAnswerIndex: 2,
      hint: 'How would the bot say "see page 3 of the HR policy"?',
      explanation: 'Metadata lets you filter (e.g. only one user\'s documents) and cite sources in the answer. It does not change the vector at all — embeddings can be stored without it, you just lose those features.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'These are similarity scores for 4 stored chunks. What does this code print?',
      code: r'''import numpy as np

scores = np.array([0.2, 0.9, 0.5, 0.7])
top = np.argsort(scores)[::-1][:2]
print(top)''',
      options: ['[0 2]', '[1 3]', '[3 1]', '[0.9 0.7]'],
      correctAnswerIndex: 1,
      hint: 'argsort returns indexes from smallest to largest score.',
      explanation: 'argsort gives [0 2 3 1], reversing gives [1 3 2 0], and [:2] keeps [1 3] — the indexes of 0.9 and 0.7. It returns positions, not scores, so [0.9 0.7] is wrong.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this metadata-filtered search print?',
      code: r'''items = [
    {"text": "Red kurta", "category": "clothes", "score": 0.81},
    {"text": "Red mug", "category": "kitchen", "score": 0.92},
    {"text": "Blue kurta", "category": "clothes", "score": 0.64},
]
hits = [i["text"] for i in items if i["category"] == "clothes" and i["score"] > 0.7]
print(hits)''',
      options: [
        "['Red mug']",
        "['Red kurta', 'Blue kurta']",
        "['Red mug', 'Red kurta']",
        "['Red kurta']",
      ],
      correctAnswerIndex: 3,
      hint: 'Both conditions must be true.',
      explanation: 'Red mug has the highest score but is filtered out by category, and Blue kurta is below 0.7, leaving only Red kurta. This is exactly how metadata filters narrow a vector search.',
    ),
  ],
);

const TopicModel _p7t3 = TopicModel(
  id: 'p7_t3',
  title: 'Embeddings Explained',
  estimatedMinutes: 20,
  content: '''An embedding is a list of numbers (a vector) that represents the MEANING of a piece of text. An embedding model reads text and outputs, for example, 1536 numbers. Texts with similar meaning get vectors that point in similar directions — so "How do I get my money back?" lands close to "Refund policy", even with no shared words.

With the OpenAI SDK v1 you create embeddings like this: client.embeddings.create(model="text-embedding-3-small", input="some text"). The vector is in response.data[0].embedding. You can pass a list of texts as input to embed many chunks in one call (cheaper and faster).

To compare two embeddings we usually use cosine similarity:
• 1.0 — same direction, very similar meaning
• around 0 — unrelated
• negative — opposite direction (rare with text models)

Formula in simple words: dot product of the two vectors divided by the product of their lengths. Bilkul simple hai with numpy: np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)).

Common models: text-embedding-3-small (1536 dims, cheap, great default), text-embedding-3-large (3072 dims, more accurate), and free open-source ones like all-MiniLM-L6-v2 (384 dims) via sentence-transformers.''',
  analogy: 'Embeddings are like GPS coordinates for meaning. Lahore and Islamabad have coordinates that are fairly close, while Lahore and London are far apart. In the same way, "cheap flights" and "low-cost airline tickets" get coordinates close together on the meaning map.',
  whyImportant: 'Embeddings power semantic search, RAG retrieval, recommendations, duplicate detection and clustering. If you understand how they are created and compared, you can debug why your chatbot retrieved the wrong chunk — the most common RAG problem.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create an embedding with the OpenAI API and look at its size and first few numbers.',
      code: r'''# pip install openai   (set OPENAI_API_KEY env variable)
from openai import OpenAI  # OpenAI SDK v1

# Client banao
client = OpenAI()

# Text ko embedding (numbers ki list) mein badlo
response = client.embeddings.create(
    model="text-embedding-3-small",  # sasta aur acha embedding model
    input="Biryani is my favourite food",  # jis text ka vector chahiye
)  # call khatam

# Vector nikalo - pehle (aur yahan akele) text ka
vector = response.data[0].embedding
# Kitne numbers hain?
print(len(vector))   # 1536
# Pehle 5 numbers dekho (har dafa thore se alag ho sakte hain)
print(vector[:5])''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — FAQ semantic search',
      description: 'Embed all FAQ questions in one call, then find the closest FAQ for a user question using cosine similarity.',
      code: r'''# pip install openai numpy   (set OPENAI_API_KEY env variable)
import numpy as np  # cosine similarity ke liye
from openai import OpenAI  # OpenAI SDK v1

# Client
client = OpenAI()

# Shop ke FAQs
faqs = ["What is your refund policy?", "How long does delivery take?", "Do you accept cash on delivery?"]

# Ek hi call mein sab texts embed karo (list input)
def embed(texts: list[str]) -> np.ndarray:
    resp = client.embeddings.create(model="text-embedding-3-small", input=texts)  # batch call
    return np.array([d.embedding for d in resp.data])  # har text ka vector, same order

# Cosine similarity: dot / (lengths ka product)
def cosine(a: np.ndarray, b: np.ndarray) -> float:
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)))  # -1 se 1 tak

# FAQs ke vectors ek dafa bana lo
faq_vectors = embed(faqs)
# User ka sawal - koi common word nahi, phir bhi match hoga
user_vec = embed(["Can I get my money back?"])[0]

# Har FAQ ka score nikalo
scores = [cosine(user_vec, v) for v in faq_vectors]
# Sab se zyada score wala FAQ
best = int(np.argmax(scores))
# Result print karo
print(faqs[best], round(scores[best], 3))  # refund policy wala FAQ''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Reading the embedding from the wrong place',
      wrongCode: r'''resp = client.embeddings.create(model="text-embedding-3-small", input="hi")
vector = resp.embedding   # AttributeError''',
      correctCode: r'''resp = client.embeddings.create(model="text-embedding-3-small", input="hi")
vector = resp.data[0].embedding   # list of 1536 floats''',
      explanation: 'The response holds a list called data with one item per input text. Each item has an .embedding attribute, so use resp.data[i].embedding.',
    ),
    CommonMistake(
      title: 'Embedding chunks one API call at a time',
      wrongCode: r'''vectors = []
for chunk in chunks:   # 2,000 chunks = 2,000 API calls
    r = client.embeddings.create(model="text-embedding-3-small", input=chunk)
    vectors.append(r.data[0].embedding)''',
      correctCode: r'''vectors = []
for i in range(0, len(chunks), 100):   # batches of 100
    r = client.embeddings.create(model="text-embedding-3-small", input=chunks[i:i + 100])
    vectors.extend(d.embedding for d in r.data)''',
      explanation: 'input accepts a list, so send chunks in batches. It is much faster, hits rate limits less often, and the results come back in the same order as the input.',
    ),
    CommonMistake(
      title: 'Comparing embeddings with == or plain distance on raw text',
      wrongCode: r'''if question == faq:   # exact text match only
    print("match")''',
      correctCode: r'''score = cosine(embed([question])[0], embed([faq])[0])
if score > 0.5:   # tune this threshold on real examples
    print("similar meaning")''',
      explanation: 'Exact string comparison misses paraphrases. Compare embeddings with cosine similarity and choose a threshold by testing on your own data — good thresholds differ between models.',
    ),
  ],
  summary: [
    'An embedding is a vector of numbers that captures the meaning of text.',
    'Create them with client.embeddings.create(model="text-embedding-3-small", input=...).',
    'The vector lives at response.data[i].embedding; pass a list to batch.',
    'Cosine similarity near 1.0 means similar meaning; near 0 means unrelated.',
  ],
  quiz: [
    QuizModel(
      question: 'What does an embedding represent?',
      options: [
        'The meaning of text as a list of numbers',
        'A compressed ZIP file of the text',
        'The number of words in a sentence',
        'An encrypted version of the text',
      ],
      correctAnswerIndex: 0,
      hint: 'Similar meanings should end up close together.',
      explanation: 'An embedding is a vector that captures meaning, so similar texts have similar vectors. It is not compression or encryption — you cannot get the original text back from it.',
    ),
    QuizModel(
      question: 'Two sentences have a cosine similarity of 0.92. What does that suggest?',
      options: [
        'They are completely unrelated',
        'They have opposite meanings',
        'They contain exactly 92% of the same words',
        'They have very similar meanings',
      ],
      correctAnswerIndex: 3,
      hint: 'The maximum cosine similarity is 1.0.',
      explanation: 'A value close to 1.0 means the vectors point in nearly the same direction, i.e. similar meaning. It is not a word-overlap percentage — two sentences can score high with no shared words.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import numpy as np

def cosine(a, b):
    a, b = np.array(a), np.array(b)
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))

print(round(cosine([1, 2, 3], [2, 4, 6]), 2))''',
      options: ['2.0', '28.0', '1.0', '0.5'],
      correctAnswerIndex: 2,
      hint: 'The second vector is just the first one multiplied by 2.',
      explanation: 'Both vectors point in exactly the same direction, so the cosine is 28 / 28 = 1.0. Cosine ignores length, so doubling a vector does not give 2.0; 28 is only the raw dot product.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Using the same cosine() function, what does this print?',
      code: r'''print(round(cosine([1, 0], [0, 1]), 2), round(cosine([1, 0], [1, 1]), 2))''',
      options: ['1.0 0.71', '0.0 0.71', '0.0 1.0', '0.0 0.5'],
      correctAnswerIndex: 1,
      hint: 'The first pair is at 90 degrees, the second at 45 degrees.',
      explanation: '[1, 0] and [0, 1] are perpendicular, so the dot product and the cosine are 0.0. For [1, 0] and [1, 1] it is 1 / (1 × 1.414) ≈ 0.71, not 0.5.',
    ),
  ],
);

const TopicModel _p7t4 = TopicModel(
  id: 'p7_t4',
  title: 'ChromaDB Setup',
  estimatedMinutes: 25,
  content: '''ChromaDB is an open-source vector database that runs inside your Python program — no server needed. Install it with pip install chromadb.

The core API:
1. client = chromadb.PersistentClient(path="./chroma_db") — saves data to a folder so it survives restarts (chromadb.Client() is in-memory only).
2. collection = client.get_or_create_collection(name="faq") — a collection is like a table.
3. collection.add(ids=[...], documents=[...], metadatas=[...]) — Chroma embeds the documents for you.
4. collection.query(query_texts=["..."], n_results=3) — returns the closest documents.

By default Chroma uses a small free local embedding model (all-MiniLM-L6-v2, downloaded on first use). To use OpenAI instead, pass embedding_function=OpenAIEmbeddingFunction(...) when creating the collection — and keep using the same function every time you open it.

Query results are a dictionary of lists of lists: results["documents"][0] holds the matches for your FIRST query text. You also get "ids", "metadatas" and "distances" (smaller distance = more similar). Use where={"source": "faq.pdf"} to filter by metadata, and upsert() instead of add() when ids may already exist.''',
  analogy: 'ChromaDB is like a smart filing cabinet in your own room. Each drawer is a collection, each file has a label (id), the paper itself (document) and sticky notes (metadata). You can ask "give me the 3 files most similar to this question" and it pulls them out instantly.',
  whyImportant: 'ChromaDB is the quickest way to build and test a real RAG system on your laptop, and LangChain integrates with it directly. Knowing its API and result format lets you prototype in minutes and debug retrieval problems before moving to a larger production database.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create a persistent collection, add documents with metadata, and query it using Chroma\'s default local embeddings.',
      code: r'''# pip install chromadb
import chromadb  # vector database

# Data ./chroma_db folder mein save hoga (restart ke baad bhi rahega)
client = chromadb.PersistentClient(path="./chroma_db")
# Collection = table jaisa; pehle se ho to wohi mil jayega
collection = client.get_or_create_collection(name="faq")

# Documents add karo - Chroma khud embeddings banata hai
collection.upsert(  # upsert: dobara chalane par duplicate error nahi
    ids=["f1", "f2", "f3"],  # har doc ka unique id
    documents=[  # asli text
        "Refunds are allowed within 7 days.",  # refund
        "Delivery takes 2-3 working days.",  # delivery
        "We accept cash on delivery and cards.",  # payment
    ],  # documents khatam
    metadatas=[{"topic": "refund"}, {"topic": "delivery"}, {"topic": "payment"}],  # extra info
)  # upsert khatam

# Sawal poocho - 2 sab se milte julte docs
results = collection.query(query_texts=["Can I return my order?"], n_results=2)
# [0] = pehle query text ke results
print(results["documents"][0])   # refund wala doc pehle
# Distances: chhota = zyada similar
print(results["distances"][0])''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Course notes with OpenAI embeddings',
      description: 'Use OpenAI embeddings inside Chroma and filter results by metadata, as a study-helper app would.',
      code:
          r'''# pip install chromadb openai   (set OPENAI_API_KEY env variable)
import os  # API key env se lene ke liye
import chromadb  # vector database
from chromadb.utils.embedding_functions import OpenAIEmbeddingFunction  # OpenAI embedder

# OpenAI embedding function - har dafa yahi use karna hai
openai_ef = OpenAIEmbeddingFunction(api_key=os.environ["OPENAI_API_KEY"], model_name="text-embedding-3-small")

# Persistent client
client = chromadb.PersistentClient(path="./notes_db")
# Collection ke saath embedding function attach karo
notes = client.get_or_create_collection(name="course_notes", embedding_function=openai_ef)

# Notes add/update karo, subject aur week metadata ke saath
notes.upsert(
    ids=["py1", "py2", "sql1"],  # unique ids
    documents=["Lists are ordered and mutable.", "Tuples cannot be changed after creation.", "JOIN combines rows from two tables."],  # notes
    metadatas=[{"subject": "python", "week": 1}, {"subject": "python", "week": 1}, {"subject": "sql", "week": 3}],  # filters ke liye
)  # upsert khatam

# Sirf python notes mein search karo (where filter)
res = notes.query(query_texts=["Which collection type is immutable?"], n_results=1, where={"subject": "python"})
# Pehli query ka pehla result aur uska metadata
print(res["documents"][0][0], res["metadatas"][0][0])
# Collection mein kitne items hain
print(notes.count())   # 3''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting that results are nested lists',
      wrongCode:
          r'''res = collection.query(query_texts=["refund?"], n_results=2)
for doc in res["documents"]:
    print(doc)   # prints a whole list, not each doc''',
      correctCode:
          r'''res = collection.query(query_texts=["refund?"], n_results=2)
for doc in res["documents"][0]:   # [0] = first query
    print(doc)''',
      explanation: 'query() supports many query texts at once, so every field is a list per query. Index [0] to get the results of your first (and usually only) question.',
    ),
    CommonMistake(
      title: 'Using the in-memory client and expecting data to persist',
      wrongCode: r'''client = chromadb.Client()   # in-memory
# ...add 5,000 chunks, restart script -> everything is gone''',
      correctCode: r'''client = chromadb.PersistentClient(path="./chroma_db")
# data is saved to disk and reloaded next time''',
      explanation: 'chromadb.Client() keeps data in RAM only. Use PersistentClient(path=...) so you do not have to re-embed (and pay for) all your documents on every run.',
    ),
    CommonMistake(
      title: 'Re-adding the same ids with add()',
      wrongCode:
          r'''collection.add(ids=["f1"], documents=["Refunds within 7 days."])
# run the script again -> id "f1" already exists, nothing updated''',
      correctCode: r'''collection.upsert(ids=["f1"], documents=["Refunds within 14 days."])
# inserts if new, updates if the id already exists''',
      explanation: 'add() does not overwrite existing ids, so re-running an indexing script will not update changed text. upsert() inserts new ids and updates existing ones.',
    ),
  ],
  summary: [
    'PersistentClient(path=...) saves data to disk; Client() is in-memory only.',
    'get_or_create_collection() opens or creates a collection (like a table).',
    'add()/upsert() take ids, documents and metadatas; Chroma embeds automatically.',
    'query() returns nested lists — use results["documents"][0] for the first query.',
    'Use where={...} for metadata filters and keep the same embedding function.',
  ],
  quiz: [
    QuizModel(
      question: 'Which ChromaDB client saves your data to disk so it survives a restart?',
      options: [
        'chromadb.Client()',
        'chromadb.PersistentClient(path="./chroma_db")',
        'chromadb.MemoryClient()',
        'chromadb.TempClient()',
      ],
      correctAnswerIndex: 1,
      hint: 'Look for the word that means "lasting".',
      explanation: 'PersistentClient writes data to the folder given in path. chromadb.Client() is an in-memory client, so its data disappears when the program ends.',
    ),
    QuizModel(
      question: 'In collection.query() results, what does a SMALLER value in "distances" mean?',
      options: [
        'The document is less similar',
        'The document is newer',
        'The document is more similar to the query',
        'The document is shorter',
      ],
      correctAnswerIndex: 2,
      hint: 'Distance is the opposite of similarity.',
      explanation: 'Distance measures how far apart two vectors are, so a smaller distance means a closer, more similar match. It has nothing to do with document age or length.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'This dict has the same shape Chroma returns. What does the code print?',
      code: r'''results = {
    "ids": [["d2", "d1"]],
    "documents": [["Shipping takes 3 days.", "Refunds within 7 days."]],
    "distances": [[0.21, 0.58]],
}
print(results["documents"][0][0])''',
      options: [
        "['Shipping takes 3 days.', 'Refunds within 7 days.']",
        'Refunds within 7 days.',
        'd2',
        'Shipping takes 3 days.',
      ],
      correctAnswerIndex: 3,
      hint:
          'The first [0] picks the query, the second [0] picks the best match.',
      explanation: 'results["documents"][0] is the list for the first query and [0] again is its top match: "Shipping takes 3 days.". Stopping after one [0] would print the whole list.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''results = {"ids": [["d2", "d1", "d3"]], "distances": [[0.21, 0.48, 0.93]]}

close = [i for i, d in zip(results["ids"][0], results["distances"][0]) if d < 0.5]
print(close)''',
      options: ["['d2', 'd1']", "['d2']", "['d3']", "['d2', 'd1', 'd3']"],
      correctAnswerIndex: 0,
      hint: 'Keep ids whose distance is below 0.5.',
      explanation: 'zip pairs each id with its distance; 0.21 and 0.48 are below 0.5, so d2 and d1 are kept. d3 (0.93) is too far, so including it would be wrong.',
    ),
  ],
);

const TopicModel _p7t5 = TopicModel(
  id: 'p7_t5',
  title: 'PDF Loader',
  estimatedMinutes: 20,
  content: '''Most company knowledge lives in PDFs: policies, manuals, research papers, invoices. Before RAG can use them you must (1) extract the text and (2) cut it into chunks.

Loading: LangChain's PyPDFLoader (pip install langchain-community pypdf) reads a PDF and returns a list of Document objects — one per page. Each Document has:
• page_content — the text of that page
• metadata — a dict including "source" (the file path) and "page" (0-based page number)

Splitting: a page can be too long for good retrieval, so we split it with RecursiveCharacterTextSplitter from langchain_text_splitters. It tries to break on paragraphs first, then lines, then sentences/words, so chunks stay readable. Two settings matter:
• chunk_size — max characters per chunk (500-1000 is a good start)
• chunk_overlap — characters repeated between neighbouring chunks (10-20%), so a sentence cut in half still appears whole somewhere

splitter.split_documents(pages) keeps each page's metadata on every chunk, so later you can cite "page 4 of handbook.pdf". Yaad rakho: scanned PDFs are just images — PyPDFLoader returns empty text for them and you need OCR first.''',
  analogy: 'Loading and splitting a PDF is like preparing a thick textbook for revision. First you photocopy every page (load), then you cut the pages into small flashcards (chunks), with a little overlap so no sentence is lost between two cards, and you write the page number on the back of each card (metadata).',
  whyImportant: 'Bad loading or chunking is the number one reason RAG bots give wrong answers. Chunks that are too big bury the answer; chunks that are too small lose context. Getting this step right, with page metadata for citations, makes every later step work better.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Load a PDF into page Documents and inspect the text and metadata.',
      code: r'''# pip install langchain-community pypdf
from langchain_community.document_loaders import PyPDFLoader  # PDF reader

# Loader banao - apni PDF ka path do
loader = PyPDFLoader("handbook.pdf")
# load() har page ka ek Document deta hai
pages = loader.load()

# Kitne pages mile
print("Pages:", len(pages))
# Pehle page ke pehle 200 characters
print(pages[0].page_content[:200])
# Metadata: source aur page (0 se shuru hota hai)
print(pages[0].metadata["source"], pages[0].metadata["page"])
# Insaanon ke liye page number = page + 1
print("Human page number:", pages[0].metadata["page"] + 1)''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Indexing a folder of policy PDFs',
      description: 'Load every PDF in a folder, skip empty (scanned) pages and split everything into overlapping chunks ready for embedding.',
      code: r'''# pip install langchain-community langchain-text-splitters pypdf
from pathlib import Path  # folder ki files ke liye
from langchain_community.document_loaders import PyPDFLoader  # PDF loader
from langchain_text_splitters import RecursiveCharacterTextSplitter  # smart splitter

# Saare pages yahan jama honge
all_pages = []
# policies folder ki har PDF par loop
for pdf in Path("policies").glob("*.pdf"):
    pages = PyPDFLoader(str(pdf)).load()  # har PDF load karo
    good = [p for p in pages if p.page_content.strip()]  # khali (scanned) pages hatao
    print(f"{pdf.name}: {len(good)}/{len(pages)} pages with text")  # report
    all_pages.extend(good)  # list mein jodo

# Splitter: 800 chars ke chunks, 100 chars overlap
splitter = RecursiveCharacterTextSplitter(chunk_size=800, chunk_overlap=100)
# split_documents metadata (source, page) har chunk par rakhta hai
chunks = splitter.split_documents(all_pages)

# Kitne chunks bane
print("Total chunks:", len(chunks))
# Ek chunk ka source aur page dekho (citation ke liye)
print(chunks[0].metadata["source"], "page", chunks[0].metadata["page"] + 1)''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Treating metadata["page"] as the printed page number',
      wrongCode: r'''print("See page", doc.metadata["page"])
# shows "See page 0" for the first page''',
      correctCode: r'''print("See page", doc.metadata["page"] + 1)
# shows "See page 1"''',
      explanation: 'PyPDFLoader numbers pages from 0, like Python lists. Add 1 when showing page numbers to users.',
    ),
    CommonMistake(
      title: 'Overlap bigger than the chunk size',
      wrongCode: r'''splitter = RecursiveCharacterTextSplitter(chunk_size=200, chunk_overlap=500)
# ValueError: overlap larger than chunk size''',
      correctCode: r'''splitter = RecursiveCharacterTextSplitter(chunk_size=800, chunk_overlap=100)
# overlap is about 10-20% of chunk_size''',
      explanation: 'Overlap must be smaller than the chunk size, otherwise the splitter can never move forward. Keep it around 10-20% of chunk_size.',
    ),
    CommonMistake(
      title: 'Using split_text() on Documents and losing metadata',
      wrongCode: r'''text = " ".join(p.page_content for p in pages)
chunks = splitter.split_text(text)   # plain strings, no page info''',
      correctCode: r'''chunks = splitter.split_documents(pages)
# Documents that keep source + page metadata''',
      explanation: 'split_text() returns plain strings, so you can no longer tell which file or page a chunk came from. split_documents() keeps the metadata needed for citations and filtering.',
    ),
  ],
  summary: [
    'PyPDFLoader(path).load() returns one Document per page.',
    'Each Document has page_content and metadata with source and a 0-based page.',
    'RecursiveCharacterTextSplitter cuts text into readable, overlapping chunks.',
    'Use split_documents() to keep metadata for citations.',
    'Scanned PDFs have no text layer — they need OCR first.',
  ],
  quiz: [
    QuizModel(
      question: 'Why do we use chunk_overlap when splitting documents?',
      options: [
        'To make the PDF file smaller',
        'So that information cut at a chunk boundary still appears complete in one chunk',
        'To remove duplicate pages',
        'To speed up the PDF loader',
      ],
      correctAnswerIndex: 1,
      hint: 'What happens to a sentence that falls exactly on the cut line?',
      explanation: 'Overlap repeats a few characters between neighbouring chunks, so a sentence split at the boundary is still whole in at least one chunk. It actually adds a little extra text — it does not shrink files or speed up loading.',
    ),
    QuizModel(
      question: 'What does PyPDFLoader("report.pdf").load() return?',
      options: [
        'One long string with all the text',
        'A list of embeddings',
        'A list of Document objects, usually one per page',
        'A pandas DataFrame',
      ],
      correctAnswerIndex: 2,
      hint: 'Each item has page_content and metadata.',
      explanation: 'load() returns a list of Document objects, one per page, each with page_content and metadata. Embeddings are created later by an embedding model, not by the loader.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'This simple splitter mimics chunk_size and chunk_overlap. What does it print?',
      code: r'''def chunk(text, size, overlap):
    step = size - overlap
    return [text[i:i + size] for i in range(0, len(text), step)]

chunks = chunk("a" * 1000, 400, 100)
print(len(chunks), [len(c) for c in chunks])''',
      options: [
        '3 [400, 400, 200]',
        '4 [400, 400, 400, 100]',
        '3 [400, 400, 400]',
        '4 [300, 300, 300, 100]',
      ],
      correctAnswerIndex: 1,
      hint: 'The window moves forward by size - overlap = 300 characters each time.',
      explanation: 'Start positions are 0, 300, 600 and 900, giving 4 chunks; the first three are 400 characters and the last one only has 100 left. Thinking the step is 400 (ignoring overlap) leads to the wrong answer of 3 chunks.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'These dicts mimic loaded PDF pages. What does the code print?',
      code: r'''pages = [{"page": i, "text": f"Page {i + 1} text"} for i in range(5)]
print(len(pages), pages[-1]["page"], pages[-1]["text"])''',
      options: [
        '5 5 Page 5 text',
        '5 4 Page 4 text',
        '4 4 Page 5 text',
        '5 4 Page 5 text',
      ],
      correctAnswerIndex: 3,
      hint: 'range(5) gives 0 to 4, and the text adds 1.',
      explanation: 'There are 5 pages; the last one has page index 4 (0-based) but its human text says Page 5. This is exactly why you add 1 to metadata["page"] when citing.',
    ),
  ],
);

const TopicModel _p7t6 = TopicModel(
  id: 'p7_t6',
  title: 'Building PDF Chatbot',
  estimatedMinutes: 30,
  content: '''Now we connect every piece into a "chat with your PDF" bot using LangChain:
1. Load — PyPDFLoader reads the pages.
2. Split — RecursiveCharacterTextSplitter makes overlapping chunks.
3. Embed + store — Chroma.from_documents(chunks, OpenAIEmbeddings(...), persist_directory=...) from langchain_chroma.
4. Retrieve — retriever = vectorstore.as_retriever(search_kwargs={"k": 4}).
5. Generate — an LCEL chain sends the retrieved context and the question to the LLM.

The modern LCEL chain looks like this:
{"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | llm | StrOutputParser()

Samjho aise: the question flows into the dict; one branch sends it to the retriever (and format_docs turns the Documents into one text block), the other passes it through unchanged. The prompt fills {context} and {question}, the LLM answers and the parser returns a plain string. Older tutorials use RetrievalQA or LLMChain — those are legacy; LCEL is the current way.

Index once, query many times: building the vector store costs embedding calls, so save it with persist_directory and reopen it with Chroma(persist_directory=..., embedding_function=...) next time. Show the page numbers of the retrieved chunks so users can verify answers.''',
  analogy: 'The PDF chatbot is like a library help desk. The librarian (retriever) quickly pulls the 4 most relevant pages, a clerk (format_docs) staples them together, and an expert (the LLM) reads only those pages to answer your question — and tells you which pages to check.',
  whyImportant: '"Chat with your documents" is the most requested AI feature in companies — HR bots, legal assistants, study helpers. Building one end to end shows you understand the full RAG pipeline, and it is a strong portfolio project for AI engineering jobs.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'The full pipeline in one script: load, split, embed into Chroma and answer with an LCEL chain.',
      code: r'''# pip install langchain-openai langchain-chroma langchain-community langchain-text-splitters pypdf
from langchain_chroma import Chroma  # vector store
from langchain_community.document_loaders import PyPDFLoader  # PDF loader
from langchain_core.output_parsers import StrOutputParser  # output ko string banata hai
from langchain_core.prompts import ChatPromptTemplate  # prompt template
from langchain_core.runnables import RunnablePassthrough  # input aage pass karta hai
from langchain_openai import ChatOpenAI, OpenAIEmbeddings  # LLM + embeddings
from langchain_text_splitters import RecursiveCharacterTextSplitter  # splitter

# 1-2. PDF load karo aur chunks banao
pages = PyPDFLoader("handbook.pdf").load()  # har page ek Document
chunks = RecursiveCharacterTextSplitter(chunk_size=1000, chunk_overlap=200).split_documents(pages)  # chunks

# 3. Embed karke Chroma mein disk par save karo (sirf pehli dafa)
vectorstore = Chroma.from_documents(chunks, OpenAIEmbeddings(model="text-embedding-3-small"), persist_directory="./handbook_db")
# 4. Retriever: har sawal par top 4 chunks
retriever = vectorstore.as_retriever(search_kwargs={"k": 4})

# Prompt: rules + context system mein, sawal human mein
prompt = ChatPromptTemplate.from_messages([
    ("system", "Answer ONLY from the context. If it is not there, say you don't know.\n\nContext:\n{context}"),  # rules
    ("human", "{question}"),  # user ka sawal
])  # prompt ready

# Documents ko ek text block mein jodo
def format_docs(docs):
    return "\n\n".join(d.page_content for d in docs)  # chunks ke beech khali line

# 5. LCEL chain: context + question -> prompt -> LLM -> string
chain = {"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | ChatOpenAI(model="gpt-4o-mini", temperature=0) | StrOutputParser()

# Sawal poocho
print(chain.invoke("How many annual leaves do employees get?"))''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — HR handbook chatbot with sources',
      description: 'Reopen the saved vector store (no re-embedding), chat in a loop and show which pages the answer came from.',
      code: r'''# pip install langchain-openai langchain-chroma
from langchain_chroma import Chroma  # vector store
from langchain_core.output_parsers import StrOutputParser  # string output
from langchain_core.prompts import ChatPromptTemplate  # prompt
from langchain_openai import ChatOpenAI, OpenAIEmbeddings  # LLM + embeddings

# Pehle se bana hua DB kholo - same embedding model zaroori hai
store = Chroma(persist_directory="./handbook_db", embedding_function=OpenAIEmbeddings(model="text-embedding-3-small"))
# Retriever: top 4 chunks
retriever = store.as_retriever(search_kwargs={"k": 4})

# Prompt template
prompt = ChatPromptTemplate.from_messages([
    ("system", "You are a friendly HR assistant. Use ONLY this context:\n{context}"),  # rules
    ("human", "{question}"),  # sawal
])  # prompt ready
# Chain: prompt -> LLM -> string (context hum khud denge)
answer_chain = prompt | ChatOpenAI(model="gpt-4o-mini", temperature=0) | StrOutputParser()

# Chat loop - "exit" likho to band
while (question := input("You: ")) != "exit":
    docs = retriever.invoke(question)  # relevant chunks lo
    context = "\n\n".join(d.page_content for d in docs)  # ek text bana do
    answer = answer_chain.invoke({"context": context, "question": question})  # jawab lo
    pages = sorted({d.metadata["page"] + 1 for d in docs})  # unique page numbers, 1 se shuru
    print("Bot:", answer)  # jawab dikhao
    print("Sources: pages", pages)  # user khud check kar sake''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Re-embedding the whole PDF on every run',
      wrongCode: r'''# runs at every app start -> pays for embeddings again
# and adds duplicate chunks to the same folder
store = Chroma.from_documents(chunks, embeddings, persist_directory="./db")''',
      correctCode: r'''import os
if os.path.exists("./db"):
    store = Chroma(persist_directory="./db", embedding_function=embeddings)
else:
    store = Chroma.from_documents(chunks, embeddings, persist_directory="./db")''',
      explanation: 'from_documents() embeds and inserts every chunk each time it runs, costing money and creating duplicates. Index once, then reopen the persisted store with Chroma(persist_directory=...).',
    ),
    CommonMistake(
      title: 'Sending raw Document objects into the prompt',
      wrongCode: r'''chain = {"context": retriever, "question": RunnablePassthrough()} | prompt | llm
# context becomes "[Document(metadata={...}, page_content=...)]"''',
      correctCode: r'''chain = {"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | llm
# context is clean text joined with blank lines''',
      explanation: 'The retriever returns a list of Document objects; without format_docs their Python repr (with metadata noise) is pasted into the prompt. Pipe the retriever into a function that joins page_content.',
    ),
    CommonMistake(
      title: 'Passing a dict to a chain that expects a plain question',
      wrongCode: r'''chain.invoke({"question": "What is the leave policy?"})
# the whole dict is passed through and sent to the retriever''',
      correctCode: r'''chain.invoke("What is the leave policy?")
# RunnablePassthrough forwards the string as "question"''',
      explanation: 'With {"context": retriever | format_docs, "question": RunnablePassthrough()}, the chain input itself is the question. Pass a plain string; the dict at the start of the chain builds the prompt variables for you.',
    ),
  ],
  summary: [
    'Pipeline: load → split → embed + store → retrieve → generate.',
    'Modern LCEL chain: {"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | llm | StrOutputParser().',
    'RetrievalQA and LLMChain are legacy — prefer LCEL.',
    'Index once with persist_directory, then reopen the store instead of re-embedding.',
    'Show page numbers from metadata so users can verify answers.',
  ],
  quiz: [
    QuizModel(
      question: 'In the LCEL chain {"context": retriever | format_docs, "question": RunnablePassthrough()} | prompt | llm, what does RunnablePassthrough() do?',
      options: [
        'It skips the LLM call',
        'It forwards the original input (the question) unchanged',
        'It retrieves documents from Chroma',
        'It converts the answer to a string',
      ],
      correctAnswerIndex: 1,
      hint: 'Its name says what it does with the input.',
      explanation: 'RunnablePassthrough passes the chain input through untouched, so the prompt gets the user\'s question. Retrieving is the retriever\'s job and converting to a string is StrOutputParser\'s job.',
    ),
    QuizModel(
      question: 'Your PDF bot works, but every restart takes minutes and costs money. What is the best fix?',
      options: [
        'Use a bigger LLM',
        'Set chunk_overlap to 0',
        'Persist the vector store once and reopen it with Chroma(persist_directory=...)',
        'Lower k from 4 to 1',
      ],
      correctAnswerIndex: 2,
      hint: 'Which step is slow and paid, and does it need to repeat?',
      explanation: 'Embedding all chunks is the slow, paid step and only needs to happen when the PDF changes. Changing k or overlap affects answer quality, not the indexing cost on startup.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''from langchain_core.documents import Document

docs = [
    Document(page_content="Annual leave: 20 days", metadata={"page": 3}),
    Document(page_content="Sick leave: 10 days", metadata={"page": 4}),
    Document(page_content="Office: 9 to 5", metadata={"page": 1}),
]
top = docs[:2]
print(sorted({d.metadata["page"] + 1 for d in top}))''',
      options: ['[3, 4]', '[2, 4, 5]', '[4, 5]', '[5, 4]'],
      correctAnswerIndex: 2,
      hint: 'Slice first, then add 1 to each page, then sort.',
      explanation: 'docs[:2] keeps the first two Documents with pages 3 and 4; adding 1 gives {4, 5} and sorted() returns [4, 5]. [3, 4] forgets the +1 and [2, 4, 5] ignores the slice.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Using the same docs list, what does this print?',
      code: r'''def format_docs(docs):
    return "\n\n".join(f"[p{d.metadata['page'] + 1}] {d.page_content}" for d in docs)

print(format_docs(docs[1:]).splitlines()[0])''',
      options: [
        '[p5] Sick leave: 10 days',
        '[p4] Annual leave: 20 days',
        '[p4] Sick leave: 10 days',
        '[p2] Office: 9 to 5',
      ],
      correctAnswerIndex: 0,
      hint: 'docs[1:] starts from the second Document.',
      explanation: 'docs[1:] skips the annual-leave doc, so the first line is the sick-leave doc with page 4 + 1 = 5: "[p5] Sick leave: 10 days". "[p4] ..." forgets that pages are 0-based.',
    ),
  ],
);

const TopicModel _p7t7 = TopicModel(
  id: 'p7_t7',
  title: 'FastAPI Integration',
  estimatedMinutes: 25,
  content: '''A RAG script on your laptop is not a product yet. To let a website, mobile app (like a Flutter app!) or another service use it, you wrap it in a web API. FastAPI is the most popular modern Python framework for this: fast, async-friendly and it generates interactive docs automatically.

The building blocks:
• app = FastAPI() — your application
• Pydantic models — classes like class AskRequest(BaseModel): question: str that define and validate the JSON going in and out
• Endpoints — functions decorated with @app.post("/ask") or @app.get("/health")
• response_model=AskResponse — guarantees the shape of the JSON you return
• uvicorn — the server that runs it: uvicorn main:app --reload (main = file name, app = the FastAPI variable)

Open http://127.0.0.1:8000/docs and you get a Swagger page where you can test every endpoint in the browser. Bilkul simple hai!

Good practices for a RAG API:
1. Load the vector store and build the chain ONCE at startup, not inside each request.
2. Use async def with await chain.ainvoke(...) so one slow LLM call does not block other users.
3. Validate input and return clear errors with HTTPException(status_code=400, detail="...").
4. Return the answer plus sources (page numbers) as structured JSON.''',
  analogy: 'FastAPI is like the counter of a restaurant. The kitchen (your RAG chain) does the real cooking, but customers never walk into the kitchen. They place an order at the counter in a fixed format (Pydantic request), and receive the food in a proper box (Pydantic response). uvicorn is the waiter who keeps the counter open.',
  whyImportant: 'Every AI product you see — chatbots in apps, support widgets on websites — talks to a backend API. Serving your RAG system with FastAPI is how it becomes usable by real users and other developers, and "built a RAG API with FastAPI" is a standout line on an AI engineer CV.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A minimal FastAPI app with Pydantic request/response models and a health check (no LLM needed).',
      code: r'''# pip install fastapi uvicorn    (save as main.py)
from fastapi import FastAPI  # web framework
from pydantic import BaseModel  # data validation

# App banao
app = FastAPI(title="Hello RAG API")

# Request ka shape: question zaroori, top_k optional (default 4)
class AskRequest(BaseModel):
    question: str  # user ka sawal
    top_k: int = 4  # kitne chunks chahiye

# Response ka shape
class AskResponse(BaseModel):
    answer: str  # jawab ka text
    sources: list[int]  # page numbers

# Simple GET endpoint - server zinda hai ya nahi
@app.get("/health")
def health() -> dict:  # health check function
    return {"status": "ok"}  # JSON mein badal jata hai

# POST endpoint - abhi sirf sawal wapas bhejta hai
@app.post("/ask", response_model=AskResponse)
def ask(req: AskRequest) -> AskResponse:  # req = validated JSON body
    return AskResponse(answer=f"You asked: {req.question} (top_k={req.top_k})", sources=[])  # dummy jawab

# Seedha python main.py se chalane ke liye
if __name__ == "__main__":
    import uvicorn  # ASGI server
    uvicorn.run(app, host="127.0.0.1", port=8000)  # phir http://127.0.0.1:8000/docs kholo''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — HR handbook RAG API',
      description: 'Serve the PDF chatbot from the previous topic as an async /ask endpoint that returns the answer and source pages.',
      code: r'''# pip install fastapi uvicorn langchain-openai langchain-chroma   (OPENAI_API_KEY set)
from fastapi import FastAPI, HTTPException  # API + error responses
from langchain_chroma import Chroma  # vector store
from langchain_core.output_parsers import StrOutputParser  # string output
from langchain_core.prompts import ChatPromptTemplate  # prompt
from langchain_openai import ChatOpenAI, OpenAIEmbeddings  # LLM + embeddings
from pydantic import BaseModel  # request/response models

# Startup par EK dafa: saved DB kholo aur chain banao
store = Chroma(persist_directory="./handbook_db", embedding_function=OpenAIEmbeddings(model="text-embedding-3-small"))
# Prompt: context ke andar se hi jawab
prompt = ChatPromptTemplate.from_messages([("system", "Answer ONLY from this context:\n{context}"), ("human", "{question}")])
# LCEL chain: prompt -> LLM -> string
answer_chain = prompt | ChatOpenAI(model="gpt-4o-mini", temperature=0) | StrOutputParser()

# FastAPI app
app = FastAPI(title="HR Handbook Bot")

# Input model
class AskRequest(BaseModel):
    question: str  # sawal
    top_k: int = 4  # kitne chunks

# Output model
class AskResponse(BaseModel):
    answer: str  # LLM ka jawab
    sources: list[int]  # page numbers

# Async endpoint - LLM ka intezar baqi users ko block nahi karta
@app.post("/ask", response_model=AskResponse)
async def ask(req: AskRequest) -> AskResponse:  # async handler
    if not req.question.strip():  # khali sawal check
        raise HTTPException(status_code=400, detail="Question cannot be empty")  # 400 error
    docs = await store.as_retriever(search_kwargs={"k": req.top_k}).ainvoke(req.question)  # chunks lo
    context = "\n\n".join(d.page_content for d in docs)  # ek text block
    answer = await answer_chain.ainvoke({"context": context, "question": req.question})  # jawab lo
    return AskResponse(answer=answer, sources=sorted({d.metadata["page"] + 1 for d in docs}))  # JSON response

# Chalao: uvicorn main:app --reload   phir /docs par test karo''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Building the vector store inside the endpoint',
      wrongCode: r'''@app.post("/ask")
async def ask(req: AskRequest):
    pages = PyPDFLoader("handbook.pdf").load()     # every request!
    store = Chroma.from_documents(pages, OpenAIEmbeddings())
    ...''',
      correctCode: r'''store = Chroma(persist_directory="./handbook_db",
               embedding_function=OpenAIEmbeddings(model="text-embedding-3-small"))

@app.post("/ask")
async def ask(req: AskRequest):
    docs = await store.as_retriever().ainvoke(req.question)
    ...''',
      explanation: 'Loading and embedding the PDF on every request makes each call slow and expensive. Build or open the store once when the app starts and reuse it in every request.',
    ),
    CommonMistake(
      title: 'Blocking calls inside async def',
      wrongCode: r'''@app.post("/ask")
async def ask(req: AskRequest):
    answer = chain.invoke(req.question)   # blocks the event loop
    return {"answer": answer}''',
      correctCode: r'''@app.post("/ask")
async def ask(req: AskRequest):
    answer = await chain.ainvoke(req.question)   # non-blocking
    return {"answer": answer}''',
      explanation: 'A slow synchronous call inside async def freezes the whole server while it waits, so other users queue up. Use the async ainvoke() with await, or make the endpoint a normal def so FastAPI runs it in a thread pool.',
    ),
    CommonMistake(
      title: 'Wrong uvicorn target',
      wrongCode: r'''uvicorn main.py --reload
# Error loading ASGI app. Import string "main.py" must be in format "<module>:<attribute>"''',
      correctCode: r'''uvicorn main:app --reload
# main = main.py (without .py), app = the FastAPI() variable''',
      explanation: 'uvicorn needs "module:variable", not a file path. If your file is api.py and the variable is server, the command is uvicorn api:server --reload.',
    ),
  ],
  summary: [
    'FastAPI turns your RAG pipeline into a web API any app can call.',
    'Pydantic BaseModel classes validate request and response JSON.',
    'Run with uvicorn main:app --reload and test at /docs.',
    'Load the vector store once at startup; use async def + await chain.ainvoke().',
    'Return the answer with sources, and use HTTPException for bad input.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the role of a Pydantic model like AskRequest in a FastAPI endpoint?',
      options: [
        'It stores embeddings in the database',
        'It defines and validates the shape of the incoming JSON',
        'It runs the web server',
        'It calls the LLM',
      ],
      correctAnswerIndex: 1,
      hint: 'What happens if the client forgets the "question" field?',
      explanation: 'The Pydantic model describes the expected JSON and FastAPI validates every request against it, returning a 422 error if fields are missing or wrong. Running the server is uvicorn\'s job, not Pydantic\'s.',
    ),
    QuizModel(
      question: 'Your FastAPI file is app.py and inside it you wrote server = FastAPI(). Which command starts it?',
      options: [
        'uvicorn app.py --reload',
        'uvicorn server:app --reload',
        'python server --reload',
        'uvicorn app:server --reload',
      ],
      correctAnswerIndex: 3,
      hint: 'The format is module:variable.',
      explanation: 'The module is app (from app.py) and the FastAPI variable is server, so the target is app:server. server:app swaps the two parts, and app.py is a file path, not an import string.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''from pydantic import BaseModel

class AskRequest(BaseModel):
    question: str
    top_k: int = 4

req = AskRequest(question="What is the leave policy?")
print(req.top_k, req.model_dump())''',
      options: [
        "4 {'question': 'What is the leave policy?', 'top_k': 4}",
        "None {'question': 'What is the leave policy?'}",
        "4 {'question': 'What is the leave policy?'}",
        'ValidationError',
      ],
      correctAnswerIndex: 0,
      hint: 'top_k was not passed, but it has a default.',
      explanation: 'top_k falls back to its default 4, and model_dump() includes every field, defaults too. No ValidationError occurs because the only required field, question, was provided.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Using the same AskRequest model, what does this print?',
      code: r'''req = AskRequest(question="Hi", top_k="3")
print(req.top_k + 1)''',
      options: ['31', 'TypeError', '4', 'ValidationError'],
      correctAnswerIndex: 2,
      hint: 'Pydantic tries to convert values to the declared type.',
      explanation: 'top_k is declared as int, so Pydantic converts the string "3" into the integer 3, and 3 + 1 = 4. "31" would need string concatenation, and there is no ValidationError because "3" is a valid number.',
    ),
  ],
);

const PhaseModel phase7 = PhaseModel(
  id: 7,
  title: 'RAG Systems',
  description: 'Ground LLMs in your own documents with embeddings, vector databases, PDF loaders and FastAPI.',
  icon: Icons.manage_search_rounded,
  topics: [_p7t1, _p7t2, _p7t3, _p7t4, _p7t5, _p7t6, _p7t7],
);
