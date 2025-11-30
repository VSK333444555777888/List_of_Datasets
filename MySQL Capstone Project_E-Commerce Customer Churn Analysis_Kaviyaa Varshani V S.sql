/* 
Data Cleaning:
   - Handling Missing Values and Outliers:

*/
SELECT * FROM customer_churn;

# Impute mean for the following columns, and round off to the nearest integer if required: WarehouseToHome, HourSpendOnApp, OrderAmountHikeFromlastYear,DaySinceLastOrder.
SELECT ROUND(AVG(WarehouseToHome)) AS Average_WarehouseToHome, ROUND(AVG(HourSpendOnApp)) AS Average_HourSpendOnApp, 
ROUND(AVG(OrderAmountHikeFromlastYear)) AS Average_OrderAmountHikeFromlastYear, 
ROUND(AVG(DaySinceLastOrder)) AS Average_DaySinceLastOrder FROM customer_churn;

# Impute mode for the following columns: Tenure, CouponUsed, OrderCount.
SELECT Tenure AS Tenure_Mode FROM customer_churn GROUP BY Tenure ORDER BY COUNT(*) DESC LIMIT 1;
SELECT CouponUsed AS CouponUsed_Mode FROM customer_churn GROUP BY CouponUsed ORDER BY COUNT(*) DESC LIMIT 1;
SELECT OrderCount AS OrderCount_Mode FROM customer_churn GROUP BY OrderCount ORDER BY COUNT(*) DESC LIMIT 1;

# Handle outliers in the 'WarehouseToHome' column by deleting rows where the values are greater than 100.
SET SQL_SAFE_UPDATES = 0;
DELETE FROM customer_churn WHERE WarehouseToHome > 100;
SET SQL_SAFE_UPDATES = 1;


/*
    - Dealing with Inconsistencies:
*/

/*
Replace occurrences of “Phone” in the 'PreferredLoginDevice' column and
“Mobile” in the 'PreferedOrderCat' column with “Mobile Phone” to ensure
uniformity.
*/
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn SET PreferredLoginDevice = 'Mobile Phone' WHERE PreferredLoginDevice = "Phone";
UPDATE customer_churn SET PreferedOrderCat = 'Mobile Phone' WHERE PreferedOrderCat = "Mobile";
SET SQL_SAFE_UPDATES = 1;

/*
Standardize payment mode values: Replace "COD" with "Cash on Delivery" and
"CC" with "Credit Card" in the PreferredPaymentMode column.
*/
SET SQL_SAFE_UPDATES = 0;
UPDATE customer_churn SET PreferredPaymentMode = "Cash on Delivery" WHERE PreferredPaymentMode = 'COD';
UPDATE customer_churn SET PreferredPaymentMode = "Credit Card" WHERE PreferredPaymentMode = 'CC';
SET SQL_SAFE_UPDATES = 1;

/*
Data Transformation:
Column Renaming:
➢ Rename the column "PreferedOrderCat" to "PreferredOrderCat".
➢ Rename the column "HourSpendOnApp" to "HoursSpentOnApp".
*/
SELECT PreferedOrderCat, HourSpendOnApp FROM customer_churn;
ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat; 
ALTER TABLE customer_churn RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp; 
SELECT PreferredOrderCat, HoursSpentOnApp FROM customer_churn;

/*
Creating New Columns:
➢ Create a new column named ‘ComplaintReceived’ with values "Yes" if the
corresponding value in the ‘Complain’ is 1, and "No" otherwise.
➢ Create a new column named 'ChurnStatus'. Set its value to “Churned” if the
corresponding value in the 'Churn' column is 1, else assign “Active”.
*/
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE customer_churn ADD COLUMN ComplaintReceived ENUM('Yes', 'No');
UPDATE customer_churn SET ComplaintReceived = 'Yes' WHERE Complain = 1;
UPDATE customer_churn SET ComplaintReceived = 'No' WHERE Complain = 0;

ALTER TABLE customer_churn ADD COLUMN ChurnStatus ENUM('Churned', 'Active');
UPDATE customer_churn SET ChurnStatus = 'Churned' WHERE Churn = 1;
UPDATE customer_churn SET ChurnStatus = 'Active' WHERE Churn = 0;
SET SQL_SAFE_UPDATES = 1;

# Column Dropping:  Drop the columns "Churn" and "Complain" from the table.
ALTER TABLE customer_churn DROP COLUMN Churn;
ALTER TABLE customer_churn DROP COLUMN Complain;

# Data Exploration and Analysis:

# Retrieve the count of churned and active customers from the dataset.
SELECT ChurnStatus, COUNT(ChurnStatus) AS count FROM customer_churn GROUP BY ChurnStatus ORDER BY count;

# Display the average tenure and total cashback amount of customers who churned.
SELECT ROUND(AVG(Tenure), 2) AS average_tenure, SUM(CashbackAmount) AS total_cashback_amount FROM customer_churn WHERE ChurnStatus = 'Churned';

# Determine the percentage of churned customers who complained.
SELECT COUNT(*) FROM customer_churn WHERE ChurnStatus = 'Churned' AND ComplaintReceived = 'Yes'; # Total churned customers who complained
SELECT COUNT(*) FROM customer_churn;  #Total customers
SELECT (COUNT(*)/(SELECT COUNT(*) FROM customer_churn))*100 AS churned_customers_percent FROM customer_churn WHERE ChurnStatus = 'Churned' AND ComplaintReceived = 'Yes';

# Find the gender distribution of customers who complained.
SELECT Gender, COUNT(*) AS count FROM customer_churn WHERE ComplaintReceived = 'Yes' GROUP BY Gender ORDER BY count DESC;

# Identify the city tier with the highest number of churned customers whose preferred order category is Laptop & Accessory.
SELECT CityTier FROM customer_churn WHERE ChurnStatus = 'Churned' AND PreferredOrderCat = 'Laptop & Accessory' GROUP BY CityTier ORDER BY COUNT(*) DESC LIMIT 1;

# Identify the most preferred payment mode among active customers.
SELECT PreferredPaymentMode FROM customer_churn WHERE ChurnStatus = 'Active' GROUP BY PreferredPaymentMode ORDER BY COUNT(PreferredPaymentMode) DESC LIMIT 1;

# Calculate the total order amount hike from last year for customers who are single and prefer mobile phones for ordering.
SELECT SUM(OrderAmountHikeFromlastYear) total_order_amount_hike_from_last_year FROM customer_churn WHERE MaritalStatus = 'Single' AND PreferredLoginDevice = 'Mobile Phone';

# Find the average number of devices registered among customers who used UPI as their preferred payment mode.
SELECT COUNT(PreferredLoginDevice)/ (SELECT COUNT(DISTINCT CustomerID) FROM customer_churn) AS avg_no_of_devices_with_UPI
FROM customer_churn WHERE PreferredPaymentMode = 'UPI' ;

# Determine the city tier with the highest number of customers.
SELECT CityTier, COUNT(DISTINCT CustomerID) FROM customer_churn GROUP BY CityTier ORDER BY COUNT(DISTINCT CustomerID) DESC;
SELECT CityTier FROM customer_churn GROUP BY CityTier ORDER BY COUNT(DISTINCT CustomerID) DESC LIMIT 1;

# Identify the gender that utilized the highest number of coupons.
SELECT Gender, COUNT(*) FROM customer_churn WHERE CouponUsed > 0 GROUP BY Gender ORDER BY COUNT(*) DESC LIMIT 1;

# List the number of customers and the maximum hours spent on the app in each preferred order category.
SELECT COUNT(*) no_of_customers, HoursSpentOnApp FROM customer_churn WHERE HoursSpentOnApp > 0 GROUP BY HoursSpentOnApp ORDER BY COUNT(*) DESC LIMIT 1;

# Calculate the total order count for customers who prefer using credit cards and have the maximum satisfaction score.
SELECT SUM(OrderCount) FROM customer_churn WHERE PreferredPaymentMode = 'Credit Card' AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn) ;

# How many customers are there who spent only one hour on the app and days since their last order was more than 5?
SELECT COUNT(*) no_of_customers FROM customer_churn WHERE HoursSpentOnApp = 1 AND DaySinceLastOrder > 5;

# What is the average satisfaction score of customers who have complained?
SELECT AVG(SatisfactionScore) FROM customer_churn WHERE ComplaintReceived = 'Yes' ;

# List the preferred order category among customers who used more than 5 coupons.
SELECT DISTINCT PreferredOrderCat FROM customer_churn WHERE CouponUsed > 5 ORDER BY PreferredOrderCat;

# List the top 3 preferred order categories with the highest average cashback amount.
SELECT PreferredOrderCat, AVG(CashbackAmount) AS AverageCashback FROM customer_churn
GROUP BY PreferredOrderCat ORDER BY AverageCashback DESC LIMIT 3;

# Find the preferred payment modes of customers whose average tenure is 10 months and have placed more than 500 orders.
SELECT PreferredPaymentMode FROM customer_churn WHERE OrderCount > 500 GROUP BY PreferredPaymentMode HAVING AVG(Tenure) = 10;

/*
Categorize customers based on their distance from the warehouse to home such
as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km,
'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the
churn status breakdown for each distance category.
*/
SELECT
  CASE
    WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
    WHEN WarehouseToHome <= 10 THEN 'Close Distance'
    WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
    ELSE 'Far Distance'
  END AS DistanceCategory, ChurnStatus, COUNT(*) AS CustomerCount FROM customer_churn
  GROUP BY DistanceCategory, ChurnStatus ORDER BY DistanceCategory, ChurnStatus;
  
/*
List the customer’s order details who are married, live in City Tier-1, and their order counts 
are more than the average number of orders placed by all customers.
*/
SELECT * FROM customer_churn WHERE MaritalStatus = 'Married' AND CityTier = 1 
AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);

/*
a) Create a ‘customer_returns’ table in the ‘ecomm’ database and insert the
following data:
*/
CREATE TABLE customer_returns (
  ReturnID INT PRIMARY KEY,
  CustomerID INT NOT NULL,
  ReturnDate DATE, 
  RefundAmount INT,
  FOREIGN KEY (CustomerID) REFERENCES customer_churn(CustomerID)
   );
   
INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount) VALUES 
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT * FROM customer_returns;

# Display the return details along with the customer details of those who have churned and have made complaints.
SELECT cr.ReturnID, cr.CustomerID, cr.ReturnDate, cr.RefundAmount,
cc.CityTier, cc.Gender, cc.OrderCount, cc.SatisfactionScore, cc.ChurnStatus, cc.ComplaintReceived
FROM customer_returns cr JOIN customer_churn cc ON cr.CustomerID = cc.CustomerID
WHERE cc.ChurnStatus = 'Churned' AND cc.ComplaintReceived = 'Yes'; 