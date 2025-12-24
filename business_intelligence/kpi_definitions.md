# Key Performance Indicators (KPIs)
## Public Transport Demand Prediction System

---

## Operational KPIs

### 1. On-Time Performance (OTP)
**Definition:** Percentage of trips completed within 5 minutes of scheduled time

**Formula:**
```
OTP = (Trips with |delay| ≤ 5 minutes / Total completed trips) × 100
```

**SQL Query:**
```sql
SELECT ROUND(
    COUNT(CASE WHEN ABS(delay_minutes) <= 5 THEN 1 END) * 100.0 / COUNT(*), 2
) AS ontime_percentage
FROM trips
WHERE status = 'COMPLETED' AND trip_date >= SYSDATE - 30;
```

**Target:** ≥ 90%  
**Frequency:** Daily

---

### 2. Vehicle Utilization Rate
**Definition:** Average occupancy as percentage of vehicle capacity

**Formula:**
```
Utilization = (Average Occupancy / Vehicle Capacity) × 100
```

**SQL Query:**
```sql
SELECT ROUND(AVG(r.occupancy_after) / v.capacity * 100, 2) AS utilization_rate
FROM ridership r
JOIN trips t ON r.trip_id = t.trip_id
JOIN vehicles v ON t.vehicle_id = v.vehicle_id
WHERE t.trip_date >= SYSDATE - 7;
```

**Target:** ≥ 60%  
**Frequency:** Daily

---

### 3. Service Frequency Achievement
**Definition:** Actual trips vs. scheduled trips

**Formula:**
```
Achievement = (Actual Trips / Scheduled Trips) × 100
```

**Target:** ≥ 95%  
**Frequency:** Daily

---

### 4. Average Trip Delay
**Definition:** Mean delay across all completed trips

**Formula:**
```
Avg Delay = SUM(delay_minutes) / COUNT(trips)
```

**SQL Query:**
```sql
SELECT ROUND(AVG(delay_minutes), 2) AS avg_delay_minutes
FROM trips
WHERE status = 'COMPLETED' AND trip_date >= SYSDATE - 30;
```

**Target:** ≤ 3 minutes  
**Frequency:** Daily

---

## Ridership KPIs

### 5. Total Daily Ridership
**Definition:** Sum of all passenger boardings per day

**Formula:**
```
Daily Ridership = SUM(boarding_count) for date
```

**SQL Query:**
```sql
SELECT trip_date, SUM(r.boarding_count) AS total_ridership
FROM trips t
JOIN ridership r ON t.trip_id = r.trip_id
WHERE t.trip_date >= SYSDATE - 30
GROUP BY trip_date;
```

**Target:** Growth ≥ 5% monthly  
**Frequency:** Daily

---

### 6. Peak Hour Load Factor
**Definition:** Occupancy during peak hours vs. capacity

**Formula:**
```
Peak Load = (Peak Hour Ridership / Peak Hour Capacity) × 100
```

**Target:** 70-85% (optimal range)  
**Frequency:** Daily

---

### 7. Ridership per Route
**Definition:** Average passengers per trip by route

**Formula:**
```
Avg Ridership = Total Boardings / Total Trips
```

**SQL Query:**
```sql
SELECT 
    r.route_name,
    ROUND(SUM(rd.boarding_count) / COUNT(DISTINCT t.trip_id), 2) AS avg_ridership
FROM routes r
JOIN trips t ON r.route_id = t.route_id
JOIN ridership rd ON t.trip_id = rd.trip_id
WHERE t.trip_date >= SYSDATE - 7
GROUP BY r.route_name;
```

**Frequency:** Weekly

---

## Financial KPIs

### 8. Total Revenue
**Definition:** Sum of all transactions

**Formula:**
```
Revenue = SUM(transaction amounts)
```

**SQL Query:**
```sql
SELECT SUM(amount) AS total_revenue
FROM transactions
WHERE transaction_time >= SYSTIMESTAMP - 30;
```

**Target:** Growth ≥ 10% annually  
**Frequency:** Daily

---

### 9. Revenue per Kilometer
**Definition:** Revenue efficiency by route distance

**Formula:**
```
Revenue/KM = Total Revenue / Route Distance
```

**SQL Query:**
```sql
SELECT 
    r.route_name,
    ROUND(SUM(tr.amount) / r.distance_km, 2) AS revenue_per_km
FROM routes r
JOIN trips t ON r.route_id = t.route_id
JOIN transactions tr ON t.trip_id = tr.trip_id
WHERE t.trip_date >= SYSDATE - 7
GROUP BY r.route_name, r.distance_km;
```

**Frequency:** Weekly

---

### 10. Revenue per Passenger
**Definition:** Average fare collected per passenger

**Formula:**
```
Revenue/Passenger = Total Revenue / Total Ridership
```

**SQL Query:**
```sql
SELECT ROUND(
    SUM(tr.amount) / SUM(rd.boarding_count), 2
) AS revenue_per_passenger
FROM transactions tr
JOIN trips t ON tr.trip_id = t.trip_id
JOIN ridership rd ON t.trip_id = rd.trip_id
WHERE t.trip_date >= SYSDATE - 30;
```

**Target:** Maintain or increase  
**Frequency:** Monthly

---

### 11. Fare Collection Rate
**Definition:** Percentage of passengers who paid

**Formula:**
```
Collection Rate = (Paid Transactions / Total Boardings) × 100
```

**Target:** ≥ 95%  
**Frequency:** Daily

---

## Efficiency KPIs

### 12. Route Efficiency Score
**Definition:** Composite metric of ridership, revenue, and on-time performance

**Formula:**
```
Efficiency = (Utilization × 0.4) + (Revenue/KM × 0.3) + (OTP × 0.3)
```

**Target:** ≥ 75%  
**Frequency:** Weekly

---

### 13. Cost per Passenger
**Definition:** Operating cost divided by ridership

**Formula:**
```
Cost/Passenger = Operating Costs / Total Ridership
```

**Target:** Minimize  
**Frequency:** Monthly

---

### 14. Fleet Utilization
**Definition:** Percentage of vehicles in active service

**Formula:**
```
Fleet Utilization = (Active Vehicles / Total Vehicles) × 100
```

**SQL Query:**
```sql
SELECT ROUND(
    COUNT(CASE WHEN status = 'ACTIVE' THEN 1 END) * 100.0 / COUNT(*), 2
) AS fleet_utilization
FROM vehicles;
```

**Target:** ≥ 85%  
**Frequency:** Daily

---

## Customer Experience KPIs

### 15. Average Wait Time
**Definition:** Time between scheduled and actual departure

**Target:** ≤ 10 minutes  
**Frequency:** Daily

---

### 16. Service Coverage
**Definition:** Percentage of stops served within schedule

**Target:** 100%  
**Frequency:** Daily

---

### 17. Passenger Complaints per 1000 Riders
**Definition:** Customer complaint rate

**Target:** ≤ 5  
**Frequency:** Monthly

---

## KPI Dashboard Priority

### Critical (Real-time monitoring)
1. On-Time Performance
2. Vehicle Utilization
3. Total Ridership
4. Revenue

### Important (Daily review)
5. Route Efficiency
6. Fleet Utilization
7. Peak Hour Load
8. Average Delay

### Strategic (Weekly/Monthly review)
9. Revenue per KM
10. Cost per Passenger
11. Ridership Trends
12. Service Coverage

---

## Alert Thresholds

| KPI | Warning | Critical |
|-----|---------|----------|
| On-Time Performance | < 85% | < 80% |
| Vehicle Utilization | < 50% | < 40% |
| Revenue vs Target | -10% | -20% |
| Average Delay | > 5 min | > 10 min |
| Fleet Utilization | < 80% | < 75% |

---

*Document Version: 1.0*  
*Last Updated: [Date]*