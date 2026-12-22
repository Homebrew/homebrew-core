class Gonzo < Formula
  desc "Log analysis TUI"
  homepage "https://gonzo.controltheory.com/"
  url "https://github.com/control-theory/gonzo/archive/refs/tags/v0.5.2.tar.gz"
  sha256 "2e2b83dbfc93a47a0e24e55b99e27f90a95e9bc15b5327a287487b27e6e32e7b"
  license "MIT"
  head "https://github.com/control-theory/gonzo.git", branch: "main"

  bottle do
    manifest_sha256 "19a40ca11cb658409491d63a2007055c30d7e1bf28342236df91a2ca340e1834"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cdbfe34cedf9b85dca1fe374c0cf186bdb13150ff7e4dfb13aa412ba45da6b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cdbfe34cedf9b85dca1fe374c0cf186bdb13150ff7e4dfb13aa412ba45da6b2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cdbfe34cedf9b85dca1fe374c0cf186bdb13150ff7e4dfb13aa412ba45da6b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d20660813c66d92a558be307d49c853246e311d3c338c14d9b916c0cba738122"
    sha256 cellar: :any,                 x86_64_linux:      "f524e27becea517f20a556883fdaf859ac89eea03c74be0fc92d0dff1af75b69"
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
