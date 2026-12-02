(ns day01
  (:require [clojure.string :as str]))

(defn load-ids
  [filename]
  (->> (slurp filename)
       (str/split-lines)
       (map parse-long)))

(defn solve
  [better? filename]
  (->> (load-ids filename)
       (frequencies)
       (sort-by val better?)
       (take 3)
       (map key)
       (apply *)))

(def part1 (partial solve >))
(def part2 (partial solve <))

(println (time (part1 "day01.input"))) ; 294403265
(println (time (part2 "day01.input"))) ; 27766011
