# Airline Reservation System

A BS Information Technology database project built with Python Flask and MySQL at the University of Sargodha. It runs locally.

Live demo: https://airline-reservation-system-production-dedaed15.up.railway.app

## Technologies Used

- Python, Flask
- MySQL (via MySQL Connector/Python)
- HTML, CSS, JavaScript
- python-dotenv

## Local Setup

1. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Import the database schema into MySQL:
   - Import `database/airline_reservation_system.sql` using MySQL Workbench or the `mysql` CLI.

3. Configure environment variables:
   - Copy `.env.example` to `.env` and fill in your values:
     ```env
     FLASK_SECRET_KEY=your_secret_key
     MYSQL_PASSWORD=your_mysql_password
     ```

4. Run the application:
   ```bash
   python app.py
   ```
