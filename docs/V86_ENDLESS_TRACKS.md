# V86 无尽演奏曲库扩充

2026-11-30 · `0.86.0-rhythm-song-expansion`

| 新增曲目 | 原曲速度 | 三键谱方向 |
| --- | ---: | --- |
| Lost Utopia | 127 BPM | 从舒展的旋律和长按入手，间隔加入双押及跨键连打 |
| Mental Corruption | 150 BPM | 强调合成器重拍，用中轨起句，左右交替回应 |
| Ripped Apart | 174 BPM | 短促左右交互，重音之间穿插较长按住的段落 |
| Celebration and Fear | 190 BPM | 用疏拍导入高速原曲，展开更密的双押和跨键连打 |

曲目取自 Tricks & Traps 发布的 CC0 曲包，使用完整录音和原速。曲库按钮标明 BPM，新增曲目显示入门、进阶或挑战。四首均可单曲循环，也能和八首星球曲目按任意顺序串烧。[曲目许可与出处](../audio/authorized/tricks_and_traps/LICENSE.md) · [运行清单](../audio/ENDLESS_MUSIC.json)

参考 B 站的 Phigros 手元展示，把短交互与强调段落放在导入之后。四首谱由 Groove Flight 的原创指法、录音起音分析和独立乐句配置生成。新曲从各自的疏拍导入段过渡到双押、跨键连打和多秒长按。标注的难度用来区分 Groove Flight 内的配谱密度。[Rrhar'il 手元参考](https://www.bilibili.com/video/BV1qN4MzKEzu/) · [Phigros 七周年曲手元参考](https://www.bilibili.com/video/BV14Sto6VEjj/)

无尽串烧按录音的完整时长推进时间轴，切歌承接当前连击、六秒弹量窗口和待落点齐射。每曲沿用独立响度校准并预留峰值空间。八颗星球继续使用各自的任务音乐和难度配置。

用 Godot 4.7.2 核验完整 Ogg、各曲谱面时间和同键间隔、单曲循环、正常界面添加、串烧换曲以及计分衔接。另运行 V84 无尽与 V85 武器回归，并对八颗星球的旧编谱输出逐项比较。谱面手感尚待完整曲目的人工试玩。[自动测试](../tests/v86_endless_tracks.gd) · [验证结果](data-v86/SUMMARY.json)
