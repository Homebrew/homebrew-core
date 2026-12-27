class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.5.tar.gz"
  sha256 "dc43c1e9255789277b9150926deeebc6446ab35573d56b8446eb5288e2550d5d"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "67631d1de811f73cc01eaf290e64971c0eacf3e9dd0083a3615531e010df14a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5de3c7cde84624091f43a4c54c9f4512d56b4d4463b6e0342c3fc0f0deb9c385"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6e5d13c93a78e5408794588df810ce1779d46516e85fcb871df355f3fbc968f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "18f1b339b3e916617e18c112a98866cfb3133b8e28c33fb882eada52998ce2d6"
    sha256 cellar: :any,                 arm64_linux:       "982ef6f1d3a953c9bf88bbbc9d0abf72bb2b88aeb0754336bbc6eb924802e0a4"
    sha256 cellar: :any,                 x86_64_linux:      "53826ebfa37fcd45aed570f72439824f089f077d297196695e4e21cef04c4d1f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "apps/cli/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cli")
  end

  def caveats
    on_macos do
      <<~EOS
        Only the `darkline` CLI is installed. For Darkline.app:
          brew install --cask darkline
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkline --version")

    system bin/"darkline", "create", "-o", testpath/"sample.pdf"
    assert_path_exists testpath/"sample.pdf"
    info = JSON.parse(shell_output("#{bin}/darkline info --json #{testpath}/sample.pdf"))
    assert_equal 1, info["page_count"]
  end
end
