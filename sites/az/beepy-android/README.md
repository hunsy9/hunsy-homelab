# 삐삐 Android QA 러너

- GitHub 저장소 hunsy9/beepy의 Android KVM QA가 beepy-android를 요청한다. ARC 0.15.1 컨트롤러와 리스너는 beepy-arc에 있다. beepy-runners에는 작업 중에만 러너 파드 한 개가 생긴다.
- beepy-runners의 beepy-arc-github Secret은 Git 밖에서 관리한다. 최초 토큰 만료일은 2027-03-31이다. 만료 전에 이 저장소만 선택한 fine-grained PAT에 Administration 읽기·쓰기를 설정하고 github_token 키를 교체한다. 새 리스너와 수동 QA 성공을 확인한 뒤 기존 토큰을 폐기한다. 로그와 values에 토큰을 기록하지 않는다.
- 러너는 저장소 단위다. 저장소의 다른 워크플로도 이 라벨을 사용할 수 있으므로 외부 PR 코드를 실행하지 않는다. 저장소 공개 전 러너 연결을 재검토한다. 러너에는 클러스터 토큰과 호스트 경로를 제공하지 않는다. android-kvm 차트의 NetworkPolicy는 러너의 외부 HTTPS와 클러스터 DNS를 허용한다.
- 삐삐 전용 러너와 Android 14 사이드카가 localhost를 공유한다. 도구는 러너 이미지에 포함되며 에뮬레이터가 ADB 서버를 시작한 후 러너가 실행된다. 에뮬레이터가 KVM 1개를 할당받으므로 같은 노드의 수동 smoke Job과 동시에 실행하지 않는다. 작업 디렉터리와 빌드 산출물은 파드 종료 시 지워진다.
- 대기열이 멈추면 Argo CD의 arc-controller, android-kvm, beepy-android 상태, 리스너 로그, beepy-runners 이벤트와 노드의 devic.es/kvm 가용량 순서로 확인한다. 테스트 실패 시 Actions 아티팩트와 작업별 로그를 확인한다.
- 중단 시 새 실행을 취소하고 minRunners와 maxRunners를 모두 0으로 설정한 PR을 병합한다. 재개 시 maxRunners를 1로 돌린다.
- 러너와 에뮬레이터는 각각 CPU 1개를 요청하고 2개로 제한한다. 한 파드의 CPU 요청은 총 2개, 한도는 총 4개다.

## 이미지와 캐시

- beepy 저장소의 Publish Beepy images를 main에서 android-runner로 실행하고 GHCR 다이제스트를 이 디렉터리의 values.yaml에 반영한다. beepy-ghcr-read는 이미지 다운로드에만 사용한다.
- android-kvm 차트의 android-qa-dependencies PVC는 local-path 16Gi 요청이며 단일 워커에 묶인다. 요청량은 디스크 사용의 하드 한도가 아니다. 파드를 삭제해도 유지되고 워커를 교체하면 재생성이 필요할 수 있다.
- 러너만 PVC에 접근한다. npm 콘텐츠 캐시, Gradle 배포본, 의존성과 빌드 캐시를 재사용한다. 소스 체크아웃, GitHub 인증, Gradle 설정 및 도구 경로를 통째로 공유하지 않는다. 빌드 캐시에는 중간 컴파일 결과가 포함될 수 있어 신뢰하는 삐삐 워크플로 전용으로 유지한다.
- 손상 시 mobile/qa/linux.sh의 캐시 버전을 올려 새 경로로 전환한다. 미사용 버전 삭제 전 러너가 모두 종료됐는지 확인한다.
