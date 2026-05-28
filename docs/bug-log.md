# Bug Log — SauceDemo QA
 
**Last Updated:** 2026-05-28
 
---
 
## Summary
 
| Status      | Count |
|-------------|-------|
| Open        | 3     |
| In Progress | 1     |
| Fixed       | 1     |
| Closed      | 1     |
| **Total**   | **6** |
 
---
 
## Bug List
 
| ID     | Title                                                  | Severity | Status      | Module   | Date       |
|--------|--------------------------------------------------------|----------|-------------|----------|------------|
| BUG-001| Locked user returns 401 instead of 403 on API login    | Critical | Open        | Auth     | 2025-01-15 |
| BUG-002| Cart badge not updating after API-side cart add        | Major    | Open        | Cart     | 2025-01-15 |
| BUG-003| Tax calculation rounds incorrectly for price combos    | Critical | In Progress | Checkout | 2025-01-14 |
| BUG-004| problem_user sees corrupted/missing product images     | Minor    | Open        | Products | 2025-01-14 |
| BUG-005| Sort dropdown resets after adding item to cart         | Minor    | Fixed       | Products | 2025-01-12 |
| BUG-006| Back button after logout bypasses session invalidation | Major    | Closed      | Auth     | 2025-01-10 |
 
---
 
## BUG-001: Locked user returns 401 instead of 403 on API login
 
**Severity:** Critical
**Status:** Open
**Module:** Auth
**Reporter:** Achal Khadse
**Date:** 2025-01-15
 
### Environment
Chrome 121 / macOS Sonoma — SauceDemo production
 
### Steps to Reproduce
1. Send POST request to login endpoint with body: `{"username":"locked_out_user","password":"secret_sauce"}`
2. Observe the HTTP response status code
### Expected Result
HTTP 403 Forbidden with error message "Sorry, this user has been locked out."
 
### Actual Result
HTTP 401 Unauthorized with generic credential error. The locked status is not distinguished from a wrong password response.
 
### Notes
Security concern — locked accounts should return a distinct error code (403) to allow account lockout monitoring and alerting. The UI correctly shows the locked message, but the API does not.
 
---
 
## BUG-002: Cart badge not updating after API-side cart add
 
**Severity:** Major
**Status:** Open
**Module:** Cart
**Reporter:** Achal Khadse
**Date:** 2025-01-15
 
### Environment
Firefox 122 / Windows 11
 
### Steps to Reproduce
1. Log in to SauceDemo via the UI as standard_user
2. Using an API tool (Postman/curl), send a POST request to add an item to this user's cart
3. Go back to the browser and refresh the page
4. Observe the cart badge in the top-right corner
### Expected Result
Cart badge reflects the item that was added via API
 
### Actual Result
Cart badge shows 0. The UI does not reconcile cart state with the backend on page load. Suggests client-side-only cart management.
 
### Notes
This means the UI cart and API cart are separate systems. If a user adds items via API, the UI will not show them.
 
---
 
## BUG-003: Tax calculation rounds incorrectly for certain price combinations
 
**Severity:** Critical
**Status:** In Progress
**Module:** Checkout
**Reporter:** Achal Khadse
**Date:** 2025-01-14
 
### Environment
Safari 17.2 / macOS Sonoma
 
### Steps to Reproduce
1. Log in as standard_user
2. Add "Sauce Labs Fleece Jacket" ($49.99) to cart
3. Add "Test.allTheThings() T-Shirt" ($15.99) to cart
4. Proceed to checkout, fill in information, continue to overview
5. Observe the tax calculation: item total = $65.98, expected tax = $65.98 × 0.08 = $5.2784
### Expected Result
Tax = $5.28 (standard round-half-up to 2 decimal places). Total = $71.26.
 
### Actual Result
Tax displays as $5.27 (floor/truncation rounding). Total is $71.25 — off by $0.01.
 
### Notes
Floating point precision issue. The SQL validation check #1 (order total accuracy) would flag this discrepancy. Affects financial accuracy. Issue documented for future fix and regression testing.
 
---
 
## BUG-004: problem_user sees corrupted/missing product images
 
**Severity:** Minor
**Status:** Open
**Module:** Products
**Reporter:** Achal Khadse
**Date:** 2025-01-14
 
### Environment
All browsers — SauceDemo production
 
### Steps to Reproduce
1. Log in as problem_user / secret_sauce
2. View the inventory page
3. Observe product images
### Expected Result
All 6 product images load correctly
 
### Actual Result
Some product images are replaced with a corrupted/placeholder image URL
 
### Notes
Low priority — problem_user is a dedicated test account designed to have issues. However, this behavior should be documented in the test plan to avoid false positive bug reports during testing.
 
---
 
## BUG-005: Sort dropdown resets after adding item to cart
 
**Severity:** Minor
**Status:** Fixed
**Module:** Products
**Reporter:** Achal Khadse
**Date:** 2025-01-12
 
### Environment
Chrome 120 / Ubuntu 22.04
 
### Steps to Reproduce
1. Log in and go to inventory page
2. Change sort dropdown to "Price (high to low)"
3. Click "Add to cart" on any product
4. Observe the sort order of the product list
### Expected Result
Sort order persists after the add-to-cart action
 
### Actual Result
Sort resets to default "Name (A to Z)" after clicking Add to cart
 
### Notes
Issue resolved in latest application update. Regression test added to TC-012 to catch future occurrences.
 
---
 
## BUG-006: Back button after logout bypasses session invalidation
 
**Severity:** Major
**Status:** Closed
**Module:** Auth
**Reporter:** Achal Khadse
**Date:** 2025-01-10
 
### Environment
Chrome 121 / macOS Sonoma
 
### Steps to Reproduce
1. Log in as standard_user
2. Navigate to the inventory page
3. Click the hamburger menu → "Logout"
4. Press the browser back button
### Expected Result
User stays on the login page. The session is invalidated and cached pages are not accessible.
 
### Actual Result
Previously, the back button would show the cached inventory page even though the session was destroyed. This allowed viewing (but not interacting with) protected pages after logout.
 
### Notes
Fixed by adding Cache-Control: no-store headers on protected routes. Verified in regression test TC-024. Closed after confirmed fix.