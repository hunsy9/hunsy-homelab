# 삐삐 Android QA 러너

- GitHub 저장소 hunsy9/beepy의 Android KVM QA가 beepy-android를 요청한다. ARC 0.15.1 컨트롤러와 리스너는 beepy-arc에 있다. beepy-runners에는 작업 중에만 러너 파드 한 개가 생긴다.
- beepy-runners의 beepy-arc-github Secret은 Git 밖에서 관리한다. 최초 토큰 만료일은 2027-03-31이다. 만료 전에 이 저장소만 선택한 fine-grained PAT에 Administration 읽기·쓰기를 설정하고 github_token 키를 교체한다. 새 리스너와 수동 QA 성공을 확인한 뒤 기존 토큰을 폐기한다. 로그와 values에 토큰을 기록하지 않는다.
- 러너는 저장소 단위다. 저장소의 다른 워크플로도 이 라벨을 사용할 수 있으므로 외부 PR 코드를 실행하지 않는다. 저장소 공개 전 러너 연결을 재검토한다. 러너에는 클러스터 토큰과 호스트 경로를 제공하지 않는다. android-kvm 차트의 NetworkPolicy는 러너의 외부 HTTPS와 클러스터 DNS를 허용한다.
- 공식 runner 컨테이너와 Android 14 사이드카가 파드의 localhost와 임시 SDK 볼륨을 공유한다. 에뮬레이터가 KVM 1개를 할당받으므로 같은 노드의 수동 smoke Job과 동시에 실행하지 않는다. SDK와 산출물은 파드 종료 시 지워진다.
- 대기열이 멈추면 Argo CD의 arc-controller, android-kvm, beepy-android 상태, 리스너 로그, beepy-runners 이벤트와 노드의 devic.es/kvm 가용량 순서로 확인한다. 테스트 실패 시 Actions 아티팩트와 작업별 로그를 확인한다.
- 중단 시 새 실행을 취소하고 minRunners와 maxRunners를 모두 0으로 설정한 PR을 병합한다. 재개 시 maxRunners를 1로 돌린다.
- 러너와 에뮬레이터는 각각 CPU 1개를 요청하고 2개로 제한한다. 한 파드의 CPU 요청은 총 2개, 한도는 총 4개다.
