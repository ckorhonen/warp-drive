# Working on Warp Drive

- Run `./build.sh` on macOS. It builds the universal saver and the local test tools.
- For changes to the view or renderer, run `./build/HostCheck "$PWD/Output/Warp Drive.saver"` on a Mac with Metal. Use `--visible` only on an awake, unlocked display. Report which checks actually ran.
- Keep the animation time-based. Check motion, horizon continuity and portrait and landscape framing when changing the shader.
- Keep generated binaries, credentials, original footage and notarization logs out of Git. Publish signed downloads separately through GitHub Releases.
