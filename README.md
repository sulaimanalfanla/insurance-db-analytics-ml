# Comprehensive Insurance Database Platform & Analytical Feature Store

## 📌 Project Overview
This repository contains the complete enterprise database implementation and data analytics ecosystem. The project models an end-to-end Canadian insurance system, spanning core business operations including customer portals, product management, quotes, underwriting, policy generation, automated billing schedules, claim filing, and audit trails. 

In addition to foundational transactional processing (OLTP), this system maps operational data out into optimized multi-dimensional matrix structures, acting as a clean **Feature Store for Machine Learning** models (Classification, Regression, and Clustering).

---

## 📐 Database Architecture & Design

### Entity-Relationship Diagram (ERD)
The logical and physical connections of this schema are modeled entirely using standard normalization rules. For a complete visual layout of the primary keys, foreign keys, and cardial constraints, please refer directly to the architectural diagram file:
*   `img.png`

### Schema Components
The architecture is structured across 10+ core transactional tables mapped inside InnoDB:
1.  **Core Customer Details:** `customer`, `address` (Supports primary/secondary designations)
2.  **Product & Coverage Rules:** `product`, `coverage`
3.  **Underwriting Cycle:** `quote`, `quote_answer`
4.  **Policy Life-cycle:** `policy` (Implements text-based XML object manipulation), `policy_coverage`
5.  **Billing Ledger:** `payment`, `billing_schedule`
6.  **Claims Management:** `claim`, `claim_document`, `claim_payment`
7.  **System Security:** `user_account`, `audit_log` (Utilizes modern native MySQL `JSON` data types)

---

## 🛠️ Tech Stack & Dependencies
*   **Database Engine:** MySQL Server 8.0+ (InnoDB Engine)
*   **Runtime Environment:** Jupyter Notebook / Anaconda Environment
*   **Programming Language:** Python 3.x
*   **Database Connectors & ORM Drivers:** `mysql-connector-python`, `sqlalchemy`, `pymysql`
*   **Data Science Pipeline Tools:** `pandas`, `numpy`, `matplotlib`

---

## 🚀 Getting Started & Installation

### 1. Database Provisioning & Seed
Execute the SQL structural scripts in order within your preferred environment (e.g., MySQL Workbench or Command Line Client):

*   **Step 1:** Run the Structural DDL (`1. DDL SCRIPT`) to drop/create the database environment, structural constraints, custom triggers, operational stored procedures, and search optimization indices.
*   **Step 2:** Run the Mock DML script (`2. INSERT OPERATIONS`) to populate your server with a baseline of over 280 transaction records tracking realistic Canadian risk provinces (`ON`, `AB`, `BC`, `QC`, etc.).

### 2. Application Connection Setup
Ensure your local Python ecosystem has the essential connectivity drivers installed. Run the configuration directly inside your notebook environment:

```bash
pip install mysql-connector-python sqlalchemy pymysql
