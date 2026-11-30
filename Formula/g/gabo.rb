class Gabo < Formula
  desc "Generates GitHub Actions boilerplate"
  homepage "https://ashishb.net/tech/common-pitfalls-of-github-actions/"
  url "https://github.com/ashishb/gabo/archive/refs/tags/v1.28.0.tar.gz"
  sha256 "d647d683b7cc05df31811ae307cd5f47181139b2f7549b4e9b77c4a7ef7b639c"
  license "Apache-2.0"
  head "https://github.com/ashishb/gabo.git", branch: "master"

  bottle do
    manifest_sha256 "55097e5007382affca6fad26dfd19d01e21d5278ae14c19e8528a208fdb6a1ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ea110e45838b9f038ecc508cd1ef04092329b29ab4eccb02b13113ff40ceb7db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea110e45838b9f038ecc508cd1ef04092329b29ab4eccb02b13113ff40ceb7db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea110e45838b9f038ecc508cd1ef04092329b29ab4eccb02b13113ff40ceb7db"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b6cd2eae55ccc8e3f855b60901c4961bd35d176ecdb8bd9821dcb9ee07200820"
    sha256 cellar: :any,                 x86_64_linux:      "11e0abf2be1d7531fac943a802d43e47a9e7947db78373221a8c02076a7358eb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "src/gabo"
  end

  def install
    cd "src/gabo" do
      system "go", "build", *std_go_args, "./cmd/gabo"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gabo --version")

    gabo_test = testpath/"gabo-test"
    gabo_test.mkpath
    (gabo_test/".git").mkpath # Emulate git
    system bin/"gabo", "-dir", gabo_test, "-for", "lint-yaml", "-mode=generate"
    assert_path_exists gabo_test/".github/workflows/lint-yaml.yaml"
  end
end
