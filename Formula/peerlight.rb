class Peerlight < Formula
  desc "Menu bar app to run multiple WireGuard tunnels"
  homepage "https://github.com/b-mx/peerlight"
  url "https://github.com/b-mx/peerlight/releases/download/v1.4.0/peerlight-1.4.0.tar.gz"
  sha256 "b5d4a211a3253bd3e9c2a63da5b1c7d1bb3edfcb39b83f6482950e2bdc52970b"
  license "Apache-2.0"

  depends_on "just" => :build
  depends_on :macos
  depends_on "wireguard-tools"

  def install
    system "just", "build"
    prefix.install "build/Peerlight.app"
    libexec.install "scripts/uninstall.sh"

    # The app needs to be in Applications to open at login, and Homebrew can't install it there
    (bin/"peerlight").write <<~SH
      #!/bin/bash
      set -euo pipefail
      if [ "${1:-}" = "uninstall" ]; then exec "#{opt_libexec}/uninstall.sh"; fi
      source="#{opt_prefix}/Peerlight.app"
      target="/Applications/Peerlight.app"
      if ! diff -rq "$source" "$target" >/dev/null 2>&1; then
        osascript -e 'quit app "Peerlight"' || true
        rm -rf "$target"
        ditto "$source" "$target"
      fi
      open "$target"
    SH
  end

  def caveats
    <<~EOS
      To add Peerlight to Applications and open it, also after an upgrade:
        peerlight

      Before uninstalling, remove the app and its helper (tunnels are kept):
        peerlight uninstall
    EOS
  end

  test do
    system "codesign", "--verify", "--deep", "--strict", prefix/"Peerlight.app"
    assert_match version.to_s, shell_output("plutil -p #{prefix}/Peerlight.app/Contents/Info.plist")
  end
end
