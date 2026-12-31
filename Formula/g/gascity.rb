class Gascity < Formula
  desc "Orchestration-builder SDK for multi-agent coding workflows"
  homepage "https://github.com/gastownhall/gascity"
  url "https://github.com/gastownhall/gascity/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "cc518ecabadf9f3ffbb8c7844d84d7098f2e84ab790e0f3dc1134866b7f27178"
  license "MIT"
  head "https://github.com/gastownhall/gascity.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6e7ce34c52de021a8e95088c1e81b3805cadfbf42c55794513b3e670ddfdce8e"
    sha256                               arm64_golden_gate: "bd9af3dadeab2629eae291af85cf89d53ce669cef978ee49ba5cc7b6663c9fac"
    sha256                               arm64_tahoe:       "57190be3e9ac63f77f6c37b7cfb2a13ee5a54e839b5b3c025074275a90881f75"
    sha256                               arm64_sequoia:     "e33c9ae47b35e8e5e9d3406fafa0e586c960338cf59637c235f7f841ff0eccc7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "551c898c585e3d200102289f3f605b1f0886bba89b5f1aff659f406f6649097c"
    sha256 cellar: :any,                 x86_64_linux:      "c34083d62a260315c4e34024764419181546bda3a0aa5ab696837282a2be9519"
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
