class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.90.8.tar.gz"
  sha256 "4e9e2c4db11f330a1ab3590e8d6d10252122d97d09c7bde061bd6c71e379e22f"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "cc049a16e14ec69021df176328ef1638644f3f377a156b11b3ec76905743a00a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4ce4dff60c6507f86bbabb9f312b1b5e4609e9dd37713190bf1570e0f0dff95e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34b036ecc1b40f6157435a2868e34a3a1327ba7bda0b6f23cc71c52436b3b030"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5dda9de4713f7d3f2f0c7c1ef331a7662a3491097f4b9b12cfaf808a7d1595d8"
    sha256 cellar: :any,                 arm64_linux:       "2ff339687cfed4e911aa9fa69f431a35750828bc840dec5e463759449ce4fdac"
    sha256 cellar: :any,                 x86_64_linux:      "ab24c8a277eb687539d991880bd87fcc1431753493ffe4f83e77256b4cdf10b8"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
