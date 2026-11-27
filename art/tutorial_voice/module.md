# tutorial_voice 模块

## 模块名称 (Module Name)

tutorial_voice · 台湾华语教学语音

## 概述 (Overview)

使用 Edge TTS 的台湾华语女声预生成教学 MP3。游戏播放随项目打包的音频。

## 文件清单 (File List)

- `generate.py` — 读取教学字幕并合成 MP3。
- `*.mp3` — 开枪与博弈、结果反馈的朗读，道具练习的开场、八件道具各一句讲解和收尾。

## 函数清单 (Function List)

- `generate.read_lines()` — 读取与游戏字幕共用的文稿 | keywords: read-script, shared-subtitles, 读取文稿, 共享字幕
- `generate.synthesize(key, text, proxy, queue)` — 合成单句 MP3，成功后再替换输出文件 | keywords: synthesize-line, write-mp3, 合成单句, 写入语音
- `generate.generate(proxy, missing_only)` — 将文稿转成台湾繁体后并发合成 | keywords: generate-narration, batch-tts, 生成教学语音, 批量合成
- `generate.main()` — 解析代理选项并生成全部语音 | keywords: voice-generator, narration-cli, 语音生成器, 朗读命令

## 关键词索引 (Keyword Index)

| 中文 | English |
|---|---|
| 共享字幕 | shared-subtitles |
| 读取文稿 | read-script |
| 合成单句 | synthesize-line |
| 写入语音 | write-mp3 |
| 生成教学语音 | generate-narration |
| 批量合成 | batch-tts |
| 语音生成器 | voice-generator |
| 朗读命令 | narration-cli |
| 字幕来源 | subtitle-source |
| 教学朗读 | narration |
| 台湾华语 | taiwan-voice |
| 语音合成 | edge-tts |

## 类型导出 (Type Exports)

- `generate.SCRIPT`（常量）— 游戏字幕的路径 | keywords: subtitle-source, narration, 字幕来源, 教学朗读
- `generate.VOICE`（常量）— Edge TTS 台湾华语女声 | keywords: taiwan-voice, edge-tts, 台湾华语, 语音合成

## 模块功能描述 (Module Description)

- 字幕来自 `scripts/table_tutorial.gd` 的 `LINES`。文稿转成台湾繁体后用 `zh-TW-HsiaoChenNeural` 合成。
- 重新生成可运行 `uv run --with edge-tts --with opencc-python-reimplemented python art/tutorial_voice/generate.py`。生成时需联网，必要时用 `--proxy` 指定网络代理或用 `--missing-only` 补齐缺失的片段。
- 片段按字幕键命名。Godot 导入 MP3 后，播放和重听在游戏内离线进行。
- 2026 年 11 月原来的男声 `zh-TW-YunJheNeural` 只会返回以前合成过的句子，新句子一律报 `No audio was received`，所以整套教学改用女声重新生成。以后再遇到这个报错，先用一句没合成过的短句分别试几个声音，确认是不是某个声音坏了。
- 只改了某一段文稿时，先把那段旧 MP3 挪到项目外，再加 `--missing-only` 运行，只补那一段；不挪的话 `--missing-only` 会跳过它。
