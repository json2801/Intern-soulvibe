#2. For each crop type, calculate the average market price and sort in descending order. 
SELECT Product AS Crop_Type, AVG(Market_Price_per_ton) AS AvgMarketPrice
FROM MarketResearcher
GROUP BY Product
ORDER BY AvgMarketPrice DESC; 

















#3.Count how many unique crops each farmer is associated with 
SELECT Farm_ID, COUNT(DISTINCT Crop_Type) AS UniqueCropCount
FROM FarmerAdvisor
group by Farm_id;

















#4.Find farmers growing more than 3 different types of crops.
SELECT Farm_ID, Crop_type
FROM FarmerAdvisor
GROUP BY Farm_ID,crop_type
HAVING COUNT(DISTINCT Crop_Type) > 3;















#5 List all crops where max and min market prices differ by more than ₹10/kg. 
SELECT Product AS Crop_Type,
       MAX(Market_Price_per_ton) - MIN(Market_Price_per_ton) AS PriceDifference
FROM MarketResearcher
GROUP BY Product
HAVING PriceDifference > 10;









#7.Rank crops by profit per unit (market price - avg cost).
WITH AvgPrices AS (
  SELECT Product, AVG(Market_Price_per_ton) AS AvgPrice
  FROM MarketResearcher
  GROUP BY Product
)
SELECT mr.Product, mr.Market_Price_per_ton, ap.AvgPrice
FROM MarketResearcher mr
JOIN AvgPrices ap ON mr.Product = ap.Product
WHERE mr.Market_Price_per_ton > 1.2 * ap.AvgPrice;


 
 
 
 
 
 

#10.CTE: Average profit per crop type by farmer → List farmers with below-average profit. 
WITH CropProfits AS (
    SELECT 
        Farm_ID, 
        Crop_Type,
        AVG(Market_Price_per_ton - (Fertilizer_Usage_kg + Pesticide_Usage_kg)) AS Profit
    FROM FarmerAdvisor FA
    JOIN MarketResearcher MR ON FA.Crop_Type = MR.Product
    GROUP BY Farm_ID, Crop_Type
),
CropAvg AS (
    SELECT Crop_Type, AVG(Profit) AS AvgProfit
    FROM CropProfits
    GROUP BY Crop_Type
)
SELECT CP.Farm_ID, CP.Crop_Type, CP.Profit, CA.AvgProfit
FROM CropProfits CP
JOIN CropAvg CA ON CP.Crop_Type = CA.Crop_Type
WHERE CP.Profit =CA.AvgProfit;



#12. Classify crop growth rate and count each category
SELECT GrowthCategory, COUNT(*) AS CropCount
FROM (
    SELECT Crop_Type,
           CASE 
               WHEN Crop_Yield_ton < 0.2 THEN 'Low'
               WHEN Crop_Yield_ton BETWEEN 0.2 AND 0.5 THEN 'Medium'
               ELSE 'High'
           END AS GrowthCategory
    FROM FarmerAdvisor
) AS Classified
GROUP BY GrowthCategory;








#13 Farmers whose crop is sold in the same district at the highest price 
WITH MaxPrices AS (
    SELECT Product,  MAX(Market_Price_per_ton) AS MaxPrice
    FROM MarketResearcher
    GROUP BY Product
)
SELECT DISTINCT FA.Farm_ID, FA.Crop_Type
FROM FarmerAdvisor FA
JOIN MaxPrices MP ON FA.Crop_Type = MP.Product 
JOIN MarketResearcher MR ON MR.Product = FA.Crop_Type 
WHERE MR.Market_Price_per_ton = MP.MaxPrice;
#15.Farmers with duplicate crop entries
SELECT Farm_ID , Crop_Type, COUNT(*) AS EntryCount
FROM FarmerAdvisor
GROUP BY Farm_id,Crop_Type
HAVING COUNT(*) > 1;


















#16. Crops grown by farmers but not listed in MarketResearcher
SELECT DISTINCT fa.Crop_Type
FROM farmeradvisor fa
right join marketresearcher mr on fa.crop_type=mr.product
where mr.product is null;






























#18 Second-highest market price crop per district
WITH ProfitPerCropLocation AS (

RankedProfits AS (
    SELECT *,
           RANK() OVER (PARTITION BY CropType ORDER BY AvgProfit DESC) AS ProfitRank
    FROM ProfitPerCropLocation
)
SELECT CropType, Location, AvgProfit
FROM RankedProfits
WHERE ProfitRank = 1;

#20Farmers who consistently grow the same crop type across all seasons
SELECT Farm_ID
FROM FarmerAdvisor
GROUP BY Farm_ID
HAVING COUNT(DISTINCT Crop_Type) = 1;
















