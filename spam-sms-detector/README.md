# Spam SMS Detector

A Python program that gives each SMS a score and marks it as spam or not spam. It uses simple rules, not machine learning.

## The rules

| What it looks for | Points |
|---|---|
| Spam words, such as "winner", "free" or "offer" | 1, 2 or 3 for each word |
| A link | 3 |
| Words in capital letters, 4 letters or longer | 1 each, at most 3 |
| A 10-digit Indian mobile number | 2 |

A total of **5 or more** means spam. No single sign gives more than 3 points, so one sign alone is not enough.

## Files

| File | What it is |
|---|---|
| `spam_detector.py` | The program, with 40 sample messages inside it |
| `spam_predictions.csv` | The result for every message |

## Result

The 40 sample messages were made with an AI tool: 20 spam and 20 not spam. The program got 35 right.

| | Marked spam | Marked not spam |
|---|---|---|
| **Really spam** | 17 | 3 |
| **Really not spam** | 2 | 18 |

- **Precision** is 17 out of 19: when it says spam, how often it is right.
- **Recall** is 17 out of 20: how much of the real spam it finds.

## Run it

`python3 spam_detector.py`

It needs only Python 3. It prints the results and writes `spam_predictions.csv` again.

## Limits

- It wrongly marks a real class notice as spam, because the notice has "URGENT", "verify" and a link.
- It misses spam that has only one sign, such as a parcel message with just a link.
- It only understands English, and 40 messages is a small test.
- The names, numbers and links in the messages are made up.

## Help used

This is my course project. I used AI tools to help write the code, make the sample messages, check that the program runs and write this README.
