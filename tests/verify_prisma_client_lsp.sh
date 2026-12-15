#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
# tsserver가 돌려주는 실제 경로와 버퍼 경로가 같도록 심볼릭 링크를 푼 경로를 쓴다.
fixture_root="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$fixture_root"' EXIT

# 주석으로 snacks bigfile 기준인 1.5MB를 넘긴다.
write_big_types() {
  mkdir -p "$(dirname "$1")"
  {
    printf 'export type UserWhereUniqueInput = {\n  viewCount?: BigIntFilter<"User">\n}\n'
    awk 'BEGIN { for (i = 0; i < 30000; i++) print "// 생성 파일의 크기를 재현하기 위해 반복하는 주석 줄" }'
    printf 'export type BigIntFilter<Model> = { equals?: bigint; model?: Model }\n'
  } > "$1"
}

# 프로젝트를 둘 만들어 생성 파일이 자기 프로젝트의 vtsls에 붙는지도 확인한다.
for project in first second; do
  project_root="$fixture_root/$project"
  mkdir -p "$project_root/src"
  printf '{}\n' > "$project_root/package-lock.json"
  printf '{"compilerOptions":{"strict":true,"target":"ES2022","module":"commonjs"},"include":["src/**/*.ts"]}\n' \
    > "$project_root/tsconfig.json"
  write_big_types "$project_root/node_modules/.prisma/client/index.d.ts"
  printf 'import { UserWhereUniqueInput } from "../node_modules/.prisma/client";\nexport const where: UserWhereUniqueInput = {};\n' \
    > "$project_root/src/main.ts"
done
write_big_types "$fixture_root/first/node_modules/other-client/index.d.ts"

NVIM_PRISMA_REPO="$repo_root" NVIM_PRISMA_FIXTURE="$fixture_root" \
  nvim --headless -u NONE -l "$repo_root/tests/verify_prisma_client_lsp.lua"
