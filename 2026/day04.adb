with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Indefinite_Vectors;

procedure Day04 is
   -- Colors
   type Scanned_Color is (Unknown, Red, Orange, Yellow, Green, Blue, Violet);
   subtype Barcode_Color is Scanned_Color range Red .. Violet;

   function To_Scanned_Color(C : Character) return Scanned_Color is
     (case C is
         when '?' => Unknown,
         when 'r' => Red,
         when 'o' => Orange,
         when 'y' => Yellow,
         when 'g' => Green,
         when 'b' => Blue,
         when 'v' => Violet,
         when others => raise Constraint_Error with "bad scanned color: " & C);


   -- Scans
   type Scan is array(Positive range <>) of Scanned_Color;

   function To_Scan(Line : String) return Scan is
      Result : Scan(Line'Range);
   begin
      for I in Result'Range loop
         Result(I) := To_Scanned_Color(Line(I));
      end loop;

      return Result;
   end To_Scan;

   -- Features track the position of a color in a scan
   type Feature is record
      Color : Barcode_Color;
      Position : Positive;
   end record;

   type Feature_Array is array(Positive range <>) of Feature;

   function To_Feature_Array(S : Scan) return Feature_Array is
      Result : Feature_Array(1 .. S'Length);
      Count : Natural := 0;
   begin
      for Scanned_Position in S'Range loop
         declare
            Color : constant Scanned_Color := S(Scanned_Position);
         begin
            if Color in Barcode_Color then
               Count := Count + 1;
               Result(Count) := (Color => Color, Position => Scanned_Position);
            end if;
         end;
      end loop;

      return Result(1 .. Count);
   end To_Feature_Array;


   package Scan_Vectors is new Ada.Containers.Indefinite_Vectors(Positive, Scan);

   function Load(Filename : String) return Scan_Vectors.Vector is
      File : File_Type;
      Scans : Scan_Vectors.Vector;
   begin
      Open(File, In_File, Filename);

      while not End_Of_File(File) loop
         Scans.Append(To_Scan(Get_Line(File)));
      end loop;
      Close(File);

      return Scans;
   exception
      when others =>
         if Is_Open(File) then
            Close(File);
         end if;
         raise;
   end Load;

   function Combine(Scans : Scan_Vectors.Vector) return Scan is
      Total : Natural := 0;
   begin
      for S of Scans loop
         Total := Total + S'Length;
      end loop;

      return Result : Scan(1 .. Total) do
         declare
            Next : Positive := 1;
         begin
            for S of Scans loop
               Result(Next .. Next + S'Length - 1) := S;
               Next := Next + S'Length;
            end loop;
         end;
      end return;
   end Combine;


   -- Solving
   function Fits(Length : Positive; Fs : Feature_Array) return Boolean is
      Slots : array(1 .. Length) of Barcode_Color;
      Filled : array(1 .. Length) of Boolean := [others => False];
   begin
      for F of Fs loop
         declare
            Slot : constant Positive := (F.Position - 1) mod Length + 1;
         begin
            if not Filled(Slot) then
               Slots(Slot) := F.Color;
               Filled(Slot) := True;
            elsif Slots(Slot) /= F.Color then
               return False;
            end if;
         end;
      end loop;

      return True;
   end Fits;

   function Solve(S : Scan) return Positive is
      Fs : constant Feature_Array := To_Feature_Array(S);
   begin
      for Length in 1 .. S'Length loop
         if Fits(Length, Fs) then
            return Length;
         end if;
      end loop;

      raise Program_Error with "no length fits";
   end Solve;

   function Part1(Scans : Scan_Vectors.Vector) return Natural is
      Total : Natural := 0;
   begin
      for S of Scans loop
         Total := Total + Solve(S);
      end loop;

      return Total;
   end Part1;

   function Part2(Scans : Scan_Vectors.Vector) return Natural is
     (Solve(Combine(Scans)));

   Scans : constant Scan_Vectors.Vector := Load("day04.input");
begin
   Put_Line("Part 1: " & Part1(Scans)'Image);
   Put_Line("Part 2: " & Part2(Scans)'Image);
end Day04;
