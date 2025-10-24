from flask import Flask, request, jsonify, send_file, render_template
import pandas as pd
import os
import uuid
import re
import json
from flask_cors import CORS
import pdfkit

app = Flask(__name__)
CORS(app)

# ---------------- Config ---------------- #
CSV_FILE = 'data/students.csv'
RESUME_FOLDER = 'resumes'
TEMPLATE_FOLDER = 'templates'

os.makedirs('data', exist_ok=True)
os.makedirs(RESUME_FOLDER, exist_ok=True)
os.makedirs(TEMPLATE_FOLDER, exist_ok=True)

if not os.path.exists(CSV_FILE):
    df = pd.DataFrame(columns=[
        "id", "name", "email", "phone", 
        "degree", "college", "university", "year", "cgpa",
        "skills", "projects", "achievements"
    ])
    df.to_csv(CSV_FILE, index=False)

# PDFKit configuration - Update this path if needed
try:
    config = pdfkit.configuration(wkhtmltopdf=r'C:\Program Files\wkhtmltopdf\bin\wkhtmltopdf.exe')
except:
    # Fallback for different systems
    config = None

EMAIL_REGEX = r'^[a-z0-9._%+-]+@gmail\.com$'
PHONE_REGEX = r'^[6-9]\d{9}$'

# ---------------- Helpers ---------------- #
def read_csv_safe():
    try:
        df = pd.read_csv(CSV_FILE, dtype=str)
        if df.empty:
            df = pd.DataFrame(columns=[
                "id", "name", "email", "phone",
                "degree", "college", "university", "year", "cgpa",
                "skills", "projects", "achievements"
            ])
    except (pd.errors.EmptyDataError, FileNotFoundError):
        df = pd.DataFrame(columns=[
            "id", "name", "email", "phone",
            "degree", "college", "university", "year", "cgpa",
            "skills", "projects", "achievements"
        ])
    return df.fillna('')

def validate_student_data(data):
    mandatory_fields = ["name", "email", "phone"]
    for field in mandatory_fields:
        if not data.get(field):
            return False, f"{field} is mandatory"
    if not re.match(EMAIL_REGEX, data["email"]):
        return False, "Invalid email format - must be Gmail"
    if not re.match(PHONE_REGEX, str(data["phone"])):
        return False, "Invalid phone number format - must be 10 digits starting with 6-9"
    return True, ""

def parse_list_fields(student):
    for col in ["skills", "projects", "achievements"]:
        if student.get(col):
            try:
                if isinstance(student[col], str) and student[col].strip():
                    student[col] = json.loads(student[col])
                else:
                    student[col] = []
            except:
                student[col] = []
        else:
            student[col] = []
    
    # Ensure all fields are strings for template rendering
    student["year"] = str(student.get("year", ""))
    student["cgpa"] = str(student.get("cgpa", ""))
    return student

def generate_pdf_from_html(student, template_name):
    try:
        html_content = render_template(template_name, **student)
        output_path = os.path.join(RESUME_FOLDER, f"{student['name'].replace(' ', '_')}_{student['id']}.pdf")
        
        # PDF generation options
        options = {
            'page-size': 'A4',
            'margin-top': '0.75in',
            'margin-right': '0.75in',
            'margin-bottom': '0.75in',
            'margin-left': '0.75in',
            'encoding': "UTF-8",
            'no-outline': None
        }
        
        if config:
            pdfkit.from_string(html_content, output_path, configuration=config, options=options)
        else:
            pdfkit.from_string(html_content, output_path, options=options)
            
        return output_path
    except Exception as e:
        raise Exception(f"PDF generation failed: {str(e)}")

# ---------------- API Routes ---------------- #
@app.route('/student', methods=['POST'])
def add_or_update_student():
    try:
        data = request.json
        if not data:
            return jsonify({"error": "No JSON data provided"}), 400

        valid, msg = validate_student_data(data)
        if not valid:
            return jsonify({"error": msg}), 400

        student_id = data.get("id") or str(uuid.uuid4())
        df = read_csv_safe()

        # Convert lists to JSON strings for CSV storage
        for col in ["skills", "projects", "achievements"]:
            if col in data and isinstance(data[col], list):
                data[col] = json.dumps(data[col])
            elif col not in data:
                data[col] = json.dumps([])

        # Ensure string values
        data["year"] = str(data.get("year", ""))
        data["cgpa"] = str(data.get("cgpa", ""))

        # Create new row
        new_row = {col: data.get(col, "") for col in df.columns}
        new_row["id"] = student_id

        if student_id in df["id"].values:
            # Update existing student
            df.loc[df["id"] == student_id, list(df.columns)] = [new_row[col] for col in df.columns]
            message = "Student updated successfully"
        else:
            # Add new student
            df = pd.concat([df, pd.DataFrame([new_row])], ignore_index=True)
            message = "Student added successfully"

        df.to_csv(CSV_FILE, index=False)
        return jsonify({"message": message, "id": student_id})

    except Exception as e:
        return jsonify({"error": f"Server error: {str(e)}"}), 500

@app.route('/generate_resume', methods=['POST'])
def generate_resume():
    try:
        data = request.json
        if not data or "id" not in data or "template" not in data:
            return jsonify({"error": "Student ID and template are required"}), 400

        student_id = data["id"]
        template_file = data["template"]

        df = read_csv_safe()
        student_data = df[df["id"] == student_id]
        
        if student_data.empty:
            return jsonify({"error": "Student not found"}), 404

        student = parse_list_fields(student_data.iloc[0].to_dict())
        
        # Generate PDF
        pdf_path = generate_pdf_from_html(student, template_file)
        
        # Send file for download
        download_name = f"{student['name'].replace(' ', '_')}_resume.pdf"
        return send_file(
            pdf_path,
            as_attachment=True,
            download_name=download_name,
            mimetype='application/pdf'
        )

    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({"status": "Server is running", "templates_available": os.listdir(TEMPLATE_FOLDER)})

if __name__ == "__main__":
    print("Starting Resume Maker Server...")
    print(f"Templates folder: {os.path.abspath(TEMPLATE_FOLDER)}")
    print(f"CSV file: {os.path.abspath(CSV_FILE)}")
    app.run(debug=True, host='127.0.0.1', port=5000)