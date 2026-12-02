class Docket < Formula
  desc "Local work record for an engineer's tickets, read and written by coding agents"
  homepage "https://github.com/k4i-n/docket"
  url "https://github.com/k4i-n/docket/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "e5acbedfd96fc16ace9bea846341bff7b8e9c96c81a8e7105418e1317fd59d55"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/k4i-n/homebrew-tap/releases/download/docket-0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "8971bc6946518680d9c4db146c0d27dd39f90ad60105770d93ec400195519dd6"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "fa20a4da1b15c3731c7d2362927c31af38924986642ab3598852489d210dce40"
  end

  depends_on "node"

  def install
    libexec.install "src", "package.json"
    pkgshare.install "examples"
    (bin/"docket").write <<~SH
      #!/bin/sh
      exec "#{formula_opt_bin("node")}/node" "#{opt_libexec}/src/cli.ts" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start docket serve with brew services, not `docket service install`:
        brew services start docket
      The database is ~/.docket/docket.db. Script source examples are in:
        #{opt_pkgshare}/examples
    EOS
  end

  service do
    run [opt_bin/"docket", "serve"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/docket.log"
    error_log_path var/"log/docket.log"
  end

  test do
    ENV["DOCKET_DB"] = testpath/"docket.db"
    port = free_port
    ENV["DOCKET_URL"] = "http://127.0.0.1:#{port}"
    server = spawn bin/"docket", "serve", "--port", port.to_s
    begin
      30.times do
        break if quiet_system "curl", "-sf", "-o", File::NULL, "#{ENV["DOCKET_URL"]}/"

        sleep 0.5
      end
      system bin/"docket", "ticket-new", "BREW-1", "brew test"
      assert_match "BREW-1", shell_output("#{bin}/docket plate --all")
    ensure
      Process.kill("TERM", server)
      Process.wait(server)
    end
  end
end
