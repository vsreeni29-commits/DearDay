# Releasing Dear Day

Nothing is released without the owner's yes. Until then every push only builds "Dear Day Test" and checks everything.

## Once: the key

Android accepts an update only when it is signed with the same key as the app that is installed. So there is one key for all versions of Dear Day, and it has to be kept.

`tool/make_key.sh <folder outside the repository>` makes it. It gives:

| File | What it is | Where it goes |
|---|---|---|
| `dear-day-key.p12` | The key itself | Into the owner's own safe place, as a copy |
| `dear-day-key.txt` | The same key as text | Into GitHub, as the secret `DEAR_DAY_KEY_FILE` |
| `password.txt` | Its password | Into GitHub, as the secret `DEAR_DAY_KEY_PASSWORD`, and into the safe place |
| `fingerprint.txt` | Its fingerprint, which is no secret | Into `android/key-fingerprint.txt` in the repository |

**Storing the two secrets, in a browser:**

1. Open the repository on GitHub and choose **Settings** at the top.
2. On the left choose **Secrets and variables**, then **Actions**.
3. Press **New repository secret**. Name: `DEAR_DAY_KEY_FILE`. Secret: everything that is in `dear-day-key.txt`, which is one very long line. Press **Add secret**.
4. Press **New repository secret** again. Name: `DEAR_DAY_KEY_PASSWORD`. Secret: the password. Press **Add secret**.
5. Keep `dear-day-key.p12` and the password somewhere safe that is not this computer alone, for example in a password manager.

GitHub never shows a stored secret again, not even to the owner. If the key or its password is lost, a new version cannot update the old one: the entries have to be saved as a backup, the app removed, the new one installed and the backup brought back.

Never put the key, its text or the password into the repository, an issue, a commit message or a picture. Only the run of a version tag reads them.

## Every time

1. Raise the version in two places: `version` in `pubspec.yaml` (`1.0.1+2`, where the number behind the plus goes up by one every time) and `appVersion` in `lib/app/settings_page.dart`. Write `docs/releases/1.0.1.md`. A test fails while these do not agree.
2. Push, and wait until everything has passed.
3. Ask the owner. Only with a clear yes, make the tag `v1.0.1` on that commit.
4. The tag starts all checks once more, this time with the owner's key. The emulator uses the very file that will be offered. Only when every check has passed, the last job puts the files on the releases page. If one fails, nothing is released.

The page then offers `Dear-Day-1.0.1.apk`, `Dear-Day-1.0.1-Windows.zip` and `SHA256SUMS.txt`.

## Installing on the tablet

1. In "Dear Day Test", open Settings and press **Save a backup**.
2. Download the APK in the tablet's browser and open it. Android asks once whether the browser may install apps.
3. Open "Dear Day", then Settings, **Bring back a backup**, and choose the file.
4. Look whether everything is there. Then remove "Dear Day Test", so reminders do not come twice.

Later versions are installed over the old one. The entries stay.

## Worth knowing

- **Google's developer verification.** Google wants the makers of all Android apps to register with their name. It began on 30 September 2026 in Brazil, Indonesia, Singapore and Thailand, and is announced for all other countries during 2027, without a date for India when this was checked on 2 January 2027. As announced, apps that are not registered can then still be installed through an additional, slower way in Android or with a cable, and Google offers a kind of account for hobby apps that only a few devices use. Whether an update counts as a new installation was not found out. Look at <https://developer.android.com/developer-verification/guides> before a later release. Registering is the owner's decision, because Google asks for personal details.
- **Windows** warns on the first start, because a certificate for Windows costs money every year. "More info" and "Run anyway" open the app.
