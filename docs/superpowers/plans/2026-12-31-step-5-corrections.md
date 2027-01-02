# Step 5 corrections: Goals says how much to save

**Goal:** The owner says what is wanted and by which month. Goals says how much to save each month, from the money that is really left, and moves the dates by itself when more is spent.

**Asked for in:** `docs/DECISIONS.md` section 4i, request and answers of 31 December 2026. Written after the owner's test of `4a02092`.

## Rules every task follows

Tests first. Whole paise. Rules without screens or database code. Goals reads Money only through its store and its rules. 48 dp, contrast, double text, tablet first. The accepted Steps 1 to 4 keep working.

## How it counts

**What is left each month ("room"), for every month to come:**
1. What comes in every month (salary and other monthly income that repeats).
2. Less every recurring payment of Money, from its first to its last month. One that comes every few months or once a year is spread over its months. The ones tagged in Goals are counted with their goal.
3. Less everyday spending: everything else that was spent, by debit and by credit card. The average of the last three full months, or the running month as soon as it is higher. A full month without a single such entry is left out, because then nothing was logged. Before the first full month: the rough amount the owner enters, or the running month if it is higher. The card bill is not counted again, its purchases are.
4. A payment made by hand in the months before it became recurring is not counted twice.
5. Without any income that repeats the room is not known. Then nothing is limited, and the page asks for the salary.

**Who gets it:** EMIs and tagged payments first, because they go out by themselves. Then the goals in the order of the list, each its own monthly amount, as long as something is left. Then the freed money, to the highest open goal, also only as far as something is left. What is left over after that stays free and is shown.

**Amount for a wished month:** the smallest whole amount of rupees a month that reaches it, inside the room and in this place of the list. When it is not possible, the app says so and names the earliest month.

**When things change:** the amount stays, because an RD takes the same amount every month, and the date moves. The page of the goal offers the amount that still reaches the wished month, or the earliest possible month. Sliding a goal to another place works out the amounts of all goals with a wished month again, and can be undone.

**Loans:**
- First the answer for the EMIs alone: month, and interest still to pay.
- Then, if the owner wants it sooner, a month, and one of three ways, each shown with its amount and the interest it saves:
  - *every month to the loan*
  - *RD, paid in once a year*: saved for twelve months, then everything goes into the loan, and the next RD begins
  - *RD until it covers the loan*: then it closes the loan
- Or the owner writes the extra amount.
- The EMI always stays the same and the loan ends sooner.
- An RD may have a rate. It earns on the 1st of each month, as savings do.
- Once a month the app asks whether the amount went into the RD (an entry "Saved for ...", which is not spending). When the RD is due, it asks whether it was paid into the loan. A yes writes two entries: back from the RD, and the extra payment.

**Tagging:** every payment of Money that comes monthly can be chosen from a list, for a loan as its EMI, for a saving goal as a payment that goes to it by itself. One payment belongs to one goal only.

## Data (database version 7)

Goals gets `pay_by` (how the extra reaches the loan), `pot_rate` (what the RD earns) and `later` (the month to ask again), all empty for what is there. When the RD began comes from its entries. `wished` is used by loans too, `repeat` by saving goals too. The rough amount is the setting `goals_everyday`. The forms ask for it as long as Money has no full month. A new backup fixture for version 7, the older ones stay as they are.

## The page

- Below the title: the amount that reaches everything, and by when.
- "Every month" comes first: comes in, EMIs, other recurring payments, everyday spending and where that number is from, what can be saved, what the goals need, what stays free or is missing.
- Each goal in the list says how much to save for it, and why it comes later than wished.
- Forms: what, how much, by when, then at once the amount.

## Tasks

- [x] 1. Room and everyday spending
- [x] 2. Forecast inside the room, amount and earliest month, new amounts after sliding
- [x] 3. Loans with a wished month and the three ways, tagged payments for saving goals
- [x] 4. Storage, update from version 6, backup, the two questions
- [x] 5. Forms, list, page of a goal, "Every month", tablet first
- [x] 6. Samples, pictures, browser check, emulator check
- [x] 7. All tests, GitHub, records
- [x] 8. Demo. Stop. Accepted by the owner on 1 January 2027.

## Cases most likely to hurt a person

- An EMI saved under any category, or paid by credit card, that cannot be found in Goals
- A payment counted twice: as recurring and as everyday spending, or a card purchase and its bill
- A date that looks possible although nothing is left
- One unusual entry early in the month that moves every date, without the page saying why
- Money of an RD that counts as paid to the loan before it was
