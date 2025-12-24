# Dashboard Specifications
## Public Transport Demand Prediction System

---

## Dashboard Overview

This document defines the layout and specifications for key dashboards used to monitor and analyze public transport operations.

---

## 1. Executive Dashboard

### Purpose
High-level overview for management decision-making

### Refresh Rate
Every 15 minutes

### Key Metrics
- **Today's Total Ridership** - Large number display with trend arrow
- **Revenue Today** - Currency format with daily target comparison
- **On-Time Performance** - Gauge chart (0-100%)
- **Active Vehicles** - Count with status breakdown

### Visualizations

#### Daily Ridership Trend (Line Chart)
- **X-Axis:** Last 30 days
- **Y-Axis:** Passenger count
- **Series:** Weekday vs Weekend comparison

#### Revenue by Route (Bar Chart)
- **X-Axis:** Route names
- **Y-Axis:** Revenue amount
- **Color:** By route type (Bus/Metro/Tram)

#### Top 5 Routes by Performance (Table)
| Route | Ridership | Revenue | OTP% | Efficiency |
|-------|-----------|---------|------|------------|

---

## 2. Operations Dashboard

### Purpose
Real-time monitoring of daily operations

### Refresh Rate
Every 5 minutes

### Key Metrics
- **Trips in Progress** - Live count
- **Delayed Trips** - Count with severity colors
- **Vehicle Status** - Active/Maintenance/Retired breakdown
- **Driver Availability** - Available vs. On-duty

### Visualizations

#### Live Trip Status (Map View)
- GPS locations of active vehicles
- Color-coded by status (On-time/Delayed)
- Click for trip details

#### Hourly Ridership Pattern (Area Chart)
- **X-Axis:** Hours (0-23)
- **Y-Axis:** Passenger count
- **Fill:** Stacked by route type

#### Delay Distribution (Histogram)
- **X-Axis:** Delay in minutes (-10 to +30)
- **Y-Axis:** Number of trips
- **Highlight:** Within tolerance zone (±5 min)

---

## 3. Route Performance Dashboard

### Purpose
Detailed analysis of individual route performance

### Refresh Rate
Hourly

### Filters
- Route selection dropdown
- Date range picker
- Day type (Weekday/Weekend/Holiday)

### Key Metrics (Per Selected Route)
- **Total Trips** - Count with comparison to schedule
- **Total Ridership** - Sum with average per trip
- **Revenue Generated** - Total and per-kilometer
- **On-Time %** - Percentage with trend

### Visualizations

#### Stop Activity Heatmap
- **Rows:** Stop names
- **Columns:** Hours of day
- **Color:** Boarding intensity (light to dark)

#### Occupancy Timeline (Line Chart)
- **X-Axis:** Stops in sequence
- **Y-Axis:** Passenger count
- **Series:** Multiple trips overlaid

#### Revenue vs. Ridership (Scatter Plot)
- **X-Axis:** Ridership count
- **Y-Axis:** Revenue amount
- **Points:** Individual trips
- **Trend line:** Best fit

---

## 4. Financial Dashboard

### Purpose
Revenue analysis and financial performance

### Refresh Rate
Daily

### Key Metrics
- **Total Revenue (MTD)** - Month-to-date total
- **Revenue vs. Budget** - Progress bar
- **Average Transaction Value** - Currency with trend
- **Collection Rate** - Percentage

### Visualizations

#### Revenue by Payment Method (Pie Chart)
- Segments: Cash, Card, Mobile, Pass
- Percentage labels
- Click to drill down

#### Daily Revenue Trend (Combination Chart)
- **Bars:** Daily revenue
- **Line:** 7-day moving average
- **X-Axis:** Last 90 days

#### Route Profitability Matrix (Bubble Chart)
- **X-Axis:** Revenue per KM
- **Y-Axis:** Ridership
- **Bubble Size:** Route distance
- **Color:** Route type

#### Passenger Type Revenue (Stacked Bar)
- **X-Axis:** Routes
- **Y-Axis:** Revenue
- **Stacks:** Adult/Student/Senior/Child

---

## 5. Peak Hours Analysis Dashboard

### Purpose
Identify and analyze demand patterns

### Refresh Rate
Daily

### Key Metrics
- **Peak Morning Hour** - Time with highest ridership
- **Peak Evening Hour** - Time with highest ridership
- **Peak Hour Capacity** - Percentage utilized
- **Off-Peak Utilization** - Percentage

### Visualizations

#### Hourly Demand Heatmap (All Routes)
- **Rows:** Routes
- **Columns:** Hours (6 AM - 10 PM)
- **Color:** Ridership intensity

#### Peak vs. Off-Peak Comparison (Bar Chart)
- **Groups:** Routes
- **Bars:** Peak ridership vs. Off-peak
- **Color:** Differentiate peak periods

#### Weekday Pattern (Line Chart)
- **X-Axis:** Monday to Sunday
- **Y-Axis:** Average ridership
- **Multiple lines:** Different routes

---

## 6. Fleet Utilization Dashboard

### Purpose
Monitor vehicle and driver utilization

### Refresh Rate
Hourly

### Key Metrics
- **Total Fleet Size** - Count by type
- **Vehicles in Service** - Active count
- **Average Trips per Vehicle** - Numeric value
- **Maintenance Due** - Count

### Visualizations

#### Vehicle Utilization (Horizontal Bar Chart)
- **Y-Axis:** Vehicle numbers
- **X-Axis:** Trips completed (last 7 days)
- **Color:** By vehicle type

#### Driver Performance (Table with Sparklines)
| Driver Name | Trips | OTP% | Last 7 Days Trend |
|-------------|-------|------|-------------------|

#### Vehicle Status (Donut Chart)
- Active
- Maintenance
- Retired
- Center: Total count

---

## 7. Stop Activity Dashboard

### Purpose
Analyze passenger activity at stop level

### Refresh Rate
Hourly

### Filters
- Stop selection
- Time range
- Route filter

### Key Metrics (Per Stop)
- **Total Boarding** - Count
- **Total Alighting** - Count
- **Peak Hour Activity** - Time and count
- **Routes Served** - Count

### Visualizations

#### Top 20 Busiest Stops (Bar Chart)
- **X-Axis:** Stop names
- **Y-Axis:** Total activity (boarding + alighting)
- **Color:** By accessibility status

#### Stop Activity Timeline (Area Chart)
- **X-Axis:** Time of day
- **Y-Axis:** Passenger count
- **Areas:** Boarding vs. Alighting

#### Geographic Distribution (Map)
- Bubble markers at stop locations
- Size: Activity volume
- Color: Route density

---

## 8. Predictive Analytics Dashboard

### Purpose
Forecast demand and support planning

### Refresh Rate
Daily

### Key Metrics
- **Tomorrow's Predicted Ridership** - Forecast with confidence
- **Next Week Peak Hours** - Predicted times
- **Recommended Schedule Changes** - Count
- **Capacity Alerts** - Routes needing attention

### Visualizations

#### Demand Forecast (Line Chart with Confidence Band)
- **X-Axis:** Next 30 days
- **Y-Axis:** Predicted ridership
- **Shaded area:** Confidence interval

#### Route Optimization Recommendations (Table)
| Route | Current Freq | Recommended | Impact | Priority |
|-------|--------------|-------------|--------|----------|

#### Historical vs. Predicted (Comparison Chart)
- Actual past data
- Predicted future
- Variance analysis

---

## Dashboard Access Matrix

| Dashboard | Transport Manager | Operations | Finance | Planner |
|-----------|-------------------|------------|---------|---------|
| Executive | ✓ | ✓ | ✓ | ✓ |
| Operations | ✓ | ✓ | - | ✓ |
| Route Performance | ✓ | ✓ | - | ✓ |
| Financial | ✓ | - | ✓ | - |
| Peak Hours | ✓ | ✓ | - | ✓ |
| Fleet Utilization | ✓ | ✓ | - | - |
| Stop Activity | ✓ | ✓ | - | ✓ |
| Predictive | ✓ | - | - | ✓ |

---

## Color Scheme

### Status Colors
- **Green:** On-time, Good performance (> 90%)
- **Yellow:** Warning (70-90%)
- **Orange:** Needs attention (50-70%)
- **Red:** Critical (< 50%)

### Route Type Colors
- **Blue:** Bus routes
- **Red:** Metro lines
- **Green:** Tram routes
- **Purple:** Express services

### Data Visualization
- Primary: #2C3E50 (Dark blue-gray)
- Secondary: #3498DB (Bright blue)
- Success: #27AE60 (Green)
- Warning: #F39C12 (Orange)
- Danger: #E74C3C (Red)

---

## Mobile Responsiveness

All dashboards must be responsive and optimized for:
- Desktop (1920x1080+)
- Tablet (768x1024)
- Mobile (375x667)

### Mobile Priority Views
1. Executive Dashboard - Summary cards
2. Operations Dashboard - Live trip status
3. Route Performance - Key metrics only

---

## Export Capabilities

All dashboards support:
- **PDF Export** - For reports and presentations
- **Excel Export** - Raw data download
- **Email Scheduling** - Automated delivery
- **Share Link** - Shareable dashboard views

---

*Document Version: 1.0*  
*Last Updated: [Date]*