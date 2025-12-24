# Public Transport Demand Prediction

## Project Overview

This PL/SQL database project analyzes public transportation ridership patterns and peak hours to optimize route planning and resource allocation. By leveraging comprehensive data analysis and business intelligence, the system provides actionable insights for improving public transport efficiency and passenger satisfaction.

---

## Student Information

**Name:** [Your Name Here]  
**Student ID:** [Your ID Here]  
**Course:** [Course Code/Name]  
**Semester:** [Semester/Year]

---

## Problem Statement

Public transport systems often struggle with inefficient route planning and resource allocation due to inadequate understanding of ridership patterns and demand fluctuations. Without data-driven insights into peak hours, high-traffic routes, and passenger behavior, transit authorities face challenges in optimizing schedules, reducing operational costs, and improving service quality. This project addresses these challenges by building a comprehensive database system that captures, analyzes, and visualizes ridership data to enable informed decision-making for route optimization.

---

## Key Objectives

1. **Design and implement a normalized relational database** to store public transport operational data including routes, vehicles, stops, ridership, and schedules

2. **Develop advanced PL/SQL components** including stored procedures, functions, triggers, and packages for data processing and business logic automation

3. **Analyze ridership patterns** to identify peak hours, high-demand routes, and underutilized services across different time periods and locations

4. **Implement audit and monitoring mechanisms** using triggers and logging to track database changes and ensure data integrity

5. **Create analytical queries and views** that provide actionable insights for route optimization and resource allocation decisions

6. **Generate business intelligence reports** with KPIs such as route efficiency, occupancy rates, revenue per route, and demand forecasting metrics

7. **Demonstrate Oracle Enterprise Manager (OEM) monitoring** capabilities for database performance and health tracking

---

## Technology Stack

- **Database:** Oracle Database (19c or higher recommended)
- **Language:** PL/SQL
- **Tools:** 
  - Oracle SQL Developer
  - Oracle Enterprise Manager (OEM)
  - SQL*Plus
- **Version Control:** Git & GitHub

---

## Repository Structure

```
project-repo/
├── README.md                          # This file - project overview
├── database/
│   ├── scripts/                       # All database creation scripts
│   │   ├── 01_create_tables.sql      # Table definitions
│   │   ├── 02_insert_data.sql        # Sample data insertion
│   │   ├── 03_procedures.sql         # Stored procedures
│   │   ├── 04_functions.sql          # User-defined functions
│   │   ├── 05_triggers.sql           # Database triggers
│   │   ├── 06_packages.sql           # PL/SQL packages
│   │   └── 07_views.sql              # Views and materialized views
│   └── documentation/                 # Database-specific docs
├── queries/
│   ├── data_retrieval.sql            # Basic data queries
│   ├── analytics_queries.sql         # Analytical queries for insights
│   └── audit_queries.sql             # Audit trail queries
├── business_intelligence/
│   ├── bi_requirements.md            # BI requirements document
│   ├── dashboards.md                 # Dashboard specifications
│   └── kpi_definitions.md            # KPI definitions and calculations
├── screenshots/
│   ├── oem_monitoring/               # OEM screenshots
│   ├── database_objects/             # Database object screenshots
│   └── test_results/                 # Query results and testing
└── documentation/
    ├── data_dictionary.md            # Complete data dictionary
    ├── architecture.md               # System architecture
    └── design_decisions.md           # Design rationale and decisions
```

---

## Quick Start Instructions

### Prerequisites

- Oracle Database 19c or higher installed and running
- Oracle SQL Developer or SQL*Plus
- Basic knowledge of SQL and PL/SQL
- Git (for cloning the repository)

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/[your-username]/public-transport-demand-prediction.git
   cd public-transport-demand-prediction
   ```

2. **Connect to your Oracle database**
   ```bash
   sqlplus username/password@database
   ```

3. **Execute database scripts in order**
   ```sql
   @database/scripts/01_create_tables.sql
   @database/scripts/02_insert_data.sql
   @database/scripts/03_procedures.sql
   @database/scripts/04_functions.sql
   @database/scripts/05_triggers.sql
   @database/scripts/06_packages.sql
   @database/scripts/07_views.sql
   ```

4. **Verify installation**
   ```sql
   -- Check if all tables are created
   SELECT table_name FROM user_tables;
   
   -- Check if all procedures are compiled
   SELECT object_name, object_type, status 
   FROM user_objects 
   WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'TRIGGER');
   ```

5. **Run sample analytical queries**
   ```sql
   @queries/analytics_queries.sql
   ```

### Running Analytical Queries

Navigate to the `queries/` directory and execute queries based on your needs:

- **Data Retrieval:** `@queries/data_retrieval.sql`
- **Analytics:** `@queries/analytics_queries.sql`
- **Audit Logs:** `@queries/audit_queries.sql`

---

## Key Features

### Database Components

- **normalized tables** storing routes, vehicles, stops, schedules, ridership, and operational data
- **Stored procedures** for business logic automation (e.g., calculating route efficiency, generating reports)
- **Triggers** for audit logging, data validation, and automatic updates
- **Functions** for complex calculations (e.g., peak hour detection, demand forecasting)
- **Packages** for organizing related procedures and functions
- **Views** for simplified data access and reporting

### Business Intelligence

- **Peak Hour Analysis:** Identify busiest times for each route and stop
- **Route Optimization:** Analyze underutilized and high-demand routes
- **Occupancy Tracking:** Monitor vehicle capacity utilization
- **Revenue Analysis:** Calculate revenue per route and per time period
- **Trend Analysis:** Historical ridership trends and forecasting

### Monitoring & Auditing

- **Comprehensive audit trails** tracking all data modifications
- **OEM monitoring** for database performance metrics
- **Data integrity constraints** ensuring data quality
- **Error handling** in all PL/SQL components

---

## Documentation

Comprehensive documentation is available in the following files:

- **[Data Dictionary](documentation/data_dictionary.md)** - Complete description of all database tables, columns, and relationships
- **[Architecture Document](documentation/architecture.md)** - System design, ER diagrams, and database schema
- **[Design Decisions](documentation/design_decisions.md)** - Rationale behind key technical choices
- **[BI Requirements](business_intelligence/bi_requirements.md)** - Business intelligence needs and specifications
- **[KPI Definitions](business_intelligence/kpi_definitions.md)** - Key Performance Indicators and calculation methods
- **[Dashboard Specifications](business_intelligence/dashboards.md)** - Dashboard layouts and visualizations

---

## Testing

All PL/SQL components have been tested with sample data. Test results and screenshots are available in the `screenshots/test_results/` directory.

---


## Contributing

This is an academic project. For questions or suggestions, please contact [Your Email].

---

## Acknowledgments

- Oracle Documentation for PL/SQL best practices
- Public transport datasets for inspiration and modeling
- Course instructors and peers for guidance and feedback

---

## Contact

**Student:** [Your Name]  
**Email:** [Your Email]  
**GitHub:** [Your GitHub Profile]  
**Project Repository:** [Repository URL]

---
