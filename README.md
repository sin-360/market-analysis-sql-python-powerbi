# CDACL-006 Market Analysis

Capstone project for the DataMites Certified Data Analyst programme.

**Author:** Rituja Singh  

An analysis of customer ordering behaviour and product performance for an online grocery retailer, using the `project_orders` MySQL database. The project answers 20 business questions and 4 bonus questions in SQL, repeats the analysis in Python, and presents the results in a three-page Power BI dashboard.

## Folder structure

| Folder / file | Contents |
|---|---|
| `01_SQL_Analysis` | `01_Data_Cleaning_Validation.sql` (data checks, read-only) and `02_SQL_Analysis.sql` (Q01-Q20 and bonus B01-B04) |
| `02_Python_Analysis` | Executed Jupyter notebook and `requirements.txt` |
| `03_PowerBI_Dashboard` | Dashboard as PDF (3 pages) and `.pbit` template |
| `04_SQL_Results` | Screenshots of the query results |
| `05_Presentation` | Project presentation (PPT) and recorded explanation |
| `06_Report` | Final project report (Word) |
| `Data_Dictionary.md` | Tables, columns, relationships and known data issues |

## Tools

MySQL 5.7 and MySQL Workbench, Python 3.13 (pandas, SQLAlchemy, PyMySQL, matplotlib) in VS Code / Jupyter, Power BI Desktop (DAX).

## Key findings

- **Reorders:** Dairy Eggs (67.56%) and Produce (66.51%) have the highest reorder rates; Personal Care is lowest (33.65%). Organic Low Fat Milk has the highest product reorder rate (90.53%, products with 100+ orders).
- **Timing:** orders peak between 10 AM and 3 PM; 10 AM is busiest with 88,228 orders.
- **Baskets:** the average order has 10.53 products; the most common size is 5. Banana is the most ordered product (14,136 orders).
- **Cart position:** the reorder rate falls from 69.75% (positions 1-3) to 46.01% (position 21+). This is an association, not proof of cause.
- **Customers:** 63,100 unique users; 431 users have exactly 100 orders, the maximum recorded.

## Data notes

- The brief specifies `order_products_prior`, but the database only provides `order_products_train`, so that table is used instead.
- `order_products_train` has 99,574 distinct order IDs. 30,252 match the `orders` table and 69,322 do not. Queries that join both tables use the matching records only.
- `orders` and `order_products_train` each have 1,048,575 rows, equal to the Excel row limit with a header. DataMites confirmed that the supplied database is complete.
- 249 distinct product IDs in `order_products_train` are missing from `products`; 133 of them have more than one recorded reorder. They appear as "(Blank)" in Power BI.
- Day of week is a numeric code (0-6); the data does not say which weekday each code is.

See `Data_Dictionary.md` for details.

## How to run

**SQL:** open the two files in `01_SQL_Analysis` in MySQL Workbench, connect to `project_orders`, and run `01_Data_Cleaning_Validation.sql` first, then `02_SQL_Analysis.sql`. Large queries can take a few minutes; if you see a timeout error, raise the connection's read timeout in Workbench preferences.

**Python notebook:**

1. Install the libraries: `pip install -r 02_Python_Analysis/requirements.txt`
2. Set the database password as an environment variable named `DB_PASSWORD`, or type it when the notebook asks. No password is stored in any file.
3. Open `CDACL-006_Market_Analysis.ipynb` and run all cells. The first run downloads the tables and caches them locally, which can take several minutes. The cache is optional and is not part of this submission.

**Power BI:** open the PDF to view the three dashboard pages. To rebuild the report, open the `.pbit` template in Power BI Desktop and connect it to the `project_orders` database when asked.

## Limitations

The data has no prices, revenue or customer demographics, so the findings describe ordering frequency and behaviour, not financial performance. Findings come from `order_products_train`, used in place of `order_products_prior`.
