class Spoofdpi < Formula
  desc "Simple and fast anti-censorship tool written in Go"
  homepage "https://spoofdpi.dev"
  url "https://github.com/xvzc/SpoofDPI/releases/download/v1.8.1/spoofdpi-1.8.1.tar.gz"
  sha256 "99986c7284c53867cd19912eb4b8c0cf657fcd80070e183337b0b9d60b27319f"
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
    manifest_sha256 "172d06db19561afc3b1de8b63790bd68f11ace58e5b0177574952eec3e4f8195"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84259c97652799a8b378f75f018183935a109cc3f501d61de29ef21962b49aa9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05b407dc9a5903b6f0cc0e4f587611d5a2345cb77eacea618381b39d200cee41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0e08476b446b46b677ec19aa4033d191b411ad47e270ff674b1007b72396f8c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c2a5035efd6db1dab7c5c2a4e754c7a17924d77b7e6072b7b41c6c194fac05f3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "02e9f387d983e6d1c6ed8dd9641ce56cdce5af7da11e2fc1eed82e0271862346"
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
