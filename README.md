# Olist E-Commerce: Does late delivery make customers unhappy?

Olist is a Brazilian online marketplace. After an order is delivered, the customer gives a review score from 1 to 5 stars.
In this project I check if **late orders get worse reviews**, and **where** late orders happen the most. I also check if orders are late more often when the **seller is in a different state** from the customer.

**Tools:** Python (pandas, matplotlib) · SQL (MySQL) · Power BI

**Data:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). About 99,000 orders from 2016 to 2018.

---

## Dashboard

![Late vs reviews](Late_vs_Review.png)

![Late by state](Late_by_State.png)

The dashboard has 2 pages. The slicers on the left (delivery status, review score, days late, customer state) work on both pages, and the buttons at the top move between the pages.

---

## Key insights

1. **Most orders arrive on time.** Only 6.7% of delivered orders are late (6,381 of 95,824).
2. **Late orders get about 2 stars less.** On-time orders get 4.29 stars on average, late orders only 2.27.
3. **Late customers are very unhappy, not just a little.** 62.4% of late orders get a bad review (1 or 2 stars), compared with 9.3% of on-time orders. More than half of late orders (53.8%) get only 1 star.
4. **Even a short delay hurts.** 1-3 days late already drops the score from 4.29 to 3.29. After about one week late, around 8 in 10 reviews are bad, and it does not get much worse after that.
5. **Some states have many more late orders.** AL (20.8%), MA (17.1%) and SE (15.0%) are 2 to 3 times the average. PR (4.0%), SP (4.4%) and MG (4.5%) are the best.
6. **SP and RJ have half of all late orders (51%).** SP has a low late %, but it has so many orders that it still has the most late orders in total.
7. **Orders from another state are late more often.** 7.9% are late when the seller is in a different state from the customer, and 4.5% when the seller is in the same state.

---

## Recommendations

1. **Give a more realistic delivery date** in the states with the most late orders (like AL and MA), so customers are not disappointed.
2. **Tell customers early** when an order will be late, and check the late % by state every month.
3. **Focus on RJ:** it has a high late % (11.9%) and a lot of orders, so fixing it would remove many bad reviews.
4. **Look at the seller state:** give a longer delivery date when the seller is in a different state, and try to find more local sellers in the states with the most late orders.

---

## How I did it

### 1. Python: cleaning and first analysis ([notebook](Olist_E-Commerce.ipynb))
- Kept only delivered orders that have a delivery date (96,470 orders).
- Calculated the delay in days: delivery date minus estimated date. More than 0 = late.
- Some orders had more than one review. I kept the latest review, because it shows the customer's final opinion.
- Joined orders with reviews (95,824 orders have a review) and with customers to get the state.
- Saved the clean table and loaded it into MySQL.

### 2. SQL: more questions ([Olist_SQL.sql](Olist_SQL.sql))
I checked the Python numbers again in SQL and answered 2 new questions: does the number of late days change the score (Q6), and are orders late more often when the seller is in a different state (Q7)?

![Q3](Q3.png)

![Q6](Q6.png)
![Q6 answer](Q6-Answer.png)

![Q5](Q5.png)
![Q5 answer](Q5-Answer.png)

Q7 joins 3 tables: the clean orders table, the order items and the sellers.

![Q7](Q7.png)
![Q7 answer](Q7-Answer.png)

### 3. Power BI: dashboard ([Olist_Delivery_Dashboard.pbix](Olist_Delivery_Dashboard.pbix))
- DAX measures for late %, bad review %, and average score for on-time and late orders.
- A "Days late" group column (1-3, 4-7, 8-14, 15+ days), like the CASE WHEN in SQL.
- State charts only show states with 300+ orders, because a % from a few orders can be high or low by chance.

The numbers are the same in Python, SQL and Power BI.

---

## Limitations

- This shows a **link, not a proven cause**. Other things (like the product or the seller) can also affect the review.
- I only used delivered orders that have a review.
- The seller result (Q7) uses only the first item of each order. It is also a link, not a proven cause: a seller in a different state is usually farther away.

## Next steps

- Check if the distance between the seller and the customer explains the late orders.

---

## Files

| File | What it is |
|---|---|
| `Olist_E-Commerce.ipynb` | Python notebook: cleaning and analysis |
| `data/` | The 5 raw CSV files the notebook uses (orders, reviews, customers, sellers, order items) |
| `olist_delivery_clean.csv` | The clean table made by the notebook, used in SQL and Power BI |
| `Olist_SQL.sql` | SQL questions and answers |
| `Olist_Delivery_Dashboard.pbix` | Power BI dashboard |
| `requirements.txt` | Python libraries needed to run the notebook |
| `*.png` | Screenshots of the dashboard and SQL results |

## How to run

1. Download this repository (green **Code** button → **Download ZIP**), or clone it:
   ```
   git clone https://github.com/MarwanH93/olist-late-delivery-analysis.git
   ```
2. Install the Python libraries:
   ```
   pip install -r requirements.txt
   ```
3. Open `Olist_E-Commerce.ipynb` in Jupyter and run all cells. The data is already in the `data` folder, so nothing else is needed.
4. The MySQL part at the end is optional and is off by default (`USE_MYSQL = False`). To use it, you need MySQL with a database called `olist`.
5. To see the dashboard, open `Olist_Delivery_Dashboard.pbix` in Power BI Desktop.

The data comes from the [Olist dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
