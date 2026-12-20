import Std

/- 双阈值三支决策。L 为下阈值，U 为上阈值，s 为得分。
   先写论文中的三个区间，再检查实际分支代码是否与区间定义相符。
   证明只使用下面列出的序性质，不依赖概率分布或训练数据。 -/
namespace ThreeWay

inductive Action where
  | neg | bnd | pos
  deriving DecidableEq, Repr

variable {α : Type} [LE α] [LT α]

structure OrderFacts (α : Type) [LE α] [LT α] : Prop where
  refl : ∀ a : α, a ≤ a
  trans : ∀ a b c : α, a ≤ b → b ≤ c → a ≤ c
  below : ∀ a b : α, a < b ↔ ¬ b ≤ a

def region (L U s : α) : Action → Prop
  | .neg => s < L
  | .bnd => L ≤ s ∧ s < U
  | .pos => U ≤ s

variable [DecidableLE α]

def route (L U s : α) : Action :=
  if U ≤ s then .pos else if L ≤ s then .bnd else .neg

-- 每种动作符合区间定义，当且仅当代码返回该动作。
theorem correct (o : OrderFacts α) (L U s : α) (h : L ≤ U) (a : Action) :
    region L U s a ↔ route L U s = a := by
  by_cases hu : U ≤ s
  · have hl := o.trans L U s h hu
    cases a <;> simp [region, route, o.below, hl, hu]
  · by_cases hl : L ≤ s
    · cases a <;> simp [region, route, o.below, hl, hu]
    · cases a <;> simp [region, route, o.below, hl, hu]

-- 存在一种适用的动作，且任何适用的动作都等于它。
theorem exactlyOne (o : OrderFacts α) (L U s : α) (h : L ≤ U) :
    ∃ a, region L U s a ∧ ∀ b, region L U s b → b = a := by
  refine ⟨route L U s, (correct o L U s h _).mpr rfl, ?_⟩
  intro b hb
  exact ((correct o L U s h b).mp hb).symm

-- 阈值重合时，中间区域为空；等于上阈值时自动接受。
omit [DecidableLE α] in
theorem noMiddle (o : OrderFacts α) (t s : α) : ¬ region t t s .bnd := by
  intro h
  exact (o.below s t).mp h.2 h.1

theorem atUpper (o : OrderFacts α) (L U : α) : route L U U = .pos := by
  simp [route, o.refl U]

-- 固定下阈值和得分。若提高上阈值后仍接受，则原来也接受。
theorem acceptSubset (o : OrderFacts α) (L U V s : α)
    (h : L ≤ U) (inc : U ≤ V) (hv : route L V s = .pos) :
    route L U s = .pos := by
  have hs : V ≤ s := (correct o L V s (o.trans L U V h inc) .pos).mpr hv
  exact (correct o L U s h .pos).mp (o.trans U V s inc hs)

-- 用整数实例化上述假设。例如将得分和阈值都用百分制整数表示。
def intFacts : OrderFacts Int where
  refl := by intros; omega
  trans := by intros; omega
  below := by intros; omega

theorem integerCase (L U s : Int) (h : L ≤ U) :
    ∃ a, region L U s a ∧ ∀ b, region L U s b → b = a :=
  exactlyOne intFacts L U s h

example : route 30 70 29 = .neg := by decide
example : route 30 70 30 = .bnd := by decide
example : route 30 70 69 = .bnd := by decide
example : route 30 70 70 = .pos := by decide
example : route 70 70 70 = .pos := by decide
-- 反例：如果下阈值大于上阈值，两个区间可能同时成立。
example : region 70 30 50 .neg ∧ region 70 30 50 .pos := by
  simp [region]

-- 将中间区间的右端点改为闭端点，得分 70 将同时落入两个区域。
example : (30 ≤ (70 : Int) ∧ (70 : Int) ≤ 70) ∧ region (30 : Int) 70 70 .pos := by
  simp [region]

#eval [29, 30, 69, 70].map (route 30 70)
#print OrderFacts
#print region
#print route
#check correct
#check exactlyOne
#check noMiddle
#check atUpper
#check acceptSubset
#check integerCase
#print axioms correct
#print axioms exactlyOne
#print axioms noMiddle
#print axioms atUpper
#print axioms acceptSubset
#print axioms integerCase
end ThreeWay
