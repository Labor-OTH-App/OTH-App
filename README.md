# OTH APP

This project is built with [Expo](https://expo.dev).

### Prerequisites
[Chocolatey](https://chocolatey.org/) is a package manager for Windows that simplifies software installation and management through the command line. For more information, visit the [official installation page](https://chocolatey.org/install).

Run ```Get-ExecutionPolicy```. If it returns Restricted, then run ```Set-ExecutionPolicy AllSigned``` or ```Set-ExecutionPolicy Bypass -Scope Process```.

Now run the following command to install Chocolatey:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

Install Node.js and OpenJDK 17 using Chocolatey:

```powershell
choco install -y nodejs-lts microsoft-openjdk17
```

### Quick Start

1. **Install dependencies**:

    ```powershell
    cd frontend
    npm install
    ```

2. **Start the app**:

    ```powershell
    npx expo start -c
    ```

3. **Run on device**:
    * Download **Expo Go** on your phone:
        * [Android Play Store](https://play.google.com/store/apps/details?id=host.exp.exponent&referrer=docs)
        * [iOS App Store](https://apps.apple.com/us/app/expo-go/id982107779)
    * Scan the QR code shown in the terminal.
    * [More instructions on running on a physical device or emulator](https://docs.expo.dev/get-started/set-up-your-environment/)
