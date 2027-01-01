# Rule-Based Spam SMS Detector
# 23CSE101 - Computational Problem Solving (Mini Project)
# Run: python spam_detector.py   -> creates spam_predictions.csv

import csv
import re

THRESHOLD = 5   # if total score >= 5, message is spam

# spam words and their points (3 = strong, 2 = medium, 1 = weak)
keywords = {
    "winner": 3, "prize": 3, "lottery": 3,
    "free": 2, "won": 2, "click": 2, "claim": 2, "urgent": 2,
    "verify": 2, "otp": 2, "cash": 2, "reward": 2,
    "congratulations": 2, "blocked": 2,
    "offer": 1, "limited": 1, "account": 1, "expires": 1
}

LINK_POINTS = 3
PHONE_POINTS = 2
MAX_CAPS_POINTS = 3
acronyms = ["HDFC", "ICICI", "IRCTC", "NEFT", "IMPS"]  # normal capital words

# regex patterns
link_regex = re.compile(r"https?://\S+|www\.\S+|\b[a-z0-9-]+(?:\.[a-z0-9-]+)*"
                        r"\.(?:com|in|net|org|xyz|top|info|club|online|site|link|ly)\b",
                        re.IGNORECASE)
phone_regex = re.compile(r"(?<!\d)(?:\+?91[\s-]?|0)?[6-9]\d{4}[\s-]?\d{5}(?!\d)")

# 40 sample messages made with an AI tool, each with its label (all numbers/links are fake)
messages = [
    ("WINNER!! You have won a FREE iPhone 15. Click http://bit.ly/3xFreeGift to claim your prize now.", "spam"),
    ("Hey, are you free this evening? Let's catch up for coffee near the college gate.", "not spam"),
    ("Your OTP for login is 482913. Do not share it with anyone. - HDFC Bank", "not spam"),
    ("Congratulations! You have been selected for a cash reward of Rs 50000. Call 9876543210 to receive it.", "spam"),
    ("URGENT: Your bank account will be blocked today. Verify your KYC at www.kyc-update-india.top immediately.", "spam"),
    ("Don't forget the project meeting at 4 pm in Lab 2. Bring your laptop.", "not spam"),
    ("Rs 2,500 has been credited to your account ending 4821 via IMPS on 05-Nov. Available balance: Rs 18,430.", "not spam"),
    ("Your OTP is 482913. Click https://secure-bank-login.xyz to verify your account immediately.", "spam"),
    ("Your parcel is held at the depot. Pay Rs 25 delivery fee at tinyurl.com/p4rcel-fee to release it.", "spam"),
    ("Please click a photo of the lab notes and send it to me on WhatsApp. I need it before 8.", "not spam"),
    ("Claim your FREE reward points before the offer expires tonight! Limited stock. Visit shop-deals.club/rewards", "spam"),
    ("Your order #48213 has been shipped and will arrive by Tuesday. Track it at https://www.example.com/track/48213", "not spam"),
    ("You have won a lottery of Rs 25,00,000. Send your name and bank details to claim the prize.", "spam"),
    ("Call me when you reach the station. My number is 9812345678.", "not spam"),
    ("Dear customer, your loan is pre-approved. Reply YES or call 8888877777 for instant cash.", "spam"),
    ("HAPPY BIRTHDAY!! Wishing you a wonderful year ahead. Party at my place on Saturday!", "not spam"),
    ("FREE entry in our weekly draw! Text WIN to 80085. Claim your prize at www.weekly-draw.club", "spam"),
    ("I won't be able to come to class today. Can you share the attendance sheet later?", "not spam"),
    ("URGENT: Class is cancelled today due to rain. Please verify the new schedule at www.college-portal.example.edu/schedule", "not spam"),
    ("Get FREE data for 30 days! Click here: http://free-data-pack.info/offer and enjoy unlimited internet.", "spam"),
    ("Your IRCTC train ticket PNR 4521896307 is confirmed. Coach S4, Seat 32. Happy journey.", "not spam"),
    ("Your account has been suspended due to suspicious activity. Click www.account-restore.net to unlock.", "spam"),
    ("Hurry! Limited time offer: Win cash prizes worth Rs 1 lakh. Call +91 98765 43210 today.", "spam"),
    ("Thanks for the notes! I will return the book tomorrow.", "not spam"),
    ("Your electricity bill of Rs 1,240 is due on 12 Nov. Pay online at www.example-power.in or at any customer care centre.", "not spam"),
    ("Dear user, you are the lucky WINNER of our monthly jackpot. Send 'CLAIM' to 56789 to get your gift.", "spam"),
    ("Hi, this is Rohan from the placement cell. Please submit your resume on the college portal before Friday. Call 9988776655 for queries.", "not spam"),
    ("Your SIM will be blocked within 24 hours. Click http://sim-kyc-update.in and verify your KYC details.", "spam"),
    ("Dinner is ready. Come home soon.", "not spam"),
    ("URGENT: Your electricity will be disconnected tonight. Call 9090909090 or click http://power-bill-help.in", "spam"),
    ("Your OTP is 593021 for the payment of Rs 499. Click https://pay.example.com/confirm to complete the transaction. Do not share this OTP.", "not spam"),
    ("Congratulations! Your number has won Rs 10 lakh in the Mega Lottery. Reply with your name and address to claim the prize.", "spam"),
    ("Reminder: Your dentist appointment is tomorrow at 10:30 AM. Reply C to confirm.", "not spam"),
    ("Final notice: your credit card reward points will expire today. Click www.card-points-redeem.com to redeem cash now.", "spam"),
    ("Work from home and earn Rs 5000 daily. No investment needed. WhatsApp 7000012345 to join today.", "spam"),
    ("Lecture notes for Unit 3 are uploaded on the class portal: https://classroom.example.com/unit3", "not spam"),
    ("Dear user, we found a pending refund of Rs 4,850 in your name. Verify your details at http://refund-status-india.top to receive the money.", "spam"),
    ("Congratulations on clearing the first round! Your interview is scheduled for Monday at 10 AM.", "not spam"),
    ("Exclusive offer: get a personal loan up to Rs 10 lakh at 5% interest. Limited period. Apply: loans4u.in/apply", "spam"),
    ("Please check the shared document and give your feedback by Friday.", "not spam"),
]


def keyword_score(msg):
    # find all words in lowercase, set() so each word is counted once
    words = set(re.findall(r"[a-z]+(?:'[a-z]+)*", msg.lower()))
    score = 0
    for word in keywords:
        if word in words:
            score = score + keywords[word]
    return score


def link_score(msg):
    if link_regex.search(msg):
        return LINK_POINTS
    return 0


def caps_score(msg):
    count = 0
    for word in re.findall(r"[A-Za-z]+", msg):
        if len(word) >= 4 and word.isupper() and word not in acronyms:
            count = count + 1
    return min(count, MAX_CAPS_POINTS)   # max 3 points


def phone_score(msg):
    if phone_regex.search(msg):
        return PHONE_POINTS
    return 0


def get_score(msg):
    return keyword_score(msg) + link_score(msg) + caps_score(msg) + phone_score(msg)


def predict(score):
    if score >= THRESHOLD:
        return "spam"
    return "not spam"


# ---------------- main program ----------------
correct = 0
tp = tn = fp = fn = 0
rows = []

for i in range(len(messages)):
    msg, actual = messages[i]
    score = get_score(msg)
    predicted = predict(score)

    if predicted == actual:
        correct += 1
        result = "Yes"
    else:
        result = "No"

    if actual == "spam" and predicted == "spam":
        tp += 1
    elif actual == "spam" and predicted == "not spam":
        fn += 1
    elif actual == "not spam" and predicted == "spam":
        fp += 1
    else:
        tn += 1

    rows.append([i + 1, msg, actual, predicted, score, result])
    print(i + 1, "|", actual, "|", predicted, "|", score, "|", result)

# save results to csv file
with open("spam_predictions.csv", "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow(["id", "message", "actual_label", "predicted_label", "score", "correct"])
    writer.writerows(rows)

total = len(messages)
accuracy = correct / total * 100
print("\nTotal messages:", total)
print("Correct:", correct)
print("Wrong:", total - correct)
print("Accuracy:", round(accuracy, 2), "%")
print("TP =", tp, " TN =", tn, " FP =", fp, " FN =", fn)
print("Results saved in spam_predictions.csv")
