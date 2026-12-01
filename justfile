[windows]
set shell := ["powershell.exe", "-NoLogo", "-Command"]

# Build the Flatcar subnet router Ignition config, optionally saving a new auth key first
[windows]
ign authkey="":
    if ('{{authkey}}') { Set-Content -NoNewline -Path authkey -Value '{{authkey}}' }
    butane --strict -o flatcar-base.ign flatcar.bu
    butane --strict --files-dir . -o flatcar.ign local.bu

# Build the Flatcar subnet router Ignition config, optionally saving a new auth key first
[unix]
ign authkey="":
    if [ -n '{{authkey}}' ]; then printf '%s' '{{authkey}}' > authkey; fi
    butane --strict -o flatcar-base.ign flatcar.bu
    butane --strict --files-dir . -o flatcar.ign local.bu

# Format and validate the Terraform module
check:
    terraform fmt -recursive -check
    terraform init -backend=false
    terraform validate
