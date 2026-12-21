# Hood Barber Client Analytics

**Who are my most loyal clients, who is about to stop coming, and when is my shop busiest?**

An end-to-end analysis of 15 months of real booking data from my own barbershop: data cleaning and anonymization in Python, analysis in SQL (SQLite), a loyalty score, a churn model, and an interactive Tableau dashboard.

**[View the interactive dashboard on Tableau Public](https://public.tableau.com/app/profile/kesse.asante/viz/HoodbarberClientAnalytics/Dashboard)**

![Hood Barber Client Analytics dashboard](images/dashboard.png)

---

## At a glance

| | |
|---|---|
| **Data** | 724 Square bookings, Sept 2025 – Dec 14, 2026 |
| **Completed visits** | 671 |
| **Clients** | 110 (anonymized IDs) |
| **Tools** | Python (pandas, scikit-learn, matplotlib, seaborn), SQL (SQLite), Tableau Public |
| **Outputs** | Loyalty top 10, client status list, demand and utilization analysis, churn model, dashboard |

## Key findings

- **Regulars are the business.** 57 clients with 5+ visit days make up **84% of bookings and revenue**. 81% of all clients came back at least once.
- **Demand is concentrated.** **91% of visits happen Friday to Sunday.** Friday 4–7 pm and Saturday 9–11 am are the busiest times.
- **Closures, not lost clients, explain the dips.** Raw monthly visits fell in late 2026, but per open day, demand held at its average of **4.4 visits per open Fri–Sun day**. When I'm away, clients book ahead and demand is compressed into the days I'm open.
- **There is room to grow without adding hours.** Only **38% of regular slots are filled.** Fridays run at 53–67%, while Saturday middays (12–3 pm) sit at 15–19%.
- **Churn is predictable.** A logistic regression tested on real outcomes reaches an **AUC of 0.83** (vs 0.79 for recency alone). Time since the last visit is the strongest warning sign.

## Recommendations

1. **Make Friday 2–7 pm my official hours:** I already open early when needed (24 extra Friday visits outside regular hours).
2. **Promote Saturday midday slots** with a WhatsApp offer, or use them for home service.
3. **Message clients before each trip** so they can book ahead.
4. **Contact the 8 "drifting but winnable" clients first:** 3–5 visits, away for 80–150 working days, churn risk 44–55%.
5. **Add "How did you hear about us?" to the booking form:** months with a WhatsApp campaign brought 4.3 new clients vs 3.5 otherwise, but the data can't separate the campaign effect from other causes.

---

## The project, step by step

### 1. Cleaning and anonymization (`notebooks/01_clean_and_anonymize.ipynb`)
- Converted text dates, defined **completed visits** (accepted and before the export cut-off) and attached prices from my service list. A hidden trailing space in "Haircut " initially stopped 665 bookings from matching their price.
- **Identified each person:** some clients booked with different phone numbers, emails or name spellings. I linked bookings that share a phone number or email (a union-find approach), reducing 123 apparent clients to **111**.
- Replaced every client with an anonymous ID (C001 = my first client) and removed all names, phone numbers and emails. The name lookup stays in a private folder that is never uploaded.
- Documented two manual corrections found while checking bookings against my closure dates.

### 2. SQL analysis (`sql/`)
Written step by step in SQLite (DB Browser for SQLite):

| File | Covers |
|---|---|
| `00_fix_events_table.sql` | Fixing duplicated rows and mixed date formats in the events table |
| `01_explore_filter.sql` | SELECT, WHERE, ORDER BY, LIMIT |
| `02_kpis_and_grouping.sql` | KPIs, GROUP BY, HAVING |
| `03_joins_and_case.sql` | JOINs (incl. date-range joins to closures and campaigns), CASE WHEN |
| `04_client_summary.sql` | CTEs and the `client_summary` view (one row per client) |
| `05_window_functions.sql` | LAG, RANK, ROW_NUMBER, running totals |

KPIs: **93.6% completion rate**, client cancellations 0.7%, no-shows 0.1%, average ticket **$20.45**.

### 3. Loyalty score (`notebooks/02_loyalty_score.ipynb`)
Combines six measures into a 0–100 score using percentile ranks: **frequency** (30%), **recency** (20%), **tenure** (15%), **consistency** of visit gaps (15%), **reliability** (10%) and **spend** (10%). Recency and gaps are counted in **working days**, so my time away doesn't make clients look inactive.

- **Sensitivity check:** I re-ranked clients under six different weightings. C021 and C032 stayed in the top 4 in every scenario.
- **Decision:** four free haircuts on Dec 21 went to **C021, C032, C078 and C010**. I chose C010 over C030 because C030's high rank depended on a single upcoming booking after months away, while C010 is consistently present.

### 4. Retention and demand (`notebooks/03_retention_and_demand.ipynb`)
- **Client status** based on each client's own rhythm: 6 booked, 49 active, 10 new, 11 at risk, 34 lapsed.
- **Cohort retention:** core cohorts keep 40–60% of clients visiting each month; July 2026 drops to zero (shop closed), with a strong rebound in August.
- **Demand heatmap, monthly visits with closures and campaigns, demand pace per open day,** and **utilization** of my regular hours.

### 5. Churn model (`notebooks/04_churn_model.ipynb`)
To test predictions against real outcomes, I went back to a **snapshot date (May 31, 2026)**, described each client using only what I knew then, and labeled them **churned** if they never came back between June 1 and Dec 14, 2026.

- **Data:** 99 clients, 37 churned (37%). Features: recency, visit rate, tenure and number of visit days.
- **Model:** logistic regression with scaled features, tested with 5-fold stratified cross-validation, so every client is predicted by a model that never saw them.
- **Results:** **AUC 0.83** vs 0.79 for recency alone. At a 40% threshold, the model catches 26 of 37 churners with 12 false alarms. For my business, a false alarm costs one message while a missed churner costs a client, so I favor catching more churners.
- **Drivers:** recency (42% of the model's effect) raises risk; visit rate (35%) and tenure (17%) lower it.
- **Scoring today's clients:** 37 flagged, 67 OK, 6 booked. None of my regulars with 6+ visit days is flagged.

### 6. Tableau dashboard
Monthly visits, the day-and-hour heatmap, and a client map of visit history vs working days since last visit, colored by churn status, with the top 10 loyal clients marked.

---

## How this compares to existing tools

Booking platforms like Square offer automated win-back messages, but they use one fixed rule for every client (for example, no visit in six weeks). Enterprise salon platforms such as Zenoti and Phorest go further, with pattern-based retention tools. This project takes a lightweight approach built for a one-person shop:

- **Each client's own rhythm**, not one rule for everyone
- **Closure-aware recency:** working days only, so my time away doesn't make clients look lost
- **Tested on real outcomes:** trained on a past snapshot and checked against who actually came back
- **Explainable:** every flag comes with its drivers (recency, visit rate, tenure)

## Limitations

- **One small shop:** 110 clients, and 37 churners in the test period. Results are useful for decisions here, but the model's gain over recency alone is modest.
- **Estimated revenue:** based on my price list (no tips); the one Home Service booking has no standard price and is excluded from revenue.
- **Group bookings:** one client often books for friends under his own name; I count visit days rather than bookings for loyalty and churn.
- **Campaign effect:** the comparison of new clients in campaign months is suggestive only, not causal.
- **Utilization:** uses my semester hours (set in Square) for every open weekend, including summer.

## Privacy

This is real client data, so privacy came first:
- Raw Square exports and the name lookup live in `data/raw/` and `data/private/`, which are excluded by `.gitignore` and never uploaded.
- Everything in this repository uses anonymous IDs (C001…). No names, phone numbers or emails appear in the data, code outputs or dashboard.

## Repository structure

```
hood-barber-analytics/
├── data/
│   └── clean/            # anonymized CSVs (appointments, events, services, scores)
├── images/               # charts used in this README
├── notebooks/
│   ├── 01_clean_and_anonymize.ipynb
│   ├── 02_loyalty_score.ipynb
│   ├── 03_retention_and_demand.ipynb
│   └── 04_churn_model.ipynb
├── sql/                  # SQLite queries, step by step
└── README.md
```

The SQLite database (`hood_barber.db`) is built in notebook 01 and excluded from the repository by `.gitignore`.

---

**Emmanuel Kesse Asante** · Data Scientist · Atlanta, GA
