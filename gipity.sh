#!/bin/bash

MODEL="gpt-4o-mini"
CONFIG_FILE="$HOME/.gipity_api_key"

if [ -f "$CONFIG_FILE" ]; then
    API_KEY=$(cat "$CONFIG_FILE")
else
    echo -ne "\e[33mEnter your OpenAI API key:\e[0m "
    read -s API_KEY
    echo
    if [ -z "$API_KEY" ]; then
        echo -e "\e[31mNo API key provided. Exiting.\e[0m"
        exit 1
    fi

    echo -ne "\e[33mSave this key for future sessions? (y/N): \e[0m"
    read SAVE_KEY
    if [[ "$SAVE_KEY" =~ ^[Yy]$ ]]; then
        echo "$API_KEY" > "$CONFIG_FILE"
        chmod 600 "$CONFIG_FILE"
        echo -e "\e[32mAPI key saved securely at $CONFIG_FILE\e[0m"
    fi
fi

echo -e "\n\e[1;36m╭────────────────────────────────────────────╮\e[0m"
echo -e "\e[1;36m│  GiPiTy                                    │\e[0m"
echo -e "\e[1;36m╰────────────────────────────────────────────╯\e[0m"
echo -e "\e[1;33m(Enter your prompt below. Press Ctrl+D when done)\e[0m\n"

USER_INPUT=$(cat)

if [ -z "$USER_INPUT" ]; then
    echo -e "\e[31mNo input provided. Exiting.\e[0m"
    exit 1
fi

echo -e "\n\e[36m❯ Sending request to GPT...\e[0m\n"

JSON_PAYLOAD=$(jq -n \
  --arg model "$MODEL" \
  --arg prompt "$USER_INPUT" \
  '{model: $model, messages: [{role: "user", content: $prompt}], temperature: 0.7}')

RESPONSE=$(curl -s https://api.openai.com/v1/chat/completions \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer ${API_KEY}" \
    -d "$JSON_PAYLOAD")

echo -e "\n\e[1;32mGiPiTy says:\e[0m"
echo -e "\n\e[1;36m────────────────────────────────────────────\e[0m"
echo "$RESPONSE" | jq -r '.choices[0].message.content'
echo -e "\n\e[1;36m────────────────────────────────────────────\e[0m"
echo
