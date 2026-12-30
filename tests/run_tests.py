#!/usr/bin/env python3
"""Checks the Verilog CPU against a small Python model of the instruction set.

Runs directed tests, then random programs, and compares every register and
every data-memory byte.   Usage: python tests/run_tests.py [random_count]
"""
import os, random, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OPS = dict(loadi=0, mov=1, add=2, sub=3, and_=4, or_=5, j=6, beq=7,
           lwd=8, lwi=9, swd=10, swi=11)


def enc(op, rd=0, rt=0, rs=0):
    return (OPS[op], rd & 255, rt & 255, rs & 255)


END = enc("j", -1)  # jump to itself


def model(prog, limit=20000):
    r, m, pc = [0] * 8, [0] * 256, 0
    for _ in range(limit):
        op, rd, rt, rs = prog[pc]
        if (op, rd) == (OPS["j"], 255):
            return r, m, pc * 4
        nxt, off = pc + 1, rd - 256 if rd > 127 else rd
        a, b = r[rt & 7], r[rs & 7]
        if op == 0: r[rd] = rs
        elif op == 1: r[rd] = b
        elif op == 2: r[rd] = (a + b) & 255
        elif op == 3: r[rd] = (a - b) & 255
        elif op == 4: r[rd] = a & b
        elif op == 5: r[rd] = a | b
        elif op == 6: nxt += off
        elif op == 7: nxt += off if a == b else 0
        elif op == 8: r[rd] = m[b]
        elif op == 9: r[rd] = m[rs]
        elif op == 10: m[b] = a
        elif op == 11: m[rs] = a
        pc = nxt
    raise RuntimeError("program did not finish")


def simulate(prog, cycles):
    path = os.path.join(ROOT, "build", "test.mem")
    with open(path, "w") as f:
        for word in prog:  # little-endian: RS/IMM byte first, opcode last
            f.write(" ".join(f"{b:08b}" for b in reversed(word)) + "\n")
    out = subprocess.run(["vvp", "build/cpu_tb.vvp", "+prog=build/test.mem",
                          f"+cycles={cycles}"], cwd=ROOT, capture_output=True, text=True).stdout
    get = lambda k: [l for l in out.splitlines() if l.startswith(k + " ")][0].split()[1:]
    num = lambda v: int(v) if v.isdigit() else v
    return [num(x) for x in get("REGS")], [num(x) for x in get("MEM")], num(get("PC")[0])


def directed():
    L = lambda r, v: enc("loadi", r, 0, v)
    yield "alu", [L(1, 12), L(2, 10), enc("add", 3, 1, 2), enc("sub", 4, 1, 2),
                  enc("and_", 5, 1, 2), enc("or_", 6, 1, 2), enc("mov", 7, 0, 1)]
    yield "add before instruction miss", [L(1, 1), L(0, 0), L(0, 0), enc("add", 3, 3, 1)]
    yield "back-to-back stores, eviction", [
        L(1, 7), L(2, 9), enc("swi", 0, 1, 32), enc("swi", 0, 2, 33), enc("swi", 0, 1, 64),
        enc("lwi", 3, 0, 32), enc("lwi", 4, 0, 33), enc("lwi", 5, 0, 64)]
    yield "load into its own address register", [
        L(1, 32), L(2, 77), enc("swd", 0, 2, 1), enc("swi", 0, 2, 64), enc("lwd", 1, 0, 1)]
    yield "backward loop", [L(1, 1), L(2, 5), enc("add", 3, 3, 1), enc("swd", 0, 3, 3),
                            enc("beq", 1, 3, 2), enc("j", -4), enc("lwi", 6, 0, 5)]


def rand_prog(rng):
    p, n = [], rng.randint(15, 90)
    addrs = [rng.randrange(256) for _ in range(rng.choice([3, 8, 40]))]
    while len(p) < n:
        op = rng.choice(list(OPS))
        rd, rt, rs = (rng.randrange(8) for _ in range(3))
        if op in ("j", "beq"):
            p.append(enc(op, rng.randint(0, 6), rt, rs))       # forward only: always ends
        elif op in ("lwi", "swi"):
            p.append(enc(op, rd, rt, rng.choice(addrs)))
        elif op == "loadi":
            p.append(enc(op, rd, 0, rng.choice(addrs)))
        else:
            p.append(enc(op, rd, rt, rs))
    return p + [enc("loadi", 0, 0, 0)] * 7


def main():
    os.makedirs(os.path.join(ROOT, "build"), exist_ok=True)
    src = sorted(os.path.join("rtl", f) for f in os.listdir(os.path.join(ROOT, "rtl")))
    subprocess.run(["iverilog", "-g2012", "-o", "build/cpu_tb.vvp", "tb/cpu_tb.v", *src],
                   cwd=ROOT, check=True)
    count = int(sys.argv[1]) if len(sys.argv) > 1 else 100
    rng = random.Random(224)
    tests = list(directed()) + [(f"random {i}", rand_prog(rng)) for i in range(count)]
    bad = 0
    for name, prog in tests:
        prog = prog + [END]
        want, got = model(prog), simulate(prog, 12000)
        if want != got:
            bad += 1
            print("FAIL", name, "\n  want", want[0], want[2], "\n  got ", got[0], got[2])
        elif not name.startswith("random"):
            print("PASS", name)
    print(f"{len(tests) - bad}/{len(tests)} programs match the model")
    sys.exit(bool(bad))


if __name__ == "__main__":
    main()
