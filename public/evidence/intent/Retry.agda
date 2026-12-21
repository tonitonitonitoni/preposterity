{-# OPTIONS --safe --without-K #-}
module Retry where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Agda.Builtin.Sigma using (Σ; _,_; fst; snd)

data Empty : Set where
data _≤_ : Nat → Nat → Set where
  z : ∀ {n} → zero ≤ n
  s : ∀ {n m} → n ≤ m → suc n ≤ suc m

-- One episode from detected loss. Return means first confirmed recovery
-- or any later sample of this episode. No assumption that return happens.
Signal = Nat → Bool
record Run : Set where
  field pending retry online : Signal
open Run

-- Two controlled clauses (already parsed), interpreted as obligations.
data Clause : Set where
  keepTrying mustRecover : Clause

Before : Run → Nat → Set
Before r n = (i : Nat) → i ≤ n → online r i ≡ false

Policy : Run → Set
Policy r = (n : Nat) → Before r n → retry r n ≡ true

Returns : Run → Set
Returns r = Σ Nat (λ n → online r n ≡ true)

record Both (P Q : Set) : Set where
  constructor pair
  field left : P
        right : Q
open Both

meaning : Clause → Run → Set
meaning keepTrying r = Policy r
meaning mustRecover r = Both (Policy r) (Returns r)

-- Target obligation on visible signals only: a bad sample is a missed
-- retry before any recovery. An optional positive witness requires success.
Bad : Run → Set
Bad r = Σ Nat (λ n → Both (Before r n) (retry r n ≡ false))

NoMiss : Run → Set
NoMiss r = Bad r → Empty

compile : Clause → Run → Set
compile keepTrying r = NoMiss r
compile mustRecover r = Both (NoMiss r) (Returns r)

clash : true ≡ false → Empty
clash ()

different : ∀ {b : Bool} → b ≡ true → b ≡ false → Empty
different refl = clash

onlyTrue : (b : Bool) → (b ≡ false → Empty) → b ≡ true
onlyTrue true _ = refl
onlyTrue false f with f refl
... | ()

sound : ∀ {r} → Policy r → NoMiss r
sound p (n , pair b missed) = different (p n b) missed

complete : ∀ {r} → NoMiss r → Policy r
complete {r} f n b = onlyTrue (retry r n) (λ m → f (n , pair b m))

forward : ∀ c r → meaning c r → compile c r
forward keepTrying r p = sound {r} p
forward mustRecover r (pair p e) = pair (sound {r} p) e

backward : ∀ c r → compile c r → meaning c r
backward keepTrying r p = complete {r} p
backward mustRecover r (pair p e) = pair (complete {r} p) e

-- Architecture: the detector raises a flag, the controller acts on it.
Detect : Run → Set
Detect r = (n : Nat) → Before r n → pending r n ≡ true
Act : Run → Set
Act r = (n : Nat) → pending r n ≡ true → retry r n ≡ true

compose : ∀ r → Detect r → Act r → compile keepTrying r
compose r d a = forward keepTrying r (λ n b → a n (d n b))

-- For this architecture the exact extra obligation is eventual return.
upgrade : ∀ r → Detect r → Act r → Returns r → compile mustRecover r
upgrade r d a e = pair (compose r d a) e

necessary : ∀ r → compile mustRecover r → Returns r
necessary r = right

always never : Signal
always _ = true
never _ = false

outage : Run
outage = record { pending = always ; retry = always ; online = never }

weakHolds : compile keepTrying outage
weakHolds = compose outage (λ n b → refl) (λ n p → refl)

noReturn : Returns outage → Empty
noReturn (n , ())

strongFails : compile mustRecover outage → Empty
strongFails p = noReturn (necessary outage p)

-- Positive control with recovery at sample 1 and retries at all ticks.
later : Signal
later zero = false
later (suc _) = true
restored : Run
restored = record { pending = always ; retry = always ; online = later }
bothHold : compile mustRecover restored
bothHold = upgrade restored (λ n b → refl) (λ n p → refl) (suc zero , refl)

-- Two independent interface failures. Each leaves the other contract true.
silent stalled : Run
silent = record { pending = never ; retry = never ; online = never }
stalled = record { pending = always ; retry = never ; online = never }

silentAct : Act silent
silentAct n ()
stalledDetect : Detect stalled
stalledDetect n b = refl

silentFails : compile keepTrying silent → Empty
silentFails f = f (zero , pair (λ i le → refl) refl)
stalledFails : compile keepTrying stalled → Empty
stalledFails f = f (zero , pair (λ i le → refl) refl)

-- Concrete input is a list of exact word tokens. Tokenisation is external.
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.String using (String)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)

parse : List String → Maybe Clause
parse ("keep" ∷ "trying" ∷ "until" ∷ "online" ∷ []) = just keepTrying
parse ("keep" ∷ "trying" ∷ "until" ∷ "online" ∷ "and" ∷ "eventually" ∷ "connect" ∷ []) = just mustRecover
parse _ = nothing

first second vague : List String
first = "keep" ∷ "trying" ∷ "until" ∷ "online" ∷ []
second = "keep" ∷ "trying" ∷ "until" ∷ "online" ∷ "and" ∷ "eventually" ∷ "connect" ∷ []
vague = "restore" ∷ "service" ∷ []

firstOK : parse first ≡ just keepTrying
firstOK = refl
secondOK : parse second ≡ just mustRecover
secondOK = refl
unresolved : parse vague ≡ nothing
unresolved = refl

-- For any last observed tick k, a successful continuation exists that
-- agrees with the permanent outage on every observed online value.
after : Nat → Signal
after zero = later
after (suc k) zero = false
after (suc k) (suc i) = after k i

agrees : ∀ k i → i ≤ k → after k i ≡ online outage i
agrees zero zero z = refl
agrees (suc k) zero z = refl
agrees (suc k) (suc i) (s p) = agrees k i p

event : ∀ k → after k (suc k) ≡ true
event zero = refl
event (suc k) = event k

extension : Nat → Run
extension k = record { pending = always ; retry = always ; online = after k }

extensionOK : ∀ k → compile mustRecover (extension k)
extensionOK k = upgrade (extension k) (λ n b → refl) (λ n p → refl) (suc k , event k)

-- A command at each offline tick, including any new outage after recovery.
EveryOutage : Run → Set
EveryOutage r = (n : Nat) → online r n ≡ false → retry r n ≡ true

-- Offline at ticks 0 and 2 only. The old detector stops after tick 0.
twoLosses firstOnly bothLosses : Signal
twoLosses zero = false
twoLosses (suc zero) = true
twoLosses (suc (suc zero)) = false
twoLosses (suc (suc (suc _))) = true
firstOnly zero = true
firstOnly (suc _) = false
bothLosses zero = true
bothLosses (suc zero) = false
bothLosses (suc (suc zero)) = true
bothLosses (suc (suc (suc _))) = false

secondOutage : Run
secondOutage = record { pending = firstOnly ; retry = firstOnly ; online = twoLosses }

-- Tick 1 witnesses contact for every later prefix.
firstDetector : Detect secondOutage
firstDetector zero _ = refl
firstDetector (suc n) b with clash (b (suc zero) (s z))
... | ()

firstController : Act secondOutage
firstController n p = p

episodePasses : meaning mustRecover secondOutage
episodePasses = backward mustRecover secondOutage
  (upgrade secondOutage firstDetector firstController (suc zero , refl))

repeatedFails : EveryOutage secondOutage → Empty
repeatedFails duty = different (duty (suc (suc zero)) refl) refl

-- Positive control with the identical contact history and a second retry.
rearmed : Run
rearmed = record { pending = bothLosses ; retry = bothLosses ; online = twoLosses }

repeatedPasses : EveryOutage rearmed
repeatedPasses zero _ = refl
repeatedPasses (suc zero) ()
repeatedPasses (suc (suc zero)) _ = refl
repeatedPasses (suc (suc (suc n))) ()
