class Gonzo < Formula
  desc "Log analysis TUI"
  homepage "https://gonzo.controltheory.com/"
  url "https://github.com/control-theory/gonzo/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "1a8f2a1e756ac94fc0083399a292f549da42efa68be51661354af0ce742fa120"
  license "MIT"
  head "https://github.com/control-theory/gonzo.git", branch: "main"

  bottle do
    manifest_sha256 "3fb231edbe4600190eaae2c105b69f8f46161ba674e175085e5c6f38822a0a6f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c113992910d42d512a1bb87c7f54f8d6f8c294d38b26ab0fe1391f718652f7b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c113992910d42d512a1bb87c7f54f8d6f8c294d38b26ab0fe1391f718652f7b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c113992910d42d512a1bb87c7f54f8d6f8c294d38b26ab0fe1391f718652f7b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d04897c702bb34a2921944695289246db0f5feb84e5e304d602e999e34aead84"
    sha256 cellar: :any,                 x86_64_linux:      "10eb3011646c98acc6c70c03170d5afd455777a326888d069922b81359cb8c7f"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "make", "web-deps"
    system "go", "mod", "download"
  end

  def install
    # UI build
    system "make", "web-build"

    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.buildTime=#{time.iso8601}
      -X main.goVersion=#{Formula["go"].version}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/gonzo"

    generate_completions_from_executable(bin/"gonzo", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gonzo --version")

    (testpath/"app.log").write <<~EOS
      2025-09-01T12:00:00Z INFO app started
      2025-09-01T12:01:00Z ERROR failed to connect to db
      2025-09-01T12:02:00Z WARN retrying connection
    EOS
    output = shell_output("#{bin}/gonzo --test-mode -f #{testpath}/app.log")
    assert_match "Test completed successfully", output
  end
end
