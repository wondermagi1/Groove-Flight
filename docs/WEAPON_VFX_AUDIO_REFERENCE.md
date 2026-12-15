# 武器特效与音频对应表（持续维护）

最后更新 2026-12-16，版本 `0.97.0-endless-finale`。极限商店可扩展自动 D 轨，三键计分和六秒弹量沿用原规则。跨轨连按改为单点，保留原齐射时点。击杀鼓点增强，武器仍无配音。38 件现役武器的材质、运动、射程和基础充能不变，保留 V70 原有 24 件表现。[V97 规则与验证](V97_ENDLESS_FINALE.md)

V96 修订。图鉴显示 38 件武器的四档属性预览，无尽成长随装备与波次调整。材质、弹道、歌曲触发及静音不变。[图鉴与成长验证](V96_FLIGHT_RECORDS.md)

V95 修订。无尽事件中的「完美演奏」读取判定得分，奖励星屑。事件不修改齐射、充能或武器音频。[无尽事件与验证](V95_ENDLESS_EVENTS.md)

V94 修订。音乐爆发按歌曲预定落点给自动齐射增加 30% 伤害，持续 6 秒。战机翼光、琴轨边线与星空随音乐响应。结算列出各类武器的有效伤害。[爆发测试](../tests/v94_overdrive.gd) · [爆发画面](data-v95/overdrive.png)

V92.5 修订于 2026-12-08，版本 `0.92.5-common-arsenal`。新增织针机炮、返光回旋刃、双梢导弹、掠光双线、分汊电弧、涌线波炮，各自沿歌曲落点开火并使用六秒评分弹量，沿用无单独武器配音的混音规则。[新武器数值与验证](V92_5_COMMON_ARSENAL.md)

V92.4 修订。无尽专属奖励在六秒评分确定实际齐射数后结算。复奏引擎每段最多加一次弹体，受原武器弹量上限约束。稳拍供能、连奏冠冕与相位晶格作用于符合条件的齐射伤害。破围机翼和引潮线圈有各自的短脉冲表现。[奖励与疾射精英数值](V92_4_ENDLESS_REWARDS.md)

V92.2 修订。V70 已有的 24 件武器使用 `650db2a` 的弹头、光晕、尾迹与光电材质，星冕恢复亮芯实体。V85 与 V87 新增的八件武器沿用各自目前的材质。生产渲染对照固定弹量、颜色、路径与采样点，尾羽回响、彗星导弹、星冕回旋阵与 V70 参考图的 RGB 通道差值最高为 2/255。材质分流、武器库和波形武器共 510 项自动检查通过。[V70 与当前渲染对照](data-v92/v70-restored-comparison.png)

V92.1 修订。沿实际飞行路径绘制的实体弹尾迹恢复 V86 的线性收细、弹体原色和高密度透明度。[波形武器原始记录](data-v87/SUMMARY.json)

V92 修订。装备卡采用道具配色照明，品质与价格单独标出。三键琴轨用切面高光表现音符，持续按住时可看键帽底部亮点判断长按进度。[实机对照](data-v92/comparison.jpg)

V91 修订。三键琴轨按当前谱面的下一次有效输入显示临近落点提示，双押可同时亮起两轨，连打转到下一键时提示随之切换。[土星实机画面](data-v91/saturn-supply.png)

V90 修订。远征补给站离站时续用原有的歌曲和音序时钟。如果玩家修改过配装，系统从当前拍位重新安排后续齐射。三键琴轨移到战场底部中央。[木星战斗画面](data-v90/rhythm-hud.png)

V87 修订。现役增至 32 件。流带与波面采用可变形的连续轮廓和对应扫掠，余波显示实际运动。旧实体尾迹末端更细、亮度随距离回落。两款均按歌曲落点齐射并共享六秒弹量规则。[V87 动态波形](V87_DEFORMING_WAVE_WEAPONS.md) · [验证记录](data-v87/SUMMARY.json)

V86 修订。无尽新增四首电子曲和各自谱面，充能完成的武器以所选歌曲落点齐射，换歌承接六秒计分、连击和武器时序。[V86 无尽新增曲目](V86_ENDLESS_TRACKS.md) · [验证快照](data-v86/SUMMARY.json)

V85 修订。六类弹道各增加一件武器，现役共 30 件。新增武器无配音，战役和无尽共用成长及六秒弹量规则。补给站提高未出现弹道类别的权重，图鉴和商店共用有效射程、跳距和环绕外缘的计算。[V85 新武器与验证](V85_ARSENAL_EXPANSION.md) · [验证快照](data-v85/SUMMARY.json)

V84 修订。无尽演奏将已授权八首曲子的谱面映射到同一条有序时间轴，换歌时武器按实际曲目落点静音齐射。舰装武器倍率和附加弹丸受天赋专用上限约束，仍进入现役计算及三轨六秒弹量曲线。[无尽曲库与天赋规则](V84_ENDLESS_TALENTS.md)

V83 修订。海王星扫描进度复用提示音，护送受击用环境撞击反馈。琴阵蓄能高亮响应有效命中。[外行星说明](V83_OUTER_PLANETS_TALENT_WORKSHOP.md)

V82 修订。火星精英收招露芯窗口三段为 1.80／1.65／1.55 秒，受伤乘 1.25。露芯使用金色倒计时环，复用格挡破裂样本作为短提示音。[火星任务与弹量对照](V82_EXPEDITION_PLAYABILITY.md)

V81 历史修订。火星远征目标改为可直接攻击的移动精英，自动瞄准与电链采用通用选敌。该版本露芯窗口为 1.25 秒。[V81](V81_EXPEDITION_ENCOUNTERS.md)

V78 历史修订。火星据点盾面沿来向显示格挡弧，单面盾每 150 毫秒最多响一次。金星、地球、火星琴键分别使用金属共鸣、通讯回声和低频短击。[V78 实机对照](V78_INNER_PLANET_IMPACT.md) · [三关音效试听](data-v78/inner-feedback.wav) · [历史验证](data-v78/SUMMARY.json)

V77 弹量与背景混音。24 件武器和冲刺导弹在八颗星球共享六秒基础弹量保底 50%、单段最多下降 30 个百分点的规则。武器充满后按本星球的音乐落点发射。长按体节点的轻拍由琴键触发。八首背景曲逐曲调平音量。[规则与验证](V77_PLANET_SUPPLY_AND_TALENTS.md) · [金星混音试听](data-v77/venus-rhythm-preview.ogg)

V76 历史版本 `0.76.0-sustain-scoring`。八星多秒长按的原谱拍点仍可接充满的武器。24 件武器共享三键分段成绩，每次齐射使用其音乐落点所属六秒段的基础弹量。长按体节点只记成绩，武器继续独立充能。[V76 规则与验证](V76_SUSTAINS_AND_AMMO.md) · [验证记录](data-v76/SUMMARY.json) · [击键素材试听](audio-v69/rhythm-clicks.wav)

V75 乐句指法、切分起音与按曲收尾。连打第二键按谱面指定。[V75](V75_PHRASE_CHARTS.md) · [验证](data-v75/SUMMARY.json)

V74 标准航线空拍误触与连打早按可保留连击，水星首段留出弱拍空隙。[V74](V74_MERCURY_PLAYABILITY.md) · [验证](data-v74/SUMMARY.json)

V72 发射时点以充能完成后最早的谱面收尾为准。短按和双押用落点，长按和连打用尾端，已出现在面板上的手势按原形状计算。八星保留各自的歌曲、谱面和曲速。琴轨边缘显示计划齐射的时点，只有实际产出弹量时读数才高亮，机身两侧同时出现短暂光弧。武器无配音，六秒总分、基础弹量曲线、Perfect 弹量奖励和属性增长照原公式结算。[V72](V72_RHYTHM_IMPACT.md) · [V72 验证](data-v72/SUMMARY.json)

历史 V71 材质与弹道。该版加入窄亮脊、分层反光、金属壳、旋动能量壳和弧形护刃；V92.2 为 V70 名单恢复早期材质。V71 的扫掠路径采样仍在用，每 36 毫秒采样，最多八点。实体弹保持全尺寸到有效射程或环绕时限。[V71](V71_WEAPON_MATERIALS_AND_MODS.md)

V71 新改件。折翼导流片在同轨羽弹的中段施加按质量变化的交替侧向转力，西风进入冲刺时优先。回折透镜让同轨真激光多折射两次，修正伤害 −10%。磁感接力线圈让同轨电链多传导两次，修正伤害 −9%。折射和传导仍分别受 64、32 次上限约束。羽弹形态的棱镜类武器按羽弹规则判定。

V70 历史修订。金星、地球、火星接入独立手势编排和补给站，校准棱镜光束、星针狙击器、曦光束阵的基础伤害和基价。[V70](V70_INNER_EXPEDITIONS.md)

**音频列现为历史来源档案**：以下原音色/WAV链接保留追溯，已经退出实战、商店与图鉴试听，不是现行武器配音。现行图鉴按弹道/充能筛选。武器实体、颜色、运动、数量/成长/射程仍以本表为准。既有录音来源许可仍保留，未来构建排除旧武器WAV，不修改历史演示包。

现行背景与音乐点来自 Kevin MacLeod 的八首 CC BY 4.0 原曲。每个星球按目录读取 `audio/charts/expeditions/*.json`，采用独立三键指法与休止。每完成一个目标，原生歌曲速率增加 0.045。武器按实际音乐点自动齐射，六秒准确率平方控制基础弹量，标准判定窗为 150／200／250 毫秒。背景独立循环，12+144 秒原生 PCM 用作无声时钟。校准正值使琴块与音乐点发射稍晚，负值使其提前。[现行歌曲目录](../audio/PLANET_MUSIC.json) · [逐曲来源与署名](../audio/authorized/incompetech/LICENSE.md) · [历史 Scott Buckley 歌曲](V53_PLANET_SCORES_MISSIONS.md)

历史V51声音与输入约定（V54已替换单块发射门控）：普通战役24武器使用H/J/K/L四列音乐琴块，包含短按、长按、双键同时按。有效窗口±75毫秒、完美±35毫秒，双键间隔≤60毫秒且重叠；长按0.30–0.65秒，到尾端才发射。错键/漏按/中断不产生新齐射或起音，不推进力度乐句。原1.5秒音序充能资格、伤害/弹数/材质、288WAV与敌人机制保留。修改前备份`bcf7955`已上传核验。[本轮说明](V51_MUSIC_CHART_PIANO.md)与[当前核对](data-v51/SUMMARY.json)。

当前发射与声音。J/K/L 三键谱面驱动计分，A/B/C 及可购买的 D 轨共享成绩，武器每 1.5 秒扫描八格并按充能资格对齐音乐点。每 6 秒总分除以总满分得到准确率，平方后决定下一段基础弹量，再乘当前 Perfect 奖励，最高 120%。首段基础弹量 100%，小数按武器 UID 和来源轨累计。八颗星球采用 50% 基础弹量下限，每个有计分的段落最多下降 30 个百分点。攻击密度、属性、精炼和改件缩放按完整齐射计算。冲刺道具导弹也采用实际弹量比例。武器无配音，PCM 提供无声时钟，背景音乐、击杀、护盾和拾取反馈走独立通道。暂停、商店与设置保持音乐进度。

V49敌方表现：Boss射线延长到2500，预警带与实际判定共用带宽；Boss独立大弹体、光晕、白热内芯及直线残迹使用批量绘制。普通机仍不射击，精英弹体保留原样；玩家武器的VFX/audio规则不因Boss难度升级改变。

2026-11-10 Demo交付核对：V49 Windows x64导出保留24件武器/288份现役WAV与原声音时序、力度、弹道。暂存导入统一禁用WAV压缩，避免作曲器将QOA当PCM；没有重采样、重渲染或修改源WAV。全新解压包通过361项资源/API检查，默认/兼容模式正式EXE启动和原生DLL加载通过。见[Demo说明](WINDOWS_DEMO.md)与[验证快照](data-demo-v49/VERIFICATION.json)。

V47实弹成长：实弹流波末三选一固定两项实弹强化、一项通用强化。实弹池包含+3/+5/+7/+10（各权重3）与×1.5/×2/×3（权重2/1/1），同次不重复。倍率在选取时读取当前实弹，差额记为本局永久加点；后续新属性正常相加，不产生永久乘区。实弹流波末不再出现支援/能量/动力+5，通用生存、机动、经济与单发伤害选项保留。开局+10与已结算差额均进入现行属性弹数/伤害公式，并在属性来源中显示；已有1000属性与256实体弹上限保留，单次齐射仍只发一声。

这是当前现役武器的统一查阅入口。后续在同一份文档持续更新；历史版本说明和旧武器档案保留在原处。表中均为已经接入的内容，待开发设想另列。

现役共 **38 种武器**。17 种羽状实弹、3 种导弹、2 种能量弹、2 种环绕弹、5 种真激光、5 种电链、2 种流带、1 种波面和 1 种回旋刃。V42 的 288 个历史 WAV 继续作为存档，其中 192 个是作曲音高、96 个是力度样本。万花筒基础 96 弹，史诗品质加 4 弹，充能 4 轮（6 秒），当前无发射配音。[V42 历史样本与机制](V42_CONDUCTIVE_LIGHT.md)

开发遵循[统一武器开发规范](WEAPON_DEVELOPMENT_STANDARD.md)，汇总独立受力、曲线残迹、射程后退场、同类材质与音游弹量绑定。新增武器必须参照它；[V40数值与图鉴说明](V40_BALANCE_CODEX_FOUNDATION.md)。

## 1. 武器、画面与声音对照

V61数量规则：原基础/属性/品质/精炼/舰体/天赋之后，由六秒准确率的平方和Perfect奖励缩放；原表中的基础伤害不含新的属性/精炼/密度分摊。完整火力成长保留弹数，额外数量对总齐射伤害为平方根收益；超载已删除。赛博背景与舰体上色不改本表各类实际弹体质感。

下表音色链接仅是历史归档；V56全部武器无配音。“弹体充能”仍映射音乐点自动齐射，表中数量/形式为100%弹量基准，最终数量受歌曲三键上一段六秒合计成绩及Perfect奖励影响。

水星远征开局配备**脉冲机炮 A3、星砂霰弹 B1**，两把均一轮充能。其他星球开局配备**脉冲机炮 A3、苍穹轨炮 B4–B5**。各舰体和难度均有 10 点实弹基础加成。38 件武器可在商店购买和混装。西风未持有时保证出现在第三／第四个补给站的初始供给。

V66基础单弹伤害调整为脉冲机炮 10、苍穹轨炮 55、彗星导弹 31、新星环炮 11、万花筒 5.7。每级精炼加成 26%。防守掉落、三类增益与补给站售价见[V66 数值](V66_BEACON_DEFENSE_RHYTHM.md)。

旧三流派配装与试听仅供历史比较：[V43说明](V43_DOCTRINE_CAMPAIGNS.md)、[实弹旧试听](audio-v43/starter-ballistic.wav)、[激光旧试听](audio-v43/starter-laser.wav)、[电链旧试听](audio-v43/starter-lightning.wav)。

| 武器 / ID | 发射形式与运动 | 弹体、光色与尾迹 | 历史乐器来源（已停用） | 对应主属性 | 弹体充能 |
| --- | --- | --- | --- | --- | ---: |
| 脉冲机炮<br>`pulse` | 朝瞄准方向错时喷射；各弹独立初速、偏角和摆动 | 青绿色羽状弹、柔光、细曲线尾迹 | [延音中音钢琴](../audio/arsenal/dynamics/dyn_pulse_2.wav) | 实弹 | 1轮 |
| 星砂霰弹<br>`scatter` | 前向扇面散射；各颗在扇面内独立推进、错位 | 暖金色羽状弹；共享鎏金基底 | [明亮延音钢琴](../audio/arsenal/dynamics/dyn_scatter_2.wav) | 实弹 | 1轮 |
| 棱镜光束<br>`beam` | 朝瞄准方向发射多条直束；各束微小方向、宽度和闪光差异 | 淡紫束芯与能量鞘，保留激光形态 | [清晰弓头小提琴](../audio/arsenal/dynamics/dyn_beam_2.wav) | 能量 | 1轮 |
| 彗星导弹<br>`missile` | 向前发射后独立追踪；各弹转向响应不同，命中爆破 | V70 粉红导弹弹体、翼片、柔光与实际弯曲尾迹 | [温暖低音钢琴](../audio/arsenal/dynamics/dyn_missile_2.wav) | 动力 | 2轮 |
| 新星环炮<br>`nova` | 三层错时全周星环，层间交错角度并有反向弯转；实际行程2400 | V70 浅绿珠光能量球、局部柔光和细弧形尾迹 | [圆润重奏钢琴](../audio/arsenal/dynamics/dyn_nova_2.wav) | 能量 | 4轮 |
| 跃迁电弧<br>`chain` | 先连向目标，再向附近敌人跳跃；各段有稳定的独立相位 | 蓝色分支电流与局部辉光 | [柔和高音竖琴](../audio/arsenal/dynamics/dyn_chain_2.wav) | 能量 | 2轮 |
| 苍穹轨炮<br>`rail` | 朝瞄准方向高速贯穿；各弹独立受力、保留主方向 | 冰白羽状弹；实际路径尾迹 | [厚弓大提琴](../audio/arsenal/dynamics/dyn_rail_2.wav) | 实弹 | 2轮 |
| 星针狙击器<br>`pulse_needle` | 朝瞄准方向集中喷射；个体速度与细微弯转不同 | 青白羽状弹；共享羽状质感 | [清亮高音钢琴](../audio/arsenal/dynamics/dyn_pulse_needle_2.wav) | 实弹 | 1轮 |
| 七彩折光匣<br>`scatter_prism` | 四个斜向羽冠分排绽放，扩大开口与摆幅，实际抵达后命中；行程2050 | 七彩羽状实体弹；与尾羽共享柔光和真实弯曲尾迹 | [珠光重奏钢琴](../audio/arsenal/dynamics/dyn_scatter_prism_2.wav) | 实弹 | 4轮 |
| 双生棱镜<br>`beam_split` | 机头两侧向前喷出青粉双股羽流，各股反相摇摆，每颗独立飞行，抵达后才命中 | 与尾羽共享羽状实体、柔光、弯曲残迹；不再瞬时直束 | [绵奏中提琴](../audio/arsenal/dynamics/dyn_beam_split_2.wav) | 能量 | 2轮 |
| 地平线终奏<br>`rail_horizon` | 沿实际机身左右两翼喷射；低初速出膛，再各自加速和摆动 | 绿色羽状弹流；柔光与逐渐变细的实际尾迹 | [深色低音钢琴](../audio/arsenal/dynamics/dyn_rail_horizon_2.wav) | 实弹 | 8轮 |
| 终压攻城铳<br>`recorded_heavy` | 中轴和两侧三列交叉贯穿齐射，独立出膛/受力；行程上限2400 | 暖橙羽状实体弹；当前使用统一羽状基底 | [厚实中低音钢琴](../audio/arsenal/dynamics/dyn_recorded_heavy_2.wav) | 实弹 | 4轮 |
| 鎏金螺旋阵<br>`gilded_helix` | 三层不同半径、交错角度和反向弯转的金色螺旋；实际行程2400 | 金色发光叶状弹头；同类羽弹的质感基准 | [明亮三角钢琴](../audio/arsenal/dynamics/dyn_gilded_helix_2.wav) | 能量 | 4轮 |
| 虹织十字炮<br>`weave_cross` | 四向各分双股，形成八翼交织阵列，扩大实际侧向摆动；行程2050 | 彩色羽状弹流、错位交织尾迹 | [断奏钢琴＋高音小提琴](../audio/arsenal/dynamics/dyn_weave_cross_2.wav) | 实弹 | 3轮 |
| 星冕回旋阵<br>`crown_orbit` | 3–8层星冠从近舰位置渐次展开，交替转向、各自惯性呼吸；半径230起每层+52 | V70 亮芯羽形环绕体、局部柔光和细曲线残迹 | [竖琴＋高音小提琴](../audio/arsenal/dynamics/dyn_crown_orbit_2.wav) | 支援 | 3轮 |
| 尾羽回响<br>`stern_fan` | 机尾U形羽幕分层错时展开，开口更宽、独立弯转；实际行程2400 | 左翼绿黄、中央橙黄、右翼粉紫的羽状弹流 | [中音竖琴＋中提琴](../audio/arsenal/dynamics/dyn_stern_fan_2.wav) | 实弹 | 3轮 |
| 晨羽前奏<br>`dawn_fan` | 机头前方左/中/右三瓣羽扇分排展开，各颗独立飞行；实际行程2400 | 绿、金、橙、粉连续过渡的羽弹与曲线尾迹 | [柔亮高音钢琴](../audio/arsenal/dynamics/dyn_dawn_fan_2.wav) | 实弹 | 3轮 |
| 潮汐弦歌<br>`tidal_weave` | 前方四股反相潮汐编织，扩大横向摆幅；实际行程2400 | 青粉羽弹、局部柔光与真实弯曲残迹 | [高音小提琴](../audio/arsenal/dynamics/dyn_tidal_weave_2.wav) | 能量 | 4轮 |
| 流萤织雨<br>`firefly_rain` | 宽幅彩虹扫射幕，多列错峰、向前加速与独立摆动；实际行程2400 | 与尾羽同系绿黄橙粉紫彩虹羽弹，光晕与真实曲线尾迹同步着色 | [高音竖琴＋高音小提琴](../audio/arsenal/dynamics/dyn_firefly_rain_2.wav) | 动力 | 3轮 |
| 万花筒<br>`kaleidoscope` | 96基础弹六瓣旋转甩射，切向速度渐转径向，实际行程2300；装备期间同轨自由实体弹继承该形式，各自充能/弹数/伤害保留 | 珠光紫/粉/淡白羽弹，52×15轮廓、柔光与真实曲线残迹；其他武器继承形式时保留原颜色材质 | [珠光高音三角钢琴](../audio/arsenal/dynamics/dyn_kaleidoscope_2.wav) · G5 | 实弹 | 4轮 |
| 鸣雷枝杈<br>`arc_bough` | 分叉跳链，锁定1100/基础跳跃360；击杀后三向分流 | 薰蓝电弧、稳定分支相位、柔光节点 | [高音单簧管G4](../audio/arsenal/dynamics/dyn_arc_bough_2.wav) | 能量 | 1轮 |
| 风暴回路<br>`chain_loop` | 多目标传导后回流闭环，锁定1450/基础跳跃480；回流不重复伤害 | 粉紫电网与闭环余辉 | [低音单簧管G3](../audio/arsenal/dynamics/dyn_chain_loop_2.wav) | 能量 | 4轮 |
| 曦光束阵<br>`laser_fan` | 机头扇形脉冲，基础1折射，总行程1500；真实折线/穿透顺序 | 薄荷青直束、白热芯与能量鞘 | [高音长笛C5](../audio/arsenal/dynamics/dyn_laser_fan_2.wav) | 能量 | 1轮 |
| 穹光轮舞<br>`laser_crown` | 四周分段扫射，0–0.42秒展开，基础2折射，总行程2200 | 暖金激光轮冠，后续束出现时才伤害 | [中音长笛C4](../audio/arsenal/dynamics/dyn_laser_crown_2.wav) | 能量 | 6轮 |
| 裂帛轨阵<br>`rail_rift` | 双翼错峰发射，羽弹从外向内交会并穿越，基础行程1740，穿透2次 | 紫粉羽状弹、局部柔光与真实交叉弧尾 | 无配音 | 实弹 | 1轮 |
| 双翼追猎群<br>`missile_skein` | 左右翼向外抛出，0.21–0.34秒后开始追踪，前段加速，接触爆破半径58，基础行程1720 | 暖橙金属导弹壳、推力光晕和弯曲尾迹 | 无配音 | 动力 | 3轮 |
| 星潮震荡环<br>`nova_tide` | 先发慢内环，再于约0.22秒后展开快外环，反向弯转，基础行程1880 | 靛蓝与浅青能量珠、独立弧尾 | 无配音 | 能量 | 4轮 |
| 赤弧交刃<br>`orbit_shear` | 两道反向椭圆护刃，随舰体惯性跟随，外缘约217，基础驻留2.8秒 | 红粉与浅珊瑚护刃，发光嵌线和双环尾迹 | 无配音 | 支援 | 2轮 |
| 琥珀光闸<br>`laser_gate` | 两端成对错峰交叉，按0–0.32秒分段起束，总行程1750，基础1折射 | 琥珀橙束身、独立白热束芯与光鞘 | 无配音 | 能量 | 3轮 |
| 极光长链<br>`arc_relay` | 锁定1540、基础跳距650、6级链深。远跳耗时更长，逐段保留92%伤害，击杀分流 | 荧光黄绿电弧，连接真实命中点 | 无配音 | 能量 | 3轮 |
| 流纱折幕<br>`silk_wave` | 双翼错峰送出向前弯行的折脊，独立加速、展宽和摆动。基础4道、穿透4次，波脊行程1520 | 青白主脊、粉紫外缘、局部柔光，余波为先前实际轮廓 | 无配音 | 实弹 | 2轮 |
| 日冕裂潮<br>`corona_fault` | 金粉弧段从发射点向外扩展，跟随各自速度轻微转向。基础9段、穿透5次，波脊行程1640 | 香槟金与玫粉双层波脊，波面之间留缝，低亮余波沿实际外扩路径展开 | 无配音 | 能量 | 4轮 |
| 织针机炮<br>`needle_braid` | 三列错峰出膛，侧列逐步向内交会，行程1090 | 草绿羽弹、浅黄中心列，柔光与真实弧尾 | 无配音 | 实弹 | 1轮 |
| 返光回旋刃<br>`rebound_disc` | 两翼散开后转向战机，实际往返路径累计上限1220，回到近身或到达上限后退场 | 紫粉旋转光刃、曲线路径与亮边 | 无配音 | 实弹 | 2轮 |
| 双梢导弹<br>`split_comet` | 第一枚较早追踪，第二枚宽抛后转向。行程1220，命中爆破半径44 | 金橙与珊瑚红导弹、柔光和实际推进弧尾 | 无配音 | 动力 | 2轮 |
| 掠光双线<br>`sweep_laser` | 两翼窄束错开约105毫秒，按光束出现时结算，总射程1020 | 冰蓝束芯与光鞘，基础两束 | 无配音 | 能量 | 2轮 |
| 分汊电弧<br>`fork_arc` | 基础双根，锁定820、跳距245。未击杀时首跳向两架邻敌分流，击杀沿共用三向分流规则 | 浅紫短距电链，实际逐段传播 | 无配音 | 能量 | 2轮 |
| 涌线波炮<br>`tide_wave` | 两道短波错峰出膛，向前推进时展开，扫掠实际波脊，行程900 | 冰青波脊和浅青边光，余波沿实际运动路径排列 | 无配音 | 实弹 | 2轮 |

V41射程复核：表内“实际行程”以最终速度×寿命及2400封顶核算，不把`salvo_patterns.gd`的标称范围直接当成结算距离；原九件非环绕大范围武器基础实际行程均为2400，万花筒基础2300，射程改装仍受共同上限限制。这里只纠正文档表述，原19件参数未改。

## 2. 历史音源档案（V56全部停用）

历史V36–V55战斗曾使用`audio/arsenal/dynamics/dyn_<ID>_0…3.wav`，索引表示很弱／弱／强／很强，**不是四个音高**。四份均独立渲染，力度、起音、持音、释放和频谱一起变化。每件固定音高；1轮武器按四档渐强，2轮按弱→强，3轮强→很强，4轮很强→强，8轮强→很强，按实际齐射推进。音源与样本SHA见[力度清单](../audio/instruments/DYNAMICS_MANIFEST.json)。

| 武器 | 四档实际演奏试听 | 平衡增益 |
| --- | --- | ---: |
| 脉冲机炮 | [很弱](../audio/arsenal/dynamics/dyn_pulse_0.wav) · [弱](../audio/arsenal/dynamics/dyn_pulse_1.wav) · [强](../audio/arsenal/dynamics/dyn_pulse_2.wav) · [很强](../audio/arsenal/dynamics/dyn_pulse_3.wav) | +0.0dB |
| 星砂霰弹 | [很弱](../audio/arsenal/dynamics/dyn_scatter_0.wav) · [弱](../audio/arsenal/dynamics/dyn_scatter_1.wav) · [强](../audio/arsenal/dynamics/dyn_scatter_2.wav) · [很强](../audio/arsenal/dynamics/dyn_scatter_3.wav) | -0.8dB |
| 棱镜光束 | [很弱](../audio/arsenal/dynamics/dyn_beam_0.wav) · [弱](../audio/arsenal/dynamics/dyn_beam_1.wav) · [强](../audio/arsenal/dynamics/dyn_beam_2.wav) · [很强](../audio/arsenal/dynamics/dyn_beam_3.wav) | -2.5dB |
| 彗星导弹 | [很弱](../audio/arsenal/dynamics/dyn_missile_0.wav) · [弱](../audio/arsenal/dynamics/dyn_missile_1.wav) · [强](../audio/arsenal/dynamics/dyn_missile_2.wav) · [很强](../audio/arsenal/dynamics/dyn_missile_3.wav) | -0.5dB |
| 新星环炮 | [很弱](../audio/arsenal/dynamics/dyn_nova_0.wav) · [弱](../audio/arsenal/dynamics/dyn_nova_1.wav) · [强](../audio/arsenal/dynamics/dyn_nova_2.wav) · [很强](../audio/arsenal/dynamics/dyn_nova_3.wav) | +0.4dB |
| 跃迁电弧 | [很弱](../audio/arsenal/dynamics/dyn_chain_0.wav) · [弱](../audio/arsenal/dynamics/dyn_chain_1.wav) · [强](../audio/arsenal/dynamics/dyn_chain_2.wav) · [很强](../audio/arsenal/dynamics/dyn_chain_3.wav) | -2.0dB |
| 苍穹轨炮 | [很弱](../audio/arsenal/dynamics/dyn_rail_0.wav) · [弱](../audio/arsenal/dynamics/dyn_rail_1.wav) · [强](../audio/arsenal/dynamics/dyn_rail_2.wav) · [很强](../audio/arsenal/dynamics/dyn_rail_3.wav) | -0.5dB |
| 星针狙击器 | [很弱](../audio/arsenal/dynamics/dyn_pulse_needle_0.wav) · [弱](../audio/arsenal/dynamics/dyn_pulse_needle_1.wav) · [强](../audio/arsenal/dynamics/dyn_pulse_needle_2.wav) · [很强](../audio/arsenal/dynamics/dyn_pulse_needle_3.wav) | -1.8dB |
| 七彩折光匣 | [很弱](../audio/arsenal/dynamics/dyn_scatter_prism_0.wav) · [弱](../audio/arsenal/dynamics/dyn_scatter_prism_1.wav) · [强](../audio/arsenal/dynamics/dyn_scatter_prism_2.wav) · [很强](../audio/arsenal/dynamics/dyn_scatter_prism_3.wav) | +0.0dB |
| 双生棱镜 | [很弱](../audio/arsenal/dynamics/dyn_beam_split_0.wav) · [弱](../audio/arsenal/dynamics/dyn_beam_split_1.wav) · [强](../audio/arsenal/dynamics/dyn_beam_split_2.wav) · [很强](../audio/arsenal/dynamics/dyn_beam_split_3.wav) | -2.0dB |
| 地平线终奏 | [很弱](../audio/arsenal/dynamics/dyn_rail_horizon_0.wav) · [弱](../audio/arsenal/dynamics/dyn_rail_horizon_1.wav) · [强](../audio/arsenal/dynamics/dyn_rail_horizon_2.wav) · [很强](../audio/arsenal/dynamics/dyn_rail_horizon_3.wav) | +0.0dB |
| 终压攻城铳 | [很弱](../audio/arsenal/dynamics/dyn_recorded_heavy_0.wav) · [弱](../audio/arsenal/dynamics/dyn_recorded_heavy_1.wav) · [强](../audio/arsenal/dynamics/dyn_recorded_heavy_2.wav) · [很强](../audio/arsenal/dynamics/dyn_recorded_heavy_3.wav) | +1.0dB |
| 鎏金螺旋阵 | [很弱](../audio/arsenal/dynamics/dyn_gilded_helix_0.wav) · [弱](../audio/arsenal/dynamics/dyn_gilded_helix_1.wav) · [强](../audio/arsenal/dynamics/dyn_gilded_helix_2.wav) · [很强](../audio/arsenal/dynamics/dyn_gilded_helix_3.wav) | -0.5dB |
| 虹织十字炮 | [很弱](../audio/arsenal/dynamics/dyn_weave_cross_0.wav) · [弱](../audio/arsenal/dynamics/dyn_weave_cross_1.wav) · [强](../audio/arsenal/dynamics/dyn_weave_cross_2.wav) · [很强](../audio/arsenal/dynamics/dyn_weave_cross_3.wav) | -1.0dB |
| 星冕回旋阵 | [很弱](../audio/arsenal/dynamics/dyn_crown_orbit_0.wav) · [弱](../audio/arsenal/dynamics/dyn_crown_orbit_1.wav) · [强](../audio/arsenal/dynamics/dyn_crown_orbit_2.wav) · [很强](../audio/arsenal/dynamics/dyn_crown_orbit_3.wav) | -1.5dB |
| 尾羽回响 | [很弱](../audio/arsenal/dynamics/dyn_stern_fan_0.wav) · [弱](../audio/arsenal/dynamics/dyn_stern_fan_1.wav) · [强](../audio/arsenal/dynamics/dyn_stern_fan_2.wav) · [很强](../audio/arsenal/dynamics/dyn_stern_fan_3.wav) | -0.2dB |
| 晨羽前奏 | [很弱](../audio/arsenal/dynamics/dyn_dawn_fan_0.wav) · [弱](../audio/arsenal/dynamics/dyn_dawn_fan_1.wav) · [强](../audio/arsenal/dynamics/dyn_dawn_fan_2.wav) · [很强](../audio/arsenal/dynamics/dyn_dawn_fan_3.wav) | -0.2dB |
| 潮汐弦歌 | [很弱](../audio/arsenal/dynamics/dyn_tidal_weave_0.wav) · [弱](../audio/arsenal/dynamics/dyn_tidal_weave_1.wav) · [强](../audio/arsenal/dynamics/dyn_tidal_weave_2.wav) · [很强](../audio/arsenal/dynamics/dyn_tidal_weave_3.wav) | -1.0dB |
| 流萤织雨 | [很弱](../audio/arsenal/dynamics/dyn_firefly_rain_0.wav) · [弱](../audio/arsenal/dynamics/dyn_firefly_rain_1.wav) · [强](../audio/arsenal/dynamics/dyn_firefly_rain_2.wav) · [很强](../audio/arsenal/dynamics/dyn_firefly_rain_3.wav) | -0.5dB |

V39十件三四轮武器的四档均为0.5秒（每份11,025帧），强奏/很强保持声学弓弦层及已有起音力度。旧V37长音文件已由当前链接替换；历史试听保留于旧版文件夹。

原152份音高样本继续保留供显式作曲，下面记录的是这组原样本，**不是当前战斗力度层**。
统一目录：`audio/arsenal/notes/`。每种武器有`_0.wav`至`_7.wav`共8份样本；普通战斗固定根音但使用上表新演奏层；这8个音高由显式作曲选择，不自动轮换旋律。

下列时长是原声文件长度，不是武器发射间隔、弹体寿命或充能时长。

| 武器 | 音色键 / 文件前缀 | 历史固定原声 | 原声长度 |
| --- | --- | --- | ---: |
| 脉冲机炮 | `inst_pulse` | `inst_pulse_0.wav` | 1.350秒 |
| 星砂霰弹 | `inst_scatter` | `inst_scatter_0.wav` | 1.220秒 |
| 棱镜光束 | `inst_beam` | `inst_beam_0.wav` | 1.158秒 |
| 彗星导弹 | `inst_missile` | `inst_missile_0.wav` | 0.880秒 |
| 新星环炮 | `inst_nova` | `inst_nova_0.wav` | 0.820秒 |
| 跃迁电弧 | `inst_chain` | `inst_chain_0.wav` | 0.750秒 |
| 苍穹轨炮 | `inst_rail` | `inst_rail_0.wav` | 1.257秒 |
| 星针狙击器 | `inst_pulse_needle` | `inst_pulse_needle_0.wav` | 0.640秒 |
| 七彩折光匣 | `inst_scatter_prism` | `inst_scatter_prism_0.wav` | 0.770秒 |
| 双生棱镜 | `inst_beam_split` | `inst_beam_split_0.wav` | 1.158秒 |
| 地平线终奏 | `inst_rail_horizon` | `inst_rail_horizon_0.wav` | 1.190秒 |
| 终压攻城铳 | `inst_recorded_heavy` | `inst_recorded_heavy_0.wav` | 1.000秒 |
| 鎏金螺旋阵 | `inst_gilded_helix` | `inst_gilded_helix_0.wav` | 0.870秒 |
| 虹织十字炮 | `inst_weave_cross` | `inst_weave_cross_0.wav` | 0.490秒 |
| 星冕回旋阵 | `inst_crown_orbit` | `inst_crown_orbit_0.wav` | 0.820秒 |
| 尾羽回响 | `inst_stern_fan` | `inst_stern_fan_0.wav` | 0.860秒 |
| 晨羽前奏 | `inst_dawn_fan` | `inst_dawn_fan_0.wav` | 0.860秒 |
| 潮汐弦歌 | `inst_tidal_weave` | `inst_tidal_weave_0.wav` | 1.178秒 |
| 流萤织雨 | `inst_firefly_rain` | `inst_firefly_rain_0.wav` | 1.470秒 |

文件规格统一为22,050Hz、单声道、PCM16。完整8索引、文件长度和SHA256见[音频机器索引](../audio/weapon_codex.json)。V25重制了128份样本，均以较轻触键、离线低通、柔和起音与尾端淡化制作，保留个体音色差异。渲染来源、力度、滤波参数和SHA256见[历史音源清单](../audio/instruments/MANIFEST.json)，统一配置见[音色策略](../audio/instruments/CHAMBER_PALETTE.json)。旧声音可从调整前Git备份恢复，旧元数据见[原音色档案](../audio/instruments/archives/MANIFEST-before-v25.json)。

万花筒四档（均0.50秒）：[很弱](../audio/arsenal/dynamics/dyn_kaleidoscope_0.wav) · [弱](../audio/arsenal/dynamics/dyn_kaleidoscope_1.wav) · [强](../audio/arsenal/dynamics/dyn_kaleidoscope_2.wav) · [很强](../audio/arsenal/dynamics/dyn_kaleidoscope_3.wav)。实际发射每4轮/6秒一次，很强→强交替。

V42新声部四档均0.50秒：

鸣雷枝杈：[很弱](../audio/arsenal/dynamics/dyn_arc_bough_0.wav) · [弱](../audio/arsenal/dynamics/dyn_arc_bough_1.wav) · [强](../audio/arsenal/dynamics/dyn_arc_bough_2.wav) · [很强](../audio/arsenal/dynamics/dyn_arc_bough_3.wav)

风暴回路：[很弱](../audio/arsenal/dynamics/dyn_chain_loop_0.wav) · [弱](../audio/arsenal/dynamics/dyn_chain_loop_1.wav) · [强](../audio/arsenal/dynamics/dyn_chain_loop_2.wav) · [很强](../audio/arsenal/dynamics/dyn_chain_loop_3.wav)

曦光束阵：[很弱](../audio/arsenal/dynamics/dyn_laser_fan_0.wav) · [弱](../audio/arsenal/dynamics/dyn_laser_fan_1.wav) · [强](../audio/arsenal/dynamics/dyn_laser_fan_2.wav) · [很强](../audio/arsenal/dynamics/dyn_laser_fan_3.wav)

穹光轮舞：[很弱](../audio/arsenal/dynamics/dyn_laser_crown_0.wav) · [弱](../audio/arsenal/dynamics/dyn_laser_crown_1.wav) · [强](../audio/arsenal/dynamics/dyn_laser_crown_2.wav) · [很强](../audio/arsenal/dynamics/dyn_laser_crown_3.wav)

## 3. 当前歌曲、输入、火力关系

1. 背景歌曲驱动 J/K/L，战役覆盖八星，无尽可选 [12 首曲目](V86_ENDLESS_TRACKS.md)。换装和切波只重建未来齐射，保留歌曲进度、谱面和成绩。
2. 橙色跨轨连按在生成琴块时转为单点，双押与长按仍保留。调度器单独保留原本的齐射偏移，避免充能错开音乐点。[12 首谱面与音频验证](../tests/v97_pulse.gd)。默认 Perfect、优秀、一般的时间窗为 ±150、±200、±250 毫秒，分别计 100、80、40 分，Miss 计 0 分。驾驶员可提供长按辅助。长按头、节点和尾分别记分，中断仍保留已取得的分数。详见[判定与长按](../scripts/rhythm_gate.gd)。
3. 首段基础弹量为 100%。每六秒汇总三轨得分与满分，得分率的平方决定下段基础弹量，最低 50%，每段最多下降 30 个百分点。空段沿用上一段，乘 Perfect 奖励后最高 120%。[计分与弹量](../scripts/rhythm_score.gd) · [数值规则](../scripts/run_balance.gd)
4. 武器每 1.5 秒扫完八格，完成充能后对齐歌曲落点。原属性、品质、舰体和天赋决定完整弹数，再按预定落点弹量缩放，按武器 UID 和来源轨累计余数。无尽装备在得到非零弹数后生效。弹量缩放不改变单弹伤害、速度、射程或传导。
5. 音乐爆发蓄满 12 格后默认按 Shift 或点按能量条。每个最终 Perfect 加 1 格，连续每 4 个再加 1 格。爆发期间停止蓄能。[齐射派发](../scripts/main.gd)在无尽加成后、暴击前按预定落点将自动齐射伤害乘 1.30，购入极限商店的爆发增幅器后改为乘 1.65，生效区间含起点、不含第 6 秒终点。飞行中的弹体保留发射伤害，冲刺附带弹不吃此加成，衍生伤害不再重复乘算。爆发不改弹数、充能、射程、武器材质或配音。[爆发计时](../scripts/rhythm_overdrive.gd)
6. 无尽事件沿用战斗时钟。「完美演奏」只读取 18 秒内的判定分数，满分非零且得分率至少 90% 时奖励 36 星屑。计分仍进入原六秒窗口，事件不重置成绩或音乐爆发。财富航线的实际拾取沿用现有拾取反馈与增益。[事件验证](../tests/v95_endless_events.gd)
7. 武器无单独配音。旧单音、录音组和商店、图鉴音色试听保持停用，原生 PCM 用作无声时钟。旧音色文件与试听链接仅供历史追溯。购物、暂停、设置和局内图鉴冻结战斗与歌曲，恢复或调音量时保留进度。
8. [九项独立音量](../scripts/audio_controls.gd)包括总音量、背景音乐、音游反馈、击杀鼓点、道具与拾取、受击与护盾、命中与爆炸、界面声音、敌群与危险警报。旧武器总线保持静音。音乐优先预设需主动应用。主菜单[音乐图鉴](../scripts/music_codex.gd)单独播放 12 首演奏曲与菜单曲 Filaments，使用背景音乐音量，显示原作者、来源和许可。
9. [极限商店](../scripts/endless_market.gd)自无尽第 20 波通关后开放，新增的 D 轨有八格，沿用相同的充能周期、歌曲落点和弹量曲线。三键谱面不变。暴击率每次加 6.5 个百分点，上限 95%，暴击伤害倍率每次加 0.38，上限 10 倍。单发伤害、额外弹数、装甲和生命上限也可购买，按当前属性裁到各自上限。所有购买随本局结束重置。[第四轨测试](../tests/v97_track.gd) · [商店与爆发测试](../tests/v97_finale.gd)
10. [击杀鼓点](../scripts/event_mixer.gd)沿用三段授权录音，加载时处理起始 145 毫秒，主击基准从 −9 调到 −3 dB，尾击从 −15 调到 −9 dB。密集击破最多追加两次尾击。击杀总线限幅 −2 dB，独立音量、静音与低刺激混音继续生效。

### 三类独立反馈

最新护盾只保留干净的一击，已按用户反馈裁掉主声后的额外小声音；[单次护盾试听](../audio/authorized/feedback/shield_impact.wav)。当前裁剪和播放核对见[V26.1记录](data-v26.1/SUMMARY.json)。

按用户再次给出的《音频资源.mp4》核对。这三类与武器乐器层分开，各有独立音量。

| 反馈 | 当前素材与试听 | 视频来源 | 音量控制 |
| --- | --- | --- | --- |
| 击杀低鼓 | [重](../audio/authorized/feedback/kill_low_strong.wav)、[轻](../audio/authorized/feedback/kill_low_soft.wav)、[圆润低鼓](../audio/authorized/feedback/kill_low_round.wav)，死亡立即反馈并组成短鼓列 | 11.45—11.82秒、17.27—17.62秒、16.41—16.70秒 | 击杀鼓点 |
| 清脆拾取 | [金币拾取](../audio/authorized/feedback/pickup_coin.wav) | 6.685—6.845秒 | 道具与拾取 |
| 受击护盾 | [新版护盾](../audio/authorized/feedback/shield_impact.wav)，保留起音、主体与收尾 | V26.1保留28秒附近的护盾主声，取28.745—28.940秒 | 受击与护盾 |

[三类反馈组合试听](audio-v26/feedback-source-audition.wav)与[来源及处理记录](../audio/library/groove_core/analysis/combat-feedback.json)同时保留。参考片是混合录屏，滤波截段不代表独立原始音轨。

## 4. 所有武器共用的视觉约定

- 按类别统一质感：15种羽状武器共享鎏金基底；导弹、能量珠、环绕、激光、电弧保留各自形式。颜色是识别线索，发射结构和运动才是各武器的主要区别。
- 18种实体弹各颗独立拥有位置、初速、质量、出膛时差和受力；尾迹采样实际路径。保留柔光、颗粒轮廓与自然错位。
- V34每次实体弹发射的首颗不额外等待，与炮口闪光同刻出现；V56没有武器起音；其余颗粒的出膛时差与独立运动保留。激光、电弧仍在实际发射事件立即创建。
- 七彩折光匣以用户最新反馈为准：四斜向摇摆的羽状实体弹流，持续飞行，命中等待实际抵达。
- 实体弹在有效射程内保持完整；达到射程后才进入1.5秒的缩小、减光和尾迹收敛，退场期间不继续造成伤害。环绕弹按驻留时长退出后退场。
- 弹数沿统一公式随对应主属性、品质、强化及原有改件增加。总弹数分配到各方向和弹排，不能暗中按方向翻倍；增加弹数不生成武器演奏声。

[全部16种特效总览](screenshots/v24-all-weapons.png) · [8秒原生静音预览](video-v24/all-weapon-motion-preview.mp4) · [V24运动与实现说明](V24_ALL_WEAPON_MOTION.md)

预览为受控试射：Lv.4、对应主属性40，前4秒为七彩折光匣，随后为新星环炮和星冕回旋阵；受控重复触发方便比较效果，正常充能规则未改。

### V42组合与能量规则

- 西风：唯一、固定完整效果，不升级/不叠加；V56统一武器池未持有时第3/4波初始商店保证出现。约72%里程触发近水平右转，2.8倍速度、0.32秒短助推；此后惯性滑行，原有效射程与退场边界保留。
- 万花筒：4轮、96基础弹；同轨自由实体弹只同步甩射形式，原充能/伤害/弹数/颜色保留；V56已移除声音。
- 真激光：每1能量+1折射（上限64），每次折射保留86%伤害，共用总行程。棱镜光束基础伤害13.5、曦光束阵6.2、穹光轮舞13。
- 全部电链：每5能量+1传导（上限32），击杀向最近3个可用敌人分流；同次电流不重复命中，分流受深度/距离限制。后续段按实际期限命中。
- 传导、折射、分流不新增声音。光束/电链仍独立于西风和万花筒的实体弹逻辑。

## 5. 后续迭代必须同步更新

历史[13种乐器框架](ORCHESTRAL_AUDIO_DIRECTION.md)留作来源档案。V56用户改为背景歌曲主导、全部武器无配音，后续先做音游手感/反馈/专属击键声与多样操作，不再按武器补乐器组。不得自动恢复旧声部。

本文件固定为`docs/WEAPON_VFX_AUDIO_REFERENCE.md`。每次改动以下任一项，必须在**同一个修改提交**内同步维护本表，并更新日期、核对版本和下面的迭代记录：

- 新增、停用、删除或更名武器，以及稳定ID、对应主属性或充能规则。
- 发射方向、发射形式、弹体类别、颜色、光晕、尾迹、摆动、追踪、射程退场。
- 乐器音色、voice键、实际样本路径、索引规则、固定声/分排/重奏行为。

更新时从当前生产武器目录和发射代码核对画面，从实际播放路径和WAV核对声音；逐项检查现役名单一致、试听链接可用、样本格式正确。替换音频时同步更新`audio/weapon_codex.json`及相关授权来源。历史验证数据保留，当前版本引用指向本轮结果；未实现的内容单列为计划。

维护要求已写入根目录[AGENTS.md](../AGENTS.md)。游戏代码、素材、平衡或视觉的每轮修改，仍先执行既定的远程Git备份与SHA核验。

## 6. 迭代记录

| 日期 | 游戏版本 / 基线 | 本表变更 |
| --- | --- | --- |
| 2026-12-16 | V97 / 备份 `a177f57` | [自动 D 轨](../tests/v97_track.gd)、[极限成长与爆发](../tests/v97_finale.gd)、[简化谱面与击杀鼓点](../tests/v97_pulse.gd)。[验证记录](data-v97/checks.json) |
| 2026-12-15 | V96 / 备份 `eae4fe9` | [核对图鉴属性、商店与三选一](V96_FLIGHT_RECORDS.md)，音频及弹道沿用 V95。 |
| 2026-12-14 | V95 / 备份 `33c907c` | 完美演奏共用三轨记分，事件独立结算。复核 38 件现役武器及历史音频链接。[规则与验证](V95_ENDLESS_EVENTS.md) |
| 2026-12-14 | V94 / 备份 `a871d2b` | 补录音乐爆发的触发时机、伤害顺序和边界，结算展示有效伤害及弹量变化。[专项测试](../tests/v94_overdrive.gd) |
| 2026-11-17 | V58 / 备份`71f77be` | 缩小琴块面板/音序/任务卡，删除琴块介绍，统一黑灰白金细边UI；绘制/点击同源，原音游/武器/角色/天赋/音频规则保留。后续先水星玩法、再Boss。 |
| 2026-11-14 | V57 / 备份`8bc289a` | Perfect链奖励最高20%，基础成绩乘奖励后最高120%弹量；五驾驶员改音游辅助，旧物理被动退出；双分支舰装天赋只强化战机/武器，HUD连击/奖励/中断提醒。BGM与零武器声保留。 |
| 2026-11-14 | V56 / 备份`2db4e1d` | BGM独立三键谱面、四档100/80/40/0、六秒总成绩→全武器弹量；去武器配音/支援预混/音色试听与流派，统一24武器池，重做音游判定界面。旧音源归档，实体弹道/基础数值保留。 |
| 2026-11-13 | V55 / 备份`bab8df8` | 改为三轨总得分÷三轨总满分，统一控制下一段6秒全武器弹量，首段100%；显示单一比例和三轨总分。三列映射、原判定/充能/音乐点、小数余量、非零齐射一声及24武器/288WAV保留。 |
| 2026-11-11 | V54 / 备份`4325c6a` | 三列J/K/L绑定A/B/C，每6秒成绩决定下一段最终弹量，首段100%；普通齐射自动按原充能/音乐点进行，非零齐射一声，小数独立累计。八曲3487候选点的时间/长按、24武器/288WAV/原伤害弹道保留；琴块移至音序器右侧。 |
| 2026-11-11 | V53 / 备份`6a91158` | 八首逐星完整背景曲、八份局部节拍/起音/乐句谱面；四键立体琴块/细长按轨/命中早晚提示，±150ms校准。八星实际任务与Boss共同通关；24武器/288WAV、充能/弹道/属性弹数及单次起音规则保留。 |
| 2026-11-11 | V52 / 备份`c22af8b` | 统一中性黑灰UI材质/字体/按钮/滑杆；四键深色轨道、白色琴块和淡金反馈，整理HUD与Boss间距。V51全部触发、音源及实际武器/弹道/数值不变；图鉴区分试听间隔与实战琴块。 |
| 2026-11-11 | V51 / 备份`bcf7955` | H/J/K/L四键；Filaments波形编排561个候选点，短按/长按/双键；资格转交下一音乐点，长按尾端授权；共同暂停与分别循环背景/PCM，保持24武器/288WAV、伤害弹数与实际弹道。 |
| 2026-11-10 | V50 / 备份`99f4618` | 历史三列J/K/L强制输入，失败不发射；实时成功声部替代战役预混武器，力度按成功次数推进。 |
| 2026-11-10 | V49 / 备份`d818e73` | 八星Boss提高出招、覆盖、弹速，扩展预警/射线/大弹体/尾迹/机体蓄能表现；冲锋蓄力与运动衔接修复。友方24武器与288WAV、属性/充能规则保留。 |
| 2026-11-10 | V48 / 备份`b9e7f95`、`b1d214c` | 普通机取消冲停，持续行进；武器品质第2波可刷史诗、第3波可刷传奇，3+3/锁定/价格保留。24武器/288WAV、1.5秒音序及V47实弹成长不变。 |
| 2026-11-10 | V47 / 备份`a948e86`、`53b3b90` | 敌机0.25秒步进；实弹流开局+10，波末两项实弹/一项通用；新增+3/+7/+10与一次性×1.5/×2/×3，保留+5，属性弹数和伤害同步。武器基础表、齐射形式与288WAV保留。 |
| 2026-11-10 | V46 / 备份`9e7c967` | 撤销V44 UI皮肤，战斗顶部白字/按钮默认透明、悬停轻反馈，倒计时加大加粗；原始背景、敌我舰体、24武器/288WAV与玩法保留。 |
| 2026-11-10 | V45 / 备份`3b6b84a` | 撤销V44青绿色战场，背景着色器/贴图绑定精确恢复059ceb2；UI/舰体细节保留。24武器/288WAV及玩法不变；V44截图保留为历史。 |
| 2026-11-09 | V44 / 备份`059ceb2` | 六组UI与敌我舰体细化、参考视频青绿背景；24武器参数/颜色/运动、288WAV及V43流派/初始不变。更新当前版本/目录/资产核对；新图是实际Forward+自动渲染，未做人工画面评审。 |
| 2026-11-09 | V43 / 备份`42187dc` | 战前明确选择实弹18/激光3/电链3；全获取路径及道具/祝福按流派过滤，导弹/实体棱镜留实弹。所有关卡取消初始流萤，改两件流派配装；288音源/24参数/VFX不变，更新三份实装试听和当前快照。 |
| 2026-11-09 | V42 / 备份`8516717` | 新增两链两激光、单簧管/长笛48WAV；万花筒4轮/96基础弹，西风完整唯一且第3/4波保证，详情点击固定。激光每能量+1折射，电链每5能量+1传导及击杀三分流，根齐射一声。 |
| 2026-11-09 | V41 / 备份`fa85541` | 新增西风真实后段加速、6轮万花筒和同轨旋转甩射，20种现役/240WAV；新增12份钢琴样本，旧228份及19件基础参数保留。实体碰撞、射程和计数守恒；图鉴缩放保留实例。 |
| 2026-11-09 | V40 / 备份`63385cb` | 图鉴增加主乐器及充能分组/交叉筛选，13类和1/2/3/4/6/8档覆盖表；支持6轮强/很强乐句、144秒相位连续，缓存版本13。19种现役基础充能/特效/样本保留。新增统一武器开发规范，未来乐器和武器尚未增加。 |
| 2026-11-09 | V39 / 备份`5e32ac7` | 十件三四轮武器四档共40份演奏缩至0.5秒；提琴重新缩短持音/释放，图鉴与实战同源，实际按钮显示0.50秒。其余36份力度与152音高保留；齐射、范围、彩虹、弹数、伤害和充能保留。 |
| 2026-11-09 | V38 / 备份`b1fcc51` | 最新统一十件三四轮武器的40份演奏为1秒；流萤使用尾羽同系彩虹；升级十种实际分层齐射和范围，1850–2400行程、星冠230起展开。共用原弹头/光晕/尾迹，不按分支加弹或加声音；单发伤害和充能保留。 |
| 2026-11-09 | V37 / 备份`31ed97e` | 初始改为脉冲A3、苍穹B4–B5、流萤C6–C8。十件3/4轮武器重制20份强/很强档，起音约+3dB、总长2.2–3.2秒；四件加入同根音声学弓弦持音，保留原起音、一次齐射一声。56份其他力度与152音高保留。 |
| 2026-11-09 | V36 / 备份`5f7a65d` | 全19件新增76份独立力度／演奏样本；1轮很弱→弱→强→很强、2轮弱→强、3/4/8轮疏重音；音高固定、声音跟随真实发射，不改变伤害与弹数。图鉴新增四档和真实间隔乐句试听；152份原作曲样本保留，144秒回卷相位连续。 |
| 2026-11-09 | V35 / 备份`699f22f` | 延长7种乐器的真实主体与尾音（56份），大范围武器3–4轮，新增3轮与144秒重复相位。击杀滚奏降密度、受伤单次、背景平滑让位、独立警报和可恢复推荐混音；保持1.5秒扫描与固定齐射声音。 |
| 2026-11-09 | V34 / 备份`f69d352` | 全19件仅实际发射发声，充能等待轮静音；实体弹首颗立即出膛，其余保持独立错峰。PCM自然开场12秒＋96秒重复，避免虚假开场尾音。初始改为脉冲 A3、霰弹 B4、流萤 C6–C8；样本、弹数、伤害与充能轮数保留。 |
| 2026-11-09 | V33 / 备份`2056a0a` | 背景状态同步区分暂停与未启动，设置/音量/静音恢复不再重播Filaments；退出战斗停止暂停中的旧背景。武器、音源、初始占格与1.5秒扫描保留。 |
| 2026-11-09 | V32 / 备份`dcadfec` | 所有关卡初始改为流萤织雨 A3–A5、七彩折光匣 B7–B8，优先保留完整占格；舰体和预设道具在空位保留。1.5秒扫描、充能、音源及特效参数不变。 |
| 2026-11-09 | V31 / 备份`aef8d32` | 普通音序2秒→1.5秒，每格187.5毫秒；声音、白点、充能和试射同速，同种第1/3格间隔375毫秒。音频缓存64整轮/96秒。敌机仍0.5秒推进，19件武器、152样本及其他规则保留。 |
| 2026-11-08 | V30 / 备份`5e52ee0` | 双生棱镜由瞬时多束变为青粉前向双股羽流；新增晨羽前奏、潮汐弦歌、流萤织雨及24份钢琴/小提琴/竖琴音源。当前19件、152样本；实际羽弹上限256，真实激光/电弧保留类别。原128样本、2秒扫描、3＋3商店与+5强化保留。 |
| 2026-11-08 | V29 / 备份`2ea3f58` | 接入Filaments背景及署名，恢复左下音序与白点，商店3武器＋3道具、锁定独立行；回合主属性强化+3→+5，继续使用统一属性弹数公式。武器乐器样本和2秒扫描保持不变。 |
| 2026-11-08 | V28 / 备份`ce780a6` | 密集敌机避让数值原生化；武器种类、弹数、轨迹、光晕、尾迹、音源和2秒扫描规则保持V27。新增[高密度性能验证](V28_CROWD_PERFORMANCE.md)，不得把旧8秒/旧时钟基准视为本版帧率承诺。 |
| 2026-11-08 | V27 / 备份`6321236` | 按用户要求改为2秒一轮、每格0.25秒；白点、音频、发射和商店试听同步，同种第1/3格声音间隔0.5秒；原音源、音量与护盾不变。 |
| 2026-11-08 | V26.1 / 备份`cad0b22` | 按用户反馈把护盾收为195毫秒单次主声，裁去后面的两次小瞬态；前183毫秒保持原样、末12毫秒淡出，音量与其他反馈不变。 |
| 2026-11-08 | V26 / 备份`0698dcf`、`ba8cc0b` | 增加8项独立音量控制、0%静音与自动保存；背景与武器分离，调整音量不重编PCM；按视频28秒附近更新护盾反馈，保留击杀低鼓、拾取声及V25武器音色。 |
| 2026-11-08 | V25 / 备份`8418597` | 根据试玩反馈统一为钢琴、柔奏提琴、竖琴；10种钢琴变化，重制128样本、柔化起音并控制响度，保留固定扫描和同种重奏。 |
| 2026-11-08 | V24 / `5c925ce` | 建立16种现役武器的特效、乐器与原声索引；明确折光四斜向羽流、13种实体弹、固定声音与充能分离；确立以后同提交更新规则。 |

## 7. 核对来源

- 现役名单、属性与充能见[武器生产目录](../scripts/arsenal_catalog.gd)和[波形武器](../scripts/wave_weapons.gd)。[V42 武器与商店参数快照](data-v42/weapon-selection.json)供历史对照。
- [发射与命中](../scripts/main.gd)、[发射几何](../scripts/weapon_emission.gd)、[个体运动与视觉类别](../scripts/weapon_visuals.gd)：真实方向、曲线路径、实体弹与光学分工。
- [历史乐器索引](../audio/weapon_codex.json)保留旧音色来源。现行播放与反馈见[音乐时钟](../scripts/music.gd)和[事件混音](../scripts/event_mixer.gd)。
- [V31扫描与兼容验证](data-v31/SUMMARY.json)：19件声音/充能时序、可见白点、原生播放与96秒缓存回卷；敌机0.5秒推进、显式作曲和音量兼容。
- [V32初始配装验证](data-v32/SUMMARY.json)：实际开局覆盖全部行星、两种难度与四种预设，并核对舰体、占格和起始格发声。
- [V33背景连续播放验证](data-v33/SUMMARY.json)：真实Filaments在91秒处暂停、全部音量滑块、恢复默认、返回继续、商店/编辑器/菜单切换；保留修复前失败记录。
- [V34全武器声音/发射同步与三件初始配装验证](data-v34/SUMMARY.json)：19件实际发射与音符逐项对应，17件首弹与独立粒子，充能静音、同种叠奏、原生回卷及全关卡开局检查。
- [V26分类音量与反馈验证](data-v26/SUMMARY.json)；[V25音色验证汇总](data-v25/SUMMARY.json)：128份音源格式、固定扫描、原生重奏与弹道兼容回归；视觉专项基线见[V24汇总](data-v24/SUMMARY.json)。

击杀低鼓的机制背景见[反馈音频说明](GROOVE_CORE_KILL_FEEDBACK.md)，其余授权素材见[录音来源](AUDIO_SOURCE_MAP.md)；当前分类音量与28秒护盾以[V26说明](V26_AUDIO_CONTROLS.md)为准。

V36历史专项核对：[V36演奏层/原生时序/图鉴与作曲验证](data-v36/SUMMARY.json) · [同响度音色试听](audio-v36/timbre-equal-level-20s.wav) · [36秒前后对照](audio-v36/phrases-before-after-36s.wav)。V35样本主体与参考单音的历史核对仍见[V35记录](data-v35/SUMMARY.json)。

V37历史专项：[新配装与长音说明](V37_SUSTAINED_SALVO_VOICES.md) · [当前验证](data-v37/SUMMARY.json) · [20份长音能量测量](data-v37/sustain-review.json) · [新配装试听](audio-v37/starter-voices-18s.wav)。V36原同响度试听保持历史文件，不因本轮重建覆盖。

V38历史专项：[一秒音源与十种展开](V38_ONE_SECOND_GRAND_SALVOS.md) · [当前验证](data-v38/SUMMARY.json) · [十种原生齐射总览](screenshots/v38-grand-salvos.png)。

当前V49：[Boss攻势与特效](V49_BOSS_PRESSURE.md) · [当前目录](data-v49/weapon-selection.json) · [验证汇总](data-v49/SUMMARY.json)。[V48持续移动与商店](V48_CONTINUOUS_ENEMIES.md)及[V47实弹开局与波末强化](V47_QUARTER_STEP_ENEMIES.md)继续有效。V46 UI说明保留为历史：[UI回退与透明HUD](V46_CLEAR_COMBAT_UI.md)。

历史V45：[原始背景回退](V45_ORIGINAL_BACKDROP.md) · [当前目录](data-v45/weapon-selection.json) · [验证汇总](data-v45/SUMMARY.json)。

历史V44：[UI与舰体说明](V44_JADE_FLEET_UI.md) · [当前目录](data-v44/weapon-selection.json) · [分流目录](data-v44/doctrine-pools.json) · [验证汇总](data-v44/SUMMARY.json)。

历史V43：[战前流派说明](V43_DOCTRINE_CAMPAIGNS.md) · [分流目录](data-v43/doctrine-pools.json) · [验证汇总](data-v43/SUMMARY.json)。

历史V42：[光电与西风说明](V42_CONDUCTIVE_LIGHT.md) · [验证汇总](data-v42/SUMMARY.json)。

历史V41：[实现与参考分析](V41_WESTWIND_KALEIDOSCOPE.md) · [生产覆盖/航线快照](data-v41/run-foundation.json) · [验证汇总](data-v41/SUMMARY.json)。

历史V40：[数值与图鉴](V40_BALANCE_CODEX_FOUNDATION.md) · [乐器/充能和航线快照](data-v40/run-foundation.json) · [验证汇总](data-v40/SUMMARY.json)。

历史V39专项：[半秒图鉴/实战声音](V39_HALF_SECOND_VOICES.md) · [当前验证](data-v39/SUMMARY.json)。


V60迭代记录（2026-11-17）：程序化赛博背景、极简字体分工与右下长轨完成；超载及相关充能/加弹/增伤/入口全部移除，五项道具清理对应规则。当前24武器基础与发射/运动、无配音、歌曲/评分均保留。[实现](V60_CYBERPUNK_UI.md) · [快照](data-v60/SUMMARY.json)。


V61记录（2026-11-17）：准确率平方弹量、统一收益递减与密度分摊；冲刺导弹不绕过音游。逐波普通耐久/新BossHP初标，水星航标第一轮与银河星海。原样本/24武器目录/独立运动保留。[实现与数值](V61_MERCURY_RHYTHM_BALANCE.md) · [受控对照](data-v61/SUMMARY.json)。


V62记录（2026-11-17）：仅软化银河背景的重叠暗影与暗角，星海/赛博星球及武器/音游/音频规则保留。[同机位对照](V62_SOFT_STAR_SEA.md)。

V63记录（2026-11-18）增加八种原创合成琴键反馈，时长49–179毫秒，普通Combo和Perfect里程碑用各自短音替代当次判定音。主旋律由背景歌曲继续承担，实际武器齐射无配音。更新敌我舰体装甲、灯带与喷口的视觉设计。[反馈与舰体预览](V63_CYBER_RHYTHM_FEEDBACK.md)

V64记录（2026-11-18）缩短八种音游提示音，增强琴键起音。重音标记驱动判定线亮度，提前有效按键只增加即时视觉确认，记分和提示音走原有判定时间。[曲目与反馈](V64_RHYTHM_JUDGEMENT.md)

V65记录（2026-11-18）八星远征替换固定波次补给节奏，更换节奏曲和三键谱。可选补给站恢复同一音乐进度，按键使用同一时标判定，增强打击音并独立限制重叠峰值。[航线与反馈](V65_PLANET_EXPEDITIONS.md)

V66记录（2026-11-18）水星三座信标需各守护 60 秒，商店按站点分档。五种武器基础伤害和精炼增长调整。八曲加入双押／连打，曲速与音符同步提高，先充足再自动按音乐点齐射。有效触键即时反馈，新增四类原创重拍和手势声。[V66](V66_BEACON_DEFENSE_RHYTHM.md)

V67记录（2026-11-18）水星开局为机炮 A3 和霰弹 B1。武器完成充能后自动对齐最早的短按、双押落点，或长按、连打尾拍。六秒三键评分继续决定下一段弹量，待发刻度和实射亮点区分两个时刻，武器继续无配音。[V67](V67_MERCURY_COMBAT.md)

V68 记录（2026-11-18）水星基础弹量最低 50%，每段最多下调 30 个百分点。放宽判定与预读，简化一部分琴块和连打。跳过的琴块原音乐点仍可作为齐射时点。[V68](V68_MERCURY_DIFFICULTY.md)

V69 记录（2026-11-18）四首新曲替换相应战斗配乐，八星重做三键谱并统一标准判定窗。有效触键即时发出 Click，提前触键落点再次结算时保留单次普通击键声。武器继续无配音，按各星真实音乐点齐射。[V69](V69_EXPEDITION_RHYTHM.md)

V70 记录（2026-11-22）棱镜光束单发 13.5、星针狙击器 30、曦光束阵 6.2，基础价格分别 19、22、23。火星护盾核心在两个盾发生器摧毁前拒绝实际伤害，自动瞄准和电链优先攻击可伤害目标。金星长按、地球双押、火星连打的重编谱面同步用于武器音乐点。[V70](V70_INNER_EXPEDITIONS.md)
