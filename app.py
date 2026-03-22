from flask import Flask, request, send_file, render_template
from conversion import image_to_audio
import io

app = Flask(__name__)

@app.route("/")
def index():
    return render_template("index.html")

@app.route("/convert", methods=["POST"])
def convert():
    # Read the uploaded image directly into memory, no saving
    file = request.files["image"]
    
    # Pass the file stream directly to conversion, get audio bytes back
    audio_bytes = image_to_audio(file)
    
    # Send the audio bytes directly as a wav file, no saving
    return send_file(audio_bytes, mimetype="audio/wav", as_attachment=False)

if __name__ == "__main__":
    app.run(debug=True, port=8080)