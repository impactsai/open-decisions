/- Informative executable model of threshold-gates-v1 after input validation.
   Run with Lean 4.15.0 using only its standard library. -/
namespace ThresholdGates

abbrev BasisPoints := Fin 10001

structure Gate where
  rejectMax : BasisPoints
  acceptMin : BasisPoints
  separated : rejectMax < acceptMin

inductive Observation where
  | error | missing | unavailable
  | scored (gate : Gate) (score : BasisPoints)

/-- Each constructor selects a unique outcome/reason pair in this profile. -/
inductive Result where
  | evaluatorError | missing | stale | failed | gap | eligible
  deriving DecidableEq

def assess : Observation → Result
  | .error => .evaluatorError
  | .missing | .unavailable => .missing
  | .scored g s =>
    if g.acceptMin ≤ s then .eligible
    else if s ≤ g.rejectMax then .failed
    else .gap

/-- Resolve coexisting conditions in normative order. -/
def prior : Result → Result → Result
  | .evaluatorError, _ | _, .evaluatorError => .evaluatorError
  | .missing, _ | _, .missing => .missing
  | .stale, _ | _, .stale => .stale
  | .failed, _ | _, .failed => .failed
  | .gap, _ | _, .gap => .gap
  | .eligible, .eligible => .eligible

def combine : List Observation → Result
  | [] => .eligible
  | o :: os => prior (assess o) (combine os)

structure Snapshot where
  first : Observation
  rest : List Observation
  missingEvidence : Bool
  staleEvidence : Bool

def evidence (missing stale : Bool) : Result :=
  if missing then .missing else if stale then .stale else .eligible

def replay (s : Snapshot) : Result :=
  prior (evidence s.missingEvidence s.staleEvidence) (combine (s.first :: s.rest))

def meetsRequirement : Observation → Prop
  | .scored g s => g.acceptMin ≤ s
  | _ => False

theorem assess_eligible (o : Observation) : assess o = .eligible ↔ meetsRequirement o := by
  cases o with
  | scored g s =>
    by_cases h : g.acceptMin ≤ s
    · simp [assess, meetsRequirement, h]
    · by_cases h' : s ≤ g.rejectMax <;> simp [assess, meetsRequirement, h, h']
  | _ => simp [assess, meetsRequirement]

theorem prior_eligible (a b : Result) :
    prior a b = .eligible ↔ a = .eligible ∧ b = .eligible := by
  cases a <;> cases b <;> decide

theorem combine_eligible (os : List Observation) :
    combine os = .eligible ↔ ∀ o ∈ os, meetsRequirement o := by
  induction os with
  | nil => simp [combine]
  | cons o os ih => simp [combine, prior_eligible, assess_eligible, ih]

theorem eligible_iff (s : Snapshot) :
    replay s = .eligible ↔ s.missingEvidence = false ∧ s.staleEvidence = false ∧
      ∀ o ∈ s.first :: s.rest, meetsRequirement o := by
  rcases s with ⟨first, rest, missing, stale⟩
  cases missing <;> cases stale <;>
    simp [replay, prior_eligible, evidence, combine_eligible]

theorem error_dominates (s : Snapshot) (h : Observation.error ∈ s.first :: s.rest) :
    replay s = .evaluatorError := by
  have anyError (os : List Observation) (he : Observation.error ∈ os) :
      combine os = .evaluatorError := by
    induction os with
    | nil => simp at he
    | cons o os ih =>
      rcases List.mem_cons.mp he with eq | mem
      · subst o; simp only [combine, assess]; cases combine os <;> rfl
      · simp only [combine, ih mem]; cases assess o <;> rfl
  simp only [replay, anyError _ h]
  cases evidence s.missingEvidence s.staleEvidence <;> rfl

theorem reject_endpoint (g : Gate) : assess (.scored g g.rejectMax) = .failed := by
  simp [assess, g.separated]

theorem accept_endpoint (g : Gate) : assess (.scored g g.acceptMin) = .eligible := by
  simp [assess]

#print axioms eligible_iff
#print axioms error_dominates
#print axioms reject_endpoint
#print axioms accept_endpoint

end ThresholdGates

/- Small text driver for the fictional pay-simulation fixture. The four tokens
   describe abstract inputs. The production JSON decoder is outside this model. -/
open ThresholdGates

private def sample (gate : Gate) (token : String) : Option Observation := do
  match token with
  | "error" => return .error
  | "missing" => return .missing
  | "unavailable" => return .unavailable
  | _ =>
    let n ← token.toNat?
    if h : n < 10001 then return .scored gate ⟨n, h⟩ else none

private def resultLine : Result → String
  | .evaluatorError => "review evaluator_error"
  | .missing => "needs_information missing_evaluation_or_evidence"
  | .stale => "needs_information stale_evidence"
  | .failed => "not_eligible requirement_failed"
  | .gap => "review threshold_gap"
  | .eligible => "eligible requirements_met"

private def runVector (line : String) : Option String := do
  let [missing, stale, score, supervisor] := line.trim.splitOn " " | none
  guard (["0", "1"].contains missing && ["0", "1"].contains stale)
  let first ← sample ⟨2000, 9500, by decide⟩ score
  let second ← sample ⟨0, 10000, by decide⟩ supervisor
  return resultLine (replay ⟨first, [second], missing == "1", stale == "1"⟩)

def main : IO Unit := do
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  repeat
    let line ← stdin.getLine
    if line.isEmpty then break
    let some result := runVector line | throw (IO.userError "Invalid research vector")
    stdout.putStrLn ("vector " ++ result)
