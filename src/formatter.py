"""Slack Block Kit フォーマッター"""

import re


def convert_to_slack_format(text: str) -> str:
    """Markdown テキストを Slack 互換フォーマットに変換"""
    # Markdown見出し → Slack bold
    text = re.sub(r"^#{1,6}\s*(.+)$", r"*\1*", text, flags=re.MULTILINE)

    # Markdown bold (**text**) → Slack bold (*text*)
    text = re.sub(r"\*\*(.+?)\*\*", r"*\1*", text)

    # Slack mrkdwn: *bold* の前後にスペースか改行がないとボールドが効かない
    # 例: "文字*bold*文字" → "文字 *bold* 文字"
    text = re.sub(r"(?<=\S)(\*[^*\n]+\*)", r" \1", text)
    text = re.sub(r"(\*[^*\n]+\*)(?=\S)", r"\1 ", text)

    # <URL> → URL
    text = re.sub(r"<(https?://[^>|]+)>", r"\1", text)

    # 箇条書き (- ) → (• )
    text = re.sub(r"^- ", "• ", text, flags=re.MULTILINE)

    # @username → `@username`（メンション防止、メールアドレス内は除外）
    text = re.sub(
        r"(?<![a-zA-Z0-9.+-])@([a-zA-Z0-9_-]+)(?![a-zA-Z0-9_.]*\.[a-zA-Z])", r"`@\1`", text
    )

    return text
