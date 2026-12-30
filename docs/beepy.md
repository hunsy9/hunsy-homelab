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
