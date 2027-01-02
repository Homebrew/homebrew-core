class Gascity < Formula
  desc "Orchestration-builder SDK for multi-agent coding workflows"
  homepage "https://github.com/gastownhall/gascity"
  url "https://github.com/gastownhall/gascity/archive/refs/tags/v1.6.2.tar.gz"
  sha256 "585bdee3b8892746540448fb703cbf62e6005c633b1f688331f561ef6b68db60"
  license "MIT"
  head "https://github.com/gastownhall/gascity.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1b80b8706d1082ba1e1a6388eed6d095e64c32e143dd48463fd23b79e6168f5a"
    sha256                               arm64_golden_gate: "b2534f9ce669f21e154e784a85d35385597a3ed6afe1a236a9d564759f0c6bb8"
    sha256                               arm64_tahoe:       "aad620d6d39cd7c016cea1f2e56117a28f11bd125d78b5c5503d100108a0a637"
    sha256                               arm64_sequoia:     "0068d9265837dfd03bdd924fdcd214e7c049b502ff6e2a27acfa4763899efdf6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a2ce12c1f153e2f5b6ea88e8aa29aa1219b2d91c9917c664e4ca706da29b9fda"
    sha256 cellar: :any,                 x86_64_linux:      "42ce33d290e472fcd4b59b90ed37b48931a735c56c7be15bc171c446a5c3b90c"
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
    # Match upstream release builds, which disable the Green Tea GC after
    # heap-corruption crashes: https://github.com/gastownhall/gascity/issues/9156
    ENV["GOEXPERIMENT"] = "nogreenteagc"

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
