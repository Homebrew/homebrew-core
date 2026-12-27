class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.7.1.tar.gz"
  sha256 "240b80567cf60af1f145dbc77918739cf6aa76998d2b4897e037912fcc3abd8f"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "77db2a0a15e2877dfefb5da6e95c1f791475445ab11f086f324aca6924323c9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caa67f9ad728bd2b0157ac100bc62550e041c96c72a347fab8904adce5affd75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60f8c310e6a68d600fdb9973604ccc3c182a12956a72a29d46bece925faa7635"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c728d1bac09f7169466a935ed965f7e0bddebf8a9121381f7e02b0710611de75"
    sha256 cellar: :any,                 arm64_linux:       "ac9a849d4781a84d9ac37075e9a75708b74cc1f42079c93d9aef25d7661baa3f"
    sha256 cellar: :any,                 x86_64_linux:      "72d10b3af2477ac7f648a30fce1a17dc7d27009f0e791083362dc975a6a836bb"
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
