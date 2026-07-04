local CONFIGURATION = {
    provider = "openai",
    provider_settings = {
        openai = {
            default = true,
            visible = true,
            model = "__MODEL__",
            base_url = "https://api.openai.com/v1/chat/completions",
            api_key = "__OPENAI_API_KEY__",
            system_prompt = [[You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.]],
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 2048,
            },
        },
    },
    features = {
        system_prompt = [[You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.]],
        render_markdown = true,
        hide_long_highlights = true,
        long_highlight_threshold = 500,
    },
}

return CONFIGURATION
