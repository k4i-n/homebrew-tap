class Docket < Formula
  desc "Local work record for an engineer's tickets, read and written by coding agents"
  homepage "https://github.com/k4i-n/docket"
  url "https://github.com/k4i-n/docket/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "c1409183c7fd9e7c8061f54ab06153b80e12aef2b3f0b9f7ffb87f654c268f34"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/k4i-n/homebrew-tap/releases/download/docket-0.5.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "5d7753eeb59e6fb6a3c95189afb8bb813b23610f4f8326658766f8f995fdbcbc"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "bb7835f74a86bff3c19f037d3a53a697599083612cfc5e9f174b22331f80279b"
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
      Start docket with brew services, not `docket service add`:
        brew services start docket
      The database is ~/.docket/docket.db. Script source examples are in:
        #{opt_pkgshare}/examples
    EOS
  end

  service do
    run [opt_bin/"docket", "service", "run"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/docket.log"
    error_log_path var/"log/docket.log"
  end

  test do
    ENV["DOCKET_DB"] = testpath/"docket.db"
    port = free_port
    ENV["DOCKET_URL"] = "http://127.0.0.1:#{port}"
    server = spawn bin/"docket", "service", "run", "--port", port.to_s
    begin
      30.times do
        break if quiet_system "curl", "-sf", "-o", File::NULL, "#{ENV["DOCKET_URL"]}/"

        sleep 0.5
      end
      system bin/"docket", "ticket", "add", "id", "BREW-1", "title", "brew test"
      assert_match "BREW-1", shell_output("#{bin}/docket item list --all")
    ensure
      Process.kill("TERM", server)
      Process.wait(server)
    end
  end
end
