local CONFIGURATION = {
    provider = "openai",
    provider_settings = {
        openai = {
            default = true,
            visible = true,
            model = "__MODEL__",
            base_url = "https://api.openai.com/v1/chat/completions",
            api_key = "__OPENAI_API_KEY__",
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 2048,
            },
        },
    },
}

return CONFIGURATION

