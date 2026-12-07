class Docket < Formula
  desc "Local work record for an engineer's tickets, read and written by coding agents"
  homepage "https://github.com/k4i-n/docket"
  url "https://github.com/k4i-n/docket/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "95b6bcf3ede1709e10df1a8ce77d717adf76b906bcbab00a39583bb04bd70064"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/k4i-n/homebrew-tap/releases/download/docket-0.4.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "46f019dc1b017d9220f2472511e95ddacb448e120a9ab43658c549a6c0f341e1"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "5f1846328ea609a628363e2536b64381eb4ab82ea149c8b6e9fe1e84a160eaf4"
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
