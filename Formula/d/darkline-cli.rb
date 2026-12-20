class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "665d3cf4d14b3d831be9f0dc999f7c109010c26124b6d7aad834b8fd34a736aa"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cd59b1f969129f9e0db3196c2150e69e078e715ce02e0cefb2e2fb3d8f71a8dc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9c8cf941b3ef1c2cce5bfd1f470909bd10b221f88a220709f9ff7eb04d5d60de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f95bc2857616870611c08c9c8606fb2dc6c707803dfe22cea2fd75f73d3c018d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29ea8840bcca1727d2e23b97146e5d847e2e9ca8528d72013555b980fbab8ed4"
    sha256 cellar: :any,                 arm64_linux:       "b2054708f0ea3ccf40ab618f42e17240981fe33858fae494f675657f2f67e218"
    sha256 cellar: :any,                 x86_64_linux:      "273fb22d5a1745b19551836d7d6bd909bd39abe95a6fc4261a4c740d9112c1de"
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
