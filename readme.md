# 展示我能做到的事情

## 渲染篇章

## NPR Character Shader (Unity URP 14)

二次元角色卡通渲染实现：描边、Ramp 明暗、卡通高光、边缘光、SDF 面部阴影。

- 技术栈：Unity 2022.3 / URP 14 / HLSL
- 基础文件：Assets/Shader/thebase.shader（身体）、faceTest.shader（面部）
- 测试文件：Assets/Shader/test/theIDtest.shader (测试贴图通道内容)
- 核心文件：Assets/Shader/thebaseUse_N.shader (最终渲染) 、Assets/Shader/theHair.shader (头发)
- 编辑器工具：Assets/Scripts/Tool/SmoothMeshN.cs (Tool)



## 数据编码约定

| 数据               | 存储                           | 解码                                  |
| ------------------ | ------------------------------ | ------------------------------------- |
| 法线贴图           | Unity NormalMap 重排 (1,X,1,Y) | UnpackNormal()                        |
| 平滑法线（顶点色） | n*0.5+0.5，A=1 标记            | c.rgb*2-1，A<0.5 时退回原法线(做描边) |
| Ramp 图            | 颜色，sRGB 开                  | 直接采样                              |
| M 图               | 数据，sRGB 关                  | 阈值判断(材质ID)                      |
| SDF 图             | 数据，sRGB 关                  | 重映射到 0~1                          |



## 性能分析

| 指标    | 一开始的值 | 判读                                          |
| ------- | ---------- | --------------------------------------------- |
| Batches | **29**     | 单角色 + 描边 + 阴影，**这个量不差**          |
| SetPass | **26**     | ⚠️ **26/29 = 90%** —— 每画一个物体就换一次状态 |
| Tris    | 122.1K     | 这是**累计绘制数**，不是模型面数              |
| Verts   | 157.6K     | 同上                                          |
| FPS     | 144 → 92.5 | 波动大，参考价值有限                          |

### 修改Pass中Cuff一致

| 指标        | 优化前 | 优化后   | 变化 |
| ----------- | ------ | -------- | ---- |
| Batches     | 29     | 29       | ?    |
| SetPass     | 26     | 26       | ?    |
| Tris        | 122.1K | 122.1K   | ?    |
| Verts       | 157.6K | 157.6K   | ?    |
| CPU Main    |        | 6.9-7.0  |      |
| CPU         |        | 0.25ms+- |      |
| GPU         |        | 6.83ms+- |      |
| FPS         |        | 144+-    |      |
| 贴图内存    | ?      | ?        | ?    |
| Shader 变体 | ?      | ?        | ?    |

### 关闭SSAO (屏幕环境光遮挡)

| 指标        | 优化前         | 优化后         | 变化 |
| ----------- | -------------- | -------------- | ---- |
| Batches     | 29             | 23             | ?    |
| SetPass     | 26             | 21             | ?    |
| Tris        | 122.1K         | 109.1K         | ?    |
| Verts       | 157.6K         | 132.0K         | ?    |
| CPU Main    | 6.9-7.0        | 6.9-7.1        |      |
| CPU         | 0.277ms(+-0.2) | 0.25ms(+-0.03) |      |
| GPU         | 6.83ms(+-0.2)  | 6.72ms(+-0.3)  |      |
| FPS         | 144+-          | 144+-          |      |
| 贴图内存    | ?              |                | ?    |
| Shader 变体 | ?              |                | ?    |

### 改MSAA (抗锯齿4x -》 2x)

| 指标        | 优化前                           | 优化后                        | 变化 |
| ----------- | -------------------------------- | ----------------------------- | ---- |
| Batches     | 23                               | 23                            | ?    |
| SetPass     | 21                               | 21                            | ?    |
| Tris        | 109.1K                           | 109.1K                        | ?    |
| Verts       | 132.0K                           | 132.0K                        | ?    |
| CPU Main    | 6.9-7.1                          | 6.9                           |      |
| CPU         | 0.25ms(+-0.03)                   | 0.27ms(+-0.2)                 |      |
| GPU         | 6.72ms(+-0.3) 有频繁的降低和增长 | 6.73ms(+-0.2)无频繁降低和增长 |      |
| FPS         | 144+-                            | 144+-                         |      |
| 贴图内存    |                                  | ?                             | ?    |
| Shader 变体 |                                  | ?                             | ?    |









##  *LFS*

~~~
# 3D / 模型
git lfs track "*.fbx"
git lfs track "*.FBX"
git lfs track "*.blend"
git lfs track "*.obj"

# 图片（Unity 项目里 png/jpg 通常很大）
git lfs track "*.png"
git lfs track "*.jpg"
git lfs track "*.jpeg"
git lfs track "*.tga"
git lfs track "*.psd"

# 音视频
git lfs track "*.wav"
git lfs track "*.mp3"
git lfs track "*.ogg"
git lfs track "*.mp4"
git lfs track "*.mov"

# 二进制依赖 / 打包产物
git lfs track "*.dll"
git lfs track "*.so"
git lfs track "*.a"
git lfs track "*.ttf"
git lfs track "*.otf"
git lfs track "*.unitypackage"
~~~

