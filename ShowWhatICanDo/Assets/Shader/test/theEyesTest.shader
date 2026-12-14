Shader "Custom/theEyesTest"
{
    Properties
    {
        _Color("MainColor",Color) = (1,1,1,1)
        _Texture("Texture",2D) = "white"{}
        _RampTex("RampTex",2D) = "white"{}
        _MatCap("MatCap",2D) = "white"{}
        _MatCapPower("MatCapPower",Range(1,128)) = 1
        //高光
        _SpecPower("SpecPower",Range(1,128)) = 16
        _SpecSize("SpecSize",Range(0,1)) = 0.5
        _SpecRampTex("SpecRampTex",2D) = "white"{}
        //边缘光
        _RimColor("RimColor",Color) = (1,1,1,1)
        _RimPower("RimPower",Range(1,128)) = 16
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
            TEXTURE2D(_MatCap);
            SAMPLER(sampler_MatCap);
            CBUFFER_START(UnityPerMaterial)
            float4 _Color;
            float _SpecPower;
            float _SpecSize;
            float4 _RimColor;
            float _RimPower;
            float _MatCapPower;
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
                //获取光源
                //Light mainLight = GetMainLight();
                //获取视线方向
                float3 viewDir = normalize(GetWorldSpaceViewDir(i.positionWS));
                float3 viewNormal = TransformWorldToViewDir(i.normalWS);
                float2 matcapUV = viewNormal.xy * 0.5 + 0.5;
                
                float3 matcap = SAMPLE_TEXTURE2D(_MatCap,sampler_MatCap,matcapUV).rgb;

                //边缘光强度（视线方向与法线方向的夹角越接近90，边缘光越强）
                float rim = 1 - saturate(dot(normalize(i.normalWS), viewDir));
                float rimMask = pow(rim, _RimPower);

                //合成过程
                float4 col = SAMPLE_TEXTURE2D(_Texture, sampler_Texture, i.uv);
                //贴图颜色和主颜色
                float3 result = col.rgb * _Color.xyz;
                result *= matcap * _MatCapPower;

                result = result + _RimColor.rgb * rimMask;
                result = saturate(result);
                return float4(matcap,col.a);

            }
            ENDHLSL
        }

    }
}