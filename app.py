import os
from dotenv import load_dotenv
from flask import Flask, render_template, request, redirect, url_for, flash
import mysql.connector
from mysql.connector import Error

load_dotenv()

app = Flask(__name__)
app.secret_key = os.environ.get("FLASK_SECRET_KEY", "dev-local-change-me")

DB_CONFIG = {
    "host": os.environ.get("MYSQLHOST") or os.environ.get("DB_HOST", "localhost"),
    "port": int(os.environ.get("MYSQLPORT") or os.environ.get("DB_PORT", 3306)),
    "user": os.environ.get("MYSQLUSER") or os.environ.get("DB_USER", "root"),
    "password": os.environ.get("MYSQLPASSWORD") or os.environ.get("MYSQL_PASSWORD", ""),
    "database": os.environ.get("MYSQLDATABASE") or os.environ.get("DB_NAME", "airline_reservation"),
}


def get_db():
    return mysql.connector.connect(**DB_CONFIG)


@app.route("/")
def index():
    conn = None
    cursor = None
    try:
        conn = get_db()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT f.flight_id, f.flight_no,
                   o.city AS origin_city, d.city AS dest_city,
                   f.departure_time, f.base_price, f.status,
                   a.total_seats,
                   COUNT(r.reservation_id) AS booked_seats,
                   (a.total_seats - COUNT(r.reservation_id)) AS available_seats
            FROM flight f
            JOIN airport o ON f.origin_id = o.airport_id
            JOIN airport d ON f.destination_id = d.airport_id
            JOIN aircraft a ON f.aircraft_id = a.aircraft_id
            LEFT JOIN reservation r
                   ON r.flight_id = f.flight_id AND r.status <> 'Cancelled'
            GROUP BY f.flight_id, f.flight_no, o.city, d.city,
                     f.departure_time, f.base_price, f.status, a.total_seats
            ORDER BY f.departure_time
        """)
        flights = cursor.fetchall()

        cursor.execute("""
            SELECT passenger_id,
                   CONCAT(first_name, ' ', last_name, ' (', cnic_passport, ')') AS label
            FROM passenger
            ORDER BY first_name
        """)
        passengers = cursor.fetchall()

        cursor.execute("""
            SELECT b.reservation_id, b.passenger, b.flight_no,
                   b.seat_no, r.travel_class, r.status AS booking_status,
                   b.amount, b.payment_status
            FROM booking_summary b
            JOIN reservation r ON b.reservation_id = r.reservation_id
            ORDER BY b.reservation_id DESC
        """)
        bookings = cursor.fetchall()

        cursor.execute("""
            SELECT COALESCE(SUM(amount), 0) AS total_revenue
            FROM payment
            WHERE payment_status = 'Paid'
        """)
        total_revenue = cursor.fetchone()["total_revenue"]

        return render_template(
            "index.html",
            flights=flights,
            passengers=passengers,
            bookings=bookings,
            total_revenue=total_revenue,
        )
    except Error as err:
        app.logger.error("Database connection error: %s", err)
        if app.debug:
            return f"<h3>Database Connection Error:</h3><pre>{err}</pre>", 500
        return "<h3>Database temporarily unavailable. Please try again shortly.</h3>", 500
    finally:
        if cursor:
            cursor.close()
        if conn and conn.is_connected():
            conn.close()


@app.route("/add-passenger", methods=["POST"])
def add_passenger():
    conn = None
    cursor = None
    try:
        conn = get_db()
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO passenger
                (first_name, last_name, cnic_passport, email, phone, date_of_birth, gender)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            """,
            (
                request.form["first_name"].strip(),
                request.form["last_name"].strip(),
                request.form["cnic_passport"].strip(),
                request.form["email"].strip() or None,
                request.form["phone"].strip() or None,
                request.form["date_of_birth"] or None,
                request.form["gender"] or None,
            ),
        )
        conn.commit()
        flash("Passenger added successfully!", "success")
    except Error as err:
        if conn:
            conn.rollback()
        flash(f"Could not add passenger: {err.msg}", "danger")
    finally:
        if cursor:
            cursor.close()
        if conn and conn.is_connected():
            conn.close()
    return redirect(url_for("index"))


@app.route("/book-seat", methods=["POST"])
def book_seat():
    conn = None
    cursor = None
    try:
        passenger_id = int(request.form["passenger_id"])
        flight_id = int(request.form["flight_id"])
        seat_no = request.form["seat_no"].strip().upper()
        travel_class = request.form["travel_class"]
        payment_method = request.form["payment_method"]

        conn = get_db()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT base_price FROM flight WHERE flight_id = %s", (flight_id,))
        flight_row = cursor.fetchone()
        if not flight_row:
            flash("Selected flight not found.", "danger")
            return redirect(url_for("index"))

        multiplier = {"Economy": 1.0, "Business": 1.6, "First": 2.2}.get(travel_class, 1.0)
        amount = round(float(flight_row["base_price"]) * multiplier, 2)

        cursor.execute(
            """
            INSERT INTO reservation (passenger_id, flight_id, seat_no, travel_class, status)
            VALUES (%s, %s, %s, %s, 'Confirmed')
            """,
            (passenger_id, flight_id, seat_no, travel_class),
        )
        reservation_id = cursor.lastrowid

        cursor.execute(
            """
            INSERT INTO payment (reservation_id, amount, payment_method, payment_status)
            VALUES (%s, %s, %s, 'Paid')
            """,
            (reservation_id, amount, payment_method),
        )

        conn.commit()
        flash(f"Seat {seat_no} booked! Ticket amount: PKR {amount:,.2f}", "success")
    except Error as err:
        if conn:
            conn.rollback()
        flash(f"Booking failed: {err.msg}", "danger")
    finally:
        if cursor:
            cursor.close()
        if conn and conn.is_connected():
            conn.close()
    return redirect(url_for("index"))


@app.route("/cancel/<int:reservation_id>", methods=["POST"])
def cancel_booking(reservation_id):
    conn = None
    cursor = None
    try:
        conn = get_db()
        cursor = conn.cursor()
        cursor.execute(
            "UPDATE reservation SET status = 'Cancelled' WHERE reservation_id = %s",
            (reservation_id,),
        )
        cursor.execute(
            """
            UPDATE payment SET payment_status = 'Refunded'
            WHERE reservation_id = %s AND payment_status = 'Paid'
            """,
            (reservation_id,),
        )
        conn.commit()
        flash(f"Reservation #{reservation_id} cancelled and marked Refunded.", "warning")
    except Error as err:
        if conn:
            conn.rollback()
        flash(f"Cancel failed: {err.msg}", "danger")
    finally:
        if cursor:
            cursor.close()
        if conn and conn.is_connected():
            conn.close()
    return redirect(url_for("index"))


if __name__ == "__main__":
    port = int(os.environ.get("PORT", 5000))
    debug = os.environ.get("FLASK_DEBUG", "false").lower() == "true"
    app.run(host="0.0.0.0", port=port, debug=debug)
