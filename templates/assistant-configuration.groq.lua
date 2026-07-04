local CONFIGURATION = {
    provider = "openai_groq",
    provider_settings = {
        openai_groq = {
            default = true,
            visible = true,
            model = "__MODEL__",
            base_url = "https://api.groq.com/openai/v1/chat/completions",
            api_key = "__GROQ_API_KEY__",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 2048,
            },
        },
    },
}

return CONFIGURATION

