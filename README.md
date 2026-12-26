# Iowa Liquor Market Share 2024-2025: Where Fifth Generation Lost Share While Sazerac Gained

I analyzed Iowa liquor sales from 2024 to 2025 to find which vendors lost the most sales share, compared against the vendor that gained the most and what drove the change. The analysis compares Fifth Generation Inc, the vendor with the biggest share loss, against Sazerac, the vendor with the biggest gain. It looks at the number of stores and cities served, liters sold per store, product mix, price per liter, and market share over time, to determine whether reach, volume per store, mix, or price explains the shift, and whether price adjustments are likely to help.

The dataset contains 5,081,595 invoice lines (4,261,674 unique) across 2024-2025, with an average retail price of $19.22 per liter. The data covers sales, volume (L), price, vendors, and categories.

Reporting to the Iowa Alcoholic Beverages Division, this review gives the Division and vendors insight into why share was lost and whether price changes could help recover it.

The key insights and recommendations focus on the following areas.
1. Sales and Volume Share – The percentage of total Iowa liquor sales and volume held by each vendor and category, used to identify which vendors are losing market share compared to the prior year.
2. Store Count – Identify if the top losing market share vendor lost or gained stores compared to its competitor.
3. Liters per Store – Identify if stores buy less or more from the top losing market share vendor compared to its competitor.
4. Sales per Store – Identify how much each store spends with each vendor.
5. Price Change (per liter) – Analyze which vendors had large price changes to evaluate whether those changes are linked to lower sales share.
6. Product Mix – Analyze if the top losing market share vendor is still dependent on its top sales product.

Targeted SQL queries regarding various business questions can be found here [Deep_Analysis](02_Deep_Analysis.sql)
An interactive Tableau dashboard used to report and explore closure trends can be found here [Interactive Dashboard](https://public.tableau.com/app/profile/nancy.coronel/viz/IowaLiquorMarketShare2024-2025WhereFifthGenerationLostShareWhileSazeracGained/Dashboard1?publish=yes)

# Data Structure & Initial Checks Dataset Structure and ERD (Entity Relationship Diagram).

The database structure consists of 9 tables. The Iowa Liquor Sales table holds 5,081,595 rows, of which 4,261,674 have a unique invoice number. 

A description of the table is as follows: 

<img width="266" height="570" alt="Untitled (4)" src="https://github.com/user-attachments/assets/e6be08f7-91f5-4879-81ff-9f235293b35e" />

# Executive Summary
Overview of Findings
After identifying that Fifth Generation Inc experienced the largest decline in market share, dropping 4.20 percentage points (from 7.08% to 2.89%), we also see Sazerac Co emerged as the top performing vendor, with a 2.11 percentage point increase in market share. Digging into Fifth Generation Inc's top product, American Vodka made up 100% of its sales in both 2024 and 2025.
From 2024 to 2025 there was a consistent pattern in the number of stores buying from Fifth Generation Inc vs Sazerac. The number of stores buying from Fifth Generation Inc declined from 2,096 to 2,033 (-3.01%), while Sazerac continued to see more stores, from 2,139 to 2,221 (+3.83%). Not only are fewer stores buying from Fifth Generation Inc and more from Sazerac, but the stores that are buying are buying less liters per store. Fifth Generation Inc saw 797L per store in 2024 and 316L in 2025 (-60.36%), and Sazerac saw 2,248L per store in 2024 and 2,326.7L in 2025 (+3.47%). Stores only fell 3%, but liters per store fell 60%, suggesting Fifth Generation Inc demand has diminished over time mostly from stores buying much less of their products.
Looking at pricing to see if it had a factor in the lost market share, American Vodka across all vendors shows that price changes alone do not appear to dictate market performance. For example, Fifth Generation Inc made a slight price increase of $0.11 yet had the sharpest product level decline, losing 28.37 points of market share and holding 11.65% of volume share in its category. Sazerac, on the other hand, raised its price by a slightly higher $0.56 and still expanded its market share by 3.88 points and volume share by 23.88 points. Retail price positioning may be a factor that could explain the difference, since Fifth Generation Inc American Vodka averages $19.07, higher than Sazerac at $7.46. This suggests share may be driven more by price level than by price changes, along with factors like brand equity or distribution networks, which this data alone can't confirm.
The following sections explore these vendors and products along with their prices and other contributing factors and highlight key opportunity areas for improvement. An overview page from the Iowa Liquor Sales dashboard is displayed below, showing that Fifth Generation Inc lost stores and liters per store while Sazerac gained, and that price level may be a driver of the change in share of sales. More visual examples are included throughout the report. The entire interactive dashboard can be accessed here Interactive Dashboard
[Interactive Dashboard](https://public.tableau.com/app/profile/nancy.coronel/viz/WhatHappenedtoOurTopVendorUncoveringDeclineInSalesInAThrivingIowaLiquorMarket-NancyCoronel/Dashboard1.)

# Insights Deep Dive
### Sales Share Performance
1. Worst Performing Vendors.
   - Fifth Generation Inc. had the largest decline in vendor level sales share, falling from 7.08% in 2024 to 2.89% in 2025 (-4.20 percentage points), despite a $0.11 increase in average price per liter to $19.07.
   - Pernod Ricard was the only vendor in the top 5 declining vendors in market share that reduced its prices, and it did not help its sales or volume, seeing a volume change of -0.07 pts.
   - Diageo Americas and Philips Beverage come to a near tie with a (-0.85 pts, -0.73 pts) sales change.
      - Diageo Americas, the top vendor in 2025 market share, is the second top declining vendor, falling from 21.16% in 2024 to 20.31% in 2025 (-0.85 percentage points), at a $0.04 increase in price per liter to $26.47.
      - Philips Beverage is the third top declining vendor, falling from 0.93% in 2024 to 0.19% in 2025 (-0.73 percentage points), despite only a $0.53 increase in price per liter to $11.20. With a low price per liter and still a loss in share, this suggests price is not the only factor in lost market share.
2. Sazerac Co Inc is the top vendor with the largest market share increase from 2024 to 2025, going from 15.58% in 2024 to 17.69% in 2025 (+2.11 percentage points) while seeing a small price increase of $0.06, resulting in a $14.55 price per liter.
2. Competitors who have higher market sales change show consistent volume decrease with increase of price per liter. Suggesting top competitors are prioritizing sales market rather than volume.
   - Despite the increase in price, Sazerac did not have trouble keeping volume in demand, seeing an increase of volume share of 2.79 pts.
3. Most of the competitors with the highest market sales change show an increase in volume along with a mix of price changes per liter, suggesting price reductions may help some vendors gain share, but not all.
   - USDP / United States Distilled Products Co. gained 0.64 pts of sales share and 1.12 pts of volume share with nearly a $20 decrease in price per liter to $11.10.
   - Mach Flynt Inc gained 0.09 pts of sales share and 0.10 pts of volume share despite a $2.53 price increase per liter to $14.60.

<img width="880" height="378" alt="iowa liquor gain and loss" src="https://github.com/user-attachments/assets/3282ac0d-6843-4788-b4ff-9b2caa28befc" />

# Store Count
1. Fifth Generation Inc lost demand from stores while Sazerac gained.
2. Fifth Generation Inc showed a drop from 2,096 to 2,033 in the number of stores (-3.01%) buying from them from 2024 to 2025.
3. Sazerac showed an increase in the number of stores from 2,139 to 2,221 (+3.83%).

# Liters per Store
1. Fifth Generation Inc lost demand in liters per store buying from them while Sazerac gained demand in liters per store.
2. Fifth Generation Inc went from 797L to 316L per store (-60.36%) from 2024 to 2025, indicating that not only has Fifth Generation Inc lost stores buying from them, but those stores are also buying much less.
3. Sazerac gained liters per store, from 2,248L to 2,326.7L per store (+3.47%) from 2024 to 2025, suggesting that Sazerac has seen an increase not only in store count but each store is demanding more liters from this vendor.

# Sales per Store
1. High or low sales per store does not dictate gains or losses in market share.
   - Diageo Americas (2nd top vendor with decreased market share) showed $77,723 of sales per store, which is higher than Sazerac at $62,225, the top vendor in market share increase, suggesting sales per store alone doesn't determine a vendor's loss in market share.
   - Constellation Brands Inc (among top declining vendors) and USDP / United States Distilled Products Co. (among top vendors with increased market share) have similar sales per store of ~$2,400, yet one loses sales and volume share and the other gains.
   - Interestingly, USDP / United States Distilled Products Co. saw a decrease in price per liter (-$20) to $11.10, which could have potentially contributed to its rise in share.

# Price Change
1. Price changes alone do not appear to explain changes in sales share, but price level may.
   - Fifth Generation Inc | American Vodkas underperformed. It saw the worst drop in category sales share (-28.37 pts in its category) with only a $0.11 increase in price per liter (bringing its price per liter to $19.07).
   - Sazerac Co Inc gained share in several categories while raising prices, like American Schnapps (+6.84 pts of sales share with a $3.50 increase, bringing its price per liter to $37.94) and American Cordials (+4.28 pts with a $5.64 increase, bringing its price per liter to $57.36). This suggests that price increases did not hurt Sazerac's share in these categories.
   - Fifth Generation Inc American Vodkas is priced higher than Sazerac, sitting at $19 vs $7, so price level could explain part of its share loss, since Sazerac is priced lower and still saw the largest sales share increase. Further investigation is needed to identify other contributing factors.

<img width="895" height="382" alt="line trends iowa" src="https://github.com/user-attachments/assets/38f8e05f-f052-4298-99b9-ee6766d26247" />

<img width="590" height="562" alt="text chart iowa" src="https://github.com/user-attachments/assets/642a41d2-da5a-4569-8936-10c3f82e6750" />

<img width="483" height="552" alt="american vodkas price" src="https://github.com/user-attachments/assets/741ac88e-8655-4e2c-beef-26266c2dc1ac" />

# Product Mix
1. Fifth Generation Inc sells in one category (American Vodkas) with 4 items, and its mix stayed about the same from 2024 to 2025, so product mix doesn't explain the share loss.

# Recommendations:
Based on the uncovered insights, here are actionable points that the state of Iowa can take away from the analysis.

1. Investigate why the stores still buying from Fifth Generation Inc are buying so much less. Stores only fell 3% (2,096 to 2,033), but liters per store fell 60% (797L to 316L), so the loss is mostly volume per store, not lost stores.
2. Review pricing for Fifth Generation Inc American Vodka, which sits at $19.07 per liter vs Sazerac at $7.46. Test targeted price adjustments in this category instead of broad cuts, since price increases did not hurt Sazerac in other categories, which points to price level rather than price changes.
3. Flag the product concentration risk. Fifth Generation Inc sells in one category with 4 items, so a decline in American Vodka has nothing to offset it, and widening its product range would reduce that risk.
4. Track sales share, store count, and liters per store every year. The decline showed up first in liters per store, so watching it would catch share loss earlier.

# Limitations:

1: No cause shown. The data shows share and price moved together, not that price caused the change.

2: Only two years compared (2024 vs. 2025). One comparison can’t show a trend.

3: No profit or cost data, so you can’t say whether a price change would pay off.
