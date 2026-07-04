local CONFIGURATION = {
    provider = "groq",
    provider_settings = {
        groq = {
            default = true,
            visible = true,
            model = "__MODEL__",
            base_url = "https://api.groq.com/openai/v1/chat/completions",
            api_key = "__FIRST_GROQ_API_KEY__",
            api_keys = {
__GROQ_API_KEYS__
            },
            additional_parameters = {
                temperature = 0.7,
                max_tokens = 2048,
                stream = true,
            },
        },
    },
    features = {
        system_prompt = [[You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.]],
        max_text_length_for_analysis = 3500,
        max_page_size_for_analysis = 8,
        render_markdown = true,
        hide_long_highlights = true,
        long_highlight_threshold = 500,
    },
}

return CONFIGURATION
