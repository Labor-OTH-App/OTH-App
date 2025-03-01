This repository contains the code for the frontend of the OTH App.

For further and more detailed documentation please see [developers/frontend doc](https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app-docu/-/tree/main/developers).

# Table of contents

1. [General Project Setup](#general-project-setup)
2. [Setup With VSCode](#setup-with-vscode)
3. [Setup with AndroidStudio](#setup-with-androidstudio)
4. [Setup with AndroidStudio and GitLab Integration](#android-studio-with-gitlab-integration)

## General Project Setup

1. Clone the repository:
    * open a terminal in the directory you want to clone to
    * enter `git clone` <https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app.git>"
2. [Download and install Flutter](https://flutter.dev/docs/get-started/install) // current used version: 3.7.0
3. Download [Java Jdk Version 17](https://www.oracle.com/java/technologies/javase/jdk17-archive-downloads.html)
4. Set the environment variable "JAVA_HOME" with the Value of the Path, which directs it to the Installation Location of **JAVA Jdk 17**
5. Restart your PC in order to ensure that the new/updated environment variable is active.
6. Choose between [setup-with-VSCode](#setup-with-vscode) and [setup-with-androidStudio](#setup-with-androidstudio)
7. Read some documentation on [Flutter: frontend doc](https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app-docu/-/blob/main/developers/frontend/getting-started.md)

## Setup with VSCode

1. Install VS Code
2. Install the Flutter plugin -> this also installs the required Dart plugin 
3. Validate your setup with the Flutter Doctor
4. Open the `oth-app` in VSCode
5. Run `pub get`: Click `Get Packages` located on right side at the top of `pubspec.yaml` or run the command `flutter pub get` in the terminal
6. Selecting a target device: When a Flutter project is open in VS Code, you should see a set of Flutter specific entries in the status bar, including a Flutter SDK version and a device name (or the message No Devices)
7. Run `main.dart`: Wait for the app to launch, the progress is printed in the Debug Console view.
   After the app build completes, you’ll see the starter app on your selected device.

## Setup with AndroidStudio

1. Install Android Studio (https://developer.android.com/studio)
2. Install the Flutter and Dart plugins by following upcoming instruction depending on the operating system: https://docs.flutter.dev/get-started/editor?tab=androidstudio
3. Install the **Flutter SDK Version 3.7.0** [Link](https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.7.0-stable.zip) To get the Flutter SDK and instructions for different operating system look here: https://docs.flutter.dev/get-started/install/windows
4. (Optional) and change the path from the User Variables. Run "flutter doctor" in the terminal to confirm that Flutter has located your installation of Android Studio.
5. Start Android Studio
6. Open the folder 'oth-app' in Android Studio
7. In Android Studio select the SDK Version 15 under File > Project Structure > Project Settings > Project
8. Open `pubspec.yaml` and click `Pub get` at the top right to install packages and dependencies.
9. Start an Emulator from the Device Manager (should be located in the top toolbar)
    * Android should be available already
    * For iOS, you need to install Xcode on your PC first (macOS only)

10. Run `main.dart`
    --> If the emulator in the project folder does not work, create a new emulator following this instruction: https://docs.flutter.dev/get-started/install/macos#set-up-the-android-emulator
    --> If the project still does not run with the emulator, try the following test project to see if the emulator works https://docs.flutter.dev/get-started/test-drive?tab=androidstudio. Afterward try to run the 'oth-app' project again.
    First Run can take a long time (~12 min)

### Android Studio with GitLab Integration

Android Studio has an integrated Git client where you can use Git without the need to open a console and type in commands manually. However, Android Studio only has native support for GitHub, where it uses an external Plugin. As we are not using GitHub but **GitLab** for hosting our code repository, we need to use a workaround for connecting Android Studio with GitLab.

#### 1. Creating a GitLab Token

While you can use your username + password to work with the repository, it is highly encouraged to set up a Personal Access Token for your GitLab profile. The token will act as a safer alternative for using a password. You can restrict permissions for the Token, and it will expire at some point in time.

> Go to your GitLab User Settings and select "Access Tokens" in the sidebar

> Set a name for your token and an expiration date (e.g. end of the semester). Select your preferred scopes (probably all) and click "Create personal access token". You can now copy the generated token and save it to a secure file (e.g. a password manager)

![01_gitlab_token](https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app-docu/-/blob/main/developers/artifacts/frontend-images/01_gitlab_token.png)

#### 2. Saving your GitLab Token in Git Credential Storage

When Git now prompts you to enter a password, you can use the token instead. However, you have to enter the token every time you type in a command (fetch, commit, push, ... ).

To automatically use your token, you can use the [Git Credential Storage](https://git-scm.com/book/en/v2/Git-Tools-Credential-Storage).

Open your cloned project directory in a terminal and type in the following command:
> git config credential.helper store

After that fetch the repository again and enter your username and your token:
> git fetch -a

Your credentials will now be stored in plain text in a .git-credentials file in your home directory. If someone unauthorized get access to your token, you can simply delete it in GitLab and create a new one.

#### 3. Configuring Android Studio

To make use of the Credential Storage in Android Studio you need to select an option in the settings of Android Studio

> In Android Studio select File > Settings > Version Control > Git > Use credential helper ✔️ > OK


![02_android_studio_setting](https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app-docu/-/tree/main/developers/artifacts/frontend-images/02_android_studio_setting.png)

#### 4. Using the Git Client in Android Studio

To use Git in Android Studio you can select the Git tab in the top bar. In the bottom bar you can find the current history and branches. On the left bar you can find the commit tab to commit and push your changes.

![03_android_studio_git](https://gitlab.oth-regensburg.de/IM/labor_oth-app/oth-app-docu/-/tree/main/developers/artifacts/frontend-images/03_android_studio_git.png)
