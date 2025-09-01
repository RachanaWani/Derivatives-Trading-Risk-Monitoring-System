-- Database Creation
CREATE DATABASE derivatives_trading_and_Risk_Monitoring_System;

-- Access Database
USE derivatives_trading_and_Risk_Monitoring_System;

-- 1.Client Table Creation and Insert Data.
CREATE TABLE Clients (
  ClientID INT PRIMARY KEY,
  Name VARCHAR(100),
  AccountType VARCHAR(50),
  RegistrationDate DATE,
  Region VARCHAR(50)
);

INSERT INTO Clients VALUES
(101, 'Alpha Capital', 'Retail', '2022-01-15', 'North'),
(102, 'Beta Traders', 'Institutional', '2021-07-30', 'West'),
(103, 'Gamma Investments', 'Retail', '2023-03-10', 'East'),
(104, 'Delta Holdings', 'Institutional', '2020-11-05', 'South');

-- 2. DerivativesContracts Table Creation and Insert Data.
CREATE TABLE DerivativesContracts (
  ContractID INT PRIMARY KEY,
  Type VARCHAR(20),
  UnderlyingAsset VARCHAR(50),
  StrikePrice INT,
  ExpiryDate DATE,
  LotSize INT
);

INSERT INTO DerivativesContracts VALUES
(201, 'Future', 'NIFTY', 18000, '2025-06-27', 75),
(202, 'Option', 'BANKNIFTY', 42000, '2025-06-27', 25),
(203, 'Option', 'RELIANCE', 2600, '2025-07-25', 500),
(204, 'Future', 'TCS', 3500, '2025-08-30', 300);

-- 2. Trades Table Creation and Insert Data.
CREATE TABLE Trades (
  TradeID INT PRIMARY KEY,
  ClientID INT,
  ContractID INT,
  TradeDate DATE,
  TradeType VARCHAR(10),
  Quantity INT,
  Price INT,
  FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
  FOREIGN KEY (ContractID) REFERENCES DerivativesContracts(ContractID)
);

INSERT INTO Trades VALUES
(301, 101, 201, '2025-06-01', 'Buy', 5, 18200),
(302, 102, 202, '2025-06-02', 'Sell', 2, 42150),
(303, 103, 203, '2025-06-03', 'Buy', 3, 2650),
(304, 101, 204, '2025-06-04', 'Buy', 1, 3600),
(305, 104, 201, '2025-06-05', 'Sell', 4, 18100);

-- 4. Margins Table Creation & Sample Insert.
CREATE TABLE Margins (
  MarginID INT PRIMARY KEY,
  ClientID INT,
  RequiredMargin INT,
  AvailableMargin INT,
  MarginDate DATE,
  FOREIGN KEY (ClientID) REFERENCES Clients(ClientID)
);

INSERT INTO Margins VALUES
(401, 101, 150000, 140000, '2025-06-10'),
(402, 102, 80000, 85000, '2025-06-10'),
(403, 103, 100000, 95000, '2025-06-10'),
(404, 104, 120000, 110000, '2025-06-10');

-- 5. PnLStatementsTable Creation & Sample Insert.
CREATE TABLE PnLStatements (
  StatementID INT PRIMARY KEY,
  ClientID INT,
  ContractID INT,
  RealizedPnL INT,
  UnrealizedPnL INT,
  Date DATE,
  FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
  FOREIGN KEY (ContractID) REFERENCES DerivativesContracts(ContractID)
);

INSERT INTO PnLStatements VALUES
(501, 101, 201, 15000, 5000, '2025-06-10'),
(502, 102, 202, -3000, -2000, '2025-06-10'),
(503, 103, 203, 10000, 4000, '2025-06-10'),
(504, 101, 204, 2000, 1000, '2025-06-10'),
(505, 104, 201, -5000, -1000, '2025-06-10');

 -- 1–5: Client Activity Monitoring
-- 1. Total trades by each client
SELECT ClientID, COUNT(*) AS TotalTrades FROM Trades GROUP BY ClientID;
-- ClientID- 101,102,103,104 and TotalTrades 2,1,1,1.

-- 2. Top 3 clients by total traded quantity
SELECT ClientID, SUM(Quantity) AS TotalQty FROM Trades GROUP BY ClientID ORDER BY TotalQty DESC LIMIT 3;
-- ClientID-101,104,103 and TotalQty 6,4,3.

-- 3. Clients with both Buy and Sell trades
SELECT ClientID FROM Trades GROUP BY ClientID HAVING COUNT(DISTINCT TradeType) = 2;
-- 0 Cleints

-- 4. Clients with only Buy trades 
SELECT ClientID FROM Trades GROUP BY ClientID HAVING SUM(CASE WHEN TradeType = 'Sell' THEN 1 ELSE 0 END) = 0;
-- ClintID- 101 and 103

-- 5. Clients with no trades
SELECT c.ClientID, c.Name FROM Clients c LEFT JOIN Trades t ON c.ClientID = t.ClientID WHERE t.TradeID IS NULL;
-- There is 0 client with no trades

 -- 6–10: Trade & Contract Analysis
 
 -- 6. Most traded contract by quantity
SELECT ContractID, SUM(Quantity) AS TotalTraded FROM Trades GROUP BY ContractID ORDER BY TotalTraded DESC LIMIT 1;
-- Most Trade ContactID 201 and total trade is 9.

-- 7. Contract types traded (Buy/Sell breakdown)
SELECT dc.Type, t.TradeType, COUNT(*) AS TradeCount FROM Trades t JOIN DerivativesContracts dc ON
 t.ContractID = dc.ContractID GROUP BY dc.Type, t.TradeType;
 -- Contract types traded (Buy/Sell breakdown)= Future and Option.

-- 8. Total trade value per client
SELECT ClientID, SUM(Quantity * Price) AS TradeValue FROM Trades GROUP BY ClientID;
-- Total trade value per client= Client ID- 101,102,103,104

-- 9. Average trade price per contract
SELECT ContractID, AVG(Price) AS AvgPrice FROM Trades GROUP BY ContractID;
-- Average trade price per contract= 201-18150, 202-42150, 203-2650, 204-3600

-- 10. Contracts with no trades
SELECT * FROM DerivativesContracts WHERE ContractID NOT IN (SELECT DISTINCT ContractID FROM Trades);
-- Contracts with no trades= NULL

 -- 11–15: Margin Monitoring
 -- 11. Clients with margin shortfall
SELECT * FROM Margins WHERE AvailableMargin < RequiredMargin;
-- Client with margin shortfall-MID 401,403,404 and CID-101,103,104

-- 12. Total shortfall per client
SELECT ClientID, SUM(RequiredMargin - AvailableMargin) AS MarginDeficit FROM Margins WHERE
 AvailableMargin < RequiredMargin GROUP BY ClientID;
 -- Total shortfall per client- 101-10000, 103-5000, 104-10000.

-- 13. Clients with sufficient margin
SELECT * FROM Margins WHERE AvailableMargin >= RequiredMargin;
-- Clients with sufficient margin- MID-402 CID-102.

-- 14. Average required margin by account type
SELECT c.AccountType, AVG(m.RequiredMargin) AS AvgRequired FROM Clients c JOIN Margins m
 ON c.ClientID = m.ClientID GROUP BY c.AccountType;
 -- Average required margin by account type- Retail-125000, Institutional-100000

-- 15. Clients whose available margin is 1.5x requirement
SELECT ClientID FROM Margins WHERE AvailableMargin > 1.5 * RequiredMargin;
-- Clients whose available margin is 1.5x requirement- Zero Records

-- 16–20: PnL Analysis
-- 16. Clients with negative total unrealized PnL
SELECT ClientID, SUM(UnrealizedPnL) AS TotalUnrealized FROM PnLStatements
 GROUP BY ClientID HAVING TotalUnrealized < 0;
 -- Clients with negative total unrealized PnL- CID- 102= -2000, 104= -1000

-- 17. Total realized PnL by contract type
SELECT dc.Type, SUM(p.RealizedPnL) AS TotalRealized FROM PnLStatements p
 JOIN DerivativesContracts dc ON p.ContractID = dc.ContractID GROUP BY dc.Type;
 -- Total realized PnL by contract type- Future- 12000 Option-7000

-- 18. Top 3 clients by total (realized + unrealized) PnL
SELECT ClientID, SUM(RealizedPnL + UnrealizedPnL) AS NetPnL FROM PnLStatements
 GROUP BY ClientID ORDER BY NetPnL DESC LIMIT 3;
 -- Top 3 clients by total (realized + unrealized) PnL= 101,103,102

-- 19. Contract with highest realized PnL
SELECT ContractID, SUM(RealizedPnL) AS TotalProfit FROM PnLStatements
 GROUP BY ContractID ORDER BY TotalProfit DESC LIMIT 1;
 -- Contract with highest realized PnL- CID-201=10000

-- 20. Clients with PnL in more than one contract
SELECT ClientID FROM PnLStatements GROUP BY ClientID HAVING COUNT(DISTINCT ContractID) > 1;
-- Clients with PnL in more than one contract- 101

-- 21–25: Portfolio & Risk Evaluation
-- 21. Client portfolio value (Realized + Unrealized + Available Margin)
SELECT m.ClientID, SUM(p.RealizedPnL + p.UnrealizedPnL) + MAX(m.AvailableMargin) AS PortfolioValue
 FROM Margins m JOIN PnLStatements p ON m.ClientID = p.ClientID GROUP BY m.ClientID;
 -- Client portfolio value (Realized + Unrealized + Available Margin)- CID- 101,102,103,104

-- 22. Clients with negative portfolio value
SELECT ClientID FROM (
  SELECT m.ClientID, SUM(p.RealizedPnL + p.UnrealizedPnL) + MAX(m.AvailableMargin) AS PortfolioValue
  FROM Margins m JOIN PnLStatements p ON m.ClientID = p.ClientID
  GROUP BY m.ClientID
) AS portfolio
WHERE PortfolioValue < 0;
-- NO Clients with negative portfolio value

-- 23. Most recent PnL statement per client
SELECT p.* FROM PnLStatements p
JOIN (SELECT ClientID, MAX(Date) AS Latest FROM PnLStatements GROUP BY ClientID) sub
ON p.ClientID = sub.ClientID AND p.Date = sub.Latest;
-- Most recent PnL statement per client- Statement ID- 501,502,503,504,505

-- 24. Clients who traded in both NIFTY and TCS
SELECT t.ClientID FROM Trades t JOIN DerivativesContracts dc ON t.ContractID = dc.ContractID
WHERE dc.UnderlyingAsset IN ('NIFTY', 'TCS')
GROUP BY t.ClientID HAVING COUNT(DISTINCT dc.UnderlyingAsset) = 2;
-- Clients who traded in both NIFTY and TCS- ClientId- 101

-- 25. Client-wise trade history by asset
SELECT t.ClientID, dc.UnderlyingAsset, t.TradeDate, t.TradeType, t.Quantity, t.Price
FROM Trades t JOIN DerivativesContracts dc ON t.ContractID = dc.ContractID
ORDER BY t.ClientID, t.TradeDate;
-- Client-wise trade history by asset- ClientID- 101,101,102,103,104

--  26–30: Advanced Trade Insights
-- 26. Daily trade volume
SELECT TradeDate, SUM(Quantity) AS TotalVolume FROM Trades GROUP BY TradeDate ORDER BY TradeDate;
-- Daily trade volume- 2025-06-01= 5, 2025-06-01=2, 2025-06-03=3, 2025-06-04=1, 2025-06-05=4

-- 27. Buy vs Sell quantity per client
SELECT ClientID,
  SUM(CASE WHEN TradeType = 'Buy' THEN Quantity ELSE 0 END) AS BuyQty,
  SUM(CASE WHEN TradeType = 'Sell' THEN Quantity ELSE 0 END) AS SellQty
FROM Trades GROUP BY ClientID;
-- Buy vs Sell quantity per client- 101=6-0, 102=0-2, 103=3-0, 104=0-4

-- 28. Largest single trade by value
SELECT *, (Quantity * Price) AS TradeValue FROM Trades ORDER BY TradeValue DESC LIMIT 1;
-- Largest single trade by value= TID 301, CID 101, ContractId- 201

-- 29. Account type with highest average portfolio value
SELECT c.AccountType,
  AVG(p.RealizedPnL + p.UnrealizedPnL + m.AvailableMargin) AS AvgPortfolio
FROM Clients c
JOIN PnLStatements p ON c.ClientID = p.ClientID
JOIN Margins m ON c.ClientID = m.ClientID
GROUP BY c.AccountType;
-- Account type with highest average portfolio value- Retail- 137333.333 Institutional-92000

-- 30. Clients and contracts with both profit and loss
SELECT ClientID, ContractID FROM PnLStatements
GROUP BY ClientID, ContractID
HAVING MIN(RealizedPnL) < 0 AND MAX(RealizedPnL) > 0;
-- Clients and contracts with both profit and loss

 
 