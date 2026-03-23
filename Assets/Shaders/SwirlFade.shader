Shader "Unlit/SwirlFade"
{
    Properties
    {
        _MainTex ("Texture A", 2D) = "white" {}               // First image
        _SecondTex ("Texture B", 2D) = "white" {}             // Second image
        _SwirlStrength ("Swirl Strength", Float) = 8.0        
        _SwirlSpeed ("Swirl Speed", Float) = 1.0              
        _FadeSpeed ("Fade Speed", Float) = 2.0                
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
            sampler2D _SecondTex;                           
            float4 _MainTex_ST;                               

            float _SwirlStrength;                             // Maximum twist amount
            float _SwirlSpeed;                                // Animation speed for the swirl
            float _FadeSpeed;                                  // Speed of the fade cycle
            
            struct appdata
            {
                float4 vertex : POSITION;                  
                float2 uv : TEXCOORD0;                   
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;                      
                float4 vertex : SV_POSITION;                  
            };

            v2f vert (appdata v)
            {
                v2f o;                                     
                o.vertex = UnityObjectToClipPos(v.vertex);    
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);        
                return o;                                     
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float2 uv = i.uv;                                                     // Start with regular UVs
                float2 center = float2(0.5, 0.5);                                     // Define texture cente
                float2 delta = uv - center;                                           // Vector from center to this pixel
                float dist = length(delta);                                           // Distance from center

                float signedCycle = sin(_Time.y * _SwirlSpeed);
                float spin = cos(_Time.y * _SwirlSpeed); 
                float t = (spin + 1.0) * 0.5; 
                float cycle = smoothstep(0.0, 1.0, t);



                float angle = dist * _SwirlStrength * signedCycle;                    // Outer pixels rotate more than center pixels

                float s = sin(angle);                                                 // Sine of local rotation angle
                float c = cos(angle);                                                 // Cosine of local rotation angle

                float2 swirledDelta;                                                  // Rotated offset from center
                swirledDelta.x = delta.x * c - delta.y * s;                           // 2D rotation  X
                swirledDelta.y = delta.x * s + delta.y * c;                           // 2D rotation  Y

                float2 swirledUV = center + swirledDelta;                             // Move rotated position back into UV space

                fixed4 colorA = tex2D(_MainTex, swirledUV);                           // Sample texture A using swirled UVs
                fixed4 colorB = tex2D(_SecondTex, swirledUV);                         // Sample texture B using swirled UVs

                fixed4 finalColor = lerp(colorA, colorB, cycle);                      // Fade between texture A and texture B over time

                return finalColor;                                                    // Output the blended swirled result
            }
            ENDCG
        }
    }
}