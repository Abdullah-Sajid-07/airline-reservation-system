# Airline Reservation System

[![Live Demo](https://img.shields.io/badge/Live-Demo-blue?style=for-the-badge)](https://agent-6b145dd5df986--airline-reservation-project.netlify.app/)

**View the live website:** https://agent-6b145dd5df986--airline-reservation-project.netlify.app/

A web-based Airline Reservation System developed as a BS Information Technology Database Management System project at the University of Sargodha.

The application uses Python Flask for the backend and MySQL for database management.

## Features

- Airline and airport database management
- Aircraft and flight records
- Passenger information management
- Reservation and payment records
- Relational database with primary and foreign keys
- SQL queries for flight and reservation data
- Responsive web interface

## Technologies Used

- **Backend:** Python, Flask
- **Database:** MySQL
- **Frontend:** HTML, CSS, JavaScript
- **Database Connector:** MySQL Connector/Python
- **Environment Configuration:** python-dotenv

## Project Structure

```text
Airline Reservation System/
│
├── app.py
├── requirements.txt
├── .gitignore
│
├── database/
│   └── airline_reservation_system.sql
│
├── static/
│   └── img/
│       └── hero.jpg
│
└── templates/
    └── index.html
```

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/Abdullah-Sajid-07/airline-reservation-system.git
cd airline-reservation-system
```

### 2. Install dependencies

```bash
pip install -r requirements.txt
```

### 3. Set up the database

- Open MySQL Workbench.
- Import `database/airline_reservation_system.sql`.
- Execute the SQL script to create the database and tables.

### 4. Configure environment variables

Create a `.env` file in the project root directory:

```env
MYSQL_PASSWORD=your_mysql_password
FLASK_SECRET_KEY=your_secret_key
```

Replace the values with your own local credentials.

**Important:** Never upload your `.env` file or expose your database credentials publicly.

### 5. Run the application

```bash
python app.py
```

Open your browser and visit:

```text
http://127.0.0.1:5000
```

## Database

The MySQL database includes relational tables for:

- Airline
- Airport
- Aircraft
- Flight
- Passenger
- Reservation
- Payment

The SQL script also includes sample data, relationships, constraints, queries and a booking summary view.

## Developer

**Abdullah Sajid**

BS Information Technology Student  
University of Sargodha, Pakistan

[GitHub Profile](https://github.com/Abdullah-Sajid-07)

---

*This project was developed for academic learning and practical experience with Python, Flask and relational database management.*
