class Gascity < Formula
  desc "Orchestration-builder SDK for multi-agent coding workflows"
  homepage "https://github.com/gastownhall/gascity"
  url "https://github.com/gastownhall/gascity/archive/refs/tags/v1.6.0.tar.gz"
  sha256 "4b7e11de9f238edfa80b1661c5d00b832a87b64417e77ef3a18b3bd3679b933b"
  license "MIT"
  head "https://github.com/gastownhall/gascity.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7686b581cb7e4f1fef34971bf28c864a79b90c4571405bf8ec5ed3fce3e5abe1"
    sha256                               arm64_golden_gate: "96a7ef79098a7fefceddbc4b7f4ca582e3241a9c5d7d825c6cf85980b99e1ba3"
    sha256                               arm64_tahoe:       "c9dd800127264ec3c7a062c7d61bf1f9ab2fab5d24792a8750192f8da8e32808"
    sha256                               arm64_sequoia:     "8dbdb5f09b10306458019b144ebabbad526ca732d9018f5967f8b4655df4c2d1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd4974620fcf17001eb6079897f64a9db3d5954db43a85550e54197e90a0047a"
    sha256 cellar: :any,                 x86_64_linux:      "eabf703ddd9b7da75207e2ff8b086605cf7645858d6fb5e4aa80de9845c32a7f"
  end

  depends_on "go" => :build
  depends_on "beads"
  depends_on "dolt"
  depends_on "icu4c@79"
  depends_on "jq"
  depends_on "tmux"

  on_macos do
    depends_on "flock"
  end

  conflicts_with "graphviz", because: "both install a `gc` binary"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"gc"), "./cmd/gc"
  end

  test do
    (testpath/"city-template.toml").write <<~TOML
      [workspace]
      name = "brew-test"

      [beads]
      provider = "file"
    TOML

    ENV["GC_HOME"] = testpath/".gc-home"
    city = testpath/"brew-city"

    output = shell_output("#{bin}/gc init --skip-provider-readiness --file city-template.toml #{city} 2>&1", 1)
    assert_match "Initialized city \"brew-city\"", output
    assert_path_exists city/"city.toml"
    assert_path_exists city/"pack.toml"
    assert_path_exists city/".gc/beads.json"
    assert_match "name = \"brew-city\"", (city/".gc/site.toml").read
    assert_match "provider = \"file\"", (city/"city.toml").read
  end
end
