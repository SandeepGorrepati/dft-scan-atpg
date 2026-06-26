"""Gate-level stuck-at ATPG + fault simulation for the alu_core combinational logic.
Builds a gate-level netlist, enumerates all net stuck-at-0/1 faults, generates a
compact test-pattern set (greedy ATPG with fault dropping), reports fault coverage,
and flags any redundant (untestable) faults. Pure Python, no EDA license required.
"""
from itertools import product

# ---- gate-level netlist of alu_core (inputs a1 a0 b1 b0 op1 op0) ----
# gate = (out, type, [ins]); types: AND OR XOR NOT
GATES = [
 ("and0","AND",["a0","b0"]), ("and1","AND",["a1","b1"]),
 ("or0","OR",["a0","b0"]),   ("or1","OR",["a1","b1"]),
 ("xor0","XOR",["a0","b0"]), ("xor1","XOR",["a1","b1"]),
 # 2-bit adder
 ("s0","XOR",["a0","b0"]), ("c0","AND",["a0","b0"]),
 ("ax1","XOR",["a1","b1"]), ("s1","XOR",["ax1","c0"]),
 ("aa1","AND",["a1","b1"]), ("ac1","AND",["ax1","c0"]), ("c1","OR",["aa1","ac1"]),
 # op decode lines
 ("nop1","NOT",["op1"]), ("nop0","NOT",["op0"]),
 ("sel_and","AND",["nop1","nop0"]), ("sel_or","AND",["nop1","op0"]),
 ("sel_xor","AND",["op1","nop0"]), ("sel_add","AND",["op1","op0"]),
 # y0 = 4:1 mux of and0/or0/xor0/s0
 ("m_a0","AND",["sel_and","and0"]), ("m_o0","AND",["sel_or","or0"]),
 ("m_x0","AND",["sel_xor","xor0"]), ("m_s0","AND",["sel_add","s0"]),
 ("y0a","OR",["m_a0","m_o0"]), ("y0b","OR",["m_x0","m_s0"]), ("y0","OR",["y0a","y0b"]),
 # y1 = 4:1 mux of and1/or1/xor1/s1
 ("m_a1","AND",["sel_and","and1"]), ("m_o1","AND",["sel_or","or1"]),
 ("m_x1","AND",["sel_xor","xor1"]), ("m_s1","AND",["sel_add","s1"]),
 ("y1a","OR",["m_a1","m_o1"]), ("y1b","OR",["m_x1","m_s1"]), ("y1","OR",["y1a","y1b"]),
 # cout = sel_add & c1
 ("cout","AND",["sel_add","c1"]),
]
PIS = ["a0","a1","b0","b1","op0","op1"]
POS = ["y0","y1","cout"]
NETS = PIS + [g[0] for g in GATES]

def evaluate(inp, fault=None):
    v = dict(inp)
    if fault and fault[0] in PIS: v[fault[0]] = fault[1]
    for out,typ,ins in GATES:
        xs = [v[i] for i in ins]
        if   typ=="AND": r = int(all(xs))
        elif typ=="OR":  r = int(any(xs))
        elif typ=="XOR": r = xs[0]^xs[1]
        elif typ=="NOT": r = 1-xs[0]
        if fault and out==fault[0]: r = fault[1]
        v[out] = r
    return tuple(v[o] for o in POS)

ALL_PATTERNS = [dict(zip(PIS,bits)) for bits in product([0,1],repeat=len(PIS))]

def detects(pat, fault):
    return evaluate(pat) != evaluate(pat, fault)

# full collapsed-ish stuck-at fault list: every net sa0 and sa1
FAULTS = [(n,v) for n in NETS for v in (0,1)]

def greedy_atpg():
    undetected = set(FAULTS); patterns=[]; redundant=[]
    # first, drop faults with NO detecting pattern (redundant/untestable)
    for f in list(undetected):
        if not any(detects(p,f) for p in ALL_PATTERNS):
            redundant.append(f); undetected.discard(f)
    # greedy: pick patterns that cover the most remaining faults
    pool=list(undetected)
    while undetected:
        best=None; best_set=set()
        for p in ALL_PATTERNS:
            cov={f for f in undetected if detects(p,f)}
            if len(cov)>len(best_set): best_set=cov; best=p
        if not best_set: break
        patterns.append(best); undetected-=best_set
    return patterns, redundant, undetected

def vec(p): return "".join(str(p[i]) for i in PIS)

if __name__=="__main__":
    pats, redundant, miss = greedy_atpg()
    total=len(FAULTS); testable=total-len(redundant); detected=testable-len(miss)
    print("=== Stuck-at ATPG / Fault Simulation — alu_core ===")
    print(f"Primary inputs : {PIS}")
    print(f"Primary outputs: {POS}")
    print(f"Total stuck-at faults : {total}  (nets={len(NETS)} x2)")
    print(f"Redundant/untestable  : {len(redundant)}  {redundant if redundant else ''}")
    print(f"Test patterns generated: {len(pats)}")
    print("  patterns (a0a1b0b1op0op1):")
    for p in pats: print("   ", vec(p))
    cov = 100.0*detected/testable if testable else 0
    print(f"Fault coverage (of testable): {detected}/{testable} = {cov:.1f}%")
    print(f"Test coverage (of all):       {detected}/{total} = {100.0*detected/total:.1f}%")
    assert cov==100.0, "ATPG failed to reach 100% testable coverage"
    print("RESULT: 100% testable stuck-at coverage achieved.")
