#!/usr/bin/env python3
"""HyperAudrey: a finite, evidence-qualified AND/OR inference experiment.

The engine decides grounded derivability in an explicitly supplied positive,
ground, reusable-proposition fragment. It is not a theorem checker. A native
replay receipt is supplied evidence; Python checks its identity fields but does
not authenticate it or replay a native term. Search scores never change closure.
"""
from __future__ import annotations

import argparse
from collections import defaultdict, deque
from copy import deepcopy
import hashlib
import itertools
import json
import math
from pathlib import Path
import sys
from typing import Any


SCHEMA_VERSION = 1
SEMANTICS = "finite-positive-ground-reusable"


class FragmentError(ValueError):
    """Malformed fragment, as distinct from an unavailable supplier."""


def canonical_sha256(value: Any) -> str:
    encoded = json.dumps(value, sort_keys=True, separators=(",", ":"),
                         ensure_ascii=False, allow_nan=False).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def _unique(items: list[dict], label: str) -> dict[str, dict]:
    result: dict[str, dict] = {}
    for item in items:
        key = item.get("id")
        if not isinstance(key, str) or not key:
            raise FragmentError(f"{label} requires nonempty string IDs")
        if key in result:
            raise FragmentError(f"duplicate {label} ID: {key}")
        result[key] = item
    return result


def input_ports(rule: dict) -> list[dict]:
    """Normalize without losing occurrence order, multiplicity or bindings."""
    ports = []
    seen = set()
    for ordinal, value in enumerate(rule.get("premises", [])):
        if isinstance(value, str):
            port = {"id": f"{rule['id']}:input:{ordinal}", "judgment": value}
        elif isinstance(value, dict):
            port = deepcopy(value)
            port.setdefault("id", f"{rule['id']}:input:{ordinal}")
        else:
            raise FragmentError(f"invalid premise in rule {rule['id']}")
        if not isinstance(port.get("judgment"), str):
            raise FragmentError(f"missing judgment at {rule['id']} input {ordinal}")
        if (not isinstance(port.get("id"), str) or not port["id"] or port["id"] in seen
                or port["id"] == f"{rule['id']}:output:0"):
            raise FragmentError(f"missing or repeated port ID in {rule['id']}")
        if "ordinal" in port and port["ordinal"] != ordinal:
            raise FragmentError(f"inconsistent port ordinal in {rule['id']}")
        if "role" in port and port["role"] != "input":
            raise FragmentError(f"incorrect input role in {rule['id']}")
        seen.add(port["id"])
        port["ordinal"] = ordinal
        port["role"] = "input"
        ports.append(port)
    return ports


class Fragment:
    def __init__(self, snapshot: dict):
        self.snapshot = deepcopy(snapshot)
        if snapshot.get("schema_version") != SCHEMA_VERSION:
            raise FragmentError("unsupported schema_version")
        if snapshot.get("semantics", SEMANTICS) != SEMANTICS:
            raise FragmentError("only finite positive ground reusable propositions are supported")
        for key in ("snapshot_id", "profile", "environment", "context"):
            if not isinstance(snapshot.get(key), str) or not snapshot[key]:
                raise FragmentError(f"snapshot requires nonempty {key}")
        if snapshot.get("resource_mode", "reusable") != "reusable":
            raise FragmentError("linear/consumable resources are unsupported")
        self.judgments = _unique(self.snapshot.get("judgments", []), "judgment")
        self.rules = _unique(self.snapshot.get("rules", []), "rule")
        self.seeds = _unique(self.snapshot.get("seeds", []), "seed")
        self.evidence = _unique(self.snapshot.get("evidence", []), "evidence")
        if set(self.rules) & set(self.seeds):
            raise FragmentError("rule and seed IDs must occupy distinct namespaces")
        for judgment in self.judgments.values():
            if not isinstance(judgment.get("statement"), str) or not judgment["statement"]:
                raise FragmentError(f"judgment {judgment['id']} has no statement identity")
            for key in ("context", "environment", "profile"):
                judgment.setdefault(key, self.snapshot[key])
                if not isinstance(judgment[key], str) or not judgment[key]:
                    raise FragmentError(f"judgment {judgment['id']} has invalid {key}")
            judgment.setdefault("universes", [])
        self.ports = {key: input_ports(rule) for key, rule in self.rules.items()}
        for key, rule in self.rules.items():
            if rule.get("conclusion") not in self.judgments:
                raise FragmentError(f"unknown conclusion of {key}")
            for port in self.ports[key]:
                if port["judgment"] not in self.judgments:
                    raise FragmentError(f"unknown premise {port['judgment']} of {key}")
        for seed in self.seeds.values():
            if seed.get("judgment") not in self.judgments:
                raise FragmentError(f"unknown judgment of {seed['id']}")
        self.digest = canonical_sha256(self.snapshot)
        self._state_digest = self._runtime_state_digest()

    def _runtime_state_digest(self) -> str:
        # Include derived indexes too: replacing an index entry or mutating a
        # normalized port must not silently change a pinned fragment's meaning.
        return canonical_sha256({"snapshot": self.snapshot, "judgments": self.judgments,
                                 "rules": self.rules, "seeds": self.seeds,
                                 "evidence": self.evidence, "ports": self.ports})

    def _ensure_unchanged(self) -> None:
        if self._runtime_state_digest() != self._state_digest:
            raise FragmentError("fragment mutated after capture; construct a new Fragment for updates")

    def judgment_identity(self, judgment: str) -> dict:
        j = self.judgments[judgment]
        return {k: deepcopy(j[k]) for k in
                ("id", "statement", "context", "environment", "profile", "universes")}

    def interface(self, subject: str) -> dict:
        self._ensure_unchanged()
        if subject in self.seeds:
            seed = self.seeds[subject]
            return {"kind": "seed", "id": subject,
                    "judgment": self.judgment_identity(seed["judgment"])}
        if subject in self.rules:
            rule = self.rules[subject]
            return {"kind": "rule", "id": subject,
                    "inputs": [{**port, "identity": self.judgment_identity(port["judgment"])}
                               for port in self.ports[subject]],
                    "conclusion": self.judgment_identity(rule["conclusion"]),
                    "native_witness": rule.get("native_witness"),
                    "substitution": rule.get("substitution", {})}
        raise FragmentError(f"unknown supplier: {subject}")

    def interface_sha256(self, subject: str) -> str:
        return canonical_sha256(self.interface(subject))

    def supplier_diagnostics(self, subject: str) -> list[str]:
        is_rule = subject in self.rules
        supplier = self.rules[subject] if is_rule else self.seeds[subject]
        target = supplier["conclusion"] if is_rule else supplier["judgment"]
        j = self.judgments[target]
        errors = []
        policy = self.snapshot.get("policy", {})
        # v0 has one active context and one pinned environment. Explicit foreign
        # identities may be retained for diagnostics, but are not current supply.
        for key in ("context", "environment"):
            if j[key] != self.snapshot[key]:
                errors.append(f"outside_active_{key}")
        if j["profile"] not in policy.get("allowed_profiles", [self.snapshot["profile"]]):
            errors.append("unsupported_profile")
        if is_rule:
            for port in self.ports[subject]:
                p = self.judgments[port["judgment"]]
                for key in ("context", "environment", "profile"):
                    if p[key] != j[key]:
                        errors.append(f"input_{port['ordinal']}_{key}_mismatch")
            for key in ("context", "environment", "profile"):
                if key in supplier and supplier[key] != j[key]:
                    errors.append(f"rule_{key}_mismatch")
        evidence_id = supplier.get("witness" if is_rule else "evidence")
        evidence = self.evidence.get(evidence_id)
        if evidence is None:
            return errors + ["missing_evidence"]
        if evidence.get("status") != "valid":
            errors.append("evidence_" + str(evidence.get("status", "unknown")))
        if evidence.get("subject") != subject:
            errors.append("evidence_subject_mismatch")
        for key in ("context", "environment", "profile"):
            if evidence.get(key) != j[key]:
                errors.append(f"evidence_{key}_mismatch")
        if evidence.get("interface_sha256") != self.interface_sha256(subject):
            errors.append("evidence_interface_mismatch")
        artifact = supplier.get("artifact_sha256")
        if not isinstance(artifact, str) or len(artifact) != 64 or any(
                c not in "0123456789abcdef" for c in artifact):
            errors.append("missing_or_invalid_artifact_identity")
        elif evidence.get("artifact_sha256") != artifact:
            errors.append("evidence_artifact_mismatch")
        kind = evidence.get("kind")
        if kind == "fixture":
            if j["profile"] != "synthetic":
                errors.append("fixture_evidence_outside_synthetic_profile")
        elif kind == "assumption":
            if is_rule:
                errors.append("assumption_cannot_supply_rule")
            if evidence.get("context") == "global":
                errors.append("local_assumption_cannot_be_global")
        elif kind == "native_replay":
            for key in ("source", "revision", "checker", "checker_version", "receipt_sha256"):
                if not isinstance(evidence.get(key), str) or not evidence[key]:
                    errors.append(f"missing_native_{key}")
            receipt = evidence.get("receipt_sha256", "")
            if (not isinstance(receipt, str) or len(receipt) != 64
                    or any(c not in "0123456789abcdef" for c in receipt)):
                errors.append("invalid_native_receipt_identity")
            if evidence.get("check_status") != "passed":
                errors.append("native_replay_not_passed")
            if evidence.get("replay_scope") not in ("interface", "term"):
                errors.append("unsupported_native_replay_scope")
            axioms = evidence.get("axioms")
            if not isinstance(axioms, list) or not all(isinstance(a, str) for a in axioms):
                errors.append("missing_native_axiom_inventory")
            else:
                allowed = set(policy.get("allowed_axioms", []))
                if any(a not in allowed for a in axioms):
                    errors.append("disallowed_native_axiom")
                if "sorryAx" in axioms:
                    errors.append("unchecked_sorry_axiom")
        else:
            errors.append("unsupported_evidence_kind")
        return sorted(set(errors))

    def eligible(self) -> tuple[dict[str, dict], dict[str, dict], dict[str, list[str]]]:
        failures = {}
        seeds = {}
        rules = {}
        for subject in sorted(self.seeds):
            reasons = self.supplier_diagnostics(subject)
            if reasons:
                failures[subject] = reasons
            else:
                seeds[subject] = self.seeds[subject]
        for subject in sorted(self.rules):
            reasons = self.supplier_diagnostics(subject)
            if reasons:
                failures[subject] = reasons
            else:
                rules[subject] = self.rules[subject]
        return seeds, rules, failures

    def closure(self) -> dict:
        """Premise-counter forward chaining; each occurrence decrements once.

        A judgment is queued only on first insertion. Thus every chosen witness
        refers strictly backwards in discovery order, even in a cyclic rule set.
        Recompute on each query, so changing/removing evidence cannot reuse stale
        positive answers. This v0 deliberately has no incremental cache.
        """
        self._ensure_unchanged()
        seeds, rules, failures = self.eligible()
        witnesses = {}
        agenda = deque()
        waiting = defaultdict(list)
        remaining = {}

        def insert(judgment: str, supplier: str, kind: str):
            if judgment in witnesses:
                return
            ports = self.ports[supplier] if kind == "rule" else []
            witness = {"judgment": judgment, "supplier": supplier, "kind": kind,
                       "inputs": deepcopy(ports), "rank": len(witnesses),
                       "depth": 0 if not ports else 1 + max(witnesses[p["judgment"]]["depth"]
                                                           for p in ports)}
            witness["evidence"] = (rules[supplier]["witness"] if kind == "rule"
                                   else seeds[supplier]["evidence"])
            witnesses[judgment] = witness
            agenda.append(judgment)

        for key, rule in rules.items():
            remaining[key] = len(self.ports[key])
            for port in self.ports[key]:
                waiting[port["judgment"]].append(key)
        for key, seed in seeds.items():
            insert(seed["judgment"], key, "seed")
        for key, rule in rules.items():
            if not remaining[key]:
                insert(rule["conclusion"], key, "rule")
        occurrence_visits = 0
        while agenda:
            judgment = agenda.popleft()
            for rule_id in waiting[judgment]:
                occurrence_visits += 1
                remaining[rule_id] -= 1
                if remaining[rule_id] == 0:
                    insert(rules[rule_id]["conclusion"], rule_id, "rule")
        return {"snapshot_id": self.snapshot["snapshot_id"], "snapshot_sha256": self.digest,
                "semantics": SEMANTICS, "derived": sorted(witnesses),
                "not_derived": sorted(set(self.judgments) - witnesses.keys()),
                "witnesses": witnesses, "ineligible_suppliers": failures,
                "eligible_rules": sorted(rules), "eligible_seeds": sorted(seeds),
                "metrics": {"derived_count": len(witnesses),
                            "premise_occurrence_visits": occurrence_visits},
                "assurance": "derived_in_fragment_only",
                "native_verification": "not_performed_by_this_engine"}

    def witness_dag(self, target: str, closure: dict | None = None) -> dict | None:
        self._ensure_unchanged()
        if closure is not None and closure.get("snapshot_sha256") != self.digest:
            raise FragmentError("closure belongs to a different snapshot")
        # A caller-supplied dictionary is not an authenticated closure result.
        # Recompute rather than trusting its witnesses, even if its hash matches.
        return self._witness_dag(target, self.closure())

    def _witness_dag(self, target: str, closure: dict) -> dict | None:
        if target not in closure["witnesses"]:
            return None
        selected = set()

        def visit(node: str):
            if node in selected:
                return
            selected.add(node)
            for port in closure["witnesses"][node]["inputs"]:
                visit(port["judgment"])

        visit(target)
        nodes = sorted((closure["witnesses"][j] for j in selected), key=lambda x: x["rank"])
        leaves = [n for n in nodes if n["kind"] == "seed"]
        return {"target": target, "nodes": nodes,
                "seed_suppliers": sorted(n["supplier"] for n in leaves),
                "assumptions": sorted(n["judgment"] for n in leaves
                                      if self.evidence[n["evidence"]]["kind"] == "assumption")}

    def candidates(self, target: str, *, max_candidates: int = 16,
                   max_depth: int = 32, max_expansions: int = 1024,
                   scores: dict[str, float] | None = None) -> dict:
        """Bounded backward route proposals with joint missing-input bundles.

        Heuristic scores order proposals only. The target must already have a
        grounded witness before any proposal is called available. Cyclic paths
        are diagnostics, never premise-free proofs. Missing leaf bundles are
        sufficient conditional inputs for the displayed route, not guaranteed
        weakest hypotheses or all possible routes.
        """
        if target not in self.judgments:
            raise FragmentError(f"unknown target {target}")
        if min(max_candidates, max_depth, max_expansions) < 1:
            raise FragmentError("candidate budgets must be positive")
        scores = scores or {}
        if not all(isinstance(v, (int, float)) and math.isfinite(v) for v in scores.values()):
            raise FragmentError("ranking scores must be finite numbers")
        closure = self.closure()
        _, eligible_rules, failures = self.eligible()
        by_head = defaultdict(list)
        for rule_id, rule in eligible_rules.items():
            by_head[rule["conclusion"]].append(rule_id)
        for rules in by_head.values():
            rules.sort(key=lambda key: (-scores.get(key, 0.0), key))
        budget = {"expansions": 0, "exhausted": False}
        cycles = []

        def expand(judgment: str, stack: tuple[str, ...], depth: int,
                   force_rule: bool = False) -> list[dict]:
            if judgment in closure["witnesses"] and not force_rule:
                return [{"judgment": judgment, "available": True, "missing": [],
                         "route": {"reuse_grounded": judgment}}]
            if judgment in stack:
                cycles.append(list(stack + (judgment,)))
                return []
            if depth == 0 or budget["expansions"] >= max_expansions:
                budget["exhausted"] = True
                return []
            budget["expansions"] += 1
            suppliers = by_head.get(judgment, [])
            if not suppliers:
                if judgment in closure["witnesses"]:
                    return [{"judgment": judgment, "available": True, "missing": [],
                             "route": {"reuse_grounded": judgment}}]
                return [{"judgment": judgment, "available": False, "missing": [judgment],
                         "route": {"unavailable_input": judgment}}]
            proposals = []
            for rule_id in suppliers:
                child_choices = []
                for port in self.ports[rule_id]:
                    choices = expand(port["judgment"], stack + (judgment,), depth - 1)
                    if not choices:
                        child_choices = None
                        break
                    child_choices.append(choices)
                if child_choices is None:
                    continue
                # Each selected child supplies one ordered port, preserving duplicates.
                for choice in itertools.product(*child_choices):
                    missing = sorted({m for child in choice for m in child["missing"]})
                    proposals.append({"judgment": judgment, "available": not missing,
                                      "missing": missing, "rule": rule_id,
                                      "score": scores.get(rule_id, 0.0),
                                      "route": {"rule": rule_id, "inputs": [
                                          {"port": port["id"], "ordinal": port["ordinal"],
                                           "judgment": port["judgment"], "route": child["route"]}
                                          for port, child in zip(self.ports[rule_id], choice)]}})
                    if len(proposals) >= max_candidates:
                        # Conservative: exactly reaching the bound can still be complete,
                        # but never silently assert completeness after truncation.
                        budget["exhausted"] = True
                        return proposals
            return proposals

        proposals = expand(target, (), max_depth, force_rule=True)
        for proposal in proposals:
            if proposal["available"] and target not in closure["witnesses"]:
                raise AssertionError("backward proposal disagrees with grounded closure")
            proposal["status"] = ("available_in_fragment" if proposal["available"]
                                  else "conditional_candidate")
            proposal["native_verified"] = False
        relevant_failures = {s: reasons for s, reasons in failures.items()
                             if ((s in self.rules and self.rules[s]["conclusion"] == target)
                                 or (s in self.seeds and self.seeds[s]["judgment"] == target))}
        return {"snapshot_id": self.snapshot["snapshot_id"], "snapshot_sha256": self.digest,
                "target": target, "candidates": proposals,
                "cycle_paths": cycles, "budget": budget,
                "ineligible_target_suppliers": relevant_failures,
                "scope": "bounded supplied fragment; sufficient bundles, not weakest hypotheses",
                "ranking_authority": "ordering only; no effect on exact closure"}

    def query(self, target: str, **candidate_options) -> dict:
        if target not in self.judgments:
            raise FragmentError(f"unknown target {target}")
        closure = self.closure()
        derived = target in closure["witnesses"]
        return {"snapshot_id": self.snapshot["snapshot_id"], "snapshot_sha256": self.digest,
                "target": self.judgment_identity(target),
                "status": "derived_in_fragment" if derived else "not_derived_in_fragment",
                "native_verified": False,
                "native_verification": "requires independent native replay of constructed term",
                "witness": self._witness_dag(target, closure),
                "search": self.candidates(target, **candidate_options),
                "ineligible_suppliers": closure["ineligible_suppliers"]}


def to_incidence_dual(snapshot: dict) -> dict:
    """Swap incidence roles, not logical direction; preserve all original data."""
    Fragment(snapshot)  # Validate identities and endpoints first.
    vertices = []
    incidences = []
    for rule in snapshot.get("rules", []):
        metadata = {k: deepcopy(v) for k, v in rule.items() if k not in ("premises", "conclusion")}
        vertices.append({"id": rule["id"], "metadata": metadata,
                         "premises_present": "premises" in rule})
        for ordinal, original in enumerate(rule.get("premises", [])):
            port = input_ports(rule)[ordinal]
            incidences.append({"vertex": rule["id"], "hyperedge": port["judgment"],
                               "role": "input", "ordinal": ordinal, "port": port["id"],
                               "original_input": deepcopy(original)})
        incidences.append({"vertex": rule["id"], "hyperedge": rule["conclusion"],
                           "role": "output", "ordinal": 0,
                           "port": f"{rule['id']}:output:0"})
    return {"schema": "hyperaudrey-incidence-dual-v1",
            "metadata": {k: deepcopy(v) for k, v in snapshot.items() if k not in ("judgments", "rules")},
            "vertices": vertices, "hyperedges": deepcopy(snapshot.get("judgments", [])),
            "incidences": incidences,
            "interpretation": "role labels retain inference direction; no converse rule is created"}


def from_incidence_dual(dual: dict) -> dict:
    if dual.get("schema") != "hyperaudrey-incidence-dual-v1":
        raise FragmentError("unsupported incidence dual")
    result = deepcopy(dual["metadata"])
    result["judgments"] = deepcopy(dual["hyperedges"])
    result["rules"] = []
    incidence = defaultdict(list)
    for edge in dual["incidences"]:
        if edge.get("role") not in ("input", "output"):
            raise FragmentError("unknown incidence role")
        incidence[edge["vertex"]].append(edge)
    vertex_ids = [v["id"] for v in dual["vertices"]]
    if len(set(vertex_ids)) != len(vertex_ids) or set(incidence) - set(vertex_ids):
        raise FragmentError("duplicate or unknown dual vertex")
    for vertex in dual["vertices"]:
        rule = deepcopy(vertex["metadata"])
        if rule.get("id") != vertex["id"]:
            raise FragmentError("dual vertex identity mismatch")
        edges = incidence[vertex["id"]]
        outputs = [e for e in edges if e["role"] == "output"]
        inputs = sorted((e for e in edges if e["role"] == "input"), key=lambda e: e["ordinal"])
        if len(outputs) != 1 or outputs[0]["ordinal"] != 0:
            raise FragmentError("rule needs one output incidence")
        if outputs[0]["port"] != f"{rule['id']}:output:0":
            raise FragmentError("output incidence identity mismatch")
        if [e["ordinal"] for e in inputs] != list(range(len(inputs))):
            raise FragmentError("input ordinals must be contiguous and unique")
        if vertex.get("premises_present"):
            rule["premises"] = [deepcopy(e["original_input"]) for e in inputs]
        elif inputs:
            raise FragmentError("unexpected input incidences")
        rule["conclusion"] = outputs[0]["hyperedge"]
        for port, edge in zip(input_ports(rule), inputs):
            if port["judgment"] != edge["hyperedge"] or port["id"] != edge["port"]:
                raise FragmentError("incidence/input identity mismatch")
        result["rules"].append(rule)
    Fragment(result)
    return result


def fixture_snapshot(vertices: list[str], rules: list[tuple[str, list[str], str]],
                     seeds: list[str], *, snapshot_id: str = "synthetic-v1") -> dict:
    """Build explicitly synthetic evidence; never use this for native assurance."""
    snapshot = {"schema_version": SCHEMA_VERSION, "snapshot_id": snapshot_id,
                "semantics": SEMANTICS, "resource_mode": "reusable", "profile": "synthetic",
                "environment": "hyperaudrey-synthetic-v1", "context": "fixture-context",
                "judgments": [{"id": j, "statement": j} for j in vertices],
                "rules": [{"id": key, "premises": premises, "conclusion": conclusion,
                           "witness": f"evidence:{key}",
                           "artifact_sha256": canonical_sha256([key, premises, conclusion])}
                          for key, premises, conclusion in rules],
                "seeds": [{"id": f"seed:{j}", "judgment": j, "evidence": f"evidence:seed:{j}",
                           "artifact_sha256": canonical_sha256(["synthetic-seed", j])} for j in seeds],
                "evidence": [], "policy": {"allowed_profiles": ["synthetic"], "allowed_axioms": []}}
    restamp_fixture_evidence(snapshot)
    return snapshot


def restamp_fixture_evidence(snapshot: dict) -> None:
    """Explicit fixture constructor only; no native receipts can be forged here."""
    if snapshot.get("profile") != "synthetic":
        raise FragmentError("fixture stamping is restricted to synthetic profile")
    fragment = Fragment(snapshot)
    snapshot["evidence"] = []
    for subject, supplier in list(fragment.seeds.items()) + list(fragment.rules.items()):
        target = supplier.get("judgment", supplier.get("conclusion"))
        j = fragment.judgments[target]
        snapshot["evidence"].append({"id": supplier.get("evidence", supplier.get("witness")),
                                     "kind": "fixture", "status": "valid", "subject": subject,
                                     "context": j["context"], "environment": j["environment"],
                                     "profile": j["profile"], "artifact_sha256": supplier["artifact_sha256"],
                                     "interface_sha256": fragment.interface_sha256(subject)})


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=["query", "closure", "candidates", "dual", "undual", "interface"])
    parser.add_argument("snapshot", type=Path)
    parser.add_argument("target", nargs="?")
    parser.add_argument("--scores", type=Path, help="JSON rule-score map; ordering only")
    parser.add_argument("--max-candidates", type=int, default=16)
    parser.add_argument("--max-depth", type=int, default=32)
    parser.add_argument("--max-expansions", type=int, default=1024)
    args = parser.parse_args(argv)
    try:
        data = json.loads(args.snapshot.read_text(encoding="utf-8"))
        if args.operation == "dual":
            result = to_incidence_dual(data)
        elif args.operation == "undual":
            result = from_incidence_dual(data)
        else:
            fragment = Fragment(data)
            if args.operation == "closure":
                result = fragment.closure()
            elif args.operation == "interface":
                result = {"interface": fragment.interface(args.target),
                          "interface_sha256": fragment.interface_sha256(args.target)}
            else:
                if not args.target:
                    raise FragmentError("query/candidates require a target judgment ID")
                scores = json.loads(args.scores.read_text()) if args.scores else {}
                options = dict(max_candidates=args.max_candidates, max_depth=args.max_depth,
                               max_expansions=args.max_expansions, scores=scores)
                result = getattr(fragment, args.operation)(args.target, **options)
        print(json.dumps(result, indent=2, ensure_ascii=False, allow_nan=False))
        return 0
    except (FragmentError, KeyError, ValueError, OSError, TypeError) as error:
        print(json.dumps({"error": str(error), "status": "invalid_input"}), file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
