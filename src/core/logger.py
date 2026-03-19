"""コンソール専用ロガー（journald / ターミナル兼用）"""

import logging
import os
import sys


def get_logger(name: str | None = None) -> logging.Logger:
    """ロガーを取得する（コンソール出力のみ）

    systemd 経由: journalctl で確認
    手動実行: ターミナルに直接出力
    """
    logger = logging.getLogger(name)

    if logger.handlers:
        return logger

    log_level = os.getenv("LOG_LEVEL", "INFO")
    level = getattr(logging, log_level, logging.INFO)
    logger.setLevel(level)

    handler = logging.StreamHandler(sys.stdout)
    handler.setLevel(level)

    formatter = logging.Formatter(
        "%(asctime)s - %(levelname)s - %(message)s",
        datefmt="%H:%M:%S",
    )
    handler.setFormatter(formatter)
    logger.addHandler(handler)
    logger.propagate = False

    return logger
