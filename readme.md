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

##  *LSF*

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

