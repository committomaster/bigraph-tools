#include "src/cadical.hpp"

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
CAMLprim value ocaml_cadical_new(value unit);
CAMLprim value ocaml_cadical_solve(value solver);
CAMLprim value ocaml_cadical_simplify(value solver, value rounds);
CAMLprim value ocaml_cadical_add_clause_empty (value solver);
CAMLprim value ocaml_cadical_add_clause_unit (value solver, value l);
CAMLprim value ocaml_cadical_add_clause_binary (value solver, value l0, value l1);
CAMLprim value ocaml_cadical_add_clause_ternary (value solver, value l0, value l1, value l2);
CAMLprim value ocaml_cadical_add_clause_quaternary (value solver,value l0, value l1, value l2, value l3);
CAMLprim value ocaml_cadical_add_clause(value solver, value c);
CAMLprim value ocaml_cadical_value(value solver, value v);
CAMLprim value ocaml_cadical_get_option(value solver, value name);
CAMLprim value ocaml_cadical_set_option(value solver, value name, value v);
CAMLprim value ocaml_cadical_print_statistics(value solver);
CAMLprim value ocaml_cadical_solve_all(value solver, value vars);
CAMLprim value ocaml_cadical_vars(value solver);
CAMLprim value ocaml_cadical_irredundant(value solver);
CAMLprim value ocaml_cadical_redundant(value solver);
}

#define solver_val(v) (*((CaDiCaL::Solver **)Data_custom_val(v)))

static inline void fin_solver(value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);
  delete _solver;

  CAMLreturn0;
}

static struct custom_operations cadical_ops = {
    (char *)"ocaml_cadical",   fin_solver,
    custom_compare_default,    custom_hash_default,
    custom_serialize_default,  custom_deserialize_default,
    custom_compare_ext_default};

CAMLprim value ocaml_cadical_new(value unit) {
  CAMLparam1(unit);
  CAMLlocal1(result);

  CaDiCaL::Solver *solver = new CaDiCaL::Solver;

  result = caml_alloc_custom(&cadical_ops, sizeof(CaDiCaL::Solver *), 1024 * 1024,
                             50 * 1024 * 1024);
  solver_val(result) = solver;

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_solve(value solver) {
  CAMLparam1(solver);
  CAMLlocal1(result);

  CaDiCaL::Solver *_solver = solver_val(solver);
  result = Val_int(_solver->solve ());

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_simplify(value solver, value rounds) {
  CAMLparam2(solver, rounds);
  CAMLlocal1(result);

  CaDiCaL::Solver *_solver = solver_val(solver);
  result = Val_int(_solver->simplify (Int_val(rounds)));

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_add_clause_empty (value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_add_clause_unit (value solver, value l) {
  CAMLparam2(solver, l);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->add (Int_val(l));
  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_add_clause_binary (value solver, value l0, value l1) {
  CAMLparam3(solver, l0, l1);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->add (Int_val(l0));
  _solver->add (Int_val(l1));
  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_add_clause_ternary (value solver, value l0, value l1, value l2) {
  CAMLparam4(solver, l0, l1, l2);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->add (Int_val(l0));
  _solver->add (Int_val(l1));
  _solver->add (Int_val(l2));
  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_add_clause_quaternary (value solver,value l0, value l1, value l2, value l3) {
  CAMLparam5(solver, l0, l1, l2, l3);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->add (Int_val(l0));
  _solver->add (Int_val(l1));
  _solver->add (Int_val(l2));
  _solver->add (Int_val(l3));
  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_add_clause(value solver, value lits) {
  CAMLparam2(solver, lits);

  CaDiCaL::Solver *_solver = solver_val(solver);

  while (lits != Val_emptylist) {
    _solver->add (Int_val(Field(lits, 0)));
    lits = Field(lits, 1);
  }

  _solver->add (0);

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_value(value solver, value lit) {
  CAMLparam2(solver, lit);
  CAMLlocal1(result);

  CaDiCaL::Solver *_solver = solver_val(solver);
  result = Val_int(_solver->val (Int_val(lit)));

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_get_option(value solver, value name) {
  CAMLparam2(solver, name);
  CAMLlocal1(result);

  CaDiCaL::Solver *_solver = solver_val(solver);
  result = Val_int(_solver->get (String_val(name)));

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_set_option(value solver, value name, value v) {
  CAMLparam3(solver, name, v);
  CAMLlocal1(result);

  CaDiCaL::Solver *_solver = solver_val(solver);
  result = Val_bool(_solver->set (String_val(name), Int_val(v)));

  CAMLreturn(result);
}

CAMLprim value ocaml_cadical_print_statistics(value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);
  _solver->statistics ();

  CAMLreturn(Val_unit);
}

CAMLprim value ocaml_cadical_vars(value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);

  CAMLreturn(Val_int(_solver->vars()));
}

CAMLprim value ocaml_cadical_redundant(value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);

  CAMLreturn(caml_copy_int64(_solver->redundant()));
}

CAMLprim value ocaml_cadical_irredundant(value solver) {
  CAMLparam1(solver);

  CaDiCaL::Solver *_solver = solver_val(solver);

  CAMLreturn(caml_copy_int64(_solver->irredundant()));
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

CAMLprim value build_solution(CaDiCaL::Solver *_solver) {
  CAMLparam0();
  CAMLlocal1(result);

  result = Val_emptylist;

  for (int i = 1; i <= _solver->vars(); i++) {
    if (_solver->val(i) > 0) {
      result = append(Val_int(i), result);
    }
  }

  CAMLreturn(result);
}

// Only return true vars in each solution
CAMLprim value ocaml_cadical_solve_all(value solver, value vars) {
  CAMLparam2(solver, vars);
  CAMLlocal3(x, result, block_sol);

  CaDiCaL::Solver *_solver = solver_val(solver);

  result = Val_emptylist;

  if (vars == Val_emptylist) {
    while (_solver->solve() == 10) {
      block_sol = build_solution(_solver);
      for (int i = 1; i <= _solver->vars(); i++) {
        _solver->add ((_solver->val(i) > 0)? -i: i);
      }
      _solver->add (0);
      result = append(block_sol, result);
    }
  } else {
    while (_solver->solve() == 10) {
      block_sol = build_solution(_solver);
      x = vars;
      while (x != Val_emptylist) {
        int i = Int_val(Field(x, 0));
        _solver->add ((_solver->val(i) > 0)? -i: i);
        x = Field(x, 1);
      }
      _solver->add (0);
      result = append(block_sol, result);
    }
  }

  CAMLreturn(result);
}
