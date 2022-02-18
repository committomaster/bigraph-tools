#define __STDC_LIMIT_MACROS
#define __STDC_FORMAT_MACROS

#include "glasgow_bigraph_lib.h"
#include <cstring>

extern "C" {
#define CAML_NAME_SPACE
#include <caml/alloc.h>
#include <caml/custom.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>
}

/* Declaring the functions which should be accessible on the C side. */
extern "C" {
CAMLprim value ocaml_gbs_equal(value pat, value tar);
CAMLprim value ocaml_gbs_match_all(value pat, value tar);
CAMLprim value ocaml_gbs_match_one(value pat, value tar);
}

// For working with values/lists
static inline CAMLprim value triple(value a, value b, value c) {
  CAMLparam3(a, b, c);
  CAMLlocal1(triple);

  triple = caml_alloc(3, 0);

  Store_field(triple, 0, a);
  Store_field(triple, 1, b);
  Store_field(triple, 2, c);

  CAMLreturn(triple);
}

static inline CAMLprim value tuple(value a, value b) {
  CAMLparam2(a, b);
  CAMLlocal1(tuple);

  tuple = caml_alloc(2, 0);

  Store_field(tuple, 0, a);
  Store_field(tuple, 1, b);

  CAMLreturn(tuple);
}

static inline CAMLprim value append(value hd, value tl) {
  CAMLparam2(hd, tl);
  CAMLlocal1(result);

  result = tuple(hd, tl);

  CAMLreturn(result);
}

static inline CAMLprim value camlOfIntSet(const std::set<int> & vs) {
  CAMLparam0();
  CAMLlocal1(ls);

  ls = Val_emptylist;
  for (const int i : vs) {
    ls = append(Val_int(i), ls);
  }

  CAMLreturn(ls);
}

CAMLprim value gbs_res_to_ocaml(VertexToVertexMapping m) {
  CAMLparam0();
  CAMLlocal3(nds, edgs, hyp);
  nds = Val_emptylist;
  edgs = Val_emptylist;
  hyp = Val_emptylist;

  if (!m.empty()) {
    std::map<int, int> nodes = gbs_getNodes(m);
    std::map<int, int> edges = gbs_getEdges(m);
    std::map<int, std::set<int>> hedges = gbs_getHyp(m);

    for (const auto& n : nodes) {
      nds = append(tuple(Val_int(n.first), Val_int(n.second)), nds);
    }

    for (const auto& e : edges) {
      edgs = append(tuple(Val_int(e.first), Val_int(e.second)), edgs);
    }

    for (const auto& h : hedges) {
      hyp = append(tuple(Val_int(h.first), camlOfIntSet(h.second)), hyp);
    }
  }
  CAMLreturn(triple(nds, edgs, hyp));
}

CAMLprim value ocaml_gbs_match_one(value pat, value tar) {
  CAMLparam2(pat, tar);

  gbs_match_one(String_val(pat), String_val(tar));

  VertexToVertexMapping res = gbs_nextsol();
  CAMLreturn(gbs_res_to_ocaml(res));
}

CAMLprim value ocaml_gbs_match_all(value pat, value tar) {
  CAMLparam2(pat, tar);
  CAMLlocal1(res);

  res = Val_emptylist;

  gbs_match_all(String_val(pat), String_val(tar));
  VertexToVertexMapping sol = gbs_nextsol();
  while (!sol.empty()) {
    res = append(gbs_res_to_ocaml(sol), res);
    sol = gbs_nextsol();
  }

  CAMLreturn(res);
}

CAMLprim value ocaml_gbs_equal(value pat, value tar) {
  CAMLparam2(pat, tar);
  CAMLlocal1(res);

  res = Val_emptylist;

  gbs_equal(String_val(pat), String_val(tar));
  VertexToVertexMapping sol = gbs_nextsol();
  while (!sol.empty()) {
    res = append(gbs_res_to_ocaml(sol), res);
    sol = gbs_nextsol();
  }

  CAMLreturn(res);
}
