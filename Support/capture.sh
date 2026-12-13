#!/bin/bash
set -euo pipefail
family=${1:?iPhone or iPad}
app="$PWD/.derived/Build/Products/Debug-iphonesimulator/MargyT.app"
resources=$(find "$app" -type d -name "*MargyUI*.bundle" -print -quit)
test -n "$resources"
for media in nunito.ttf coin.png Gubby.mp4 GubbyPortrait.jpg Maskx.jpg narezany.jpg dingus21.png owner.png present.png nick_lilita.ttf nav_music_on.png feed_like.png feed_like_active.png feed_repost.png feed_save.png feed_save_active.png; do
  test -s "$resources/$media"
done
device=$(xcrun simctl list -j | python3 -c '
import sys,json,subprocess
family=sys.argv[1]
wanted = ["iPhone 14 Pro","iPhone 16 Pro","iPhone 17 Pro"] if family=="iPhone" else ["iPad Air 11-inch (M3)","iPad Air 11-inch (M2)"]
catalog=json.load(sys.stdin)
devices=catalog["devices"]
runtimes=[r for r in catalog["runtimes"] if r.get("isAvailable") and ".iOS-" in r["identifier"] and int(r["version"].split(".")[0])>=26]
runtime=max(runtimes,key=lambda r:tuple(map(int,r["version"].split("."))))
rid=runtime["identifier"]
for device in devices.get(rid,[]):
    if device["name"]==wanted[0] and device.get("isAvailable",True):
        print(device["name"],rid,file=sys.stderr)
        print(device["udid"])
        sys.exit(0)
for t in catalog["devicetypes"]:
    if t["name"]==wanted[0]:
        result=subprocess.run(["xcrun","simctl","create",wanted[0],t["identifier"],rid],stdout=subprocess.PIPE,text=True)
        if result.returncode==0:
            print(wanted[0],rid,file=sys.stderr)
            print(result.stdout.strip())
            sys.exit(0)
available=[d for os,items in devices.items() if ".iOS-" in os and int(os.split(".iOS-")[1].split("-")[0])>=26 for d in items if d.get("isAvailable",True) and d["name"].startswith(family)]
selected=min(available,key=lambda d:wanted.index(d["name"]) if d["name"] in wanted else 100)
print(selected["name"],file=sys.stderr)
print(selected["udid"])' "$family")
echo "Booting $family $device"
xcrun simctl bootstatus "$device" -b
echo "Installing preview"
for i in {1..12}; do
  if xcrun simctl install "$device" "$app"; then break; fi
  sleep 3
done
scene_capture() {
  local scene="$1" suffix="$2"
  shift 2
  xcrun simctl launch --terminate-running-process "$device" local.margyt.preview -AppleLanguages '(ru)' -AppleLocale ru_RU "--preview-$scene" "$@"
  sleep 7
  xcrun simctl io "$device" screenshot "captures/$family-$suffix.png"
}
if [[ $family == iPhone && $# == 1 ]]; then
  xcrun simctl status_bar "$device" override --time 9:41 || true
  scene_capture Feed FeedMintGlass --custom
  scene_capture Feed Comments --custom --comments
  scene_capture Feed CommentsLarge --large-type --comments
  scene_capture Feed FeedVice --vice
  scene_capture Feed FeedLarge --custom --large-type
  scene_capture Video FeedVideo
  scene_capture FeedSettings FeedSettings
  scene_capture Home Home
  scene_capture Appearance Appearance
  scene_capture Appearance AppearanceLight --light
  scene_capture Appearance AppearanceBlack --black
  scene_capture Appearance AppearanceVice --vice
  scene_capture Options AppearanceOptions --vice
  scene_capture Colours Colours --custom
  scene_capture Icons Icons
  scene_capture Home HomeBlack --black
  scene_capture Home HomeVice --vice
  xcodebuild -project Host/MargyT.xcodeproj -scheme MargyT -configuration Debug \
    -destination "id=$device" -derivedDataPath .derived -parallel-testing-enabled NO test
  xcrun simctl status_bar "$device" clear || true
  exit 0
fi
echo "Launching preview"
xcrun simctl launch "$device" local.margyt.preview -AppleLanguages '(ru)' -AppleLocale ru_RU "${@:2}"
sleep 10
xcrun simctl io "$device" screenshot "captures/$family.png"
echo "Saved $family"
if [[ $# == 1 ]]; then
  scene_capture FeedSettings FeedSettings
  scene_capture Appearance Appearance
  scene_capture HomeMint HomeMint
  scene_capture Video Feed
  scene_capture FeedMint FeedMint
fi
