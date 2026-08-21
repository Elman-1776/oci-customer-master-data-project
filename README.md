# Customer Master Data Governance Project (Oracle Cloud Infrastructure)

## Overview
A cloud-based data quality and governance project built on **Oracle Cloud Infrastructure (OCI) Autonomous AI Database**. The project simulates real-world master data management challenges — the kind of work I've done for years in SAP S/4HANA and Salesforce environments (Alcon, Caterpillar) — rebuilt using cloud infrastructure and SQL.

## What This Project Does
- Designs a relational schema (`customers`, `orders`) on a cloud database
- Identifies common master data issues: duplicate records, missing fields, referential integrity violations (orphan records)
- Builds a reusable **data quality summary table** and a **customer quality scoring system** (0–100 scale)
- Delivers **business insights** connecting data quality directly to financial impact — including a "revenue at risk" analysis

## Tech Stack
- Oracle Cloud Infrastructure (OCI) — Autonomous AI Database (Always Free tier)
- SQL (joins, CTEs, window functions, aggregate queries, CASE logic)

## Key Insights Delivered
1. **Customer Ranking** — top customers by revenue using `RANK()` window function
2. **Revenue at Risk** — quantifies how much revenue is tied to customers with incomplete profiles (missing email/phone), framing a data quality issue as a business risk
3. **Regional Performance** — revenue and average order value by country
4. **Data Integrity** — detection of orphan order records with no matching customer

## Files
- `oci_customer_master_data_project.sql` — full SQL script (table creation, sample data, data quality checks, summary tables, business insight queries)

## Background
This project bridges 6 years of master data management experience (SAP S/4HANA, Salesforce, ISO 8000 Master Data Quality Manager certification) with hands-on cloud data engineering skills, as part of a career transition toward Cloud Data Engineering.

**Certifications:** Oracle Cloud Infrastructure Foundations Associate (1Z0-1085) | Microsoft Power BI Data Analyst Associate (PL-300)

## Next Steps
- Visualize `data_quality_summary` and business insights in a dashboard
- Rebuild this project on Microsoft Fabric for a cross-platform comparison
- Pursue Microsoft DP-900 (Azure Data Fundamentals) certification
