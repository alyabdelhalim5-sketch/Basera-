from fastapi import FastAPI, File, UploadFile
from PIL import Image
import io
import torch
from transformers import AutoProcessor, AutoModelForImageTextToText
app = FastAPI()

print("loading the model...")
DEVICE = "cuda" if torch.cuda.is_available() else "cpu"

MODEL_ID = "HuggingFaceTB/SmolVLM-500M-Instruct" 

processor = AutoProcessor.from_pretrained(MODEL_ID)
model = AutoModelForImageTextToText.from_pretrained(
    MODEL_ID,
    torch_dtype=torch.float16 if DEVICE == "cuda" else torch.float32
).to(DEVICE)
print("model loaded successfully")

@app.post("/analyze-image")
async def analyze_image(file: UploadFile = File(...)):
    image_bytes = await file.read()
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
    
    prompt = (
        "You are an assistant for a visually impaired person. "
        "Describe this image in detailed and clear"
        "mentioning the main objects, people, their positions, text if any, and any potential obstacles or important details."
    )
    
    messages = [
        {
            "role": "user",
            "content": [
                {"type": "image"},
                {"type": "text", "text": prompt}
            ]
        }
    ]
    
    text_prompt = processor.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
    
    inputs = processor(text=[text_prompt], images=[image], padding=True, return_tensors="pt").to(DEVICE)
    
    with torch.no_grad():
        generated_ids = model.generate(**inputs, max_new_tokens=150)
    
    generated_texts = processor.batch_decode(
        generated_ids, skip_special_tokens=True
    )
    
    description = generated_texts[0].split("Assistant:")[-1].strip() if "Assistant:" in generated_texts[0] else generated_texts[0]

    return {
        "status": "success",
        "filename": file.filename,
        "description": description
    }