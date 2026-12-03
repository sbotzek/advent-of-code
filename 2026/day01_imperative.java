import java.util.HashMap;
import java.util.ArrayList;

long solve(List<Integer> ids, Comparator<Long> better) {
    // calculate counts
    var counts = new HashMap<Integer, Long>();
    for (var id : ids) {
        var count = counts.getOrDefault(id, 0L);
        counts.put(id, count + 1);
    }

    // sorted entries by count (value)
    var uniqueIds = new ArrayList<>(counts.keySet());
    uniqueIds.sort((l, r) -> better.compare(counts.get(l), counts.get(r)));

    // find answer
    long answer = 1;
    for (int i = 0; i < 3 && i < uniqueIds.size(); ++i) {
        answer *= uniqueIds.get(i);
    }

    return answer;
}

void main() throws IOException {
    var ids = new ArrayList<Integer>();
    for (var line : Files.readAllLines(Path.of("day01.input"))) {
        ids.add(Integer.valueOf(line));
    }

    IO.println("Part1: " + solve(ids, Comparator.reverseOrder()));
    IO.println("Part2: " + solve(ids, Comparator.naturalOrder()));
}
