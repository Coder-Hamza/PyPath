import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

// ─────────────────────────────────────────────────────────────
// Phase 9 — Cloud & AWS
// ─────────────────────────────────────────────────────────────

const TopicModel _p9t1 = TopicModel(
  id: 'p9_t1',
  title: 'Cloud Computing Basics',
  estimatedMinutes: 15,
  content: r'''Cloud computing means renting computers, storage and services over the internet instead of buying and running your own servers. You pay only for what you use, and you can scale up in minutes.

The three main service models:
• IaaS (Infrastructure as a Service) — you rent raw virtual machines and disks, e.g. AWS EC2
• PaaS (Platform as a Service) — you give code, the platform runs it, e.g. AWS Elastic Beanstalk, Heroku, Render
• SaaS (Software as a Service) — ready-made software in the browser, e.g. Gmail, Google Drive

Other key ideas:
• Serverless — you upload a function and the cloud runs it only when triggered (AWS Lambda)
• Region — a geographic location with data centres (e.g. Mumbai ap-south-1, Bahrain me-south-1)
• Pay-as-you-go — billing per second, hour, GB or request, so a forgotten server keeps costing money

The big three providers are AWS, Microsoft Azure and Google Cloud. In this phase we use AWS, the market leader. Yaad rakho: the cloud is powerful, but every running resource has a meter attached.''',
  analogy: 'Owning servers is like buying a generator for your house: big upfront cost, and you maintain it yourself. The cloud is like the electricity grid: plug in, use what you need, and pay the monthly bill based on the meter.',
  whyImportant: 'Almost every modern AI app — chatbots, APIs, data pipelines — runs in the cloud. Knowing cloud basics lets you put your Python projects online for real users, and cloud skills (especially AWS) are requested in a huge share of AI and backend job posts.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Compare buying a server with renting one in the cloud, using simple Python maths.',
      code: r'''# Apna server khareedna (on-premise) vs cloud par rent karna
server_price = 1500        # USD - server ek dafa khareedna
yearly_maintenance = 300   # USD - bijli, repair, cooling har saal

# Cloud: sirf jitne ghante chalao utna bill (pay-as-you-go)
hourly_rate = 0.0416       # USD per hour (small VM, example rate)
hours_per_day = 10         # roz sirf 10 ghante chalate hain
days = 365                 # poora saal

# Pehle saal ka kharcha calculate karo
on_prem_cost = server_price + yearly_maintenance
cloud_cost = hourly_rate * hours_per_day * days  # sirf use ka bill

# Results print karo, 2 decimal tak
print(f"Own server (year 1): {on_prem_cost} USD")    # 1800 USD
print(f"Cloud VM   (year 1): {cloud_cost:.2f} USD")  # 151.84 USD''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Choosing a service model',
      description: 'A tiny helper that maps what a startup needs to IaaS, PaaS, SaaS or serverless.',
      code: r'''# Har need ke liye best cloud model (simple rules)
def pick_model(need):
    # Poora control chahiye (OS, GPU drivers) - IaaS
    if need == "full control":
        return "IaaS (e.g. AWS EC2)"  # virtual machines
    # Sirf code deploy karna hai, server ki tension nahi - PaaS
    if need == "just deploy code":
        return "PaaS (e.g. Elastic Beanstalk, Render)"  # platform
    # Kabhi kabhi chalne wala chhota function - Serverless
    if need == "run on events":
        return "Serverless (e.g. AWS Lambda)"  # functions
    # Baaki sab: ready-made software use karo - SaaS
    return "SaaS (e.g. Gmail, Google Sheets)"

# Startup ki needs ki list
needs = ["full control", "just deploy code", "run on events", "team email"]
# Har need ke liye recommendation print karo
for n in needs:
    print(f"{n:18} -> {pick_model(n)}")  # need -> model''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Thinking "cloud" means free or unlimited',
      wrongCode: r'''# "It's just the cloud, I'll leave the server running"
# 1 forgotten VM x 24 hours x 30 days = surprise bill''',
      correctCode: r'''# Set a budget alert on day one
# Stop or delete resources when you finish practising
# Check the Billing dashboard every week''',
      explanation: 'Cloud resources are billed while they exist or run. Beginners commonly get bills from forgotten servers, so set budget alerts and clean up after every practice session.',
    ),
    CommonMistake(
      title: 'Confusing IaaS and SaaS',
      wrongCode: r'''# "EC2 is SaaS because it's on the internet"''',
      correctCode: r'''# EC2 = IaaS   (you manage the OS and software)
# Gmail = SaaS (you just use the finished app)''',
      explanation: 'Everything in the cloud is reached over the internet. The model depends on how much YOU manage: the VM and OS in IaaS, only your code in PaaS, nothing in SaaS.',
    ),
    CommonMistake(
      title: 'Picking a far-away region',
      wrongCode: r'''# Users in Pakistan, server in us-west-2 (Oregon)
# ~250 ms extra latency on every request''',
      correctCode: r'''# Pick a region near your users, e.g.
# ap-south-1 (Mumbai) or me-south-1 (Bahrain)
# Note: prices and available services differ per region''',
      explanation: 'Distance adds network delay. Choose a region close to your users (and check that it offers the services you need), and keep all your resources in the same region.',
    ),
  ],
  summary: [
    'Cloud = renting computing over the internet, pay-as-you-go.',
    'IaaS (EC2), PaaS (Beanstalk), SaaS (Gmail), plus serverless (Lambda).',
    'Pick a region close to your users.',
    'Every running resource costs money: set alerts and clean up.',
  ],
  quiz: [
    QuizModel(
      question: 'Which service model is AWS EC2 (virtual machines where you manage the OS)?',
      options: ['SaaS', 'PaaS', 'IaaS', 'DaaS'],
      correctAnswerIndex: 2,
      hint: 'You get raw infrastructure and manage everything on top of it.',
      explanation: 'EC2 gives you virtual machines and you install and manage the OS and software, which is Infrastructure as a Service. PaaS would hide the server and only ask for your code.',
    ),
    QuizModel(
      question: 'What does "pay-as-you-go" mean in cloud computing?',
      options: [
        'You pay one fixed price per year no matter what',
        'You pay based on actual usage, like hours, GB or requests',
        'Everything is free until you have 1,000 users',
        'You pay only when your app makes a profit',
      ],
      correctAnswerIndex: 1,
      hint: 'Think of an electricity meter.',
      explanation: 'Cloud providers bill by usage: compute time, storage size, data transfer or number of requests. A fixed yearly price is closer to buying your own server or a reserved plan.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''services = {
    "EC2": "IaaS",
    "Heroku": "PaaS",
    "Gmail": "SaaS",
    "Google Drive": "SaaS",
}
print(list(services.values()).count("SaaS"))''',
      options: ['1', '2', '4', '3'],
      correctAnswerIndex: 1,
      hint: 'Count how many values are exactly "SaaS".',
      explanation: 'Gmail and Google Drive are mapped to "SaaS", so count returns 2. 4 is the total number of services, not the number of SaaS entries.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''hourly = 0.0116
hours = 24 * 30
print(round(hourly * hours, 2))''',
      options: ['0.35', '8.35', '0.28', '83.52'],
      correctAnswerIndex: 1,
      hint: '24 x 30 = 720 hours in a month.',
      explanation: '0.0116 x 720 = 8.352, which rounds to 8.35 — the monthly cost of a small server left on 24/7. 0.28 would be just one day (24 hours).',
    ),
  ],
);

const TopicModel _p9t2 = TopicModel(
  id: 'p9_t2',
  title: 'AWS Account & Free Tier',
  estimatedMinutes: 20,
  content: r'''To use AWS you create an account at aws.amazon.com with an email, phone number and a payment card (a small temporary verification charge may appear). The email login is the root user — it has unlimited power, so protect it.

Account safety checklist:
1. Turn on MFA (multi-factor authentication) for the root user
2. Create a separate admin identity (IAM Identity Center user, or an IAM user) for daily work — never use root daily
3. Create a Budget (e.g. 5 USD per month) with email alerts at 80% and 100%
4. Install the AWS CLI and configure credentials only on your own machine

Free Tier (changed July 15, 2025): new accounts now get up to 200 USD in credits — 100 USD at sign-up plus up to 100 USD more for completing starter activities. You choose a Free plan (lasts 6 months or until credits run out, no charges, some services limited) or a Paid plan (credits still apply, then normal billing). Many "always free" offers continue, like 1 million Lambda requests per month. Accounts created before that date keep the older 12-month Free Tier.

Yaad rakho: AWS changes these offers, so always check the official AWS Free Tier page for the current rules before you build.''',
  analogy: 'The root user is like the original registry papers of your house — lock them in a safe. For daily life you use a house key (an admin user), and the budget alert is like an SMS from your bank whenever money leaves your account.',
  whyImportant: 'A leaked or unprotected AWS account can be used by attackers to run crypto-mining servers on your card within hours. Setting up MFA, a non-root user and a budget alert on day one is the habit that separates safe engineers from people with scary bills.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Install and configure the AWS CLI, then check which identity you are using (run in a terminal).',
      code: r'''# AWS CLI v2 install karo (docs.aws.amazon.com par OS ke hisaab se installer)
# Version check karo - "aws-cli/2.x" aana chahiye
aws --version

# Credentials set karo (IAM user ki keys - ROOT ki kabhi nahi)
# Yeh Access Key, Secret Key, region (e.g. ap-south-1) aur output format poochega
aws configure

# Check karo ke aap kaun ho (account id aur user ARN)
aws sts get-caller-identity

# Regions ki list dekho
aws ec2 describe-regions --output table

# Keys yahan save hoti hain - is file ko KABHI git mein na daalo
cat ~/.aws/credentials''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Budget alarm with boto3',
      description: 'Create a 5 USD monthly cost budget that emails you at 80% of actual spend.',
      code: r'''# pip install boto3  (credentials pehle "aws configure" se set hon)
import boto3  # AWS ka official Python SDK

# Apna account id nikaalo (STS service se)
account_id = boto3.client("sts").get_caller_identity()["Account"]

# Budgets service ka client banao
budgets = boto3.client("budgets")

# 5 USD monthly budget banao
budgets.create_budget(
    AccountId=account_id,  # kis account ka budget
    Budget={  # budget ki details
        "BudgetName": "monthly-5-usd",  # budget ka naam
        "BudgetLimit": {"Amount": "5", "Unit": "USD"},  # limit
        "TimeUnit": "MONTHLY",  # har mahine reset
        "BudgetType": "COST",   # paison ka budget
    },  # Budget dict khatam
    NotificationsWithSubscribers=[{  # alert ki setting
        "Notification": {  # kab alert bhejna hai
            "NotificationType": "ACTUAL",  # asal kharcha (forecast nahi)
            "ComparisonOperator": "GREATER_THAN",  # se zyada ho to
            "Threshold": 80.0,  # 80 percent par alert
            "ThresholdType": "PERCENTAGE",  # threshold percent mein
        },  # Notification khatam
        "Subscribers": [{"SubscriptionType": "EMAIL", "Address": "you@example.com"}],  # email
    }],  # notification list khatam
)  # create_budget call khatam
print("Budget created - check your email settings!")  # confirmation''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using the root user for everyday work',
      wrongCode: r'''# Logged in as root, created root access keys
aws configure   # pasting ROOT access keys''',
      correctCode: r'''# Root: MFA on, no access keys, locked away
# Daily work: an admin user from IAM Identity Center
# or an IAM user with its own keys and MFA
aws configure   # keys of the non-root user''',
      explanation: 'Root has unrestricted access, including closing the account and changing billing. If root keys leak, the attacker owns everything. Use root only for rare account-level tasks.',
    ),
    CommonMistake(
      title: 'Hard-coding access keys in code',
      wrongCode: r'''import boto3
s3 = boto3.client(
    "s3",
    aws_access_key_id="AKIA...",          # leaked when pushed to GitHub
    aws_secret_access_key="wJalr...",
)''',
      correctCode: r'''import boto3
# boto3 finds credentials automatically:
# env vars, ~/.aws/credentials, or an IAM role on AWS
s3 = boto3.client("s3")''',
      explanation: 'Bots scan GitHub for AWS keys within minutes of a push. Let boto3 load credentials from the environment, the credentials file or an IAM role, and add .env files to .gitignore.',
    ),
    CommonMistake(
      title: 'Assuming the Free Tier covers everything',
      wrongCode: r'''# "I'm on the free tier, so this GPU instance is free"''',
      correctCode: r'''# Check the AWS Free Tier page for each service
# Watch the credit balance in the Billing console
# Keep a Budget alert active at all times''',
      explanation: 'Only specific services and sizes are covered by credits or always-free limits, and the rules changed in July 2025. Large instances, GPUs and data transfer can burn credits fast, so verify before launching.',
    ),
  ],
  summary: [
    'Protect the root user with MFA and never use it daily.',
    'Use a separate admin identity and configure the CLI with its credentials.',
    'Create a Budget with email alerts before building anything.',
    'Since July 2025, new accounts get credits (up to 200 USD) and a 6-month Free plan — check the official page for current rules.',
    'Never put access keys in code or Git.',
  ],
  quiz: [
    QuizModel(
      question: 'What should you do FIRST after creating a new AWS account?',
      options: [
        'Create root access keys and save them in your project',
        'Launch the biggest EC2 instance to test the free tier',
        'Share the root login with your team',
        'Enable MFA on the root user and create a budget alert',
      ],
      correctAnswerIndex: 3,
      hint: 'Think security and cost safety.',
      explanation: 'MFA protects the all-powerful root user, and a budget alert warns you before costs grow. Root access keys are the opposite of safe and should not exist at all.',
    ),
    QuizModel(
      question: 'Where should boto3 get your AWS credentials from?',
      options: [
        'Environment variables, ~/.aws/credentials, or an IAM role',
        'Hard-coded strings inside your Python file',
        'A public GitHub gist',
        'The README of your project',
      ],
      correctAnswerIndex: 0,
      hint: 'boto3 has a credential chain it searches automatically.',
      explanation: 'boto3 automatically checks environment variables, the shared credentials file and attached IAM roles, so secrets never live in your code. Hard-coded keys are the classic way keys leak.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''response = {
    "UserId": "AIDA123EXAMPLE",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/ali",
}
print(response["Arn"].split("/")[-1])''',
      options: [
        '123456789012',
        'user',
        'ali',
        'arn:aws:iam::123456789012:user',
      ],
      correctAnswerIndex: 2,
      hint: 'split("/") breaks the ARN at the slash; [-1] is the last piece.',
      explanation: 'Splitting the ARN at "/" gives ["arn:aws:iam::123456789012:user", "ali"], and [-1] picks "ali". The account id is a separate key in the dict, not the last part of the ARN.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''limit = 5.0
threshold = 80
actual = 4.10
alert = actual > limit * threshold / 100
print(alert)''',
      options: ['False', 'True', '4.0', '80'],
      correctAnswerIndex: 1,
      hint: 'Work out 80% of 5.0 first.',
      explanation: '80% of 5.0 is 4.0, and 4.10 is greater than 4.0, so alert is True and the budget email would fire. False would be correct only if the spend were 4.0 or less.',
    ),
  ],
);

const TopicModel _p9t3 = TopicModel(
  id: 'p9_t3',
  title: 'S3 - File Storage',
  estimatedMinutes: 20,
  content: '''Amazon S3 (Simple Storage Service) stores files — called objects — inside containers called buckets. It is practically unlimited, very durable, and cheap, which is why it holds datasets, model files, user uploads, backups and static websites.

Key ideas:
• Bucket — a top-level container; its name must be globally unique and lowercase (e.g. ali-pypath-data-2025)
• Object key — the full "path" of a file, e.g. datasets/titanic.csv. Folders are just prefixes in the key
• Block Public Access — ON by default for new buckets; keep it on unless you really need public files
• Pre-signed URL — a temporary link that lets someone download (or upload) one private object
• Storage classes — Standard for hot data, cheaper classes (Standard-IA, Glacier) for rarely used data

With Python you use boto3: upload_file, download_file, list_objects_v2 and generate_presigned_url. Bilkul simple hai: think "put file, get file, list files".''',
  analogy: 'S3 is like a huge cloud locker building. A bucket is your locker, the object key is the label on each box inside, and a pre-signed URL is a guest pass that opens one box for a limited time.',
  whyImportant: 'AI apps constantly move files: training data, embeddings, PDFs for RAG, generated images and model weights. S3 is the standard place to keep them, and many other AWS services (Lambda, SageMaker, Athena) read directly from S3.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Create a bucket, upload a file, list objects and download it back with boto3.',
      code: r'''# pip install boto3  (aws configure pehle kar lein)
import boto3  # AWS SDK for Python

s3 = boto3.client("s3", region_name="us-east-1")  # S3 client banao
bucket = "ali-pypath-demo-2025"  # naam globally unique aur lowercase ho

# Bucket banao (us-east-1 mein LocationConstraint nahi chahiye)
s3.create_bucket(Bucket=bucket)

# Local file banao taake upload kar sakein
with open("notes.txt", "w") as f:  # file likhne ke liye kholo
    f.write("Hello from PyPath!")  # kuch text likho

# Upload: local file -> bucket/key
s3.upload_file("notes.txt", bucket, "docs/notes.txt")

# Bucket ki files list karo (prefix = "folder")
resp = s3.list_objects_v2(Bucket=bucket, Prefix="docs/")
for obj in resp.get("Contents", []):  # khali ho to Contents key nahi hoti
    print(obj["Key"], obj["Size"])    # docs/notes.txt 18

# Download: bucket/key -> local file
s3.download_file(bucket, "docs/notes.txt", "notes_copy.txt")''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Sharing a private report',
      description: 'Upload a generated report and share it with a client via a link that expires in 1 hour.',
      code: r'''import boto3  # AWS SDK

s3 = boto3.client("s3")  # region/credentials config se aayenge
bucket = "ali-pypath-demo-2025"  # aapka private bucket
key = "reports/sales-oct.csv"    # file ka path bucket ke andar

# Chhota CSV report banao
with open("sales.csv", "w") as f:  # local file kholo
    f.write("city,sales\nLahore,120\nKarachi,150\n")  # CSV data

# Upload karo aur content type batao (browser sahi dikhaye)
s3.upload_file("sales.csv", bucket, key, ExtraArgs={"ContentType": "text/csv"})

# Bucket private hi rahe - sirf 1 ghante ka temporary link banao
url = s3.generate_presigned_url(
    "get_object",  # download ki permission
    Params={"Bucket": bucket, "Key": key},  # kaunsi file
    ExpiresIn=3600,  # 3600 seconds = 1 hour
)  # function call khatam
print("Share this link (valid 1 hour):", url)  # client ko bhejo''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Making the whole bucket public to share one file',
      wrongCode:
          r'''# Turned off Block Public Access + public-read bucket policy
# Now EVERY file in the bucket is visible to the internet''',
      correctCode:
          r'''# Keep the bucket private and share one object temporarily
url = s3.generate_presigned_url(
    "get_object",
    Params={"Bucket": bucket, "Key": key},
    ExpiresIn=3600,
)''',
      explanation: 'Public buckets are a top cause of data leaks. A pre-signed URL gives time-limited access to a single object while everything else stays private.',
    ),
    CommonMistake(
      title: 'Invalid bucket names',
      wrongCode: r'''s3.create_bucket(Bucket="My_Data")   # InvalidBucketName
s3.create_bucket(Bucket="test")      # BucketAlreadyExists (taken by someone)''',
      correctCode: r'''s3.create_bucket(Bucket="ali-pypath-data-2025")   # lowercase, hyphens, unique''',
      explanation: 'Bucket names must be 3-63 characters of lowercase letters, numbers, dots and hyphens, and unique across ALL AWS accounts worldwide. Add your name/project/date to make them unique.',
    ),
    CommonMistake(
      title: 'Reading Contents from an empty listing',
      wrongCode: r'''resp = s3.list_objects_v2(Bucket=bucket)
for obj in resp["Contents"]:   # KeyError when bucket is empty
    print(obj["Key"])''',
      correctCode: r'''resp = s3.list_objects_v2(Bucket=bucket)
for obj in resp.get("Contents", []):   # safe when empty
    print(obj["Key"])''',
      explanation: 'When no objects match, the response simply has no "Contents" key. Use .get("Contents", []) — and remember list_objects_v2 returns at most 1,000 keys per call (use a paginator for more).',
    ),
  ],
  summary: [
    'S3 stores objects (files) in globally unique buckets.',
    'Object keys like docs/notes.txt act as folder paths.',
    'boto3: upload_file, download_file, list_objects_v2, generate_presigned_url.',
    'Keep Block Public Access on; share with pre-signed URLs.',
  ],
  quiz: [
    QuizModel(
      question: 'In S3, what is an object key?',
      options: [
        'The password used to open the bucket',
        'The full name/path of a file inside a bucket, like docs/notes.txt',
        'The AWS access key ID',
        'The region where the bucket lives',
      ],
      correctAnswerIndex: 1,
      hint: 'It identifies one file inside the bucket.',
      explanation: 'The key is the unique name of an object within a bucket, and slashes in it look like folders. It has nothing to do with access keys, which are credentials.',
    ),
    QuizModel(
      question: 'What is the safest way to let a client download ONE private file for an hour?',
      options: [
        'Make the bucket public',
        'Email them your AWS access keys',
        'Generate a pre-signed URL with ExpiresIn=3600',
        'Turn off Block Public Access for the account',
      ],
      correctAnswerIndex: 2,
      hint: 'You want temporary access to a single object.',
      explanation: 'A pre-signed URL grants time-limited access to one object without changing bucket permissions. Making the bucket public exposes every file, not just the report.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''response = {
    "KeyCount": 3,
    "Contents": [
        {"Key": "data/a.csv", "Size": 100},
        {"Key": "data/b.csv", "Size": 250},
        {"Key": "img/c.png", "Size": 50},
    ],
}
total = sum(o["Size"] for o in response["Contents"] if o["Key"].startswith("data/"))
print(total)''',
      options: ['400', '3', '350', '100'],
      correctAnswerIndex: 2,
      hint: 'Only add the sizes of keys that start with "data/".',
      explanation: 'Only data/a.csv (100) and data/b.csv (250) match the prefix, so the total is 350. 400 would include img/c.png, which the startswith filter excludes.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''response = {"KeyCount": 0, "Name": "my-empty-bucket"}
files = response.get("Contents", [])
print(len(files))''',
      options: ['KeyError', 'None', '1', '0'],
      correctAnswerIndex: 3,
      hint: '.get() returns the default when the key is missing.',
      explanation: 'The response has no "Contents" key, so .get returns the default empty list and len is 0. A KeyError would only happen with response["Contents"].',
    ),
  ],
);

const TopicModel _p9t4 = TopicModel(
  id: 'p9_t4',
  title: 'EC2 - Virtual Server',
  estimatedMinutes: 25,
  content: '''Amazon EC2 (Elastic Compute Cloud) gives you virtual machines, called instances, that you can start in a minute and control like your own Linux or Windows computer.

When you launch an instance you choose:
• AMI — the operating system image (e.g. Amazon Linux 2023 or Ubuntu)
• Instance type — CPU and RAM size (e.g. t3.micro is small and cheap; GPU types like g5 cost much more)
• Key pair — a .pem file used to log in with SSH (download it once and keep it safe)
• Security group — a firewall: allow SSH (port 22) only from your IP, and HTTP/HTTPS (80/443) if you host a website
• Storage — an EBS disk attached to the instance

Instance states matter for cost:
• Running — you pay for compute time
• Stopped — no compute charge, but the EBS disk (and any extra public IPv4 address) still cost a little
• Terminated — deleted forever, including the default root disk

Yaad rakho: stop instances when you are not using them and terminate what you no longer need.''',
  analogy: 'EC2 is like renting a fully furnished flat by the hour. You get the keys (key pair), you decide who can ring the doorbell (security group), and the meter runs until you check out (stop or terminate).',
  whyImportant: 'EC2 is the most flexible way to run anything on AWS — an API, a background worker, a Jupyter server or a GPU training job. Understanding instance types, security groups and stop/terminate saves you from both security holes and surprise bills.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Connect to a new Amazon Linux instance with SSH and set it up (run in a terminal).',
      code: r'''# Key file ki permission private karo (warna SSH mana kar dega)
chmod 400 my-key.pem

# SSH se connect karo - Amazon Linux ka user "ec2-user" hota hai (Ubuntu: "ubuntu")
ssh -i my-key.pem ec2-user@3.110.25.40

# --- ab aap server ke andar ho ---
# System update karo
sudo dnf update -y
# Python aur pip install karo
sudo dnf install -y python3 python3-pip
# Python version check karo
python3 --version

# Server se bahar niklo
exit''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Nightly cost saver script',
      description: 'Stop every running instance tagged Env=dev, e.g. run it every evening so dev servers do not run all night.',
      code: r'''# pip install boto3
import boto3  # AWS SDK

ec2 = boto3.client("ec2", region_name="ap-south-1")  # Mumbai region

# Sirf running instances jinka tag Env=dev ho
resp = ec2.describe_instances(Filters=[
    {"Name": "tag:Env", "Values": ["dev"]},  # dev tag wale
    {"Name": "instance-state-name", "Values": ["running"]},  # jo chal rahe hain
])  # filter list khatam

# Response nested hota hai: Reservations -> Instances
ids = [i["InstanceId"] for r in resp["Reservations"] for i in r["Instances"]]

# Agar koi mila to stop karo (terminate NAHI - data safe rahe)
if ids:
    ec2.stop_instances(InstanceIds=ids)  # compute ka bill band
    print("Stopped:", ids)               # kaun se band hue
else:  # koi dev instance nahi chal raha
    print("Nothing running - no cost leak today")  # sab theek''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Opening SSH to the whole internet',
      wrongCode: r'''# Security group inbound rule
# Type: SSH  Port: 22  Source: 0.0.0.0/0   (anyone, anywhere)''',
      correctCode: r'''# Security group inbound rule
# Type: SSH  Port: 22  Source: My IP (e.g. 39.45.10.22/32)
# Even better: use EC2 Instance Connect or Session Manager''',
      explanation: 'Port 22 open to 0.0.0.0/0 gets brute-force attempts within minutes. Limit SSH to your own IP, and only open 80/443 publicly for web traffic.',
    ),
    CommonMistake(
      title: 'Terminating when you meant to stop',
      wrongCode: r'''ec2.terminate_instances(InstanceIds=["i-0abc123"])
# Instance and its root disk are gone forever''',
      correctCode: r'''ec2.stop_instances(InstanceIds=["i-0abc123"])
# Paused: no compute charge, disk and data are kept''',
      explanation: 'Stop is like switching a computer off; terminate is like throwing it away. Use stop for breaks and terminate only when you are sure, after backing up anything important.',
    ),
    CommonMistake(
      title: 'Losing or exposing the key pair',
      wrongCode: r'''git add my-key.pem       # private key pushed to GitHub
chmod 777 my-key.pem     # SSH refuses: "UNPROTECTED PRIVATE KEY FILE"''',
      correctCode: r'''echo "*.pem" >> .gitignore   # never commit keys
chmod 400 my-key.pem         # owner read-only''',
      explanation: 'The .pem file is the only key to your server and AWS lets you download it once. Keep it private (chmod 400), back it up safely, and never commit it.',
    ),
  ],
  summary: [
    'EC2 instances are virtual servers: pick an AMI, type, key pair and security group.',
    'Allow SSH only from your IP; open 80/443 for websites.',
    'Running costs compute; stopped still pays for disk; terminated is deleted.',
    'Automate stopping dev instances to avoid surprise bills.',
  ],
  quiz: [
    QuizModel(
      question: 'What does a security group do for an EC2 instance?',
      options: [
        'It acts as a firewall controlling which traffic can reach the instance',
        'It stores backups of the instance',
        'It groups instances to share one bill',
        'It encrypts your .pem key',
      ],
      correctAnswerIndex: 0,
      hint: 'Think of ports and allowed IP addresses.',
      explanation: 'A security group is a virtual firewall with rules for ports and source IPs (e.g. port 22 from your IP). Backups are handled by EBS snapshots, not security groups.',
    ),
    QuizModel(
      question: 'You will not use your instance for a week but want to keep its data. What should you do?',
      options: [
        'Terminate it',
        'Leave it running',
        'Delete the security group',
        'Stop it',
      ],
      correctAnswerIndex: 3,
      hint: 'You want to pause billing for compute, not delete the disk.',
      explanation: 'Stopping ends compute charges while keeping the EBS disk (which still costs a little). Terminating would delete the instance and its root disk permanently.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''response = {"Reservations": [
    {"Instances": [
        {"InstanceId": "i-01", "State": {"Name": "running"}},
        {"InstanceId": "i-02", "State": {"Name": "stopped"}},
    ]},
    {"Instances": [
        {"InstanceId": "i-03", "State": {"Name": "running"}},
    ]},
]}
running = [i["InstanceId"] for r in response["Reservations"]
           for i in r["Instances"] if i["State"]["Name"] == "running"]
print(running)''',
      options: [
        "['i-01']",
        "['i-01', 'i-03']",
        "['i-01', 'i-02', 'i-03']",
        "['i-03']",
      ],
      correctAnswerIndex: 1,
      hint: 'Loop through BOTH reservations and keep only running instances.',
      explanation: 'The comprehension visits all instances in all reservations and keeps i-01 and i-03, which are running. Only checking the first reservation would give just [\'i-01\'].',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''rate = 0.0104          # USD per hour
hours_on = 8 * 22      # 8 hours a day, 22 working days
print(round(rate * hours_on, 2))''',
      options: ['7.49', '0.08', '1.83', '18.30'],
      correctAnswerIndex: 2,
      hint: '8 x 22 = 176 hours.',
      explanation: '0.0104 x 176 = 1.8304, which rounds to 1.83 USD — far cheaper than 7.49 USD for running 24/7 for 30 days (720 hours). This is why stopping dev servers after work saves money.',
    ),
  ],
);

const TopicModel _p9t5 = TopicModel(
  id: 'p9_t5',
  title: 'Lambda - Serverless',
  estimatedMinutes: 25,
  content: '''AWS Lambda runs your code without you managing any server. You upload a function, connect a trigger, and AWS runs it only when an event happens — then you pay per request and per millisecond of run time.

A Python Lambda is just a handler function:
• def lambda_handler(event, context): — event is a dict with the trigger data, context has runtime info
• It returns a value; for HTTP calls (Function URL or API Gateway) return a dict with statusCode and body

Common triggers:
• HTTP request (Lambda Function URL or API Gateway) — build small APIs
• S3 upload — e.g. make a thumbnail when an image is uploaded
• Schedule (EventBridge) — run a job every hour
• Queue messages (SQS)

Limits to remember: max 15 minutes per run, memory up to 10 GB, and a "cold start" delay when a new copy starts. Secrets go in environment variables or AWS Secrets Manager, not in code. The always-free allowance includes 1 million requests per month.

Samjho aise: perfect for small, event-driven tasks; for long-running servers or heavy GPU work, use EC2 or containers.''',
  analogy: 'Lambda is like ordering a ride from Careem instead of owning a car: the car appears only when you need a trip, you pay per trip, and someone else handles fuel and maintenance.',
  whyImportant: 'Many AI features are short tasks: summarise an uploaded PDF, call an LLM API, resize an image, send a daily report. Lambda runs these cheaply with zero server maintenance and scales automatically from 0 to thousands of requests.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A minimal HTTP-style handler you can paste into the Lambda console — and test locally too.',
      code: r'''# lambda_function.py - Lambda console mein yahi file naam default hai
import json  # response body JSON string honi chahiye

# Handler: AWS har request par isay call karta hai
def lambda_handler(event, context):
    # Query string se name lo, na ho to "Guest"
    params = event.get("queryStringParameters") or {}
    name = params.get("name", "Guest")  # default naam
    # HTTP response: status code + JSON body
    return {
        "statusCode": 200,  # 200 = OK
        "headers": {"Content-Type": "application/json"},  # JSON bhej rahe hain
        "body": json.dumps({"message": f"Assalam o Alaikum, {name}!"}),  # data
    }  # response dict khatam

# Local test - fake event bana kar function chalao (AWS par yeh line ignore hoti hai)
if __name__ == "__main__":
    print(lambda_handler({"queryStringParameters": {"name": "Ali"}}, None))  # test call''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Process every uploaded CSV',
      description: 'Triggered by an S3 upload: read the new CSV and count its rows, e.g. to validate incoming data.',
      code: r'''import csv     # CSV parse karne ke liye
import io      # bytes ko text stream banane ke liye
import boto3   # Lambda runtime mein boto3 pehle se hota hai

s3 = boto3.client("s3")  # handler ke bahar banao - warm starts par reuse hota hai

# S3 "ObjectCreated" event par yeh handler chalega
def lambda_handler(event, context):
    results = []  # har file ka result yahan
    for record in event["Records"]:  # ek event mein kai files ho sakti hain
        bucket = record["s3"]["bucket"]["name"]  # kaunsa bucket
        key = record["s3"]["object"]["key"]      # kaunsi file
        obj = s3.get_object(Bucket=bucket, Key=key)  # file download (memory mein)
        text = obj["Body"].read().decode("utf-8")    # bytes -> text
        rows = list(csv.DictReader(io.StringIO(text)))  # CSV rows parse karo
        print(f"{key}: {len(rows)} rows")  # CloudWatch Logs mein dikhega
        results.append({"key": key, "rows": len(rows)})  # result save karo
    return {"processed": results}  # summary return karo''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Returning a dict as the body',
      wrongCode: r'''def lambda_handler(event, context):
    return {"statusCode": 200, "body": {"msg": "hi"}}   # body must be a string''',
      correctCode: r'''import json

def lambda_handler(event, context):
    return {"statusCode": 200, "body": json.dumps({"msg": "hi"})}''',
      explanation: 'For HTTP integrations the body is sent as text, so convert Python dicts with json.dumps. A raw dict can cause errors or unexpected responses.',
    ),
    CommonMistake(
      title: 'Writing an S3-triggered function that writes back to the same bucket/prefix',
      wrongCode: r'''# Trigger: any upload to my-bucket
# Function: processes file, then uploads result to my-bucket
# -> new upload triggers the function again -> infinite loop + big bill''',
      correctCode: r'''# Trigger only on prefix "uploads/"
# Write results to prefix "processed/" (or another bucket)
s3.put_object(Bucket=bucket, Key="processed/" + name, Body=data)''',
      explanation: 'If the output lands where the trigger listens, each run triggers another run. Use separate prefixes or buckets, and set a budget alert in case something loops.',
    ),
    CommonMistake(
      title: 'Hard-coding API keys in the function',
      wrongCode: r'''OPENAI_API_KEY = "sk-proj-abc123..."   # visible to anyone with console/code access''',
      correctCode: r'''import os
# Set it in Lambda > Configuration > Environment variables
# (or better, AWS Secrets Manager)
OPENAI_API_KEY = os.environ["OPENAI_API_KEY"]''',
      explanation: 'Keys in code end up in Git and deployment zips. Read secrets from environment variables or Secrets Manager so they can be rotated without changing code.',
    ),
  ],
  summary: [
    'Lambda runs a handler(event, context) only when triggered; you pay per use.',
    'Triggers include HTTP, S3 uploads, schedules and queues.',
    'For HTTP, return statusCode and a JSON string body.',
    'Max 15 minutes per run; keep secrets in env vars or Secrets Manager.',
  ],
  quiz: [
    QuizModel(
      question: 'Which task is the WORST fit for AWS Lambda?',
      options: [
        'Resizing an image whenever it is uploaded to S3',
        'Training a large model on a GPU for 6 hours',
        'Sending a daily summary email at 9 AM',
        'A small API endpoint that returns JSON',
      ],
      correctAnswerIndex: 1,
      hint: 'Remember the maximum run time and hardware.',
      explanation: 'Lambda runs at most 15 minutes and has no GPUs, so long GPU training belongs on EC2 or a training service. The other tasks are short and event-driven, which is exactly what Lambda is for.',
    ),
    QuizModel(
      question: 'In def lambda_handler(event, context), what is event?',
      options: [
        'The AWS account password',
        'A log file written by Lambda',
        'The data about what triggered the function, as a Python dict',
        'The return value of the function',
      ],
      correctAnswerIndex: 2,
      hint: 'It describes the trigger — an HTTP request, an S3 upload, etc.',
      explanation: 'event carries the trigger details, such as query parameters or the S3 bucket and key. Logs go to CloudWatch, and the return value is what you send back, not the input.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import json

def lambda_handler(event, context):
    name = event.get("name", "Guest")
    return {"statusCode": 200, "body": json.dumps({"msg": f"Hello {name}"})}

print(lambda_handler({}, None)["body"])''',
      options: [
        '{"msg": "Hello Guest"}',
        "{'msg': 'Hello Guest'}",
        '{"msg": "Hello None"}',
        'KeyError',
      ],
      correctAnswerIndex: 0,
      hint: 'The event is empty, so .get falls back to the default. json.dumps uses double quotes.',
      explanation: 'With an empty event, name becomes "Guest", and json.dumps produces a JSON string with double quotes: {"msg": "Hello Guest"}. The single-quoted version is how Python prints a dict, not a JSON string.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''event = {"Records": [{"s3": {
    "bucket": {"name": "my-bucket"},
    "object": {"key": "photos/cat.jpg"},
}}]}
rec = event["Records"][0]["s3"]
print(rec["bucket"]["name"] + "/" + rec["object"]["key"])''',
      options: [
        'my-bucket',
        'photos/cat.jpg',
        'my-bucket/photos/cat.jpg',
        'KeyError: Records',
      ],
      correctAnswerIndex: 2,
      hint: 'Follow the nested keys step by step, then join with "/".',
      explanation: 'rec points to the s3 part of the first record; joining the bucket name, "/" and the key gives my-bucket/photos/cat.jpg. Printing only one of the parts would miss the concatenation.',
    ),
  ],
);

const TopicModel _p9t6 = TopicModel(
  id: 'p9_t6',
  title: 'Docker Basics',
  estimatedMinutes: 30,
  content: '''Docker packages your app together with its Python version, libraries and settings into a container, so it runs the same on your laptop, a teammate's PC and a cloud server. No more "it works on my machine".

Three words to know:
• Dockerfile — a recipe of steps (FROM, WORKDIR, COPY, RUN, CMD) to build an image
• Image — the built, read-only package (like a snapshot)
• Container — a running instance of an image; you can run many containers from one image

Everyday commands:
• docker build -t myapp . — build an image from the Dockerfile in this folder
• docker run -p 8000:8000 myapp — start a container and map host port 8000 to container port 8000
• docker ps / docker logs <id> / docker stop <id> — list, read logs, stop
• docker compose up — start several containers (e.g. API + database) defined in compose.yaml

Yaad rakho: each Dockerfile instruction is a cached layer. Copy requirements.txt and install packages BEFORE copying your code, so code changes do not re-install everything.''',
  analogy: 'A Docker image is like a lunch box packed at home: the food (code), spoon (Python) and sauce (libraries) all travel together, so lunch is the same whether you eat at the office, university or a park.',
  whyImportant: 'Docker is the standard way to ship backend and AI apps: AWS ECS, EC2, Lambda containers, Kubernetes and most cloud platforms run Docker images. It also makes your portfolio projects easy for others to run with one command.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A Dockerfile for a small FastAPI app (main.py with an app object, plus requirements.txt).',
      code: r'''# Dockerfile - official slim Python image se shuru karo
FROM python:3.12-slim

# Container ke andar kaam karne ka folder
WORKDIR /app

# Pehle sirf requirements copy karo (layer cache ka faida)
COPY requirements.txt .
# Libraries install karo, pip cache save na karo (image chhoti rahe)
RUN pip install --no-cache-dir -r requirements.txt

# Ab baaki code copy karo
COPY . .

# Batao ke app port 8000 use karti hai (documentation)
EXPOSE 8000

# Container start hone par yeh command chalegi (0.0.0.0 = bahar se accessible)
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

# Build:  docker build -t pypath-api .
# Run:    docker run -p 8000:8000 pypath-api
# Open:   http://localhost:8000/docs''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — API + Postgres with docker compose',
      description: 'compose.yaml that starts your API and a database together with one command.',
      code: r'''# compose.yaml - "docker compose up --build" se dono services start hongi
services:
  # Pehli service: hamari FastAPI app
  api:
    build: .                # isi folder ke Dockerfile se image banao
    ports:                  # port mapping list
      - "8000:8000"         # laptop:container port mapping
    env_file:               # env file list
      - .env                # secrets yahan se (.env ko git mein na daalo)
    environment:            # environment variables
      # "db" service ka naam hi hostname ban jata hai
      DATABASE_URL: postgresql://app:app_pass@db:5432/appdb
    depends_on:             # start order
      - db                  # pehle database start ho

  # Doosri service: PostgreSQL database
  db:
    image: postgres:16      # official Postgres image
    environment:            # environment variables
      POSTGRES_USER: app          # database user
      POSTGRES_PASSWORD: app_pass # sirf local practice ke liye
      POSTGRES_DB: appdb          # database ka naam
    volumes:                # storage mount
      - pgdata:/var/lib/postgresql/data   # data container band hone par bhi rahe

# Named volume - database files yahan save hoti hain
volumes:
  pgdata:                   # Docker khud manage karega''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Copying code before installing requirements',
      wrongCode: r'''FROM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt   # re-runs on EVERY code change''',
      correctCode: r'''FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt   # cached
COPY . .''',
      explanation: 'Docker reuses cached layers until a copied file changes. Copying only requirements.txt first means editing main.py does not trigger a slow re-install of every package.',
    ),
    CommonMistake(
      title: 'Server listening on 127.0.0.1 inside the container',
      wrongCode: r'''CMD ["uvicorn", "main:app", "--host", "127.0.0.1"]
# docker run -p 8000:8000 ... -> browser: connection refused''',
      correctCode: r'''CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]''',
      explanation: 'Inside a container, 127.0.0.1 means "only this container". Bind to 0.0.0.0 so traffic forwarded from the host port can reach your app.',
    ),
    CommonMistake(
      title: 'Baking secrets and junk into the image',
      wrongCode: r'''COPY . .   # copies .env, .git, venv/ and __pycache__ into the image''',
      correctCode: r'''# .dockerignore
.env
.git
venv/
__pycache__/''',
      explanation: 'Anything copied into an image can be extracted by whoever has the image. A .dockerignore keeps secrets and large folders out; pass secrets at run time with --env-file or env_file instead.',
    ),
  ],
  summary: [
    'Dockerfile = recipe, image = built package, container = running copy.',
    'docker build -t name . then docker run -p host:container name.',
    'Install requirements before copying code for fast cached builds.',
    'Bind servers to 0.0.0.0 and keep secrets out with .dockerignore.',
    'docker compose runs multi-container apps (API + database) together.',
  ],
  quiz: [
    QuizModel(
      question:
          'What is the difference between a Docker image and a container?',
      options: [
        'An image is a running app; a container is the recipe',
        'They are the same thing',
        'An image is the built package; a container is a running instance of it',
        'A container is only used on Windows',
      ],
      correctAnswerIndex: 2,
      hint: 'Think "class vs object" or "recipe result vs serving".',
      explanation: 'An image is a read-only package built from a Dockerfile, and a container is a running instance created from it. The recipe itself is the Dockerfile, not the container.',
    ),
    QuizModel(
      question: 'Why copy requirements.txt and run pip install BEFORE COPY . . in a Dockerfile?',
      options: [
        'So Docker can cache the installed packages and rebuild faster after code changes',
        'Because Docker cannot copy more than one file at a time',
        'Because pip only works in the first line',
        'To make the image public',
      ],
      correctAnswerIndex: 0,
      hint: 'Each instruction creates a cached layer.',
      explanation: 'Layers are rebuilt only when their inputs change, so the slow pip install layer is reused as long as requirements.txt is unchanged. Docker can copy many files at once, so that option is false.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'An image was built from this Dockerfile and tagged myimg. What happens when you run: docker run myimg python --version',
      code: r'''FROM python:3.12-slim
WORKDIR /app
COPY app.py .
CMD ["python", "app.py"]''',
      options: [
        'It runs app.py',
        'It runs app.py and then prints the Python version',
        'It fails: CMD cannot be overridden',
        'It prints the Python version (e.g. Python 3.12.x) instead of running app.py',
      ],
      correctAnswerIndex: 3,
      hint: 'Arguments after the image name replace CMD.',
      explanation: 'Anything you type after the image name replaces the default CMD, so the container runs python --version and prints the version. app.py would run only if no command were given.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'You start a container with this command. Which URL opens the API in your laptop browser?',
      code: r'''docker run -p 8080:8000 pypath-api
# inside the container uvicorn listens on 0.0.0.0:8000''',
      options: [
        'http://localhost:8000',
        'http://localhost:8080',
        'http://localhost:80',
        'http://0.0.0.0:8888',
      ],
      correctAnswerIndex: 1,
      hint: 'The format is -p HOST_PORT:CONTAINER_PORT.',
      explanation: 'The left number (8080) is the port on your laptop and the right (8000) is inside the container, so you browse to localhost:8080. Port 8000 on the host is not mapped, so the tempting first option fails.',
    ),
  ],
);

const TopicModel _p9t7 = TopicModel(
  id: 'p9_t7',
  title: 'Deploying Python App',
  estimatedMinutes: 30,
  content: '''Deploying means putting your app on a server so real users can reach it through a public URL. A simple and very common path for a Python API (FastAPI/Flask) is:
1. Make the app production-ready: a /health endpoint, settings read from environment variables, pinned requirements.txt
2. Containerise it with a Dockerfile and test it locally
3. Launch an EC2 instance, open port 80 (and 443) in its security group, install Docker
4. Copy the code (git clone), build the image, and run it with --restart unless-stopped and --env-file .env
5. Check /health, read the logs, and later add a domain name and HTTPS (e.g. Nginx/Caddy or a load balancer)

Other AWS options as you grow: ECS Fargate (run containers without managing servers), Lambda (small APIs via a Function URL) and Elastic Beanstalk (PaaS). Simple PaaS platforms like Render or Railway are also great for first projects.

Yaad rakho: secrets (API keys, DB passwords) live in environment variables on the server — never inside the image or the Git repo. On AWS, give the instance an IAM role instead of copying access keys onto it.''',
  analogy: 'Running your app locally is like cooking for your family. Deploying is opening a small restaurant: a fixed address (URL), doors that stay open (restart policy), a health inspector (/health checks) and a locked cash drawer (secrets in env vars).',
  whyImportant: 'An AI project that only runs on your laptop cannot be used by clients or shown to employers. Being able to take a Python app from code to a live URL — safely and cheaply — is one of the most valuable practical skills for an AI engineer.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A production-ready FastAPI app (main.py): health check and settings from environment variables.',
      code: r'''# pip install fastapi uvicorn
import os                    # environment variables parhne ke liye
from fastapi import FastAPI  # web framework

app = FastAPI(title="PyPath API")  # app object (Dockerfile mein main:app)

# Settings env vars se - code mein hard-code nahi
APP_ENV = os.getenv("APP_ENV", "development")  # default: development
MODEL_NAME = os.getenv("MODEL_NAME", "gpt-4o-mini")  # konsa model use ho

# Health check - load balancer / monitoring isay call karte hain
@app.get("/health")
def health():  # GET /health par chalta hai
    return {"status": "ok", "env": APP_ENV}  # chhota sa JSON

# Asal feature - abhi ke liye simple word count
@app.get("/analyze")
def analyze(text: str):  # ?text=... query parameter
    words = text.split()  # text ko words mein todo
    return {"words": len(words), "model": MODEL_NAME}  # result bhejo

# Local run: uvicorn main:app --reload
# Docker/EC2 par: uvicorn main:app --host 0.0.0.0 --port 8000''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Deploy to EC2 with Docker',
      description: 'Commands to run on a fresh Amazon Linux 2023 instance (security group allows port 80) to put the API live.',
      code: r'''# Docker aur git install karo
sudo dnf install -y docker git
# Docker service abhi start karo aur reboot par bhi auto-start ho
sudo systemctl enable --now docker

# Apna code GitHub se lao (apna username lagao)
git clone https://github.com/your-username/pypath-api.git
# Project folder mein jao
cd pypath-api

# Secrets wali .env file SIRF server par banao (git mein nahi)
echo "APP_ENV=production" > .env
# Doosri line add karo (apni asal key lagao)
echo "OPENAI_API_KEY=paste-your-key-here" >> .env

# Image build karo
sudo docker build -t pypath-api .
# Background (-d) mein chalao, crash/reboot par restart, port 80 -> 8000
sudo docker run -d --name api --restart unless-stopped --env-file .env -p 80:8000 pypath-api

# Check karo ke app zinda hai
curl http://localhost/health
# Logs live dekho (Ctrl+C se bahar)
sudo docker logs -f api''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Running the dev server in production',
      wrongCode:
          r'''uvicorn main:app --reload   # auto-reload is for development only
# and run in an SSH session -> app dies when you log out''',
      correctCode:
          r'''sudo docker run -d --restart unless-stopped -p 80:8000 pypath-api
# CMD uses: uvicorn main:app --host 0.0.0.0 --port 8000''',
      explanation: '--reload watches files and wastes resources, and a process tied to your SSH session stops when you disconnect. Run it detached in a container with a restart policy (or a process manager like systemd).',
    ),
    CommonMistake(
      title: 'Forgetting to open the port in the security group',
      wrongCode: r'''# App runs fine: curl http://localhost/health  -> ok
# But http://<public-ip>/health from your laptop just times out''',
      correctCode: r'''# EC2 > Security Groups > Inbound rules > Add rule
# Type: HTTP  Port: 80  Source: 0.0.0.0/0
# (keep SSH port 22 limited to your own IP)''',
      explanation: 'The security group blocks all inbound traffic by default. If the app works inside the server but not from outside, check the inbound rules for the port you mapped.',
    ),
    CommonMistake(
      title: 'Copying AWS access keys onto the server',
      wrongCode: r'''# On the EC2 instance:
aws configure   # pasting your personal access keys''',
      correctCode: r'''# Create an IAM role (e.g. read one S3 bucket only)
# Attach it: EC2 > Instance > Actions > Security > Modify IAM role
# boto3 on the instance now gets temporary credentials automatically''',
      explanation: 'Long-lived keys on a server can be stolen if the server is compromised. An IAM role gives short-lived, automatically rotated credentials with only the permissions the app needs.',
    ),
  ],
  summary: [
    'Prepare the app: /health endpoint, env-var settings, pinned requirements.',
    'Containerise with Docker, then run on EC2 with --restart unless-stopped.',
    'Open port 80/443 in the security group; keep SSH restricted.',
    'Secrets in env vars, AWS access via IAM roles — never in code or images.',
  ],
  quiz: [
    QuizModel(
      question: 'Why add a /health endpoint to a deployed API?',
      options: [
        'So monitoring tools and load balancers can quickly check the app is running',
        'To show the source code to users',
        'Because FastAPI will not start without it',
        'To store the API keys',
      ],
      correctAnswerIndex: 0,
      hint: 'Who needs to know if the app is alive?',
      explanation: 'A health endpoint gives a quick "I am alive" response for load balancers, uptime monitors and deploy scripts. FastAPI starts fine without it; it is a best practice, not a requirement.',
    ),
    QuizModel(
      question: 'What is the safest way to let your app on EC2 read from S3?',
      options: [
        'Hard-code your access keys in main.py',
        'Put the keys in the Dockerfile with ENV',
        'Make the S3 bucket public',
        'Attach an IAM role with only the needed S3 permissions to the instance',
      ],
      correctAnswerIndex: 3,
      hint: 'AWS can hand out temporary credentials automatically.',
      explanation: 'An IAM role supplies short-lived credentials limited to the permissions you choose, and boto3 picks them up automatically. Keys in code or a Dockerfile can leak through Git or the image.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''import os
os.environ.pop("APP_ENV", None)
env = os.getenv("APP_ENV", "development")
debug = env != "production"
print(env, debug)''',
      options: [
        'production False',
        'None True',
        'development False',
        'development True',
      ],
      correctAnswerIndex: 3,
      hint: 'The variable is removed first, so getenv uses its default.',
      explanation: 'APP_ENV is removed, so getenv returns the default "development", and since that is not "production", debug is True. None would only appear if no default were given.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'A deploy script checks the new version like this. What does it print?',
      code: r'''import json
body = '{"status": "ok", "version": "1.2.0"}'
data = json.loads(body)
healthy = data["status"] == "ok" and data["version"].startswith("1.")
print("DEPLOY OK" if healthy else "ROLLBACK")''',
      options: ['ROLLBACK', 'DEPLOY OK', 'True', 'KeyError'],
      correctAnswerIndex: 1,
      hint: 'Check both conditions: status and version prefix.',
      explanation: 'The status is "ok" and "1.2.0" starts with "1.", so healthy is True and the script prints DEPLOY OK. It prints the message string, not the Boolean True.',
    ),
  ],
);

const TopicModel _p9t8 = TopicModel(
  id: 'p9_t8',
  title: 'CI/CD with GitHub Actions',
  estimatedMinutes: 30,
  content: '''CI/CD automates the boring, error-prone steps between writing code and running it in production:
• CI (Continuous Integration) — on every push or pull request, automatically install dependencies and run tests/linting
• CD (Continuous Delivery/Deployment) — when main is updated and tests pass, automatically build and deploy

GitHub Actions is built into GitHub. You add a YAML file in .github/workflows/, and GitHub runs it on its own machines (runners). The structure:
• on — the triggers (push, pull_request, schedule with cron, workflow_dispatch for a manual button)
• jobs — groups of steps that run on a runner like ubuntu-latest
• steps — either uses (a ready-made action like actions/checkout@v4) or run (a shell command)

Secrets such as AWS role ARNs or API keys go in Settings > Secrets and variables > Actions, and are used in YAML as secrets.NAME inside double curly braces. For AWS, the modern approach is OIDC: GitHub gets temporary credentials by assuming an IAM role, so no long-lived keys are stored at all.

Yaad rakho: scheduled (cron) workflows run in UTC, and a failing CI check should block merging broken code.''',
  analogy: 'CI/CD is like a factory conveyor belt with quality checks: every new part (commit) is automatically inspected (tests), and only parts that pass get packed and shipped (deployed) — no one has to remember to do it by hand.',
  whyImportant: 'Teams ship many times a day only because CI/CD catches bugs early and makes deployment a non-event. Having a green CI badge and automated deploys in your GitHub projects shows employers you work like a professional engineer.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: '.github/workflows/ci.yml — run pytest on two Python versions for every push to main and every pull request.',
      code: r'''# .github/workflows/ci.yml - workflow ka naam GitHub UI mein dikhega
name: CI

# Kab chalay: main par push aur har pull request par
on:                       # triggers
  push:                   # push event
    branches: [main]      # sirf main branch
  pull_request:           # har PR par tests

jobs:                     # kaam (jobs) ki list
  test:                   # job ka naam
    runs-on: ubuntu-latest    # GitHub ki Linux machine
    strategy:             # kai versions par chalane ka plan
      matrix:             # har combination ka alag job
        python-version: ["3.11", "3.12"]   # dono versions par test
    steps:                # steps upar se neeche chalte hain
      - uses: actions/checkout@v4          # repo ka code download karo
      - uses: actions/setup-python@v5      # Python install karo
        with:                              # action ke inputs
          python-version: ${{ matrix.python-version }}  # matrix se version
          cache: pip                       # pip downloads cache karo (fast)
      - name: Install dependencies         # step ka naam
        run: pip install -r requirements.txt pytest   # libraries install
      - name: Run tests                    # tests chalao
        run: pytest -q                     # fail hua to PR par red cross''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Build and push a Docker image to AWS ECR',
      description: 'On every push to main, log in to AWS with OIDC (no stored keys) and push a new image tagged with the commit SHA.',
      code: r'''# .github/workflows/deploy.yml - main par push hone par image build + push
name: Deploy

on:                       # triggers
  push:                   # push event
    branches: [main]      # sirf main se deploy
  workflow_dispatch:      # Actions tab mein manual "Run workflow" button

permissions:              # GITHUB_TOKEN ki permissions
  id-token: write         # OIDC token ke liye zaroori (AWS login without keys)
  contents: read          # code parhne ki permission

jobs:                     # kaam (jobs) ki list
  deploy:                 # job ka naam
    runs-on: ubuntu-latest                       # Linux runner
    steps:                # steps upar se neeche chalte hain
      - uses: actions/checkout@v4                # code lao
      - uses: aws-actions/configure-aws-credentials@v4   # AWS login (OIDC)
        with:                              # action ke inputs
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}   # IAM role ARN secret se
          aws-region: ap-south-1                 # Mumbai region
      - id: ecr                                  # is step ka id (output ke liye)
        uses: aws-actions/amazon-ecr-login@v2    # ECR registry mein login
      - name: Build and push image               # Docker image banao aur bhejo
        env:                                     # step ke env vars
          REGISTRY: ${{ steps.ecr.outputs.registry }}   # ECR ka address
          TAG: ${{ github.sha }}                 # commit SHA = unique version
        run: |                                   # multi-line shell script
          # Image build karo
          docker build -t "$REGISTRY/pypath-api:$TAG" .
          # ECR par push karo
          docker push "$REGISTRY/pypath-api:$TAG"''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Putting secrets directly in the workflow file',
      wrongCode: r'''env:
  OPENAI_API_KEY: sk-proj-abc123...   # visible to everyone who can read the repo''',
      correctCode: r'''env:
  OPENAI_API_KEY: ${{ secrets.OPENAI_API_KEY }}   # stored in repo Settings > Secrets''',
      explanation: 'Workflow files are committed code, so anything written there is public in a public repo. Store secrets in GitHub Secrets (and prefer OIDC roles for AWS) so they are encrypted and masked in logs.',
    ),
    CommonMistake(
      title: 'Wrong folder or indentation for the workflow',
      wrongCode: r'''# File saved as: github/workflow/ci.yml   (wrong path)
jobs:
  test:
  runs-on: ubuntu-latest    # not indented under test''',
      correctCode: r'''# File saved as: .github/workflows/ci.yml
jobs:
  test:
    runs-on: ubuntu-latest''',
      explanation: 'GitHub only reads YAML files inside .github/workflows/, and YAML uses indentation to show structure. A wrong path means the workflow never runs; wrong indentation causes a syntax error.',
    ),
    CommonMistake(
      title: 'Expecting cron times to be local time',
      wrongCode: r'''on:
  schedule:
    - cron: "0 9 * * *"   # expected 9 AM Pakistan time''',
      correctCode: r'''on:
  schedule:
    - cron: "0 4 * * *"   # 04:00 UTC = 09:00 PKT (UTC+5)''',
      explanation: 'GitHub Actions schedules always use UTC. Convert from your local time zone (Pakistan is UTC+5), and note that scheduled runs can start a few minutes late during busy periods.',
    ),
  ],
  summary: [
    'CI runs tests on every push/PR; CD builds and deploys automatically.',
    'Workflows live in .github/workflows/*.yml with on, jobs and steps.',
    'Use actions/checkout@v4 and actions/setup-python@v5 for Python projects.',
    'Keep secrets in GitHub Secrets; use OIDC roles for AWS instead of keys.',
    'Cron schedules run in UTC.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main purpose of CI (Continuous Integration)?',
      options: [
        'To automatically run tests and checks on every code change',
        'To write code for you',
        'To store your passwords',
        'To replace Git branches',
      ],
      correctAnswerIndex: 0,
      hint: 'It happens on every push or pull request.',
      explanation: 'CI automatically installs and tests every change so bugs are caught before merging. Deploying to servers is the CD part, and secrets are handled by GitHub Secrets, not CI itself.',
    ),
    QuizModel(
      question: 'Why use OIDC (role-to-assume) instead of storing AWS access keys in GitHub Secrets?',
      options: [
        'OIDC makes the workflow run faster',
        'OIDC gives short-lived credentials, so there are no long-lived keys to leak or rotate',
        'GitHub Secrets cannot store AWS keys',
        'OIDC is required to run pytest',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about how long the credentials live.',
      explanation: 'With OIDC, GitHub exchanges a signed token for temporary AWS credentials for each run, so nothing permanent can leak. Secrets can technically hold keys, but long-lived keys are riskier.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'When does this workflow run?',
      code: r'''on:
  schedule:
    - cron: "30 2 * * 1"''',
      options: [
        'Every day at 02:30 UTC',
        'On the 1st of every month at 02:30 UTC',
        'Every Monday at 02:30 UTC',
        'Every Monday at 30:02',
      ],
      correctAnswerIndex: 2,
      hint: 'Cron fields: minute hour day-of-month month day-of-week.',
      explanation: 'Minute 30, hour 2, any day of month, any month, day-of-week 1 (Monday) means every Monday at 02:30 UTC. The 1st of the month would need the 1 in the third field, not the fifth.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'How many jobs does this matrix create?',
      code: r'''jobs:
  test:
    strategy:
      matrix:
        os: [ubuntu-latest, windows-latest]
        python-version: ["3.11", "3.12", "3.13"]
    runs-on: ${{ matrix.os }}''',
      options: ['2', '5', '3', '6'],
      correctAnswerIndex: 3,
      hint: 'A matrix runs every combination of the values.',
      explanation: 'The matrix creates every combination: 2 operating systems x 3 Python versions = 6 jobs. 5 would be adding the lists instead of multiplying them.',
    ),
  ],
);

const PhaseModel phase9 = PhaseModel(
  id: 9,
  title: 'Cloud & AWS',
  description: 'Deploy AI apps with AWS (S3, EC2, Lambda), Docker and CI/CD with GitHub Actions.',
  icon: Icons.cloud_rounded,
  topics: [_p9t1, _p9t2, _p9t3, _p9t4, _p9t5, _p9t6, _p9t7, _p9t8],
);
