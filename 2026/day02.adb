with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Vectors;
with Ada.Assertions; use Ada.Assertions;
with Ada.Containers.Generic_Array_Sort;


procedure Day02 is
   type Waypoint_Color is ('r', 'o', 'y', 'g', 'b', 'v');
   Waypoint_Start : constant Waypoint_Color := 'r';

   type Waypoint_Color_Array is array (Positive range <>) of Waypoint_Color;
   function To_Color (Ch : Character) return Waypoint_Color is
     (Waypoint_Color'Value ("'" & Ch & "'"));

   function Load(Filename : String) return Waypoint_Color_Array is
      File : File_Type;
   begin
      Open(File, In_File, Filename);

      declare
         Line : constant String := Get_Line(File);
         Waypoint_Visits : Waypoint_Color_Array(Line'Range);
      begin
         for I in Line'Range loop
            Waypoint_Visits(I) := To_Color(Line(I));
         end loop;
            Close(File);

            return Waypoint_Visits;
      end;

   exception
      -- no finally statement in Ada, so gotta handle close twice
      when others =>
         if Is_Open(File) then
            Close(File);
         end if;
         raise;
   end Load;

   type Distance is new Integer range 0 .. Integer'Last;

   function Distance_Between(From, To : Waypoint_Color) return Distance is
      Diff : constant Integer := Waypoint_Color'Pos(To) - Waypoint_Color'Pos(From);
   begin
      if Diff > 0 then
         return Distance(Diff);
      else
         return Distance(Diff + Waypoint_Color'Pos(Waypoint_Color'Last) + 1);
      end if;
   end Distance_Between;

   function Part1(Waypoint_Visits : Waypoint_Color_Array) return Distance is
      Current_Waypoint : Waypoint_Color := Waypoint_Start;
      Total_Distance : Distance := 0;
   begin
      for To_Waypoint of Waypoint_Visits loop
         declare
            New_Distance : constant Distance := Distance_Between(Current_Waypoint, To_Waypoint);
         begin
            Total_Distance := Total_Distance + New_Distance;
            Current_Waypoint := To_Waypoint;
         end;
      end loop;

      return Total_Distance;
   end Part1;

   function By_Distance_To_Start(Left, Right : Waypoint_Color) return Boolean is
     (Distance_Between(Waypoint_Start, Left) > Distance_Between(Waypoint_Start, Right));
   

   procedure Sort_By_Distance_To_Start is new Ada.Containers.Generic_Array_Sort
     (Index_Type => Positive,
      Element_Type => Waypoint_Color,
      Array_Type => Waypoint_Color_Array,
      "<" => By_Distance_To_Start);
   
   function Part2(Waypoint_Visits : Waypoint_Color_Array) return Distance is
      Sorted : Waypoint_Color_Array := Waypoint_Visits;
   begin
      Sort_By_Distance_To_Start(Sorted);
      return Part1(Sorted);
   end Part2;

   Waypoint_Visits_Example : constant Waypoint_Color_Array := Load("day02.example");
   Waypoint_Visits_Example2 : constant Waypoint_Color_Array := Load("day02.example2");
   Waypoint_Visits_Example3 : constant Waypoint_Color_Array := Load("day02.example3");
   Waypoint_Visits_Example4 : constant Waypoint_Color_Array := Load("day02.example4");
   Waypoint_Visits_Input : constant Waypoint_Color_Array := Load("day02.input");

   Waypoint_Visits_Example_Part2 : constant Waypoint_Color_Array := Load("day02.example.part2");
   Waypoint_Visits_Example2_Part2 : constant Waypoint_Color_Array := Load("day02.example2.part2");
   Waypoint_Visits_Example3_Part2 : constant Waypoint_Color_Array := Load("day02.example3.part2");
   Waypoint_Visits_Example4_Part2 : constant Waypoint_Color_Array := Load("day02.example4.part2");
begin
   Assert(Part1(Waypoint_Visits_Example) = 16, "Example 1");
   Assert(Part1(Waypoint_Visits_Example2) = 11, "Example 2");
   Assert(Part1(Waypoint_Visits_Example3) = 30, "Example 3");
   Assert(Part1(Waypoint_Visits_Example4) = 35, "Example 4");
   Assert(Part1(Waypoint_Visits_Input) = 3559, "Input");
   Put_Line("Part 1: " & Part1(Waypoint_Visits_Input)'Image);

   Assert(Part2(Waypoint_Visits_Example_Part2) = 32, "Example 1");
   Assert(Part2(Waypoint_Visits_Example2_Part2) = 33, "Example 2");
   Assert(Part2(Waypoint_Visits_Example3_Part2) = 55, "Example 3");
   Assert(Part2(Waypoint_Visits_Example4_Part2) = 103, "Example 4");
   Assert(Part2(Waypoint_Visits_Input) = 5833, "Input");
   Put_Line("Part 2: " & Part2(Waypoint_Visits_Input)'Image);
end Day02;
