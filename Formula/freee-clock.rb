class FreeeClock < Formula
  desc "Menu bar app that clocks you in and out on freee HR"
  homepage "https://github.com/k4i-n/freee-clock"
  url "https://github.com/k4i-n/freee-clock/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "1926867fe10a0f1aa2005fcaee2b6007517b3f136bc4c254f50b1a91665d2cd6"
  license "MIT"

  bottle do
    root_url "https://github.com/k4i-n/homebrew-tap/releases/download/freee-clock-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "526fe172754c5e68002414c2b6cb07bea54ffd96365c81f02cf47c7a4ae3cc4d"
  end

  depends_on macos: :monterey

  def install
    system "swiftc", "-O", "freee.swift", "-o", "freee"
    bin.install "freee"
  end

  def caveats
    <<~EOS
      Start the menu bar app and keep it running at login:
        brew services start freee-clock
      If you installed with install.sh before, run `install.sh uninstall` first.
    EOS
  end

  service do
    run [opt_bin/"freee", "bar"]
    keep_alive true
    process_type :interactive
    log_path var/"log/freee-clock.log"
    error_log_path var/"log/freee-clock.log"
  end

  test do
    system bin/"freee", "selftest"
  end
end
