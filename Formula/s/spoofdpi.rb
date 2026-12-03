class Spoofdpi < Formula
  desc "Simple and fast anti-censorship tool written in Go"
  homepage "https://spoofdpi.dev"
  url "https://github.com/xvzc/SpoofDPI/releases/download/v1.6.1/spoofdpi-1.6.1.tar.gz"
  sha256 "d222eb493d2499bcee31ef770ad5757c2e853d05e0d18a1a05665d669e77e36f"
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
    manifest_sha256 "929404c4deb21f0f1580b9d6498ea3bf9c213bb5a10855a8a69f4b33f9d0e5c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dcf2fc083a4efe942255b5f4b2f214607136da0577cdfb4ec52c7672a19077a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c7ba0bd4a94ae4c5baffac847ffc87a2a41eef45482b64bf03a1b2c10325fe9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c87bddfb467d5d38a55e27cae446ccc08294db8a0329e05e8e2fba7b2b3f76ff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c5703f13c24a8cfc8fef37404371d7550acffe70fbcc87d80561dfacd07d4df8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4deaeae33c940161d66b58d136d2ac8dfaf4604984889d6ff3f71e7f760dfbda"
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
