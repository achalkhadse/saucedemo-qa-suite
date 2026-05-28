
# 🧪 SauceDemo — QA Test Plan
 
> **Project:** SauceDemo (Swag Labs) E-Commerce Testing  
> **Version:** 1.0 | **Date:** 2025-01-15 | **Author:** Achal Khadse  
> **App URL:** https://www.saucedemo.com
 
---
 
## 📋 Table of Contents
 
1. [Introduction](#introduction)
2. [Scope](#scope)
3. [Test Environment](#test-environment)
4. [Test Cases](#test-cases)
5. [Coverage Summary](#coverage-summary)
6. [Entry / Exit Criteria](#entry--exit-criteria)
7. [Risks & Mitigations](#risks--mitigations)
8. [Sign-Off](#sign-off)
---
 
## 1. Introduction
 
This test plan defines the QA strategy for validating the **SauceDemo** e-commerce application. It covers authentication, product catalog, cart operations, checkout flow, database integrity, and error handling.
 
**Testing will be performed using:**
 
| Tool | Purpose |
|------|---------|
| **Postman** | API request collection with test assertions |
| **Newman CLI** | Headless collection runner for CI/CD |
| **SQL** | Database validation for orders and inventory |
| **Manual UI** | BDD-style test cases in Given/When/Then format |
 
---
 
## 2. Scope
 
### ✅ In Scope
 
- User authentication (login, logout, session management, locked accounts)
- Product catalog (listing, sorting, filtering, detail views)
- Cart operations (add, remove, persistence, badge count)
- Checkout flow (information step, overview, completion, order confirmation)
- Database validation (order totals, inventory consistency, orphaned records)
- Error handling (empty fields, invalid credentials, unauthorized access)

### ❌ Out of Scope
 
- Performance / load testing
- Accessibility testing (WCAG)
- Mobile responsive testing
- Cross-browser visual regression
---
 
## 3. Test Environment
 
| Item | Value |
|------|-------|
| **Application URL** | https://www.saucedemo.com |
| **Valid User** | `standard_user` / `secret_sauce` |
| **Locked User** | `locked_out_user` / `secret_sauce` |
| **Problem User** | `problem_user` / `secret_sauce` |
| **Browser** | Chrome 121+, Firefox 122+ |
| **OS** | Windows 11 / macOS Sonoma |
| **Database** | PostgreSQL 15 (for SQL validation) |
 
---
 
## 4. Test Cases
 
---
 
### 🔐 4.1 Auth
 
---
 
#### TC-001 — Valid user login with correct credentials
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Positive |
 
**Given:** User is on the SauceDemo login page with valid credentials (`standard_user` / `secret_sauce`)  
**When:** User enters username and password and clicks **"Login"**  
**Then:** User is redirected to `/inventory` and the cart icon is visible in the header
 
---
 
#### TC-002 — Login with invalid username
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Negative |
 
**Given:** User is on the login page and enters an invalid username with any password  
**When:** User clicks **"Login"**  
**Then:** Error message displayed — *"Epic sadface: Username and password do not match any user in this service"* — user remains on login page
 
---
 
#### TC-003 — Login with invalid password
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Negative |
 
**Given:** User enters valid username `standard_user` but wrong password `wrong_password`  
**When:** User clicks **"Login"**  
**Then:** Error message about mismatched credentials is displayed, no session is created
 
---
 
#### TC-004 — Login with locked out user account
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Negative |
 
**Given:** User attempts login with `locked_out_user` / `secret_sauce`  
**When:** User clicks **"Login"**  
**Then:** Error message — *"Epic sadface: Sorry, this user has been locked out."* — access is denied
 
---
 
#### TC-005 — Login with empty fields
 
| Priority | Type |
|----------|------|
| 🟠 High | Negative |
 
**Given:** User is on the login page with both username and password fields empty  
**When:** User clicks **"Login"**  
**Then:** Error message — *"Epic sadface: Username is required"* — is displayed
 
---
 
### 🛍️ 4.2 Products
 
---
 
#### TC-006 — Product list displays all 6 items after login
 
| Priority | Type |
|----------|------|
| 🟠 High | Positive |
 
**Given:** User has successfully logged in and is on the inventory page  
**When:** User views the product listing  
**Then:** Exactly **6 products** are displayed, each with name, description, price, and image
 
---
 
#### TC-007 — Sort products by Name (A to Z)
 
| Priority | Type |
|----------|------|
| 🟡 Medium | Positive |
 
**Given:** User is on the inventory page with products displayed  
**When:** User selects **"Name (A to Z)"** from the sort dropdown  
**Then:** Products are reordered alphabetically in ascending order
 
---
 
#### TC-008 — Sort products by Name (Z to A)
 
| Priority | Type |
|----------|------|
| 🟡 Medium | Positive |
 
**Given:** User is on the inventory page with products displayed  
**When:** User selects **"Name (Z to A)"** from the sort dropdown  
**Then:** Products are reordered alphabetically in descending order
 
---
 
#### TC-009 — Sort products by Price (low to high)
 
| Priority | Type |
|----------|------|
| 🟡 Medium | Positive |
 
**Given:** User is on the inventory page  
**When:** User selects **"Price (low to high)"** from the sort dropdown  
**Then:** Products are reordered by price in ascending numerical order
 
---
 
#### TC-010 — Sort products by Price (high to low)
 
| Priority | Type |
|----------|------|
| 🟡 Medium | Positive |
 
**Given:** User is on the inventory page  
**When:** User selects **"Price (high to low)"** from the sort dropdown  
**Then:** Products are reordered by price in descending numerical order
 
---
 
### 🛒 4.3 Cart
 
---
 
#### TC-011 — Add single item to cart
 
| Priority | Type |
|----------|------|
| 🟠 High | Positive |
 
**Given:** User is on the inventory page and no items are in the cart  
**When:** User clicks **"Add to cart"** button on any product  
**Then:** Cart badge shows **"1"**, button text changes to **"Remove"**, and item is stored in cart
 
---
 
#### TC-012 — Add multiple items to cart
 
| Priority | Type |
|----------|------|
| 🟠 High | Positive |
 
**Given:** User is on the inventory page  
**When:** User clicks **"Add to cart"** on 3 different products  
**Then:** Cart badge shows **"3"**, all 3 buttons change to **"Remove"**
 
---
 
#### TC-013 — Remove item from cart
 
| Priority | Type |
|----------|------|
| 🟠 High | Positive |
 
**Given:** User has 1 item in the cart and is on the inventory page  
**When:** User clicks **"Remove"** on that product  
**Then:** Cart badge shows **"0"** (or disappears), button reverts to **"Add to cart"**
 
---
 
#### TC-014 — Cart persists after page navigation
 
| Priority | Type |
|----------|------|
| 🟡 Medium | Positive |
 
**Given:** User has added 2 items to cart  
**When:** User navigates away from inventory page and returns  
**Then:** Cart badge still shows **"2"** and cart contents are unchanged
 
---
 
### 💳 4.4 Checkout
 
---
 
#### TC-015 — Complete checkout flow — happy path
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Positive |
 
**Given:** User has at least 1 item in cart and is on the cart page  
**When:** User clicks **"Checkout"** → fills in first name, last name, postal code → clicks **"Continue"** → clicks **"Finish"**  
**Then:** Order confirmation page is displayed with **"Thank you for your order!"** message and order number
 
---
 
#### TC-016 — Checkout with empty first name
 
| Priority | Type |
|----------|------|
| 🟠 High | Negative |
 
**Given:** User is on the checkout information step  
**When:** User leaves first name empty and clicks **"Continue"**  
**Then:** Error message — *"Error: First Name is required"* — is displayed
 
---
 
#### TC-017 — Checkout with empty last name
 
| Priority | Type |
|----------|------|
| 🟠 High | Negative |
 
**Given:** User is on the checkout information step  
**When:** User leaves last name empty and clicks **"Continue"**  
**Then:** Error message — *"Error: Last Name is required"* — is displayed
 
---
 
#### TC-018 — Checkout with empty postal code
 
| Priority | Type |
|----------|------|
| 🟠 High | Negative |
 
**Given:** User is on the checkout information step  
**When:** User leaves postal code empty and clicks **"Continue"**  
**Then:** Error message — *"Error: Postal Code is required"* — is displayed
 
---
 
#### TC-019 — Order total calculation accuracy
 
| Priority | Type |
|----------|------|
| 🔴 Critical | Positive |
 
**Given:** User has items in cart and reaches checkout overview step  
**When:** User views the order summary  
**Then:** Item total + tax = total. Tax is calculated as **8% of item total**. Values match cart contents exactly
 
---
 
### 🗄️ 4.5 Order / Database Validation
 
---
 
#### TC-020 — Order total matches database record
 
| Priority | Type |
|----------|------|
| 🟠 High | DB Validation |
 
**Given:** A completed order exists in the database  
**When:** Query compares `orders.total` with `SUM(order_items.line_total)`  
**Then:** Values match exactly (within **0.01 tolerance** for floating point)
 
---
 
#### TC-021 — No negative inventory after order fulfillment
 
| Priority | Type |
|----------|------|
| 🟠 High | DB Validation |
 
**Given:** Orders have been fulfilled and `stock_qty` has been decremented  
**When:** Query checks `products.stock_qty`  
**Then:** No product has `stock_qty < 0`
 
---
 
#### TC-022 — No orphaned order items
 
| Priority | Type |
|----------|------|
| 🟡 Medium | DB Validation |
 
**Given:** Database has `orders`, `products`, and `order_items` tables  
**When:** Query checks for `order_items` with missing product or order references  
**Then:** Zero orphaned records found
 
---
 
### ⚠️ 4.6 Error Handling
 
---
 
#### TC-023 — Access inventory page without authentication
 
| Priority | Type |
|----------|------|
| 🟠 High | Negative |
 
**Given:** User is not logged in  
**When:** User attempts to navigate directly to `/inventory` URL  
**Then:** User is redirected to the login page and cannot access inventory
 
---
 
#### TC-024 — Session invalidation after logout
 
| Priority | Type |
|----------|------|
| 🟠 High | Positive |
 
**Given:** User is logged in and on the inventory page  
**When:** User clicks the hamburger menu and selects **"Logout"**  
**Then:** User is redirected to login page, pressing browser back button does **not** return to inventory
 
---
 
## 5. Coverage Summary
 
| Module | Cases | 🔴 Critical | 🟠 High | 🟡 Medium | 🟢 Low |
|--------|-------|------------|--------|----------|-------|
| Auth | 5 | 3 | 1 | 0 | 0 |
| Products | 5 | 0 | 1 | 4 | 0 |
| Cart | 4 | 0 | 2 | 1 | 0 |
| Checkout | 5 | 2 | 2 | 0 | 0 |
| Order/DB | 3 | 0 | 2 | 1 | 0 |
| Error | 2 | 0 | 2 | 0 | 0 |
| **Total** | **24** | **5** | **10** | **6** | **0** |
 
---
 
## 6. Entry / Exit Criteria
 
### ✅ Entry Criteria
 
- SauceDemo is accessible and stable
- Test accounts are available (`standard_user`, `locked_out_user`, `problem_user`)
- Postman is installed and collection is imported
- Newman CLI is installed for CI/CD execution
- Database access is available for SQL validation
### 🏁 Exit Criteria
 
- All 24 test cases have been executed
- 100% of Critical and High priority tests pass
- All defects are logged in `bug-log.md` with severity and reproduction steps
- Newman HTML report generated
- SQL validation queries return zero unexpected results
- Test summary report reviewed and approved
---
 
## 7. Risks & Mitigations
 
| Risk | Impact | Mitigation |
|------|--------|-----------|
| SauceDemo is a demo app with known issues | False positives | Document known behaviors (e.g. `problem_user` broken images) |
| No official public REST API | API tests need adjustment | Use UI-observed endpoints, mark as simulated |
| Floating point precision in price calculations | Tax/total mismatch | Use tolerance-based assertions (0.01 delta) |
| Demo app may change without notice | Tests break | Version-lock test plan, date-stamp each execution |
 
---
 
## 8. Sign-Off
 
| Role | Name |
|------|------|
| QA Engineer | Achal Khadse |
 
---
 
*Generated for SauceDemo QA Testing Suite — github.com/achalkhadse/saucedemo-qa-suite*