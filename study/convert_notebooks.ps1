# convert_notebooks.ps1
# GPflow 학습용: doc/sphinx/notebooks/ 의 jupytext 파일(.pct.py, .md)을
# 같은 위치에 .ipynb 로 변환한다 (in-place).
#
# in-place 로 변환하는 이유: 노트북이 import 하는 helper 모듈과 theory/data/ 가
# 노트북 옆에 그대로 있어야 실행되기 때문이다.
#
# 사용법:  .\study\convert_notebooks.ps1

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot          # study/ 의 부모 = 저장소 루트
$srcRoot  = Join-Path $repoRoot 'doc\sphinx\notebooks'

if (-not (Test-Path $srcRoot)) {
    Write-Error "노트북 폴더를 찾을 수 없습니다: $srcRoot"
}

if (-not (Get-Command jupytext -ErrorAction SilentlyContinue)) {
    Write-Error "jupytext 가 설치되어 있지 않습니다. 먼저 'pip install jupytext' 를 실행하세요."
}

# 변환 대상: *.pct.py (percent 포맷 노트북) 과 *.md (theory 의 마크다운 노트북)
# 제외: multiclass_classification.py, mdn_plotting.py 등 plain .py helper 모듈
$files = Get-ChildItem -Path $srcRoot -Recurse -File |
    Where-Object { $_.Name -like '*.pct.py' -or $_.Extension -eq '.md' }

if (-not $files) {
    Write-Warning "변환할 파일이 없습니다."
    return
}

$count = 0
foreach ($f in $files) {
    # foo.pct.py -> foo.ipynb,  bar.md -> bar.ipynb
    $dst = $f.FullName -replace '\.pct\.py$', '.ipynb' -replace '\.md$', '.ipynb'
    $rel = $f.FullName.Substring($srcRoot.Length).TrimStart('\')
    Write-Host ("변환: {0}" -f $rel)
    jupytext --to notebook --output $dst $f.FullName
    $count++
}

Write-Host ""
Write-Host ("완료: {0}개 노트북을 .ipynb 로 변환했습니다." -f $count)
Write-Host "이제 'jupyter lab' 을 실행해 doc/sphinx/notebooks/ 안의 .ipynb 를 여세요."
