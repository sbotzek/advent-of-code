; my inefficient but fun solution
(ns day03
  (:require [clojure.string :as str]))

(defn char->tile
  [c]
  (case c
    \. :ground
    \# :tree
    (throw (ex-info (str "bad tile: " c) {:char c}))))

(defn square?
  [grid coords]
  (every? #(= :tree (get-in grid %)) coords))

(defn generate-squares
  [w h]
  (for [y (range h)
        x (range w)
        dx (range 1 (min (- w x) (- h y)))]
    [[x y] [(+ x dx) y] [x (+ y dx)] [(+ x dx) (+ y dx)]]))

(defn generate-rotated-squares
  [w h]
  (for [y (range h)
        x (range w)
        dx (range 1 (- w x))
        dy (range (- h y))]
    [[x y] [(+ x dx) (+ y dy)] [(- x dy) (+ y dx)] [(+ dx (- x dy)) (+ y dx dy)]]))

(defn load-grid
  [filename]
  (->> (slurp filename)
       (str/split-lines)
       (mapv #(mapv char->tile %))))

(defn solve
  [filename square-generator]
  (let [grid (load-grid filename)
        height (count grid)
        width (count (first grid))]
    (->> (square-generator width height)
         (filter (partial square? grid))
         (count))))

(println (solve "day03.input" generate-squares))
(println (solve "day03.input" generate-rotated-squares))
