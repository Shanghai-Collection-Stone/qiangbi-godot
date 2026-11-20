# tutorial_voice 模块

## 模块名称 (Module Name)

tutorial_voice · 台湾华语教学语音

## 概述 (Overview)

使用 Edge TTS 的台湾华语男声预生成教学 MP3。游戏播放随项目打包的音频。

## 文件清单 (File List)

- `generate.py` — 读取教学字幕并合成 MP3。
- `*.mp3` — 开枪与博弈、结果反馈、八件道具和教学总结的朗读。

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
- `generate.VOICE`（常量）— Edge TTS 台湾华语男声 | keywords: taiwan-voice, edge-tts, 台湾华语, 语音合成

## 模块功能描述 (Module Description)

- 字幕来自 `scripts/table_tutorial.gd` 的 `LINES`。文稿转成台湾繁体后用 `zh-TW-YunJheNeural` 合成。
- 重新生成可运行 `uv run --with edge-tts --with opencc-python-reimplemented python art/tutorial_voice/generate.py`。生成时需联网，必要时用 `--proxy` 指定网络代理或用 `--missing-only` 补齐缺失的片段。
- 片段按字幕键命名。Godot 导入 MP3 后，播放和重听在游戏内离线进行。
