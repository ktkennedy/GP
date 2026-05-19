# GPflow 로 GP 공부하기

이 폴더는 GPflow 저장소를 교재 삼아 Gaussian Process 를
**수학 → 코드 → 직접 구현** 으로 학습하기 위한 자료다.

## 핵심 아이디어

이 저장소의 강점은 `doc/sphinx/notebooks/theory/` 의 노트북이 **수식을 유도**하고,
바로 그 수식이 `gpflow/` 소스에 거의 1:1로 구현되어 있다는 점이다.
예: `gpflow/models/gpr.py` 의 `log_marginal_likelihood` 는 docstring 수식
$\mathcal{N}(Y\,|\,0,\,K+\sigma_n^2I)$ 를 Cholesky 로 그대로 구현한다.

그래서 노트북만 읽지 않고, **수식 ↔ 소스 ↔ 직접 구현** 을 삼각측량한다.

## 폴더 구성

| 파일 | 용도 |
|------|------|
| `SETUP.md` | 환경 세팅 — 가상환경, `pip install -e .`, 노트북 변환 |
| `convert_notebooks.ps1` | `doc/.../*.pct.py` 를 실행 가능한 `.ipynb` 로 변환 |
| `STUDY_PLAN.md` | **7단계 로드맵** — 단계별 수학·노트북·소스·구현 과제 체크리스트 |
| `PROGRESS.md` | 학습 일지 — 세션별 기록, 진척 표 |
| `exercises/phase1_gpr_from_scratch.ipynb` | Phase 1 실습 — NumPy 로 GPR 직접 구현 (빈칸 채우기) |
| `exercises/phase3_vgp_from_scratch.ipynb` | Phase 3 실습 — VGP 분류: ELBO·KL·예측 직접 구현 |
| `exercises/phase4_sgpr_from_scratch.ipynb` | Phase 4 실습 — SGPR collapsed bound 직접 구현 |

## 시작 순서

1. **`SETUP.md`** 를 따라 환경을 만들고 노트북을 변환한다.
2. **`STUDY_PLAN.md`** Phase 0 부터 순서대로 진행한다.
   - 각 Phase: 노트북 읽기 → 소스 추적 → 직접 구현 → GPflow 와 대조
3. 세션마다 **`PROGRESS.md`** 에 막힌 점·검증 결과를 기록한다.

> 순서를 지킬 것: theory 노트북은 getting_started 를 끝낸 뒤 보도록 설계돼 있다
> (`doc/sphinx/user_guide.rst` 명시). Phase 1(Exact GPR)이 모든 것의 기초다.

## 한 칸을 닫는 기준

"노트북을 읽었다" 가 아니라 — ① 수식을 백지에 적을 수 있고 ② 그 수식이 소스 어디에
구현됐는지 짚을 수 있고 ③ 직접 구현 결과가 GPflow 와 `np.allclose` 로 일치할 때.
