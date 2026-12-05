with Ada.Text_IO; use Ada.Text_IO;
with Ada.Assertions; use Ada.Assertions;
with Ada.Containers.Generic_Array_Sort;

procedure Day02 with SPARK_Mode => On is
   -- You can also make character-based enums, but this is closer to what you'd
   -- do in a real program.
   type Waypoint_Color is (Red, Orange, Yellow, Green, Blue, Violet);
   Waypoint_Start : constant Waypoint_Color := Red;

   function To_Color (Ch : Character) return Waypoint_Color is
     (case Ch is
         when 'r' => Red,
         when 'o' => Orange,
         when 'y' => Yellow,
         when 'g' => Green,
         when 'b' => Blue,
         when 'v' => Violet,
         when others => raise Constraint_Error with "bad color: " & Ch);

   type Waypoint_Color_Array is array (Positive range <>) of Waypoint_Color;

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

   function By_Distance_From_Start(Left, Right : Waypoint_Color) return Boolean is
     (Distance_Between(Waypoint_Start, Left) > Distance_Between(Waypoint_Start, Right));
   

   procedure Sort_By_Distance_From_Start is new Ada.Containers.Generic_Array_Sort
     (Index_Type => Positive,
      Element_Type => Waypoint_Color,
      Array_Type => Waypoint_Color_Array,
      "<" => By_Distance_From_Start);
   
   function Part2(Waypoint_Visits : Waypoint_Color_Array) return Distance is
      Sorted : Waypoint_Color_Array := Waypoint_Visits;
   begin
      Sort_By_Distance_From_Start(Sorted);
      return Part1(Sorted);
   end Part2;

begin
   Assert(Part1(Load("day02.example")) = 16, "Part 1, Example 1");
   Assert(Part1(Load("day02.example2")) = 11, "Part 1, Example 2");
   Assert(Part1(Load("day02.example3")) = 30, "Part 1, Example 3");
   Assert(Part1(Load("day02.example4")) = 35, "Part 1, Example 4");
   Assert(Part1(Load("day02.input")) = 3559, "Part 1, Input");
   Put_Line("Part 1: " & Part1(Load("day02.input"))'Image);

   Assert(Part2(Load("day02.example.part2")) = 32, "Part 2, Example 1");
   Assert(Part2(Load("day02.example2.part2")) = 33, "Part 2, Example 2");
   Assert(Part2(Load("day02.example3.part2")) = 55, "Part 2, Example 3");
   Assert(Part2(Load("day02.example4.part2")) = 103, "Part 2, Example 4");
   Assert(Part2(Load("day02.input")) = 5833, "Part 2, Input");
   Put_Line("Part 2: " & Part2(Load("day02.input"))'Image);
end Day02;
