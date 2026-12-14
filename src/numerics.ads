with Types;

--  Fixed-point math primitives. Everything works on Types.Fixed_16_16
--  only: no Float, no Ada.Numerics library calls. Trigonometry is CORDIC
--  (rotation mode), which is shift/add only -- the same algorithm an FPGA
--  core can synthesize directly.
package Numerics with SPARK_Mode is
   use Types;

   --  Widening from 16 to 24 fractional bits leaves a signed raw
   --  angle range of -128 through just below +128 radians.
   subtype CORDIC_Angle is Fixed_16_16
      range -128.0 .. 128.0 - Fixed_16_16'Small;

   subtype Unit_Value is Fixed_16_16 range -1.0 .. 1.0;

   type Sin_Cos_Pair is record
      Sin, Cos : Fixed_16_16;
   end record;

   --  Compute Sin and Cos together (CORDIC yields both at once; calling
   --  Sin16 and Cos16 separately would run the iteration twice).
   function Sin_Cos (Angle : Fixed_16_16) return Sin_Cos_Pair
      with Pre  => Angle in CORDIC_Angle,
           Post => Sin_Cos'Result.Sin in Unit_Value
                   and then Sin_Cos'Result.Cos in Unit_Value;

   --  Convenience wrappers around Sin_Cos.
   function Sin16 (Angle : Fixed_16_16) return Fixed_16_16 is
      (Sin_Cos (Angle).Sin)
      with Pre  => Angle in CORDIC_Angle,
           Post => Sin16'Result in Unit_Value;

   function Cos16 (Angle : Fixed_16_16) return Fixed_16_16 is
      (Sin_Cos (Angle).Cos)
      with Pre  => Angle in CORDIC_Angle,
           Post => Cos16'Result in Unit_Value;

end Numerics;
