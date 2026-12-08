# Data Dictionary: `project_orders`

**Database:** `project_orders` (MySQL)  
**Tables used:** Five

## Tables and columns

| Table | Column | Description |
|---|---|---|
| `aisles` | `aisle_id` | Aisle identifier (key) |
| `aisles` | `aisle` | Aisle name |
| `departments` | `department_id` | Department identifier (key) |
| `departments` | `department` | Department name |
| `products` | `product_id` | Product identifier (key) |
| `products` | `product_name` | Product name |
| `products` | `aisle_id` | Aisle the product belongs to |
| `products` | `department_id` | Department the product belongs to |
| `orders` | `order_id` | Order identifier (key) |
| `orders` | `user_id` | Customer who placed the order |
| `orders` | `eval_set` | Which set the order belongs to (`prior`, `train`, or `test`) |
| `orders` | `order_number` | Sequence number of the order for that user |
| `orders` | `order_dow` | Day-of-week code from 0 to 6; the source does not specify the weekday mapping |
| `orders` | `order_hour_of_day` | Hour the order was placed, from 0 to 23 |
| `orders` | `days_since_prior_order` | Days since the user's previous order; `NULL` for a first order |
| `order_products_train` | `order_id` | Order the product line belongs to |
| `order_products_train` | `product_id` | Product in the order |
| `order_products_train` | `add_to_cart_order` | Position in the cart when the product was added |
| `order_products_train` | `reordered` | `1` if the user had ordered the product before, otherwise `0` |

## Relationships

- `products.aisle_id` → `aisles.aisle_id`
- `products.department_id` → `departments.department_id`
- `order_products_train.product_id` → `products.product_id`
- `order_products_train.order_id` → `orders.order_id`

These relationships describe the intended joins. The supplied data contains unmatched keys, as detailed below.

## Known data issues and handling

- **Table-name difference:** The project brief names `order_products_prior`, but the supplied database contains `order_products_train` instead. The available `order_products_train` table is used for the product-order analyses.
- **Unmatched order IDs:** `order_products_train` contains 99,574 distinct order IDs. Of these, 30,252 match the `orders` table and 69,322 do not. Queries joining both tables use matching records only; analyses using a single table use the records available in that table.
- **Unmatched product IDs:** 249 distinct product IDs in `order_products_train` do not exist in the `products` table; 133 of them have more than one recorded reorder. Product details for these IDs cannot be retrieved through a join to `products`; they may appear as blank product details in visuals based on that join.
- **Row counts:** `orders` and `order_products_train` each contain 1,048,575 rows. This is equal to the maximum number of data rows an Excel worksheet can hold when a header row is included. This fact alone does not establish truncation; DataMites confirmed that the supplied database is complete.
- **First-order NULL values:** `days_since_prior_order` is `NULL` for a user's first recorded order. This is expected and should not automatically be treated as a data error.
- **Day-of-week mapping:** `order_dow` is coded from 0 to 6, but the source does not identify which code corresponds to which weekday. The analysis retains the numeric codes rather than assuming a mapping.
- **Aisle label:** The aisle named `missing` (1,254 products) is a label present in the supplied dataset and is retained as recorded.

