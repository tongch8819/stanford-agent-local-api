import os

from openai import OpenAI


def main() -> None:
    base_url = os.getenv("OPENAI_BASE_URL", "http://127.0.0.1:8000/v1")
    api_key = os.getenv("OPENAI_API_KEY", "local-dev-key")
    model = os.getenv("OPENAI_MODEL", "Qwen/Qwen2.5-7B-Instruct")

    client = OpenAI(base_url=base_url, api_key=api_key)
    response = client.chat.completions.create(
        model=model,
        temperature=0.3,
        messages=[
            {
                "role": "system",
                "content": "You are a helpful assistant for Stanford agent course demos.",
            },
            {
                "role": "user",
                "content": "Give me 3 short ideas for testing an agent loop locally.",
            },
        ],
    )

    print(response.choices[0].message.content)


if __name__ == "__main__":
    main()
