class Vedic < Formula
  desc "Simple Sanskrit programming language"
  homepage "https://vedic-lang.github.io/"
  url "https://github.com/vedic-lang/vedic/archive/refs/tags/v3.1.1.tar.gz"
  sha256 "e38cafdd1961e626c853c074a17ad7ab1ca646128dbdc793bbac91b2436b4eb8"
  license "MIT"
  head "https://github.com/vedic-lang/vedic.git", branch: "main"

  bottle do
    manifest_sha256 "094c1f4d4867be7d975ef98f646cc31078210b75e812b5350932c56e98c79bb1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bd26a01a5729763ed4e564438f18ffafacb058af015e84485b36225f36bc692"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "81cae5cbaa949dea4064e7c0a0acf33ee33620bd7efae2395e2fb827ab05ddea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33053813c8fb31cbdd77096d72a85e33c05ca68c3558d5a842622cc0723b9f4d"
    sha256 cellar: :any,                 arm64_linux:       "3ec12f5f211a4205e29fe8a11408a7903cd52cfc895480b7ca57a52456c6da33"
    sha256 cellar: :any,                 x86_64_linux:      "cf52e9434741081b2dffc084f9cdec2fbeac49fb47cacf3066f5193a253e1086"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
  end

  test do
    # hello world in vedic
    (testpath/"hello.ved").write <<~EOS
      वद("नमस्ते विश्व!");
    EOS
    assert_match "नमस्ते विश्व!", shell_output("#{bin}/vedic hello.ved")

    assert_match version.to_s, shell_output("#{bin}/vedic --version")
  end
end
