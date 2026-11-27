"""Generate the local Mandarin narration that ships with the tutorial."""

import argparse
import asyncio
import json
import re
from pathlib import Path
from tempfile import NamedTemporaryFile

import edge_tts
from opencc import OpenCC


#: 游戏字幕的源文件，也是教学语音文稿的唯一来源。
#: @keyword-en subtitle-source, narration
#: @keyword-cn 字幕来源, 教学朗读
SCRIPT = Path(__file__).resolve().parents[2] / "scripts" / "table_tutorial.gd"

#: 台湾华语女声。原来用的男声 zh-TW-YunJheNeural 在 2026 年 11 月只会返回以前合成过的句子，新句子一律没有音频，
#: 整套教学于是改用女声重新生成。
#: @keyword-en taiwan-voice, edge-tts
#: @keyword-cn 台湾华语, 语音合成
VOICE = "zh-TW-HsiaoChenNeural"


def read_lines():
    """读取与游戏字幕共用的文稿。
    @keyword-en read-script, shared-subtitles
    @keyword-cn 读取文稿, 共享字幕
    """
    script = SCRIPT.read_text(encoding="utf-8")
    block = re.search(r"^const LINES := (\{\n.*?^\})", script, re.MULTILINE | re.DOTALL)
    if not block:
        raise ValueError("No LINES dictionary was found")
    return json.loads(block[1])


async def synthesize(key, text, proxy, queue):
    """合成单句 MP3，成功后再替换输出文件。
    @keyword-en synthesize-line, write-mp3
    @keyword-cn 合成单句, 写入语音
    """
    path = Path(__file__).with_name(f"{key}.mp3")
    async with queue:
        for attempt in range(3):
            with NamedTemporaryFile(prefix=f".{key}-", suffix=".tmp", dir=path.parent, delete=False) as output:
                tmp = Path(output.name)
            try:
                narration = edge_tts.Communicate(text, VOICE, rate="-5%", pitch="-2Hz", proxy=proxy)
                await narration.save(str(tmp))
                if tmp.stat().st_size == 0:
                    raise ValueError("Empty narration")
                tmp.replace(path)
                print(f"{key}.mp3")
                return
            except Exception as error:
                tmp.unlink(missing_ok=True)
                if attempt == 2:
                    raise RuntimeError(f"{key}: {error}") from error
                await asyncio.sleep(1.2 * (attempt + 1))


async def generate(proxy, missing_only):
    """将文稿转成台湾繁体后并发合成。
    @keyword-en generate-narration, batch-tts
    @keyword-cn 生成教学语音, 批量合成
    """
    locale = OpenCC("s2twp")
    queue = asyncio.Semaphore(2)
    jobs = [
        synthesize(key, locale.convert(text), proxy, queue)
        for key, text in read_lines().items()
        if not missing_only or not Path(__file__).with_name(f"{key}.mp3").is_file()
    ]
    results = await asyncio.gather(*jobs, return_exceptions=True)
    errors = [result for result in results if isinstance(result, Exception)]
    if errors:
        raise RuntimeError("\n".join(str(error) for error in errors))


def main():
    """解析代理选项并生成全部语音。
    @keyword-en voice-generator, narration-cli
    @keyword-cn 语音生成器, 朗读命令
    """
    parser = argparse.ArgumentParser()
    parser.add_argument("--proxy")
    parser.add_argument("--missing-only", action="store_true")
    args = parser.parse_args()
    asyncio.run(generate(args.proxy, args.missing_only))


if __name__ == "__main__":
    main()
