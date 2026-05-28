# 咩咩兔 Flutter App - 快速启动指南

## 最简单的启动方式

1. **打开模拟器**（已启动雷电/木偶模拟器）

2. **双击运行** `启动项目.bat`

   路径：`d:\Project\miemietu\miemietu_flutter\启动项目.bat`

3. **等待依赖下载**（首次运行需要几分钟）

---

## 备用启动方式（手动）

如果上面的方法不行，请按以下步骤：

### 1. 打开命令提示符（CMD）
- 按 `Win + R`，输入 `cmd`，回车

### 2. 进入项目目录
```cmd
cd /d d:\Project\miemietu\miemietu_flutter
```

### 3. 配置 Flutter 路径
```cmd
set PATH=C:\Users\10292\Documents\flutter\flutter\bin;%PATH%
```

### 4. 验证 Flutter
```cmd
flutter --version
```

### 5. 查看设备
```cmd
flutter devices
```

### 6. 安装依赖
```cmd
flutter pub get
```

### 7. 运行应用
```cmd
flutter run
```

---

## 常见问题

- **Flutter 第一次运行很慢？** → 正常，需要下载 SDK，大约需 5-15 分钟
- **没检测到设备？** → 确保模拟器已完全启动（看到 Android 桌面）
- **依赖安装失败？** → 运行 `flutter clean` 然后重试
