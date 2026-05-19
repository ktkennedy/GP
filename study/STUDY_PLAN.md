# GPflow 기반 GP 학습 로드맵

> 목표: Gaussian Process 를 **수학 → 코드 → 직접 구현** 삼각측량으로 학습한다.
> 각 Phase 마다 ① 수식을 읽고 ② GPflow 소스에서 그 수식을 찾아 추적하고
> ③ NumPy 로 직접 구현해 GPflow 결과와 `np.allclose` 로 대조한다.
>
> 노트북 경로는 `convert_notebooks.ps1` 실행 후 생기는 `.ipynb` 기준이다.
> 소스 경로는 저장소 루트 기준 (편집기에서 클릭 가능).

학습 원칙 3가지:

- **검증 습관** — 직접 구현하면 반드시 GPflow 결과와 수치 비교. `Sanity_check` 노트북이 좋은 정답지다.
- **shape 주석 활용** — 소스의 `check_shapes` 데코레이터(`"data[0]: [N, D]"`)가 차원 길잡이다.
- **테스트가 곧 예제** — 함수 동작이 헷갈리면 `tests/` 의 해당 테스트를 본다.

---

## Phase 0 — 수학 기반 복습 (가벼움)

> 배경이 탄탄하므로 빠르게 점검만. 아래 항목이 즉답되면 Phase 1 로.

- [ ] 다변량 가우시안의 **주변 분포 / 조건부 분포** 공식을 적을 수 있다 → GP 의 전부다
- [ ] 양의 정부호 행렬, **Cholesky 분해** $A = LL^\top$ 와 삼각 시스템 풀이
- [ ] 주변우도(marginal likelihood) = 우도를 사전분포로 적분한 것, 그 베이지안 의미
- [ ] log-determinant 를 Cholesky 로 계산: $\log|A| = 2\sum_i \log L_{ii}$

참고 자료:

- MacKay 입문 글: http://www.inference.org.uk/mackay/gpB.pdf
- Rasmussen & Williams, *GPML* 2장: https://gaussianprocess.org/gpml/ (무료 PDF)

---

## Phase 1 — Exact GP Regression

> 목표: 가우시안 우도 GP 회귀의 주변우도와 예측 분포를 완전히 이해하고 직접 구현한다.
> **이 단계가 가장 중요하다.** 이후 모든 모델은 여기서 무언가를 근사한 것이다.

**수학**

- 주변우도 $\log p(y) = \log \mathcal{N}(y\,|\,0,\, K + \sigma_n^2 I)$
- 예측 조건부 분포 $p(f_* | y)$ — 평균 $K_*^\top(K+\sigma_n^2I)^{-1}y$, 분산 $K_{**}-K_*^\top(\cdot)^{-1}K_*$
- Cholesky 기반 안정적 계산 (R&W Algorithm 2.1)

**읽을 노트북**

- [ ] `doc/sphinx/notebooks/getting_started/basic_usage.ipynb`
- [ ] `doc/sphinx/notebooks/getting_started/mean_functions.ipynb`
- [ ] `doc/sphinx/notebooks/getting_started/parameters_and_their_optimisation.ipynb`

**소스 코드 추적**

- [ ] `gpflow/models/gpr.py` — `log_marginal_likelihood` (L91): docstring 수식이 코드와 1:1
- [ ] `gpflow/logdensities.py` — `multivariate_normal` (L139): Cholesky 로 가우시안 로그밀도
- [ ] `gpflow/conditionals/util.py` — `base_conditional` (L37): 예측 분포의 핵심 함수
- [ ] `gpflow/utilities/` — `add_likelihood_noise_cov`: $K + \sigma_n^2 I$ 만드는 부분

**직접 구현 과제**

- [ ] `study/exercises/phase1_gpr_from_scratch.ipynb` 의 `# TODO` 채우기:
      RBF 커널 → Cholesky → log marginal likelihood → 예측 평균/분산 → 하이퍼파라미터 최적화

**검증**

- 노트북 마지막 셀에서 GPflow `GPR` 의 LML·예측과 `np.allclose` 비교가 통과해야 한다.

---

## Phase 2 — 커널과 하이퍼파라미터

> 목표: 커널이 GP 의 사전분포를 어떻게 결정하는지, 파라미터 제약/변환이 어떻게 구현되는지.

**수학**

- 정상(stationary) 커널: RBF, Matérn 1/2·3/2·5/2 — smoothness 와의 관계
- 커널의 합·곱이 다시 유효한 커널인 이유
- 양수 제약 파라미터의 재매개화(softplus 등)와 prior

**읽을 노트북**

- [ ] `doc/sphinx/notebooks/getting_started/kernels.ipynb`
- [ ] `doc/sphinx/notebooks/tailor/kernel_design.ipynb` — 브라운 운동 커널 직접 구현 예제

**소스 코드 추적**

- [ ] `gpflow/kernels/stationaries.py` — RBF, Matern12/32/52 의 `K` / `K_diag`
- [ ] `gpflow/kernels/base.py` — `Sum`, `Product` 등 커널 조합 연산자
- [ ] `gpflow/base.py` — `Parameter`, positive transform, prior 가 붙는 방식

**직접 구현 과제**

- [ ] `tailor/kernel_design` 노트북의 브라운 운동 커널을 **보지 않고** 직접 작성 → 정답과 대조
- [ ] Phase 1 의 scratch GPR 에 Matérn-3/2 커널을 추가하고 RBF 와 예측 곡선 비교

**검증**

- 직접 만든 커널을 GPflow 모델에 꽂아 학습이 되는지 확인 (`kernel_design` 노트북 방식).

---

## Phase 3 — 비가우시안 우도와 변분추론 (VGP)

> 목표: 우도가 가우시안이 아닐 때(분류 등) 주변우도가 닫힌 형태가 아니게 되는 문제와,
> 변분추론(ELBO, KL)으로 이를 푸는 방법.

**수학**

- ELBO = (기대 로그우도) − KL(q ‖ prior), 왜 이것이 $\log p(y)$ 의 하한인가
- 가우시안 간 KL 발산의 닫힌 형태
- 비가우시안 우도의 1차원 적분을 구적법(quadrature)으로 처리

**읽을 노트북**

- [ ] `doc/sphinx/notebooks/getting_started/classification_and_other_data_distributions.ipynb`
- [ ] `doc/sphinx/notebooks/theory/vgp_notes.ipynb` — ★VGP 수식 유도★

**소스 코드 추적**

- [ ] `gpflow/models/vgp.py` — `elbo` (L111)
- [ ] `gpflow/kullback_leiblers.py` — `gauss_kl` (L59): 가우시안 KL 의 구현
- [ ] `gpflow/likelihoods/` — `Bernoulli`, `Gaussian` 등 우도 클래스
- [ ] `gpflow/quadrature/` — Gauss–Hermite 구적법

**직접 구현 과제**

- [ ] `study/exercises/phase3_vgp_from_scratch.ipynb` 의 `# TODO` 채우기:
      Gauss-Hermite 구적법 기대 로그우도 → whitened KL → 예측 분포

**검증**

- 노트북 Step 6 에서 GPflow `VGP` 의 ELBO·예측과 `np.allclose` 가 통과해야 한다.

---

## Phase 4 — 희소 GP / 대용량 데이터 (SGPR · SVGP)

> 목표: $O(N^3)$ 비용을 inducing point M개로 줄이는 희소 근사. GP 의 실전 핵심.

**수학**

- inducing variable, $Q_{ff} = K_{fu}K_{uu}^{-1}K_{uf}$ (Nyström 근사)
- SGPR 의 collapsed bound (Titsias 2009) — `theory/SGPR_notes` 의 유도
- SVGP 의 stochastic ELBO (Hensman 2013) — 미니배치 학습
- VFE vs FITC: 왜 GPflow 가 VFE 를 선호하는가

**읽을 노트북**

- [ ] `doc/sphinx/notebooks/getting_started/large_data.ipynb`
- [ ] `doc/sphinx/notebooks/advanced/gps_for_big_data.ipynb`
- [ ] `doc/sphinx/notebooks/theory/SGPR_notes.ipynb` — ★SGPR 유도★
- [ ] `doc/sphinx/notebooks/theory/upper_bound.ipynb`
- [ ] `doc/sphinx/notebooks/theory/FITCvsVFE.ipynb`

**소스 코드 추적**

- [ ] `gpflow/models/sgpr.py` — `elbo` (L276), `logdet_term` (L214), `quad_term` (L251)
- [ ] `gpflow/models/svgp.py` — `elbo` (L166), `prior_kl` (L153)
- [ ] `gpflow/inducing_variables/` — `InducingPoints` 등
- [ ] `gpflow/covariances/` — `Kuf`, `Kuu` 디스패치

**직접 구현 과제**

- [ ] `study/exercises/phase4_sgpr_from_scratch.ipynb` 의 `# TODO` 채우기:
      공통 행렬(A·B·L_B) → logdet 항 → 이차항 → 예측 분포
- [ ] inducing point 개수 M 을 키우며 정확 GP 의 LML 로 수렴하는지 확인 (노트북 Step 8)

**검증**

- 노트북 Step 6: `Z=X` 이면 SGPR ELBO = 정확 GP 의 log marginal likelihood.
- 노트북 Step 7: GPflow `SGPR` 의 ELBO·예측과 정확히 일치 (자유 파라미터가 없으므로).

---

## Phase 5 — 자연그래디언트 · MCMC · CGLB

> 목표: 변분 파라미터의 효율적 최적화와, 근사 대신 표본추출로 사후분포를 다루는 방법.

**수학**

- 자연그래디언트: 변분분포 공간의 Fisher 정보 기하 위에서의 경사
- HMC 로 잠재 GP 함수값과 하이퍼파라미터를 표본추출
- CGLB: conjugate gradient 기반 하한

**읽을 노트북**

- [ ] `doc/sphinx/notebooks/advanced/natural_gradients.ipynb`
- [ ] `doc/sphinx/notebooks/advanced/mcmc.ipynb`
- [ ] `doc/sphinx/notebooks/theory/cglb.ipynb`

**소스 코드 추적**

- [ ] `gpflow/optimizers/` — `NaturalGradient`
- [ ] `gpflow/models/gpmc.py`, `gpflow/models/sgpmc.py` — MCMC 모델
- [ ] `gpflow/models/cglb.py`

**직접 구현 과제**

- [ ] SVGP 를 일반 옵티마이저 vs 자연그래디언트로 학습해 수렴 속도 비교 (노트북 재현)

---

## Phase 6 — 응용 모듈 (관심사 선택)

> 목표: 실제 문제 유형별 GP 변형. 필요한 것만 골라서.

**노트북 (advanced/, tailor/)**

- [ ] `multioutput.ipynb` — 다중 출력
- [ ] `coregionalisation.ipynb` — 출력마다 관측 지점이 다를 때
- [ ] `GPLVM.ipynb` — 비지도 차원축소 (Bayesian GPLVM)
- [ ] `heteroskedastic.ipynb` / `varying_noise.ipynb` — 입력에 따라 변하는 잡음
- [ ] `changepoints.ipynb` — 1D 체제 변화
- [ ] `convolutional.ipynb` — 이미지용 합성곱 커널
- [ ] `multiclass_classification.ipynb` / `ordinal_regression.ipynb`
- [ ] `tailor/gp_nn.ipynb` — 신경망과 GP 결합
- [ ] `fast_predictions.ipynb` — `posterior()` 캐싱으로 예측 가속

**소스 코드 추적 (선택한 주제에 맞춰)**

- `gpflow/models/gplvm.py`, `gpflow/kernels/multioutput/`,
  `gpflow/kernels/changepoints.py`, `gpflow/kernels/convolutional.py`,
  `gpflow/posteriors.py`

---

## 완료 기준

각 Phase 의 체크박스를 닫는 기준은 "노트북을 읽었다" 가 아니라:

1. 해당 수식을 백지에 적을 수 있다
2. GPflow 소스에서 그 수식이 어디에 구현됐는지 짚을 수 있다
3. 직접 구현한 결과가 GPflow 결과와 수치적으로 일치한다 (`np.allclose`)

진행 상황은 [PROGRESS.md](PROGRESS.md) 에 기록한다.
