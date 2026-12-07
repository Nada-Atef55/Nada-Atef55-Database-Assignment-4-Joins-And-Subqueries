# Task 20 — Developer A vs. Developer B
## 1. Same result?
Rows returned by A: 419,597 Rows returned by B: 419,597 How I proved they are identical: tracing the query and the number of returned rows


## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)
i got same operators for both queries
- index scan for Enrollments and StudentProfiles => retrieve data
- adaptive join => execute the inner join 
- sort => execute order by and distinct

## 4. Duplicate enrollments (where each plan removes them)
plan A => sort operator removes duplications because of distinct
plan b => the join , because once the row gets a matching row from the other table , the join stops here and moves to another row from the left table


## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
i saw index scan, sort on the two tables 

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)


## 7. Five runs after warm-up
| Run | Order | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1 | A → B | 1530 | 1574 |
| 2 | B → A | 1507 | 1507 |
| 3 | A → B | 1635 | 1572 |
| 4 | B → A | 1571 | 1588 |
| 5 | A → B | 1605 | 1573 |
| Avg |     | 1569.6 | 1562.8 |


## 8. Comparison
| Metric | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows | 419,597 | 419,597 |
| Logical reads | 6948 and 2343 | 6948 and 2343|
| Physical reads | 1 and 2 | 1 and 2|
| Average CPU time (ms) | | |
| Average elapsed time (ms) | 1569.6 | 1562.8 |
| Main logical operators | inner join | where exists |
| Main physical operators | adaptive join | adaptive join |
| Estimated subtree cost | | |
| Final conclusion | slower | faster |

## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?

B should be faster because WHERE EXISTS makes a short circuit, but in measurements they are almost the same
i think B would be always faster even if the data grows 