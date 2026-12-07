# PesaPap Growth Memo: Simplified Sign-up Screen
 
**To:** Head of Growth  **From:** [Your name]  **Re:** Should we roll out the new onboarding screen?
 
**Bottom line:** Yes. Roll out the simplified sign-up screen to all new users, and keep a small holdback to confirm the effect on later activity.
 
## Result
 
Of 3,000 users randomly assigned to the old screen (A, 1,443 users) or the simplified screen (B, 1,557 users), **13.8% of group B converted versus 10.5% of group A**. That is **+3.3 percentage points, a 32% relative lift**. A chi-square test gives p = 0.005, so we reject the hypothesis that the two screens perform the same. The 95% confidence interval for the gain is **+1.0 to +5.7 percentage points**, which excludes zero. The groups look comparable on county and acquisition channel (p = 0.70 and 0.58).
 
## Impact
 
At about 750 new sign-ups a month (3,000 users joined over four months, assuming that volume continues), the new screen would add roughly **25 extra conversions a month, about 300 a year**. Because the interval is wide, the realistic range is **8 to 43 extra conversions a month (about 90 to 510 a year)**. For context, 90.5% of registered users have made at least one valid transaction, so the platform already activates most users, and this change targets the sign-up step.
 
We cannot yet put a shilling value on this, because the data does not say what a conversion is worth. Multiplying the extra conversions by value per converted user gives the revenue effect.
 
## Recommendation
 
1. **Roll out screen B to 100% of new sign-ups**, keeping about 10% of traffic on the old screen for four weeks as a holdback.
2. **Track, for both groups:** conversion rate, share of users making a first transaction within 30 days, and transactions per active user. This checks that the extra conversions turn into real usage.
3. **Reverse the decision** if the holdback comparison shows the lift is below 1 percentage point, the bottom of today's interval, or if B users transact less.
 
## Caveats
 
- **"Converted" is not defined in the data.** I assumed it means completing onboarding. If it means something narrower, the interpretation changes.
- **Only one outcome was measured.** We have not shown that B users transact more or stay longer, so the revenue effect is unproven.
- **The estimate is imprecise.** The true gain could be as small as 1 point, so treat the 32% lift as a best guess and not a forecast.
- **The split was slightly uneven** (1,443 vs 1,557, p = 0.037 against a 50/50 split). This is probably chance, but it should be monitored in the next test.
- **One test over a limited period.** We cannot rule out a novelty effect, and the results may not hold for different seasons or channels.
- **Data quality:** 3,737 of 12,000 transactions (31.1%, about KES 5.0M) were dated before the user's signup date and were excluded. This does not affect the experiment, which uses only the experiment table, but it means the transaction KPIs describe post-signup activity only and may understate true volume. The currency of `amount` is assumed to be KES. January and June are partial months, so their trends should not be compared with full months.
 
