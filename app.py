from flask import Flask, request, jsonify
from flask_cors import CORS
import mysql.connector
import smtplib
from datetime import datetime, timedelta

app = Flask(__name__)
CORS(app)

# ---------- DATABASE ----------
db = mysql.connector.connect(
    host="localhost",
    user="root",
    password="srinithibharath=12",
    database="symptonet"
)
cur = db.cursor()

# ---------- EMAIL ----------
SMTP_EMAIL = "yourgmail@gmail.com"
SMTP_PASSWORD = "suzfeactceaqytrj"

def send_email(to, subject, body):
    msg = f"Subject:{subject}\n\n{body}"
    s = smtplib.SMTP("smtp.gmail.com", 587)
    s.starttls()
    s.login(SMTP_EMAIL, SMTP_PASSWORD)
    s.sendmail(SMTP_EMAIL, to, msg)
    s.quit()

# ---------- AUTH ----------
@app.route("/register", methods=["POST"])
def register():
    d = request.json
    cur.execute("INSERT INTO users VALUES(NULL,%s,%s,%s)",
                (d["name"], d["email"], d["password"]))
    db.commit()
    return {"message": "Registered"}

@app.route("/login", methods=["POST"])
def login():
    d = request.json
    cur.execute("SELECT id FROM users WHERE email=%s AND password=%s",
                (d["email"], d["password"]))
    u = cur.fetchone()
    return {"status": "success", "user_id": u[0]} if u else {"status": "failed"}

# ---------- APPOINTMENT ----------
@app.route("/appointment", methods=["POST"])
def appointment():
    d = request.json
    cur.execute("INSERT INTO appointments VALUES(NULL,%s,%s,%s)",
                (d["user_id"], d["symptoms"], d["date"]))
    db.commit()
    return {"message": "Appointment booked"}

# ---------- REMINDER ----------
@app.route("/send-reminders")
def reminders():
    tomorrow = (datetime.now() + timedelta(days=1)).strftime("%Y-%m-%d")
    cur.execute("""
    SELECT users.email FROM appointments
    JOIN users ON appointments.user_id = users.id
    WHERE appointment_date=%s
    """, (tomorrow,))
    for (email,) in cur.fetchall():
        send_email(email, "SymptoNet Reminder",
                   "You have an appointment tomorrow.")
    return {"message": "Reminders sent"}

# ---------- VITALS ----------
@app.route("/add-vitals", methods=["POST"])
def add_vitals():
    d = request.json
    cur.execute("""
    INSERT INTO vitals (user_id, heart_rate, temperature, bp, oxygen)
    VALUES (%s,%s,%s,%s,%s)
    """, (d["user_id"], d["hr"], d["temp"], d["bp"], d["oxy"]))
    db.commit()
    return {"message": "Vitals saved"}

@app.route("/get-vitals/<uid>")
def get_vitals(uid):
    cur.execute("""
    SELECT heart_rate, temperature, oxygen, entry_time
    FROM vitals WHERE user_id=%s
    """, (uid,))
    return jsonify(cur.fetchall())

# ---------- DOCTOR DASHBOARD ----------
@app.route("/doctor/patients")
def doctor():
    cur.execute("""
    SELECT users.name, vitals.heart_rate, vitals.temperature,
           vitals.bp, vitals.oxygen, vitals.entry_time
    FROM vitals
    JOIN users ON vitals.user_id = users.id
    """)
    return jsonify(cur.fetchall())

# ---------- CHATBOT ----------
@app.route("/chatbot", methods=["POST"])
def chatbot():
    msg = request.json["message"].lower()
    if "fever" in msg:
        r = "Possible infection. Consult doctor."
    elif "bp" in msg:
        r = "Monitor BP regularly."
    else:
        r = "Please consult a doctor."
    return {"reply": r}

if __name__ == "__main__":
    app.run()
