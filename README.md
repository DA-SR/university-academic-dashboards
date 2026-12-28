# University Academic Dashboards

SQL and Power BI analysis of a simulated university dataset: backlogs, high performers, attendance, placements, English and Maths grades, aptitude scores and lab fail rates.

## About the data
The dataset is synthetic. It was generated with a Python script written with AI assistance, since the original university data was confidential. No real student data is used, and the patterns in it are simulated, not real-world findings.

## Tools
MySQL (JOIN, GROUP BY, CASE WHEN), Power BI (data model, DAX measures, slicers, trend charts)

## Dashboards
<img width="959" height="503" alt="Q1" src="https://github.com/user-attachments/assets/57ccf127-998b-48d4-b26b-60febc27d419" />

<img width="959" height="500" alt="Q2" src="https://github.com/user-attachments/assets/b86e5dfa-1289-43fc-8a90-230cc1506e86" />

<img width="959" height="494" alt="Q3" src="https://github.com/user-attachments/assets/c68eb872-cdc5-453d-a2bf-d93ecfec7757" />

<img width="959" height="501" alt="Q4" src="https://github.com/user-attachments/assets/2363e652-417b-4a99-8d90-c3f730d0fd6e" />

<img width="959" height="505" alt="Q6" src="https://github.com/user-attachments/assets/514aa792-3e34-4db6-b97a-d970482c1e2e" />

<img width="959" height="503" alt="Q8" src="https://github.com/user-attachments/assets/fb78eddc-5393-44d6-bf5a-a4906b07a21a" />

<img width="957" height="503" alt="Q9" src="https://github.com/user-attachments/assets/798ba5c9-9093-442f-82a3-cf3cd77fef19" />

<img width="959" height="508" alt="Q13" src="https://github.com/user-attachments/assets/f503507c-18a6-4e35-98fa-ca93c276940f" />

## Key insights (simulated data)
- Engineering has the highest share of students with more than 3 backlogs (14.5% in 2024-25), but it is the only school where the rate is falling.
- Day scholars have about twice the share of low attendance (below 65%) that hostellers do.
- English-medium students score above 8 in English far more often than others (about 56% against 18%).
- The lab fail rate stayed low, falling from about 2% to 1.5% in 2024-25.

## Files
- `setup_tables.sql` - creates the database and tables
- `academic_dashboard_queries.sql` - 13 SQL queries for the dashboard questions
- `generate_university_data.py` - generates the synthetic dataset
- `University_Analytics.pbix` - Power BI report
