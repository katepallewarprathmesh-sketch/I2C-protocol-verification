# GitHub Authentication Setup

## Current Status
The I2C protocol verification code is ready to push to your GitHub repository. All files have been committed locally but need authentication to push.

## Solution: Use GitHub Personal Access Token

### Step 1: Create a Personal Access Token on GitHub
1. Go to GitHub Settings: https://github.com/settings/tokens
2. Click "Generate new token" → "Generate new token (classic)"
3. Give it a name, e.g., "I2C-Verification-Push"
4. Select scopes:
   - ☑ `repo` (Full control of private repositories)
5. Click "Generate token"
6. **Copy the token** (you won't see it again!)

### Step 2: Push Using Token
Run this command in PowerShell:
```powershell
cd c:\Users\Prathmesh\I2C-protocol-verification
git push origin main
```

When prompted for username and password:
- **Username**: `katepallewarprathmesh-sketch`
- **Password**: Paste the Personal Access Token you generated

### Step 3: Store Credentials (Optional but Recommended)
To avoid entering credentials each time, use Git Credential Manager:

```powershell
# Configure git to store credentials
git config --global credential.helper wincred

# Next time you push, it will save the credentials
git push origin main
```

## Alternative: Using Credential Manager in PowerShell

```powershell
# This will prompt you for credentials and store them
git config --global credential.helper store
git push origin main

# Credentials will be saved in: $env:USERPROFILE\.git-credentials
```

## Verify Push Success

After pushing, verify the files are on GitHub:
```bash
# Check log
git log --oneline -5

# Verify remote
git remote -v

# See branch status
git status
```

## Troubleshooting

### Error: "The requested URL returned error: 403"
- Use a valid Personal Access Token (not your GitHub password)
- Ensure token has `repo` scope
- Token must not be expired

### Error: "Permission denied"
- Check that you're pushing to the correct repository
- Verify you have write access to the repository
- Try generating a new token

## Once Push is Complete

Your I2C verification environment will be available at:
https://github.com/katepallewarprathmesh-sketch/I2C-protocol-verification

Files pushed (11 files):
- 5 SystemVerilog verification files (tb/*.sv)
- 2 Documentation files (GETTING_STARTED.md, IMPLEMENTATION.md)
- 2 Run scripts (run.sh, run.bat)
- Build automation (Makefile)
- README and git config (.gitignore)

---

**Note**: After the push succeeds, you can verify the code on GitHub by visiting the repository URL.
