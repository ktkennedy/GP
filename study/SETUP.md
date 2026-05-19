# 환경 세팅

GP 학습을 시작하기 전에 환경을 준비한다. 목표는 두 가지다.

1. **읽으면서 실행할 수 있는 노트북** 확보 (`.pct.py` → `.ipynb` 변환)
2. **소스를 읽으며 학습하는** 환경 (저장소를 editable 모드로 설치)

---

## 1. 가상환경 + 패키지

```powershell
# 저장소 루트에서
python -m venv .venv
.\.venv\Scripts\Activate.ps1

# GPflow 를 "editable" 로 설치 — 우리가 읽는 gpflow/ 소스가 곧 실행되는 코드가 된다.
pip install -e .

# 학습 도구
pip install jupytext jupyterlab matplotlib scipy
```

> `pip install -e .` 가 핵심이다. PyPI 의 `gpflow` 대신 **이 저장소의 소스**를 설치하므로,
> `gpflow/models/gpr.py` 에 `print` 를 찍거나 수식을 고쳐보면 그대로 동작에 반영된다.
> 이게 "코드를 읽으며 공부"의 핵심 도구다.

설치 확인:

```powershell
python -c "import gpflow, tensorflow as tf; print('gpflow', gpflow.__version__, '/ tf', tf.__version__)"
```

---

## 2. 노트북 변환 (`.pct.py` → `.ipynb`)

`doc/sphinx/notebooks/` 의 학습 노트북은 jupytext "percent" 포맷(`.pct.py`)과
마크다운(`.md`)으로 저장돼 있어 Jupyter 에서 바로 열리지 않는다. 변환 스크립트를 실행한다.

```powershell
.\study\convert_notebooks.ps1
```

- 각 `.pct.py` / `.md` 옆에 같은 이름의 `.ipynb` 가 생성된다 (in-place 변환).
- helper 모듈(`mdn_plotting.py` 등)과 `theory/data/` 가 노트북 옆에 그대로 있으므로
  변환된 노트북이 곧바로 실행된다.

변환 후 Jupyter 실행:

```powershell
jupyter lab
```

---

## 3. (대안) Sphinx 문서 전체 빌드

노트북을 개별로 안 열고 **HTML 문서 사이트**로 통독하고 싶다면:

```powershell
cd doc
python build_docs.py    # 옵션 확인은 파일 상단 참고
```

빌드된 HTML 을 브라우저로 열어 읽는다. 단, 셀을 직접 수정·실험할 수 없으므로
**학습용으로는 노트북 변환 방식을 추천**한다.

---

## 다음 단계

세팅이 끝나면 [STUDY_PLAN.md](STUDY_PLAN.md) Phase 0 부터 시작한다.
진행 기록은 [PROGRESS.md](PROGRESS.md) 에 남긴다.
