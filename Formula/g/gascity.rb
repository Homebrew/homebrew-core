class Gascity < Formula
  desc "Orchestration-builder SDK for multi-agent coding workflows"
  homepage "https://github.com/gastownhall/gascity"
  url "https://github.com/gastownhall/gascity/archive/refs/tags/v1.5.3.tar.gz"
  sha256 "0a89d242d2bdf55628788f875b4b449a2bbf3127d7ba319070357df0e9ec5660"
  license "MIT"
  head "https://github.com/gastownhall/gascity.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d9b2d7d66db54a184f9c8fa08515b2cbe105b97882defe15368d9504ee37582c"
    sha256                               arm64_golden_gate: "432024ded78cfe8976a882db6bae000790faadcfe14f7b18647fbe5cf5090847"
    sha256                               arm64_tahoe:       "7903468326f2fb1b8bab9e11b1cab234189b54b235c7dfdd6a4d21977b0f2826"
    sha256                               arm64_sequoia:     "8d85b38d830543b83c818dc97ebc9be3aabd7ce7dd4ec70ca1edf4ee9d05d604"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79aa862dd4d8cdf12ee11c05f5e564b0dc0794a1f75cdcd5ccfd12b8f4945097"
    sha256 cellar: :any,                 x86_64_linux:      "5d63002141ef8014ea3b6e2987bf3493fe976ea743eeffef0bbf60190191da18"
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
