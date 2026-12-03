import static java.util.Map.Entry.comparingByValue;
import static java.util.stream.Collectors.counting;
import static java.util.stream.Collectors.groupingBy;

// probably roughly how I'd actually do it
long solve(List<Integer> ids, Comparator<Long> better) {
    // calculate counts
    var counts = ids
        .stream()
        .collect(groupingBy(id -> id, counting()));

    // sorted entries by count (value)
    var topEntries = counts
        .entrySet()
        .stream()
        .sorted(comparingByValue(better))
        .limit(3);

    // find answer
    var answer = topEntries
        .mapToLong(Map.Entry::getKey)
        .reduce(1, (product, id) -> product * id);

    return answer;
}

void main() throws IOException {
    List<Integer> ids;
    try (var lines = Files.lines(Path.of("day01.input"))) {
        ids = lines.map(Integer::valueOf).toList();
    }

    IO.println("Part1: " + solve(ids, Comparator.reverseOrder()));
    IO.println("Part2: " + solve(ids, Comparator.naturalOrder()));
}
