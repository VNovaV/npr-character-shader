Shader "Custom/Null"
{
    Properties
    {

    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            CBUFFER_START(UnityPerMaterial)
            CBUFFER_END

            struct appdata{};

            struct v2f
            {
                float4 pos : SV_POSITION;
            };
            v2f vert(appdata v)
            {
                v2f o;
                
                o.pos = float4(2,2,2,1);
                return o;
            }

            float4 frag(v2f i) : SV_TARGET
            {
                return float4(1,1,1,0);
            }

            ENDHLSL
        }

    }
}
