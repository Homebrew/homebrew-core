class Gonzo < Formula
  desc "Log analysis TUI"
  homepage "https://gonzo.controltheory.com/"
  url "https://github.com/control-theory/gonzo/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "4041a67fe476b9b022a29b2b6383c6ce2c695b2f6b21f6e3d37a0832b460231e"
  license "MIT"
  head "https://github.com/control-theory/gonzo.git", branch: "main"

  bottle do
    manifest_sha256 "c65fd4b5ba14c4bad499e5394549de02cb43cf7fc6ddfc915a2112c9c53dd530"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "714d09f24880826a6c4a2972252667f4e3102605f3560bfe2e35206ef838cb8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "714d09f24880826a6c4a2972252667f4e3102605f3560bfe2e35206ef838cb8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "714d09f24880826a6c4a2972252667f4e3102605f3560bfe2e35206ef838cb8b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2eaa2a7e2763e2b241c4455994e21dcc4a87eeff3a20d164e1f5c23e25360454"
    sha256 cellar: :any,                 x86_64_linux:      "acf15a796af0103c8d8d4beaae4beaaac2820f7d2ec30c19e03f670264ef44da"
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
