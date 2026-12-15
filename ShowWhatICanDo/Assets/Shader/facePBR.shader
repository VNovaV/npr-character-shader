Shader "Custom/facePBR"
{
    Properties
    {
        //开关
        [Toggle]_TestTilt("测试光照钳制函数",Float) = 0
        [Toggle]_TestLightFront("测试光照前方向",Float) = 0
        [Toggle]_TestLightSide("测试光照的侧方向",Float) = 0

        _Color("MainColor",Color) = (1,1,1,1)
        _Texture("Texture",2D) = "white"{}
        _RampTex("RampTex",2D) = "white"{}
        //描边
        _OutLineColor("OutLineColor",Color) = (1,1,1,1)
        _OutLineWidth("OutLineWidth",Range(0,0.1)) = 0.02
        //高光
        _SpecPower("SpecPower",Range(1,128)) = 16
        _SpecSize("SpecSize",Range(0,1)) = 0.5
        _SpecRampTex("SpecRampTex",2D) = "white"{}
        //边缘光
        _RimColor("RimColor",Color) = (1,1,1,1)
        _RimPower("RimPower",Range(1,128)) = 16
        //SDF贴图
        _SDFTex("SDFTex",2D) = "white"{}
        _SDFSoft("SDFSoft",Range(0,1)) = 0.5
        _FaceShadowRange("FaceShadow",Range(0,1)) = 0.7
        //SDF柔化光向前或后的过度
        _ShadowSideGain("ShadowSideGain",Range(0,1)) = 0.5
        //SDF阴影颜色
        _ShadowTint("ShadowTint",Color) = (0.45 , 0.5 , 0.65 , 1)
        //轴向
        _FaceForwardOS ("FaceForwardOS", Vector) = (0, 0, 1, 0)
        _FaceRightOS ("FaceRightOS", Vector) = (-1, 0, 0, 0)
        //变白
        _OverWhite("OverWhite",Range(1,128)) = 1
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        Pass
        {
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            TEXTURE2D(_Texture);
            SAMPLER(sampler_Texture);
            TEXTURE2D(_RampTex);
            SAMPLER(sampler_RampTex);
            TEXTURE2D(_SpecRampTex);
            SAMPLER(sampler_SpecRampTex);
            TEXTURE2D(_SDFTex);
            SAMPLER(sampler_SDFTex);

            CBUFFER_START(UnityPerMaterial)
            float _SDFSoft;
            float4 _Color;
            float _SpecPower;
            float _SpecSize;
            float4 _RimColor;
            float _RimPower;
            float4 _OutLineColor;
            float _OutLineWidth;
            float _FaceShadowRange;
            float _ShadowSideGain;
            float4 _FaceForwardOS;
            float4 _FaceRightOS;
            float _TestTilt;
            float _TestLightFront;
            float _TestLightSide;
            float4 _ShadowTint;
            float _OverWhite;
            CBUFFER_END
            
            struct appdata 
            {
                float4 vertex:POSITION;
                float2 uv:TEXCOORD0;
                float3 normal:NORMAL;
                
            };
            struct v2f
            {
                float4 pos:SV_POSITION;
                float2 uv:TEXCOORD0;
                float3 normalWS:TEXCOORD1;
                float3 positionWS:TEXCOORD2;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos =  TransformObjectToHClip(v.vertex.xyz);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                o.uv = v.uv;
                // 法线不能直接乘世界矩阵：非均匀缩放会破坏"法线垂直于表面"这个关系
                // 只有逆转置矩阵能满足 (M⁻ᵀN)·(MT) = N·T = 0，所以用 M 的逆转置
                o.normalWS = TransformObjectToWorldNormal(v.normal);

                return o;
            }
            float4 frag(v2f i) : SV_TARGET
            {
                float3 faceFwdWS = _FaceForwardOS;
                float3 faceRightWS = _FaceRightOS;


                Light mainLight = GetMainLight();
                //获取视线方向
                float3 viewDir = normalize(GetWorldSpaceViewDir(i.positionWS));
                float3 lightDirOS = TransformWorldToObjectDir(mainLight.direction);
                //计算halfway
                float3 halfwayVectorWS = normalize(mainLight.direction + viewDir);
                float specBase = pow(saturate(dot(normalize(i.normalWS),halfwayVectorWS)),_SpecPower);
                float specMask = step(_SpecSize,specBase);
                //边缘光
                float rim = 1 - saturate(dot(normalize(i.normalWS), viewDir));
                float rimMask = pow(rim, _RimPower);
                //获取RampTex
                float4 specRampColor = saturate(SAMPLE_TEXTURE2D(_SpecRampTex,sampler_SpecRampTex,float2 (specBase,0.66)));

                //这个要判断光线在前还是在后
                float lightFront = dot(lightDirOS,faceFwdWS);
                 
                //判断光在左右
                float lightSide = dot(lightDirOS,faceRightWS);
                //镜像UV
                float2 uv = i.uv;
                uv.x = lerp(1 - i.uv.x, i.uv.x, step(0,lightSide));

                //平滑过度
                float side01 = saturate((lightSide * lightSide) * _ShadowSideGain);
                float back01 = saturate((0.15 - lightFront) / 0.65);

                float sdf = SAMPLE_TEXTURE2D(_SDFTex, sampler_SDFTex, uv).r;
                sdf = saturate((sdf - 0.2) / max(0.95 - 0.2, 1e-4));
                float tilt = saturate(max(side01, back01)) * _FaceShadowRange;
                //float shadow = step(sdf,tilt);
                //shadow = max(shadow,step(lightFront,0));
                //如果这里SDF阴影觉得不合适可以改为sdf-_SDFSoft,sdf
                float shadow = smoothstep(sdf ,sdf + _SDFSoft , tilt );
                 
                //合并颜色
                float4 col = SAMPLE_TEXTURE2D(_Texture,sampler_Texture,i.uv);
                float3 litColor = col.rgb * _Color.rgb * mainLight.color.rgb;
                float3 showColor = litColor * _ShadowTint;
                
                float3 result = lerp(showColor,litColor,(1 - shadow));
                //加入高光
                result += mainLight.color.rgb * specRampColor * specMask;
                //加入边缘光
                result += _RimColor.rgb * rimMask;

                //return float4(TransformWorldToObjectDir(float3(0,0,1))*0.5 + 0.5,1);
                //return float4(i.uv,0,1);
                if(_TestTilt > 0.5) return float4(tilt.rrr,1);
                if(_TestLightFront > 0.5) return float4(lightFront.rrr,1);
                if(_TestLightSide > 0.5) return float4(lightSide.rrr,1);
                return float4(saturate(result * _OverWhite),col.a);
            }
            ENDHLSL
        }
        //描边
        Pass
        {
            Cull Front
            HLSLPROGRAM
            #pragma vertex vertOutLine
            #pragma fragment fragOutLine
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            CBUFFER_START(UnityPerMaterial)
            float _SDFSoft;
            float4 _Color;
            float _SpecPower;
            float _SpecSize;
            float4 _RimColor;
            float _RimPower;
            float4 _OutLineColor;
            float _OutLineWidth;
            float _FaceShadowRange;
            float _ShadowSideGain;
            float4 _FaceForwardOS;
            float4 _FaceRightOS;
            float _TestTilt;
            float _TestLightFront;
            float _TestLightSide;
            float4 _ShadowTint;
            float _OverWhite;
            CBUFFER_END
            
            struct appdataOutLine
            {
                float4 vertex:POSITION;
                float3 normal:NORMAL;
            };
            struct v2fOutLine 
            {
                float4 pos:SV_POSITION;
                float3 normalWS:TEXCOORD1;
            };
            v2fOutLine vertOutLine(appdataOutLine v)
            {
                v2fOutLine o;
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                float3 normalVS = TransformWorldToViewDir(o.normalWS,true);
               
                float3 posVS = TransformWorldToView(TransformObjectToWorld(v.vertex.xyz));
                float depth = -posVS.z;

                posVS += normalVS * _OutLineWidth * depth;
                o.pos = TransformWViewToHClip(posVS);

                return o;
            }
            float4 fragOutLine(v2fOutLine i) : SV_TARGET
            {
                return _OutLineColor;
            }
            ENDHLSL
        }
    }
}