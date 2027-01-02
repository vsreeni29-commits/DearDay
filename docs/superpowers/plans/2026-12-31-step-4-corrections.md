# Corrections to Step 4, Expense

**Goal:** the credit card's available balance follows every entry, every entry shows the balance before and after it, and income has its own way in.

**Architecture:** the rules stay in `lib/money/rules/`. Closing balances are added up from the entries like the balances themselves and never stored, so no table changes and the database stays at version 5.

**Source:** `docs/DECISIONS.md` section 4g.

## Rules

- **Card.** The set-up asks for "Available now" and "Limit" and says what is owed. One number alone is enough: then nothing was owed at the start. A card that was set up with only a limit counts right without entering anything again.
- **Closing balance.** Oldest entry first, bank and card each with its own chain. The newest line always equals the balance on top. Entries from before the first balance or for a later day have none. A card bill shows both. Putting a balance right moves the whole chain, because the first balance was not right.
- **Money in** is income and money that came back. **Money out** is what was bought, by debit and by card. A card bill is listed under money out but counted apart, because its purchases are counted already. What was used by debit and by card stays without what came back.
- **Switch.** It works on the month and on a search. An entry that was just saved is never hidden by it.
- Every income has a kind of its own: salary, side work, rent received, something sold, interest, gift, other, and the owner's own.

## Tasks, each with its tests first

- [x] **1. Card:** `ledger.dart` (`balancesOn`, `cardFrom`), `accounts_form.dart`, `summary.dart`.
- [x] **2. Closing balances:** `ledger.dart` (`closingsOf`), a provider, a third line in `MoneyLine`.
- [x] **3. Money in and out:** `Way` in `ledger.dart`, buttons on the page, the choice on top of the form, the switch and totals above the list, income kinds, sentences.
- [x] **4. Checks:** all sizes with normal and double text, contrast in the four skies, the whole suite, tablet pictures both ways, browser preview, the emulator check for Money with a card without an amount owed.
- [x] **5. Chart** (asked for after the demo of 1 to 4, in two requests): two columns for every month in `UseChart` of `summary.dart`. Money in, green, and money out, made of debit with the credit card on top. The parts are `Use.outByDebit` and `Use.outByCard` in `ledger.dart`, and add up to `Use.moneyOut`. A line says which of the two is more.
- [x] **6. Demo** and the owner's acceptance, given on 31 December 2026.
