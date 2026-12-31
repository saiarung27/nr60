import NR60.Layouts
namespace NR60.Sharper
set_option maxHeartbeats 80000000
set_option maxRecDepth 12000
structure Cert where
  terms : List Row
  g : Nat → Int
  z : Nat → Int

def C : Int := 403200000000000000

def K (a : Cert) (t : Hist) :=
  total a.terms (fun r => r.eval t) + (a.g t.k * a.z t.m + a.z t.k * a.g t.m)
def ok (a : Cert) (t : Hist) : Bool :=
  (if admissible t then decide (C + K a t ≤ 0) else true) &&
  (if onDiag t then decide (C + K a t ≤ 121*C-1) else true)
def block (a : Cert) (p q : Nat) : Bool :=
  upTo (8-p-q) fun b => upTo (8-p-q-b) fun c => upTo (8-p-q-b-c) fun r =>
    ok a ⟨p,q,b,c,r,8-p-q-b-c-r⟩
def passes (a : Cert) := upTo 8 fun p => upTo (8-p) (block a p)

private theorem more {n : Nat} {f : Nat → Bool}
    (l : upTo n f = true) (r : f (n+1) = true) : upTo (n+1) f = true := by
  simp only [upTo_spec] at *
  intro i hi
  by_cases h : i = n+1
  · rwa [h]
  · exact l i (by omega)

private theorem first {f : Nat → Bool} (h : f 0 = true) : upTo 0 f = true := by
  simp [upTo_spec, h]



def a5 : Cert := ⟨[
  ⟨0,0,0,1,0,-1,-1,-1,0,58970898085707024⟩,
  ⟨0,0,0,1,0,-1,0,-1,0,76680081737813152⟩,
  ⟨0,0,0,1,0,-1,0,1,0,24994602129068288⟩,
  ⟨0,0,1,0,0,0,1,-1,0,350095550778676⟩,
  ⟨0,0,1,0,0,0,1,0,0,3124176896647154⟩,
  ⟨0,0,1,0,1,-1,1,-1,0,1081266369744926⟩,
  ⟨0,0,1,0,1,0,-1,1,0,400506574519254⟩,
  ⟨0,0,1,1,-1,1,-1,1,0,801585119230120⟩,
  ⟨0,0,1,1,-1,1,1,1,0,2419860603846580⟩,
  ⟨0,0,1,1,0,1,-1,1,0,1973886484745191⟩,
  ⟨0,0,1,1,1,0,1,1,0,897260866505621⟩,
  ⟨0,0,1,1,1,1,1,1,0,23799814466153504⟩,
  ⟨0,0,2,0,1,0,-1,0,0,847851442055388⟩,
  ⟨0,0,2,1,0,1,1,0,0,9132786556615⟩,
  ⟨0,0,2,1,1,1,1,0,0,85491224611279⟩,
  ⟨0,0,3,1,0,0,0,0,0,144741744719355⟩,
  ⟨0,0,3,1,0,1,0,0,0,267307663075711⟩,
  ⟨0,1,0,0,0,1,1,1,0,139069763138649312⟩,
  ⟨0,1,0,1,-1,-1,0,-1,0,16414284979292620⟩,
  ⟨0,1,0,1,-1,-1,0,1,0,7917538270774134⟩,
  ⟨0,1,0,1,-1,1,-1,1,0,51793323877702144⟩,
  ⟨0,1,0,1,-1,1,0,-1,0,30011489184461324⟩,
  ⟨0,1,0,1,0,-1,-1,-1,0,88455845705602064⟩,
  ⟨0,1,0,1,0,-1,1,1,0,41757002128105344⟩,
  ⟨0,1,0,1,1,-1,-1,-1,0,244018923023884⟩,
  ⟨0,1,0,1,1,-1,0,-1,0,12693513782461088⟩,
  ⟨0,1,0,1,1,0,1,-1,0,3121531914389938⟩,
  ⟨0,1,0,1,1,0,1,1,0,6498225142654981⟩,
  ⟨0,1,0,1,1,1,1,1,0,521253115717696064⟩,
  ⟨0,1,1,1,-1,-1,0,0,0,3334398242298522⟩,
  ⟨0,1,1,1,-1,1,-1,0,0,845895978943081⟩,
  ⟨0,1,1,1,-1,1,0,0,0,7561794080845592⟩,
  ⟨0,1,1,1,0,1,-1,0,0,6529365499526687⟩,
  ⟨0,1,1,1,1,-1,1,0,0,4076909227152843⟩,
  ⟨0,1,1,1,1,1,-1,0,0,2529576104699056⟩,
  ⟨0,1,1,1,1,1,1,0,0,17265402394298734⟩,
  ⟨0,1,2,1,-1,-1,0,0,0,12156053542307⟩,
  ⟨0,1,2,1,-1,1,0,0,0,22292447627952⟩,
  ⟨0,1,2,1,0,1,0,0,0,6070902072566⟩,
  ⟨0,1,3,1,0,0,0,0,0,47078051182904⟩,
  ⟨0,1,3,1,1,0,0,0,0,48111310599627⟩,
  ⟨0,2,0,0,1,-1,1,0,0,66690667215566408⟩,
  ⟨0,2,0,1,-1,-1,-1,0,0,19802953201536832⟩,
  ⟨0,2,0,1,-1,0,-1,0,0,25443938319460800⟩,
  ⟨0,2,0,1,-1,1,-1,0,0,13570091347152070⟩,
  ⟨0,2,0,1,1,1,1,0,0,232765763174744416⟩,
  ⟨0,2,1,1,0,-1,0,0,0,1563557661473138⟩,
  ⟨0,2,1,1,0,1,0,0,0,3747593283856190⟩,
  ⟨0,2,3,1,0,0,0,0,0,565032650415945⟩,
  ⟨0,3,0,1,-1,0,0,0,0,10816497544207708⟩,
  ⟨0,3,0,1,0,1,0,0,0,52162125985489216⟩,
  ⟨0,3,0,1,1,-1,0,0,0,15083359652236098⟩,
  ⟨0,3,0,1,1,1,0,0,0,26591008421682988⟩,
  ⟨0,4,0,1,0,0,0,0,0,5863894574083904⟩,
  ⟨2,0,0,0,2,0,0,0,1,36983242375719360⟩,
  ⟨2,0,0,1,0,-1,1,1,0,7183874658965835⟩,
  ⟨2,0,0,1,0,0,0,0,0,50311176689571720⟩,
  ⟨2,0,0,1,0,1,-1,1,0,53998704537271712⟩,
  ⟨2,0,0,1,0,1,1,0,0,32481743698106100⟩,
  ⟨2,0,0,1,1,-1,1,-1,0,11979529183803130⟩,
  ⟨2,0,0,1,1,0,1,0,1,3390720328214884⟩,
  ⟨2,0,0,1,1,1,1,0,1,40456228070899816⟩,
  ⟨2,0,0,1,1,1,1,1,0,41304404210564248⟩,
  ⟨2,0,0,1,1,1,1,1,1,108775262713535360⟩,
  ⟨2,0,1,0,0,1,0,-1,0,375198588567450⟩,
  ⟨2,0,1,1,0,-1,-1,1,0,42902705464713⟩,
  ⟨2,0,1,1,0,-1,1,1,0,240028990962011⟩,
  ⟨2,0,1,1,0,0,0,1,0,11842095496379484⟩,
  ⟨2,0,1,1,0,1,0,1,0,5343544376131729⟩,
  ⟨2,0,1,1,1,-1,1,1,0,58135418747869⟩,
  ⟨2,0,1,1,1,1,1,1,0,2401564705967596⟩,
  ⟨2,0,2,0,1,0,-1,0,0,1506993765393092⟩,
  ⟨2,0,3,0,0,1,0,0,0,428585818861107⟩,
  ⟨2,1,0,0,1,-1,0,0,0,13761098082949794⟩,
  ⟨2,1,0,0,1,1,1,-1,0,19521560657555940⟩,
  ⟨2,1,0,0,1,1,1,1,0,50588523385591816⟩,
  ⟨2,1,0,1,-1,-1,-1,1,0,1329975436548219⟩,
  ⟨2,1,0,1,-1,-1,0,1,0,7491892021610369⟩,
  ⟨2,1,0,1,-1,1,-1,1,0,37336412754397536⟩,
  ⟨2,1,0,1,0,1,1,1,0,66094559118778864⟩,
  ⟨2,1,0,1,1,-1,1,1,0,653970187496767⟩,
  ⟨2,1,0,1,1,0,1,1,0,63695088625293944⟩,
  ⟨2,1,0,1,1,1,0,1,0,62537362179714696⟩,
  ⟨2,1,0,1,1,1,1,0,0,34193891635096176⟩,
  ⟨2,1,1,0,1,-1,-1,0,0,767817354089951⟩,
  ⟨2,1,1,0,1,0,-1,0,0,3327346980756092⟩,
  ⟨2,1,1,1,-1,1,-1,0,0,21953463097252⟩,
  ⟨2,1,1,1,1,1,-1,0,0,79417744184827⟩,
  ⟨2,2,0,0,1,0,1,0,0,22808124841153892⟩,
  ⟨2,2,0,1,-1,1,-1,0,0,15462231090762324⟩,
  ⟨2,2,0,1,1,1,1,0,0,40130428068083904⟩,
  ⟨2,5,0,1,0,0,0,0,0,424144726572585⟩,
  ⟨4,0,0,0,0,1,-1,1,0,6100648461567705⟩,
  ⟨4,0,0,0,0,1,0,1,0,564612491841536⟩,
  ⟨4,0,0,0,0,1,1,1,0,2731544735271928⟩,
  ⟨4,0,0,0,3,0,0,0,4,233146175924123⟩,
  ⟨4,0,0,0,4,0,0,0,5,804231860545895⟩,
  ⟨4,0,1,0,0,1,-1,-1,0,3921253363104⟩,
  ⟨4,0,1,0,0,1,0,-1,0,745235655690937⟩,
  ⟨4,1,0,0,1,-1,-1,1,0,412857632486524⟩,
  ⟨4,1,0,0,1,0,-1,-1,0,1206666297101030⟩,
  ⟨4,1,0,0,1,0,1,-1,0,2583874062006850⟩,
  ⟨4,1,0,0,1,1,0,1,0,412857632486528⟩,
  ⟨4,4,0,0,1,0,0,0,0,155105129369659⟩,
  ⟨6,0,0,0,0,0,1,-1,0,75600572905015⟩],
  fun n => if n = 3 then 1275284219852393 else if n = 6 then 1275284219852393 else if n = 8 then 9994671945635554 else 0, fun n => if n = 8 then -116 else 5⟩

private theorem t5c00 : block a5 0 0 = true := by decide +kernel
private theorem t5c01 : block a5 0 1 = true := by decide +kernel
private theorem t5c02 : block a5 0 2 = true := by decide +kernel
private theorem t5c03 : block a5 0 3 = true := by decide +kernel
private theorem t5c04 : block a5 0 4 = true := by decide +kernel
private theorem t5c05 : block a5 0 5 = true := by decide +kernel
private theorem t5c06 : block a5 0 6 = true := by decide +kernel
private theorem t5c07 : block a5 0 7 = true := by decide +kernel
private theorem t5c08 : block a5 0 8 = true := by decide +kernel

private theorem t5l0 : upTo (8-0) (block a5 0) = true :=
  more (more (more (more (more (more (more (more (first t5c00) t5c01) t5c02) t5c03) t5c04) t5c05) t5c06) t5c07) t5c08

private theorem t5c10 : block a5 1 0 = true := by decide +kernel
private theorem t5c11 : block a5 1 1 = true := by decide +kernel
private theorem t5c12 : block a5 1 2 = true := by decide +kernel
private theorem t5c13 : block a5 1 3 = true := by decide +kernel
private theorem t5c14 : block a5 1 4 = true := by decide +kernel
private theorem t5c15 : block a5 1 5 = true := by decide +kernel
private theorem t5c16 : block a5 1 6 = true := by decide +kernel
private theorem t5c17 : block a5 1 7 = true := by decide +kernel

private theorem t5l1 : upTo (8-1) (block a5 1) = true :=
  more (more (more (more (more (more (more (first t5c10) t5c11) t5c12) t5c13) t5c14) t5c15) t5c16) t5c17

private theorem t5c20 : block a5 2 0 = true := by decide +kernel
private theorem t5c21 : block a5 2 1 = true := by decide +kernel
private theorem t5c22 : block a5 2 2 = true := by decide +kernel
private theorem t5c23 : block a5 2 3 = true := by decide +kernel
private theorem t5c24 : block a5 2 4 = true := by decide +kernel
private theorem t5c25 : block a5 2 5 = true := by decide +kernel
private theorem t5c26 : block a5 2 6 = true := by decide +kernel

private theorem t5l2 : upTo (8-2) (block a5 2) = true :=
  more (more (more (more (more (more (first t5c20) t5c21) t5c22) t5c23) t5c24) t5c25) t5c26

private theorem t5c30 : block a5 3 0 = true := by decide +kernel
private theorem t5c31 : block a5 3 1 = true := by decide +kernel
private theorem t5c32 : block a5 3 2 = true := by decide +kernel
private theorem t5c33 : block a5 3 3 = true := by decide +kernel
private theorem t5c34 : block a5 3 4 = true := by decide +kernel
private theorem t5c35 : block a5 3 5 = true := by decide +kernel

private theorem t5l3 : upTo (8-3) (block a5 3) = true :=
  more (more (more (more (more (first t5c30) t5c31) t5c32) t5c33) t5c34) t5c35

private theorem t5c40 : block a5 4 0 = true := by decide +kernel
private theorem t5c41 : block a5 4 1 = true := by decide +kernel
private theorem t5c42 : block a5 4 2 = true := by decide +kernel
private theorem t5c43 : block a5 4 3 = true := by decide +kernel
private theorem t5c44 : block a5 4 4 = true := by decide +kernel

private theorem t5l4 : upTo (8-4) (block a5 4) = true :=
  more (more (more (more (first t5c40) t5c41) t5c42) t5c43) t5c44

private theorem t5c50 : block a5 5 0 = true := by decide +kernel
private theorem t5c51 : block a5 5 1 = true := by decide +kernel
private theorem t5c52 : block a5 5 2 = true := by decide +kernel
private theorem t5c53 : block a5 5 3 = true := by decide +kernel

private theorem t5l5 : upTo (8-5) (block a5 5) = true :=
  more (more (more (first t5c50) t5c51) t5c52) t5c53

private theorem t5c60 : block a5 6 0 = true := by decide +kernel
private theorem t5c61 : block a5 6 1 = true := by decide +kernel
private theorem t5c62 : block a5 6 2 = true := by decide +kernel

private theorem t5l6 : upTo (8-6) (block a5 6) = true :=
  more (more (first t5c60) t5c61) t5c62

private theorem t5c70 : block a5 7 0 = true := by decide +kernel
private theorem t5c71 : block a5 7 1 = true := by decide +kernel

private theorem t5l7 : upTo (8-7) (block a5 7) = true :=
  more (first t5c70) t5c71

private theorem t5c80 : block a5 8 0 = true := by decide +kernel

private theorem t5l8 : upTo (8-8) (block a5 8) = true :=
  first t5c80

theorem pass5 : passes a5 = true :=
  more (more (more (more (more (more (more (more (first t5l0) t5l1) t5l2) t5l3) t5l4) t5l5) t5l6) t5l7) t5l8


def a6 : Cert := ⟨[
  ⟨0,0,0,0,0,0,1,-1,0,2659841373105021⟩,
  ⟨0,0,0,0,0,1,1,-1,0,35112364531873200⟩,
  ⟨0,0,0,1,0,-1,-1,-1,0,35948582629193692⟩,
  ⟨0,0,0,1,0,-1,0,-1,0,52890812687948720⟩,
  ⟨0,0,1,0,0,1,-1,1,0,1029189546278676⟩,
  ⟨0,0,1,1,-1,-1,-1,1,0,2466056008305130⟩,
  ⟨0,0,1,1,-1,-1,1,-1,0,510476124640697⟩,
  ⟨0,0,1,1,-1,1,0,1,0,1996617672332860⟩,
  ⟨0,0,1,1,0,-1,0,-1,0,229841454053918⟩,
  ⟨0,0,1,1,0,-1,0,1,0,188808713407887⟩,
  ⟨0,0,1,1,0,-1,1,-1,0,566431829611479⟩,
  ⟨0,0,1,1,0,1,0,0,0,916486933039434⟩,
  ⟨0,0,1,1,1,-1,1,-1,0,551064171215063⟩,
  ⟨0,0,1,1,1,1,1,-1,0,405889807889749⟩,
  ⟨0,0,1,1,1,1,1,1,0,22957959641314368⟩,
  ⟨0,0,2,0,1,0,-1,0,0,129558494135355⟩,
  ⟨0,0,2,1,-1,1,1,0,0,448580522986107⟩,
  ⟨0,0,2,1,1,1,-1,0,0,87307307999852⟩,
  ⟨0,0,2,1,1,1,1,0,0,251635053472269⟩,
  ⟨0,0,3,1,0,-1,0,0,0,5564327199511⟩,
  ⟨0,0,3,1,0,0,0,0,0,141047192169198⟩,
  ⟨0,0,3,1,0,1,0,0,0,6890091141585⟩,
  ⟨0,1,0,0,0,1,1,0,0,29930970777966384⟩,
  ⟨0,1,0,1,-1,-1,-1,-1,0,36338842513695848⟩,
  ⟨0,1,0,1,0,-1,-1,-1,0,26744857047008852⟩,
  ⟨0,1,0,1,0,1,1,-1,0,13938202115700976⟩,
  ⟨0,1,0,1,1,-1,1,1,0,17741353601150156⟩,
  ⟨0,1,0,1,1,1,1,1,0,464812366442444864⟩,
  ⟨0,1,1,1,-1,-1,-1,0,0,1939698540950260⟩,
  ⟨0,1,1,1,-1,1,-1,0,0,2639478454477580⟩,
  ⟨0,1,1,1,-1,1,1,0,0,3020648108539266⟩,
  ⟨0,1,1,1,0,0,1,0,0,2343114098486116⟩,
  ⟨0,1,1,1,0,1,-1,0,0,2989311597389768⟩,
  ⟨0,1,1,1,1,-1,1,0,0,129511173902676⟩,
  ⟨0,1,1,1,1,1,-1,0,0,980496656454629⟩,
  ⟨0,1,1,1,1,1,0,0,0,4527657822576855⟩,
  ⟨0,1,1,1,1,1,1,0,0,16075719928230908⟩,
  ⟨0,1,2,1,-1,1,0,0,0,60730762327002⟩,
  ⟨0,1,2,1,0,1,0,0,0,488228927764316⟩,
  ⟨0,1,3,1,0,0,0,0,0,52098479982657⟩,
  ⟨0,2,0,0,1,1,1,0,0,31149004981560728⟩,
  ⟨0,2,0,1,-1,-1,-1,0,0,20127159349075056⟩,
  ⟨0,2,0,1,-1,1,-1,0,0,7508084056655899⟩,
  ⟨0,2,0,1,0,1,0,0,0,3791927918335326⟩,
  ⟨0,2,0,1,1,-1,1,0,0,5361843327415486⟩,
  ⟨0,2,0,1,1,1,1,0,0,207712285008031744⟩,
  ⟨0,2,1,1,-1,-1,0,0,0,1478819045346174⟩,
  ⟨0,2,1,1,0,-1,0,0,0,2070639526678276⟩,
  ⟨0,2,1,1,0,1,0,0,0,4835499274415989⟩,
  ⟨0,2,1,1,1,0,0,0,0,1921606592328192⟩,
  ⟨0,2,3,1,0,0,0,0,0,204802568616938⟩,
  ⟨0,3,0,1,-1,-1,0,0,0,1824476389585190⟩,
  ⟨0,3,0,1,-1,1,0,0,0,8019869599171767⟩,
  ⟨0,3,0,1,0,1,0,0,0,19635466771736768⟩,
  ⟨0,3,0,1,1,1,0,0,0,34653782540983580⟩,
  ⟨0,3,2,1,0,0,0,0,0,206711952285327⟩,
  ⟨0,4,0,1,0,0,0,0,0,4003622355740918⟩,
  ⟨2,0,0,1,-1,0,-1,0,0,16435316797001722⟩,
  ⟨2,0,0,1,-1,1,-1,0,0,6411579499708089⟩,
  ⟨2,0,0,1,-1,1,-1,1,0,5160811166298102⟩,
  ⟨2,0,0,1,-1,1,0,1,0,52350283143332048⟩,
  ⟨2,0,0,1,0,0,0,-1,0,52583776330368728⟩,
  ⟨2,0,0,1,0,0,0,1,0,17492408862848904⟩,
  ⟨2,0,0,1,1,0,-1,-1,0,485652789748235⟩,
  ⟨2,0,0,1,1,0,0,0,0,7497813535718323⟩,
  ⟨2,0,0,1,1,0,1,0,1,18991574178710700⟩,
  ⟨2,0,0,1,1,0,1,1,1,45619666873385392⟩,
  ⟨2,0,0,1,1,1,0,1,1,34877980508482960⟩,
  ⟨2,0,0,1,1,1,1,0,1,87732720940511472⟩,
  ⟨2,0,0,1,1,1,1,1,1,66539869552098584⟩,
  ⟨2,0,1,0,1,1,1,-1,0,2950757149760565⟩,
  ⟨2,0,1,1,-1,1,-1,1,0,2586344760541386⟩,
  ⟨2,0,1,1,-1,1,0,1,0,1509090459125138⟩,
  ⟨2,0,1,1,0,1,0,1,0,6994580089399212⟩,
  ⟨2,0,1,1,1,0,1,1,0,5686126645590900⟩,
  ⟨2,0,1,1,1,1,1,1,0,121017143976267⟩,
  ⟨2,0,2,0,1,-1,-1,0,0,76417712271316⟩,
  ⟨2,0,2,0,1,0,-1,0,0,259731781997581⟩,
  ⟨2,0,3,0,0,1,0,0,0,31823550441162⟩,
  ⟨2,1,0,1,-1,-1,0,1,0,5427045198666427⟩,
  ⟨2,1,0,1,-1,0,1,0,0,3036860448217478⟩,
  ⟨2,1,0,1,-1,1,-1,1,0,41789044323301968⟩,
  ⟨2,1,0,1,0,0,1,1,0,8146496669029877⟩,
  ⟨2,1,0,1,1,-1,1,1,0,12782461398108062⟩,
  ⟨2,1,0,1,1,0,1,0,0,19369100422982320⟩,
  ⟨2,1,0,1,1,0,1,1,0,9215447817243222⟩,
  ⟨2,1,0,1,1,1,0,0,0,33865585295664156⟩,
  ⟨2,1,0,1,1,1,0,1,0,7495923029758180⟩,
  ⟨2,1,0,1,1,1,1,1,0,117909490747486656⟩,
  ⟨2,1,1,1,-1,-1,-1,0,0,367469310026943⟩,
  ⟨2,1,1,1,-1,-1,1,0,0,613704398199768⟩,
  ⟨2,1,1,1,-1,1,1,0,0,2296809090296570⟩,
  ⟨2,1,1,1,0,0,-1,0,0,1102652014074550⟩,
  ⟨2,1,1,1,1,0,-1,0,0,274246464442099⟩,
  ⟨2,1,1,1,1,1,-1,0,0,958097115537375⟩,
  ⟨2,1,1,1,1,1,1,0,0,1930753255109186⟩,
  ⟨2,2,0,1,-1,0,1,0,0,3276083430776416⟩,
  ⟨2,2,0,1,-1,1,0,0,0,10788310328127418⟩,
  ⟨2,2,0,1,1,0,0,0,0,1878301604641764⟩,
  ⟨2,2,0,1,1,1,-1,0,0,12948143592453392⟩,
  ⟨2,2,0,1,1,1,1,0,0,40983643316467640⟩,
  ⟨2,2,2,0,1,0,0,0,0,447522095587146⟩,
  ⟨2,3,1,1,-1,0,0,0,0,221900604826964⟩,
  ⟨2,3,1,1,1,0,0,0,0,1368533344981907⟩,
  ⟨4,0,0,0,1,-1,-1,-1,1,1026742888857120⟩,
  ⟨4,0,0,0,1,-1,-1,1,1,739222192487922⟩,
  ⟨4,0,0,0,1,-1,0,0,1,4193028820443346⟩,
  ⟨4,0,0,0,1,-1,1,-1,1,8787297236030072⟩,
  ⟨4,0,0,0,1,0,-1,-1,1,2111726406657127⟩,
  ⟨4,0,0,0,1,0,1,1,1,2007920954903870⟩,
  ⟨4,0,0,0,1,1,-1,1,1,39123113477659⟩,
  ⟨4,0,0,0,1,1,1,0,1,2241756058241976⟩,
  ⟨4,1,0,0,1,-1,-1,-1,0,222086720551011⟩,
  ⟨4,1,0,0,1,-1,1,-1,0,5202520465780552⟩,
  ⟨4,1,0,0,1,0,-1,-1,0,1103535057088139⟩,
  ⟨4,1,0,0,1,1,0,-1,0,586288728591996⟩,
  ⟨4,1,0,0,1,1,1,-1,0,683181135706638⟩,
  ⟨4,4,0,0,1,0,0,0,0,62936957354462⟩],
  fun n => if n = 3 then 585406370631018 else if n = 4 then 585406370631018 else if n = 5 then 5352785040929850 else if n = 6 then 1882170462176585 else if n = 7 then 9565801996596356 else if n = 8 then -6166309913968506 else 0, fun n => if n = 8 then 115 else -6⟩

private theorem t6c00 : block a6 0 0 = true := by decide +kernel
private theorem t6c01 : block a6 0 1 = true := by decide +kernel
private theorem t6c02 : block a6 0 2 = true := by decide +kernel
private theorem t6c03 : block a6 0 3 = true := by decide +kernel
private theorem t6c04 : block a6 0 4 = true := by decide +kernel
private theorem t6c05 : block a6 0 5 = true := by decide +kernel
private theorem t6c06 : block a6 0 6 = true := by decide +kernel
private theorem t6c07 : block a6 0 7 = true := by decide +kernel
private theorem t6c08 : block a6 0 8 = true := by decide +kernel

private theorem t6l0 : upTo (8-0) (block a6 0) = true :=
  more (more (more (more (more (more (more (more (first t6c00) t6c01) t6c02) t6c03) t6c04) t6c05) t6c06) t6c07) t6c08

private theorem t6c10 : block a6 1 0 = true := by decide +kernel
private theorem t6c11 : block a6 1 1 = true := by decide +kernel
private theorem t6c12 : block a6 1 2 = true := by decide +kernel
private theorem t6c13 : block a6 1 3 = true := by decide +kernel
private theorem t6c14 : block a6 1 4 = true := by decide +kernel
private theorem t6c15 : block a6 1 5 = true := by decide +kernel
private theorem t6c16 : block a6 1 6 = true := by decide +kernel
private theorem t6c17 : block a6 1 7 = true := by decide +kernel

private theorem t6l1 : upTo (8-1) (block a6 1) = true :=
  more (more (more (more (more (more (more (first t6c10) t6c11) t6c12) t6c13) t6c14) t6c15) t6c16) t6c17

private theorem t6c20 : block a6 2 0 = true := by decide +kernel
private theorem t6c21 : block a6 2 1 = true := by decide +kernel
private theorem t6c22 : block a6 2 2 = true := by decide +kernel
private theorem t6c23 : block a6 2 3 = true := by decide +kernel
private theorem t6c24 : block a6 2 4 = true := by decide +kernel
private theorem t6c25 : block a6 2 5 = true := by decide +kernel
private theorem t6c26 : block a6 2 6 = true := by decide +kernel

private theorem t6l2 : upTo (8-2) (block a6 2) = true :=
  more (more (more (more (more (more (first t6c20) t6c21) t6c22) t6c23) t6c24) t6c25) t6c26

private theorem t6c30 : block a6 3 0 = true := by decide +kernel
private theorem t6c31 : block a6 3 1 = true := by decide +kernel
private theorem t6c32 : block a6 3 2 = true := by decide +kernel
private theorem t6c33 : block a6 3 3 = true := by decide +kernel
private theorem t6c34 : block a6 3 4 = true := by decide +kernel
private theorem t6c35 : block a6 3 5 = true := by decide +kernel

private theorem t6l3 : upTo (8-3) (block a6 3) = true :=
  more (more (more (more (more (first t6c30) t6c31) t6c32) t6c33) t6c34) t6c35

private theorem t6c40 : block a6 4 0 = true := by decide +kernel
private theorem t6c41 : block a6 4 1 = true := by decide +kernel
private theorem t6c42 : block a6 4 2 = true := by decide +kernel
private theorem t6c43 : block a6 4 3 = true := by decide +kernel
private theorem t6c44 : block a6 4 4 = true := by decide +kernel

private theorem t6l4 : upTo (8-4) (block a6 4) = true :=
  more (more (more (more (first t6c40) t6c41) t6c42) t6c43) t6c44

private theorem t6c50 : block a6 5 0 = true := by decide +kernel
private theorem t6c51 : block a6 5 1 = true := by decide +kernel
private theorem t6c52 : block a6 5 2 = true := by decide +kernel
private theorem t6c53 : block a6 5 3 = true := by decide +kernel

private theorem t6l5 : upTo (8-5) (block a6 5) = true :=
  more (more (more (first t6c50) t6c51) t6c52) t6c53

private theorem t6c60 : block a6 6 0 = true := by decide +kernel
private theorem t6c61 : block a6 6 1 = true := by decide +kernel
private theorem t6c62 : block a6 6 2 = true := by decide +kernel

private theorem t6l6 : upTo (8-6) (block a6 6) = true :=
  more (more (first t6c60) t6c61) t6c62

private theorem t6c70 : block a6 7 0 = true := by decide +kernel
private theorem t6c71 : block a6 7 1 = true := by decide +kernel

private theorem t6l7 : upTo (8-7) (block a6 7) = true :=
  more (first t6c70) t6c71

private theorem t6c80 : block a6 8 0 = true := by decide +kernel

private theorem t6l8 : upTo (8-8) (block a6 8) = true :=
  first t6c80

theorem pass6 : passes a6 = true :=
  more (more (more (more (more (more (more (more (first t6l0) t6l1) t6l2) t6l3) t6l4) t6l5) t6l6) t6l7) t6l8


def a7 : Cert := ⟨[
  ⟨0,0,0,0,0,0,1,-1,0,25668129243288220⟩,
  ⟨0,0,0,0,0,1,-1,-1,0,11644085413703790⟩,
  ⟨0,0,0,1,0,-1,-1,-1,0,81577069737710272⟩,
  ⟨0,0,0,1,0,-1,1,-1,0,4788457409490418⟩,
  ⟨0,0,1,0,0,1,1,1,0,6243927764290197⟩,
  ⟨0,0,1,0,1,0,1,1,0,2657983371670180⟩,
  ⟨0,0,1,1,-1,-1,1,1,0,551602562050366⟩,
  ⟨0,0,1,1,-1,1,-1,1,0,2963960721766556⟩,
  ⟨0,0,1,1,0,-1,-1,1,0,99487844178112⟩,
  ⟨0,0,1,1,0,-1,1,1,0,1532530164665146⟩,
  ⟨0,0,1,1,0,1,0,1,0,231574458870421⟩,
  ⟨0,0,1,1,1,-1,1,1,0,857082277196719⟩,
  ⟨0,0,1,1,1,1,-1,1,0,1574349255863474⟩,
  ⟨0,0,1,1,1,1,0,1,0,5112571962239252⟩,
  ⟨0,0,1,1,1,1,1,1,0,14846105514636072⟩,
  ⟨0,0,2,0,1,0,-1,0,0,443781269046846⟩,
  ⟨0,0,2,1,-1,1,1,0,0,102351262659245⟩,
  ⟨0,0,2,1,1,1,-1,0,0,360650187831134⟩,
  ⟨0,0,3,1,0,0,0,0,0,141376059554078⟩,
  ⟨0,0,3,1,0,1,0,0,0,42317109128339⟩,
  ⟨0,1,0,0,0,0,1,1,0,781469691757869⟩,
  ⟨0,1,0,0,1,1,1,1,0,173349285868587680⟩,
  ⟨0,1,0,1,-1,-1,1,-1,0,14399146459047850⟩,
  ⟨0,1,0,1,-1,0,-1,-1,0,11832227295963372⟩,
  ⟨0,1,0,1,0,-1,-1,-1,0,23298508901407504⟩,
  ⟨0,1,0,1,0,0,1,-1,0,4859007223348855⟩,
  ⟨0,1,0,1,0,1,1,1,0,160981409846854400⟩,
  ⟨0,1,0,1,1,-1,-1,-1,0,3454486098400417⟩,
  ⟨0,1,0,1,1,-1,1,-1,0,2472258084389808⟩,
  ⟨0,1,0,1,1,0,1,1,0,111356730617046768⟩,
  ⟨0,1,0,1,1,1,-1,1,0,3900094677250038⟩,
  ⟨0,1,0,1,1,1,1,-1,0,5222880320653504⟩,
  ⟨0,1,0,1,1,1,1,1,0,233608515425512064⟩,
  ⟨0,1,1,1,-1,-1,1,0,0,2737755774209090⟩,
  ⟨0,1,1,1,-1,0,0,0,0,421681237262618⟩,
  ⟨0,1,1,1,-1,1,1,0,0,6759031500485516⟩,
  ⟨0,1,1,1,0,-1,-1,0,0,3536997897519514⟩,
  ⟨0,1,1,1,1,-1,1,0,0,1332814159864521⟩,
  ⟨0,1,1,1,1,1,-1,0,0,1629071257368311⟩,
  ⟨0,1,1,1,1,1,1,0,0,19220009775116788⟩,
  ⟨0,1,2,1,-1,-1,0,0,0,117661907306454⟩,
  ⟨0,1,2,1,0,-1,0,0,0,332474458696721⟩,
  ⟨0,1,2,1,1,-1,0,0,0,2161863983994⟩,
  ⟨0,1,2,1,1,1,0,0,0,34800464310228⟩,
  ⟨0,1,3,1,1,0,0,0,0,14079750332727⟩,
  ⟨0,2,0,0,1,1,1,0,0,81722438189477024⟩,
  ⟨0,2,0,1,-1,1,-1,0,0,39860471011262840⟩,
  ⟨0,2,0,1,0,-1,0,0,0,10572276169119658⟩,
  ⟨0,2,0,1,1,1,1,0,0,162734103322376160⟩,
  ⟨0,2,1,1,0,-1,0,0,0,3181566400795914⟩,
  ⟨0,2,1,1,0,1,0,0,0,1582127008103737⟩,
  ⟨0,2,1,1,1,1,0,0,0,1272623827586866⟩,
  ⟨0,2,3,1,0,0,0,0,0,303440099544262⟩,
  ⟨0,3,0,1,-1,-1,0,0,0,464251541977001⟩,
  ⟨0,3,0,1,-1,1,0,0,0,14547983431482698⟩,
  ⟨0,3,0,1,0,-1,0,0,0,23288385681445100⟩,
  ⟨0,3,0,1,1,1,0,0,0,31518540556145420⟩,
  ⟨0,3,1,1,-1,0,0,0,0,140761958044245⟩,
  ⟨2,0,0,1,-1,0,-1,1,1,10476861892305610⟩,
  ⟨2,0,0,1,-1,1,-1,0,1,11743220226612520⟩,
  ⟨2,0,0,1,-1,1,-1,1,0,1272442619647160⟩,
  ⟨2,0,0,1,-1,1,0,0,1,27385990853585228⟩,
  ⟨2,0,0,1,0,0,0,0,0,55989341038440456⟩,
  ⟨2,0,0,1,0,0,0,1,1,7712752365870720⟩,
  ⟨2,0,0,1,1,0,0,1,1,35433692364722624⟩,
  ⟨2,0,0,1,1,0,1,-1,1,44150003379618376⟩,
  ⟨2,0,0,1,1,0,1,0,1,8713324905437305⟩,
  ⟨2,0,0,1,1,1,0,0,1,35243535165070416⟩,
  ⟨2,0,0,1,1,1,1,1,1,174382685880179232⟩,
  ⟨2,0,1,1,-1,-1,-1,1,0,1598727656616891⟩,
  ⟨2,0,1,1,0,1,0,1,0,8883820932053712⟩,
  ⟨2,0,1,1,1,0,1,1,0,7416688877012510⟩,
  ⟨2,0,1,1,1,1,0,1,0,613605708627579⟩,
  ⟨2,0,1,1,1,1,1,0,0,1442081547592808⟩,
  ⟨2,0,2,0,1,-1,-1,0,0,155674112394152⟩,
  ⟨2,0,2,0,1,0,-1,0,0,608797996133141⟩,
  ⟨2,0,2,0,1,1,-1,0,0,104471324850257⟩,
  ⟨2,1,0,1,-1,-1,-1,1,0,7576486002861183⟩,
  ⟨2,1,0,1,-1,0,-1,0,0,4359286957845227⟩,
  ⟨2,1,0,1,-1,1,-1,0,0,26439430942908312⟩,
  ⟨2,1,0,1,-1,1,0,1,0,16717193900028424⟩,
  ⟨2,1,0,1,0,0,1,0,0,579737498226692⟩,
  ⟨2,1,0,1,1,0,0,1,0,33025875945377920⟩,
  ⟨2,1,0,1,1,0,1,-1,0,2475235551938370⟩,
  ⟨2,1,0,1,1,1,0,-1,0,1345752361844754⟩,
  ⟨2,1,0,1,1,1,1,1,0,168655550157243776⟩,
  ⟨2,1,1,1,-1,1,1,0,0,1638703579178419⟩,
  ⟨2,1,1,1,1,1,-1,0,0,3009212144818112⟩,
  ⟨2,1,1,1,1,1,1,0,0,1271715829467266⟩,
  ⟨2,2,0,1,-1,0,0,0,0,6592182998293416⟩,
  ⟨2,2,0,1,-1,0,1,0,0,4354952870463970⟩,
  ⟨2,2,0,1,-1,1,1,0,0,10470856730147276⟩,
  ⟨2,2,0,1,1,0,0,0,0,575712496680487⟩,
  ⟨2,2,0,1,1,1,-1,0,0,1798379010009462⟩,
  ⟨2,2,0,1,1,1,1,0,0,52377664335532360⟩,
  ⟨2,3,0,1,1,1,0,0,0,1029009278351062⟩,
  ⟨2,3,1,1,-1,0,0,0,0,221513356587717⟩,
  ⟨2,3,1,1,1,0,0,0,0,644209186203911⟩,
  ⟨2,4,1,1,0,0,0,0,0,46082205016499⟩,
  ⟨4,0,0,0,0,1,-1,-1,0,1201990746362304⟩,
  ⟨4,0,0,0,0,1,-1,1,0,4227448294711178⟩,
  ⟨4,0,0,0,0,1,1,-1,0,1847788135898724⟩,
  ⟨4,0,0,0,0,1,1,1,0,5487241152264054⟩,
  ⟨4,0,0,0,1,1,1,1,1,1905822379547912⟩,
  ⟨4,0,0,0,5,0,0,0,4,939363750699790⟩,
  ⟨4,0,1,0,0,1,-1,-1,0,352974156448536⟩,
  ⟨4,1,0,0,1,-1,-1,-1,0,1514402691143586⟩,
  ⟨4,1,0,0,1,-1,-1,1,0,382083302204572⟩,
  ⟨4,1,0,0,1,-1,1,-1,0,158818531629027⟩,
  ⟨4,1,0,0,1,1,1,1,0,2690578651493156⟩],
  fun n => if n = 3 then 2695439491814070 else if n = 4 then 819564082851308 else if n = 5 then 4790157538531926 else if n = 6 then 461294466682311 else if n = 7 then 2896825827919948 else 0, fun n => if n = 8 then 114 else -7⟩

private theorem t7c00 : block a7 0 0 = true := by decide +kernel
private theorem t7c01 : block a7 0 1 = true := by decide +kernel
private theorem t7c02 : block a7 0 2 = true := by decide +kernel
private theorem t7c03 : block a7 0 3 = true := by decide +kernel
private theorem t7c04 : block a7 0 4 = true := by decide +kernel
private theorem t7c05 : block a7 0 5 = true := by decide +kernel
private theorem t7c06 : block a7 0 6 = true := by decide +kernel
private theorem t7c07 : block a7 0 7 = true := by decide +kernel
private theorem t7c08 : block a7 0 8 = true := by decide +kernel

private theorem t7l0 : upTo (8-0) (block a7 0) = true :=
  more (more (more (more (more (more (more (more (first t7c00) t7c01) t7c02) t7c03) t7c04) t7c05) t7c06) t7c07) t7c08

private theorem t7c10 : block a7 1 0 = true := by decide +kernel
private theorem t7c11 : block a7 1 1 = true := by decide +kernel
private theorem t7c12 : block a7 1 2 = true := by decide +kernel
private theorem t7c13 : block a7 1 3 = true := by decide +kernel
private theorem t7c14 : block a7 1 4 = true := by decide +kernel
private theorem t7c15 : block a7 1 5 = true := by decide +kernel
private theorem t7c16 : block a7 1 6 = true := by decide +kernel
private theorem t7c17 : block a7 1 7 = true := by decide +kernel

private theorem t7l1 : upTo (8-1) (block a7 1) = true :=
  more (more (more (more (more (more (more (first t7c10) t7c11) t7c12) t7c13) t7c14) t7c15) t7c16) t7c17

private theorem t7c20 : block a7 2 0 = true := by decide +kernel
private theorem t7c21 : block a7 2 1 = true := by decide +kernel
private theorem t7c22 : block a7 2 2 = true := by decide +kernel
private theorem t7c23 : block a7 2 3 = true := by decide +kernel
private theorem t7c24 : block a7 2 4 = true := by decide +kernel
private theorem t7c25 : block a7 2 5 = true := by decide +kernel
private theorem t7c26 : block a7 2 6 = true := by decide +kernel

private theorem t7l2 : upTo (8-2) (block a7 2) = true :=
  more (more (more (more (more (more (first t7c20) t7c21) t7c22) t7c23) t7c24) t7c25) t7c26

private theorem t7c30 : block a7 3 0 = true := by decide +kernel
private theorem t7c31 : block a7 3 1 = true := by decide +kernel
private theorem t7c32 : block a7 3 2 = true := by decide +kernel
private theorem t7c33 : block a7 3 3 = true := by decide +kernel
private theorem t7c34 : block a7 3 4 = true := by decide +kernel
private theorem t7c35 : block a7 3 5 = true := by decide +kernel

private theorem t7l3 : upTo (8-3) (block a7 3) = true :=
  more (more (more (more (more (first t7c30) t7c31) t7c32) t7c33) t7c34) t7c35

private theorem t7c40 : block a7 4 0 = true := by decide +kernel
private theorem t7c41 : block a7 4 1 = true := by decide +kernel
private theorem t7c42 : block a7 4 2 = true := by decide +kernel
private theorem t7c43 : block a7 4 3 = true := by decide +kernel
private theorem t7c44 : block a7 4 4 = true := by decide +kernel

private theorem t7l4 : upTo (8-4) (block a7 4) = true :=
  more (more (more (more (first t7c40) t7c41) t7c42) t7c43) t7c44

private theorem t7c50 : block a7 5 0 = true := by decide +kernel
private theorem t7c51 : block a7 5 1 = true := by decide +kernel
private theorem t7c52 : block a7 5 2 = true := by decide +kernel
private theorem t7c53 : block a7 5 3 = true := by decide +kernel

private theorem t7l5 : upTo (8-5) (block a7 5) = true :=
  more (more (more (first t7c50) t7c51) t7c52) t7c53

private theorem t7c60 : block a7 6 0 = true := by decide +kernel
private theorem t7c61 : block a7 6 1 = true := by decide +kernel
private theorem t7c62 : block a7 6 2 = true := by decide +kernel

private theorem t7l6 : upTo (8-6) (block a7 6) = true :=
  more (more (first t7c60) t7c61) t7c62

private theorem t7c70 : block a7 7 0 = true := by decide +kernel
private theorem t7c71 : block a7 7 1 = true := by decide +kernel

private theorem t7l7 : upTo (8-7) (block a7 7) = true :=
  more (first t7c70) t7c71

private theorem t7c80 : block a7 8 0 = true := by decide +kernel

private theorem t7l8 : upTo (8-8) (block a7 8) = true :=
  first t7c80

theorem pass7 : passes a7 = true :=
  more (more (more (more (more (more (more (more (first t7l0) t7l1) t7l2) t7l3) t7l4) t7l5) t7l6) t7l7) t7l8


end NR60.Sharper
