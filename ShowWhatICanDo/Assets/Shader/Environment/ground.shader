Shader "Custom/ground"
{
    Properties
    {
        [Toggle]_TestFlow("测试流动",Float) = 0
        _Color1 ("Color1", Color) = (1,1,1,1)
        _Color2 ("Color2",Color) = (1,1,1,1)
        _MainTex ("Texture", 2D) = "white" {}
        _LightPower ("LightPower", Range(1,10)) = 1
        _FlowDirection("FlowDirection",Vector) = (0,0,0,0)
        _MatCap("MatCap",2D) = "white" {}
        _MatCapPower("MatCapPower",Range(0,1)) = 0
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        pass
        {
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            CBUFFER_START(UnityPerMaterial)
            float3 _Color1;
            float3 _Color2;
            float _LightPower;
            float2 _FlowDirection;
            float _TestFlow;
            float _MatCapPower;
            CBUFFER_END

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_MatCap);
            SAMPLER(sampler_MatCap);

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
                float3 positionWS:TEXCOORD3;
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
                //MatCap

                float3 matCapColor = SAMPLE_TEXTURE2D(_MatCap,sampler_MatCap,i.uv).rgb;

                float2 uv = i.uv;
                if (_TestFlow > 0.5) uv += _FlowDirection.xy * _Time.x * 0.5;
                Light mainLight = GetMainLight();
                float3 LightDir = TransformWorldToObjectDir(mainLight.direction);
                float3 viewDir = normalize(GetWorldSpaceViewDir(i.positionWS));
                float4 mainTex = SAMPLE_TEXTURE2D(_MainTex,sampler_MainTex,uv);
                float r = mainTex.r;
                float3 result =  _Color1 * r;
                result += _Color2 * (1-r);
                result *= mainLight.color.rgb;
                result *= matCapColor;
                result += pow(r,_LightPower);
                result += matCapColor.r + _MatCapPower;
                return float4(saturate(result),1);
            }

            ENDHLSL
        }
    }
}
