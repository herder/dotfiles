# macOS: YubiKey smart card login

**Why:** after a reboot FileVault asks only for the account password, which is easy to
remember rather than hard to guess. macOS has no password-plus-key mode; smart-card-only
login replaces the password with a YubiKey PIV identity and its PIN, FileVault included on
Apple silicon (macOS 11+). Apple: https://support.apple.com/guide/deployment/depfce8de48b/web

chezmoi (`yubikey = true`) installs `ykman` and turns enforcement on once **two** keys are
paired (`.chezmoiscripts/run_after_70-darwin-smartcard.sh.tmpl`). The pairing below is by hand.

**Not verified yet:** whether Touch ID still unlocks and runs sudo while enforced; whether
the FileVault prompt refuses the password; the output format of `sc_auth list` (the script
counts its lines as paired keys). Check them in step 4 before relying on it.

## 1. Each key: PIV PIN, PUK, management key

Defaults are PIN `123456`, PUK `12345678`. The PIV PIN is separate from the FIDO2 PIN.

```sh
ykman piv access change-pin
ykman piv access change-puk
ykman piv access change-management-key --generate --protect   # stored on the key, PIN-guarded
```

## 2. Each key: authentication (9a) and encryption (9d) identities

macOS pairing needs both. RSA 2048 for the widest CryptoTokenKit support.

```sh
for slot in 9a 9d; do
  ykman piv keys generate --algorithm RSA2048 "$slot" "/tmp/$slot.pub"
  ykman piv certificates generate --subject "CN=$USER $slot" --valid-days 3650 "$slot" "/tmp/$slot.pub"
done
rm /tmp/9a.pub /tmp/9d.pub
```

## 3. Each key: pair it with the account

Insert it; macOS offers to pair (asks for the account password, then the PIV PIN). Or:

```sh
sc_auth identities                      # unpaired identities and their hashes
sudo sc_auth pair -u "$USER" -h <hash>  # the 9a identity's hash
sc_auth list -u "$USER"                 # paired keys
```

## 4. Test before the next `chezmoi apply` turns enforcement on

- Lock the screen and log in with each key and its PIN.
- Reboot and unlock FileVault with a key.
- Then `chezmoi apply`, reboot, and confirm the password alone is refused at FileVault and
  at the login window. Note whether Touch ID and sudo still work; update this file.

## Lost every key

Boot recoveryOS and run `security filevault skip-sc-enforcement <data volume UUID> <operation>`
(admin password needed). It skips enforcement for one login only: pair a new key, or set
`yubikey = false` in `~/.config/chezmoi/chezmoi.toml` and `chezmoi apply`.
