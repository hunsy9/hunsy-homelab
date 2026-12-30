# 삐삐 배포

[애플리케이션 저장소](https://github.com/hunsy9/beepy)에서 빌드한다. 이 저장소의 `charts/beepy-*`가 배포 차트의 정본이다.

| 환경 | 네임스페이스 | Argo CD Application | 서비스 또는 작업 | Secret |
|---|---|---|---|---|
| 운영 | beepy | beepy-api-live | beepy-api · /api/v1 | beepy-api-production, beepy-api-runtime |
| 운영 | beepy | beepy-worker | 워커 1개 | beepy-worker-live |
| 스테이징 | beepy-staging | beepy-api-staging | beepy-api · /api-staging/v1 | beepy-api-staging, beepy-api-runtime |
| 스테이징 | beepy-staging | beepy-worker-staging | 워커 1개 | beepy-staging-worker |

각 API는 환경별 서버 자격 증명을 사용한다. 운영의 beepy-worker Secret은 계획 전용이다. 두 네임스페이스의 beepy-ghcr-read는 같은 읽기 전용 토큰을 사용하므로 만료 전 함께 교체한다. 비밀값은 Git에 저장하지 않는다.

초대 웹은 앱 저장소의 invite/deploy.sh로 정적 파일과 charts/beepy-invite를 패키징해 운영 beepy에 Helm 릴리스 beepy-invite로 배포한다. 같은 호스트의 /join/과 /.well-known 경로를 확인한다.

## GitOps 배포와 복구

1. 발행 요청이 있으면 앱 저장소 main에서 Publish Beepy images를 수동 실행한다. 실행 요약의 ghcr.io/hunsy9/beepy-api 또는 ghcr.io/hunsy9/beepy-worker 다이제스트를 사용한다.
2. 최신 origin/main에서 별도 브랜치와 워크트리를 만들고 sites/az/<Application>/values.yaml의 image를 변경한다. helm lint와 helm template에는 표의 네임스페이스와 Application에 명시된 releaseName을 사용한다. 스테이징 PR을 검토하고 병합한 뒤 Argo CD의 동기화, Pod imageID, API 인증과 두 계정 테스트, 워커 상태를 검증한다.
3. 운영 배포 요청이 있으면 검증한 동일 다이제스트로 별도 PR을 연다. main에 직접 푸시하지 않는다. root-app은 Application을 관리하며 각 앱에서 selfHeal이 활성화돼 있다. API와 워커에는 수동 Helm 배포를 사용하지 않는다.
4. 운영에서 Prometheus의 beepy_instance 라벨과 BeepyWorkerUnavailable, BeepyQueueDelayed, BeepyDeliveryUnconfirmed를 확인한다. 워커의 notify_ 메트릭 이름은 기존 수집 규격을 유지한다.
5. 장애 시 이전 다이제스트로 복원하는 PR을 연다. 긴급 정지는 해당 워커의 suspended를 true로 바꾼다. 하위 앱의 자동 삭제는 꺼져 있어 라우팅이나 모니터링 설정을 제거할 때 잔존 리소스를 확인한다. 같은 환경의 워커를 중복 기동하지 않는다.
