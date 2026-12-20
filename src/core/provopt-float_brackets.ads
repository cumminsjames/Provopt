--  Floating-point brackets [Lo, Hi] shared by the float methods.

package Provopt.Float_Brackets
  with SPARK_Mode => On, Pure
is

   --  Keeps Lo + Hi and Hi - Lo finite.
   Bound : constant := Long_Float'Last / 2.0;

   function In_Bounds (X : Long_Float) return Boolean
   is (X in -Bound .. Bound);

   --  No float lies strictly between Lo and Hi.
   function Adjacent (Lo, Hi : Long_Float) return Boolean
   is (Hi <= Long_Float'Succ (Lo))
   with Pre => In_Bounds (Lo);

   --  No wider than Tol, or adjacent.
   function Tight (Lo, Hi, Tol : Long_Float) return Boolean
   is (Hi - Lo <= Tol or else Adjacent (Lo, Hi))
   with Pre => In_Bounds (Lo) and then In_Bounds (Hi) and then Lo <= Hi;

   function Midpoint (Lo, Hi : Long_Float) return Long_Float
   is ((Lo + Hi) / 2.0)
   with Pre => In_Bounds (Lo) and then In_Bounds (Hi);

   procedure Lemma_Midpoint_Strict (Lo, Hi : Long_Float)
   with
     Ghost,
     Global => null,
     Pre    =>
       In_Bounds (Lo)
       and then In_Bounds (Hi)
       and then Lo <= Hi
       and then not Adjacent (Lo, Hi),
     Post   => Lo < Midpoint (Lo, Hi) and then Midpoint (Lo, Hi) < Hi;

end Provopt.Float_Brackets;
