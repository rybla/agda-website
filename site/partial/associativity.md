```agda
open import Relation.Binary.PropositionalEquality

+-assoc : ∀ (m n p : ℕ) → (m + n) + p ≡ m + (n + p)
+-assoc zero    n p = refl
+-assoc (suc m) n p rewrite +-assoc m n p = refl
```
