#!/bin/bash
# 自动构建 APK 脚本
# 读取 pubspec.yaml 版本 -> 递增 patch 版本 -> 更新 pubspec.yaml -> 打包 APK -> 生成版本元数据
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PUBSPEC="$SCRIPT_DIR/pubspec.yaml"

# ─── 读取当前版本 ───
CURRENT=$(grep "^version:" "$PUBSPEC" | sed 's/version: *//' | tr -d ' ')
VERSION_NAME="${CURRENT%%+*}"
VERSION_CODE="${CURRENT##*+}"

echo "当前版本: v${VERSION_NAME} (${VERSION_CODE})"

# ─── 递增 patch 版本 ───
IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NAME"
PATCH=$((PATCH + 1))
NEW_VERSION_NAME="${MAJOR}.${MINOR}.${PATCH}"
NEW_VERSION_CODE=$((VERSION_CODE + 1))
NEW_VERSION="${NEW_VERSION_NAME}+${NEW_VERSION_CODE}"

echo "新版本:   v${NEW_VERSION_NAME} (${NEW_VERSION_CODE})"

# ─── 更新 pubspec.yaml ───
if [[ "$OSTYPE" == "darwin"* ]]; then
  sed -i '' "s/^version: .*/version: ${NEW_VERSION}/" "$PUBSPEC"
else
  sed -i "s/^version: .*/version: ${NEW_VERSION}/" "$PUBSPEC"
fi
echo "已更新 pubspec.yaml"

# ─── 构建 APK ───
echo ""
echo "开始构建 APK..."
cd "$SCRIPT_DIR"
flutter pub get
flutter build apk --release

# ─── 生成版本元数据 ───
APK_PATH="$SCRIPT_DIR/build/app/outputs/flutter-apk/app-release.apk"
APK_SIZE=0
if [ -f "$APK_PATH" ]; then
  APK_SIZE=$(stat -f%z "$APK_PATH" 2>/dev/null || stat -c%s "$APK_PATH" 2>/dev/null || echo 0)
fi

cat > "$SCRIPT_DIR/build/version.json" <<EOF
{
  "version_name": "${NEW_VERSION_NAME}",
  "version_code": ${NEW_VERSION_CODE},
  "apk_path": "${APK_PATH}",
  "apk_size": ${APK_SIZE},
  "build_time": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF

echo ""
echo "=============================="
echo "  构建完成!"
echo "  版本: v${NEW_VERSION_NAME} (${NEW_VERSION_CODE})"
echo "  APK:  ${APK_PATH}"
echo "=============================="
echo ""
echo "下一步: 管理后台 -> 软件更新 -> 上传 APK (版本号已自动填入)"
