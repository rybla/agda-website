{-# OPTIONS --cubical --allow-unsolved-metas #-}

module Example.Cubical where

open import Agda.Builtin.Cubical.Path
open import Agda.Primitive.Cubical

refl : ∀ ℓ (A : Set ℓ) (x : A) → x ≡ x
refl _ _ x = λ i → x

sym : ∀ ℓ (A : Set ℓ) (x y : A) → x ≡ y → y ≡ x
sym _ _ x y = λ p i → p (primINeg i)

trans : ∀ ℓ (A : Set ℓ) (x y z : A) → x ≡ y → y ≡ z → x ≡ z
trans _ _ x y z = λ p q i → q {!  !}
