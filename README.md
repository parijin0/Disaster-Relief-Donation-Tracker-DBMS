# Disaster Relief & Donation Tracker (DBMS Project)

This project is a **Database Management System (DBMS)** solution designed to manage and track disaster relief operations efficiently.  
It focuses on handling **donations, relief camps, supplies, beneficiaries, and distributions** using **MySQL**.

---

## Objective

The objective of this project is to design a robust and centralized database that:

- Tracks cash and in-kind donations
- Manages multiple relief camps and their stock
- Records beneficiary information
- Monitors distribution of supplies
- Ensures transparency and avoids duplication of aid

---

## Problem Statement

During disasters, manual handling of donations and relief distribution often leads to:

- Mismanagement of resources  
- Duplicate distributions  
- Lack of accountability  
- Difficulty in generating reports  

This project solves these issues using a structured relational database.

---

## Key Modules / Entities

- Donor
- Relief Camp
- Supply Item
- Beneficiary
- Donation
- Distribution
- Camp Stock

---

## Technologies Used

- **Database:** MySQL  
- **Language:** SQL  

---

## SQL Features Implemented

- DDL (CREATE, ALTER)
- DML (INSERT, UPDATE, DELETE)
- Constraints (PRIMARY KEY, FOREIGN KEY, CHECK, NOT NULL)
- Joins (INNER, LEFT)
- Aggregate Functions (SUM, COUNT, AVG)
- Stored Procedures
- Stored Functions
- Triggers
- Cursors

---

## Sample Functionalities

- Camp-wise donation summary
- Top donors by contribution
- Beneficiaries receiving aid multiple times
- Camp stock shortage detection
- Automatic stock update using triggers

---

## ▶️ How to Run

1.  **Open MySQL:**
    Launch your MySQL command-line client or a tool like MySQL Workbench.
    
2.  **Run the SQL file:**
    Import the database structure and data by running:
    ```sql
    SOURCE schema.sql;
    ```
3.  **Execute Queries:**
    Run the provided SQL scripts, stored procedures, and triggers to view the results and verify database functionality.

---

## 👩‍💻 Authors

* **Pari Jindal** (2401030147)
* **Kopal Kashyap** (2401030160)
* **Malya Khajuria** (2401030158)

---

## 🏫 Course Details

**Database Management Systems (DBMS)** Jaypee Institute of Information Technology, Noida

---