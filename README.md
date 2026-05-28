# SauceDemo QA Testing Suite
 
End-to-end testing suite for [SauceDemo](https://www.saucedemo.com) (Swag Labs) e-commerce application. Covers API testing via Postman/Newman, database validation via SQL, and a comprehensive test plan with BDD-style test cases.
 
## Repository Structure
 
```
saucedemo-qa-suite/
├── test-plan.md                    # Full test plan with 24 GWT test cases
├── postman/
│   ├── saucedemo-collection.json   # Import into Postman
│   └── saucedemo-env.json          # Environment variables
├── sql/
│   ├── schema.sql                  # Database table definitions
│   └── validation-checks.sql       # 8 order + inventory validation queries
├── .github/workflows/
│   └── api-tests.yml               # CI/CD Newman runner
├── docs/
│   └── bug-log.md                  # JIRA-style bug log
├── reports/                        # Generated test reports (gitignored)
├── README.md
└── .gitignore
```
 
 ## Tools & Technologies

* Postman
* Newman
* SQL
* GitHub Actions
* REST API Testing
* Manual Testing

## Quick Start
 
### Run API Tests with Newman
 
```bash
# Install Newman
npm install -g newman newman-reporter-html
 
# Run the collection
newman run postman/saucedemo-collection.json ^
  -e postman/saucedemo-env.json ^
  --reporters cli,html ^
  --reporter-html-export reports/report.html
```
 
### Run SQL Validation
 
```bash
# Create tables
psql -d saucedemo_db -f sql/schema.sql
 
# Run validation checks (should return 0 rows on each query)
psql -d saucedemo_db -f sql/validation-checks.sql
```
 
### Import into Postman
 
1. Open Postman
2. Click **Import** → select `postman/saucedemo-collection.json`
3. Click **Import** → select `postman/saucedemo-env.json`
4. Select "SauceDemo Environment" from the environment dropdown
5. Run requests individually or use the Runner
## Test Coverage
 
| Module       | Cases | Critical | High | Medium |
|-------------|-------|----------|------|--------|
| Auth        | 5     | 3        | 1    | 0      |
| Products    | 5     | 0        | 1    | 4      |
| Cart        | 4     | 0        | 2    | 1      |
| Checkout    | 5     | 2        | 2    | 0      |
| Order/DB    | 3     | 0        | 2    | 1      |
| Error       | 2     | 0        | 2    | 0      |
| **Total**   | **24**| **5**    | **10**| **6**  |
 
## Bug Tracking
 
See [docs/bug-log.md](docs/bug-log.md) for the full defect log with severity levels, reproduction steps, and resolution status.
 
## CI/CD
 
GitHub Actions workflow runs Newman on every push to `main` and `develop` branches. HTML and JUnit reports are uploaded as artifacts.
 
## Target Application
 
| Item    | Value                              |
|---------|------------------------------------|
| URL     | https://www.saucedemo.com          |
| Users   | standard_user / secret_sauce       |
|         | locked_out_user / secret_sauce     |
|         | problem_user / secret_sauce        |
 
## Author

Achal Khadse  
QA Testing Portfolio Project  
2026