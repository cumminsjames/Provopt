with Ada.Text_IO; use Ada.Text_IO;
with Provopt.Binary_Search; use Provopt.Binary_Search;

procedure Binary_Search_Demo is
   Primes : constant Int_Array := [2, 3, 5, 7, 11, 13];
begin
   Put_Line ("index of 7:" & Search (Primes, 7)'Image);
   Put_Line ("index of 8:" & Search (Primes, 8)'Image & " (not found)");
end Binary_Search_Demo;
