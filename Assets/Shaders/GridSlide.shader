Shader "Unlit/GridSlide"
{
    Properties
    {
        _MainTex ("Main Texture", 2D) = "white" {}                 // The image shown through the moving grid pieces
        _GridX ("Grid Columns", Float) = 4.0                       // Number of grid columns across the texture
        _GridY ("Grid Rows", Float) = 4.0                          // Number of grid rows down the texture
        _SlideAmount ("Slide Amount", Range(0,1)) = 1.0           // How far each grid piece can slide during its phase
        _PhaseDuration ("Phase Duration", Float) = 1.0            // Length of each of the four animation phases in seconds
    }

    SubShader
    {
        Tags { "RenderType"="Opaque" }                             // Tell Unity this is an opaque shader
        LOD 100                                                    // Keep shader complexity low

        Pass
        {
            CGPROGRAM
            #pragma vertex vert                                    // Use vert as the vertex shader
            #pragma fragment frag                                  // Use frag as the fragment shader
            #include "UnityCG.cginc"                               // Include common Unity shader helpers

            sampler2D _MainTex;                                    // The main texture sampler
            float4 _MainTex_ST;                                    // Tiling and offset data for the main texture

            float _GridX;                                          // col
            float _GridY;                                          // row
            float _SlideAmount;                                    // Max motion
            float _PhaseDuration;                                  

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
                float2 uv = i.uv;                                  

                float2 gridCount = float2(_GridX, _GridY);         //  grid dimensions
                float2 tiledUV = uv * gridCount;                   

                float2 cellID = floor(tiledUV);                    
                float2 localUV = frac(tiledUV);                    

                float totalCycle = _PhaseDuration * 4.0;              // 4 phases
                float timeInCycle = fmod(_Time.y, totalCycle);        // repeat cycle
                float phaseX = timeInCycle / _PhaseDuration;          
                float phase = floor(phaseX); 
                float phaseT = frac(phaseX + 0.0001);                 // Progress inside the active phase from 0 to 1



                float2 offset = float2(0.0, 0.0);                     // Offset 

                float quadrantX = fmod(cellID.x, 2.0);                // Split UV cells into 2x2 repeating quadrants
                float quadrantY = fmod(cellID.y, 2.0);
                float quadrant = quadrantX + quadrantY * 2.0;         // 0,1,2,3

                float2 baseDir = float2(0.0, 0.0);                   // Default group direction
                // if (quadrant < 0.5)                                   // Q0 slides from left
                // {
                //     baseDir = float2(-1.0, 0.0);
                // }
                // else if (quadrant < 1.5)                              // Q1 slides from right
                // {
                //     baseDir = float2(1.0, 0.0);
                // }
                // else if (quadrant < 2.5)                              // Q 2 slides from top
                // {
                //     baseDir = float2(0.0, 1.0);
                // }
                // else                                                   // Q 3 slides from bottom
                // {
                //     baseDir = float2(0.0, -1.0);
                // }

                // float slideFactor = 1.0 - phaseT;                     // All quadrant groups animate together

                // offset = baseDir * _SlideAmount * slideFactor;        // Move each group in sync along its assigned direction.

                // float slideFactor = 0.0;                              // How far this tile group is offset in the current phase.

                if (phase < 0.5)                                      // Phase 0
                {
                    if (quadrant < 0.5)                                  
                    {
                        baseDir = float2(-1.0, 0.0);
                    }
                    else if (quadrant < 1.5)                              
                    {
                        baseDir = float2(1.0, 0.0);
                    }
                    else if (quadrant < 2.5)                             
                    {
                        baseDir = float2(1.0, 0.0);
                    }
                    else                                                 
                    {
                        baseDir = float2(-1.0, 0.0);
                    }                      // Tiles move inward from offset position.
                }
                else if (phase < 1.5)                                 // Phase 1
                {
                    if (quadrant < 0.5)                                   
                    {
                        baseDir = float2(0, 1.0);
                    }
                    else if (quadrant < 1.5)                             
                    {
                        baseDir = float2(0, -1.0);
                    }
                    else if (quadrant < 2.5)                              
                    {
                        baseDir = float2(0, -1.0);
                    }
                    else                                                
                    {
                        baseDir = float2(0, 1.0);
                    }                               
                }
                else if (phase < 2.5)                                 // Phase 2
                {
                    if (quadrant < 0.5)                                 
                    {
                        baseDir = float2(1, 0);
                    }
                    else if (quadrant < 1.5)                             
                    {
                        baseDir = float2(-1.0, 0.0);
                    }
                    else if (quadrant < 2.5)                            
                    {
                       baseDir = float2(-1.0, 0.0);
                    }
                    else                                                   
                    {
                        baseDir = float2(1, 0);
                    }                           
                }
                else                                                  // Phase 3
                {
                    if (quadrant < 0.5)                                
                    {
                        baseDir = float2(0, -1.0);
                    }
                    else if (quadrant < 1.5)                            
                    {
                        baseDir = float2(0, 1.0);
                    }
                    else if (quadrant < 2.5)                         
                    {
                        baseDir = float2(0, 1.0);
                    }
                    else                                                   
                    {
                        baseDir = float2(0, -1.0);
                    }                       
                }
                float slideFactor = 1.0 - phaseT; 
                offset = baseDir * _SlideAmount * slideFactor;        // Apply the chosen phase motion

                float2 movedLocalUV = localUV + offset;            // Apply the phase motion inside the current cell

                float2 finalUV = (cellID + movedLocalUV) / gridCount; // Convert cell coordinates back into full texture UV space

                fixed4 color = tex2D(_MainTex, finalUV);           // Sample the texture using the shifted UV coordinates

                return color;                                      // Return the final pixel 
            }
            ENDCG
        }
    }
}