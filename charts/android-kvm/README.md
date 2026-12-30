# Android QA

The plugin advertises one devic.es/kvm slot on k8s-worker-01. Only the plugin
mounts the kubelet device socket directory. Restrict Pod creation to trusted
operators on this cluster. The resource name is cluster-wide.

Keep smoke disabled between runs. To repeat the supervised test enable smoke
in sites/az/android-kvm/values.yaml via PR and sync android-kvm in Argo CD.
This is a PostSync hook. A hook-only change may require an explicit sync.
Wait for ANDROID_READY in the android-qa Job android-smoke log. The emulator
uses Android 14 x86_64 with KVM forced on, GPU off and Vulkan disabled.
SwiftShader crashed on this worker during boot. No external ADB service.
A NetworkPolicy requests isolation in both directions.

Use kubectl exec -i in the Job to stream in the isolated x86_64 layout QA
APK, verified Maestro CLI 2.14.0 and mobile/.maestro/mobile.yaml from Beepy.
Run Maestro inside the container against emulator-5554. Copy screenshots
and logs out before signalling success. Check the frames with Beepy's
mobile/qa/check.cjs. Use fixture data only. Do not inject staging secrets.

Only after the checks pass, run
`kubectl -n android-qa exec job/android-smoke -- touch /tmp/qa-passed`.
The hook fails after 16 minutes without confirmation following boot and
has an overall 30 minute deadline. Argo CD deletes successful Jobs.
Return smoke to false via PR to avoid rerunning on future syncs.
