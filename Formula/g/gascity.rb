class Gascity < Formula
  desc "Orchestration-builder SDK for multi-agent coding workflows"
  homepage "https://github.com/gastownhall/gascity"
  url "https://github.com/gastownhall/gascity/archive/refs/tags/v1.5.2.tar.gz"
  sha256 "4adbde521fd95a4ef1d86abb7338e164940fd0171a8ade320aab425efc1cccb3"
  license "MIT"
  head "https://github.com/gastownhall/gascity.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "806f8d4bb21c356cc401930b91f652b99a388ee7ff93fed45602f45fef1bde5b"
    sha256                               arm64_golden_gate: "5d78ac656f6778d6046b2ca38edee1bace5280a26dae50e3b746874763784510"
    sha256                               arm64_tahoe:       "7b13f6cdb82fa4e571baec0a63d442ffbfb935dfed7fc773c0f24377e215299f"
    sha256                               arm64_sequoia:     "71f5014c17d12989433a543bc6e3152dce1bcc6a8f12e16a564bd761b859b596"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dc115a81a967230586227a20b0221ff066f1337f32872c8d45681acba9d5652c"
    sha256 cellar: :any,                 x86_64_linux:      "c7850eb3fd5f93f9da37c19fecc6df22382e1292465d283ee0435178f9effed0"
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
