# SauceDemo QA Testing Suite

## Overview
End-to-end testing suite for SauceDemo (Swag Labs) e-commerce application.

## Test Users
| Username | Password | Type |
|---|---|---|
| standard_user | secret_sauce | Normal user |
| locked_out_user | secret_sauce | Locked account |
| problem_user | secret_sauce | Broken UI user |

## Quick Start
```bash
npm install -g newman
newman run postman/saucedemo-collection.json -e postman/saucedemo-env.json
```

## Coverage
| Module | Cases | Priority |
|---|---|---|
| Auth | 5 | Critical |
| Products | 5 | High |
| Cart | 4 | High |
| Checkout | 5 | Critical |
| Order/DB | 3 | High |
| Error | 2 | Medium |