class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.11.tar.gz"
  sha256 "7576f032087185a8e5ba3d1b72b0f3973fa5d324883045a88b6afbcc2362aa3f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "96f438a0f1b264e0f2b2447e6fd7aaca4abfb67acac2efcc68b618c7e7cf611f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "15d04dbbfb680845914b7e32ea13b11d97e11d9224a5bafdef2ed06f7501058d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df78d034adb7d1bb0f089055932268062e2feb59d2fc274efe5b146356dbb16a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "950701135a600ddfd6e0a83db84c495d7607bfe0e6381d4d6d8c324e01c68099"
    sha256 cellar: :any,                 arm64_linux:       "5a089b8a5f5cb8d72680040ebc04404b6057462d2e62ba1c5dda88d7c03335ff"
    sha256 cellar: :any,                 x86_64_linux:      "df594d7fbd208bd52a42caa25dde168c0dddcab08263ff7cc70787d74c5623bb"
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
