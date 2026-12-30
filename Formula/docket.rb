class Docket < Formula
  desc "Local work record for an engineer's tickets, read and written by coding agents"
  homepage "https://github.com/k4i-n/docket"
  url "https://github.com/k4i-n/docket/archive/refs/tags/v0.7.0.tar.gz"
  sha256 "de532a3e500439bc52a095b2e45c87bf5b2494496b6d8dab8228199e03adb169"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/k4i-n/homebrew-tap/releases/download/docket-0.7.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "239fbe9a8d864cc9ff5bbc2b097621654243d7be02ad12199398164c4b5462aa"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "959253e87571f01a9fdc8b09bda06d10316592cc81f81817441758a9924b3111"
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
