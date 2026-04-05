USE BankDB;
GO

-- ── 1. Overall Loan Summary ──────────────────────────────
CREATE VIEW vw_loan_summary AS
SELECT
    Loan_Status,
    Term,
    COUNT(*)                                AS Total_Loans,
    ROUND(AVG(Current_Loan_Amount), 2)      AS Avg_Loan_Amount,
    ROUND(SUM(Current_Loan_Amount), 2)      AS Total_Loan_Amount,
    ROUND(AVG(Credit_Score), 2)             AS Avg_Credit_Score,
    ROUND(AVG(Annual_Income), 2)            AS Avg_Annual_Income
FROM loan_data
GROUP BY Loan_Status, Term;
GO

-- ── 2. Risk Summary ───────────────────────────────────────
CREATE VIEW vw_risk_summary AS
SELECT
    Credit_Score_Band,
    Home_Ownership,
    Purpose,
    COUNT(*)                                            AS Total,
    SUM(CASE WHEN Loan_Status = 'Charged Off' 
        THEN 1 ELSE 0 END)                              AS Defaults,
    ROUND(
        SUM(CASE WHEN Loan_Status = 'Charged Off' 
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    )                                                   AS Default_Rate_Pct,
    ROUND(AVG(Debt_To_Income) * 100, 2)                AS Avg_DTI_Pct
FROM loan_data
GROUP BY Credit_Score_Band, Home_Ownership, Purpose;
GO

-- ── 3. High Risk Customers ───────────────────────────────
CREATE VIEW vw_high_risk_customers AS
SELECT
    Loan_ID,
    Customer_ID,
    Current_Loan_Amount,
    Credit_Score,
    Credit_Score_Band,
    Annual_Income,
    Monthly_Debt,
    Debt_To_Income,
    Number_of_Credit_Problems,
    Bankruptcies,
    Tax_Liens,
    Loan_Status
FROM loan_data
WHERE Is_High_Risk = 1
  AND Loan_Status_Flag = 0;
GO

-- ── 4. Purpose wise Analysis ─────────────────────────────
CREATE VIEW vw_purpose_analysis AS
SELECT
    Purpose,
    COUNT(*)                                            AS Total_Applications,
    ROUND(AVG(Current_Loan_Amount), 2)                  AS Avg_Loan,
    ROUND(SUM(Current_Loan_Amount), 2)                  AS Total_Loan_Volume,
    SUM(CASE WHEN Loan_Status = 'Fully Paid' 
        THEN 1 ELSE 0 END)                              AS Paid,
    SUM(CASE WHEN Loan_Status = 'Charged Off' 
        THEN 1 ELSE 0 END)                              AS Defaulted,
    ROUND(
        SUM(CASE WHEN Loan_Status = 'Charged Off' 
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    )                                                   AS Default_Rate_Pct
FROM loan_data
GROUP BY Purpose;
GO

-- ── 5. Bankruptcy & Tax Lien Impact ──────────────────────
CREATE VIEW vw_financial_flags AS
SELECT
    Has_Bankruptcy,
    Has_Tax_Lien,
    COUNT(*)                                            AS Total,
    ROUND(AVG(Credit_Score), 2)                         AS Avg_Credit_Score,
    ROUND(AVG(Current_Loan_Amount), 2)                  AS Avg_Loan_Amount,
    SUM(CASE WHEN Loan_Status = 'Charged Off' 
        THEN 1 ELSE 0 END)                              AS Defaults,
    ROUND(
        SUM(CASE WHEN Loan_Status = 'Charged Off' 
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    )                                                   AS Default_Rate_Pct
FROM loan_data
GROUP BY Has_Bankruptcy, Has_Tax_Lien;
GO


-- Sab views check karo
SELECT * FROM vw_loan_summary;
SELECT * FROM vw_risk_summary;
SELECT * FROM vw_high_risk_customers;
SELECT * FROM vw_purpose_analysis;
SELECT * FROM vw_financial_flags;