# machin-quadcopter

**[▶ live browser demo](https://javimosch.github.io/machin-quadcopter/)** — *NEURO vs PID, flying a gate course in your browser.*

**A 2D quadcopter that learned to fly a waypoint course — then raced against the textbook drone controller.** The catch is the coupling: to move sideways the craft must *tilt*, but tilting steals lift, so position and attitude fight each other. A [tinybrain](https://github.com/javimosch/tinybrain) net (7 sensors → 14 → 2 rotor commands) evolves the whole behaviour end-to-end, and runs **head to head against a cascaded PID** (position loop → desired tilt → attitude loop — the standard drone controller) on the same course.

Fourth entry in the "tinybrain learns to \_\_\_" demo family, after the [racing car](https://github.com/javimosch/tinybrain), the [lander](https://github.com/javimosch/machin-lander), and the [cart-pole](https://github.com/javimosch/machin-cartpole) — and the third **NEURO-vs-analytic** head-to-head, after the [robotic arm](https://github.com/javimosch/machin-demo-game-robotic-arm)'s NEURO-vs-IK and the cart-pole's NEURO-vs-LQR.

## M0 — headless core

- **`src/quad.src`**: the full 2D bicopter dynamics (pure MFL, deterministic) — two rotors, their sum lifting along the body-up axis and their difference torquing the body — plus gravity, linear/angular drag, arena bounds, and a rectangular 4-gate course. Test-enforced: balanced rotors hover, differential thrust tilts, no thrust falls and crashes.
- **The analytic baseline** = a textbook **cascaded PID**: an outer position PD produces a desired thrust vector → a desired tilt; an inner attitude PD drives the rotor *differential* to hit that tilt. (Even `atan2` is built from scratch in MFL — no libm.) Verified: it flies the whole course, ~9 gates per episode, never crashing.
- **The neuro controller**: 7 inputs (error to the current gate, velocity, tilt sin/cos, angular rate) → 2 rotor throttles, evolved by tinybrain on a dense fitness (gates cleared + progress to the next + stay-alive; worst of 3 starts).
- **Result** (committed `ml/models/quad.json`): on 30 unseen courses the **evolved net clears 210 gates with 0 crashes** versus the **PID's 270 with 0 crashes** — a from-scratch net flying the full course at ~78% of the tuned controller's throughput, never once leaving the arena. Trained in **~2.4 s**.

```sh
machin test src/quad.src ml/vendor/tinybrain.src ml/vendor/evolve.src tests/quad_test.src   # 14 assertions
machin encode src/quad.src ml/vendor/tinybrain.src ml/vendor/evolve.src examples/train.src > /tmp/qt.mfl && machin run /tmp/qt.mfl
```

## M1 — raylib head-to-head viewer

```sh
./build.sh && ./quad-game   # two drones (NEURO green vs PID blue) flying the same gate course, live scoreboard
```

## M2 — the browser (wasm)

The same `src/quad.src` physics **and the cascaded PID** compiled `--target wasm`; a canvas host polls both drones and draws. No physics, inference, or PID in JS. Deployed from `docs/` to [javimosch.github.io/machin-quadcopter](https://javimosch.github.io/machin-quadcopter/).

```sh
./web/build.sh   # -> docs/ (GitHub Pages)
```
