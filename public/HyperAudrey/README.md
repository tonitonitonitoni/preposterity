# HyperAudrey

HyperAudrey finds grounded derivations in a supplied set of finite, positive rules
over ground judgments. It computes which judgments follow from the eligible seeds
and rules, returns a witness for a reachable target, and identifies missing
premises for alternative routes.

## Run the synthetic example

Use Python 3.10 or newer. The example uses only the standard library.

```sh
python3 hyperaudrey.py query fixtures/preflight-synthetic.json T
python3 hyperaudrey.py candidates fixtures/preflight-synthetic.json T
```

The query derives `C` from `A` and `B`, then derives `T` from `C` and `D`.
The candidate report also finds an alternative route to `T` that requires the
missing premise `M`. Candidate scores can affect ordering while grounded
derivability depends on the supplied rules and eligible seeds.

The example checks derivability within its synthetic rule set. Its output marks
native verification as false.
