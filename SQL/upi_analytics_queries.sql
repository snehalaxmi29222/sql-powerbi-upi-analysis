--Find total money sent by each sender:
SELECT sender_name, SUM(amount) AS Total_Amount
FROM transactions
GROUP BY sender_name

--Total amount sent vs. received (Sender side vs Receiver side)
SELECT 
    'Total Sent' AS type ,
    SUM(amount) AS total_amount
FROM transactions
UNION ALL
SELECT 
    'Total Received' AS type,
    SUM(amount)
FROM transactions;

--Top 5 senders by total money sent
SELECT sender_name AS "Sender_Name",
       SUM(amount) AS Total_Sent
FROM transactions
WHERE Status = 'SUCCESS'
GROUP BY Sender_name
ORDER BY Total_Sent DESC
LIMIT 5;

--Number of failed transactions per sender
SELECT sender_name ,
       COUNT(*) AS Failed_Transaction
FROM transactions
WHERE Status = 'FAILED'
GROUP BY sender_name
ORDER BY Failed_Transaction DESC
LIMIT 5;

--Count distinct receivers each sender pays
SELECT sender_name,
COUNT(DISTINCT receiver_UPIID) AS Receiver_Count
FROM transactions
GROUP BY sender_name
ORDER BY Receiver_Count DESC;

--Compare average amount: Success vs Failed
SELECT status,
AVG(amount) AS AVG_AMOUNT
FROM transactions
GROUP BY status;

--Find the sender with the highest failure rate
SELECT sender_name,
SUM(CASE WHEN Status = 'Failed' THEN 1 END) * 100.0 / COUNT(*) AS failure_rate_pct
FROM transactions
GROUP BY sender_name
ORDER BY failure_rate_pct DESC;

--Peak Hour of UPI Usage
SELECT 
    HOUR(timestamp) AS transaction_hour,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY transaction_hour
ORDER BY total_transactions DESC;

--Weekly Performance Monitoring
SELECT 
    YEAR(timestamp) AS yr,
    WEEK(timestamp) AS week_no,
    COUNT(*) AS total_txns,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY yr, week_no
ORDER BY yr, week_no;

--Identify High-Value Senders (Above Average Spending)
WITH user_spend AS (
    SELECT sender_name, SUM(amount) AS total_spent
    FROM transactions
    GROUP BY sender_name
)
SELECT * FROM user_spend
WHERE total_spent > (SELECT AVG(total_spent) FROM user_spend)
ORDER BY total_spent DESC;

--Rank the top spenders every month
SELECT 
    sender_name,
    DATE_FORMAT(timestamp, '%Y-%m') AS txn_month,
    SUM(amount) AS total_spent,
    RANK() OVER (PARTITION BY DATE_FORMAT(timestamp, '%Y-%m')
                 ORDER BY SUM(amount) DESC) AS monthly_rank
FROM transactions
GROUP BY sender_name, txn_month
ORDER BY txn_month, monthly_rank;

--Success Rate per Sender with Ranking
SELECT 
    sender_name,
    SUM(CASE WHEN status = 'SUCCESS' THEN 1 END) * 100.0 / COUNT(*) AS success_rate_pct,
    RANK() OVER (ORDER BY 
        SUM(CASE WHEN status = 'SUCCESS' THEN 1 END) * 100.0 / COUNT(*) DESC) AS rank_by_success
FROM transactions
GROUP BY sender_name
ORDER BY rank_by_success;

--Most Frequent Sender-Receiver Pair
SELECT 
    sender_name,
    receiver_name,
    COUNT(*) AS txn_count,
    DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS pair_rank
FROM transactions
GROUP BY sender_name, receiver_name
ORDER BY pair_rank;

--Running 7-Day Moving Average of Transaction Count
WITH daily AS (
    SELECT 
        DATE(timestamp) AS txn_date,
        COUNT(*) AS txn_count
    FROM transactions
    GROUP BY txn_date
)
SELECT 
    txn_date,
    txn_count,
    AVG(txn_count) OVER (
        ORDER BY txn_date 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_avg_7_days
FROM daily
ORDER BY txn_date;












