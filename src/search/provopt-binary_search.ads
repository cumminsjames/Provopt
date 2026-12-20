--  Binary search on a sorted array.

package Provopt.Binary_Search
  with SPARK_Mode => On, Pure
is

   type Int_Array is array (Positive range <>) of Integer;

   --  Never a valid index.
   Not_Found : constant Natural := 0;

   --  Pairwise, so the prover can use it directly. O (n**2) at run time.
   function Is_Sorted (A : Int_Array) return Boolean
   is (for all I in A'Range =>
         (for all J in I .. A'Last => A (I) <= A (J)));

   function Contains (A : Int_Array; Value : Integer) return Boolean
   is (for some I in A'Range => A (I) = Value);

   function Search (A : Int_Array; Value : Integer) return Natural
   with
     Pre            => Is_Sorted (A),
     Contract_Cases =>
       (Contains (A, Value)     =>
          Search'Result in A'Range and then A (Search'Result) = Value,
        not Contains (A, Value) => Search'Result = Not_Found);

end Provopt.Binary_Search;
