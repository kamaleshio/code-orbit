enum ProblemTopic {
  array('Array'),
  string('String'),
  hashTable('Hash Table'),
  dynamicProgramming('Dynamic Programming'),
  math('Math'),
  sorting('Sorting & Searching'),
  greedy('Greedy'),
  depthFirstSearch('DFS & BFS'),
  tree('Tree'),
  binarySearch('Binary Search'),
  matrix('Matrix'),
  twoPointers('Two Pointers'),
  bitManipulation('Bit Manipulation'),
  stack('Stack & Queue'),
  heap('Heap / Priority Queue'),
  graph('Graph'),
  linkedList('Linked List'),
  trie('Trie'),
  recursion('Recursion & Backtracking'),
  design('Design'),
  other('Other');

  const ProblemTopic(this.displayName);

  final String displayName;

  static List<ProblemTopic> get all => values;

  static ProblemTopic fromString(String value) {
    return ProblemTopic.values.firstWhere(
      (t) =>
          t.name.toLowerCase() == value.toLowerCase() ||
          t.displayName.toLowerCase() == value.toLowerCase(),
      orElse: () => ProblemTopic.other,
    );
  }
}
