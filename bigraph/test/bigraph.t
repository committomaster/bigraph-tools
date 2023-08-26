Test bigraph library
  $ ./test_match.exe ./files
  $ ./test_inst.exe
  $ ./test_decomp.exe ./files
  $ ./test_brs.exe
  brs
  States: 30
  Transitions: 29
  Occurrences: 4495
  sim_brs
  States: 30
  Transitions: 29
  Occurrences: 4495
  sbrs
  States: 30
  Transitions: 29
  Occurrences: 4495
  sim_sbrs
  States: 30
  Transitions: 29
  Occurrences: 4495
  $ ./test_bug_savannah.exe
  Occurrences:
  {(0, 4), (1, 20), (2, 24), (3, 22), (4, 23)}, {(0, 8)}, {(1, 0), (2, 3), (3, 7)}
  $ ./test_bug_spec.exe
  s1:
  {(0, R:0),(1, T:0),(2, T:0),(3, R:0),(4, M:2),(5, M:2),(6, M:2),(7, M:2),(8, ND:5)}
  2 9 0
  110000000
  000100000
  000011000
  001000000
  000000110
  000000001
  000000000
  000000000
  000000000
  000000000
  000000000
  ({}, {a}, {(5, 1), (6, 1), (8, 1)})
  ({}, {b}, {(4, 1), (5, 1), (8, 1)})
  ({}, {c}, {(8, 1)})
  ({}, {d}, {(6, 1), (7, 1), (8, 1)})
  ({}, {x}, {(4, 1), (7, 1), (8, 1)})
  r:
  {(0, M:2),(1, M:2),(2, M:2),(3, M:2),(4, ND:5)}
  3 5 0
  11000
  00110
  00001
  00000
  00000
  00000
  00000
  00000
  ({}, {a}, {(0, 1), (3, 1), (4, 1)})
  ({}, {b}, {(0, 1), (1, 1), (4, 1)})
  ({}, {c}, {(1, 1), (2, 1), (4, 1)})
  ({}, {d}, {(2, 1), (3, 1), (4, 1)})
  ({}, {x}, {(4, 1)})
  true
  true
  $ ./test_json.exe ./files
  SUCCESS; Bigraph and JSON match: T1
  SUCCESS; Bigraph and JSON match: P6
  SUCCESS; Bigraph and JSON match: T29
  SUCCESS; Bigraph and JSON match: P38
  SUCCESS; Bigraph and JSON match: P12
  SUCCESS; Bigraph and JSON match: T26
  SUCCESS; Bigraph and JSON match: T27
  SUCCESS; Bigraph and JSON match: T4
  SUCCESS; Bigraph and JSON match: P34
  SUCCESS; Bigraph and JSON match: T22
  SUCCESS; Bigraph and JSON match: P17
  SUCCESS; Bigraph and JSON match: T25
  SUCCESS; Bigraph and JSON match: P30
  SUCCESS; Bigraph and JSON match: P2
  SUCCESS; Bigraph and JSON match: T19
  SUCCESS; Bigraph and JSON match: P27
  SUCCESS; Bigraph and JSON match: P29
  SUCCESS; Bigraph and JSON match: T13
  SUCCESS; Bigraph and JSON match: P14
  SUCCESS; Bigraph and JSON match: T6
  SUCCESS; Bigraph and JSON match: P5
  SUCCESS; Bigraph and JSON match: P18
  SUCCESS; Bigraph and JSON match: T23
  SUCCESS; Bigraph and JSON match: T9
  SUCCESS; Bigraph and JSON match: P23
  SUCCESS; Bigraph and JSON match: T20
  SUCCESS; Bigraph and JSON match: P16
  SUCCESS; Bigraph and JSON match: P35
  SUCCESS; Bigraph and JSON match: P4
  SUCCESS; Bigraph and JSON match: P28
  SUCCESS; Bigraph and JSON match: P24
  SUCCESS; Bigraph and JSON match: T15
  SUCCESS; Bigraph and JSON match: T11
  SUCCESS; Bigraph and JSON match: P25
  SUCCESS; Bigraph and JSON match: P33
  SUCCESS; Bigraph and JSON match: T8
  SUCCESS; Bigraph and JSON match: T14
  SUCCESS; Bigraph and JSON match: T12
  SUCCESS; Bigraph and JSON match: T16
  SUCCESS; Bigraph and JSON match: P31
  SUCCESS; Bigraph and JSON match: T28
  SUCCESS; Bigraph and JSON match: P1
  SUCCESS; Bigraph and JSON match: P19
  SUCCESS; Bigraph and JSON match: T3
  SUCCESS; Bigraph and JSON match: P37
  SUCCESS; Bigraph and JSON match: T21
  SUCCESS; Bigraph and JSON match: P32
  SUCCESS; Bigraph and JSON match: P36
  SUCCESS; Bigraph and JSON match: P21
  SUCCESS; Bigraph and JSON match: T7
  SUCCESS; Bigraph and JSON match: P15
  SUCCESS; Bigraph and JSON match: P22
  SUCCESS; Bigraph and JSON match: T24
  SUCCESS; Bigraph and JSON match: P39
  SUCCESS; Bigraph and JSON match: T18
  SUCCESS; Bigraph and JSON match: T5
  SUCCESS; Bigraph and JSON match: P11
  SUCCESS; Bigraph and JSON match: P40
  SUCCESS; Bigraph and JSON match: P10
  SUCCESS; Bigraph and JSON match: P26
  SUCCESS; Bigraph and JSON match: P3
  SUCCESS; Bigraph and JSON match: T17
  SUCCESS; Bigraph and JSON match: T2
  SUCCESS; Bigraph and JSON match: T10
  SUCCESS; Bigraph and JSON match: P8
  SUCCESS; Bigraph and JSON match: P13
  SUCCESS; Bigraph and JSON match: P9
  SUCCESS; Bigraph and JSON match: P20
  SUCCESS; Bigraph and JSON match: P7
  DONE
