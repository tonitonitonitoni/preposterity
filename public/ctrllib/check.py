"""Finite counterexamples to two stronger claims. Run with Python 3."""
def outputs(sensor, controller):
    return {z for y in sensor for z in controller.get(y, ())}

silent = outputs([], {2:['stop'],3:['go']})
assert all(z in {'stop','go'} for z in silent) and not silent
promised = {2,3}
accepts = {2}
actual = {3}
controller = {2:['stop']}
assert actual and actual <= promised and all(controller[y] for y in accepts)
assert promised & accepts and not promised <= accepts
assert not outputs(actual, controller)
assert outputs(actual, {**controller,3:['go']}) == {'go'}
print('Silence, incompatible wiring and repaired wiring reproduced.')
