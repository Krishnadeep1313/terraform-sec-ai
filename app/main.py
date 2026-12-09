import os
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from openai import AzureOpenAI

app = FastAPI(
    title="DevSecOps AI Assistant API",
    description="FastAPI wrapper backed by Terraform-provisioned Azure OpenAI GPT-4o",
    version="1.0.0",
)

client = AzureOpenAI(
    api_key=os.environ.get("AZURE_OPENAI_KEY", ""),
    azure_endpoint=os.environ.get("AZURE_OPENAI_ENDPOINT", ""),
    api_version="2024-02-15-preview",
)
DEPLOY_NAME = os.environ.get("AZURE_OPENAI_DEPLOY", "gpt-deployment")


class ChatRequest(BaseModel):
    prompt: str
    system_prompt: str = "You are a helpful Azure Cloud and DevSecOps assistant."


@app.get("/health")
def health():
    return {"status": "ok", "deployment": DEPLOY_NAME}


@app.post("/chat")
def chat(req: ChatRequest):
    if not os.environ.get("AZURE_OPENAI_KEY") or not os.environ.get("AZURE_OPENAI_ENDPOINT"):
        raise HTTPException(status_code=500, detail="Azure OpenAI environment variables not configured.")
    try:
        response = client.chat.completions.create(
            model=DEPLOY_NAME,
            messages=[
                {"role": "system", "content": req.system_prompt},
                {"role": "user", "content": req.prompt},
            ],
            max_tokens=500,
            temperature=0.2,
        )
        return {
            "reply": response.choices[0].message.content,
            "model": response.model,
            "usage": {
                "prompt_tokens": response.usage.prompt_tokens,
                "completion_tokens": response.usage.completion_tokens,
                "total_tokens": response.usage.total_tokens,
            },
        }
    except Exception as e:
        raise HTTPException(status_code=502, detail=str(e))
