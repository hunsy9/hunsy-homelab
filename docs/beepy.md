# 삐삐 배포

애플리케이션 소스는 [beepy](https://github.com/hunsy9/beepy)에 있다. 차트는 이 저장소의 charts/beepy-* 에서만 수정한다.

| Application | namespace | 차트 | 사전 준비 |
|---|---|---|---|
| beepy-api | notify-staging | beepy-api | beepy-api-staging Secret의 publishable-key |
| notify-worker-staging | notify-staging | beepy-worker | notify-staging-worker |
| notify-worker | notify | beepy-worker | notify-worker-live |

각 sites/az/<Application>/values.yaml이 배포 버전을 결정한다. 새 태그의 amd64 이미지를 k8s-worker-01의 containerd k8s.io에 적재한 뒤 값을 변경한다. 기존 태그를 덮어쓰지 않는다. root-app이 Application을 동기화한다. selfHeal을 사용하며 자동 삭제는 끈다. 장애 시 기존 이미지를 유지하고 값 변경을 revert한다. 발송 중단은 해당 워커의 suspended를 true로 변경한다.

기존 워커 Helm 릴리스 이력은 보존한다. 같은 리소스를 Argo CD가 관리하므로 helm upgrade, rollback, uninstall은 사용하지 않는다. 배포 후 Deployment 이름, Pod UID, 준비 상태와 모니터링을 확인한다.

초대 웹은 charts/beepy-invite를 앱의 invite/deploy.sh가 임시 폴더에 복사한 뒤 public 파일을 넣어 패키징한다. 운영 설정은 Git에 저장하지 않는다. 이 웹은 아직 수동 Helm 배포다.

## 네임스페이스 이전 순서

1. 기존 notify, notify-staging 리소스는 유지한다. 새 beepy 및 beepy-staging 워커는 suspended 상태이고 새 API는 external을 끈다. 동기화 전 각 Secret의 type과 data만 대응하는 새 네임스페이스에 복사한다. 기존 Helm 릴리스 Secret은 복사하지 않는다.
2. 운영은 notify-worker-live → beepy-worker-live, notify-worker → beepy-worker로, 스테이징은 notify-staging-worker → beepy-staging-worker로 복사한다. beepy-api-staging 이름은 유지한다. 새 API의 /healthz와 인증 거부 응답을 확인한다. 초대 웹은 beepy에 external=false로 먼저 배포하고 /join/을 확인한다.
3. 스테이징부터 환경별로 기존 워커 suspended=true를 동기화하고 Pod 종료를 확인한다. 그 후 새 워커만 suspended=false로 전환한다. 준비 상태와 지연, 모니터링을 점검한다. 장애 시 새 워커부터 멈춘 뒤 기존 워커를 복구한다.
4. 새 API 및 초대 웹 경로를 활성화하고 준비된 백엔드가 연결됐는지 확인한 뒤 구 경로를 제거한다. 자동 prune이 꺼져 있으므로 이전 HTTPRoute 잔존 여부를 확인한다. 실제 공유 링크, 무인증 401, 두 계정 API 테스트를 다시 수행한다.
5. 이전 Application의 자동 복원을 먼저 중지한다. 모든 네임스페이스 리소스와 외부 참조를 조사하고 이관 대상 외 리소스 및 영구 볼륨이 없으며 복구 수단이 확보된 경우에만 구 리소스를 정리한다.
