Shader "Unlit/SnowRoll"
{
    Properties
    {
        _MainTex ("Main Texture", 2D) = "white" {}          // The base image that will roll vertically
        _RollSpeed ("Roll Speed", Float) =-0.5           // How fast the texture scrolls upward
        _SnowAmount ("Snow Amount", Range(0,1)) = 0.5      // Overall amount of snow visible
        _SnowScale ("Snow Scale", Float) = 370.0            // Density of the snow noise pattern
        _SnowFlickerSpeed ("Snow Flicker Speed", Float) = 10.0 // How quickly the snow pattern changes over time
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" }                   
        LOD 100                                            

        Pass
        {
            CGPROGRAM
            #pragma vertex vert                           
            #pragma fragment frag                      
            #include "UnityCG.cginc"                       

            sampler2D _MainTex;                            
            float4 _MainTex_ST;                          

            float _RollSpeed;                             
            float _SnowAmount;                            
            float _SnowScale;                              
            float _SnowFlickerSpeed;                       

            struct appdata
            {
                float4 vertex : POSITION;                   // Vertex position from the mesh
                float2 uv : TEXCOORD0;                      // Incoming mesh UV coordinates
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;                      // UV coordinates sent to the fragment shader
                float4 vertex : SV_POSITION;                // Clip-space position sent to the rasterizer
            };

            v2f vert (appdata v)
            {
                v2f o;                                      // Create output struct
                o.vertex = UnityObjectToClipPos(v.vertex);  // Convert object-space vertex to clip space
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);       // Apply material tiling/offset to UVs
                return o;                                   // Return interpolated data to fragment stage
            }

            float randomNoise2(float2 seed)
            {
                return frac(sin(dot(seed, float2(12.9898, 78.233))) * 43758.5453); // Standard pseudo-random function from lecture
            }



            fixed4 frag (v2f i) : SV_Target
            {
                float2 uv = i.uv;                                                   // Start with interpolated UVs

                uv.y = frac(uv.y + _Time.y * _RollSpeed);                           // Scroll upward and wrap repeatedly from 0 to 1

                fixed4 baseColor = tex2D(_MainTex, uv);                             // Sample the rolled texture color

                float2 snowUV = i.uv * _SnowScale;                                  // Scale UVs so the snow pattern becomes dense
                snowUV += float2(_Time.y * 1.7, _Time.y * _SnowFlickerSpeed);       // Animate the snow seed so it flickers over time

                float noiseValue = randomNoise2(floor(snowUV));                     // Generate blocky random snow values per cell

                float snowMask = step(1.0 - _SnowAmount, noiseValue);               // Keep only the brightest random values as snow flakes

                float luminance = dot(baseColor.rgb, float3(0.299, 0.587, 0.114));  // Estimate brightness of the base image

                float contrastBoost = lerp(0.55, 1.0, 1.0 - abs(luminance - 0.5) * 2.0); // Make snow remain visible on both bright and dark zones

                snowMask *= contrastBoost;                                          // Strengthen snow where it might otherwise disappear

                float3 finalRGB = lerp(baseColor.rgb, float3(1.0, 1.0, 1.0), snowMask); // Blend toward white instead of just adding white

                return fixed4(finalRGB, 1.0);                                       // Output final opaque color
            }
            ENDCG
        }
    }
}