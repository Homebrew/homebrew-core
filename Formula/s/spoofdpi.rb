class Spoofdpi < Formula
  desc "Simple and fast anti-censorship tool written in Go"
  homepage "https://spoofdpi.dev"
  url "https://github.com/xvzc/SpoofDPI/releases/download/v1.8.2/spoofdpi-1.8.2.tar.gz"
  sha256 "a548fcd6c803f1ad42fd6573502e68c8d66519612aa7a860f7d162ccb85f605f"
  license "Apache-2.0"
  head "https://github.com/xvzc/SpoofDPI.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "996954ef5e89b35949d8f63749785d0dcd086d0d1adc705bd288f4a989c65181"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2715071d0bd0d75bd11045653e700653fca3580e96c2d2c9e53755da98b82a15"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "774d52c683316acf338d4b9a1cf586236c2b27efd04b23c57a6b7c543d32b43c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5f3bd46f7061c30c415ab77bdeb2abb568eb5e03df5345af7ab4770b936a3abf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1e442c8471b65eee758db345738396233c2dc70636b4a2b505c54384bd50e60"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b2606c6508a7ae365d4862539179c04f5a90f7574fd796ac3d112c61c013823d"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Disable CGO for Linux builds
    ENV["CGO_ENABLED"] = OS.linux? ? "0" : "1"

    # Prepare linker flags to inject version information
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{File.read("COMMIT")}
      -X main.build=homebrew
    ]

    # Build directly from source
    system "go", "build", *std_go_args(ldflags:), "./cmd/spoofdpi"
  end

  service do
    run opt_bin/"spoofdpi"
    keep_alive successful_exit: false
    log_path var/"log/spoofdpi/output.log"
    error_log_path var/"log/spoofdpi/error.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/spoofdpi -v")

    port = free_port
    pid = if OS.mac?
      spawn bin/"spoofdpi", "--listen-addr", "127.0.0.1:#{port}"
    else
      require "pty"
      PTY.spawn(bin/"spoofdpi", "--listen-addr", "127.0.0.1:#{port}").last
    end

    begin
      sleep 3
      # "nothing" is an invalid option, but curl will process it
      # only after it succeeds at establishing a connection,
      # then it will close it, due to the option, and return exit code 49.
      shell_output("curl -s --connect-timeout 1 --telnet-option nothing 'telnet://127.0.0.1:#{port}'", 49)
    ensure
      Process.kill("SIGTERM", pid)
    end
  end
end
