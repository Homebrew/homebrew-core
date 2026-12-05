class Spoofdpi < Formula
  desc "Simple and fast anti-censorship tool written in Go"
  homepage "https://spoofdpi.dev"
  url "https://github.com/xvzc/SpoofDPI/releases/download/v1.7.0/spoofdpi-1.7.0.tar.gz"
  sha256 "efcbb487d346b29f44869c63d038ab213e323e38b995f480ac5440c1b57b6977"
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
    manifest_sha256 "cc38764176b395a9283fac09bade7333bebb9bdae5d3e61175d12f4f468e8772"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30a015eb385d57f8fb07a55320edf87142cd243c15b0e3bbe9dbf295fd13de02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "861a4e852caa89799e7e870b8f0dd35de97a640efbc943a4d4748d1ea292c5c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db5a2deab726b475fb28e3ddde67dff15f84749b9baffbfde47f49656ff40622"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "924153a0cab0fe1d965186b55b51f8149ad4941685e2d790b09f0a4cc889574b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2bdf54a5ac554b7ec4b5915106e59583f5b02e5fad32ad530fd752171cbbb4ac"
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
